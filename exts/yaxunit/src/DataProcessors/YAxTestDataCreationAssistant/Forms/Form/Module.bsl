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

#Region FormEventHandlers

&AtClient
Procedure ObjectRefOnChange(Item)
	ObjectRefOnChangeAtServer();
EndProcedure

&AtServer
Procedure ObjectRefOnChangeAtServer()

	If Not CheckFilling() Then
		Return;
	EndIf;
	
	SourceObject = ObjectRef.GetObject();
	
	ObjectMetadata = SourceObject.Metadata();
	MetadataFullName =  ObjectMetadata.FullName();
	
	GenerateDocumentCode = StrFind(MetadataFullName, "Document") <> 0;
	
	If GenerateDocumentCode Then
		
		DocumentMovements = SourceObject.RegisterRecords;
		RegisterNames.Clear();
		
		For Each MovementMetadata In ObjectMetadata.RegisterRecords Do
			RegisterMovements = DocumentMovements[MovementMetadata.Name];
			RegisterMovements.Read();
			
			If Not RegisterMovements.Count() Then
				Continue;
			EndIf;
			
			Description = YAxMetadata.MetadataObjectDescription(MovementMetadata.FullName());
			RegisterNames.Add(MovementMetadata.FullName(), Description.Presentation, , PictureLib[Description.TypeDescription.Name]);
			
			RegisterNames.SortByPresentation();
		EndDo;
		
	Else
		RegisterNames.Clear();
	EndIf;
	
	SetFormItemsVisibility();

EndProcedure

&AtServer
Procedure OnCreateAtServer(Cancel, StandardProcessing)
	
	MovementTemplateUploadMode = "SpreadsheetDocument";
	
EndProcedure

#EndRegion

#Region FormCommandsEventHandlers

&AtClient
Procedure GenerateObjectBuilderCode(Command)
	If CheckFilling() Then
		GenerateObjectBuilderCodeAtServer();
	EndIf;
EndProcedure

&AtServer
Procedure GenerateObjectBuilderCodeAtServer()
	
	DeleteAddedItems();
	
	MarkedRegisters = New Array;
	
	For Each RegisterItem In RegisterNames Do
		If RegisterItem.Check Then
			MarkedRegisters.Add(RegisterItem.Value);
		EndIf;
	EndDo;
	
	InlineMovementTemplates = (MovementTemplateUploadMode = "Inline");

	GenerationSettings = New Structure;
	GenerationSettings.Insert("InlineMovementTemplates", InlineMovementTemplates);
	GenerationSettings.Insert("UseTabularSectionTemplates", UseTabularSectionTemplates);
	
	PreparedData = DataProcessors.YAxTestDataCreationAssistant.PreparedDataForTestObjectCreation(ObjectRef,
																								 MarkedRegisters,
																								 GenerationSettings);
	
	TestModuleCode.SetText(PreparedData.TestModuleCode);
	ManagerModuleCode.SetText(PreparedData.DataProcessorManagerModuleCode);
	
	If Not InlineMovementTemplates Then
		AddMovementPages(PreparedData.ReferenceTemplates);
	EndIf;
	
EndProcedure

&AtClient
Procedure GenerateMovementsBuilderCode(Command)
	If CheckFilling() Then
		GenerateMovementsBuilderCodeAtServer();
	EndIf;
EndProcedure

&AtServer
Procedure GenerateMovementsBuilderCodeAtServer()

	DeleteAddedItems();
	
	MarkedRegisters = New Array;
	
	For Each RegisterItem In RegisterNames Do
		If RegisterItem.Check Then
			MarkedRegisters.Add(RegisterItem.Value);
		EndIf;
	EndDo;
	
	GenerationSettings = New Structure;
	GenerationSettings.Insert("UseRegisterMovementTemplates", UseMovementRegisterTemplates);
	
	PreparedData = DataProcessors.YAxTestDataCreationAssistant.PreparedDataForMovementsLoading(ObjectRef,
																							   MarkedRegisters,
																							   GenerationSettings);
	
	TestModuleCode.SetText(PreparedData.MovementFillingCode);
	
EndProcedure

&AtServer
Procedure OnLoadDataFromSettingsAtServer(Settings)
	ObjectRefOnChangeAtServer();
EndProcedure

&AtClient
Procedure CopyTestModuleCode(Command)
	
	CodeText = TestModuleCode.GetText();
	
	If Not IsBlankString(CodeText) Then
		
		ComObject = New COMObject("htmlfile");
		ComObject.ParentWindow.ClipboardData.Setdata("Text", CodeText);
		ComObject = Undefined;
		
	EndIf;
	
EndProcedure

&AtClient
Procedure CopyManagerModuleCode(Command)
	
	CodeText = ManagerModuleCode.GetText();
	
	If Not IsBlankString(CodeText) Then
		
		ComObject = New COMObject("htmlfile");
		ComObject.ParentWindow.ClipboardData.Setdata("Text", CodeText);
		ComObject = Undefined;
		
	EndIf;
	
EndProcedure

&AtClient
Procedure ClearManagerModuleCode(Command)
	
	ManagerModuleCode.Clear();
	
EndProcedure

&AtClient
Procedure ClearTestModuleCode(Command)
	
	TestModuleCode.Clear();
	
EndProcedure

#EndRegion

#Region Private

&AtServer
Procedure AddMovementPages(MovementsCollection)

	For Each MovementItem In MovementsCollection Do
		If MovementTemplateUploadMode = "Markdown" Then
			ItemName = MovementItem.Key;
			FormAttribute = NewFormAttribute(ItemName, "TextDocument");

			PageName = "Page" + ItemName;
			NewPage = NewPage(PageName, ItemName, "MovementTemplatesPages");

			AddTextDocumentField("TextField" + ItemName, ItemName, NewPage);

			Text = DataProcessors.YAxTestDataTemplateEditor.ConvertToTextDocument(MovementItem.Value);
			ThisForm[ItemName].SetText(Text);
			
		ElsIf MovementTemplateUploadMode = "SpreadsheetDocument" Then
			ItemName = MovementItem.Key;
			FormAttribute = NewFormAttribute(ItemName, "SpreadsheetDocument");

			PageName = "Page" + ItemName;
			NewPage = NewPage(PageName, ItemName, "MovementTemplatesPages");

			AddSpreadsheetField("SpreadsheetField" + ItemName, ItemName, NewPage);

			ThisForm[ItemName].Output(MovementItem.Value);
		Else
			Raise "Template export mode is not supported!";
		EndIf;
	EndDo;
	
EndProcedure

&AtServer
Function NewFormAttribute(AttributeName, AttributeType)
	
	If IsAttributeSimilar(AttributeName, AttributeType) Then
		ThisForm[AttributeName] = New (AttributeType);
		Return ThisForm[AttributeName];
	EndIf;
		
	TypeDescription = New TypeDescription(AttributeType);
	
	AttributesToAdd = New Array;
	
	FormAttribute = New FormAttribute(AttributeName, TypeDescription, "",	AttributeName);
	AttributesToAdd.Add(FormAttribute);

 	ChangeAttributes(AttributesToAdd);
	
	AddedAttributes.Add(AttributeName);
	
	Return FormAttribute;

EndFunction

&AtServer
Function NewPage(PageName, Title, Parent)
	
	FormPages = Items[Parent];
	
	If Items.Find(PageName) <> Undefined Then
		Return Items.Find(PageName);
	EndIf;
	
	FormPage = Items.Add(PageName, Type("FormGroup"), FormPages);
	FormPage.Kind = FormGroupType.Page;
	FormPage.Title = Title;
	
	AddedItems.Add(PageName);
	
	Return FormPage;

EndFunction

&AtServer
Procedure AddSpreadsheetField(ItemName, DataPath, ParentItem)
	
	If Items.Find(ItemName) <> Undefined Then
		Return;
	EndIf;
	
	FormItem = Items.Add(ItemName, Type("FormField"), ParentItem);
	
	FormItem.Title = ItemName;
	FormItem.TitleLocation = FormItemTitleLocation.None;
	FormItem.Kind = FormFieldType.SpreadsheetDocumentField;
	FormItem.DataPath = DataPath;
	
	AddedItems.Add(ItemName);
	
EndProcedure

&AtServer
Procedure AddTextDocumentField(ItemName, DataPath, ParentItem)
	
	If Items.Find(ItemName) <> Undefined Then
		Return;
	EndIf;
	
	FormItem = Items.Add(ItemName, Type("FormField"), ParentItem);
	
	FormItem.Title = ItemName;
	FormItem.TitleLocation = FormItemTitleLocation.None;
	FormItem.Kind = FormFieldType.TextDocumentField;
	FormItem.DataPath = DataPath;
	
	AddedItems.Add(ItemName);
	
EndProcedure

&AtServer
Function IsAttributeSimilar(AttributeName, AttributeType)
	Try
		Return Type(ThisForm[AttributeName]) = Type(AttributeType);
	Except
		Return False;
	EndTry;
EndFunction

&AtServer
Procedure DeleteAddedItems()
	
	For Each ItemElement In AddedItems Do
		If Items.Find(ItemElement.Value) <> Undefined Then
			Items.Delete(Items[ItemElement.Value]);
		EndIf;
	EndDo;
	
	ChangeAttributes(, AddedAttributes.UnloadValues());
	
	AddedItems.Clear();
	AddedAttributes.Clear();
	
EndProcedure

&AtServer
Procedure SetFormItemsVisibility()
	
	If GenerateDocumentCode Then
		Items.MovementTemplatesGroup.Visible = True;
	Else
		Items.MovementTemplatesGroup.Visible = False;
	EndIf;

EndProcedure

#EndRegion