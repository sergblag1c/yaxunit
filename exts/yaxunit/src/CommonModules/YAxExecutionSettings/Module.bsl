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

#Region Public

#Region TestSettings

// Returns the "InTransaction" setting value for the current executable object (test, suite, module)
// 
// Returns:
//  Boolean
Function InTransaction() Export
	
	ParameterName = YAxFactory.TestExecutionParameters().InTransaction;
	
	Return TestSettingValue(ParameterName, False);
	
EndFunction

// Returns the "TestDataDeletion" setting value for the current executable object (test, suite, module)
// 
// Returns:
//  Boolean
Function DeleteTestData() Export
	
	ParameterName = YAxFactory.TestExecutionParameters().TestDataDeletion;
	
	Return TestSettingValue(ParameterName, False);
	
EndFunction

// Returns the "Before" setting value for the current executable object (test, suite, module)
// Returns the name of the assigned event handler (method name) "Before".
// 
// Returns:
//  String
Function Before() Export
	
	ParameterName = YAxFactory.TestExecutionParameters().Before;
	
	Return TestSettingValue(ParameterName, "", True);
	
EndFunction

// Returns the "After" setting value for the current executable object (test, suite, module)
// Returns the name of the assigned event handler (method name) "After".
// 
// Returns:
//  String
Function After() Export
	
	ParameterName = YAxFactory.TestExecutionParameters().After;
	
	Return TestSettingValue(ParameterName, "", True);
	
EndFunction

// Returns the value of an arbitrary setting for the current executable object (test, suite, module)
// 
// Parameters:
//  SettingName - String - Setting name, see YAxFactory.TestExecutionParameters
//  DefaultValue - Arbitrary - Default value
//  StrictLevel - Boolean - Whether the presence of the setting in the parent items must be checked.
//  							  False - By default, the value is searched for in the parents (suite, module)
//  							          if it is not set for the current item.
//  							  True - The setting is retrieved only for the current item.
// 
// Returns:
//  Arbitrary, Undefined, Boolean, String - Test setting value
Function TestSettingValue(SettingName, DefaultValue, StrictLevel = False) Export
	
	Value = DefaultValue;
	ExecutionContext = YAxContextInternal.ExecutionContext();
	
	If StrictLevel Then
		
		CurrentExecutionContext = YAxContextInternal.CurrentLevelExecutionContext();
		
		If CurrentExecutionContext <> Undefined Then
			Value = YAxCollections.StructureValue(CurrentExecutionContext.ExecutionSettings, SettingName, DefaultValue);
		EndIf;
		
	ElsIf ExecutionContext.Test <> Undefined And ExecutionContext.Test.ExecutionSettings.Property(SettingName) Then
		
		Value = ExecutionContext.Test.ExecutionSettings[SettingName];
		
	ElsIf ExecutionContext.Set <> Undefined And ExecutionContext.Set.ExecutionSettings.Property(SettingName) Then
		
		Value = ExecutionContext.Set.ExecutionSettings[SettingName];
		
	ElsIf ExecutionContext.Module <> Undefined And ExecutionContext.Module.ExecutionSettings.Property(SettingName) Then
		
		Value = ExecutionContext.Module.ExecutionSettings[SettingName];
		
	Else
		
		GlobalSettings = YAxContextInternal.GlobalExecutionSettings();
		
		If GlobalSettings.Property(SettingName) Then
			Value = GlobalSettings[SettingName];
		EndIf;
		
	EndIf;
	
	Return Value;
	
EndFunction

#EndRegion

#Region SessionSettings

// Returns the global execution settings specified in the launch settings file, the `settings` object
// 
// Returns:
//  Structure, Undefined - Global settings
Function GlobalExecutionSettings() Export
	
	//@skip-check constructor-function-return-section
	Return YAxContextInternal.GlobalExecutionSettings();
	
EndFunction

// Returns the path to the project folder specified in the settings file - `projectPath`
// 
// Returns:
//  String - Project folder
Function ProjectFolder() Export
	
	Return YAxContextInternal.LaunchParameters().projectPath;
	
EndFunction

#EndRegion

#EndRegion
