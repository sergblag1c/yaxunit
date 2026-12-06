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

// Runs the tests of the module sets. Returns the run result
// This is a wrapper for running on the server
// 
// Parameters:
//  TestSetIds - Array of String - Test set identifiers, see YAxRunnerInternalServer.ServerTestStorage
//  TestModuleId - String - Test module identifier, see YAxRunnerInternalServer.ServerTestStorage
//  ContinueExecution - Boolean - Continue testing the module after a critical error in it
//  CriticalError - ErrorInfo - Information about the critical error
// 
// Returns:
//  Array of see YAxFactory.ExecutableTestSetDescription - The result of running the test sets
Function RunTestSetGroup(Val TestSetIds,
						 Val TestModuleId,
						 Val ContinueExecution,
						 Val CriticalError) Export
	
	Storage = YAxRunnerInternalServer.ServerTestStorage();
	
	TestModule = Storage[TestModuleId];
	Sets = New Array();
	
	For Each ItemId In TestSetIds Do
		Sets.Add(Storage[ItemId]);
	EndDo;
	
	Return YAxRunnerInternalClientServer.RunTestSetGroup(Sets, TestModule, ContinueExecution, CriticalError);
	
EndFunction

// Saves the information about the test scenarios.
// 
// Parameters:
//  TestModules - Array of see YAxFactory.ExecutableTestModuleDescription
Procedure SaveTestScenarioInfo(Val TestModules) Export
	
	YAxRunnerInternalServer.SaveTestScenarioInfo(TestModules);
	
EndProcedure

Function CreateExternalDataProcessor(Val ModuleDescription) Export
	
	ObjectModuleText = ?(ModuleDescription.Server, ModuleDescription.Text, "");
	OrdinaryFormModuleText = ?(ModuleDescription.OrdinaryClient, ModuleDescription.Text, "");
	ManagedFormModuleText = ?(ModuleDescription.ManagedClient, ModuleDescription.Text, "");
	
	Data = YAxExternalDataProcessorsInternalServer.CompileExternalDataProcessor(ObjectModuleText,
																					 OrdinaryFormModuleText,
																					 ManagedFormModuleText);
	
	Return ExternalDataProcessors.Connect(PutToTempStorage(Data), ModuleDescription.ModuleName, False);
	
EndFunction

Function ExternalDataProcessorScenarios(Val ProcessorName, Val ModuleDescription) Export
	
	Return YAxRunnerInternalClientServer.ExternalDataProcessorScenarios(ProcessorName, ModuleDescription);
	
EndFunction

#EndRegion
