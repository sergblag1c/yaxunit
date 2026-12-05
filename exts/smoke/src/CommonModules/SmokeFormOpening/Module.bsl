//©///////////////////////////////////////////////////////////////////////////©//
//
//  Copyright 2021-2026 BIA-Technologies Limited Liability Company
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
		.Feature("Form opening"));
	
	Settings = YAxSmokeTests.SmokeTestTypeParameters(SettingKey());
	
	If NOT Settings.Use Then
		Return;
	EndIf;
	
	YAxTests.InTransaction().DeleteTestData();
	
	TestTree = SmokeFormOpeningInternalServerCall.TestTypes();
	TestTypeParameters = SmokeFormOpeningInternalClientServer.TestTypeParameters();
	
	For Each MetadataCollection In TestTree Do
	
		YAxTests.AddTestSuite(MetadataCollection.CollectionName)
			.Configure(YAxAllure.Suite(MetadataCollection.CollectionName));
		
		For Each MetadataItem In MetadataCollection.Objects Do
			
			ObjectDescription = New Structure("Type, Name", MetadataCollection.Type, MetadataItem.Name);
			
			For Each TestType In MetadataItem.TestTypes Do
				
				RegisterTest(ObjectDescription, TestType, TestTypeParameters[TestType].Presentation);
				
			EndDo;
			
		EndDo;
		
	EndDo;
	
EndProcedure

#EndRegion

#Region Private

Function SettingKey()
	
	Return "FormOpening";
	
EndFunction

Procedure RegisterTest(ObjectDescription, TestType, Presentation)
	
	MethodName = StrTemplate("OpenForm_%1", TestType);
	TestPresentation = StrTemplate("%1.%2. Form %3", ObjectDescription.Type, ObjectDescription.Name, Presentation);
	
	ObjectPresentation = StrTemplate("%1.%2", ObjectDescription.Type, ObjectDescription.Name);
	YAxTests.AddClientTest(MethodName, TestPresentation, YAxCollections.ValueToArray(TestType))
		.Configure(YAxAllure
			.Story(ObjectPresentation)
			.SubSuite(ObjectDescription.Name)
			.Package("Smoke.FormOpening." + ObjectPresentation))
	.WithParameters(ObjectDescription);
	
EndProcedure

#Region Tests

Procedure OpenForm_New(ObjectDescription) Export
	
	OpenAndCloseForm(ObjectDescription, "ObjectForm");
	
EndProcedure

Procedure OpenForm_NewGroup(ObjectDescription) Export
	
	OpenAndCloseForm(ObjectDescription, "FolderForm");
	
EndProcedure

Procedure OpenForm_Existing(ObjectDescription) Export
	
	Parameters = New Structure("Filter", New Structure("IsFolder", False));
	Key = YAxSmokeTests.RandomItem(ObjectDescription.Type, ObjectDescription.Name, Parameters);
	
	If NOT ValueIsFilled(Key) Then
		YAxUnit.Skip(StrTemplate("Failed to find an existing object of the `%1.%2` type", ObjectDescription.Type, ObjectDescription.Name));
	EndIf;
	
	OpenAndCloseForm(ObjectDescription, "ObjectForm", Key);
	
EndProcedure

Procedure OpenForm_ExistingGroup(ObjectDescription) Export
	
	Parameters = New Structure("Filter", New Structure("IsFolder", True));
	Key = YAxSmokeTests.RandomItem(ObjectDescription.Type, ObjectDescription.Name, Parameters);
	
	If NOT ValueIsFilled(Key) Then
		YAxUnit.Skip(StrTemplate("Failed to find an existing group of the `%1.%2` type", ObjectDescription.Type, ObjectDescription.Name));
	EndIf;
	
	OpenAndCloseForm(ObjectDescription, "FolderForm", Key);
	
EndProcedure

Procedure OpenForm_Copied(ObjectDescription) Export
	
	Parameters = New Structure("Filter", New Structure("IsFolder", False));
	Key = YAxSmokeTests.RandomItem(ObjectDescription.Type, ObjectDescription.Name, Parameters);
	
	If NOT ValueIsFilled(Key) Then
		YAxUnit.Skip(StrTemplate("Failed to find an existing object of the `%1.%2` type", ObjectDescription.Type, ObjectDescription.Name));
	EndIf;
	
	OpenAndCloseForm(ObjectDescription, "ObjectForm", Key, "CopyValue");
	
EndProcedure

Procedure OpenForm_CopiedGroup(ObjectDescription) Export
	
	Parameters = New Structure("Filter", New Structure("IsFolder", True));
	Key = YAxSmokeTests.RandomItem(ObjectDescription.Type, ObjectDescription.Name, Parameters);
	
	If NOT ValueIsFilled(Key) Then
		YAxUnit.Skip(StrTemplate("Failed to find an existing group of the `%1.%2` type", ObjectDescription.Type, ObjectDescription.Name));
	EndIf;
	
	OpenAndCloseForm(ObjectDescription, "FolderForm", Key);
	
EndProcedure

Procedure OpenForm_List(ObjectDescription) Export
	
	OpenAndCloseForm(ObjectDescription, "ListForm");
	
EndProcedure

Procedure OpenForm_Choice(ObjectDescription) Export
	
	OpenAndCloseForm(ObjectDescription, "ChoiceForm");
	
EndProcedure

Procedure OpenForm_GroupChoice(ObjectDescription) Export
	
	OpenAndCloseForm(ObjectDescription, "FolderChoiceForm");
	
EndProcedure

Procedure OpenForm_Main(ObjectDescription) Export
	
	OpenAndCloseForm(ObjectDescription, "Form");
	
EndProcedure

Procedure OpenForm_Settings(ObjectDescription) Export
	
	OpenAndCloseForm(ObjectDescription, "SettingsForm");
	
EndProcedure

Procedure OpenForm_Variants(ObjectDescription) Export
	
	OpenAndCloseForm(ObjectDescription, "VariantForm");
	
EndProcedure

Procedure OpenForm_Common(ObjectDescription) Export
	
	OpenAndCloseForm(ObjectDescription, "CommonForm");
	
EndProcedure

Procedure OpenAndCloseForm(ObjectMetadata, FormName, Key = Undefined, KeyAttributeName = "Key")
	
	If ObjectMetadata.Type = "CommonForm" Then
		FormFullName = StrTemplate("%1.%2", ObjectMetadata.Type, ObjectMetadata.Name);
	Else
		FormFullName = StrTemplate("%1.%2.%3", ObjectMetadata.Type, ObjectMetadata.Name, FormName);
	EndIf;
	
	YAxLogging.Debug("Opening the form: " + FormFullName);
	YAxLogging.Debug(StrTemplate("	%1(ref): %2", KeyAttributeName, Key));
	
	Parameters = New Structure(KeyAttributeName, Key);
	
	Try
		//@skip-check use-non-recommended-method
		Form = GetForm(FormFullName, Parameters, , New UUID); // BSLLS:GetFormMethod-off
	Except
		YAxErrorRegistrationInternal.AddErrorExplanation("Error getting (creating) the form");
		Raise;
	EndTry;
	
	YAxUnit.ExpectThat(Form)
		.NotEqual(Undefined, "Failed to get the form");
	
	IsManagedForm = IsManagedForm(Form);
	YAxLogging.Debug("	Form type: " + Format(IsManagedForm, "BF='Ordinary form'; BT='Managed form';"));
	
	Try
		Form.Open();
	Except
		YAxErrorRegistrationInternal.AddErrorExplanation("Error opening the form");
		Raise;
	EndTry;
	
	YAxUnit.ExpectThat(Form.Opened(), "Failed to open the form")
		.IsTrue();
	
	Try
		If IsManagedForm Then
			Form.RefreshDataRepresentation();
		Else
			Form.Refresh();
		EndIf;
	Except
		YAxErrorRegistrationInternal.AddErrorExplanation("Error refreshing the form data");
		Raise;
	EndTry;
	
	Form.Modified = False;
	Try
		Form.Close();
	Except
		YAxErrorRegistrationInternal.AddErrorExplanation("Error closing the form");
		Raise;
	EndTry;
	
	YAxUnit.ExpectThat(Form.Opened(), "Failed to close the form")
		.IsFalse();
	
EndProcedure

Function IsManagedForm(Form)
	
	Return TypeOf(Form) = Type("ManagedForm");
	
EndFunction

#EndRegion

#Region Context

Function Settings() Export
	
	Return YAxContextInternal.ContextValue(SettingsContextName());
	
EndFunction

Function SettingsContextName()
	
	Return "SmokeTests_FormOpening";
	
EndFunction

#EndRegion

#Region SettingsLoading

Function LoadSettings(LoadedSetting)
	
	TestSettings = DefaultSettings();
	Path = "SmokeTests.FormOpening";
	TestTypes = SmokeFormOpeningInternalClientServer.TestTypes();
	
	For Each Item In LoadedSetting Do
		
		IsBaseSetting = YAxSmokeTestsInternalClientServer.ReadBasicSettingItem(TestSettings,
																			 Item.Key,
																			 Item.Value,
																			 Path);
		
		If IsBaseSetting Then
			Continue;
		ElsIf TestTypes.Property(Item.Key) Then
			Setting = TestTypeSetting(Item.Value, Path + "." + Item.Key);
			TestSettings.Insert(Item.Key, Setting);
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
	TestTypes = SmokeFormOpeningInternalClientServer.TestTypes();
	
	For Each Item In LoadedSetting Do
		
		IsBaseSetting = YAxSmokeTestsInternalClientServer.ReadBasicSettingItem(MetadataTypeSettings,
																			 Item.Key,
																			 Item.Value,
																			 Path);
		
		If IsBaseSetting Then
			Continue;
		ElsIf TestTypes.Property(Item.Key) Then
			Setting = TestTypeSetting(Item.Value, Path + "." + Item.Key);
			MetadataTypeSettings.Insert(Item.Key, Setting);
		EndIf;
		
	EndDo;
	
	TestSettings.Insert(MetadataType.Name, MetadataTypeSettings);
	
EndProcedure

Function TestTypeSetting(SettingValue, Path)
	
	LoadedSetting = NormalizedSettingValue(SettingValue);
	Setting = YAxSmokeTests.BaseSettingItemDescription();
	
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
