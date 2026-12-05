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

Procedure RunUnitTests() Export
	
	If Not YAxLaunchParametersInternal.HasTestLaunchParameters() Then
		Return;
	EndIf;
	
	Params = ExecutionParams();
	Params.LaunchArguments = LaunchParameter;
	
	AddChainHandler(Params, "LoadParametersHandler");
	AddChainHandler(Params, "AnalyzeLaunchParametersHandler");
	AddChainHandler(Params, "ConnectComponentsHandler");
	AddChainHandler(Params, "InitializationHandler");
	AddChainHandler(Params, "ConnectToExternalControlServerHandler");
	AddChainHandler(Params, "LoadRegisteredTestsHandler");
	AddChainHandler(Params, "BuildExecutableTestsHandler");
	AddChainHandler(Params, "AfterExecutableTestSetsBuiltHandler");
	AddChainHandler(Params, "ResolveDependenciesHandler");
	AddChainHandler(Params, "CheckDeferredTestRunHandler");
	AddChainHandler(Params, "RunTestingHandler");
	AddChainHandler(Params, "SaveReportHandler");
	AddChainHandler(Params, "SaveReturnCodeHandler");
	AddChainHandler(Params, "FinishHandler");
	
	YAxAsyncProcessingInternalClient.CallNextHandler(Params);
	
EndProcedure

Procedure RunUnitTestsBySettings(LaunchSettings, CompletionHandler) Export
	
	Params = ExecutionParams();
	Params.LaunchParameters = LaunchSettings;
	
	AddChainHandler(Params, "InitializationHandler");
	AddChainHandler(Params, "LoadRegisteredTestsHandler");
	AddChainHandler(Params, "BuildExecutableTestsHandler");
	AddChainHandler(Params, "AfterExecutableTestSetsBuiltHandler");
	AddChainHandler(Params, "ResolveDependenciesHandler");
	AddChainHandler(Params, "RunTestingHandler");
	Params.Chain.Add(CompletionHandler);
	
	YAxAsyncProcessingInternalClient.CallNextHandler(Params);
	
EndProcedure

Procedure RunTestModules(LaunchSettings, ExecutableModules, CompletionHandler) Export
	
	Params = ExecutionParams();
	Params.LaunchParameters = LaunchSettings;
	Params.ExecutableTestModules = ExecutableModules;
	
	AddChainHandler(Params, "InitializationHandler");
	AddChainHandler(Params, "AfterExecutableTestSetsBuiltHandler");
	AddChainHandler(Params, "ResolveDependenciesHandler");
	AddChainHandler(Params, "RunTestingHandler");
	Params.Chain.Add(CompletionHandler);
	
	YAxAsyncProcessingInternalClient.CallNextHandler(Params);
	
EndProcedure

Procedure LoadRegisteredTests(LaunchSettings, CompletionHandler) Export
	
	Params = ExecutionParams();
	Params.LaunchParameters = LaunchSettings;
	
	AddChainHandler(Params, "InitializationHandler");
	AddChainHandler(Params, "LoadRegisteredTestsHandler");
	Params.Chain.Add(CompletionHandler);
	
	YAxAsyncProcessingInternalClient.CallNextHandler(Params);
	
EndProcedure

Procedure LoadExecutableTests(LaunchSettings, CompletionHandler) Export
	
	Params = ExecutionParams();
	Params.LaunchParameters = LaunchSettings;
	
	AddChainHandler(Params, "InitializationHandler");
	AddChainHandler(Params, "LoadRegisteredTestsHandler");
	AddChainHandler(Params, "BuildExecutableTestsHandler");
	Params.Chain.Add(CompletionHandler);
	
	YAxAsyncProcessingInternalClient.CallNextHandler(Params);
	
EndProcedure

Procedure RunTemporaryModuleTests(LaunchSettings, ModuleDescription, MethodNames, CompletionHandler) Export
	
	Params = TemporaryModuleTestsParams(LaunchSettings, ModuleDescription, MethodNames);
	
	AddChainHandler(Params, "InitializationHandler");
	AddChainHandler(Params, "CreateExternalDataProcessorHandler");
	AddChainHandler(Params, "LoadExternalDataProcessorTestsHandler");
	AddChainHandler(Params, "BuildExecutableTestsHandler");
	AddChainHandler(Params, "AfterExecutableTestSetsBuiltHandler");
	AddChainHandler(Params, "ResolveDependenciesHandler");
	AddChainHandler(Params, "RunTestingHandler");
	Params.Chain.Add(CompletionHandler);
	
	YAxAsyncProcessingInternalClient.CallNextHandler(Params);
	
EndProcedure

Procedure ResetExecutionState() Export
	
	YAxTestExecutionStateInternal.ResetState();
	YAxContextInternal.DeleteContext();
	
EndProcedure

Procedure HandleGlobalError(ErrorDetails, SessionTerminationRequired, StandardProcessing) Export
	
	CurrentStage = YAxContextInternal.CurrentRunStageFromServer();
	If CurrentStage = Undefined Then
		Return; // The error was not caused by tests
	EndIf;
	
	If YAxLogging.Enabled() Then
		YAxLogging.Error(CurrentStage, ErrorDetails);
	Else
		YAxCommon.MessageToUser(StrTemplate("%1: %2", CurrentStage, DetailErrorDescription(ErrorDetails)));
	EndIf;
	
	If SessionTerminationRequired Then
		ErrorText = "Unrecoverable error. Execution will be stopped.";
		YAxLogging.Error(ErrorText);
		YAxCommon.MessageToUser(ErrorText);
		If YAxLogging.Enabled() Then
			StandardProcessing = False; // If logging is enabled the application can be closed quietly, otherwise the problem must be shown to the user.
		EndIf;
		
		Return;
	EndIf;
	
	CurrentState = YAxTestExecutionStateInternal.CurrentState();
	
	If CurrentStage = Undefined Or CurrentState = Undefined
		Or CurrentState.Handler = Undefined Then
		ResetExecutionState();
		Return;
	EndIf;
	
	If YAxTestExecutionStateInternal.IsLooping() Then
		// The loop flag is reset in YAxTestExecutionStateInternal.SetStageStateValue (see there).
		// If the flag is still set, the state was not refreshed when saving or moving to the next stage.
		ErrorText = "Loop detected while handling a global error, further operation of YAxUnit is aborted";
		YAxCommon.MessageToUser(ErrorText);
		YAxLogging.Error(ErrorText);
		ResetExecutionState();
		Return;
	EndIf;
	
	CurrentState.Error = ErrorDetails;
	
	If CurrentStage = YAxFactory.RunStages().TestLoading Or CurrentStage = YAxFactory.RunStages().TestsExecution Then
		StandardProcessing = False;
		// Break the stack in case of one more error
		YAxAsyncProcessingInternalClient.DeferredCall("YAxRecoverAfterGlobalError");
	Else
		ResetExecutionState();
	EndIf;
	
EndProcedure

#EndRegion

#Region Private

Function TemporaryModuleDescription() Export
	
	Description = New Structure;
	Description.Insert("Text", "");
	Description.Insert("ModuleName", "");
	Description.Insert("ManagedClient", False);
	Description.Insert("OrdinaryClient", False);
	Description.Insert("Server", False);
	
	Return Description;
	
EndFunction

Function ExecutionParams() Export
	
	Params = YAxAsyncProcessingInternalClient.AsyncProcessingChain();
	Params.IsMainExecutionChain = True;
	
	Params.Insert("LaunchArguments");
	Params.Insert("LaunchParameters");
	Params.Insert("ExecutableTestModules");
	Params.Insert("TestResults");
	
	Return Params;
	
EndFunction

Function TemporaryModuleTestsParams(LaunchSettings, ModuleDescription, MethodNames)
	
	Params = ExecutionParams();
	Params.LaunchParameters = LaunchSettings;
	Params.Insert("MethodNames", MethodNames);
	Params.Insert("ModuleDescription", ModuleDescription);
	Params.Insert("ExternalDataProcessorName", "");
	
	Return Params;
	
EndFunction

#Region ActionChainHandlers

Procedure ErrorHandler(ErrorDetails, StandardProcessing, AdditionalParams) Export
	
	YAxLogging.Error("Notification handler error", ErrorDetails);
	
EndProcedure

Procedure LoadParametersHandler(PreviousResult, AdditionalParams) Export
	
	YAxLogging.Info("Loading launch parameters");
	Handler = YAxAsyncProcessingInternalClient.NextHandler(AdditionalParams);
	YAxLaunchParametersInternal.LaunchParameters(AdditionalParams.LaunchArguments, Handler);
	
EndProcedure

Procedure AnalyzeLaunchParametersHandler(LaunchSettings, AdditionalParams) Export
	
	YAxLogging.Info("Analyzing launch parameters");
	
	If Not LaunchSettings.RunUnitTests Then
		Return;
	EndIf;
	
	AdditionalParams.LaunchParameters = LaunchSettings;
	YAxAsyncProcessingInternalClient.CallNextHandler(AdditionalParams);
	
EndProcedure

Procedure InitializationHandler(PreviousResult, AdditionalParams) Export
	
	YAxLogging.Info("Initialization");
	PerformInitialization(AdditionalParams.LaunchParameters);
	YAxAsyncProcessingInternalClient.CallNextHandler(AdditionalParams);
	
EndProcedure

Procedure LoadRegisteredTestsHandler(PreviousResult, AdditionalParams) Export
	
	If YAxContextInternal.CurrentRunStage() <> YAxFactory.RunStages().TestLoading Then
		YAxContextInternal.SetCurrentRunStage(YAxFactory.RunStages().TestLoading);
		// Break the call stack chain to handle critical errors correctly
		YAxAsyncProcessingInternalClient.DeferredCall("YAxDeferredRunTestExecutionHandler");
		Return;
	EndIf;
	
	YAxLogging.Info("Loading test scenarios");
	
	Cancel = False;
	YAxEventsInternal.BeforeScenariosReading(Cancel);
	
	If Cancel Then
		TestModules = New Array;
	Else
		TestModules = YAxReaderInternalClient.LoadTests(AdditionalParams.LaunchParameters);
		YAxEventsInternal.AfterScenariosReading(TestModules);
	EndIf;
	
	YAxAsyncProcessingInternalClient.CallNextHandler(AdditionalParams, TestModules);
	
EndProcedure

Procedure BuildExecutableTestsHandler(TestModules, AdditionalParams) Export
	
	ExecutableTestModules = New Array;
	
	For Each TestModule In TestModules Do
		ExecutableTestModule = YAxRunnerInternalClientServer.ExecutableTestModule(TestModule);
		ExecutableTestModules.Add(ExecutableTestModule);
	EndDo;
	
	AdditionalParams.ExecutableTestModules = ExecutableTestModules;
	YAxAsyncProcessingInternalClient.CallNextHandler(AdditionalParams, ExecutableTestModules);
	
EndProcedure

Procedure AfterExecutableTestSetsBuiltHandler(PreviousResult, AdditionalParams) Export
	
	YAxEventsInternal.AfterExecutableTestSuitesFormation(AdditionalParams.ExecutableTestModules);
	YAxRunnerInternalServerCall.SaveTestScenarioInfo(AdditionalParams.ExecutableTestModules);
	
	YAxAsyncProcessingInternalClient.CallNextHandler(AdditionalParams);
	
EndProcedure

Procedure ResolveDependenciesHandler(PreviousResult, AdditionalParams) Export
	
	YAxLogging.Info("Resolving dependencies");
	YAxContextInternal.SetCurrentRunStage(YAxFactory.RunStages().DependencyResolution);
	Handler = YAxAsyncProcessingInternalClient.NextHandler(AdditionalParams);
	
	YAxDependenciesInternalClient.ResolveDependencies(AdditionalParams.ExecutableTestModules, Handler);
	
EndProcedure

Procedure CheckDeferredTestRunHandler(PreviousResult, AdditionalParams) Export
	
	If YAxContext.EngineOptions().DeferredTestRun Then
		YAxAsyncProcessingInternalClient.DeferredCall("YAxDeferredRunNextTestExecutionHandler");
	Else
		YAxAsyncProcessingInternalClient.CallNextHandler(AdditionalParams);
	EndIf;
	
EndProcedure

Procedure RunTestingHandler(PreviousResult, AdditionalParams) Export
	
	Cancel = False;
	If YAxContextInternal.CurrentRunStage() <> YAxFactory.RunStages().TestsExecution Then
		YAxLogging.Info("Running test scenarios");
		YAxContextInternal.SetCurrentRunStage(YAxFactory.RunStages().TestsExecution);
		YAxEventsInternal.BeforeTestsExecution(AdditionalParams.ExecutableTestModules, Cancel);
		InitializeExecutionState();
	EndIf;
	
	State = CurrentExecutionState();
	
	Skip = State.CurrentModule <> Undefined;
	ContinueExecution = False;
	
	If Not Cancel Then
		
		For Each TestModule In AdditionalParams.ExecutableTestModules Do
			
			If Skip Then
				If TestModule.Metadata.Name = State.CurrentModule Then
					Skip = False;
					ContinueExecution = True;
				Else
					Continue;
				EndIf;
			Else
				State.CurrentModule = TestModule.Metadata.Name;
			EndIf;
			
			ModuleRunResults = RunModuleTests(TestModule, ContinueExecution);
			State.TestResults.Add(ModuleRunResults);
			
			If ContinueExecution Then
				ContinueExecution = False;
				ResetModuleTestingState();
			EndIf;
			
		EndDo;
		
		YAxEventsInternal.AfterTestsExecution(State.TestResults);
		
	EndIf;
	
	AdditionalParams.TestResults = State.TestResults;
	YAxAsyncProcessingInternalClient.CallNextHandler(AdditionalParams, State.TestResults);
	
EndProcedure

Procedure SaveReportHandler(PreviousResult, AdditionalParams) Export
	
	YAxContextInternal.SetCurrentRunStage(YAxFactory.RunStages().ReportGeneration);
	If ValueIsFilled(AdditionalParams.LaunchParameters.reportPath)
		Or AdditionalParams.LaunchParameters.reports.Count() > 0 Then

		YAxLogging.Info("Building the testing report");
		Handler = YAxAsyncProcessingInternalClient.NextHandler(AdditionalParams);
		YAxReportInternal.GenerateReport(AdditionalParams.TestResults, AdditionalParams.LaunchParameters, Handler);

	Else
		
		YAxAsyncProcessingInternalClient.CallNextHandler(AdditionalParams);
		
	EndIf;
	
EndProcedure

Procedure SaveReturnCodeHandler(PreviousResult, AdditionalParams) Export
	
	WriteReturnCode(AdditionalParams.TestResults, AdditionalParams.LaunchParameters);
	YAxAsyncProcessingInternalClient.CallNextHandler(AdditionalParams);
	
EndProcedure

Procedure FinishHandler(PreviousResult, AdditionalParams) Export
	
	YAxLogging.Info("YAxUnit shutdown");
	LaunchParams = AdditionalParams.LaunchParameters;
	
	ResetExecutionState();
	
	If LaunchParams.showReport Then
		ShowReport(AdditionalParams.TestResults, LaunchParams);
	ElsIf LaunchParams.CloseAfterTests Then
		Terminate(False);
	EndIf;
	
EndProcedure

Procedure ConnectComponentsHandler(PreviousResult, AdditionalParams) Export
	
	If AdditionalParams.LaunchParameters.ConnectExternalComponents Then
		YAxLogging.Info("Connecting add-ins");
		Handler = YAxAsyncProcessingInternalClient.NextHandler(AdditionalParams);
		YAxComponentsInternalClient.InstallComponentsSilently(Handler);
	Else
		YAxAsyncProcessingInternalClient.CallNextHandler(AdditionalParams);
	EndIf;
	
EndProcedure

Procedure HandleError(ErrorText) Export
	Raise ErrorText;
EndProcedure

Procedure CreateExternalDataProcessorHandler(PreviousResult, Params) Export
	
	YAxLogging.Info("Creating an external data processor");
	Params.NameExternalDataProcessor = YAxRunnerInternalServerCall.CreateExternalDataProcessor(Params.ModuleDescription);
	YAxAsyncProcessingInternalClient.CallNextHandler(Params);
	
EndProcedure

Procedure LoadExternalDataProcessorTestsHandler(PreviousResult, Params) Export
	
	YAxFilteringInternal.SetContext(New Structure("filter", New Structure("tests", Params.MethodNames)));
	
	TestModules = New Array;
	
	If Params.ModuleDescription.Server Then
		Scenarios = YAxRunnerInternalServerCall.ExternalDataProcessorScenarios(Params.NameExternalDataProcessor, Params.ModuleDescription);
		TestModules.Add(Scenarios);
	ElsIf Params.ModuleDescription.OrdinaryClient Or Params.ModuleDescription.ManagedClient Then
		Scenarios = YAxRunnerInternalClientServer.ExternalDataProcessorScenarios(Params.NameExternalDataProcessor, Params.ModuleDescription);
		TestModules.Add(Scenarios);
	EndIf;
	
	YAxAsyncProcessingInternalClient.CallNextHandler(Params, TestModules);
	
EndProcedure

Procedure ConnectToExternalControlServerHandler(PreviousResult, Params) Export
	
	ConnectionParams = Params.LaunchParameters.rpc;
	If ValueIsFilled(ConnectionParams) And YAxCollections.StructureValue(ConnectionParams, "enable") Then
		YAxExternalTestRunInternalClient.ConnectToServer(ConnectionParams);
	EndIf;
	
	YAxAsyncProcessingInternalClient.CallNextHandler(Params);
	
EndProcedure

#EndRegion

Procedure AddChainHandler(Params, MethodName)
	
	Handler = New NotifyDescription(MethodName, ThisObject, Params, "ErrorHandler", ThisObject);
	Params.Chain.Add(Handler);
	
EndProcedure

Procedure ShowReport(TestingResults, LaunchParams)
	
	Data = New Structure("TestResults, LaunchParameters", TestingResults, LaunchParams);
	DataAddress = PutToTempStorage(Data, New UUID());
	
	OpenForm("DataProcessor.YAxUnitTests.Form.Main", New Structure("StorageAddress", DataAddress));
	
EndProcedure

// Writes the return code.
// 
// Parameters:
//  TestingResults - Array of see YAxFactory.ExecutableTestModuleDescription
//  LaunchParams - see YAxFactory.LaunchParameters
Procedure WriteReturnCode(TestingResults, LaunchParams)
	
	Succeeded = True;
	
	If IsBlankString(LaunchParams.exitCode) Then
		Return;
	EndIf;
	
	YAxLogging.Info("Saving the return code to a file");
	For Each ModuleResult In TestingResults Do
		
		For Each SetResult In ModuleResult.TestSets Do
			
			If TestResultHasErrors(SetResult) Then
				Succeeded = False;
				Break;
			EndIf;
			
			For Each TestResult In SetResult.Tests Do
				
				If TestResultHasErrors(TestResult) Then
					Succeeded = False;
					Break;
				EndIf;
				
			EndDo;
			
			If Not Succeeded Then
				Break;
			EndIf;
			
		EndDo;
		
		If Not Succeeded Then
			Break;
		EndIf;
		
	EndDo;

#If WebClient Then
	Raise YAxExceptions.MethodNotAvailable("YAxRunnerInternalClient.WriteReturnCode");
#Else
	Writer = New TextWriter(LaunchParams.exitCode, "UTF-8");
	Writer.WriteLine(?(Succeeded, 0, 1));
	Writer.Close();
#EndIf

EndProcedure

Function TestResultHasErrors(Test)
	Result = False;
	
	If Not ValueIsFilled(Test.Errors) Then
		Return Result;
	EndIf;
	
	SkipErrorType = YAxFactoryInternal.ErrorTypes().Skipped;
	For Each ErrorDescription In Test.Errors Do
		If ErrorDescription.ErrorType <> SkipErrorType Then
			Result = True;
			Break;
		EndIf;
	EndDo;
	
	Return Result;
EndFunction

Procedure PerformInitialization(LaunchSettings)
	
	YAxLogging.Info("Initialization");
	EngineOptions = YAxEventsInternal.SetupEngineOptions();
	YAxContextInternal.SetupContext(LaunchSettings, EngineOptions);
	YAxEventsInternal.Initialize(LaunchSettings);
	
	// Save the settings again to pass them to the server
	YAxContextInternal.SetGlobalExecutionSettings(YAxContextInternal.GlobalExecutionSettings());
	YAxEventsInternal.AfterInitialization();
	
EndProcedure

Function RunModuleTests(TestModule, ContinueExecution)
	
	ModuleMetadata = TestModule.Metadata;
	YAxLogging.Info(StrTemplate("Running tests of module `%1.%2`", ModuleMetadata.Extension, ModuleMetadata.Name));
	
	Sets = TestSetsByContexts(TestModule);
	
	LightweightTestModule = YAxCollections.CopyStructure(TestModule);
	LightweightTestModule.TestSets = New Array();
	
	ClientTestResults = Undefined;
	ServerTestResults = Undefined;
	
	If ValueIsFilled(Sets.ClientTests) Then
		ClientTestResults = RunModuleClientTests(Sets.ClientTests, LightweightTestModule, ContinueExecution);
	EndIf;
	
	If ValueIsFilled(Sets.ServerTests) Then
		ServerTestResults = RunModuleServerTests(Sets.ServerTests, LightweightTestModule, ContinueExecution);
	EndIf;
	
	If ValueIsFilled(ClientTestResults) Then
		Results = ClientTestResults;
	Else
		Results = New Array();
	EndIf;
	
	If ValueIsFilled(ServerTestResults) Then
		YAxCollections.AppendArray(Results, ServerTestResults);
	EndIf;
	
	YAxCollections.AppendArray(Results, Sets.SkippedItems);
	
	LightweightTestModule.TestSets = Results;
	
	Return LightweightTestModule;
	
EndFunction

Function RunModuleClientTests(Sets, TestModule, ContinueExecution)
	
	State = CurrentExecutionState();
	
	If ContinueExecution And State.ClientTests_Done Then
		Return State.ClientTests_Result;
	EndIf;
	
	LastError = YAxTestExecutionStateInternal.LastStageError();
	Results = YAxRunnerInternalClientServer.RunTestSetGroup(Sets,
																			 TestModule,
																			 ContinueExecution,
																			 LastError);
	State.ClientTests_Done = True;
	State.ClientTests_Result = Results;
	
	Return Results;
	
EndFunction

Function RunModuleServerTests(Sets, TestModule, ContinueExecution)
	
	State = CurrentExecutionState();
	
	If ContinueExecution And State.ServerTests_Done Then
		Return State.ServerTests_Result;
	EndIf;
	
	LastError = YAxTestExecutionStateInternal.LastStageError();
	TestModuleId = YAxRunnerInternalClientServer.TestModuleId(TestModule);
	Results = YAxRunnerInternalServerCall.RunTestSetGroup(Sets,
																	   TestModuleId,
																	   ContinueExecution,
																	   LastError);
	YAxLoggingInternal.OutputServerMessages();
	
	State.ServerTests_Done = True;
	State.ServerTests_Result = Results;
	
	Return Results;
	
EndFunction

Function TestSetsByContexts(TestModule)
	
	ExecutionContexts = YAxFactory.ExecutionContexts();
	
	ClientSets = New Array();
	ServerSets = New Array();
	SkippedSets = New Array();
	
	For Each SetItem In TestModule.TestSets Do
		
		If Not SetItem.Run Then
			SkippedSets.Add(SetItem);
			Continue;
		EndIf;
		
		ExecutionMode = YAxFactoryInternal.ExecutionContext(SetItem.Mode);
		
		If ExecutionMode = ExecutionContexts.Client Then
			ClientSets.Add(SetItem);
		ElsIf ExecutionMode = ExecutionContexts.Server Then
			TestSetId = YAxRunnerInternalClientServer.TestSetId(TestModule, SetItem);
			ServerSets.Add(TestSetId);
		Else
			SkippedSets.Add(SetItem);
		EndIf;
		
	EndDo;
	
	Return New Structure("ServerTests, ClientTests, SkippedItems", ServerSets, ClientSets, SkippedSets);
	
EndFunction

Procedure InitializeExecutionState()
	
	YAxTestExecutionStateInternal.CurrentState().State = NewExecutionState();
	
EndProcedure

// New execution state.
// 
// Returns:
//  Structure - The new execution state:
// * TestResults - Array of Arbitrary - Testing results
// * CurrentModule - Undefined
// * ClientTests_Done - Boolean
// * ClientTests_Result - Undefined
// * ServerTests_Done - Boolean
// * ServerTests_Result - Undefined
Function NewExecutionState() Export
	
	State = New Structure;
	State.Insert("TestResults", New Array);
	State.Insert("CurrentModule", Undefined);
	State.Insert("ClientTests_Done", False);
	State.Insert("ClientTests_Result", Undefined);
	State.Insert("ServerTests_Done", False);
	State.Insert("ServerTests_Result", Undefined);
	
	Return State;
	
EndFunction

Procedure ResetModuleTestingState()
	
	State = YAxTestExecutionStateInternal.CurrentState().State;
	State.Insert("ClientTests_Done", False);
	State.Insert("ClientTests_Result", Undefined);
	State.Insert("ServerTests_Done", False);
	State.Insert("ServerTests_Result", Undefined);
	
EndProcedure

// Current execution state.
// 
// Returns:
//  see NewExecutionState
Function CurrentExecutionState() Export
	
	Return YAxTestExecutionStateInternal.CurrentState().State;
	
EndFunction

#EndRegion
