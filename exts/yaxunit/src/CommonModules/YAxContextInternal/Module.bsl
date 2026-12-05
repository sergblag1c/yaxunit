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

// Performs the initial setup for working with the stored context.
//
// Parameters:
//  LaunchParameters - Structure - see YAxFactory.LaunchParameters
//  EngineOptions - Structure - see YAxFactory.EngineOptions
Procedure SetupContext(LaunchParameters, EngineOptions) Export
	
#If Not Client Then
	Raise "The `SetupContext` method must be called from the client only";
#Else
	YAxContextInternalClient.InitializeContext(LaunchParameters, EngineOptions);
	YAxContextInternalServerCall.InitializeContext(LaunchParameters, EngineOptions);
	RefreshReusableValues();
#EndIf
	
EndProcedure

// Event handler "InitializeContext". The name is part of the event contract: it must match
// the event name registered in YAxEventsInternal and in the handler subsystems.
//
// Parameters:
//  ContextData - Structure
Procedure InitializeContext(ContextData) Export
	
	ContextData.Insert(RunStageContextName(), YAxFactory.RunStages().Initialization);
	ContextData.Insert(GlobalExecutionSettingsName(), ContextData[LaunchParametersContextName()].settings);
	
EndProcedure

// Returns the stored context data.
// The server context and the client context exist separately, they are neither linked nor synchronized.
//
// Returns:
//  Structure - context data
Function ContextData() Export
	
#If Client Then
	Return YAxContextInternalClient.ContextData();
#Else
	//@skip-check constructor-function-return-section
	Return YAxContextInternalServerCall.ContextData();
#EndIf
	
EndFunction

// Returns the value of a nested context or of a nested context attribute.
//
// Parameters:
//  AttributeName - String - attribute/nested context name
//  GetFromServer - Boolean - get the value from the server context
//
// Returns:
//  Arbitrary - attribute/nested context value, or Undefined
Function ContextValue(AttributeName, GetFromServer = False) Export
	
#If Client Then
	If GetFromServer Then
		//@skip-check constructor-function-return-section
		Return YAxContextInternalServerCall.ContextValue(AttributeName);
	EndIf;
#EndIf
	
	ContextObject = ContextData();
	
	If ContextObject = Undefined Then
		Return Undefined;
	EndIf;
	
	KeyParts = StrSplit(AttributeName, ".");
	For Index = 0 To KeyParts.Count() - 2 Do
		ContextObject = ContextObject[KeyParts[Index]];
	EndDo;
	
	//@skip-check constructor-function-return-section
	Return YAxCollections.StructureValue(ContextObject, KeyParts[KeyParts.UBound()]);
	
EndFunction

// Sets the value of a nested context or of a nested context attribute.
//
// Parameters:
//  AttributeName - String - attribute/nested context name
//  AttributeValue - Arbitrary - new value of the attribute/nested context
//  SetOnServer - Boolean - also set it on the server
Procedure SetContextValue(AttributeName, AttributeValue, SetOnServer = False) Export
	
	ContextData = ContextData();
	
	ContextObject = ContextData;
	KeyParts = StrSplit(AttributeName, ".");
	For Index = 0 To KeyParts.Count() - 2 Do
		ContextObject = ContextObject[KeyParts[Index]];
	EndDo;
	
	ContextObject.Insert(KeyParts[KeyParts.UBound()], AttributeValue);
	
#If Not Server Then
	If SetOnServer Then
		YAxContextInternalServerCall.SetContextValue(AttributeName, AttributeValue);
	EndIf;
#EndIf
	
EndProcedure

// Sets several values of a nested context or of a nested context attribute.
//
// Parameters:
//  AttributeName - String - attribute/nested context name
//  Values - Arbitrary - values to set
//  SetOnServer - Boolean - also set them on the server
Procedure InsertContextValue(AttributeName, Values, SetOnServer = False) Export
	
#If Not Server Then
	If SetOnServer Then
		YAxContextInternalServerCall.InsertContextValue(AttributeName, Values);
		Return;
	EndIf;
#EndIf
	
	ContextData = ContextValue(AttributeName);
	
	For Each Element In Values Do
		ContextData.Insert(Element.Key, Element.Value);
	EndDo;
	
EndProcedure

// Returns a structure for storing the data used within a single test.
// The data lives within one test and is available in the `BeforeEachTest` and `AfterEachTest`
// event handlers. For example, created data can be put into the context to be released or deleted
// in the `AfterEachTest` handler.
//
// Parameters:
//  GetFromServer - Boolean - get the context from the server
//
// Returns:
//  Arbitrary - test context, or Undefined when called outside a test
Function TestContext(GetFromServer = False) Export
	
	//@skip-check constructor-function-return-section
	Return ContextValue(TestContextName(), GetFromServer);
	
EndFunction

// Returns a structure for storing the data used in the tests of a suite.
// The data lives within one test suite and is not synchronized between the client and the server.
// It is available in every test of the suite and in the `BeforeTestSuite`, `AfterTestSuite`,
// `BeforeEachTest` and `AfterEachTest` event handlers.
// For example, created data can be put into the context to be released or deleted in the
// `AfterEachTest` handler.
//
// Returns:
//  Arbitrary - test suite context, or Undefined when called outside a test suite
Function SuiteContext() Export
	
	//@skip-check constructor-function-return-section
	Return ContextValue(TestSuiteContextName());
	
EndFunction

// Returns a structure for storing the data used in the tests of a module.
// The data lives within one test module and is not synchronized between the client and the server.
// It is available in every test of the module and in the `AfterAllTests` event handler.
// For example, created data can be put into the context to be released or deleted in the
// `AfterAllTests` handler.
//
// Returns:
//  Arbitrary - test module context, or Undefined when called outside a test module
Function ModuleContext() Export
	
	//@skip-check constructor-function-return-section
	Return ContextValue(ModuleContextName());
	
EndFunction

Function GlobalExecutionSettings() Export
	
	Return ContextValue(GlobalExecutionSettingsName());
	
EndFunction

// Returns the internal context with the data of the check being executed.
//
// Returns:
//  Arbitrary - check context, or Undefined
Function CheckContext() Export
	
	//@skip-check constructor-function-return-section
	Return ContextValue(AssertionsContextName());
	
EndFunction

// Returns the internal context with the data required at the test loading stage.
//
// Returns:
//  Arbitrary - reader context, or Undefined
Function ReaderContext() Export
	
	//@skip-check constructor-function-return-section
	Return ContextValue(ReaderContextName());
	
EndFunction

// Returns the internal context with the data used by the test runner.
//
// Returns:
//  Arbitrary - execution context, see YAxFactoryInternal.NewExecutionContext
Function ExecutionContext() Export
	
	//@skip-check constructor-function-return-section
	Return ContextValue(ExecutionContextName());
	
EndFunction

// Returns the execution context of the current level.
//
// Returns:
//  Arbitrary - execution context of the current level, or Undefined. See
//  YAxFactory.ExecutableTestModuleDescription, YAxFactory.ExecutableTestSetDescription and
//  YAxFactory.ExecutableTestDescription
Function CurrentLevelExecutionContext() Export
	
	Levels = YAxFactory.ExecutionLevels();
	ExecutionContext = ExecutionContext();
	
	If ExecutionContext.Level = Levels.Module Then
		
		Return ExecutionContext.Module;
		
	ElsIf ExecutionContext.Level = Levels.TestSet Then
		
		Return ExecutionContext.Set;
		
	ElsIf ExecutionContext.Level = Levels.Test Then
		
		Return ExecutionContext.Test;
		
	Else
		
		Return Undefined;
		
	EndIf;
	
EndFunction

Function CurrentRunStage() Export
	
	Return ContextValue(RunStageContextName());
	
EndFunction

// Returns the current test run stage, read directly from the server context.
// Used by the global error handler: transferring the whole context there fails when a test
// has put a non-XDTO-serializable value (for example, a ValueTable used in assertions) into
// another context key.
//
// Returns:
//  String, Undefined - the current test run stage
Function CurrentRunStageFromServer() Export
	
	Return ContextValue(RunStageContextName(), True);
	
EndFunction

// Returns the launch parameters, see YAxFactory.LaunchParameters.
//
// Returns:
//  Structure, Undefined - launch parameters
Function LaunchParameters() Export
	
	Return ContextValue(LaunchParametersContextName());
	
EndFunction

// Returns the engine options, see YAxFactory.EngineOptions.
//
// Returns:
//  Structure, Undefined - engine options
Function EngineOptions() Export
	
	Return ContextValue(EngineOptionsContextName());
	
EndFunction

Function ContextDescription(LaunchParameters, EngineOptions) Export
	
	Description = New Structure;
	Description.Insert(EngineOptionsContextName(), EngineOptions);
	Description.Insert(LaunchParametersContextName(), LaunchParameters);
	Description.Insert(RunStageContextName(), YAxFactory.RunStages().Initialization);
	
	YAxEventsInternal.InitializeContext(Description);
	
	Return Description;
	
EndFunction

Procedure SetAssertionsContext(Val ContextData) Export
	
	SetContextValue(AssertionsContextName(), ContextData);
	
EndProcedure

Procedure SetTestSuiteContext() Export
	
	SetContextValue(TestSuiteContextName(), New Structure);
	
EndProcedure

Procedure SetModuleContext() Export
	
	SetContextValue(ModuleContextName(), New Structure);
	
EndProcedure

Procedure SetTestContext() Export
	
	SetContextValue(TestContextName(), New Structure);
	
EndProcedure

Procedure SetReaderContext(Val ContextData) Export
	
	SetContextValue(ReaderContextName(), ContextData, True);
	
EndProcedure

Procedure SetGlobalExecutionSettings(Val Settings) Export
	
	SetContextValue(GlobalExecutionSettingsName(), Settings, True);
	
EndProcedure

Procedure SetCurrentRunStage(RunStage) Export
	
	If Not YAxFactory.RunStages().Property(RunStage) Then
		Raise StrTemplate("An unknown test run stage was passed: `%1`", RunStage);
	EndIf;
	
	SetContextValue(RunStageContextName(), RunStage, True);
	
EndProcedure

Procedure DeleteContext() Export
	
#If Client Then
	YAxContextInternalClient.DeleteContext();
#EndIf
	YAxContextInternalServerCall.DeleteContext();
	
EndProcedure

Function IsTestRunStage() Export
	
	CurrentStage = CurrentRunStage();
	
	If CurrentStage = Undefined Then
		Return False;
	EndIf;
	
	Return CurrentStage = YAxFactory.RunStages().TestsExecution;
	
EndFunction

Function IsTestRegistrationStage() Export
	
	CurrentStage = CurrentRunStage();
	
	If CurrentStage = Undefined Then
		Return False;
	EndIf;
	
	Return CurrentStage = YAxFactory.RunStages().TestLoading;
	
EndFunction

#EndRegion

#Region Private

// The context name functions below return the keys of the stored context.

Function AssertionsContextName()
	
	Return "AssertionsContext";
	
EndFunction

Function TestSuiteContextName()
	
	Return "TestSuiteContext";
	
EndFunction

Function ModuleContextName()
	
	Return "ModuleContext";
	
EndFunction

Function TestContextName()
	
	Return "TestContext";
	
EndFunction

Function ReaderContextName()
	
	Return "ReaderContext";
	
EndFunction

Function GlobalExecutionSettingsName()
	
	Return "GlobalExecutionSettings";
	
EndFunction

Function ExecutionContextName() Export
	
	Return "ExecutionContext";
	
EndFunction

Function LaunchParametersContextName()
	
	Return "ContextLaunchParameters";
	
EndFunction

Function EngineOptionsContextName()
	
	Return "EngineOptionsContext";
	
EndFunction

Function RunStageContextName()
	
	Return "RunStageContext";
	
EndFunction

#EndRegion
