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

Function UseSmokeTests() Export
	
	Return YAxSmokeTestsInternalClientServer.UseSmokeTests();
	
EndFunction

Function SmokeTestParameters() Export
	
	Return YAxSmokeTestsInternalClientServer.SmokeTestSettings();
	
EndFunction

Function SmokeTestTypeParameters(SettingKey) Export
	
	Return YAxSmokeTestsInternalClientServer.SmokeTestKindSettings(SettingKey);
	
EndFunction

Function ExcludeTest(TestKey, SettingItem) Export
	
	If Not SettingItem.Property(TestKey) Then
		Return False;
	EndIf;
	
	Return Not SettingItem[TestKey].Use;
	
EndFunction

Function BaseSettingItemDescription() Export
	
	Description = New Structure;
	Description.Insert("Exceptions", New Array);
	Description.Insert("Use", True);
	
	Return Description;
	
EndFunction

Function RandomItem(ObjectType, ObjectName, Parameters = Undefined) Export
	
	FullName = StrTemplate("%1.%2", ObjectType, ObjectName);
	ObjectDescription = YAxMetadata.MetadataObjectDescription(FullName);
	Return YAxTestData.RandomRef(ObjectDescription, SelectionConditions(Parameters, ObjectDescription));
	
EndFunction

#EndRegion

#Region Private

Function SelectionConditions(Parameters, ObjectDescription)
	
	Filter = Undefined;
	FolderAttribute = "IsFolder";
	If Parameters <> Undefined And Parameters.Property("Filter", Filter) Then
		
		GroupsAvailable = (YAxMetadata.IsCatalog(ObjectDescription)
			Or YAxMetadata.IsChartOfCharacteristicTypes(ObjectDescription))
			And ObjectDescription.Attributes.Property(FolderAttribute);
		
		If Not GroupsAvailable And Filter.Property(FolderAttribute) Then
			Filter = YAxCollections.CopyStructure(Filter, False);
			Filter.Delete(FolderAttribute);
		EndIf;
		
	EndIf;
	
	Return Filter;
	
EndFunction

#EndRegion
