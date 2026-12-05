//©///////////////////////////////////////////////////////////////////////////©//
//
//  Copyright 2021-2025 BIA-Technologies Limited Liability Company
//
//  Licensed under the Apache License, Version 2.0 (the "License");
//  you may not use this file except in compliance with the License.
//  You may obtain a copy of the License at
//
//      http://www.apache.org/licenses/LICENSE-2.0
//
//  Unless required by applicable law or agreed to in writing, software
//  distributed under the License is distributed on an "AS IS" BASIS,
//  WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
//  See the License for the specific language governing permissions and
//  limitations under the License.
//
//©///////////////////////////////////////////////////////////////////////////©//

#Region Internal

// Resolves dependencies.
//
// Parameters:
//  TestModules - Array of Arbitrary - test module descriptions, see YAxFactory.ExecutableTestModuleDescription
//  Handler - NotifyDescription
Procedure ResolveDependencies(TestModules, Handler) Export
	
	Dependencies = CollectDependencies(TestModules);
	
	If Not ValueIsFilled(Dependencies) Then
		YAxLogging.Debug("Dependency processing: no dependencies");
		YAxAsyncProcessingInternalClient.CallHandler(Handler);
		Return;
	EndIf;
	
	ExecutionParams = YAxAsyncProcessingInternalClient.AsyncProcessingChain();
	ExecutionParams.Insert("TestModules", TestModules);
	
	For Each DependencyDescription In Dependencies Do
		Params = New Structure("DependencyDescription, ExecutionParameters", DependencyDescription, ExecutionParams);
		
		If DependencyDescription.Asynchronous Then
			Loader = New NotifyDescription("ResolveDependencyAsync", ThisObject, Params);
		Else
			Loader = New NotifyDescription("ResolveDependency", ThisObject, Params);
		EndIf;
		
		ExecutionParams.Chain.Add(Loader);
	EndDo;
	
	ExecutionParams.Chain.Add(New NotifyDescription("AfterDependenciesProcessed", ThisObject, ExecutionParams));
	ExecutionParams.Chain.Add(Handler);
	
	YAxAsyncProcessingInternalClient.CallNextHandler(ExecutionParams);
	
EndProcedure

// Deduplicates dependencies.
//
// Parameters:
//  TestReadingResult - Array of Arbitrary - descriptions of the test modules that hold the tests being launched
Procedure DeduplicateDependencies(TestReadingResult) Export
	
	Dependencies = New Map();
	
	For Each TestModule In TestReadingResult Do
		
		DeduplicateObjectDependencies(Dependencies, TestModule);
		
		For Each TestSuite In TestModule.TestSets Do
			
			DeduplicateObjectDependencies(Dependencies, TestSuite);
			
			For Each Test In TestSuite.Tests Do
				DeduplicateObjectDependencies(Dependencies, Test);
			EndDo;
			
		EndDo;
		
	EndDo;
	
EndProcedure

#EndRegion

#Region Private

#Region DependencyResolution

Function CollectDependencies(TestModules)
	
	Dependencies = New Array();
	AddedDependencies = New Map();
	
	For Each TestModule In TestModules Do
		
		CollectObjectDependencies(TestModule, Dependencies, AddedDependencies);
		
		For Each TestSuite In TestModule.TestSets Do
			
			CollectObjectDependencies(TestSuite, Dependencies, AddedDependencies);
			
			For Each Test In TestSuite.Tests Do
				CollectObjectDependencies(Test, Dependencies, AddedDependencies);
			EndDo;
			
		EndDo;
		
	EndDo;
	
	Return Dependencies;
	
EndFunction

Procedure CollectObjectDependencies(TestObject, Dependencies, AddedDependencies)
	
	For Each Dependency In TestObject.Dependencies Do
		
		If AddedDependencies[Dependency.Key] = Undefined Then
			Dependencies.Add(Dependency);
			AddedDependencies.Insert(Dependency.Key, True);
		EndIf;
		
	EndDo;
	
EndProcedure

Procedure ResolveDependencyAsync(NotifyResult, Params) Export
	
	DependencyDescription = Params.DependencyDescription;
	DependencyPresentation = YAxDependenciesInternal.DependencyPresentation(DependencyDescription);
	
	DebugLog(DependencyPresentation, "asynchronous processing");
	
	If DependencyDescription.ServerProcessing Then
		Result = YAxFactoryInternal.DependencyResolutionResult();
		Result.Error = "Adjust the dependency parameters, an asynchronous dependency cannot be processed on the server";
		HandleDependencyResolutionResult(Result, Params);
		Return;
	EndIf;
	
	Handler = New NotifyDescription("HandleDependencyResolutionResult", ThisObject, Params);
	
	MethodName = DependencyDescription.ImplementationMethod;
	MethodParams = YAxCollections.CopyArray(DependencyDescription.Parameters);
	MethodParams.Add(Handler);
	
	ErrorInfoValue = YAxMethodsInternal.ExecuteConfigurationMethodWithErrorHandling(MethodName, , MethodParams);
	
	If ErrorInfoValue <> Undefined Then
		Result = YAxFactoryInternal.DependencyResolutionResult();
		Result.Error = ErrorInfoValue;
		HandleDependencyResolutionResult(Result, Params);
	EndIf;
	
EndProcedure

Procedure ResolveDependency(NotifyResult, Params) Export
	
	DependencyDescription = Params.DependencyDescription;
	DependencyPresentation = YAxDependenciesInternal.DependencyPresentation(DependencyDescription);
	
	DebugLog(DependencyPresentation, "processing");
	
	Try
		If DependencyDescription.ServerProcessing Then
			Result = YAxDependenciesInternalServerCall.ResolveDependency(DependencyDescription);
		Else
			Result = YAxMethodsInternal.CallConfigurationFunction(DependencyDescription.ImplementationMethod, , DependencyDescription.Parameters, False);
		EndIf;
	Except
		
		Result = YAxFactoryInternal.DependencyResolutionResult();
		Result.Error = ErrorInfo();
		
	EndTry;
	
	HandleDependencyResolutionResult(Result, Params);
	
EndProcedure

Procedure HandleDependencyResolutionResult(Result, Params) Export
	
	DependencyDescription = Params.DependencyDescription;
	
	DependencyPresentation = YAxDependenciesInternal.DependencyPresentation(DependencyDescription);
	DebugLog(DependencyPresentation, "storing the processing result");
	
	If Not Result.Success Then
		MessageText = StrTemplate("Failed to resolve dependency `%1`", DependencyPresentation);
		Result.Error = SkipErrorDescription(MessageText, Result.Error);
		LogError(DependencyPresentation, Result.Error.Message);
	EndIf;
	
	StoreDependencyResolutionResult(DependencyDescription, Result);
	YAxAsyncProcessingInternalClient.CallNextHandler(Params.ExecutionParameters);
	
	DebugLog(DependencyPresentation, "processing finished");
	
EndProcedure

Procedure DebugLog(DependencyPresentation, MessageText)
	
	MessageText = StrTemplate("Dependency processing: %1 `%2`", MessageText, DependencyPresentation);
	YAxLogging.Debug(MessageText);
	
EndProcedure

Procedure LogError(DependencyPresentation, MessageText)
	
	MessageText = StrTemplate("Dependency processing: %1 `%2`", MessageText, DependencyPresentation);
	YAxLogging.Error(MessageText);
	
EndProcedure

Procedure StoreDependencyResolutionResult(DependencyDescription, Result) Export
	
	DependenciesDataName = YAxDependenciesInternal.DependenciesDataContextName();
	ResolvedDependenciesName = YAxDependenciesInternal.ResolvedDependenciesContextName();
	
	Result.ClientAvailability = DependencyDescription.ClientAvailability;
	Result.ServerAvailability = DependencyDescription.ServerAvailability;
	
	ResolvedDependenciesContext = YAxDependenciesInternal.ResolvedDependenciesContext();
	ResolvedDependenciesContext.Insert(DependencyDescription.Key, Result);
	
	PassedValues = New Map();
	PassedValues.Insert(DependencyDescription.Key, Result);
	
	YAxContextInternal.InsertContextValue(ResolvedDependenciesName, PassedValues);
	YAxContextInternal.InsertContextValue(ResolvedDependenciesName, PassedValues, True);
	
	If Result.SavedContext <> Undefined Then
		
		PassedValues.Insert(DependencyDescription.Key, Result.SavedContext);
		YAxContextInternal.InsertContextValue(DependenciesDataName, PassedValues);
		YAxContextInternal.InsertContextValue(DependenciesDataName, PassedValues, True);
		
	EndIf;
	
	If Result.SavedServerContext <> Undefined Then
		
		PassedValues.Insert(DependencyDescription.Key, Result.SavedServerContext);
		YAxContextInternal.InsertContextValue(DependenciesDataName, PassedValues, True);
		
	EndIf;
	
	If Result.SavedClientContext <> Undefined Then
		
		PassedValues.Insert(DependencyDescription.Key, Result.SavedClientContext);
		YAxContextInternal.InsertContextValue(DependenciesDataName, PassedValues);
		
	EndIf;
	
EndProcedure

Procedure AfterDependenciesProcessed(NotifyResult, ExecutionParams) Export
	
	ResolvedDependencies = YAxDependenciesInternal.ResolvedDependenciesContext();
	Statuses = YAxFactory.TestExecutionStatuses();
	
	For Each TestModule In ExecutionParams.TestModules Do
		DependencyResolutionResult = CheckResolvedDependencies(TestModule, ResolvedDependencies);
		
		If Not DependencyResolutionResult.Success Then
			SetErrorsTo(TestModule.TestSets, DependencyResolutionResult.Error);
			Break;
		EndIf;
		
		For Each TestSuite In TestModule.TestSets Do
			
			DependencyResolutionResult = CheckResolvedDependencies(TestSuite, ResolvedDependencies);
			
			If Not DependencyResolutionResult.Success Then
				SetErrorsTo(TestSuite.Tests, DependencyResolutionResult.Error);
				TestSuite.Errors.Add(DependencyResolutionResult.Error);
				TestSuite.Run = False;
				Continue;
			EndIf;
			
			For Each Test In TestSuite.Tests Do
				DependencyResolutionResult = CheckResolvedDependencies(Test, ResolvedDependencies);
				
				If Not DependencyResolutionResult.Success Then
					Test.Errors.Add(DependencyResolutionResult.Error);
					Test.Status = Statuses.Skipped;
				EndIf;
			EndDo;
			
		EndDo;
	EndDo;
	
	YAxAsyncProcessingInternalClient.CallNextHandler(ExecutionParams);
	
EndProcedure

Function SkipErrorDescription(Description, ErrorInfoValue = Undefined)
	
	ErrorDescription = YAxFactoryInternal.SkipOccurredErrorDescription(Description);
	
	If ErrorInfoValue = Undefined Then
		Return ErrorDescription;
	EndIf;
	
	ErrorType = TypeOf(ErrorInfoValue);
	
	If ErrorType = Type("Structure") Then
		FillPropertyValues(ErrorDescription, ErrorInfoValue, , "ErrorType, Message");
		ErrorDescription.Message = YAxStrings.AppendString(Description, ErrorInfoValue.Message, Chars.LF);
	ElsIf ErrorType = Type("ErrorInfo") Then
		ErrorDescription.Stack = DetailErrorDescription(ErrorInfoValue);
	ElsIf ErrorType = Type("String") Then
		ErrorDescription.Message = YAxStrings.AppendString(Description, ErrorInfoValue, Chars.LF);
	EndIf;
	
	Return ErrorDescription;
	
EndFunction

Function SetErrorsTo(Targets, ErrorDescription)
	
	For Each Target In Targets Do
		Target.Errors.Add(ErrorDescription);
		Target.Run = False;
	EndDo;
	
	Return ErrorDescription;
	
EndFunction

Function CheckResolvedDependencies(TestObject, ResolvedDependencies)
	
	For Each DependencyDescription In TestObject.Dependencies Do
		Result = ResolvedDependencies[DependencyDescription.Key];
		
		If Result = Undefined Then
			Result = YAxFactoryInternal.DependencyResolutionResult();
			DependencyPresentation = YAxDependenciesInternal.DependencyPresentation(DependencyDescription);
			MessageText = StrTemplate("No information about dependency `%1`, something went wrong", DependencyPresentation);
			Result.Error = SkipErrorDescription(MessageText);
		EndIf;
		
		If Not Result.Success Then
			Return Result;
		EndIf;
	EndDo;
	
	Return New Structure("Success", True);
	
EndFunction

#EndRegion

Procedure DeduplicateObjectDependencies(Dependencies, TestObject)
	
	For Index = 0 To TestObject.Dependencies.UBound() Do
		TestObject.Dependencies[Index] = YAxDependenciesInternal.UniqueDependency(Dependencies, TestObject.Dependencies[Index]);
	EndDo;
	
EndProcedure

#EndRegion
