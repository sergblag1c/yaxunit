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

// LoadTests
// 	Reads test sets (test modules) from extensions
// Parameters:
//  TestRunParameters - see YAxFactory.LaunchParameters
//
// Returns:
//  Array of see YAxFactoryInternal.TestModuleDescription - A set of test module descriptions that hold information about the tests to be run
Function LoadTests(TestRunParameters) Export

	YAxFilteringInternal.SetContext(TestRunParameters);
	
	TestModulesList = TestModules();
	
	Result = TestScenarios(TestModulesList, TestRunParameters);
	
	YAxDependenciesInternalClient.DeduplicateDependencies(Result);
	
	ClearStateValues();
	
	Return Result;
	
EndFunction

#EndRegion

#Region Private

// TestModules
//  Returns descriptions of the modules containing tests
// Returns:
//  Array of see YAxMetadataInternalServerCall.ModuleMetadata - Test modules
Function TestModules()
	
	KeysMap = StateKeys();
	
	TestModulesList = YAxTestExecutionStateInternal.StageStateValue(KeysMap.TestModules);
	
	If YAxTestExecutionStateInternal.StageStateValue(KeysMap.TestModulesLoaded, False) Then
		Return TestModulesList;
	EndIf;
	
	FilteredModulesList = FilteredModules();
	
	FailedModuleName = YAxTestExecutionStateInternal.StageStateValue(KeysMap.CurrentModule);
	SkipUntilFailedModule = FailedModuleName <> Undefined;
	
	If TestModulesList = Undefined Then
		TestModulesList = New Array;
		YAxTestExecutionStateInternal.SetStageStateValue(KeysMap.TestModules, TestModulesList);
	EndIf;
	
	For Each ModuleDescription In FilteredModulesList Do
		
		If SkipUntilFailedModule Then
			If ModuleDescription.Name = FailedModuleName Then
				SkipUntilFailedModule = False;
			EndIf;
			
			Continue;
		EndIf;
		
		YAxTestExecutionStateInternal.SetStageStateValue(KeysMap.CurrentModule, ModuleDescription.Name);
		
		If Not YAxReaderInternal.IsTestModule(ModuleDescription) Then
			YAxLogging.Debug("	Skipped, not a test module");
		Else
			YAxLogging.Debug("	Added");
			TestModulesList.Add(ModuleDescription);
		EndIf;
		
	EndDo;
	
	YAxTestExecutionStateInternal.SetStageStateValue(KeysMap.TestModulesLoaded, True);
	YAxTestExecutionStateInternal.SetStageStateValue(KeysMap.CurrentModule, Undefined);
	
	Return TestModulesList;
	
EndFunction

Function FilteredModules()
	
	KeysMap = StateKeys();
	
	ExtensionModules = YAxMetadataInternalServerCall.ExtensionModules();
	EngineModuleNames = YAxMetadataInternalServerCall.EngineModuleNames();
	
	FilteredModulesList = YAxTestExecutionStateInternal.StageStateValue(KeysMap.FilteredModules);
	
	If FilteredModulesList = Undefined Then
		
		FilteredModulesList = New Array;
		
		For Each ModuleDescription In ExtensionModules Do
			
			If EngineModuleNames.Find(ModuleDescription.Name) <> Undefined Then
				Continue;
			EndIf;
			
			YAxLogging.Debug("Analyzing module: " + ModuleDescription.Name);
			
			If Not YAxFilteringInternal.IsSuitableModule(ModuleDescription) Then
				YAxLogging.Debug("	Skipped, does not match the filter");
			Else
				FilteredModulesList.Add(ModuleDescription);
			EndIf;
			
		EndDo;
		
		YAxTestExecutionStateInternal.SetStageStateValue(KeysMap.FilteredModules, FilteredModulesList);
		
	EndIf;
	
	Return FilteredModulesList;
	
EndFunction

Function TestScenarios(TestModulesList, TestRunParameters)
	
	KeysMap = StateKeys();
	
	Result = YAxTestExecutionStateInternal.StageStateValue(KeysMap.RegisteredModuleScenarios);
	
	If Result = Undefined Then
		Result = New Array;
		YAxTestExecutionStateInternal.SetStageStateValue(KeysMap.RegisteredModuleScenarios, Result);
	EndIf;
	
	FailedModuleName = YAxTestExecutionStateInternal.StageStateValue(KeysMap.CurrentModule);
	If FailedModuleName <> Undefined Then
		ErrorText = StrTemplate("Failed to load scenarios of module `%1`, see the error details above.", FailedModuleName);
		YAxCommon.MessageToUser(ErrorText);
		YAxLogging.Error(ErrorText);
	EndIf;
	
	SkipUntilFailedModule = FailedModuleName <> Undefined;
	
	For Each ModuleDescription In TestModulesList Do
		
		If SkipUntilFailedModule Then
			If ModuleDescription.Name = FailedModuleName Then
				ExecutionError = YAxTestExecutionStateInternal.LastStageError();
				If ExecutionError <> Undefined Then
					TestModuleDescription = YAxReaderInternal.TestModuleDescriptionWithError(ModuleDescription, ExecutionError);
				Else
					TestModuleDescription = YAxReaderInternal.TestModuleDescriptionWithError(ModuleDescription, "Test loading error");
				EndIf;
				Result.Add(TestModuleDescription);
				SkipUntilFailedModule = False;
			EndIf;
			
			Continue;
		EndIf;
		
		YAxTestExecutionStateInternal.SetStageStateValue(KeysMap.CurrentModule, ModuleDescription.Name);
		TestModuleDescription = RegisteredModuleScenarios(ModuleDescription, TestRunParameters);
		
		If TestModuleDescription = Undefined Then
			Continue;
		EndIf;
		
		Result.Add(TestModuleDescription);
		
	EndDo;
	
	Return Result;
	
EndFunction

Function RegisteredModuleScenarios(ModuleMetadata, RunParameters)
	
	// TODO Filtering by paths
	ModuleDescription = Undefined;
	
#If ThickClientOrdinaryApplication Then
	If ModuleMetadata.OrdinaryApplicationClient Then
		ModuleDescription = YAxReaderInternal.ModuleExecutableScenarios(ModuleMetadata);
	ElsIf ModuleMetadata.Server Then
		ModuleDescription = YAxReaderInternalServerCall.ModuleExecutableScenarios(ModuleMetadata);
		YAxLoggingInternal.OutputServerMessages();
	EndIf;
#ElsIf ThickClientManagedApplication Or ThinClient Then
	If ModuleMetadata.ManagedApplicationClient Then
		ModuleDescription = YAxReaderInternal.ModuleExecutableScenarios(ModuleMetadata);
	ElsIf ModuleMetadata.Server Then
		ModuleDescription = YAxReaderInternalServerCall.ModuleExecutableScenarios(ModuleMetadata);
		YAxLoggingInternal.OutputServerMessages();
	EndIf;
#Else
	Raise "Reading the list of module tests in an unavailable context";
#EndIf
	
	Return ModuleDescription;
	
EndFunction

Procedure ClearStateValues()
	
	For Each KeyValueItem In StateKeys() Do
		YAxTestExecutionStateInternal.DeleteStageStateValue(KeyValueItem.Value);
	EndDo;
	
EndProcedure

Function StateKeys()
	
	KeysMap = New Structure;
	KeysMap.Insert("TestModules", "Loading_TestModules");
	KeysMap.Insert("TestModulesLoaded", "Loading_TestModulesLoaded");
	KeysMap.Insert("CurrentModule", "Loading_CurrentModule");
	KeysMap.Insert("FilteredModules", "Load_FilteredModules");
	KeysMap.Insert("RegisteredModuleScenarios", "Load_RegisteredModuleScenarios");
	
	Return KeysMap;
	
EndFunction

#EndRegion
