//©///////////////////////////////////////////////////////////////////////////©//
//
//  Copyright 2021-2026 BIA-Technologies Limited Liability Company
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
	
	Statuses = YAxFactory.TestExecutionStatuses();
	
	YAxTests
		.AddTest("ReportGenerationParameters")
		.AddTest("ReportStatus_AllStatuses")
			.WithParameters(Statuses.Success, "passed")
			.WithParameters(Statuses.Error, "failed")
			.WithParameters(Statuses.Broken, "failed")
			.WithParameters(Statuses.NotImplemented, "failed")
			.WithParameters(Statuses.Skipped, "skipped")
			.WithParameters(Statuses.Pending, "skipped")
			.WithParameters(Statuses.Running, "other")
		.AddTest("DescribeTest")
		.AddTest("Summary")
		.AddTest("Summary_EmptyRun")
		.AddTest("TestEntries")
		.AddTest("TestEntries_SuiteErrors")
		.AddTest("TestEntries_ModuleErrors")
		.AddTest("ReportData")
		.AddTest("ReportData_EmptyRun")
		.AddTest("DescribeTest_ErrorWithoutStack")
		.AddTest("TestEntries_SuiteErrorWithoutStack")
		.AddTest("ReportData_FullDataSet");
	
EndProcedure

Procedure ReportGenerationParameters() Export
	
	Parameters = YAxReportCTRFInternalClient.ReportGenerationParameters();
	
	YAxUnit.ExpectThat(Parameters)
		.Property("Formats")
		.HasLength(1)
		.HasProperty("ctrf");
	
	Format = Parameters.Formats.ctrf;
	YAxUnit.ExpectThat(Format, "ctrf format description")
		.Property("Id").Equal("ctrf")
		.Property("Presentation").Equal("CTRF (json)")
		.Property("DefaultFileName").Equal("ctrf-report.json")
		.Property("FileSelectionFilter").Equal("CTRF (*.json)|*.json")
		.Property("StandaloneReportRecording").IsFalse();
	
EndProcedure

// Tests the tabular mapping of all execution statuses to CTRF statuses:
//  Success→passed, Error→failed, Broken→failed, NotImplemented→failed,
//  Skipped→skipped, Pending→skipped, Running→other
Procedure ReportStatus_AllStatuses(Status, ExpectedStatus) Export
	
	ReportStatus = YAxReportCTRFInternalClient.ReportStatus(Status);
	
	YAxUnit.ExpectThat(ReportStatus, StrTemplate("Report status for the status `%1`", Status))
		.Equal(ExpectedStatus);
	
EndProcedure

// Tests building the test description for the CTRF report
Procedure DescribeTest() Export
	
	Statuses = YAxFactory.TestExecutionStatuses();
	
	// Basic check on a filled successful test
	Data = NewTestData(Statuses.Success);
	Description = YAxReportCTRFInternalClient.DescribeTest(Data.Test, Data.Set, Data.Module);
	
	YAxUnit.ExpectThat(Description, "Successful test description")
		.HasType("Map")
		.Property("name").Equal("TestTestCTRF")
		.Property("status").Equal("passed")
		.Property("duration").Equal(500)
		.Property("start").Equal(1000)
		.Property("suite").HasLength(2)
		.Property("suite[0]").Equal("TestModuleCTRF")
		.Property("suite[1]").Equal("TestSuiteCTRF")
		.NoProperty("rawStatus")
		.NoProperty("message")
		.NoProperty("trace")
		.NoProperty("tags");
	
	// Failed test: the message and the stack of the first error
	Data = NewTestData(Statuses.Error);
	Data.Test.Errors.Add(NewErrorDescription("Error message", "Error stack 1"));
	Data.Test.Errors.Add(NewErrorDescription("Second error", "Error stack 2"));
	Description = YAxReportCTRFInternalClient.DescribeTest(Data.Test, Data.Set, Data.Module);
	
	YAxUnit.ExpectThat(Description, "Failed test description")
		.Property("status").Equal("failed")
		.Property("message").Equal("Error message")
		.Property("trace").Equal("Error stack 1")
		.NoProperty("rawStatus");
	
	// Broken test: failed + rawStatus (not a 1:1 mapping)
	Data = NewTestData(Statuses.Broken);
	Data.Test.Errors.Add(NewErrorDescription("Check failed", "Broken test stack"));
	Description = YAxReportCTRFInternalClient.DescribeTest(Data.Test, Data.Set, Data.Module);
	
	YAxUnit.ExpectThat(Description, "Broken test description")
		.Property("status").Equal("failed")
		.Property("rawStatus").Equal("Broken")
		.Property("message").Equal("Check failed")
		.Property("trace").Equal("Broken test stack");
	
	// NotImplemented: failed + rawStatus
	Data = NewTestData(Statuses.NotImplemented);
	Description = YAxReportCTRFInternalClient.DescribeTest(Data.Test, Data.Set, Data.Module);
	
	YAxUnit.ExpectThat(Description, "Not implemented test description")
		.Property("status").Equal("failed")
		.Property("rawStatus").Equal("NotImplemented")
		.NoProperty("message")
		.NoProperty("trace");
	
	// Tags of the module/suite/test get into tags
	Data = NewTestData(Statuses.Success);
	Data.Test.Tags = YAxCollections.ValueToArray("TestTag");
	Data.Set.Tags = YAxCollections.ValueToArray("SuiteTag");
	Data.Module.Tags = YAxCollections.ValueToArray("ModuleTag");
	Description = YAxReportCTRFInternalClient.DescribeTest(Data.Test, Data.Set, Data.Module);
	
	YAxUnit.ExpectThat(Description, "Test description with tags")
		.Property("tags").HasLength(3)
		.Property("tags[0]").Equal("ModuleTag")
		.Property("tags[1]").Equal("SuiteTag")
		.Property("tags[2]").Equal("TestTag");
	
EndProcedure

// Tests the preliminary summary calculation over the run results.
// Tests with different start dates and durations, some of them have StartDate = 0:
//  * passed, StartDate = 62135596800000 + 1000, Duration = 500 (end 1500)
//  * failed, StartDate = 62135596800000 + 2000, Duration = 100 (end 2100)
//  * skipped, StartDate = 0 (no time)
//  * other, StartDate = 0 (no time)
// Expectation: start = 1000 (min of non-zero), stop = 2100 (max start + duration).
// Synthetic suite/module error entries produce failed entries without time.
Procedure Summary() Export
	
	Statuses = YAxFactory.TestExecutionStatuses();
	
	ExecutionResult = New Array;
	Module = TestData.TestModuleDescription("TestModuleCTRF");
	Suite = TestData.TestSetDescription(Module, "TestSuiteCTRF");
	
	AddTestToSuite(Module, Suite, "PassedTest", Statuses.Success, 62135596800000 + 1000, 500);
	AddTestToSuite(Module, Suite, "FailedTest", Statuses.Error, 62135596800000 + 2000, 100);
	AddTestToSuite(Module, Suite, "SkippedTest", Statuses.Skipped, 0, 10);
	AddTestToSuite(Module, Suite, "RunningTest", Statuses.Running, 0, 20);
	
	Module.TestSets.Add(Suite);
	ExecutionResult.Add(Module);
	
	Summary = YAxReportCTRFInternalClient.Summary(ExecutionResult);
	
	YAxUnit.ExpectThat(Summary, "Summary over four tests")
		.HasType("Structure")
		.Property("tests").Equal(4)
		.Property("passed").Equal(1)
		.Property("failed").Equal(1)
		.Property("skipped").Equal(1)
		.Property("other").Equal(1)
		.Property("pending").Equal(0)
		.Property("start").Equal(1000)
		.Property("stop").Equal(2100);
	
	// Module with a suite error and a module error: two synthetic failed entries without time
	ModuleWithError = TestData.TestModuleDescription("ModuleWithErrorCTRF");
	SuiteWithError = TestData.TestSetDescription(ModuleWithError,
		"SuiteWithErrorCTRF", "Suite presentation with an error");
	SuiteWithError.Mode = "Server";
	SuiteWithError.Errors.Add(NewErrorDescription("Suite error", "Suite error stack"));
	ModuleWithError.TestSets.Add(SuiteWithError);
	ModuleWithError.Errors.Add(NewErrorDescription("Module error", Undefined));
	ExecutionResult.Add(ModuleWithError);
	
	Summary = YAxReportCTRFInternalClient.Summary(ExecutionResult);
	
	YAxUnit.ExpectThat(Summary, "Summary with synthetic error entries")
		.Property("tests").Equal(6)
		.Property("passed").Equal(1)
		.Property("failed").Equal(3)
		.Property("skipped").Equal(1)
		.Property("other").Equal(1)
		.Property("start").Equal(1000)
		.Property("stop").Equal(2100);
	
EndProcedure

// Tests the summary for an empty run: all counters are zero, start = 0, stop = 0.
Procedure Summary_EmptyRun() Export
	
	Summary = YAxReportCTRFInternalClient.Summary(New Array);
	
	YAxUnit.ExpectThat(Summary, "Empty run summary")
		.Property("tests").Equal(0)
		.Property("passed").Equal(0)
		.Property("failed").Equal(0)
		.Property("pending").Equal(0)
		.Property("skipped").Equal(0)
		.Property("other").Equal(0)
		.Property("start").Equal(0)
		.Property("stop").Equal(0);
	
EndProcedure

// Tests the CTRF test entries produced by the streamed report writing over the execution results.
// One module, one suite, two tests with different statuses and times.
Procedure TestEntries() Export
	
	Statuses = YAxFactory.TestExecutionStatuses();
	
	ExecutionResult = New Array;
	Module = TestData.TestModuleDescription("TestModuleCTRF");
	Suite = TestData.TestSetDescription(Module, "TestSuiteCTRF");
	
	Test1 = TestData.TestDescription(Module, Suite);
	Test1.Name = "FirstTest";
	Test1.Status = Statuses.Success;
	Test1.StartDate = 62135596800000 + 1000; // Unix time 1000 ms
	Test1.Duration = 500;
	Suite.Tests.Add(Test1);
	
	Test2 = TestData.TestDescription(Module, Suite);
	Test2.Name = "SecondTest";
	Test2.Status = Statuses.Error;
	Test2.StartDate = 62135596800000 + 2000; // Unix time 2000 ms
	Test2.Duration = 100;
	Test2.Errors.Add(NewErrorDescription("Second test error", "Second test stack"));
	Suite.Tests.Add(Test2);
	
	Module.TestSets.Add(Suite);
	ExecutionResult.Add(Module);
	
	Tests = ReportTestEntries(ExecutionResult);
	
	YAxUnit.ExpectThat(Tests, "Test entries of a regular run")
		.HasType("Array")
		.HasLength(2);
	
	First = Tests[0];
	YAxUnit.ExpectThat(First, "First entry")
		.Property("name").Equal("FirstTest")
		.Property("status").Equal("passed")
		.Property("start").Equal(1000)
		.Property("duration").Equal(500)
		.Property("suite[0]").Equal("TestModuleCTRF")
		.Property("suite[1]").Equal("TestSuiteCTRF");
	
	Second = Tests[1];
	YAxUnit.ExpectThat(Second, "Second entry")
		.Property("name").Equal("SecondTest")
		.Property("status").Equal("failed")
		.Property("start").Equal(2000)
		.Property("duration").Equal(100)
		.Property("message").Equal("Second test error");
	
EndProcedure

// Tests the synthetic entry for a suite with errors and without tests:
// name = "Presentation [Mode]", suite = [module name], status = failed, duration = 0.
Procedure TestEntries_SuiteErrors() Export
	
	ExecutionResult = New Array;
	Module = TestData.TestModuleDescription("TestModuleCTRF");
	Suite = TestData.TestSetDescription(Module, "TestSuiteCTRF", "Suite presentation");
	Suite.Mode = "Server";
	Suite.Errors.Add(NewErrorDescription("Suite error", "Suite error stack"));
	Module.TestSets.Add(Suite);
	ExecutionResult.Add(Module);
	
	Tests = ReportTestEntries(ExecutionResult);
	
	YAxUnit.ExpectThat(Tests, "Run entries with a suite error")
		.HasLength(1);
	
	Entry = Tests[0];
	YAxUnit.ExpectThat(Entry, "Synthetic entry of a suite with an error")
		.Property("name").Equal("Suite presentation [Server]")
		.Property("status").Equal("failed")
		.Property("duration").Equal(0)
		.Property("message").Equal("Suite error")
		.Property("trace").Equal("Suite error stack")
		.Property("suite").HasLength(1)
		.Property("suite[0]").Equal("TestModuleCTRF")
		.NoProperty("start");
	
EndProcedure

// Tests the synthetic entry for a module with errors and without suites:
// suite is omitted (an empty array is forbidden by the CTRF MainDataCompositionSchema), status = failed, duration = 0.
Procedure TestEntries_ModuleErrors() Export
	
	ExecutionResult = New Array;
	Module = TestData.TestModuleDescription("TestModuleCTRF");
	Module.Errors.Add(NewErrorDescription("Module error", "Module error stack"));
	ExecutionResult.Add(Module);
	
	Tests = ReportTestEntries(ExecutionResult);
	
	YAxUnit.ExpectThat(Tests, "Run entries with a module error")
		.HasLength(1);
	
	Entry = Tests[0];
	YAxUnit.ExpectThat(Entry, "Synthetic entry of a module with an error")
		.Property("name").Equal("TestModuleCTRF")
		.Property("status").Equal("failed")
		.Property("duration").Equal(0)
		.Property("message").Equal("Module error")
		.Property("trace").Equal("Module error stack")
		.NoProperty("suite")
		.NoProperty("start");
	
EndProcedure

// Tests building the binary data of the CTRF report from the testing result.
// Checks the whole root structure of the document: reportFormat, specVersion, results.tool/summary/tests/environment,
// the correctness of the UTF-8 serialization of non-ASCII strings and the summary matching the number of tests.
Procedure ReportData() Export
	
	Statuses = YAxFactory.TestExecutionStatuses();
	
	ExecutionResult = New Array;
	Module = TestData.TestModuleDescription("TestModuleCTRF");
	Suite = TestData.TestSetDescription(Module, "TestSuiteCTRF");
	
	Test1 = TestData.TestDescription(Module, Suite);
	Test1.Name = "FirstTest";
	Test1.Status = Statuses.Success;
	Test1.StartDate = 62135596800000 + 1000; // Unix time 1000 ms
	Test1.Duration = 500;
	Suite.Tests.Add(Test1);
	
	Test2 = TestData.TestDescription(Module, Suite);
	Test2.Name = "SecondTest";
	Test2.Status = Statuses.Error;
	Test2.StartDate = 62135596800000 + 2000; // Unix time 2000 ms
	Test2.Duration = 100;
	Test2.Errors.Add(NewErrorDescription("Second test error", "Second test stack"));
	Suite.Tests.Add(Test2);
	
	Module.TestSets.Add(Suite);
	ExecutionResult.Add(Module);
	
	Data = YAxReportCTRFInternalClient.ReportData(ExecutionResult, Undefined);
	Document = ReadReportDocument(Data);
	
	YAxUnit.ExpectThat(Document, "CTRF report root")
		.Property("reportFormat").Equal("CTRF")
		.Property("specVersion").Equal("0.2.0")
		.Property("results").HasType("Structure");
	
	Results = Document.results;
	YAxUnit.ExpectThat(Results, "results section")
		.Property("tool").HasType("Structure")
		.Property("tool.name").Equal("YAxUnit")
		.Property("tool.version").Filled()
		.Property("summary").HasType("Structure")
		.Property("summary.tests").Equal(2)
		.Property("summary.passed").Equal(1)
		.Property("summary.failed").Equal(1)
		.Property("summary.start").Equal(1000)
		.Property("summary.stop").Equal(2100)
		.Property("tests").HasType("Array")
		.HasLength(2);
	
	// Non-ASCII strings pass serialization without distortion
	FirstTest = Results.tests[0];
	YAxUnit.ExpectThat(FirstTest, "First test entry")
		.Property("name").Equal("FirstTest")
		.Property("status").Equal("passed")
		.Property("duration").Equal(500)
		.Property("start").Equal(1000)
		.Property("suite").HasLength(2)
		.Property("suite[0]").Equal("TestModuleCTRF")
		.Property("suite[1]").Equal("TestSuiteCTRF");
	
	SecondTest = Results.tests[1];
	YAxUnit.ExpectThat(SecondTest, "Second test entry")
		.Property("name").Equal("SecondTest")
		.Property("status").Equal("failed")
		.Property("message").Equal("Second test error")
		.Property("trace").Equal("Second test stack");
	
	// The environment section is filled from the actual infobase environment (fields are not empty)
	Environment = YAxUnit.Environment();
	YAxUnit.ExpectThat(Results, "environment section with a filled environment")
		.Property("environment").HasType("Structure")
		.Property("environment.appName").Equal(Environment.Configuration)
		.Property("environment.osPlatform").Equal(Environment.ServerOperatingSystem);
	
EndProcedure

// Tests building the CTRF report for an empty run:
// summary.tests = 0, all counters are 0, start/stop = 0, tests is an empty array.
Procedure ReportData_EmptyRun() Export
	
	Data = YAxReportCTRFInternalClient.ReportData(New Array, Undefined);
	Document = ReadReportDocument(Data);
	
	YAxUnit.ExpectThat(Document, "CTRF report root of an empty run")
		.Property("reportFormat").Equal("CTRF")
		.Property("specVersion").Equal("0.2.0")
		.Property("results.tool.name").Equal("YAxUnit")
		.Property("results.summary.tests").Equal(0)
		.Property("results.summary.passed").Equal(0)
		.Property("results.summary.failed").Equal(0)
		.Property("results.summary.pending").Equal(0)
		.Property("results.summary.skipped").Equal(0)
		.Property("results.summary.other").Equal(0)
		.Property("results.summary.start").Equal(0)
		.Property("results.summary.stop").Equal(0)
		.Property("results.tests").HasLength(0)
		.Property("results.environment").HasType("Structure");
	
EndProcedure

// Tests the protection against an undefined error stack (the error is not an ErrorInfo, see YAxErrorRegistrationInternal.ErrorStack).
// Unfilled message/trace are optional CTRF fields; inserting Undefined produces a JSON null and breaks the strict MainDataCompositionSchema,
// so fields with unfilled values are not inserted at all.
Procedure DescribeTest_ErrorWithoutStack() Export
	
	Statuses = YAxFactory.TestExecutionStatuses();
	
	// Execution error without a stack: the message only
	Data = NewTestData(Statuses.Error);
	Data.Test.Errors.Add(NewErrorDescription("Error without a stack", Undefined));
	Description = YAxReportCTRFInternalClient.DescribeTest(Data.Test, Data.Set, Data.Module);
	
	YAxUnit.ExpectThat(Description, "Failed test description without a stack")
		.Property("status").Equal("failed")
		.Property("message").Equal("Error without a stack")
		.NoProperty("trace");
	
	// An error without a stack and without a message
	Data = NewTestData(Statuses.Error);
	Data.Test.Errors.Add(NewErrorDescription(Undefined, Undefined));
	Description = YAxReportCTRFInternalClient.DescribeTest(Data.Test, Data.Set, Data.Module);
	
	YAxUnit.ExpectThat(Description, "Failed test description without a message and a stack")
		.Property("status").Equal("failed")
		.NoProperty("message")
		.NoProperty("trace");
	
	// Serialization of an entry with an error without a stack does not produce a JSON null
	Data = NewTestData(Statuses.Error);
	Data.Test.Errors.Add(NewErrorDescription("Error without a stack", Undefined));
	Data.Set.Tests.Add(Data.Test);
	Data.Module.TestSets.Add(Data.Set);
	Document = ReadReportDocument(YAxReportCTRFInternalClient.ReportData(
		YAxCollections.ValueToArray(Data.Module), Undefined));
	
	YAxUnit.ExpectThat(Document.results.tests[0], "Serialized entry without a stack")
		.Property("status").Equal("failed")
		.Property("message").Equal("Error without a stack")
		.NoProperty("trace");
	
EndProcedure

// Tests the synthetic suite entry with an error without a stack: the trace field is not inserted.
Procedure TestEntries_SuiteErrorWithoutStack() Export
	
	ExecutionResult = New Array;
	Module = TestData.TestModuleDescription("TestModuleCTRF");
	Suite = TestData.TestSetDescription(Module, "TestSuiteCTRF", "Suite presentation");
	Suite.Mode = "Server";
	Suite.Errors.Add(NewErrorDescription("Suite error without a stack", Undefined));
	Module.TestSets.Add(Suite);
	ExecutionResult.Add(Module);
	
	Tests = ReportTestEntries(ExecutionResult);
	
	YAxUnit.ExpectThat(Tests, "Run entries with a suite error without a stack")
		.HasLength(1);
	
	YAxUnit.ExpectThat(Tests[0], "Synthetic suite entry with an error without a stack")
		.Property("status").Equal("failed")
		.Property("message").Equal("Suite error without a stack")
		.NoProperty("trace");
	
EndProcedure

// Tests building the CTRF report with a full set of data: all YAxUnit execution statuses,
// synthetic suite and module error entries, non-ASCII strings.
// The report file is written to a temporary file (see ReadReportDocument) and is suitable for external strict validation.
Procedure ReportData_FullDataSet() Export
	
	Statuses = YAxFactory.TestExecutionStatuses();
	ExecutionResult = New Array;
	
	// Module 1: all test statuses + a suite error
	Module1 = TestData.TestModuleDescription("AllStatusesModule");
	Suite1 = TestData.TestSetDescription(Module1, "AllStatusesSuite", "All statuses suite");
	Suite1.Mode = "Server";
	
	AddTestToSuite(Module1, Suite1, "TestPassed", Statuses.Success, 62135596801000, 100);
	AddTestToSuite(Module1, Suite1, "TestFailed", Statuses.Error, 62135596801200, 50, NewErrorDescription("Execution error", "Execution error stack"));
	AddTestToSuite(Module1, Suite1, "TestBroken", Statuses.Broken, 62135596801300, 20, NewErrorDescription("Check failed", "Broken test stack"));
	AddTestToSuite(Module1, Suite1, "TestSkipped", Statuses.Skipped, 0, 0, NewErrorDescription("Skip reason", Undefined));
	AddTestToSuite(Module1, Suite1, "TestNotImplemented", Statuses.NotImplemented, 0, 0);
	AddTestToSuite(Module1, Suite1, "TestPending", Statuses.Pending, 0, 0);
	
	Suite1.Errors.Add(NewErrorDescription("Suite error", "Suite error stack"));
	Module1.TestSets.Add(Suite1);
	ExecutionResult.Add(Module1);
	
	// Module 2: a module-level (loading) error, a synthetic entry without suite
	Module2 = TestData.TestModuleDescription("ModuleWithError");
	Module2.Errors.Add(NewErrorDescription("Module loading error", Undefined));
	ExecutionResult.Add(Module2);
	
	Data = YAxReportCTRFInternalClient.ReportData(ExecutionResult, Undefined);
	Document = ReadReportDocument(Data);
	Tests = Document.results.tests;
	
	YAxUnit.ExpectThat(Document.results.summary, "Full set summary")
		.Property("tests").Equal(8)
		.Property("passed").Equal(1)
		.Property("failed").Equal(5)
		.Property("skipped").Equal(2)
		.Property("other").Equal(0)
		.Property("start").Equal(1000);
	
	YAxUnit.ExpectThat(Tests[0], "Passed test entry")
		.Property("status").Equal("passed");
	YAxUnit.ExpectThat(Tests[1], "Failed test entry")
		.Property("status").Equal("failed")
		.Property("message").Equal("Execution error")
		.Property("trace").Equal("Execution error stack");
	YAxUnit.ExpectThat(Tests[2], "Broken test entry")
		.Property("status").Equal("failed")
		.Property("rawStatus").Equal("Broken");
	YAxUnit.ExpectThat(Tests[3], "Skipped test entry with a skip error")
		.Property("status").Equal("skipped")
		.NoProperty("message")
		.NoProperty("trace");
	YAxUnit.ExpectThat(Tests[4], "Not implemented test entry")
		.Property("status").Equal("failed")
		.Property("rawStatus").Equal("NotImplemented");
	YAxUnit.ExpectThat(Tests[5], "Pending test entry")
		.Property("status").Equal("skipped")
		.Property("rawStatus").Equal("Pending");
	YAxUnit.ExpectThat(Tests[6], "Synthetic suite error entry")
		.Property("status").Equal("failed")
		.Property("message").Equal("Suite error")
		.Property("trace").Equal("Suite error stack");
	YAxUnit.ExpectThat(Tests[7], "Synthetic module error entry")
		.Property("status").Equal("failed")
		.Property("message").Equal("Module loading error")
		.NoProperty("trace")
		.NoProperty("suite");
	
EndProcedure

#EndRegion

#Region Private

// Builds the test result data with the given status.
// StartDate = 62135596800000 + 1000 corresponds to the Unix time 1000 ms.
//
// Parameters:
//  Status - String - Test execution status, see YAxFactory.TestExecutionStatuses
//
// Returns:
//  Structure - with the properties:
//   * Module - see YAxFactory.ExecutableTestModuleDescription
//   * Set - see YAxFactory.ExecutableTestSetDescription
//   * Test - see YAxFactory.ExecutableTestDescription
Function NewTestData(Status)
	
	Module = TestData.TestModuleDescription("TestModuleCTRF");
	Suite = TestData.TestSetDescription(Module, "TestSuiteCTRF");
	Test = TestData.TestDescription(Module, Suite);
	
	Test.Name = "TestTestCTRF";
	Test.Status = Status;
	Test.StartDate = 62135596800000 + 1000; // Unix time 1000 ms
	Test.Duration = 500;
	
	Return New Structure("Module, Set, Test", Module, Suite, Test);
	
EndFunction

// Builds the test error description.
//
// Parameters:
//  Message - String, Undefined - Error message
//  Stack - String, Undefined - Error stack
//
// Returns:
//  see YAxFactoryInternal.OccurredErrorDescription
Function NewErrorDescription(Val Message, Val Stack)
	
	Error = YAxFactoryInternal.OccurredErrorDescription(Message);
	Error.Stack = Stack;
	
	Return Error;
	
EndFunction

// Adds a test with the given execution parameters to the suite.
//
// Parameters:
//  Module - see YAxFactory.ExecutableTestModuleDescription
//  Suite - see YAxFactory.ExecutableTestSetDescription
//  Name - String - Test name
//  Status - String - Execution status, see YAxFactory.TestExecutionStatuses
//  StartDate - Number - 1C timestamp in milliseconds since 0001-01-01 (62135596800000 + <Unix time in ms>) or 0
//  Duration - Number - Test duration in milliseconds
//  Error - see YAxFactoryInternal.OccurredErrorDescription, Undefined - Test error
Procedure AddTestToSuite(Val Module, Val Suite, Val Name, Val Status, Val StartDate, Val Duration, Val Error = Undefined)
	
	Test = TestData.TestDescription(Module, Suite);
	
	Test.Name = Name;
	Test.Status = Status;
	Test.StartDate = StartDate;
	Test.Duration = Duration;
	
	If Error <> Undefined Then
		Test.Errors.Add(Error);
	EndIf;
	
	Suite.Tests.Add(Test);
	
EndProcedure

// Extracts the test entries from the CTRF report built over the execution results.
// The report is written in a streaming manner and read through a temporary file, see ReadReportDocument.
//
// Parameters:
//  ExecutionResult - Array of see YAxFactory.ExecutableTestModuleDescription
//
// Returns:
//  Array of Structure - CTRF test entries, see YAxReportCTRFInternalClient.DescribeTest
Function ReportTestEntries(Val ExecutionResult)
	
	Document = ReadReportDocument(YAxReportCTRFInternalClient.ReportData(ExecutionResult, Undefined));
	
	Return Document.results.tests;
	
EndFunction

// Reads the JSON document from the binary report data.
//
// Parameters:
//  Data - BinaryData - CTRF report data
//
// Returns:
//  Structure - JSON document root (keys reportFormat, specVersion, results)
Function ReadReportDocument(Val Data)
	
	FileName = YAxUnit.TestData().NewTempFileName("json");
	Data.Write(FileName);
	
	Return YAxCommon.ValueFromJSON(YAxFiles.TextFileData(FileName));
	
EndFunction

#EndRegion
