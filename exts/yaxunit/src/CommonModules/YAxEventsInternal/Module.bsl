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

// NOTE ON EVENT NAMES.
// Every exported procedure of this module is an event name: its own name is passed
// as a string to CallEventHandlers() and is looked up by name in plugin modules and
// in test modules (ModuleMethodExists(ModuleName, EventName)). Renaming an event
// therefore changes a run-time contract that no static check validates.
// Event names are renamed in a single coordinated pass together with all plugin
// modules and test modules; until then they stay as they are.

#Region Internal

#Region Initialization

// Subscribing to this event allows you to:
// 
// * perform the basic configuration of launch parameters
// * this configuration can be overridden by launch parameters (a json settings file)
// * it may be useful when extending the engine capabilities with new configurable mechanisms
// * the handler can (and, more precisely, must) modify `LaunchParameters`
// 
// Parameters:
//  LaunchParameters - see YAxFactory.LaunchParameters
Procedure SetDefaultLaunchParameters(LaunchParameters) Export
	
	EventArgs = YAxCollections.ValueToArray(LaunchParameters);
	CallEventHandlers("SetDefaultLaunchParameters", "Initialization", EventArgs);
	
EndProcedure

// Called during the primary initialization of the global context.
// Used for the initial filling of the context, of the `ContextData` parameter
// Called both for the server and for the client
// 
// Parameters:
//  ContextData - Structure
Procedure InitializeContext(ContextData) Export
	
	EventArgs = YAxCollections.ValueToArray(ContextData);
	CallEventHandlers("InitializeContext", "Initialization", EventArgs);
	
EndProcedure

// Called after contexts are initialized and settings are loaded.
// Allows configuring various engine mechanisms.
// 
// Important: the `LaunchParameters` parameter must not be changed in this handler.
// 
// Parameters:
//  LaunchParameters - see YAxFactory.LaunchParameters
Procedure Initialize(LaunchParameters) Export
	
	EventArgs = YAxCollections.ValueToArray(LaunchParameters);
	CallEventHandlers("Initialize", "Initialization", EventArgs);
	
EndProcedure

Function SetupEngineOptions() Export
	
	EngineOptions = YAxFactory.EngineOptions();
	EventArgs = YAxCollections.ValueToArray(EngineOptions);
	CallEventHandlers("SetupEngineOptions", "Initialization", EventArgs);
	
	Return New FixedStructure(EngineOptions);
	
EndFunction

Procedure AfterInitialization() Export
	
	CallEventHandlers("AfterInitialization", "Initialization", New Array);
	
EndProcedure

// Called when collecting environment information on the client.
// Allows extending the environment description with custom data
// 
// Parameters:
//  EnvironmentDescription - see YAxFactory.NewEnvironmentDescription
Procedure CollectEnvironmentInfo(EnvironmentDescription) Export
	
	EventArgs = YAxCollections.ValueToArray(EnvironmentDescription);
	CallEventHandlers("CollectEnvironmentInfo", "Initialization", EventArgs);
	
EndProcedure

#EndRegion

#Region TestExecutionEvents

// Raises the "BeforeAllModuleTests" event
//
// Parameters:
//  TestModule - Arbitrary - Test common module, form or external data processor object
//  TestModuleDescription - see YAxFactoryInternal.TestModuleDescription
Procedure BeforeAllModuleTests(TestModule, TestModuleDescription) Export
	
	EventDescription = YAxFactoryInternal.TestExecutionEventDescription(TestModuleDescription);
	CallTestExecutionEventHandler(TestModule, "BeforeAllTests", EventDescription);
	
EndProcedure

// Raises the "BeforeTestSuite" event
//
// Parameters:
//  TestModule - Arbitrary - Test common module, form or external data processor object
//  TestModuleDescription - see YAxFactory.ExecutableTestModuleDescription
//  TestSet - see YAxFactory.ExecutableTestSetDescription
Procedure BeforeTestSuite(TestModule, TestModuleDescription, TestSet) Export
	
	EventDescription = YAxFactoryInternal.TestExecutionEventDescription(TestModuleDescription, TestSet);
	CallTestExecutionEventHandler(TestModule, "BeforeTestSuite", EventDescription);
	
EndProcedure

// Raises the "BeforeEachTest" event
//
// Parameters:
//  TestModule - Arbitrary - Test common module, form or external data processor object
//  TestModuleDescription - see YAxFactory.ExecutableTestModuleDescription
//  TestSet - see YAxFactory.ExecutableTestSetDescription
//  Test - see YAxFactory.ExecutableTestDescription
Procedure BeforeEachTest(TestModule, TestModuleDescription, TestSet, Test) Export
	
	YAxErrorRegistrationInternal.ClearErrorDetails();
	
	EventDescription = YAxFactoryInternal.TestExecutionEventDescription(TestModuleDescription, TestSet, Test);
	CallTestExecutionEventHandler(TestModule, "BeforeEachTest", EventDescription, "BeforeEachTest, BeforeTest");
	
EndProcedure

// Raises the "AfterEachTest" event
//
// Parameters:
//  TestModule - Arbitrary - Test common module, form or external data processor object
//  TestModuleDescription - see YAxFactory.ExecutableTestModuleDescription
//  TestSet - see YAxFactory.ExecutableTestSetDescription
//  Test - see YAxFactory.ExecutableTestDescription
Procedure AfterEachTest(TestModule, TestModuleDescription, TestSet, Test) Export
	
	EventDescription = YAxFactoryInternal.TestExecutionEventDescription(TestModuleDescription, TestSet, Test);
	CallTestExecutionEventHandler(TestModule, "AfterEachTest", EventDescription, "AfterEachTest, AfterTest");
	
EndProcedure

// Raises the "AfterTestSuite" event
//
// Parameters:
//  TestModule - Arbitrary - Test common module, form or external data processor object
//  TestModuleDescription - see YAxFactory.ExecutableTestModuleDescription
//  TestSet - see YAxFactory.ExecutableTestSetDescription
Procedure AfterTestSuite(TestModule, TestModuleDescription, TestSet) Export
	
	EventDescription = YAxFactoryInternal.TestExecutionEventDescription(TestModuleDescription, TestSet);
	CallTestExecutionEventHandler(TestModule, "AfterTestSuite", EventDescription);
	
EndProcedure

// Raises the "AfterAllModuleTests" event
//
// Parameters:
//  TestModule - Arbitrary - Test common module, form or external data processor object
//  TestModuleDescription - see YAxFactory.ExecutableTestModuleDescription
Procedure AfterAllModuleTests(TestModule, TestModuleDescription) Export
	
	EventDescription = YAxFactoryInternal.TestExecutionEventDescription(TestModuleDescription);
	CallTestExecutionEventHandler(TestModule, "AfterAllTests", EventDescription);
	
EndProcedure

// Before the tests are executed.
//
// Parameters:
//  ExecutableModules - Array of see YAxFactory.ExecutableTestModuleDescription
//  Cancel - Boolean - Refusal to load tests from the module
Procedure BeforeTestsExecution(ExecutableModules, Cancel) Export
	
	EventArgs = YAxCollections.ValueToArray(ExecutableModules, Cancel);
	CallEventHandlers("BeforeTestsExecution", "TestExecution", EventArgs);
	
	If EventArgs[1] Then
		Cancel = True;
		YAxLogging.Warning("Test scenarios execution canceled");
	EndIf;
	
EndProcedure

// After the tests are executed.
//
// Parameters:
//  TestingResult - Array of see YAxFactory.ExecutableTestModuleDescription
Procedure AfterTestsExecution(TestingResult) Export
	
	EventArgs = YAxCollections.ValueToArray(TestingResult);
	CallEventHandlers("AfterTestsExecution", "TestExecution", EventArgs);
	
EndProcedure

#EndRegion

#Region TestLoadingEvents

// Raises the "BeforeScenariosReading" event
// Called before the tests are loaded.
//  
// Parameters:
//  Cancel - Boolean - Refusal to load tests from the module
Procedure BeforeScenariosReading(Cancel) Export
	
	EventArgs = YAxCollections.ValueToArray(Cancel);
	CallEventHandlers("BeforeScenariosReading", "TestLoading", EventArgs);
	
	If EventArgs[0] Then
		Cancel = True;
		YAxLogging.Warning("Test scenarios loading canceled");
	EndIf;
	
EndProcedure

// Raises the "BeforeModuleScenariosReading" event
//  Called before the scenarios of a specific module are read (by calling the `ExecutableScenarios` method).
//  Allows configuring basic parameters before the module test settings are read.
//  
// Parameters:
//  ModuleMetadata - see YAxFactory.ModuleMetadataDescription
Procedure BeforeModuleScenariosReading(ModuleMetadata) Export
	
	EventArgs = YAxCollections.ValueToArray(ModuleMetadata);
	CallEventHandlers("BeforeModuleScenariosReading", "TestLoading", EventArgs);
	
EndProcedure

// After the module scenarios are read.
//  Allows configuring/processing the parameters of the loaded module test settings
// Parameters:
//  TestModuleDescription - see YAxFactoryInternal.TestModuleDescription
Procedure AfterModuleScenariosReading(TestModuleDescription) Export
	
	EventArgs = YAxCollections.ValueToArray(TestModuleDescription);
	CallEventHandlers("AfterModuleScenariosReading", "TestLoading", EventArgs);
	
EndProcedure

// Raises the "AfterScenariosReading" event
// Parameters:
//  Scenarios - Array of see YAxFactoryInternal.TestModuleDescription - A set of test module descriptions
Procedure AfterScenariosReading(Scenarios) Export
	
	EventArgs = YAxCollections.ValueToArray(Scenarios);
	CallEventHandlers("AfterScenariosReading", "TestLoading", EventArgs);
	
EndProcedure

// Raises the "AfterExecutableTestSuitesFormation" event
// Parameters:
//  ExecutableTestModules - Array of see YAxFactory.ExecutableTestModuleDescription - A set of executable sets
Procedure AfterExecutableTestSuitesFormation(ExecutableTestModules) Export
	
	EventArgs = YAxCollections.ValueToArray(ExecutableTestModules);
	CallEventHandlers("AfterExecutableTestSuitesFormation", "TestLoading", EventArgs);
	
EndProcedure

// Raises the "TestFiltering_ModuleCheck" event
//  Called while searching for test modules.
//  Allows filtering out "unnecessary" test modules
//  
// Parameters:
//  ModuleMetadata - see YAxFactory.ModuleMetadataDescription
//  Cancel - Boolean - Refusal to load tests from the module
Procedure TestFiltering_ModuleCheck(ModuleMetadata, Cancel) Export
	
	EventArgs = YAxCollections.ValueToArray(ModuleMetadata, Cancel);
	CallEventHandlers("TestFiltering_ModuleCheck", "TestLoading", EventArgs);
	
	If EventArgs[1] Then
		Cancel = True;
		YAxLogging.Debug(StrTemplate("Loading of module `%1` was rejected by an event handler", ModuleMetadata.Name));
	EndIf;
	
EndProcedure

#EndRegion

#EndRegion

#Region Private

Procedure CallTestExecutionEventHandler(TestModule, EventName, EventDescription, TestModuleHandlers = Undefined)
	
	EventArgs = YAxCollections.ValueToArray(EventDescription);
#If ThinClient Then
	RunServerHandling = True;
#ElsIf Client Then
	RunServerHandling = Not YAxEnvironment.IsFileInfobase();
#EndIf
	
	If IsBeforeEvent(EventName) Then
		
		Errors = CallEventHandlers(EventName, "TestExecution", EventArgs);
#If Client Then
		If RunServerHandling Then
			ServerErrors = CallServerExecutionEventHandling(EventName, EventDescription);
			YAxCollections.AppendArray(Errors, ServerErrors);
		EndIf;
#EndIf
		CallTestModuleHandlers(TestModule, EventName, EventDescription, TestModuleHandlers);
		
	Else
		
		CallTestModuleHandlers(TestModule, EventName, EventDescription, TestModuleHandlers);
		Errors = CallEventHandlers(EventName, "TestExecution", EventArgs);
#If Client Then
		If RunServerHandling Then
			ServerErrors = CallServerExecutionEventHandling(EventName, EventDescription);
			YAxCollections.AppendArray(Errors, ServerErrors);
		EndIf;
#EndIf
		
	EndIf;
	
	RegisterExecutionEventErrors(EventName, EventDescription, Errors);
	
EndProcedure

Function CallServerExecutionEventHandling(EventName, EventDescription)
	
	YAxLogging.Debug("Calling server handling of event " + EventName);
	EventArgs = New Array(4);
	EventArgs[0] = EventName;
	
	If EventDescription.Module <> Undefined Then
		EventArgs[1] = YAxRunnerInternalClientServer.TestModuleId(EventDescription.Module);
	EndIf;
	
	If EventDescription.Set <> Undefined Then
		EventArgs[2] = YAxRunnerInternalClientServer.TestSetId(EventDescription.Module, EventDescription.Set);
	EndIf;
	
	If EventDescription.Test <> Undefined Then
		EventArgs[3] = YAxRunnerInternalClientServer.TestId(EventDescription.Module, EventDescription.Set, EventDescription.Test);
	EndIf;
	
	Result = YAxMethodsInternal.CallConfigurationFunctionOnServer("YAxEventsInternal", "ServerExecutionEventHandling", EventArgs);
	YAxLogging.Debug("Server handling of event finished " + EventName);
	
	Return Result;
	
EndFunction

#If Server Then
Function ServerExecutionEventHandling(EventName,
									  ModuleId = Undefined,
									  TestSetId = Undefined,
									  TestId = Undefined) Export
	
	Storage = YAxRunnerInternalServer.ServerTestStorage();
	EventDescription = YAxFactoryInternal.TestExecutionEventDescription(Undefined);
	
	If ModuleId <> Undefined Then
		EventDescription.Module = Storage[ModuleId];
	EndIf;
	
	If TestSetId <> Undefined Then
		EventDescription.Set = Storage[TestSetId];
	EndIf;
	
	If TestId <> Undefined Then
		EventDescription.Test = Storage[TestId];
	EndIf;
	
	Result = CallEventHandlers(EventName, "TestExecution", YAxCollections.ValueToArray(EventDescription));
	
	Return Result;
	
EndFunction
#EndIf

Function CallEventHandlers(EventName, Subsystem, EventArgs) Export
	
	EventHandlersList = YAxPluginsInternal.EventHandlers(Subsystem);
	
	If IsAfterEvent(EventName) Then
		EventHandlersList = YAxCollections.ReverseOrder(EventHandlersList);
	EndIf;
	
	Errors = New Array();
	
	For Each ModuleName In EventHandlersList Do
		
		If YAxMethodsInternal.ModuleMethodExists(ModuleName, EventName) Then
			
			YAxLogging.Debug(StrTemplate("Handling event `%1` - `%2.%3`", EventName, ModuleName, EventName));
			ExecutionError = YAxMethodsInternal.ExecuteConfigurationMethodWithErrorHandling(ModuleName, EventName, EventArgs);
			If ExecutionError <> Undefined Then
				LogEventHandlingError(EventName, ExecutionError);
			EndIf;
			
			If ExecutionError <> Undefined Then
				Errors.Add(ExecutionError);
			EndIf;
			
		EndIf;
		
	EndDo;
	
	Return Errors;
	
EndFunction

Procedure CallTestModuleHandlers(TestModule, EventName, EventDescription, EventHandlers)
	
	EventHandlerName = OverriddenEventName(EventName);
	
	If ValueIsFilled(EventHandlerName) Then
		CallTestModuleHandler(TestModule, EventName, EventDescription, EventHandlerName, True);
	ElsIf Not ValueIsFilled(EventHandlers) Then
		CallTestModuleHandler(TestModule, EventName, EventDescription, EventName, False);
	Else
		For Each EventHandlerName In YAxStrings.SplitString(EventHandlers, ",") Do
			CallTestModuleHandler(TestModule, EventName, EventDescription, EventHandlerName, False);
		EndDo;
	EndIf;
	
EndProcedure

Procedure CallTestModuleHandler(TestModule, EventName, EventDescription, EventHandlerName, EventHandlerOverridden)
	
	HandlerParts = StrSplit(EventHandlerName, ".");
	If HandlerParts.Count() = 2 Then
		ModuleName = HandlerParts[0];
		MethodName = HandlerParts[1];
		ObjectPresentation = "CommonModule." + ModuleName;
	Else
		MethodName = EventHandlerName;
		ObjectPresentation = EventDescription.Module.Metadata.Type + "." + EventDescription.Module.Metadata.Name;
	EndIf;
	
	CallExternalHandler = ValueIsFilled(ModuleName) And StrCompare(EventDescription.Module.Metadata.Name, ModuleName) <> 0;
	
	If CallExternalHandler Then
		HandlerMethodExists = YAxMethodsInternal.ModuleMethodExists(ModuleName, MethodName);
	Else
		HandlerMethodExists = YAxMethodsInternal.ObjectMethodExists(TestModule, MethodName);
	EndIf;
	
	Errors = New Array();
	If HandlerMethodExists Then
		
		YAxLogging.Debug(StrTemplate("Handling event `%1` - `%2.%3`", EventName, ObjectPresentation, MethodName));
		
		If CallExternalHandler Then
			ExecutionError = YAxMethodsInternal.ExecuteConfigurationMethodWithErrorHandling(ModuleName, MethodName);
		Else
			ExecutionError = YAxMethodsInternal.ExecuteObjectMethodWithErrorHandling(TestModule, MethodName);
		EndIf;
		
		If ExecutionError <> Undefined Then
			LogEventHandlingError(EventName, ExecutionError);
			Errors.Add(ExecutionError);
		EndIf;
		
	ElsIf EventHandlerOverridden Then
		
		ExceptionText = StrTemplate("Handler of test module %1.%2 not found", ObjectPresentation, MethodName);
		Raise ExceptionText;
		
	EndIf;
	
	RegisterExecutionEventErrors(EventName, EventDescription, Errors);
	
EndProcedure

Procedure RegisterExecutionEventErrors(EventName, EventDescription, Errors)
	
	For Each ExecutionError In Errors Do
		YAxErrorRegistrationInternal.RegisterExecutionEventError(EventName, EventDescription, ExecutionError);
	EndDo;
	
EndProcedure

// Logs an event handler error taking its type into account:
// a test skip - as information, other errors - as an event handling error.
//
// Parameters:
//  EventName - String - name of the test execution event
//  ExecutionError - ErrorInfo - caught exception of the event handler
Procedure LogEventHandlingError(Val EventName, Val ExecutionError)
	
	If YAxErrorRegistrationInternal.IsSkipError(ExecutionError) Then
		YAxLogging.Info(StrTemplate("Test skipped (%1): %2", EventName, YAxErrorRegistrationInternal.SkipReason(ExecutionError)));
	Else
		YAxLogging.Error(YAxErrorRegistration.ErrorPresentation("Event handling error", ExecutionError));
	EndIf;
	
EndProcedure

Function OverriddenEventName(EventName)
	
	If IsBeforeEvent(EventName) Then
		Return YAxExecutionSettings.Before();
	ElsIf IsAfterEvent(EventName) Then
		Return YAxExecutionSettings.After();
	Else
		Return "";
	EndIf;
	
EndFunction

Function IsBeforeEvent(EventName)
	
	Return StrStartsWith(EventName, "Before");
	
EndFunction

Function IsAfterEvent(EventName)
	
	Return StrStartsWith(EventName, "After");
	
EndFunction

#EndRegion
