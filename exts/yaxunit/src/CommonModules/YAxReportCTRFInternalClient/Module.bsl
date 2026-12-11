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

// NOTE ON DYNAMIC NAMES.
// ReportGenerationParameters and ReportData form the report-generator plugin contract: YAxReportInternal
// calls them dynamically through the module value returned by YAxPluginsInternal.ReportGenerators(),
// so they are renamed together with every other generator module and with YAxReportInternal. The
// format-description keys follow YAxFactoryInternal.ReportFormatDescription (Id, FileSelectionFilter,
// DefaultFileName), the status keys follow YAxFactory.TestExecutionStatuses() and the environment keys
// follow YAxUnit.Environment().
//
// The whole module is excluded from the web client: WriteJSON is not available there, and the
// report itself is not supported in the web client anyway. YAxReportJUnitInternalClient is wrapped
// the same way.

#If NOT WebClient Then

#Region Internal

// Report generation parameters.
// Describes the report formats provided by the module.
//
// Returns:
//  Arbitrary - Report generator parameters
//
// Example:
//  Params = YAxReportCTRFInternalClient.ReportGenerationParameters();
//
Function ReportGenerationParameters() Export
	
	Params = YAxFactoryInternal.ReportGeneratorParameters();
	
	FormatDescription = YAxFactoryInternal.ReportFormatDescription("ctrf", "CTRF (json)");
	FormatDescription.DefaultFileName = "ctrf-report.json";
	FormatDescription.FileSelectionFilter = "CTRF (*.json)|*.json";
	Params.Formats.Insert(FormatDescription.Id, FormatDescription);
	
	Return Params;
	
EndFunction

// Generates a report in the CTRF (Common Test Report Format) version 0.2.0.
//
// Report structure (strict core):
//   reportFormat - String - always "CTRF"
//   specVersion - String - always "0.2.0"
//   results - Map of String, Arbitrary:
//      + tool - Map of String, Arbitrary - the tool description, {name, version}
//      + summary - Structure - the run summary
//      + tests - Array of Arbitrary - the test entries
//      + environment - optional section, only when the environment data is filled
//
// The report is written as a stream, without building a complete document in memory:
// the summary is computed by a preliminary pass (see Summary), then the report sections are written
// to the JSON stream while the results are traversed.
//
// Not supported in the web client.
//
// Parameters:
//  ExecutionResult - Array of Arbitrary - Test execution results
//  Format - Structure - Report format description
//
// Returns:
//  BinaryData - Report data
//
// Example:
//  Data = YAxReportCTRFInternalClient.ReportData(ExecutionResult, Format);
//
Function ReportData(Val ExecutionResult, Format) Export
	
	RunSummary = Summary(ExecutionResult);
	
	Stream = New MemoryStream();
	JSONWriter = New JSONWriter();
	JSONWriter.OpenStream(Stream, "UTF-8", False);
	
	WriteReportDocument(JSONWriter, ExecutionResult, RunSummary);
	
	JSONWriter.Close();
	
	Return Stream.CloseAndGetBinaryData();
	
EndFunction

// Converts a test execution status into a CTRF report test status.
//
// Parameters:
//  Status - String - Test execution status, see YAxFactory.TestExecutionStatuses
//
// Returns:
//  String - CTRF test status:
//   passed - the test passed (Success)
//   failed - the test failed (Error, Broken, NotImplemented)
//   skipped - the test was skipped (Skipped, Pending)
//   other - other statuses (Execution)
//
// Example:
//  Status = YAxReportCTRFInternalClient.ReportStatus(YAxFactory.TestExecutionStatuses().NotImplemented); // failed
//
Function ReportStatus(Val Status) Export
	
	Statuses = YAxFactory.TestExecutionStatuses();
	
	If Status = Statuses.Success Then
		ReportStatusValue = "passed";
	ElsIf Status = Statuses.Error Or Status = Statuses.Broken Or Status = Statuses.NotImplemented Then
		ReportStatusValue = "failed";
	ElsIf Status = Statuses.Skipped Or Status = Statuses.Pending Then
		ReportStatusValue = "skipped";
	Else
		ReportStatusValue = "other";
	EndIf;
	
	Return ReportStatusValue;
	
EndFunction

// Builds a CTRF report test description.
//
// Parameters:
//  TestResult - Structure - Test result
//  Suite - Structure - Test suite description
//  Module - Structure - Test module description
//
// Returns:
//  Map of String, Arbitrary - CTRF test description, the keys are strings:
//   * name - String - test name
//   * status - String - see ReportStatus
//   * duration - Number - test duration in milliseconds
//   * suite - Array of String - module and suite names
//   * rawStatus - String - the original YAxUnit status, only for statuses that do not map 1:1
//   * message - String - message of the first error, only for failed tests with a filled message
//   * trace - String - stack of the first error, only for failed tests with a filled stack
//   * start - Number - test start time in Unix milliseconds
//   * tags - Array of String - unique tags of the module, the suite and the test
//
// Example:
//  Description = YAxReportCTRFInternalClient.DescribeTest(TestResult, Suite, Module);
//
Function DescribeTest(TestResult, Suite, Module) Export
	
	EntryStatus = ReportStatus(TestResult.Status);
	
	Description = New Map;
	Description.Insert("name", TestResult.Name);
	Description.Insert("status", EntryStatus);
	Description.Insert("duration", TestResult.Duration);
	Description.Insert("suite", YAxCollections.ValueToArray(Module.Metadata.Name, Suite.Name));
	
	If HasRawStatus(TestResult.Status) Then
		Description.Insert("rawStatus", TestResult.Status);
	EndIf;
	
	If TestResult.Errors.Count() > 0 And EntryStatus <> "passed" And EntryStatus <> "skipped" Then
		
		InsertError(Description, TestResult.Errors[0]);
		
	EndIf;
	
	Tags = YAxReportInternalClientServer.UniqueTags(Module, Suite, TestResult);
	If Tags.Count() > 0 Then
		Description.Insert("tags", Tags);
	EndIf;
	
	If ValueIsFilled(TestResult.StartDate) Then
		Description.Insert("start", UnixTime(TestResult.StartDate));
	EndIf;
	
	Return Description;
	
EndFunction

// Builds the run summary from the execution results.
//
// Performs a preliminary pass over the results: accounts for the test statuses (see ReportStatus)
// and the synthetic failed entries of suite and module errors. Times are aggregated only over the
// tests with a filled start date; the synthetic entries carry no time.
//
// Parameters:
//  ExecutionResult - Array of Arbitrary - Test execution results
//
// Returns:
//  Structure - Run summary with the properties:
//   * tests - Number - number of report entries (tests plus synthetic error entries)
//   * passed - Number - number of tests with the passed status
//   * failed - Number - number of tests and synthetic entries with the failed status
//   * pending - Number - always 0, the status is not produced by YAxUnit statuses
//   * skipped - Number - number of tests with the skipped status
//   * other - Number - number of tests with the other status
//   * start - Number - the earliest test start time in Unix milliseconds, 0 when there is no data
//   * stop - Number - the latest test end time in Unix milliseconds, 0 when there is no data
//
// Example:
//  Summary = YAxReportCTRFInternalClient.Summary(ExecutionResult);
//
Function Summary(Val ExecutionResult) Export
	
	Counters = NewRunCounters();
	
	For Each Module In ExecutionResult Do
		
		For Each Suite In Module.TestSets Do
			
			For Each Test In Suite.Tests Do
				AccountTestResult(Counters, Test);
			EndDo;
			
			If Suite.Errors.Count() > 0 Then
				AccountSyntheticEntry(Counters);
			EndIf;
			
		EndDo;
		
		If Module.Errors.Count() > 0 Then
			AccountSyntheticEntry(Counters);
		EndIf;
		
	EndDo;
	
	Return Counters;
	
EndFunction

#EndRegion

#Region Private

// Builds the run summary counters for the preliminary pass.
//
// Returns:
//  Structure - with the properties:
//   * tests - Number - number of report entries
//   * passed - Number - number of entries with the passed status
//   * failed - Number - number of entries with the failed status
//   * pending - Number - number of entries with the pending status
//   * skipped - Number - number of entries with the skipped status
//   * other - Number - number of entries with the other status
//   * start - Number - the earliest test start time in Unix milliseconds
//   * stop - Number - the latest test end time in Unix milliseconds
//
Function NewRunCounters()
	
	Counters = New Structure;
	Counters.Insert("tests", 0);
	Counters.Insert("passed", 0);
	Counters.Insert("failed", 0);
	Counters.Insert("pending", 0);
	Counters.Insert("skipped", 0);
	Counters.Insert("other", 0);
	Counters.Insert("start", 0);
	Counters.Insert("stop", 0);
	
	Return Counters;
	
EndFunction

// Accounts for a test result in the run summary counters.
// Increments the total counter and the counter of the report entry status, aggregates the times:
// start - the earliest test start time, stop - the latest end time (start plus duration).
// Tests with an empty start date contribute no times.
//
// Parameters:
//  Counters - Structure - Run summary counters
//  Test - Structure - Test result
//
Procedure AccountTestResult(Val Counters, Val Test)
	
	EntryStatus = ReportStatus(Test.Status);
	
	Counters.tests = Counters.tests + 1;
	Counters[EntryStatus] = Counters[EntryStatus] + 1;
	
	If Test.StartDate > 0 Then
		
		TestStart = UnixTime(Test.StartDate);
		
		If Counters.start = 0 Or TestStart < Counters.start Then
			Counters.start = TestStart;
		EndIf;
		
		TestEnd = TestStart + Test.Duration;
		If TestEnd > Counters.stop Then
			Counters.stop = TestEnd;
		EndIf;
		
	EndIf;
	
EndProcedure

// Accounts for a synthetic suite/module error entry in the run summary counters.
// Synthetic entries always have the failed status and carry no time.
//
// Parameters:
//  Counters - Structure - Run summary counters
//
Procedure AccountSyntheticEntry(Val Counters)
	
	Counters.tests = Counters.tests + 1;
	Counters.failed = Counters.failed + 1;
	
EndProcedure

// Writes the root CTRF report document to the JSON stream.
// Fills only the fields of the strict core of the 0.2.0 specification: reportFormat, specVersion
// and the results object with the tool, summary, tests and optional environment sections.
//
// Parameters:
//  JSONWriter - JSONWriter - report writer
//  ExecutionResult - Array of Arbitrary - Test execution results
//  Summary - Structure - The precomputed run summary
//
Procedure WriteReportDocument(Val JSONWriter, Val ExecutionResult, Val Summary)
	
	JSONWriter.WriteStartObject();
	
	JSONWriter.WritePropertyName("reportFormat");
	JSONWriter.WriteValue("CTRF");
	
	JSONWriter.WritePropertyName("specVersion");
	JSONWriter.WriteValue("0.2.0");
	
	JSONWriter.WritePropertyName("results");
	
	JSONWriter.WriteStartObject();
	
	JSONWriter.WritePropertyName("tool");
	WriteTool(JSONWriter);
	
	JSONWriter.WritePropertyName("summary");
	WriteSummary(JSONWriter, Summary);
	
	JSONWriter.WritePropertyName("tests");
	WriteTests(JSONWriter, ExecutionResult);
	
	WriteEnvironment(JSONWriter);
	
	JSONWriter.WriteEndObject();
	
	JSONWriter.WriteEndObject();
	
EndProcedure

// Writes the tool section of the CTRF report: the name and the version of the test engine.
//
// Parameters:
//  JSONWriter - JSONWriter - report writer
//
Procedure WriteTool(Val JSONWriter)
	
	JSONWriter.WriteStartObject();
	
	JSONWriter.WritePropertyName("name");
	JSONWriter.WriteValue("YAxUnit");
	
	JSONWriter.WritePropertyName("version");
	JSONWriter.WriteValue(YAxUnit.Environment().TestEngineVersion);
	
	JSONWriter.WriteEndObject();
	
EndProcedure

// Writes the summary section of the CTRF report from the precomputed summary.
//
// Parameters:
//  JSONWriter - JSONWriter - report writer
//  Summary - Structure - The precomputed run summary
//
Procedure WriteSummary(Val JSONWriter, Val Summary)
	
	JSONWriter.WriteStartObject();
	
	For Each Pair In Summary Do
		
		JSONWriter.WritePropertyName(Pair.Key);
		JSONWriter.WriteValue(Summary[Pair.Key]);
		
	EndDo;
	
	JSONWriter.WriteEndObject();
	
EndProcedure

// Writes the tests array of the CTRF report from the execution results.
// Every test entry is written to the stream separately; the array of entries is not built in memory.
// An entry is built for each module, suite and test, see DescribeTest.
// A suite with non-empty Errors and a module with non-empty Errors produce synthetic entries with the
// failed status (a suite/module level error must not be lost in the report).
//
// Parameters:
//  JSONWriter - JSONWriter - report writer
//  ExecutionResult - Array of Arbitrary - Test execution results
//
Procedure WriteTests(Val JSONWriter, Val ExecutionResult)
	
	JSONWriter.WriteStartArray();
	
	For Each Module In ExecutionResult Do
		
		For Each Suite In Module.TestSets Do
			
			For Each Test In Suite.Tests Do
				WriteJSON(JSONWriter, DescribeTest(Test, Suite, Module));
			EndDo;
			
			If Suite.Errors.Count() > 0 Then
				WriteJSON(JSONWriter, DescribeSuiteError(Suite, Module));
			EndIf;
			
		EndDo;
		
		If Module.Errors.Count() > 0 Then
			WriteJSON(JSONWriter, DescribeModuleError(Module));
		EndIf;
		
	EndDo;
	
	JSONWriter.WriteEndArray();
	
EndProcedure

// Writes the optional environment section of the CTRF report.
// The section is written only when the environment data is filled, see EnvironmentSection.
//
// Parameters:
//  JSONWriter - JSONWriter - report writer
//
Procedure WriteEnvironment(Val JSONWriter)
	
	ReportEnvironment = EnvironmentSection();
	If ReportEnvironment <> Undefined Then
		
		JSONWriter.WritePropertyName("environment");
		WriteJSON(JSONWriter, ReportEnvironment);
		
	EndIf;
	
EndProcedure

// Determines whether the original YAxUnit status must be stored in the CTRF test description.
// It is stored for the statuses that do not map 1:1 to the CTRF statuses.
//
// Parameters:
//  Status - String - Test execution status, see YAxFactory.TestExecutionStatuses
//
// Returns:
//  Boolean - True when the status must be kept in rawStatus
//
Function HasRawStatus(Status)
	
	Statuses = YAxFactory.TestExecutionStatuses();
	
	Return Status = Statuses.Broken
		Or Status = Statuses.NotImplemented
		Or Status = Statuses.Pending
		Or Status = Statuses.Running;
	
EndFunction

// Converts a 1C timestamp into Unix time in milliseconds.
//
// Parameters:
//  Timestamp - Number - 1C timestamp in milliseconds since 0001-01-01
//
// Returns:
//  Number - Unix time in milliseconds (milliseconds since 1970-01-01), 0 for an empty timestamp
//
Function UnixTime(Timestamp)
	
	If Timestamp > 0 Then
		// 62135596800000 - the number of milliseconds from 0001-01-01 (the 1C epoch) to 1970-01-01 (the Unix epoch)
		EpochOffset = 62135596800000;
		Return Timestamp - EpochOffset;
	Else
		Return 0;
	EndIf;
	
EndFunction

// Builds a synthetic test entry for a suite with execution errors.
// Suite level errors are not represented in the CTRF model directly - a separate entry with the
// failed status is created for them so that run errors are not lost in the report.
//
// Parameters:
//  Suite - Structure - Test suite description
//  Module - Structure - Test module description
//
// Returns:
//  Map of String, Arbitrary - CTRF test entry, the keys are strings:
//   * name - String - suite presentation with the mode, "<Presentation> [<Mode>]"
//   * status - String - always "failed"
//   * duration - Number - always 0
//   * suite - Array of String - module name
//   * message - String - message of the first suite error, only when the message is filled
//   * trace - String - stack of the first suite error, only when the stack is filled
//
Function DescribeSuiteError(Suite, Module)
	
	Description = New Map;
	Description.Insert("name", StrTemplate("%1 [%2]", Suite.Presentation, Suite.Mode));
	Description.Insert("status", "failed");
	Description.Insert("duration", 0);
	Description.Insert("suite", YAxCollections.ValueToArray(Module.Metadata.Name));
	InsertError(Description, Suite.Errors[0]);
	
	Return Description;
	
EndFunction

// Builds a synthetic test entry for a module with execution errors.
// Module level errors are not represented in the CTRF model directly - a separate entry with the
// failed status is created for them. The suite property is omitted: an empty suite array is
// forbidden by the CTRF MainDataCompositionSchema, and the module has no parent level.
//
// Parameters:
//  Module - Structure - Test module description
//
// Returns:
//  Map of String, Arbitrary - CTRF test entry, the keys are strings:
//   * name - String - module name
//   * status - String - always "failed"
//   * duration - Number - always 0
//   * message - String - message of the first module error, only when the message is filled
//   * trace - String - stack of the first module error, only when the stack is filled
//
Function DescribeModuleError(Module)
	
	Description = New Map;
	Description.Insert("name", Module.Metadata.Name);
	Description.Insert("status", "failed");
	Description.Insert("duration", 0);
	InsertError(Description, Module.Errors[0]);
	
	Return Description;
	
EndFunction

// Adds the message and the stack of an error to a CTRF test entry.
// message and trace are optional fields of the strict CTRF MainDataCompositionSchema (the value must be a string),
// so empty values are not inserted: Undefined is serialized to JSON null and makes the report
// invalid. The error stack may be Undefined.
//
// Parameters:
//  Description - Map of String, Arbitrary - The CTRF test entry being built
//  Error - Structure - Occurred error description
//
Procedure InsertError(Val Description, Val Error)
	
	If ValueIsFilled(Error.Message) Then
		Description.Insert("message", Error.Message);
	EndIf;
	
	If ValueIsFilled(Error.Stack) Then
		Description.Insert("trace", Error.Stack);
	EndIf;
	
EndProcedure

// Builds the optional environment section of the CTRF report from the current environment data.
// Only non-empty fields are included: appName, appVersion, osPlatform; testEnvironment is not filled.
// Returns Undefined when all fields are empty - the section is omitted.
//
// Returns:
//  Map of String, Arbitrary, Undefined - environment section, the keys are strings:
//   * appName - String - configuration name
//   * appVersion - String - configuration version
//   * osPlatform - String - server operating system
//
Function EnvironmentSection()
	
	Environment = YAxUnit.Environment();
	
	Section = New Map;
	
	If ValueIsFilled(Environment.Configuration) Then
		Section.Insert("appName", Environment.Configuration);
	EndIf;
	
	If ValueIsFilled(Environment.ConfigurationVersion) Then
		Section.Insert("appVersion", Environment.ConfigurationVersion);
	EndIf;
	
	If ValueIsFilled(Environment.ServerOperatingSystem) Then
		Section.Insert("osPlatform", Environment.ServerOperatingSystem);
	EndIf;
	
	If Section.Count() = 0 Then
		Return Undefined;
	EndIf;
	
	Return Section;
	
EndFunction

#EndRegion

#EndIf
