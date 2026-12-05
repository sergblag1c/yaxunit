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
	
	YAxTests
		.AddTest("GenerateReport_Allure")
		.AddTest("GenerateReport_CTRF")
		.AddTest("GenerateMultipleReports")
		.AddTest("GenerateMultipleReports_CTRF");
	
EndProcedure

Procedure GenerateReport_Allure() Export
	
	TestResult = TestData.TestResult();
	Folder = YAxUnit.TestData().NewTempFileName();
	CreateDirectory(Folder);
	
	LaunchParameters = New Structure();
	LaunchParameters.Insert("reportPath", Folder);
	LaunchParameters.Insert("reportFormat", "allure");
	YAxReportInternal.GenerateReport(TestResult, LaunchParameters, Undefined);
	
EndProcedure

// Integration test of a single CTRF report: reportFormat = "ctrf" + reportPath.
// Proves that the format is registered in the generator registry (metadata) and dispatched by the report engine.
// The engine writes the report asynchronously through the notification chain, so the test calls
// the exported chain step AfterFileNameGenerated - it synchronously generates and writes the file.
Procedure GenerateReport_CTRF() Export
	
	TestResult = TestData.TestResult();
	
	Folder = YAxUnit.TestData().NewTempFileName();
	CreateDirectory(Folder);
	CTRFFile = YAxFiles.CombinePaths(Folder, "ctrf-report.json");
	
	LaunchParameters = New Structure();
	LaunchParameters.Insert("reportPath", CTRFFile);
	LaunchParameters.Insert("reportFormat", "ctrf");
	
	GenerateCTRFReport(TestResult, LaunchParameters, CTRFFile);
	CheckCTRFReportFile(CTRFFile);
	
EndProcedure

Procedure GenerateMultipleReports() Export
	
	TestResult = TestData.TestResult();
	
	AllureFolder = YAxUnit.TestData().NewTempFileName();
	CreateDirectory(AllureFolder);
	JUnitFile = YAxUnit.TestData().NewTempFileName();
	
	LaunchParameters = New Structure();
	LaunchParameters.Insert("reportPath", JUnitFile);
	LaunchParameters.Insert("reports", New Array());
	LaunchParameters.reports.Add(New Structure("format, path", "jUnit", JUnitFile));
	LaunchParameters.reports.Add(New Structure("format, path", "allure", AllureFolder));
	
	YAxReportInternal.GenerateReport(TestResult, LaunchParameters, Undefined);
	
	YAxUnit.ExpectThat(JUnitFile)
		.Exists();
	YAxUnit.ExpectThat(AllureFolder)
		.Exists();
	
EndProcedure

// Integration test of multiple reports with CTRF: reports = [{format: "ctrf", path: ...}].
// The engine writes the report asynchronously through the notification chain, so the test calls
// the exported chain step AfterFileNameGenerated - it synchronously generates and writes the file.
Procedure GenerateMultipleReports_CTRF() Export
	
	TestResult = TestData.TestResult();
	
	CTRFFile = YAxUnit.TestData().NewTempFileName();
	
	LaunchParameters = New Structure();
	LaunchParameters.Insert("reportPath", CTRFFile);
	LaunchParameters.Insert("reports", New Array());
	LaunchParameters.reports.Add(New Structure("format, path", "ctrf", CTRFFile));
	
	GenerateCTRFReport(TestResult, LaunchParameters, CTRFFile);
	CheckCTRFReportFile(CTRFFile);
	
EndProcedure

#EndRegion

#Region Private

// Synchronously generates a CTRF report through the exported step of the engine report generation chain.
// Format dispatching is performed by the engine (generation module), as in a real run.
//
// Parameters:
//  TestResult - Array - see YAxFactory.ExecutableTestModuleDescription
//  LaunchParameters - Structure - Launch parameters (reportPath, reportFormat/reports)
//  ReportFileName - String - Report file path
Procedure GenerateCTRFReport(TestResult, LaunchParameters, ReportFileName)
	
	Modules = YAxPluginsInternal.ReportGenerators();
	
	ReportModule = Undefined;
	For Each Module In Modules Do
		
		If Module.ReportGenerationParameters().Formats.Property("ctrf") Then
			ReportModule = Module;
			Break;
		EndIf;
		
	EndDo;
	
	YAxUnit.ExpectThat(ReportModule <> Undefined, "The ctrf format generator is registered in the registry by metadata")
		.IsTrue();
	
	If ReportModule = Undefined Then
		Return;
	EndIf;
	
	Format = ReportModule.ReportGenerationParameters().Formats.ctrf;
	
	GenerationParameters = New Structure;
	GenerationParameters.Insert("ExecutionResult", TestResult);
	GenerationParameters.Insert("LaunchParameters", LaunchParameters);
	GenerationParameters.Insert("Handler", Undefined);
	GenerationParameters.Insert("ReportModule", ReportModule);
	GenerationParameters.Insert("Format", Format);
	
	YAxReportInternal.AfterFileNameGenerated(ReportFileName, GenerationParameters);
	
EndProcedure

// Checks the created CTRF report: the file exists and contains the specification root fields.
//
// Parameters:
//  CTRFFile - String - Report file path
Procedure CheckCTRFReportFile(Val CTRFFile)
	
	ReportFile = New File(CTRFFile);
	YAxUnit.ExpectThat(ReportFile.Exists(), "The CTRF report file is created")
		.IsTrue();
	
	Document = ReadReport(CTRFFile);
	YAxUnit.ExpectThat(Document, "CTRF report")
		.Property("reportFormat").Equal("CTRF")
		.Property("specVersion").Equal("0.2.0")
		.Property("results.tool.name").Equal("YAxUnit")
		.Property("results.summary.tests").Equal(1)
		.Property("results.tests").HasType("Array");
	
EndProcedure

// Reads a JSON report document from a file.
//
// Parameters:
//  FileName - String - Report file path
//
// Returns:
//  Structure - Root of the JSON document
Function ReadReport(Val FileName)
	
	Return YAxCommon.ValueFromJSON(YAxFiles.TextFileData(FileName));
	
EndFunction

#EndRegion
