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

Procedure ExecutableScenarios() Export
	
	YAxTests.InTransaction(False)
		.AddTest("LoadTemporaryProcessorTests")
		.AddTest("TemporaryProcessorExecutableScenarios")
		.AddTest("RunTemporaryProcessorTests")
		.AddTest("TestSkipInBeforeTestEventHandler")
		.AddTest("SkipLoggingFromTestModuleHandler")
		.AddTest("ErrorLoggingFromTestModuleHandler");
	
EndProcedure

Procedure LoadTemporaryProcessorTests() Export
	
	Scenarios = ProcessorScenarios();
	
	YAxUnit.ExpectThat(Scenarios)
		.Filled()
		.Property("Metadata").Filled()
		.Property("Metadata.Server").IsTrue()
		.Property("Metadata.ManagedApplicationClient").IsFalse()
		.Property("Metadata.OrdinaryApplicationClient").IsFalse()
		.Property("TestSets").Filled()
		.Property("TestSets[0].Tests").Filled()
			.AnyItemHasPropertyWithValue("Name", "TestPassed")
			.AnyItemHasPropertyWithValue("Name", "TestFailed")
			.AnyItemHasPropertyWithValue("Name", "TestBroken");
	
EndProcedure

Procedure TemporaryProcessorExecutableScenarios() Export
	
	Scenarios = ProcessorScenarios();
	ExecutableScenarios = YAxRunnerInternalClientServer.ExecutableTestModule(Scenarios);
	YAxUnit.ExpectThat(ExecutableScenarios)
		.Filled()
		.Property("Metadata").Filled()
		.Property("Metadata.Server").IsTrue()
		.Property("Metadata.ManagedApplicationClient").IsFalse()
		.Property("Metadata.OrdinaryApplicationClient").IsFalse()
		.Property("TestSets").Filled()
		.Property("TestSets[0].Tests").Filled()
			.AnyItemHasPropertyWithValue("Name", "TestPassed")
			.AnyItemHasPropertyWithValue("Name", "TestFailed")
			.AnyItemHasPropertyWithValue("Name", "TestBroken");
	
EndProcedure

Procedure RunTemporaryProcessorTests() Export
	
	TestModule = YAxUnit.CurrentTestModuleDescription();
	Suite = YAxUnit.CurrentTestSuiteDescription();
	Test = YAxUnit.CurrentTestDescription();
	Scenarios = ProcessorScenarios();
	ExecutableScenarios = YAxRunnerInternalClientServer.ExecutableTestModule(Scenarios);
	TestExecutionStatuses = YAxFactory.TestExecutionStatuses();
	
	Result = YAxRunnerInternalClientServer.RunTestSetGroup(ExecutableScenarios.TestSets, ExecutableScenarios);
	
	YAxUnit.ExpectThat(Result)
		.Filled()
		.What(Result[0])
			.Property("Tests")
			.Property("Tests[0].Status").Equal(TestExecutionStatuses.Success)
			.Property("Tests[1].Status").Equal(TestExecutionStatuses.Error)
			.Property("Tests[2].Status").Equal(TestExecutionStatuses.Broken);
	
	YAxEventsInternal.BeforeEachTest(OM_TestExecutionProcessing, TestModule, Suite, Test);
	
EndProcedure

// The test checks that a YAxUnit.Skip() call in the `Before` test event handler
// is registered as a test skip rather than as an event handling error.
// See #686
Procedure TestSkipInBeforeTestEventHandler() Export
	
	ErrorTypes = YAxFactoryInternal.ErrorTypes();
	
	Test = New Structure("Errors, FullMethodName", New Array(), "Module.TestWithSkipInBeforeTest");
	Module = YAxFactory.ExecutableTestModuleDescription();
	EventDescription = YAxFactoryInternal.TestExecutionEventDescription(Module, Undefined, Test);
	
	YAxUnit.AddMessage("Message from the event handler");
	YAxErrorRegistrationInternal.RegisterExecutionEventError(
		"BeforeEachTest", EventDescription, TestSkipError());
	
	YAxUnit.ExpectThat(Test)
		.Property("Errors").HasLength(1)
		.Property("Errors[0].ErrorType").Equal(ErrorTypes.Skipped)
		.Property("Errors[0].Message").Contains("Skip in the event handler")
		// User messages and the test log must not be lost when the skip error data is built
		.Property("Errors[0].Log").HasLength(1)
		.Property("Errors[0].Log[0]").Contains("Message from the event handler");
	
EndProcedure

// Test A (issue #709): a test skip from a test module event handler (`BeforeEachTest`)
// is logged as information ("Test skipped (BeforeEachTest): <reason>"), not as an event handling error.
// The test status is "Skipped".
Procedure SkipLoggingFromTestModuleHandler() Export
	
	Run = RunProcessorTestsWithLog("DataProcessorWithSkip");
	TestExecutionStatuses = YAxFactory.TestExecutionStatuses();
	
	YAxUnit.ExpectThat(Run.Log, "Log of the run with a skip from the event handler")
		.Contains("Test skipped (BeforeEachTest)")
		.Contains("Skip reason")
		.DoesNotContain("[ERR]: Event handling error")
		.DoesNotContain("[Skip]");
	
	YAxUnit.ExpectThat(Run.Suite, "Test status on a skip from the event handler")
		.Filled()
		.Property("Tests[0].Status").Equal(TestExecutionStatuses.Skipped);
	
EndProcedure

// Test B (issue #709): a real error (not a skip) from a test module event handler
// is logged as an event handling error, the test status is "Broken" (execution error).
Procedure ErrorLoggingFromTestModuleHandler() Export
	
	Run = RunProcessorTestsWithLog("DataProcessorWithError");
	TestExecutionStatuses = YAxFactory.TestExecutionStatuses();
	
	YAxUnit.ExpectThat(Run.Log, "Log of the run with an error in the event handler")
		.Contains("[ERR]: Event handling error")
		.Contains("Error text")
		.DoesNotContain("Test skipped");
	
	YAxUnit.ExpectThat(Run.Suite, "Test status on an error in the event handler")
		.Filled()
		.Property("Tests[0].Status").Equal(TestExecutionStatuses.Broken);
	
EndProcedure

#EndRegion

#Region Private

// Runs the tests of a temporary data processor with file logging enabled and returns the log and the run result.
// After the nested run (including on an exception) restores the execution context of the current test
// and the logging context (following the pattern of see RunTemporaryProcessorTests).
//
// Parameters:
//  ProcessorKind - String - name of the function building the temporary data processor (DataProcessorWithSkip, DataProcessorWithError)
//
// Returns:
//  Structure:
//  * Log - String - text of the run log
//  * Suite - see YAxFactory.ExecutableTestSetDescription - suite with the execution results
Function RunProcessorTestsWithLog(ProcessorKind)
	
	TestModule = YAxUnit.CurrentTestModuleDescription();
	Suite = YAxUnit.CurrentTestSuiteDescription();
	Test = YAxUnit.CurrentTestDescription();
	
	OldParameters = YAxContextInternal.ContextValue("LoggingContext");
	LogFileName = SetLoggingContext();
	
	Try
		Suites = RunProcessorTests(ProcessorKind);
	Except
		YAxContextInternal.SetContextValue("LoggingContext", OldParameters);
		YAxEventsInternal.BeforeEachTest(OM_TestExecutionProcessing, TestModule, Suite, Test);
		Raise ErrorInfo();
	EndTry;
	
	LogText = "";
	If YAxFiles.Exists(LogFileName) Then
		LogText = YAxFiles.TextFileData(LogFileName);
	EndIf;
	
	YAxContextInternal.SetContextValue("LoggingContext", OldParameters);
	Try
		YAxFiles.DeleteTempFiles(YAxCollections.ValueToArray(LogFileName));
	Except
		// No actions required by the linter
	EndTry;
	
	YAxEventsInternal.BeforeEachTest(OM_TestExecutionProcessing, TestModule, Suite, Test);
	
	Return New Structure("Log, Suite", LogText, Suites[0]);
	
EndFunction

// Replaces the logging context: output to a temporary file, without the console.
//
// Returns:
//  String - temporary log file name
Function SetLoggingContext()
	
	LogFileName = GetTempFileName("log");
	
	LoggingContext = New Structure();
	LoggingContext.Insert("Enabled", True);
	LoggingContext.Insert("LogFile", LogFileName);
	LoggingContext.Insert("ConsoleOutput", False);
	LoggingContext.Insert("LogFileAvailableOnServer", True);
	LoggingContext.Insert("AccumulatedRecords", New Array());
	LoggingContext.Insert("TotalTestCount", 1);
	LoggingContext.Insert("ExecutedTestCount", 0);
	LoggingContext.Insert("LogLevel", 0);
	YAxContextInternal.SetContextValue("LoggingContext", LoggingContext);
	
	Return LogFileName;
	
EndFunction

// Runs the tests of a temporary data processor of the given kind and returns the suites with the results.
//
// Parameters:
//  ProcessorKind - String - name of the function building the temporary data processor
//
// Returns:
//  Array of see YAxFactory.ExecutableTestSetDescription
Function RunProcessorTests(ProcessorKind)
	
	Scenarios = ProcessorScenarios(ProcessorKind);
	ExecutableScenarios = YAxRunnerInternalClientServer.ExecutableTestModule(Scenarios);
	
	Return YAxRunnerInternalClientServer.RunTestSetGroup(ExecutableScenarios.TestSets, ExecutableScenarios);
	
EndFunction

// Returns the scenarios of a temporary data processor of the given kind.
//
// Parameters:
//  ProcessorKind - String - name of the function building the temporary data processor (DataProcessorWithSkip, DataProcessorWithError)
//
// Returns:
//  see YAxRunnerInternalClientServer.ExternalDataProcessorScenarios
Function ProcessorScenarios(ProcessorKind = "DataProcessor")
	
	ProcessorName = ProcessorNameByKind(ProcessorKind);
	YAxFilteringInternal.SetContext(New Structure("filter", New Structure));
	
	ModuleDescription = New Structure("Server, ManagedClient, OrdinaryClient", True, False, False);
	Return YAxRunnerInternalClientServer.ExternalDataProcessorScenarios(ProcessorName, ModuleDescription);
	
EndFunction

// Attaches a temporary data processor of the given kind.
//
// Parameters:
//  ProcessorKind - String - name of the function building the temporary data processor
//
// Returns:
//  String - name of the attached external data processor
Function ProcessorNameByKind(ProcessorKind)
	
	If ProcessorKind = "DataProcessorWithSkip" Then
		Return DataProcessorWithSkip();
	ElsIf ProcessorKind = "DataProcessorWithError" Then
		Return DataProcessorWithError();
	Else
		Return DataProcessor();
	EndIf;
	
EndFunction

Function DataProcessor()
	
	Text =
	"Procedure ExecutableScenarios() Export
	|
	|	YAxTests
	|		.AddTest(""TestPassed"")
	|		.AddTest(""TestFailed"")
	|		.AddTest(""TestBroken"")
	|	;
	|
	|EndProcedure
	|
	|Procedure TestPassed() Export
	|	YAxUnit.ExpectThat(1).Equal(1);
	|EndProcedure
	|
	|Procedure TestFailed() Export
	|	YAxUnit.ExpectThat(1).Equal(2);
	|EndProcedure
	|
	|Procedure TestBroken() Export
	|	YAxUnit.ExpectThat(1).MissingMethod(2);
	|EndProcedure
	|";
	
	Return CompileProcessor(Text, "OM_TestExecutionProcessing");
	
EndFunction

// Temporary data processor: the `BeforeEachTest` event handler skips the test (see issue #709).
Function DataProcessorWithSkip()
	
	Text =
	"Procedure ExecutableScenarios() Export
	|
	|	YAxTests
	|		.AddTest(""TestPassed"")
	|	;
	|
	|EndProcedure
	|
	|Procedure BeforeEachTest() Export
	|	YAxUnit.Skip(""Skip reason"");
	|EndProcedure
	|
	|Procedure TestPassed() Export
	|	YAxUnit.ExpectThat(1).Equal(1);
	|EndProcedure
	|";
	
	Return CompileProcessor(Text, "OM_TestExecutionProcessing_Skip");
	
EndFunction

// Temporary data processor: the `BeforeEachTest` event handler raises a regular exception.
Function DataProcessorWithError()
	
	Text =
	"Procedure ExecutableScenarios() Export
	|
	|	YAxTests
	|		.AddTest(""TestPassed"")
	|	;
	|
	|EndProcedure
	|
	|Procedure BeforeEachTest() Export
	|	Raise ""Error text"";
	|EndProcedure
	|
	|Procedure TestPassed() Export
	|	YAxUnit.ExpectThat(1).Equal(1);
	|EndProcedure
	|";
	
	Return CompileProcessor(Text, "OM_TestExecutionProcessing_Error");
	
EndFunction

// Compiles and attaches an external data processor with the given module text.
//
// Parameters:
//  Text - String - text of the data processor module
//  Name - String - name of the data processor being attached
//
// Returns:
//  String - name of the attached external data processor
Function CompileProcessor(Text, Name)
	
	Data = YAxExternalDataProcessorsInternalServer.CompileExternalDataProcessor(Text, Text, Text);
	
	Return ExternalDataProcessors.Connect(PutToTempStorage(Data), Name);
	
EndFunction

// Builds a test skip error similar to a YAxUnit.Skip() call in an event handler.
//
// Returns:
//  ErrorInfo
Function TestSkipError()
	
	Try
		YAxErrorRegistrationInternal.Skip("Skip in the event handler");
	Except
		Return ErrorInfo();
	EndTry;
	
	Raise "A test skip exception was expected";
	
EndFunction

#EndRegion
