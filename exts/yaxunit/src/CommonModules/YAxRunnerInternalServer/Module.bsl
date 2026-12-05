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

#Region Internal

Function ServerTestStorage() Export
	
	StorageAddress = YAxContextInternal.ContextValue(TestStorageContextName());
	
	If StorageAddress = Undefined Then
		Raise "Failed to get the address of the server test storage.
			|The transaction may be broken. TransactionActive=" + TransactionActive();
	EndIf;
	
	Return GetFromTempStorage(StorageAddress);
	
EndFunction

Procedure SaveTestScenarioInfo(TestModules) Export
	
	Storage = New Map();
	
	For Each SourceModule In TestModules Do
		
		ModuleCopy = YAxCollections.CopyStructure(SourceModule, False);
		ItemId = YAxRunnerInternalClientServer.TestModuleId(ModuleCopy);
		
		Storage.Insert(ItemId, ModuleCopy);
		
		For Each SetItem In SourceModule.TestSets Do
			
			ItemId = YAxRunnerInternalClientServer.TestSetId(ModuleCopy, SetItem);
			Storage.Insert(ItemId, SetItem);
			
			For Each TestItem In SetItem.Tests Do
				
				ItemId = YAxRunnerInternalClientServer.TestId(ModuleCopy, SetItem, TestItem);
				Storage.Insert(ItemId, TestItem);
				
			EndDo;
			
		EndDo;
		
		ModuleCopy.TestSets = New Array; // No longer needed, so clear it
		
	EndDo;
	
	StorageAddress = PutToTempStorage(Storage, New UUID());
	YAxContextInternal.SetContextValue(TestStorageContextName(), StorageAddress, True);
	
EndProcedure

#EndRegion

#Region Private

Function TestStorageContextName()
	
	Return "TestScenarioStorage";
	
EndFunction

#EndRegion
