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
		.Feature("Document posting"));
	
	Settings = YAxSmokeTests.SmokeTestTypeParameters(SettingKey());
	
	If NOT Settings.Use Then
		Return;
	EndIf;
	
	YAxTests.InTransaction().DeleteTestData();
	
	DocumentsForPosting = SmokeDocumentPostingInternalServerCall.DocumentsForPosting();
	
	If NOT ValueIsFilled(DocumentsForPosting) Then
		Return;
	EndIf;
	
	YAxTests.AddTestSuite("Document posting").Configure(YAxAllure.Suite("Document posting"));
	
	For Each DocumentDescription In DocumentsForPosting Do
		RegisterTest(DocumentDescription);
	EndDo;
	
EndProcedure

#EndRegion

#Region Private

Function SettingKey()
	
	Return "DocumentPosting";
	
EndFunction

Procedure RegisterTest(DocumentDescription)
	
	ObjectPresentation = StrTemplate("Document.%1", DocumentDescription.Name);
	TestPresentation = StrTemplate("%1.Posting of the last existing document", ObjectPresentation);
	
	YAxTests.AddServerTest("PostDocument", TestPresentation, "Posting")
		.Configure(YAxAllure
			.Story(ObjectPresentation)
			.SubSuite(DocumentDescription.Name)
			.Package("Smoke.DocumentPosting." + ObjectPresentation))
		.WithParameters(DocumentDescription);
	
EndProcedure

#Region Tests

Procedure PostDocument(DocumentDescription) Export
	
	DocumentRef = SmokeDocumentPostingInternalServerCall.LastDocument(DocumentDescription.Name);
	
	If NOT ValueIsFilled(DocumentRef) Then
		YAxUnit.Skip(StrTemplate("Existing document `Document.%1` not found", DocumentDescription.Name));
	EndIf;
	
	Try
		DocumentObject = DocumentRef.GetObject();
		DocumentObject.Write(DocumentWriteMode.Posting);
	Except
		YAxErrorRegistrationInternal.AddErrorExplanation("Document posting error");
		Raise;
	EndTry;
	
	YAxUnit.ExpectThat(DocumentObject.Ref.Posted, "The document must be posted").IsTrue();
	
EndProcedure

#EndRegion

#Region Context

Function Settings() Export
	
	Return YAxContextInternal.ContextValue(SettingsContextName());
	
EndFunction

Function SettingsContextName()
	
	Return "SmokeTests_DocumentPosting";
	
EndFunction

#EndRegion

#Region SettingsLoading

Function LoadSettings(LoadedSetting)
	
	TestSettings = DefaultSettings();
	Path = "SmokeTests.DocumentPosting";
	
	For Each Item In LoadedSetting Do
		
		IsBaseSetting = YAxSmokeTestsInternalClientServer.ReadBasicSettingItem(TestSettings,
																			 Item.Key,
																			 Item.Value,
																			 Path);
		
		If IsBaseSetting Then
			Continue;
		ElsIf YAxMetadata.MetadataTypes().Property(Item.Key) Then
			ReadMetadataTypeSettings(TestSettings, Item.Key, Item.Value, Path);
		EndIf;
		
	EndDo;
	
	Return TestSettings;
	
EndFunction

Procedure ReadMetadataTypeSettings(TestSettings, SettingName, SettingValue, Path)
	
	MetadataTypeSettings = YAxSmokeTests.BaseSettingItemDescription();
	MetadataType = YAxMetadata.MetadataTypes()[SettingName];
	
	LoadedSetting = NormalizedSettingValue(SettingValue);
	
	For Each Item In LoadedSetting Do
		IsBaseSetting = YAxSmokeTestsInternalClientServer.ReadBasicSettingItem(MetadataTypeSettings,
																			 Item.Key,
																			 Item.Value,
																			 Path);
		
		If IsBaseSetting Then
			Continue;
		EndIf;
		
		DocumentSettingDescription = DocumentSetting(Item.Value, Path + "." + SettingName + "." + Item.Key);
		MetadataTypeSettings.Insert(Item.Key, DocumentSettingDescription);
	EndDo;
	
	TestSettings.Insert(MetadataType.Name, MetadataTypeSettings);
	
EndProcedure

Function DocumentSetting(SettingValue, Path)
	
	Setting = YAxSmokeTests.BaseSettingItemDescription();
	LoadedSetting = NormalizedSettingValue(SettingValue);
	
	For Each Item In LoadedSetting Do
		
		YAxSmokeTestsInternalClientServer.ReadBasicSettingItem(Setting,
															  Item.Key,
															  Item.Value,
															  Path);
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
	
	Settings = YAxSmokeTests.BaseSettingItemDescription();
	Settings.Use = False;
	
	Return Settings;
	
EndFunction

#EndRegion

#EndRegion