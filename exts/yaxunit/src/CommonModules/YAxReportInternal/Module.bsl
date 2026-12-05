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

// NOTE ON STRING-DISPATCHED NAMES.
// AfterFileNameGenerated, SingleReportGenerated, AfterExistenceCheck and AfterFolderCheck
// are targets of NotifyDescription literals. No static check validates those pairs.

#Region Internal

// Generates a test report for the given parameters.
//
// Parameters:
//  ExecutionResult - Arbitrary - Test execution results
//  LaunchParams - Structure - Launch parameters
//  Handler - NotifyDescription
//
Procedure GenerateReport(ExecutionResult, LaunchParams, Handler) Export
	
	If LaunchParams.Property("reports") And LaunchParams.reports <> Undefined
		And LaunchParams.reports.Count() > 0 Then
		GenerateSeveralReports(ExecutionResult, LaunchParams, Handler);
		Return;
	EndIf;
	
	If NOT ValueIsFilled(LaunchParams.reportPath) Then
		YAxLogging.Error("Report saving path is not specified");
		YAxAsyncProcessingInternalClient.CallHandler(Handler);
		Return;
	EndIf;
	
	GenerationParams = ReportGeneratorModule(LaunchParams.reportFormat);
	
	If GenerationParams = Undefined Then
		YAxLogging.Error(StrTemplate("Report in format `%1` is not supported", LaunchParams.reportFormat));
		YAxAsyncProcessingInternalClient.CallHandler(Handler);
		Return;
	EndIf;
	
	ReportModule = GenerationParams.Module;
	Format = GenerationParams.Format;
	GenerationParams = New Structure("ExecutionResult, LaunchParameters, Handler", ExecutionResult, LaunchParams, Handler);
	GenerationParams.Insert("ReportModule", ReportModule);
	GenerationParams.Insert("Format", Format);
	
	FileNameHandler = New NotifyDescription("AfterFileNameGenerated", ThisObject, GenerationParams);
	PrepareReportFileName(GenerationParams, FileNameHandler);
	
EndProcedure

// Supported report formats.
// 
// Returns:
//  Structure - Supported report formats:
//				+ Key - Format identifier
//				+ Value - Report format description
//
Function SupportedReportFormats() Export
	
	Modules = YAxPluginsInternal.ReportGenerators();
	Formats = New Structure;
	
	For Each Module In Modules Do
		
		Params = Module.ReportGenerationParameters();
		YAxCollections.AppendStructure(Formats, Params.Formats);
		
	EndDo;
	
	Return Formats;
	
EndFunction

Procedure SingleReportGenerated(ExecutionResult, State) Export
	
	If NOT State.Property("Remaining") Then
		Return;
	EndIf;
	
	State.Remaining = State.Remaining - 1;
	If State.Remaining <= 0 Then
		YAxAsyncProcessingInternalClient.CallHandler(State.OriginalHandler);
	EndIf;
	
EndProcedure

Procedure AfterExistenceCheck(Exists, Params) Export
	
	ReportPath = Params.GenerationParameters.LaunchParameters.reportPath;
	If Exists Then
		CheckHandler = New NotifyDescription("AfterFolderCheck", ThisObject, Params);
		YAxFiles.IsFolder(ReportPath, CheckHandler);
		Return;
	EndIf;
	
	Format = Params.GenerationParameters.Format;
	If Format.WriteToDirectory Then
		CreateDirectory(ReportPath);
		AfterFolderCheck(True, Params);
	Else
		AfterFolderCheck(False, Params);
	EndIf;
	
EndProcedure

Procedure AfterFolderCheck(IsFolder, Params) Export
	
	ReportPath = Params.GenerationParameters.LaunchParameters.reportPath;
	Format = Params.GenerationParameters.Format;
	
	If NOT Format.WriteToDirectory And IsFolder Then
		FileName = YAxFiles.CombinePaths(ReportPath, Format.DefaultFileName);
	Else
		FileName = ReportPath;
	EndIf;
	
	YAxAsyncProcessingInternalClient.CallHandler(Params.Handler, FileName);
	
EndProcedure

Procedure AfterFileNameGenerated(ReportFileName, Params) Export
	
	GenerateReportInFormat(Params.ExecutionResult, Params.ReportModule, ReportFileName, Params.Format, Params.Handler);
	
EndProcedure

#EndRegion

#Region Private

Procedure GenerateSeveralReports(ExecutionResult, LaunchParams, Handler)
	
	State = New Structure;
	State.Insert("OriginalHandler", Handler);
	State.Insert("Remaining", 0);
	
	For Each Item In LaunchParams.reports Do
		
		LocalPath = YAxCollections.StructureValue(Item, "path", LaunchParams.reportPath);
		If NOT ValueIsFilled(LocalPath) Then
			YAxLogging.Error("Report saving path is not specified for one of the reports items");
			Continue;
		EndIf;
		
		FormatId = YAxCollections.StructureValue(Item, "format");
		FormatGenerationParams = ReportGeneratorModule(FormatId);
		If FormatGenerationParams = Undefined Then
			YAxLogging.Error(StrTemplate("Report in format `%1` is not supported", FormatId));
			Continue;
		EndIf;
		
		// Copy the launch parameters and override the path for the current item
		LocalLaunchParams = New Structure;
		FillPropertyValues(LocalLaunchParams, LaunchParams);
		LocalLaunchParams.Insert("reportPath", LocalPath);
		
		ReportModule = FormatGenerationParams.Module;
		Format = FormatGenerationParams.Format;
		
		GenerationParams = New Structure;
		GenerationParams.Insert("ExecutionResult", ExecutionResult);
		GenerationParams.Insert("LaunchParameters", LocalLaunchParams);
		GenerationParams.Insert("Handler", New NotifyDescription("SingleReportGenerated", ThisObject, State));
		GenerationParams.Insert("ReportModule", ReportModule);
		GenerationParams.Insert("Format", Format);
		
		State.Remaining = State.Remaining + 1;
		FileNameHandler = New NotifyDescription("AfterFileNameGenerated", ThisObject, GenerationParams);
		PrepareReportFileName(GenerationParams, FileNameHandler);
		
	EndDo;
	
	If State.Remaining = 0 Then
		// Nothing to generate - continue the chain
		YAxAsyncProcessingInternalClient.CallHandler(Handler);
	EndIf;
	
EndProcedure

Procedure GenerateReportInFormat(ExecutionResult, ReportGenerator, ReportFileName, Format, Handler)
	
	If Format.StandaloneReportRecording Then
		ReportGenerator.WriteReport(ExecutionResult, ReportFileName, Format, Handler);
		YAxLogging.Info("Test report saved " + ReportFileName);
		YAxExternalTestRunInternalClient.NotifyReportSaved(ReportFileName);
	Else
		ReportData = ReportGenerator.ReportData(ExecutionResult, Format);
		
		If ReportData = Undefined Then
			YAxLogging.Error("Failed to get the report data");
		Else
			ReportData.Write(ReportFileName);
			YAxLogging.Info("Test report saved " + ReportFileName);
			YAxExternalTestRunInternalClient.NotifyReportSaved(ReportFileName);
		EndIf;
		
		YAxAsyncProcessingInternalClient.CallHandler(Handler);
	EndIf;
	
EndProcedure

Procedure PrepareReportFileName(GenerationParams, Handler)
	
	CheckParams = New Structure("GenerationParameters, Handler", GenerationParams, Handler);
	
	CheckHandler = New NotifyDescription("AfterExistenceCheck", ThisObject, CheckParams);
	YAxFiles.Exists(GenerationParams.LaunchParameters.reportPath, CheckHandler);
	
EndProcedure

Function ReportGeneratorModule(Format)
	
	Modules = YAxPluginsInternal.ReportGenerators();
	
	For Each Module In Modules Do
		
		Params = Module.ReportGenerationParameters();
		If Params.Formats.Property(Format) Then
			Return New Structure("Module, Format", Module, Params.Formats[Format]);
		EndIf;
		
	EndDo;
	
	Return Undefined;
	
EndFunction

#EndRegion
