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

// LaunchParameters
//  Returns the loaded testing launch parameters
// Parameters:
//  LaunchParametersString - String - The launch parameters string. 
//                                     Contains the launch key and the configuration file string. 
//                                     The string format is "RunUnitTests=/path/to/configuration/file", 
//                                     where the key is mandatory and the path is optional
//  Handler - NotifyDescription
// 
// Returns:
//  see YAxFactory.LaunchParameters
Function LaunchParameters(Val LaunchParametersString, Handler) Export
	
	Try
		
		EnterpriseLaunchParams = EnterpriseLaunchParameters(LaunchParametersString);
		Parameters = ReadLaunchParameters(EnterpriseLaunchParams, Handler);
		
	Except
		
		YAxErrorRegistrationInternal.RegisterEngineInitializationError(ErrorInfo(), "Error reading the launch parameters");
		Parameters = YAxFactory.LaunchParameters();
		
	EndTry;
	
	Return Parameters;
	
EndFunction

Function DefaultTestParameters() Export
	
	TestParameters = YAxFactory.LaunchParameters();
	YAxEventsInternal.SetDefaultLaunchParameters(TestParameters);
	
	Return TestParameters;
	
EndFunction

Function LaunchKey() Export
	
	Return "RunUnitTests";
	
EndFunction

Function HasTestLaunchParameters() Export
	
	If IsBlankString(LaunchParameter) Then
		Return False;
	EndIf;
	
	EnterpriseLaunchParams = EnterpriseLaunchParameters(LaunchParameter);
	Return EnterpriseLaunchParams.Get(LaunchKeyLower()) <> Undefined;
	
EndFunction

Function LaunchParametersFromFile(FileName, Handler) Export
	
	Parameters = New Map;
	Parameters.Insert(LaunchKeyLower(), FileName);
	Return ReadLaunchParameters(Parameters, Handler);
	
EndFunction

Function TestLaunchParametersFile() Export
	
	EnterpriseLaunchParams = EnterpriseLaunchParameters(LaunchParameter);
	FileName = EnterpriseLaunchParams.Get(LaunchKeyLower());
	
	If ValueIsFilled(FileName) And TypeOf(FileName) = Type("String") Then
		Return FileName;
	Else
		Return Undefined;
	EndIf;
	
EndFunction

#EndRegion

#Region Private

// Functions for obtaining the constants of absolute path checks

// MaxStringLengthForNumber
//  Returns the maximum string length for conversion to a number
// 
// Returns:
//  Number - The maximum string length for a number (20)
Function MaxStringLengthForNumber()
	Return 20;
EndFunction

// MinWindowsPathLength
//  Returns the minimum length for a path like C:\
// 
// Returns:
//  Number - The minimum Windows path length (3)
Function MinWindowsPathLength()
	Return 3;
EndFunction

// WindowsColonPosition
//  Returns the colon position in a path like C:\
// 
// Returns:
//  Number - The colon position in a Windows path (2)
Function WindowsColonPosition()
	Return 2;
EndFunction

// WindowsSlashPosition
//  Returns the slash position in a path like C:\
// 
// Returns:
//  Number - The slash position in a Windows path (3)
Function WindowsSlashPosition()
	Return 3;
EndFunction

// MinNetworkPathLength
//  Returns the minimum length for a network path \\
// 
// Returns:
//  Number - The minimum network path length (2)
Function MinNetworkPathLength()
	Return 2;
EndFunction

// ResolveRelativePathsInParameters
//  Resolves relative paths in all launch parameters
// Parameters:
//  TestParameters - Structure - The testing parameters to process
Procedure ResolveRelativePathsInParameters(TestParameters)
	
	WorkspacePath = YAxCollections.StructureValue(TestParameters, "workspacePath", "");
	ProjectPath = YAxCollections.StructureValue(TestParameters, "projectPath", "");
	
	// Resolve the main paths
	ResolveMainPaths(TestParameters, WorkspacePath, ProjectPath);
	
	// Resolve the logging paths
	ResolveLoggingPaths(TestParameters, WorkspacePath, ProjectPath);
	
	// Resolve the paths in multiple reports
	ResolveReportPaths(TestParameters, WorkspacePath, ProjectPath);
	
EndProcedure

// ResolveMainPaths
//  Resolves relative paths in the main parameters
// Parameters:
//  TestParameters - Structure - The testing parameters to process
//  workspacePath - String - The path to the working directory
//  projectPath - String - The path to the project
Procedure ResolveMainPaths(TestParameters, WorkspacePath, ProjectPath)
	
	If TestParameters.Property("reportPath") And ValueIsFilled(TestParameters.reportPath) Then
		TestParameters.reportPath = ResolveRelativePath(TestParameters.reportPath, WorkspacePath, ProjectPath);
	EndIf;
	
	If TestParameters.Property("exitCode") And ValueIsFilled(TestParameters.exitCode) Then
		TestParameters.exitCode = ResolveRelativePath(TestParameters.exitCode, WorkspacePath, ProjectPath);
	EndIf;
	
EndProcedure

// ResolveLoggingPaths
//  Resolves relative paths in the logging parameters
// Parameters:
//  TestParameters - Structure - The testing parameters to process
//  workspacePath - String - The path to the working directory
//  projectPath - String - The path to the project
Procedure ResolveLoggingPaths(TestParameters, WorkspacePath, ProjectPath)
	
	If TestParameters.Property("logging") And TypeOf(TestParameters.logging) = Type("Structure") Then
		If TestParameters.logging.Property("file") And ValueIsFilled(TestParameters.logging.file) Then
			TestParameters.logging.file = ResolveRelativePath(TestParameters.logging.file, WorkspacePath, ProjectPath);
		EndIf;
	EndIf;
	
EndProcedure

// ResolveReportPaths
//  Resolves relative paths in the report parameters
// Parameters:
//  TestParameters - Structure - The testing parameters to process
//  workspacePath - String - The path to the working directory
//  projectPath - String - The path to the project
Procedure ResolveReportPaths(TestParameters, WorkspacePath, ProjectPath)
	
	If TestParameters.Property("reports") And TypeOf(TestParameters.reports) = Type("Array") Then
		For Each Report In TestParameters.reports Do
			If TypeOf(Report) = Type("Structure") And Report.Property("path") And ValueIsFilled(Report.path) Then
				Report.path = ResolveRelativePath(Report.path, WorkspacePath, ProjectPath);
			EndIf;
		EndDo;
	EndIf;
	
EndProcedure

// ReadLaunchParameters
// 	Reads the parameters from the launch string
// Parameters:
//  EnterpriseLaunchParams - Structure - The enterprise launch parameters (a Map is accepted as well) obtained from `LaunchParameter`
//  Handler - NotifyDescription
// 
// Returns:
//  see YAxFactory.LaunchParameters
Function ReadLaunchParameters(EnterpriseLaunchParams, Handler)
	
	TestParameters = YAxFactory.LaunchParameters();
	LoadedTestParameters = PassedTestParameters(EnterpriseLaunchParams);
	
	RunTesting = YAxCollections.StructureValue(LoadedTestParameters, "RunUnitTests", False);
	
	If RunTesting Then
		YAxEventsInternal.SetDefaultLaunchParameters(TestParameters);
		FillParametersFromRead(TestParameters, LoadedTestParameters);
		// Backward compatibility for the new multiple reports
		If (TestParameters.reports = Undefined OR TestParameters.reports.Count() = 0)
			And ValueIsFilled(TestParameters.reportFormat) Then
			ReportItem = New Structure;
			ReportItem.Insert("format", TestParameters.reportFormat);
			If ValueIsFilled(TestParameters.reportPath) Then
				ReportItem.Insert("path", TestParameters.reportPath);
			EndIf;
			TestParameters.reports.Add(ReportItem);
		EndIf;
		
		// Resolve relative paths
		ResolveRelativePathsInParameters(TestParameters);
	EndIf;
	
	YAxAsyncProcessingInternalClient.CallHandler(Handler, TestParameters);
	Return TestParameters;
	
EndFunction

// HandleBooleanParameter
//  Handles a boolean test launch parameter
// Parameters:
//  TestLaunchParameter - Boolean - The boolean launch parameter
//  Parameters - Structure - The parameters structure (modified)
// 
// Returns:
//  Boolean - True if the tests must be run
Function HandleBooleanParameter(TestLaunchParameter, Parameters)
	
	RunTests = TestLaunchParameter;
	If RunTests Then
		// RunUnitTests without value
		Parameters = New Structure("showReport, closeAfterTests");
		Parameters.showReport = True;
		Parameters.closeAfterTests = False;
	EndIf;
	
	Return RunTests;
	
EndFunction

// HandleStringParameter
//  Handles a string test launch parameter
// Parameters:
//  TestLaunchParameter - String - The string launch parameter
//  Parameters - Structure - The parameters structure (modified)
// 
// Returns:
//  Boolean - True if the tests must be run
Function HandleStringParameter(TestLaunchParameter, Parameters)
	
	ValueLower = Lower(TestLaunchParameter);
	
	If ValueLower = "true" Then
		Return True;
	ElsIf ValueLower = "false" Then
		Return False;
	ElsIf ValueIsFilled(TestLaunchParameter) Then
		// Path to file
		Parameters = ReadConfigurationFile(TestLaunchParameter);
		If Parameters = Undefined Then
			Parameters = New Structure;
		EndIf;
		Return True;
	Else
		// Unknown string value
		Return False;
	EndIf;
	
EndFunction

Function PassedTestParameters(EnterpriseLaunchParams) Export
	
	TestLaunchParam = YAxCollections.MapValue(EnterpriseLaunchParams, LaunchKeyLower(), False);
	
	ParameterType = TypeOf(TestLaunchParam);
	
	RunTests = False;
	Parameters = New Structure;
	
	If ParameterType = Type("Boolean") Then
		RunTests = HandleBooleanParameter(TestLaunchParam, Parameters);
	ElsIf ParameterType = Type("String") Then
		RunTests = HandleStringParameter(TestLaunchParam, Parameters);
	Else
		// Unknown parameter type
		RunTests = False;
	EndIf;
	
	Parameters.Insert("RunUnitTests", RunTests);
	
	If RunTests Then
		// Parse the additional command line parameters
		AdditionalParameters = ParseAdditionalParameters(EnterpriseLaunchParams);
		MergeParameters(Parameters, AdditionalParameters);
	EndIf;
	
	Return Parameters;
	
EndFunction

Function EnterpriseLaunchParameters(LaunchParametersString) Export
	
	KeyValuePairs = YAxStrings.SplitString(LaunchParametersString, ";");
	
	EnterpriseLaunchParams = New Map;
	
	For Each Pair In KeyValuePairs Do
		
		If IsBlankString(Pair) Then
			Continue;
		EndIf;
		
		KeyValue = YAxStrings.SplitString(Pair, "=");
		CacheKey = Lower(KeyValue[0]);
		
		If KeyValue.Count() = 1 Then
			EnterpriseLaunchParams.Insert(CacheKey, True);
		Else
			EnterpriseLaunchParams.Insert(CacheKey, KeyValue[1]);
		EndIf;
		
	EndDo;
	
	Return EnterpriseLaunchParams;
	
EndFunction

Function ReadConfigurationFile(FilePath)
	
#If Not WebClient Then

	If YAxCommon.SafeModeEnabled() Then
		Raise "The extension is attached in safe mode. Reading the configuration file is not available";
	EndIf;
	
	FileData = Undefined;
	
	Try
		
		Text = YAxFiles.TextFileData(FilePath);
		
		If ValueIsFilled(Text) Then
			FileData = YAxCommon.ValueFromJSON(Text);
		EndIf;
		
	Except
		
		Raise;
		
	EndTry;
	
	Return FileData;
	
#Else
	// the default parameters will be used
	Return New Structure;
#EndIf

EndFunction

Procedure FillParametersFromRead(Parameters, AdditionalData)
	
	For Each Parameter In AdditionalData Do
		
		If Not Parameters.Property(Parameter.Key) Then
			Continue;
		EndIf;
		
		Parameters[Parameter.Key] = Parameter.Value;
		
	EndDo;
	
EndProcedure

Function LaunchKeyLower() Export
	
	Return Lower(LaunchKey());
	
EndFunction

// ParseAdditionalParameters
//  Parses the additional command line parameters (after RunUnitTests)
// Parameters:
//  EnterpriseLaunchParams - Structure - The enterprise launch parameters (a Map is accepted as well)
// 
// Returns:
//  Structure - The additional command line parameters
Function ParseAdditionalParameters(EnterpriseLaunchParams) Export
	
	AdditionalParameters = New Structure;
	KeyToSkip = LaunchKeyLower();
	
	For Each Parameter In EnterpriseLaunchParams Do
		
		If Parameter.Key = KeyToSkip Then
			Continue; // Skip the main RunUnitTests key
		EndIf;
		
		// Convert the values to the proper types
		Value = ConvertParameterValue(Parameter.Value);
		AdditionalParameters.Insert(Parameter.Key, Value);
		
	EndDo;
	
	Return AdditionalParameters;
	
EndFunction

// MergeParameters
//  Merges the parameters with the priority of the additional parameters
// Parameters:
//  BaseParameters - Structure - The base parameters (modified)
//  AdditionalParameters - Structure - The additional (priority) parameters
Procedure MergeParameters(BaseParameters, AdditionalParameters) Export
	
	For Each Parameter In AdditionalParameters Do
		
		// Override the parameter if it exists in the base ones or add a new one
		BaseParameters.Insert(Parameter.Key, Parameter.Value);
		
	EndDo;
	
EndProcedure

// ConvertParameterValue
//  Converts the string value of a parameter to the matching type
// Parameters:
//  StringValue - String - The parameter value as a string
// 
// Returns:
//  Arbitrary - The converted value
Function ConvertParameterValue(StringValue) Export
	
	If TypeOf(StringValue) <> Type("String") Then
		Return StringValue;
	EndIf;
	
	ValueLower = Lower(StringValue);
	
	// Convert the boolean values
	// BSLLS:EmptyCodeBlock-off
	If ValueLower = "true" Then
		Return True;
	ElsIf ValueLower = "false" Then
		Return False;
	Else
		// Not a boolean value, continue processing
	EndIf;
	// BSLLS:EmptyCodeBlock-on
	
	// Try to convert to a number
	// Check that the string contains only digits, a dot and a minus sign
	If StrLen(StringValue) > 0 And StrLen(StringValue) <= MaxStringLengthForNumber() Then
		If YAxStrings.IsNumericString(StringValue) Then
			NumberValue = Number(StringValue);
			// Check that the conversion succeeded
			If Not (NumberValue = 0 And StringValue <> "0" And StringValue <> "0.0") Then
				Return NumberValue;
			EndIf;
		EndIf;
	EndIf;
	
	// Return as a string
	Return StringValue;
	
EndFunction

// ResolveRelativePath
//  Resolves a relative path taking the base directories priority into account
// Parameters:
//  Path - String - The path to resolve
//  workspacePath - String - The path to the working directory (priority 1)
//  projectPath - String - The path to the project (priority 2)
// 
// Returns:
//  String - The resolved path
Function ResolveRelativePath(Path, WorkspacePath = "", ProjectPath = "") Export
	
	If IsBlankString(Path) Then
		Return Path;
	EndIf;
	
#If Not WebClient Then

	// If the path is absolute, return it as is
	If IsAbsolutePath(Path) Then
		Return Path;
	EndIf;
	
	// Determine the base directory by priority
	BaseDirectory = "";
	
	If ValueIsFilled(WorkspacePath) Then
		BaseDirectory = WorkspacePath;
	ElsIf ValueIsFilled(ProjectPath) Then
		BaseDirectory = ProjectPath;
	Else
		// Use the program directory
		BaseDirectory = ".";
	EndIf;
	
	// Combine the paths
	Return YAxFiles.CombinePaths(BaseDirectory, Path);

#Else

	// In the web client we cannot work with paths
	Return Path;

#EndIf

EndFunction

// IsWindowsAbsolutePath
//  Checks whether the path is absolute in Windows
// 
// Parameters:
//  Path - String - The checked path
// 
// Returns:
//  Boolean - True if the path is absolute in Windows
Function IsWindowsAbsolutePath(Path)
	
	Return StrLen(Path) >= MinWindowsPathLength()
		And Mid(Path, WindowsColonPosition(), 1) = ":"
		And Mid(Path, WindowsSlashPosition(), 1) = "\";
	
EndFunction

// IsWindowsNetworkPath
//  Checks whether the path is a network path in Windows
// 
// Parameters:
//  Path - String - The checked path
// 
// Returns:
//  Boolean - True if the path is a network path in Windows
Function IsWindowsNetworkPath(Path)
	
	Return StrLen(Path) >= MinNetworkPathLength()
		And Left(Path, MinNetworkPathLength()) = "\\";
	
EndFunction

// Checks whether the path is absolute
// 
// Parameters:
//  Path - String - The checked path
// 
// Returns:
//  Boolean - True if the path is absolute
Function IsAbsolutePath(Path)
	
	If IsBlankString(Path) Then
		Return False;
	EndIf;
	
	#If Not WebClient Then
		If YAxEnvironment.IsWindows() Then
			// In Windows an absolute path starts with a drive letter and a colon (C:\)
			// or with two backslashes (\\server\)
			If IsWindowsAbsolutePath(Path) Then
				Return True;
			EndIf;
			
			If IsWindowsNetworkPath(Path) Then
				Return True;
			EndIf;
		Else
			// In Unix/Linux an absolute path starts with "/"
			If Left(Path, 1) = "/" Then
				Return True;
			EndIf;
		EndIf;
	#EndIf

	Return False;
	
EndFunction

#EndRegion
