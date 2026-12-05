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
// Test registration
YAxTests
	.AddTestSuite("Logging")
		.Before("BeforeEachTest")
		.After("AfterEachTest")
		.AddClientTest("Debug_LogsMessage")
		.AddClientTest("Info_LogsMessage")
		.AddClientTest("Warning_LogsMessage")
		.AddClientTest("Error_LogsMessage")
		.AddTest("Enabled_ReturnsBoolean")
		.AddTest("LogLevels_ReturnsStructure");
EndProcedure

Procedure BeforeEachTest() Export
// Save the current logging settings into the test context
OldParameters = YAxContextInternal.ContextValue("LoggingContext");
YAxUnit.Context().SetValue("OldParameters", OldParameters);
LogFileName = GetTempFileName("log");
YAxUnit.Context().SetValue("LogFileName", LogFileName);
// Build the logging context structure correctly
LoggingContext = New Structure();
LoggingContext.Insert("Enabled", True);
LoggingContext.Insert("LogFile", LogFileName);
LoggingContext.Insert("ConsoleOutput", False);
LoggingContext.Insert("LogFileAvailableOnServer", False);
LoggingContext.Insert("AccumulatedRecords", New Array());
LoggingContext.Insert("TotalTestCount", 1);
LoggingContext.Insert("ExecutedTestCount", 0);
LoggingContext.Insert("LogLevel", 0);
YAxContextInternal.SetContextValue("LoggingContext", LoggingContext);
EndProcedure

Procedure AfterEachTest() Export
// Restore the logging settings from the test context
OldParameters = YAxUnit.Context().Value("OldParameters");
If OldParameters <> Undefined Then
	YAxContextInternal.SetContextValue("LoggingContext", OldParameters);
EndIf;
LogFileName = YAxUnit.Context().Value("LogFileName");
If ValueIsFilled(LogFileName) Then
	Try
		YAxFiles.DeleteTempFiles(YAxCollections.ValueToArray(LogFileName));
	Except
		// No action required by the linter
	EndTry;
EndIf;
EndProcedure

Procedure Debug_LogsMessage() Export
LogFileName = YAxUnit.Context().Value("LogFileName");
YAxLogging.Debug("Test DBG");
LogText = ReadLog(LogFileName);
YAxUnit.ConsoleOutput(LogText); // For debugging
YAxUnit.ExpectThat(LogText, "Check that the message [DBG]: Test DBG is present")
	.Contains("[DBG]: Test DBG");
EndProcedure

Procedure Info_LogsMessage() Export
LogFileName = YAxUnit.Context().Value("LogFileName");
YAxLogging.Info("Test INF");
LogText = ReadLog(LogFileName);
YAxUnit.ConsoleOutput(LogText); // For debugging
YAxUnit.ExpectThat(LogText, "Check that the message [INF]: Test INF is present")
	.Contains("[INF]: Test INF");
EndProcedure

Procedure Warning_LogsMessage() Export
LogFileName = YAxUnit.Context().Value("LogFileName");
YAxLogging.Warning("Test WRN");
LogText = ReadLog(LogFileName);
YAxUnit.ConsoleOutput(LogText); // For debugging
YAxUnit.ExpectThat(LogText, "Check that the message [WRN]: Test WRN is present")
	.Contains("[WRN]: Test WRN");
EndProcedure

Procedure Error_LogsMessage() Export
LogFileName = YAxUnit.Context().Value("LogFileName");
YAxLogging.Error("Test ERR");
LogText = ReadLog(LogFileName);
YAxUnit.ConsoleOutput(LogText); // For debugging
YAxUnit.ExpectThat(LogText, "Check that the message [ERR]: Test ERR is present")
	.Contains("[ERR]: Test ERR");
EndProcedure

Procedure Enabled_ReturnsBoolean() Export
Result = YAxLogging.Enabled();
YAxUnit.ExpectThat(Result).HasType("Boolean");
EndProcedure

Procedure LogLevels_ReturnsStructure() Export
Result = YAxLogging.LogLevels();
YAxUnit.ExpectThat(Result)
	.HasType("FixedStructure")
	.Property("Debug").Equal("debug")
	.Property("Info").Equal("info")
	.Property("Warning").Equal("warning")
	.Property("Error").Equal("error");
EndProcedure

#EndRegion

#Region Private

Function ReadLog(FileName)
If Not ValueIsFilled(FileName) Then
	Raise "Log file is not specified";
EndIf;
If Not YAxFiles.Exists(FileName) Then
	Raise "Log file " + FileName + " does not exist";
EndIf;
Text = YAxFiles.TextFileData(FileName);
Try
	YAxFiles.DeleteTempFiles(YAxCollections.ValueToArray(FileName));
Except
	// No action required by the linter
EndTry;
Return Text;
EndFunction

#EndRegion
