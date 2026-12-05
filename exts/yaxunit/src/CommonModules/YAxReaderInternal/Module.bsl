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

// ModuleExecutableScenarios
// 	Reads a test set from the module
// Parameters:
//  ModuleMetadata - see YAxFactory.ModuleMetadataDescription
//
// Returns:
//  - Undefined - If this is not a test module
//  - see YAxFactoryInternal.TestModuleDescription
Function ModuleExecutableScenarios(Val ModuleMetadata) Export
	
	ThisIsTestModule = True;
	
	YAxEventsInternal.BeforeModuleScenariosReading(ModuleMetadata);
	
	FullMethodName = ModuleMetadata.Name + "." + ScenariosMethodName();
	ExecutionError = YAxMethodsInternal.ExecuteConfigurationMethodWithErrorHandling(FullMethodName, Undefined);
	
	If ExecutionError <> Undefined Then
		
		ErrorTypes = YAxFactoryInternal.ErrorTypes();
		ErrorType = YAxErrorRegistrationInternal.ErrorType(ExecutionError, FullMethodName);
		
		If ErrorType = ErrorTypes.NotImplemented Then
			ThisIsTestModule = False;
			ExecutionError = Undefined;
		ElsIf ErrorType = ErrorTypes.TooFewParameters Then
			ExecutionError = YAxMethodsInternal.ExecuteConfigurationMethodWithErrorHandling(FullMethodName, Undefined, YAxCollections.ValueToArray(Undefined));
			
			MessageText = "The deprecated signature of the `ExecutableScenarios` method is used; the method must not accept parameters.";
			YAxCommon.MessageToUser(MessageText);
			YAxLogging.Warning(MessageText);
		EndIf;
		
	EndIf;
	
	If ExecutionError <> Undefined Then
		
		TestModuleDescription = TestModuleDescriptionWithError(ModuleMetadata, ExecutionError);
		
	ElsIf ThisIsTestModule Then
		
		TestModuleDescription = YAxTestsInternal.ModuleDescription();
		YAxFilteringInternal.FilterTestSuites(TestModuleDescription);
		YAxEventsInternal.AfterModuleScenariosReading(TestModuleDescription);
		
	Else
		
		TestModuleDescription = Undefined;
		
	EndIf;
	
	Return TestModuleDescription;
	
EndFunction

Function TestModuleDescriptionWithError(ModuleMetadata, ExecutionError) Export
	
	DefaultTestSet = YAxFactoryInternal.TestSetDescription(ModuleMetadata.Name);
	YAxErrorRegistrationInternal.RegisterTestReadingError(DefaultTestSet, "Failed to build the list of test methods", ExecutionError);
	
	TestModuleDescription = YAxFactoryInternal.TestModuleDescription(ModuleMetadata, New Array);
	TestModuleDescription.TestSets.Add(DefaultTestSet);
	
	Return TestModuleDescription;
	
EndFunction

Function ObjectExecutableScenarios(TargetObject, ObjectMetadata) Export
	
	ThisIsTestModule = True;
	
	YAxEventsInternal.BeforeModuleScenariosReading(ObjectMetadata);
	MethodName = ScenariosMethodName();
	
	ExecutionError = YAxMethodsInternal.ExecuteObjectMethodWithErrorHandling(TargetObject, MethodName);
	
	If ExecutionError <> Undefined Then
		
		ErrorTypes = YAxFactoryInternal.ErrorTypes();
		ErrorType = YAxErrorRegistrationInternal.ErrorType(ExecutionError, MethodName);
		
		If ErrorType = ErrorTypes.NotImplemented Then
			ThisIsTestModule = False;
			ExecutionError = Undefined;
		ElsIf ErrorType = ErrorTypes.TooFewParameters Then
			ExecutionError = YAxMethodsInternal.ExecuteObjectMethodWithErrorHandling(TargetObject, MethodName, YAxCollections.ValueToArray(Undefined));
			
			MessageText = "The deprecated signature of the `ExecutableScenarios` method is used; the method must not accept parameters.";
			YAxCommon.MessageToUser(MessageText);
			YAxLogging.Warning(MessageText);
		EndIf;
		
	EndIf;
	
	If ExecutionError <> Undefined Then
		
		DefaultTestSet = YAxFactoryInternal.TestSetDescription(ObjectMetadata.Name);
		YAxErrorRegistrationInternal.RegisterTestReadingError(DefaultTestSet, "Failed to build the list of test methods", ExecutionError);
		
		TestModuleDescription = YAxFactoryInternal.TestModuleDescription(ObjectMetadata, New Array);
		TestModuleDescription.TestSets.Add(DefaultTestSet);
		
	ElsIf ThisIsTestModule Then
		
		TestModuleDescription = YAxTestsInternal.ModuleDescription();
		YAxFilteringInternal.FilterTestSuites(TestModuleDescription);
		YAxEventsInternal.AfterModuleScenariosReading(TestModuleDescription);
		
	Else
		
		TestModuleDescription = Undefined;
		
	EndIf;
	
	Return TestModuleDescription;
	
EndFunction

// IsTestModule
//   Checks whether the module is a module with tests
// Parameters:
//  ModuleMetadata - Structure - Module metadata description, see YAxFactory.ModuleMetadataDescription
//
// Returns:
//  Boolean - This module contains tests
Function IsTestModule(ModuleMetadata) Export
	
	If ModuleMetadata.Global Or ModuleMetadata.ServerCall Then
		Return False;
	EndIf;
	
#If ThickClientManagedApplication Or ThinClient Then
	If ModuleMetadata.ManagedApplicationClient Then
		Return YAxMethodsInternal.ModuleMethodExists(ModuleMetadata.Name, ScenariosMethodName());
	EndIf;
#ElsIf ThickClientOrdinaryApplication Then
	If ModuleMetadata.OrdinaryApplicationClient Then
		Return YAxMethodsInternal.ModuleMethodExists(ModuleMetadata.Name, ScenariosMethodName());
	EndIf;
#EndIf

#If Server Then
	Return YAxMethodsInternal.ModuleMethodExists(ModuleMetadata.Name, ScenariosMethodName());
#EndIf
	
	If ModuleMetadata.Server Then
		//@skip-check unknown-method-property
		Return YAxReaderInternalServerCall.IsTestModule(ModuleMetadata);
	Else
		Return False;
	EndIf;
	
EndFunction

#EndRegion

#Region Private

Function ScenariosMethodName()
	
	Return "ExecutableScenarios";
	
EndFunction

#EndRegion
