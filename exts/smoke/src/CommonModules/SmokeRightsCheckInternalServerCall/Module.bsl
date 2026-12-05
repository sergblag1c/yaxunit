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

Function RightsChecks() Export
	
	RightsCheckSettings = YAxCollections.StructureValue(YAxSmokeTests.SmokeTestParameters(), "RightsCheck");
	
	Result = New Structure;
	
	InteractiveDeletionKey = "InteractiveDeletion";
	Result.Insert(InteractiveDeletionKey, MissingRightChecks(RightsCheckSettings,
						InteractiveDeletionKey, InteractiveDeletionKey,
						"Interactive deletion", "no interactive deletion right"));
	
	MarkedInteractiveDeletionKey = "InteractiveDeletionOfMarkedObjects";
	Result.Insert(MarkedInteractiveDeletionKey, MissingRightChecks(RightsCheckSettings,
						MarkedInteractiveDeletionKey, MarkedInteractiveDeletionKey,
						"Interactive deletion of marked objects", "no interactive deletion right for marked objects"));
	
	Result.Insert("NonAdminRead", NonAdminReadChecks(RightsCheckSettings));
	
	Return Result;
	
EndFunction

Function RolesWithRight(MetadataFullName, Right, RoleExceptions) Export
	
	Result = New Array;
	MetadataObject = Metadata.FindByFullName(MetadataFullName);
	
	If MetadataObject = Undefined Then
		Return Result;
	EndIf;
	
	For Each Role In Metadata.Roles Do
		
		If IsRoleExcludedFromCheck(Role, RoleExceptions) Then
			Continue;
		EndIf;
		
		Try
			HasRight = AccessRight(Right, MetadataObject, Role);
		Except
			HasRight = False;
		EndTry;
		
		If HasRight Then
			Result.Add(Role.Name);
		EndIf;
		
	EndDo;
	
	Return Result;
	
EndFunction

#EndRegion

#Region Private

Function MissingRightChecks(RightsCheckSettings, CheckKey, Right, Tag, Presentation)
	
	CheckSetting = CheckKindSetting(RightsCheckSettings, CheckKey);
	
	Result = New Array;
	
	If NOT CheckSetting.Use Then
		Return Result;
	EndIf;
	
	For Each CollectionName In MetadataCollectionsForInteractiveDeletion() Do
		AddMetadataCollectionChecks(Result, CollectionName, CheckSetting, CheckKey, Right, Tag, Presentation);
	EndDo;
	
	Return Result;
	
EndFunction

Function NonAdminReadChecks(RightsCheckSettings)
	
	CheckKey = "NonAdminRead";
	CheckSetting = CheckKindSetting(RightsCheckSettings, CheckKey);
	
	Result = New Array;
	
	If NOT CheckSetting.Use Then
		Return Result;
	EndIf;
	
	For Each CollectionName In MetadataCollectionsForNonAdminRead() Do
		AddMetadataCollectionChecks(Result, CollectionName, CheckSetting, CheckKey,
									"Read", "Read by non-administrators", "non-administrators have read access");
	EndDo;
	
	Return Result;
	
EndFunction

Procedure AddMetadataCollectionChecks(Result, CollectionName, CheckSetting, CheckKey, Right, Tag, Presentation)
	
	For Each MetadataObject In Metadata[CollectionName] Do
		
		If YAxSmokeTestsInternalClientServer.MatchesExceptionSets(MetadataObject.Name,
			CheckSetting.ExceptionSets) Then
			
			Continue;
		EndIf;
		
		Result.Add(RightCheckDescription(MetadataObject, CollectionName, CheckKey, Right,
										Tag, Presentation, CheckSetting.RoleExceptions));
		
	EndDo;
	
EndProcedure

Function RightCheckDescription(MetadataObject, CollectionName, CheckKey, Right, Tag, Presentation, RoleExceptions)
	
	CheckDescription = New Structure;
	CheckDescription.Insert("Name", MetadataObject.Name);
	CheckDescription.Insert("FullName", MetadataObject.FullName());
	CheckDescription.Insert("CollectionName", CollectionName);
	CheckDescription.Insert("CheckKey", CheckKey);
	CheckDescription.Insert("Right", Right);
	CheckDescription.Insert("Tag", Tag);
	CheckDescription.Insert("Presentation", Presentation);
	CheckDescription.Insert("RoleExceptions", RoleExceptions);
	
	Return CheckDescription;
	
EndFunction

Function CheckKindSetting(RightsCheckSettings, CheckKey)
	
	Setting = BaseCheckKindSetting();
	CurrentSetting = YAxCollections.StructureValue(RightsCheckSettings, CheckKey);
	
	If CurrentSetting = Undefined Then
		Return Setting;
	EndIf;
	
	If TypeOf(CurrentSetting) = Type("Boolean") Then
		CurrentSetting = New Structure("Use", CurrentSetting);
	ElsIf CurrentSetting.Property("Exceptions") And ValueIsFilled(CurrentSetting.Exceptions) Then
		Exceptions = YAxSmokeTestsInternalClientServer.NormalizedExceptionSetting(CurrentSetting.Exceptions);
		Setting.ExceptionSets.Add(Exceptions);
	EndIf;
	
	YAxCollections.AppendStructure(Setting, CurrentSetting);
	
	If CurrentSetting.Property("RoleExceptions") Then
		Setting.RoleExceptions = YAxSmokeTestsInternalClientServer.NormalizedExceptionSetting(
										CurrentSetting.RoleExceptions);
	EndIf;
	
	Return Setting;
	
EndFunction

Function BaseCheckKindSetting()
	
	Setting = New Structure;
	Setting.Insert("Use", True);
	Setting.Insert("ExceptionSets", New Array);
	Setting.Insert("RoleExceptions", New Array);
	
	Return Setting;
	
EndFunction

Function IsRoleExcludedFromCheck(Role, RoleExceptions)
	
	Return Metadata.MainRoles.Contains(Role)
		Or YAxSmokeTestsInternalClientServer.MatchesExceptions(Role.Name, RoleExceptions);
	
EndFunction

Function MetadataCollectionsForInteractiveDeletion()
	
	Collections = New Array;
	Collections.Add("ExchangePlans");
	Collections.Add("Catalogs");
	Collections.Add("Documents");
	Collections.Add("ChartsOfCharacteristicTypes");
	Collections.Add("ChartsOfAccounts");
	Collections.Add("ChartsOfCalculationTypes");
	Collections.Add("BusinessProcesses");
	Collections.Add("Tasks");
	
	Return Collections;
	
EndFunction

Function MetadataCollectionsForNonAdminRead()
	
	Collections = New Array;
	Collections.Add("ExchangePlans");
	Collections.Add("Constants");
	Collections.Add("Catalogs");
	Collections.Add("Documents");
	Collections.Add("ChartsOfCharacteristicTypes");
	Collections.Add("ChartsOfAccounts");
	Collections.Add("ChartsOfCalculationTypes");
	Collections.Add("InformationRegisters");
	Collections.Add("AccumulationRegisters");
	Collections.Add("AccountingRegisters");
	Collections.Add("CalculationRegisters");
	Collections.Add("BusinessProcesses");
	Collections.Add("Tasks");
	
	Return Collections;
	
EndFunction

#EndRegion