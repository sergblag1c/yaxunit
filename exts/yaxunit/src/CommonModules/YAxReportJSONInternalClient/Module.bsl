//©///////////////////////////////////////////////////////////////////////////©//
//
//  Copyright 2021-2024 BIA-Technologies Limited Liability Company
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

// NOTE ON DEFERRED CONTRACT NAMES.
// ReportGenerationParameters and ReportData form the report-generator plugin contract: YAxReportInternal
// calls them dynamically through the module value returned by YAxPluginsInternal.ReportGenerators(),
// so they are renamed together with every other generator module and with YAxReportInternal. The format-description keys below are already English (DefaultFileName,
// FileSelectionFilter, Id); the remaining structure keys read from test results move in the dedicated structure-key pass.

#Region Internal

Function ReportGenerationParameters() Export
	
	Params = YAxFactoryInternal.ReportGeneratorParameters();
	
	FormatDescription = YAxFactoryInternal.ReportFormatDescription("dumpjson", "Test result dump to json");
	FormatDescription.DefaultFileName = "report.json";
	FormatDescription.FileSelectionFilter = "Test result dump (*.json)|*.json";
	Params.Formats.Insert(FormatDescription.Id, FormatDescription);
	
	Return Params;
	
EndFunction

// Generates a report in the JSON format.
//
// Parameters:
//  ExecutionResult - Arbitrary - Test execution results
//  Format - Structure - Report format description
//
// Returns:
//  BinaryData - Report data
//
Function ReportData(ExecutionResult, Format) Export
	
#If WebClient Then
	Raise "JSON report generation is not supported in the web client";
#Else
	Stream = New MemoryStream();
	JSONWriter = New JSONWriter();
	JSONWriter.OpenStream(Stream, "UTF-8", False);
	
	WriteJSON(JSONWriter, ExecutionResult);
	
	JSONWriter.Close();
	
	Return Stream.CloseAndGetBinaryData();
#EndIf
	
EndFunction

#EndRegion
