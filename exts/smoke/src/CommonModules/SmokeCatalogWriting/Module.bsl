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
	
	// The basic Allure tags for smoke tests are set here and must come first
	YAxTests.Configure(YAxAllure
		.Epic("Smoke tests")
		.ParentSuite("Smoke tests")
		.Feature("Catalog writing"));
	
	Settings = YAxSmokeTests.SmokeTestTypeParameters(SettingKey());
	
	If NOT Settings.Use Then
		Return;
	EndIf;
	
	YAxTests.InTransaction().DeleteTestData();
	
	CatalogsForWriting = SmokeCatalogWritingInternalServerCall.CatalogsForWriting();
	
	If NOT ValueIsFilled(CatalogsForWriting) Then
		Return;
	EndIf;
	
	YAxTests.AddTestSuite("Catalog writing").Configure(YAxAllure.Suite("Catalog writing"));
	
	For Each CatalogDescription In CatalogsForWriting Do
		RegisterTest(CatalogDescription);
	EndDo;
	
EndProcedure

#EndRegion

#Region Private

Function SettingKey()
	
	Return "CatalogWriting";
	
EndFunction

Procedure RegisterTest(CatalogDescription)
	
	ObjectPresentation = StrTemplate("Catalog.%1", CatalogDescription.Name);
	TestPresentation = StrTemplate("%1.%2", ObjectPresentation, CatalogDescription.Presentation);
	
	YAxTests.AddServerTest("WriteCatalog", TestPresentation, CatalogDescription.Tag)
		.Configure(YAxAllure
			.Story(ObjectPresentation)
			.SubSuite(CatalogDescription.Name)
			.Package("Smoke.CatalogWriting." + ObjectPresentation + "." + CatalogDescription.SettingKey))
		.WithParameters(CatalogDescription);
	
EndProcedure

#EndRegion

#Region Tests

Procedure WriteCatalog(CatalogDescription) Export
	
	CatalogRef = SmokeCatalogWritingInternalServerCall.CatalogRef(
		CatalogDescription.Name, CatalogDescription.SettingKey);
	
	If NOT ValueIsFilled(CatalogRef) Then
		YAxUnit.Skip(StrTemplate("No suitable `Catalog.%1` catalog entry found for the `%2` scenario",
							CatalogDescription.Name, CatalogDescription.SettingKey));
	EndIf;
	
	Try
		CatalogObject = CatalogRef.GetObject();
		CatalogObject.Write();
	Except
		YAxErrorRegistrationInternal.AddErrorExplanation(StrTemplate("Error writing the `%1` catalog, `%2` scenario",
														CatalogDescription.Name, CatalogDescription.SettingKey));
		Raise;
	EndTry;
		
EndProcedure

#EndRegion

#Region Context

Function Settings() Export
	
	Return YAxContextInternal.ContextValue(SettingsContextName());
	
EndFunction

Function SettingsContextName()
	
	Return "SmokeTests_CatalogWriting";
	
EndFunction

#EndRegion

#Region SettingsLoading

Function LoadSettings(LoadedSetting)
	
	Path = "SmokeTests.CatalogWriting";
	TestSettings = DefaultSettings();
	
	For Each Item In LoadedSetting Do
		
		IsBaseSetting = YAxSmokeTestsInternalClientServer.ReadBasicSettingItem(TestSettings,
																			 Item.Key,
																			 Item.Value,
																			 Path);
		
		If IsBaseSetting Then
			Continue;
		ElsIf IsItemsAndGroupsSetting(Item.Key) Then
			TestSettings.Insert(Item.Key, Item.Value);
		ElsIf YAxMetadata.MetadataTypes().Property(Item.Key) Then
			ReadMetadataTypeSettings(TestSettings, Item.Key, Item.Value, Path);
		EndIf;
		
	EndDo;
	
	Return TestSettings;
	
EndFunction

Procedure ReadMetadataTypeSettings(TestSettings, SettingName, SettingValue, Path)
	
	MetadataTypeSettings = BaseCatalogWritingSettingDescription();
	MetadataType = YAxMetadata.MetadataTypes()[SettingName];
	
	LoadedSetting = NormalizedSettingValue(SettingValue);
	
	For Each Item In LoadedSetting Do
		IsBaseSetting = YAxSmokeTestsInternalClientServer.ReadBasicSettingItem(MetadataTypeSettings,
																			 Item.Key,
																			 Item.Value,
																			 Path);
		
		If IsBaseSetting Then
			Continue;
		ElsIf IsItemsAndGroupsSetting(Item.Key) Then
			MetadataTypeSettings.Insert(Item.Key, Item.Value);
			Continue;
		EndIf;
		
		CatalogSettingDescription = CatalogSetting(Item.Value, Path + "." + SettingName + "." + Item.Key);
		MetadataTypeSettings.Insert(Item.Key, CatalogSettingDescription);
	EndDo;
	
	TestSettings.Insert(MetadataType.Name, MetadataTypeSettings);
	
EndProcedure

Function CatalogSetting(SettingValue, Path)
	
	Setting = BaseCatalogWritingSettingDescription();
	LoadedSetting = NormalizedSettingValue(SettingValue);
	
	For Each Item In LoadedSetting Do
		
		IsBaseSetting = YAxSmokeTestsInternalClientServer.ReadBasicSettingItem(Setting,
																			 Item.Key,
																			 Item.Value,
																			 Path);
		
		If IsBaseSetting Then
			Continue;
		ElsIf IsItemsAndGroupsSetting(Item.Key) Then
			Setting.Insert(Item.Key, Item.Value);
		EndIf;
		
	EndDo;
	
	Return Setting;
	
EndFunction

Function NormalizedSettingValue(Setting)
	
	If TypeOf(Setting) = Type("Boolean") Then
		Return New Structure("Use", Setting);
	Else
		Return Setting;
	EndIf;
	
EndFunction

Function DefaultSettings()
	
	Settings = BaseCatalogWritingSettingDescription();
	Settings.Use = False;
	
	Return Settings;
	
EndFunction

Function BaseCatalogWritingSettingDescription()
	
	Setting = YAxSmokeTests.BaseSettingItemDescription();
	Setting.Insert("Items", True);
	Setting.Insert("Groups", True);
	
	Return Setting;
	
EndFunction

Function IsItemsAndGroupsSetting(Key)
	
	Return Key = "Items" Or Key = "Groups";
	
EndFunction

#EndRegion