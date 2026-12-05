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

// NOTE ON EVENT HANDLER NAMES.
// The procedures in the EventHandlers region are resolved by name through the event contract
// (YAxEventsInternal -> CallTestExecutionEventHandler), so a rename must cover this module,
// YAxEventsInternal and every plugin in one step.
//
// NOTE ON SHARED KEYS.
// The logging context structure keys, the logging context name and the YAxLogging.LogLevels()
// keys are a cross-module contract: keep them in sync with tests/OM_YAxLogging,
// tests/OM_TestExecutionProcessing and the test settings form.

#Region Internal

Procedure Write(LogLevel, Message, Priority) Export
	
	Context = LoggingContext();
	If NOT LoggingEnabled(Context, Priority) Then
		Return;
	EndIf;
	
#If Client Then
	ExecutionContext = "Client";
#Else
	ExecutionContext = "Server";
#EndIf
	Text = StrTemplate("%1 [%2][%3]: %4", YAxCommon.UniversalDatePresentation(, True), ExecutionContext, LogLevel, Message);
#If Client Then
	WriteMessages(Context, YAxCollections.ValueToArray(Text));
#Else
	// For a server infobase the messages must be accumulated anyway when the console output is enabled
	If YAxUnit.Environment().FileInfobase Or Context.LogFileAvailableOnServer Then
		WriteMessages(Context, YAxCollections.ValueToArray(Text));
	Else
		Context.AccumulatedRecords.Add(Text);
	EndIf;
#EndIf
	
EndProcedure

Procedure OutputServerMessages() Export
	
#If Client Then
	Context = LoggingContext();
	If Context = Undefined Or NOT Context.Enabled Or Context.LogFileAvailableOnServer Then
		Return;
	EndIf;
	
	Messages = YAxLoggingInternalServerCall.AccumulatedLogMessages(True);
	WriteMessages(Context, Messages);
#Else
	Raise YAxExceptions.MethodNotAvailable("OutputServerMessages");
#EndIf
	
EndProcedure

Function AccumulatedLogMessages(Clear = False) Export
	
	Context = LoggingContext();
	
	Messages = Context.AccumulatedRecords;
	
	If Clear Then
		Context.AccumulatedRecords = New Array();
	EndIf;
	
	Return Messages;
	
EndFunction

#Region EventHandlers

// Handles the "Initialize" event.
//
// Parameters:
//  LaunchParams - Structure - Launch parameters
//
Procedure Initialize(LaunchParams) Export
	
	ContextData = NewContextData();
	ContextData.LogFile = YAxCollections.StructureValue(LaunchParams.logging, "file");
	ContextData.ConsoleOutput = YAxCollections.StructureValue(LaunchParams.logging, "console", False);
	ContextData.Enabled = YAxCollections.StructureValue(LaunchParams.logging, "enable", Undefined);
	
	If ContextData.Enabled = Undefined Then
		ContextData.Enabled = ContextData.ConsoleOutput Or ValueIsFilled(ContextData.LogFile);
	EndIf;
	
	If NOT ContextData.Enabled Then
		YAxContextInternal.SetContextValue(LoggingContextName(), ContextData, True);
		Return;
	EndIf;
	
	DetermineLogLevel(ContextData, LaunchParams);
	DetermineFileLoggingAvailability(ContextData);
	
	YAxContextInternal.SetContextValue(LoggingContextName(), ContextData, True);
	
	Separator = "------------------------------------------------------";
	WriteMessages(ContextData, YAxCollections.ValueToArray(Separator), False);
	
	YAxLogging.Info("Initialization");
	
EndProcedure

// Handles the "AfterInitialization" event.
//
Procedure AfterInitialization() Export
	
	Context = LoggingContext();
	If NOT LoggingEnabled(Context) Then
		Return;
	EndIf;
	
	Environment = YAxEnvironment.EnvironmentDescription();
	
	YAxLogging.Info(YAxCommonInternal.ObjectPresentation(Environment, , "Environment"));
	
EndProcedure

// Handles the "BeforeModuleScenariosReading" event.
//
// Parameters:
//  ModuleMetadata - Structure - Module metadata description
//
Procedure BeforeModuleScenariosReading(ModuleMetadata) Export
	
	YAxLogging.Info(StrTemplate("Loading the scenarios of the module `%1`", ModuleMetadata.Name));
	
EndProcedure

// Handles the "AfterModuleScenariosReading" event.
//
// Parameters:
//  TestModuleDescription - Structure - Test module description
//
Procedure AfterModuleScenariosReading(TestModuleDescription) Export
	
	YAxLogging.Info(StrTemplate("Loading the scenarios of the module completed `%1`", TestModuleDescription.Metadata.Name));
	
EndProcedure

// Handles the "AfterScenariosReading" event.
//
// Parameters:
//  Scenarios - Array of Arbitrary - Test module descriptions
//
Procedure AfterScenariosReading(Scenarios) Export
	
	YAxLogging.Info(StrTemplate("Loading the scenarios completed. %1 scenarios.", Scenarios.Count()));
	
EndProcedure

// Handles the "AfterExecutableTestSuitesFormation" event.
//
// Parameters:
//  ExecutableTestModules - Array of Arbitrary - Executable test module descriptions
//
Procedure AfterExecutableTestSuitesFormation(ExecutableTestModules) Export
	
	Count = 0;
	
	For Each TestModule In ExecutableTestModules Do
		
		For Each Suite In TestModule.TestSets Do
			
			If Suite.Run Then
				YAxCommon.Increment(Count, Suite.Tests.Count());
			EndIf;
			
		EndDo;
		
	EndDo;
	
	YAxContextInternal.SetContextValue(TotalTestsContextKey(), Count, True);
	
EndProcedure

// Handles the "BeforeAllTests" event.
//
// Parameters:
//  EventDescription - Structure - Test execution event description
//
Procedure BeforeAllTests(EventDescription) Export
	
#If Client Then
	Context = LoggingContext();
	ClientProgress = Context.ExecutedTestCount;
	ServerProgress = YAxContextInternal.ContextValue(CompletedTestsContextKey(), True);
	
	If ClientProgress < ServerProgress Then
		Context.ExecutedTestCount = ServerProgress;
	EndIf;
#EndIf
	
EndProcedure

// Handles the "BeforeTestSuite" event.
//
// Parameters:
//  EventDescription - Structure - Test execution event description
//
Procedure BeforeTestSuite(EventDescription) Export
	
	YAxLogging.Info(StrTemplate("Starting the tests of the suite `%1`", EventDescription.Set.Name));
	
EndProcedure

// Handles the "BeforeEachTest" event.
//
// Parameters:
//  EventDescription - Structure - Test execution event description
//
Procedure BeforeEachTest(EventDescription) Export
	
	YAxLogging.Info(StrTemplate("Starting the test `%1`", EventDescription.Test.Name));
	
EndProcedure

// Handles the "AfterEachTest" event.
//
// Parameters:
//  EventDescription - Structure - Test execution event description
//
Procedure AfterEachTest(EventDescription) Export
	
	Context = LoggingContext();
	If NOT LoggingEnabled(Context) Then
		Return;
	EndIf;
	
	YAxCommon.Increment(Context.ExecutedTestCount);
	YAxLogging.Info(StrTemplate("%1 Test completed `%2`", Progress(), EventDescription.Test.Name));
	
EndProcedure

// Handles the "AfterTestSuite" event.
//
// Parameters:
//  EventDescription - Structure - Test execution event description
//
Procedure AfterTestSuite(EventDescription) Export
	
	YAxLogging.Info(StrTemplate("Test suite completed `%1`", EventDescription.Set.Name));
	
EndProcedure

// Handles the "AfterAllTests" event.
//
// Parameters:
//  EventDescription - Structure - Test execution event description
//
Procedure AfterAllTests(EventDescription) Export
	
	Context = LoggingContext();
	If NOT LoggingEnabled(Context) Then
		Return;
	EndIf;
#If Client Then
	YAxContextInternal.SetContextValue(CompletedTestsContextKey(), Context.ExecutedTestCount, True);
#EndIf
	
	ModuleMetadata = EventDescription.Module.Metadata;
	YAxLogging.Info(StrTemplate("Module completed `%1.%2`", ModuleMetadata.Extension, ModuleMetadata.Name));
	
EndProcedure

#EndRegion

#EndRegion

#Region Private

#Region Write

Function LoggingEnabled(Val Context = Undefined, Priority = Undefined) Export
	
	If Context = Undefined Then
		Context = LoggingContext();
	EndIf;
	
	Return Context <> Undefined And Context.Enabled And (Priority = Undefined Or Context.LogLevel <= Priority);
	
EndFunction

Procedure WriteMessages(Context, Messages, Append = True)
	
#If WebClient Then
	Raise YAxExceptions.MethodNotAvailable("WriteMessages");
#Else
	If Context.ConsoleOutput Then
		WriteLogToConsole(Messages);
	EndIf;
	
	If ValueIsFilled(Context.LogFile) Then
		WriteLogToFile(Context.LogFile, Messages, Append);
	EndIf;
#EndIf
	
EndProcedure

Procedure WriteLogToFile(LogFile, Messages, Append = True)
	
#If WebClient Then
	Raise YAxExceptions.MethodNotAvailable("WriteLogToFile");
#Else
	Writer = New TextWriter(LogFile, TextEncoding.UTF8, , Append);
	
	For Each Message In Messages Do
		Writer.WriteLine(Message);
	EndDo;
	
	Writer.Close();
#EndIf
	
EndProcedure

Procedure WriteLogToConsole(Messages)
	
#If WebClient Then
	Raise YAxExceptions.MethodNotAvailable("WriteLogToConsole");
#Else
	//@skip-check empty-except-statement
	Try
		For Each Message In Messages Do
			YAxCommon.ConsoleOutput(Message);
		EndDo;
	Except
		LoggingError = ErrorInfo();
		YAxErrorRegistration.ErrorPresentation("Console output of the message", LoggingError);
		// Ignore the error
	EndTry;
#EndIf
	
EndProcedure

Function Progress()
	
	Context = LoggingContext();
	
	If NOT ValueIsFilled(Context.TotalTestCount) Then
		Raise "The total number of tests is not set. The events may be processed incorrectly";
	EndIf;
	
	Progress = Round(100 * Context.ExecutedTestCount / Context.TotalTestCount, 0);
	
	Return StrTemplate("%1%% (%2/%3)", Progress, Context.ExecutedTestCount, Context.TotalTestCount);
	
EndFunction

#EndRegion

#Region Context

// Logging context.
//
// Returns:
//  Structure - Logging context data
//
Function LoggingContext()
	
	//@skip-check constructor-function-return-section
	Return YAxContextInternal.ContextValue(LoggingContextName());
	
EndFunction

Function LoggingContextName()
	
	Return "LoggingContext";
	
EndFunction

Function TotalTestsContextKey()
	
	Return LoggingContextName() + ".TotalTestCount";
	
EndFunction

Function CompletedTestsContextKey()
	
	Return LoggingContextName() + ".ExecutedTestCount";
	
EndFunction

// New context data.
//
// Returns:
//  Structure - New context data:
// * Enabled - Boolean - Logging is enabled
// * LogFile - String, Undefined - Log output file
// * ConsoleOutput - Boolean - Console output of the log
// * LogFileAvailableOnServer - Boolean - The log file is available on the server
// * AccumulatedRecords - Array of String - Buffer for the server messages
// * TotalTestCount - Number - Total number of tests
// * ExecutedTestCount - Number - Number of completed tests
// * LogLevel - Number - Logging level
//
Function NewContextData()
	
	ContextData = New Structure();
	ContextData.Insert("Enabled", False);
	ContextData.Insert("LogFile", Undefined);
	ContextData.Insert("ConsoleOutput", False);
	ContextData.Insert("LogFileAvailableOnServer", False);
	ContextData.Insert("AccumulatedRecords", New Array());
	ContextData.Insert("TotalTestCount", 0);
	ContextData.Insert("ExecutedTestCount", 0);
	ContextData.Insert("LogLevel", 0);
	
	Return ContextData;
	
EndFunction

#EndRegion

Procedure DetermineLogLevel(ContextData, LaunchParams)
	
	LogLevels = YAxLogging.LogLevels();
	LogLevel = YAxCollections.StructureValue(LaunchParams.logging, "level", LogLevels.Debug);
	
	If StrCompare(LogLevel, LogLevels.Error) = 0 Then
		ContextData.LogLevel = 99;
	ElsIf StrCompare(LogLevel, LogLevels.Info) = 0 Then
		ContextData.LogLevel = 10;
	ElsIf StrCompare(LogLevel, LogLevels.Warning) = 0 Then
		ContextData.LogLevel = 20;
	Else
		ContextData.LogLevel = 0;
	EndIf;
	
EndProcedure

Procedure DetermineFileLoggingAvailability(ContextData)
	
	CheckValue = String(New UUID());
	Try
		WriteMessages(ContextData, YAxCollections.ValueToArray(CheckValue), False);
		DataWritten = True;
	Except
		Message = StrTemplate("Failed to write data to the log file: %1.
							  |File logging is disabled", ContextData.LogFile);
		YAxCommon.MessageToUser(Message);
		If ContextData.ConsoleOutput Then
			WriteLogToConsole(Message);
		EndIf;
		ContextData.LogFile = Undefined;
		DataWritten = False;
	EndTry;
	
	If DataWritten And ValueIsFilled(ContextData.LogFile) Then
		ContextData.LogFileAvailableOnServer = YAxLoggingInternalServerCall.LogFileAvailableOnServer(ContextData.LogFile,
																												 CheckValue);
	EndIf;
	
EndProcedure

#EndRegion
