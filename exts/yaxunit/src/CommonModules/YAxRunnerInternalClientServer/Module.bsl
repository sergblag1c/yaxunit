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

Function ExecutableTestModule(TestModule) Export
	
	ExecutableModule = YAxFactoryInternal.NewExecutableTestModuleDescription(TestModule);
	
	ApplicationContexts = YAxFactoryInternal.ApplicationContexts();
	ModuleContexts = YAxFactoryInternal.ModuleContexts(TestModule.Metadata);
	ExecutionContexts = YAxFactory.ExecutionContexts();
	
	ExecutableModule.TestSets = ExecutableModuleSets(TestModule);
	
	For Each SetItem In ExecutableModule.TestSets Do
		
		ExecutionMode = YAxFactoryInternal.ExecutionContext(SetItem.Mode);
		
		If ApplicationContexts.Find(SetItem.Mode) = Undefined Then
			ContextError = "Unsupported launch mode";
		ElsIf ModuleContexts.Find(SetItem.Mode) = Undefined Then
			ContextError = "The module is not available in this context";
		ElsIf ExecutionMode <> ExecutionContexts.Server And ExecutionMode <> ExecutionContexts.Client Then
			ContextError = "Unknown execution context/mode";
		Else
			ContextError = Undefined;
		EndIf;
		
		If ContextError <> Undefined Then
			SetItem.Run = False;
			YAxErrorRegistrationInternal.RegisterExecutionModeError(SetItem, ContextError);
			For Each TestItem In SetItem.Tests Do
				YAxErrorRegistrationInternal.RegisterExecutionModeError(TestItem, ContextError);
			EndDo;
		EndIf;
		
	EndDo;
	
	Return ExecutableModule;
	
EndFunction

Function ExecutableModuleSets(TestModule) Export
	
	Result = New Array();
	
	For Each TestSet In TestModule.TestSets Do
		
		HandleSetReadingErrors(TestSet, TestModule);
		ContextSets = ExecutableSetsByContexts(TestSet, TestModule);
		
		If ContextSets.Count() Then
			For Each Item In ContextSets Do
				Result.Add(Item.Value);
			EndDo;
		EndIf;
		
	EndDo;
	
	Return Result;
	
EndFunction

// Runs the tests of a group of sets that belong to one execution mode (client/server)
// Parameters:
//  Sets - Array of see YAxFactory.ExecutableTestSetDescription - Test sets of the module
//  TestObjectDescription - see YAxFactory.ExecutableTestModuleDescription
//  ContinueExecution - Boolean - Continue testing the module after a critical error in it
//  CriticalError - ErrorInfo - Information about the critical error
// 
// Returns:
//  Array of see YAxFactory.ExecutableTestSetDescription - The result of running the test sets with the execution information filled in
Function RunTestSetGroup(Sets, TestObjectDescription, ContinueExecution = False, CriticalError = Undefined) Export
	
	If Sets.Count() = 0 Then
		Return Sets;
	EndIf;
	
	TestModule = TestModuleObject(TestObjectDescription);
	If Not ContinueExecution Then
		YAxEventsInternal.BeforeAllModuleTests(TestModule, TestObjectDescription);
		If HasErrors(TestObjectDescription) Then
			CopyErrorsTo(Sets, TestObjectDescription.Errors);
			Return Sets;
		EndIf;
	EndIf;
	
	For Each SetItem In Sets Do
		
		Result = RunTestSet(TestModule, SetItem, TestObjectDescription, CriticalError);
		
		If Result <> Undefined Then
			SetItem.Tests = Result;
		EndIf;
		
	EndDo;
	
	YAxEventsInternal.AfterAllModuleTests(TestModule, TestObjectDescription);
	
	If HasErrors(TestObjectDescription) Then
		CopyErrorsTo(Sets, TestObjectDescription.Errors);
	EndIf;
	
	TestObjectDescription.Errors.Clear(); // These errors are used as a buffer and have already been copied into the sets, but they break the subsequent sets
	
	Return Sets;
	
EndFunction

// Returns the test module identifier.
// 
// Parameters:
//  TestModule - see YAxFactory.ExecutableTestModuleDescription
// 
// Returns:
//  String
Function TestModuleId(TestModule) Export
	
	Return TestModule.Metadata.Name;
	
EndFunction

// Returns the test set identifier.
// 
// Parameters:
//  TestModule - see YAxFactory.ExecutableTestModuleDescription
//  TestSet - see YAxFactory.ExecutableTestSetDescription
// 
// Returns:
//  String - The test set identifier
Function TestSetId(TestModule, TestSet) Export
	
	Return StrTemplate("%1.%2.%3", TestModule.Metadata.Name, TestSet.Name, TestSet.Mode);
	
EndFunction

// Returns the test identifier.
// 
// Parameters:
//  TestModule - see YAxFactory.ExecutableTestModuleDescription
//  TestSet - see YAxFactory.ExecutableTestSetDescription
//  Test - see YAxFactory.ExecutableTestDescription
// 
// Returns:
//  String - The test identifier
Function TestId(TestModule, TestSet, Test) Export
	
	Return StrTemplate("%1.%2.%3.%4.%5", TestModule.Metadata.Name, TestSet.Name, TestSet.Mode, Test.Name, Test.NumberInSet);
	
EndFunction

Function ExternalDataProcessorScenarios(ProcessorName, ModuleDescription) Export
	
	ProcessorMetadata = DataProcessorMetadata(ProcessorName, ModuleDescription.Server, ModuleDescription.ManagedClient, ModuleDescription.OrdinaryClient);
	ModuleObject = TestModuleObject(New Structure("Metadata", ProcessorMetadata));
	
	Return YAxReaderInternal.ObjectExecutableScenarios(ModuleObject, ProcessorMetadata);
	
EndFunction

#EndRegion

#Region Private

Function DataProcessorMetadata(ProcessorName, Server, ManagedApplicationClient, OrdinaryApplicationClient)
	
	Description = YAxFactory.ModuleMetadataDescription();
	Description.Type = "ExternalDataProcessor";
	Description.Name = ProcessorName;
	Description.ManagedApplicationClient = ManagedApplicationClient;
	Description.OrdinaryApplicationClient = OrdinaryApplicationClient;
	Description.Server = Server;
	
	Return Description;
	
EndFunction

Function RunTestSet(TestModule, SetItem, TestObjectDescription, LastCriticalError)
	
	Statuses = YAxFactory.TestExecutionStatuses();
	
	If Not ValueIsFilled(SetItem.StartDate) Then
		SetItem.StartDate = CurrentUniversalDateInMilliseconds();
		YAxEventsInternal.BeforeTestSuite(TestModule, TestObjectDescription, SetItem);
	EndIf;
	
	If HasErrors(SetItem) Then
		Return Undefined;
	EndIf;
	
	Results = New Array();
	
	For Each TestItem In SetItem.Tests Do
		
#If ThickClientOrdinaryApplication Then
		Status(TestItem.Name);
#EndIf
		
		InTransaction = False;
		If TestItem.Status = Statuses.Pending Then
			RunBeforeTestActions(TestModule, TestObjectDescription, SetItem, TestItem, InTransaction);
			
			TestItem.StartDate = CurrentUniversalDateInMilliseconds();
			RunTestMethod(TestModule, TestItem);
		ElsIf TestItem.Status = Statuses.Running And LastCriticalError <> Undefined Then
			YAxErrorRegistrationInternal.RegisterTestExecutionError(TestItem, LastCriticalError);
			LastCriticalError = Undefined;
		Else
			Results.Add(TestItem);
			Continue;
		EndIf;
		
		TestItem.Duration = CurrentUniversalDateInMilliseconds() - TestItem.StartDate;
		
		RunAfterTestActions(TestModule, TestObjectDescription, SetItem, TestItem, InTransaction);
		
		TestItem.Status = YAxErrorRegistrationInternal.TestExecutionStatus(TestItem);
		Results.Add(TestItem);
		
	EndDo;
	
	YAxEventsInternal.AfterTestSuite(TestModule, TestObjectDescription, SetItem);
	
	SetItem.Duration = CurrentUniversalDateInMilliseconds() - SetItem.StartDate;
	
	Return Results;
	
EndFunction

Procedure RunBeforeTestActions(TestModule, TestObjectDescription, SetItem, TestItem, InTransaction)
	
	RefreshReusableValues();
	YAxExecutionContextInternalClientServer.SetExecutionContext(TestObjectDescription, SetItem, TestItem);
#If Server Or ThickClientOrdinaryApplication Or ThickClientManagedApplication Then
	InTransaction = YAxExecutionSettings.InTransaction();
	If InTransaction Then
		// BSLLS:PairingBrokenTransaction-off
		// BSLLS:BeginTransactionBeforeTryCatch-off
		BeginTransaction(); // The transaction is rolled back in see RunAfterTestActions
		// BSLLS:PairingBrokenTransaction-on
		// BSLLS:BeginTransactionBeforeTryCatch-on
	EndIf;
#EndIf
	
	YAxEventsInternal.BeforeEachTest(TestModule, TestObjectDescription, SetItem, TestItem);
	
EndProcedure

Procedure RunAfterTestActions(TestModule, TestObjectDescription, SetItem, TestItem, InTransaction)
	
	If IsContextBroken(TestItem, InTransaction) Then
		YAxEventsInternal.AfterEachTest(TestModule, TestObjectDescription, SetItem, TestItem);
	Else
		YAxEventsInternal.AfterEachTest(TestModule, TestObjectDescription, SetItem, TestItem);
		If Not IsContextBroken(TestItem, InTransaction) Then
			RollbackTestTransaction(TestItem, InTransaction);
		EndIf;
	EndIf;
	
EndProcedure

Function IsContextBroken(ObjectItem, InTransaction)
	
	ContextBroken = YAxContextInternal.ContextData() = Undefined;
	
	If ContextBroken Then
		RefreshReusableValues();
		RollbackTestTransaction(ObjectItem, InTransaction);
		YAxLogging.Warning("A break of the global engine context was detected. The transaction has been rolled back and the context restored");
	EndIf;
	
	Return ContextBroken;
	
EndFunction

Procedure RollbackTestTransaction(TestItem, InTransaction)
	
#If Server Or ThickClientOrdinaryApplication Or ThickClientManagedApplication Then
	// BSLLS:PairingBrokenTransaction-off
	// BSLLS:WrongUseOfRollbackTransactionMethod-off
	If InTransaction Then
		If TransactionActive() Then
			RollbackTransaction();
		Else
			YAxErrorRegistrationInternal.RegisterSimpleExecutionError(TestItem, "An extra transaction close was detected");
		EndIf;
	EndIf;
	
	While TransactionActive() Do
		RollbackTransaction();
		YAxErrorRegistrationInternal.RegisterSimpleExecutionError(TestItem, "An unclosed transaction was detected");
	EndDo;
	// BSLLS:PairingBrokenTransaction-on
	// BSLLS:WrongUseOfRollbackTransactionMethod-on
#EndIf
	
EndProcedure

Function HasErrors(ObjectItem)
	
	Return ValueIsFilled(ObjectItem.Errors);
	
EndFunction

Procedure RunTestMethod(TestModule, TestItem)
	
	If HasErrors(TestItem) Then
		Return;
	EndIf;
	
	TestExecutionStatuses = YAxFactory.TestExecutionStatuses();
	TestItem.Status = TestExecutionStatuses.Running;
	
	ErrorItem = YAxMethodsInternal.ExecuteObjectMethodWithErrorHandling(TestModule, TestItem.Method, TestItem.Parameters);
	
	If ErrorItem <> Undefined Then
		YAxErrorRegistrationInternal.RegisterTestExecutionError(TestItem, ErrorItem);
	EndIf;
	
EndProcedure

Procedure CopyErrorsTo(Objects, Errors)
	
	For Each ObjectItem In Objects Do
		
		YAxCollections.AppendArray(ObjectItem.Errors, Errors);
		
		If ObjectItem.Property("Status") Then
			ObjectItem.Status = YAxFactory.TestExecutionStatuses().Broken;
		EndIf;
		
	EndDo;
	
EndProcedure

Procedure HandleSetReadingErrors(SetItem, TestModule)
	
	SetTests = YAxCollections.StructureValue(SetItem, "Tests", New Array());
	Errors = YAxCollections.StructureValue(SetItem, "Errors", New Array());
	
	If Errors.Count() > 0 Then
		For Each ErrorItem In Errors Do
			
			If ErrorItem.ErrorType = YAxFactoryInternal.ErrorTypes().TestLoadingError Then
				TestItem = TestDescriptionWithReadingError(TestModule, ErrorItem);
				SetTests.Add(TestItem);
				Break;
			EndIf;
			
		EndDo;
	EndIf;
	
EndProcedure

Function TestDescriptionWithReadingError(TestModule, ErrorItem)
	
	Contexts = YAxFactoryInternal.ModuleContexts(TestModule.Metadata);
	TestItem = YAxFactoryInternal.TestDescription("ExecutableScenarios", "ExecutableScenarios", Contexts);
	TestItem.Insert("Errors", New Array);
	TestItem.Errors.Add(YAxCollections.CopyStructure(ErrorItem));
	
	Return TestItem;
	
EndFunction

Function TestModuleObject(TestObjectDescription)
	
	If TestObjectDescription.Metadata.Type = "CommonModule" Then
		Return YAxMethodsInternal.EvaluateSafely(TestObjectDescription.Metadata.Name);
	EndIf;
	
	If TestObjectDescription.Metadata.Type = "ExternalDataProcessor" Then
#If Client Then
		Return GetForm(StrTemplate("ExternalDataProcessor.%1.Form", TestObjectDescription.Metadata.Name));
#Else
		Return ExternalDataProcessors.Create(TestObjectDescription.Metadata.Name, False);
#EndIf
	EndIf;
	
EndFunction

Function ExecutableSetsByContexts(TestSet, TestModule)
	
	SetTests = YAxCollections.StructureValue(TestSet, "Tests", New Array());
	ContextSets = New Structure;
	
	For Each TestItem In SetTests Do
		
		For Each Context In TestItem.CallContexts Do
			
			If Not ContextSets.Property(Context) Then
				ExecutableSet = YAxFactoryInternal.NewExecutableTestSetDescription(TestSet);
				ExecutableSet.Mode = Context;
				ContextSets.Insert(Context, ExecutableSet);
			Else
				ExecutableSet = ContextSets[Context];
			EndIf;
			
			ExecutableTest = YAxFactoryInternal.NewExecutableTestDescription(TestItem, Context, TestModule);
			
			If TestItem.Property("Errors") And TestItem.Errors.Count() > 0 Then
				ExecutableTest.Errors = YAxCollections.CopyArray(TestItem.Errors);
				ExecutableTest.StartDate = CurrentUniversalDateInMilliseconds();
				ExecutableTest.Duration = 0;
			EndIf;
			
			ExecutableSet.Tests.Add(ExecutableTest);
			
		EndDo;
		
	EndDo;
	
	Return ContextSets;
	
EndFunction

#EndRegion
