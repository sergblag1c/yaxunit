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

Function TestTypes() Export
	
	TestParameters = OverriddenSetting(YAxSmokeTests.SmokeTestParameters(), "OpenForms");
	LoadingParameters = LoadParameters();
	MetadataTypes = YAxMetadata.MetadataTypes();
	
	CollectionDescriptions = New Array;
	
	For Each CollectionName In LoadingParameters.MetadataCollections Do
		
		Setting = OverriddenSetting(TestParameters, CollectionName);
		
		If NOT Setting.Use Then
			Continue;
		EndIf;
		
		ObjectDescriptions = ProcessMetadataCollection(CollectionName, Setting, LoadingParameters);
		AddCollectionDescription(CollectionDescriptions, CollectionName, MetadataTypes[CollectionName].Name, ObjectDescriptions);
		
	EndDo;
	  
	FillCommonForms(TestParameters, CollectionDescriptions, LoadingParameters);
	
	Return CollectionDescriptions;
	
EndFunction

#EndRegion

#Region Private

#Region SettingParameters

Function LoadParameters()
	
	Parameters = New Structure;
	
	LoadMetadataTestTypes(Parameters);
	LoadTestTypeParameters(Parameters);
	
	FormKinds = New Array;
	
	For Each TestTypeParameter In Parameters.TestTypeParameters Do
		
		If FormKinds.Find(TestTypeParameter.Value.FormKind) = Undefined Then
			FormKinds.Add(TestTypeParameter.Value.FormKind);
		EndIf;
		
	EndDo;
	
	Parameters.Insert("FormKinds", FormKinds);
	
	Environment = YAxEnvironment.EnvironmentDescription();
	OrdinaryFormsAvailable = Environment.OrdinaryApplication OR (Metadata.UseOrdinaryFormInManagedApplication AND Environment.ThickClient);
	ManagedFormsAvailable = NOT Environment.OrdinaryApplication OR Metadata.UseManagedFormInOrdinaryApplication;
	
	Parameters.Insert("IsOrdinaryApplication", Environment.OrdinaryApplication);
	Parameters.Insert("OrdinaryFormsAvailable", OrdinaryFormsAvailable);
	Parameters.Insert("ManagedFormsAvailable", ManagedFormsAvailable);
	
	Return Parameters;
	
EndFunction

Procedure LoadMetadataTestTypes(LoadingParameters)
	
	Template = GetCommonTemplate("SmokeFormOpeningTestTypes").GetText();
	TemplateData = YAxTestData.MarkdownTable(Template);
	
	TestTypes = SmokeFormOpeningInternalClientServer.TestTypes();
	MetadataTestTypes = New Structure;
	MetadataCollections = New Array;
	
	For Each Record In TemplateData Do
		
		MetadataCollections.Add(Record.Name);
		CollectionTestTypes = New Array;
		
		For Each TestType In TestTypes Do
			If Record[TestType.Key] = "+" Then
				CollectionTestTypes.Add(TestType.Key);
			EndIf;
		EndDo;
		
		MetadataTestTypes.Insert(Record.Name, CollectionTestTypes);
		
	EndDo;
	
	LoadingParameters.Insert("MetadataCollections", MetadataCollections);
	LoadingParameters.Insert("MetadataTestTypes", MetadataTestTypes);
	
EndProcedure

Procedure LoadTestTypeParameters(LoadingParameters)
	
	TestTypeParameters = SmokeFormOpeningInternalClientServer.TestTypeParameters();
	LoadingParameters.Insert("TestTypeParameters", TestTypeParameters);
	
EndProcedure

Function TestTypeParameter(Name, Right)
	
	Return New Structure("Name, Right", Name, Right);
	
EndFunction

Function BaseSetting()
	
	Setting = New Structure;
	Setting.Insert("Use", True);
	Setting.Insert("ExceptionSets", New Array);
	
	// Test types, see SmokeFormOpening.TestTypes
	Setting.Insert("New", True);
	Setting.Insert("Existing", True);
	Setting.Insert("Copied", True);
	Setting.Insert("List", True);
	Setting.Insert("Choice", True);
	
	Setting.Insert("NewGroup", True);
	Setting.Insert("ExistingGroup", True);
	Setting.Insert("CopiedGroup", True);
	Setting.Insert("GroupChoice", True);
	
	Setting.Insert("Main", True);
	Setting.Insert("Settings", True);
	Setting.Insert("Variants", True);
	
	// Form kinds
	Setting.Insert("OrdinaryForms", True);
	Setting.Insert("ManagedForms", True);
	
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

#Region TestTreeBuilding

// Returns the metadata object setting, or Undefined when the object is excluded from testing
// (no view right, it belongs to the collection exception sets, or it is disabled by the setting)
Function ObjectSetting(MetadataObject, CollectionSetting)
	
	If NOT AccessRight("View", MetadataObject)
		OR YAxSmokeTestsInternalClientServer.MatchesExceptionSets(MetadataObject.Name, CollectionSetting.ExceptionSets) Then
		Return Undefined;
	EndIf;
	
	Setting = OverriddenSetting(CollectionSetting, MetadataObject.Name);
	
	If NOT Setting.Use Then
		Return Undefined;
	EndIf;
	
	Return Setting;
	
EndFunction

// Adds a metadata collection description to the array of descriptions when the collection has objects to test
Procedure AddCollectionDescription(CollectionDescriptions, CollectionName, Type, Objects)
	
	If NOT ValueIsFilled(Objects) Then
		Return;
	EndIf;
	
	CollectionDescriptions.Add(New Structure("CollectionName, Type, Objects", CollectionName, Type, Objects));
	
EndProcedure

Procedure FillCommonForms(TestParameters, CollectionDescriptions, LoadingParameters)

	CollectionName = "CommonForms";
	
	Setting = OverriddenSetting(TestParameters, CollectionName);
	
	ObjectDescriptions = ProcessCommonFormsCollection(CollectionName, Setting, LoadingParameters);
	AddCollectionDescription(CollectionDescriptions, CollectionName, "CommonForm", ObjectDescriptions);
	
EndProcedure

Function ProcessMetadataCollection(CollectionName, CollectionSetting, LoadingParameters)
	
	Collection = Metadata[CollectionName];
	ObjectDescriptions = New Array;
	CollectionTestTypes = LoadingParameters.MetadataTestTypes[CollectionName];
	
	For Each MetadataObject In Collection Do
		
		Setting = ObjectSetting(MetadataObject, CollectionSetting);
		
		If Setting = Undefined Then
			Continue;
		EndIf;
		
		ObjectDescription = ProcessMetadataObject(MetadataObject, Setting, CollectionTestTypes, LoadingParameters);
		
		If ObjectDescription <> Undefined Then
			ObjectDescriptions.Add(ObjectDescription);
		EndIf;
		
	EndDo;
	
	Return ObjectDescriptions;
	
EndFunction

Function ProcessMetadataObject(MetadataItem, ObjectSettingItem, CollectionTestTypes, LoadingParameters)
	
	FormsOfObject = ObjectForms(MetadataItem, LoadingParameters, ObjectSettingItem.ManagedForms, ObjectSettingItem.OrdinaryForms);
	TestTypeParameters = LoadingParameters.TestTypeParameters;
	
	If NOT ValueIsFilled(FormsOfObject) Then
		Return Undefined;
	EndIf;
	
	ObjectDescription = New Structure("Name, TestTypes", MetadataItem.Name, New Array);
	
	For Each TestType In CollectionTestTypes Do
		
		FormDescription = Undefined;
		TestParameter = TestTypeParameters[TestType];
		
		If NOT FormsOfObject.Property(TestParameter.FormKind, FormDescription) OR NOT AccessRight(TestParameter.Right, MetadataItem) Then
			Continue;
		EndIf;
		
		If ObjectSettingItem.Property(FormDescription.Name) Then
			FormSetting = OverriddenSetting(ObjectSettingItem, FormDescription.Name);
		ElsIf ObjectSettingItem.Property(FormDescription.FormKind) Then
			FormSetting = OverriddenSetting(ObjectSettingItem, FormDescription.FormKind);
		Else
			FormSetting = ObjectSettingItem;
		EndIf;
		
		If FormSetting.Use And YAxCollections.StructureValue(FormSetting, TestType, False) Then
			ObjectDescription.TestTypes.Add(TestType);
		EndIf;
		
	EndDo;
	
	Return ObjectDescription;
	
EndFunction

Function ProcessCommonFormsCollection(CollectionName, CollectionSetting, LoadingParameters)

	Collection = Metadata[CollectionName];
	ObjectDescriptions = New Array;
	
	For Each CommonForm In Collection Do
		
		// The standard SSL common form for the restricted launch mode, not meant for a smoke test
		If CommonForm.Name = "ProgramEntryForbidden" Then
			Continue;
		EndIf;
		
		Setting = ObjectSetting(CommonForm, CollectionSetting);
		
		If Setting = Undefined Then
			Continue;
		EndIf;
		
		FormDescription = NewFormDescription("Common", CommonForm);
		
		If NOT IsFormAvailable(FormDescription, LoadingParameters)
			OR NOT IsFormKindAllowed(FormDescription, Setting.ManagedForms, Setting.OrdinaryForms) Then
			Continue;
		EndIf;
			
		ObjectDescription = New Structure("Name, TestTypes", CommonForm.Name, New Array);
		ObjectDescription.TestTypes.Add("Common");
		ObjectDescriptions.Add(ObjectDescription);
		
	EndDo;
	
	Return ObjectDescriptions;
	
EndFunction

#Region FormSelection

Function ObjectForms(MetadataItem, LoadingParameters, ManagedForms, OrdinaryForms)
	
	FormKinds = LoadingParameters.FormKinds;
	FormsOfObject = New Structure;
	
	For Each FormKind In FormKinds Do
		
		FormDescription = SuitableForm(MetadataItem, FormKind, LoadingParameters);
		
		If FormDescription <> Undefined And IsFormKindAllowed(FormDescription, ManagedForms, OrdinaryForms) Then
			FormsOfObject.Insert(FormKind, FormDescription);
		EndIf;
		
	EndDo;
	
	Return FormsOfObject;
	
EndFunction

Function SuitableForm(MetadataItem, FormKind, LoadingParameters)
	
	MainName = "Default" + FormKind;
	AdditionalName = "Additional" + FormKind;
	Forms = New Structure;
	Forms.Insert(MainName);
	Forms.Insert(AdditionalName);
	
	FillPropertyValues(Forms, MetadataItem);
	
	SuitableForms = New Array;
	If Forms[MainName] <> Undefined Then
		Form = Forms[MainName];
		FormDescription = NewFormDescription(FormKind, Form);
		SuitableForms.Add(FormDescription);
	EndIf;
	
	If Forms[AdditionalName] <> Undefined Then
		Form = Forms[AdditionalName];
		FormDescription = NewFormDescription(FormKind, Form);
		SuitableForms.Add(FormDescription);
	EndIf;
	
	AvailableForms = New Array;
	
	For Each FormDescription In SuitableForms Do
		
		If IsFormAvailable(FormDescription, LoadingParameters) Then
			AvailableForms.Add(FormDescription);
		EndIf;
		
	EndDo;
	
	For Each FormDescription In AvailableForms Do
		
		If LoadingParameters.IsOrdinaryApplication And FormDescription.IsOrdinaryForm Then
			Return FormDescription;
		ElsIf NOT LoadingParameters.IsOrdinaryApplication And FormDescription.IsManagedForm Then
			Return FormDescription;
		EndIf;
		
	EndDo;
	
	If ValueIsFilled(AvailableForms) Then
		Return AvailableForms[0];
	Else
		Return Undefined;
	EndIf;
	
EndFunction

Function IsFormAvailable(FormDescription, LoadingParameters)
	
	Return FormDescription.IsOrdinaryForm And LoadingParameters.OrdinaryFormsAvailable
		Or FormDescription.IsManagedForm And LoadingParameters.ManagedFormsAvailable;
	
EndFunction

// Checks that the form kind (ordinary/managed) is allowed by the test settings.
Function IsFormKindAllowed(FormDescription, ManagedForms, OrdinaryForms)
	
	Return FormDescription.IsManagedForm And ManagedForms
		Or FormDescription.IsOrdinaryForm And OrdinaryForms;
	
EndFunction

Function NewFormDescription(FormKind, Form)
	
	Description = FormDescriptionStructure();
	
	Description.Name = Form.Name;
	Description.FormKind = FormKind;
	
	Description.IsOrdinaryForm = Form.FormType = Metadata.ObjectProperties.FormType.Ordinary;
	Description.IsManagedForm = Form.FormType = Metadata.ObjectProperties.FormType.Managed;
	
	Return Description;
	
EndFunction

Function FormDescriptionStructure()
	
	Description = New Structure;
	Description.Insert("Name", "");
	Description.Insert("FormKind", "");
	Description.Insert("IsOrdinaryForm", False);
	Description.Insert("IsManagedForm", False);
	
	Return Description;
	
EndFunction

#EndRegion

Function ObjectDescriptionStructure(Name, Forms)
	
	Description = New Structure;
	Description.Insert("Name", Name);
	Description.Insert("Forms", Forms);
	
	Return Description;
	
EndFunction

Function FormKindDescription(Kind, Object = False, Group = False, List = False, Choice = False)
	
	Description = New Structure;
	Description.Insert("Kind", Kind);
	Description.Insert("IsObjectForm", Object);
	Description.Insert("IsFolderForm", Group);
	Description.Insert("IsListForm", List);
	Description.Insert("IsChoiceForm", Choice);
	
	Return Description;
	
EndFunction

#EndRegion

#EndRegion