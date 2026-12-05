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

// Returns the array of tests for catalogs
// 
// Returns:
//   - Array of catalog entry descriptions. A structure with the key attributes
//
Function CatalogsForWriting() Export
	
	TestParameters = OverriddenSetting(YAxSmokeTests.SmokeTestParameters(), "CatalogWriting");
	CatalogsSetting = OverriddenSetting(TestParameters, "Catalogs");
	
	Result = New Array;
	
	For Each MetadataObject In Metadata.Catalogs Do
		
		CatalogSetting = CatalogSettingForWriting(MetadataObject, CatalogsSetting);
		If CatalogSetting = Undefined Then
			Continue;
		EndIf;
		
		If CatalogSetting.Items Then
			Result.Add(CatalogEntryDescription(MetadataObject, "Items", "Item", "existing item"));
		EndIf;
		
		If CatalogSetting.Groups AND CatalogSupportsGroups(MetadataObject) Then
			Result.Add(CatalogEntryDescription(MetadataObject, "Groups", "Group", "existing group"));
		EndIf;
		
	EndDo;
	
	Return Result;
	
EndFunction

Function CatalogRef(CatalogName, SettingKey) Export
		
	Return CatalogItemRef(CatalogName, SettingKey);

EndFunction

#EndRegion

#Region Private

Function CatalogSettingForWriting(MetadataObject, CatalogsSetting)
	
	If NOT AccessRight("Update", MetadataObject) Then
		Return Undefined;
	EndIf;
	
	If YAxSmokeTestsInternalClientServer.MatchesExceptionSets(MetadataObject.Name,
															CatalogsSetting.ExceptionSets) Then
		Return Undefined;
	EndIf;
	
	ObjectSetting = OverriddenSetting(CatalogsSetting, MetadataObject.Name);
	
	If NOT ObjectSetting.Use Then
		Return Undefined;
	EndIf;
	
	Return ObjectSetting;
	
EndFunction

Function CatalogEntryDescription(MetadataObject, SettingKey, Tag, Presentation)
	
	EntryDescription = New Structure;
	EntryDescription.Insert("Type", "Catalog");
	EntryDescription.Insert("Name", MetadataObject.Name);
	EntryDescription.Insert("SettingKey", SettingKey);
	EntryDescription.Insert("Tag", Tag);
	EntryDescription.Insert("Presentation", Presentation);
	
	Return EntryDescription;
	
EndFunction

Function CatalogItemRef(CatalogName, SettingKey)

	CatalogMetadata = Metadata.Catalogs.Find(CatalogName);
	
	Query = New Query;
	
	If SettingKey = "Items" AND CatalogSupportsGroups(CatalogMetadata) Then
		GroupCondition = "AND NOT Catalogs.IsFolder";
	ElsIf SettingKey = "Groups" Then
		GroupCondition = "AND Catalogs.IsFolder";
	Else
		GroupCondition = "";
	EndIf;
	
	Query.Text = StrTemplate(
		"SELECT TOP 1
		|	Catalogs.Ref AS Ref
		|FROM
		|	Catalog.%1 AS Catalogs
		|WHERE
		|	NOT Catalogs.DeletionMark
		|	AND NOT Catalogs.Predefined
		|	%2
		|
		|ORDER BY
		|	Catalogs.Ref DESC", CatalogName, GroupCondition); // BSLLS:QueryParseError-off
	
	Selection = Query.Execute().Select();
	
	If Selection.Next() Then
		Return Selection.Ref;
	Else
		Return Undefined;
	EndIf;
		
EndFunction

Function CatalogSupportsGroups(CatalogMetadata)
	
	Return CatalogMetadata.Hierarchical
		AND CatalogMetadata.HierarchyType = Metadata.ObjectProperties.HierarchyType.HierarchyFoldersAndItems;
	
EndFunction

Function BaseSetting()
	
	Setting = New Structure;
	Setting.Insert("Use", True);
	Setting.Insert("ExceptionSets", New Array);
	Setting.Insert("Items", True);
	Setting.Insert("Groups", True);
	
	Return Setting;
	
EndFunction

Function OverriddenSetting(SourceSetting, Key)
	
	CurrentSetting = YAxCollections.StructureValue(SourceSetting, Key);
	
	If CurrentSetting = Undefined Then
		Return SourceSetting;
	EndIf;
	
	Setting = BaseSetting();
	FillPropertyValues(Setting, SourceSetting);
	
	SettingType = TypeOf(CurrentSetting);
	
	If SettingType = Type("Boolean") Then
		CurrentSetting = New Structure("Use", CurrentSetting);
	ElsIf CurrentSetting.Property("Exceptions") And ValueIsFilled(CurrentSetting.Exceptions) Then
		Exceptions = YAxSmokeTestsInternalClientServer.NormalizedExceptionSetting(CurrentSetting.Exceptions);
		
		ExceptionSets = YAxCollections.CopyArray(Setting.ExceptionSets, False);
		ExceptionSets.Add(Exceptions);
		
		Setting.ExceptionSets = ExceptionSets;
	EndIf;
	
	YAxCollections.AppendStructure(Setting, CurrentSetting);
	
	Return Setting;
	
EndFunction

#EndRegion