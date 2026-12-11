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

#Region VariableDescription

&AtClient
Var Movements_DocumentType;

#EndRegion

#Region FormEventHandlers

&AtServer
Procedure OnCreateAtServer(Cancel, StandardProcessing)
	
	If Not ValueIsFilled(CodeTypeToGenerate) Then
		CodeTypeToGenerate = "MainCode";
	EndIf;
	
	AttributePicture = PictureLib.Attribute;
	TabularSectionPicture = PictureLib.NestedTable;
	
	InitialFormSetup();
	
EndProcedure

&AtClient
Procedure OnOpen(Cancel)
	
	SetVisibility();
	FillMovementAttributeNames();
	
EndProcedure

#EndRegion

#Region FormHeaderItemsEventHandlers

&AtClient
Procedure CodeTypeOnChange(Item)
	
	SetVisibility();
	
EndProcedure

&AtClient
Procedure MovementsDocumentOnChange(Item)
	
	FillMovementAttributeNames();
	
EndProcedure

#EndRegion

#Region FormCommandsEventHandlers

&AtClient
Procedure GenerateCodeByMetadata(Command)
	
	GenerateCodeByMetadataAtServer();
	
EndProcedure

&AtClient
Procedure GenerateCodeByList(Command)
	
	GenerateCodeByListAtServer();
	
EndProcedure

&AtClient
Procedure RefreshMetadataStructureQuestion(Command)
	ShowQueryBox(New NotifyDescription("RefreshMetadataStructureCompletion", ThisObject),
				   "This process may take a long time. Do you really want to refresh the metadata structure?",
				   QuestionDialogMode.YesNo);
EndProcedure

&AtClient
Procedure EditMarkdownTable(Command)
	
	CodeToEdit = GenerateMarkdownCodeForEditing();
	OpenParameters = New Structure("EditMarkdown, MarkdownCode", True, CodeToEdit);
	OpenForm("DataProcessor.YAxTestDataTemplateEditor.Form.Form", OpenParameters);
	
EndProcedure

&AtClient
Procedure ExecuteCode(Command)

	If CodeTypeToGenerate = "YAxUnitObjectBuilder" Or CodeTypeToGenerate = "YAxUnitMarkdownTable" Then
		YAxCommon.MessageToUser("Code cannot be executed for YAxUnit.");
		Return;
	EndIf;
	
	ShowQueryBox(New NotifyDescription("ExecuteCodeCompletion", ThisObject),
				   "Do you really want to execute the code?",
				   QuestionDialogMode.YesNo);
EndProcedure

&AtClient
Procedure CopyCode(Command)
	
	CodeText = CodeText.GetText();
	
	If Not IsBlankString(CodeText) Then
		
		ComObject = New COMObject("htmlfile");
		ComObject.ParentWindow.ClipboardData.Setdata("Text", CodeText);
		ComObject = Undefined;
		
	EndIf;
	
EndProcedure

&AtClient
Procedure Clear(Command)
	
	CodeText.Clear();
	
EndProcedure

&AtClient
Procedure Load(Command)
	
	FileDialog = New FileDialog(FileDialogMode.Open);
	FileDialog.Show(New NotifyDescription("FileSelectionCompletion", ThisObject, "Open"));
	
EndProcedure

&AtClient
Procedure Save(Command)
	
	FileDialog = New FileDialog(FileDialogMode.Save);
	FileDialog.Show(New NotifyDescription("FileSelectionCompletion", ThisObject));
	
EndProcedure

&AtClient
Procedure GenerateMovementsCode(Command)
	
	MarkedRegisters = New Array;
	For Each RegisterItem In RegisterNames Do
		If RegisterItem.Check Then
			MarkedRegisters.Add(RegisterItem.Value);
		EndIf;
	EndDo;
	
	If Not ValueIsFilled(MarkedRegisters) Then
		ShowMessageBox(, "Select movement registers");
		Return;
	EndIf;
	
	CodeText = GenerateMovementsCodeAtServer(CodeTypeToGenerate, MovementsDocument, MarkedRegisters);
	CodeText.SetText(CodeText);
	
EndProcedure

#EndRegion

#Region Private

&AtServer
Procedure InitialFormSetup()
	
	SetupConditionalAppearance();
	Items.CopyCodeButton.Visible = YAxEnvironment.IsWindows();
	
EndProcedure

&AtServer
Procedure SetupConditionalAppearance()
	
	AppearanceItem = ConditionalAppearance.Items.Add();
	AppearanceItem.Appearance.SetParameterValue("TextColor", WebColors.DarkRed);
	
	FilterItem = AppearanceItem.Filter.Items.Add(Type("DataCompositionFilterItem"));
	FilterItem.LeftValue = New DataCompositionField("MetadataTreeTable.StandardAttribute");
	FilterItem.ComparisonType = DataCompositionComparisonType.Equal;
	FilterItem.RightValue = True;
	
	AppearanceField = AppearanceItem.Fields.Items.Add();
	AppearanceField.Field = New DataCompositionField("MetadataTreePresentation");
	
EndProcedure

&AtClient
Procedure SetVisibility()
	
	Items.CodeForUpdateHandlersField.Visible =
		CodeTypeToGenerate = "MainCode";
	Items.ValueListByRefEditMarkdownButton.Visible =
		CodeTypeToGenerate = "YAxUnitMarkdownTable";
	
EndProcedure

&AtClient
Procedure RefreshMetadataStructureCompletion(Result, AdditionalParameters) Export
	If Result = DialogReturnCode.Yes Then
		RefreshMetadataStructure();
	EndIf;
EndProcedure

&AtClient
Procedure RefreshMetadataStructure()
	
	MetadataTree.GetItems().Clear();
	
	Status("Analyzing types: Catalogs...");
	AddMetadataGroup("Catalog", "Catalogs");
	
	Status("Analyzing types: Documents...");
	AddMetadataGroup("Document", "Documents");
	
EndProcedure

#Region CodeGenerationByRef

&AtServer
Procedure GenerateCodeByListAtServer()
	
	ObjectRefsArray = ValueListByRef.UnloadValues();
	
	GenerationParameters = New Structure;
	GenerationParameters.Insert("CodeType", CodeTypeToGenerate);
	GenerationParameters.Insert("CodeForUpdateHandlers", CodeForUpdateHandlers);
	
	CodeText = FormAttributeToValue("Object").GenerateCodeByObjectRefs(ObjectRefsArray, GenerationParameters);
	
	// Display the metadata objects on MetadataTreeTable from the reference list.
	For Each ListItem In ValueListByRef Do
		RefValue = ListItem.Value;
		AddMetadataTreeRow(RefValue);
	EndDo;
	
EndProcedure

&AtServer
Function GenerateMarkdownCodeForEditing()
	
	ObjectRefsArray = ValueListByRef.UnloadValues();
	
	GenerationParameters = New Structure;
	GenerationParameters.Insert("CodeType", CodeTypeToGenerate);
	GenerationParameters.Insert("CodeForUpdateHandlers", CodeForUpdateHandlers);
	
	ProcessorObject = FormAttributeToValue("Object");
	GenerationResult = ProcessorObject.GenerateMarkdownTableByRefs(ObjectRefsArray, GenerationParameters);
	
	Return GenerationResult.MarkdownTablesText;
	
EndFunction

&AtServer
Procedure AddMetadataTreeRow(RefValue)
	
	MetadataObject = RefValue.Metadata();
	
	ObjectKind = "";
	If Metadata.Catalogs.Contains(MetadataObject) Then
		ObjectKind = "Catalog";
		GroupPresentation = "Catalogs";
	ElsIf Metadata.Documents.Contains(MetadataObject) Then
		ObjectKind = "Document";
		GroupPresentation = "Documents";
	ElsIf Metadata.ChartsOfCharacteristicTypes.Contains(MetadataObject) Then
		ObjectKind = "ChartOfCharacteristicTypes";
		GroupPresentation = "ChartsOfCharacteristicTypes";
	EndIf;
	
	If ObjectKind <> "" Then
		
		TreeRows = FindTreeRow(ObjectKind, MetadataObject.Name);
		
		If TreeRows.KindRow = Undefined Then
			TreeRows.KindRow = CreateMetadataGroup(ObjectKind, GroupPresentation);
		EndIf;
		
		If TreeRows.MetadataObjectRow = Undefined Then
			
			TreeRows.MetadataObjectRow = AddMetadata(TreeRows.KindRow,
													 MetadataObject);
			
		EndIf;
		
	EndIf;
	
EndProcedure

&AtServer
Function FindTreeRow(ObjectKind, ObjectName)
	Result = New Structure("KindRow, MetadataObjectRow");
	TreeItems = MetadataTree.GetItems();
	For Each CurrentRow In TreeItems Do
		If CurrentRow.Data = ObjectKind Then
			Result.KindRow = CurrentRow;
			Break;
		EndIf;
	EndDo;
	
	If Result.KindRow <> Undefined Then
		KindItems = Result.KindRow.GetItems();
		For Each CurrentRow In KindItems Do
			If CurrentRow.Data = ObjectName Then
				Result.MetadataObjectRow = CurrentRow;
				Break;
			EndIf;
		EndDo;
	EndIf;
	
	Return Result;
	
EndFunction

#EndRegion

#Region CodeGenerationByMarkedMetadata

&AtServer
Procedure GenerateCodeByMetadataAtServer()
	
	CodeText.Clear();
	
	TreeItems = MetadataTree.GetItems();
	For Each ClassItem In TreeItems Do
		ClassItems = ClassItem.GetItems();
		For Each ClassElementItem In ClassItems Do
			GenerateCodeOfMarkedItemAtServer(ClassElementItem);
		EndDo;
	EndDo;
	
EndProcedure

&AtServer
Procedure GenerateCodeOfMarkedItemAtServer(CurrentItem)
	
	If CurrentItem = Undefined Or CurrentItem.Mark = 0 Then
		Return;
	EndIf;
	
	CodeText               = New TextDocument;
	StandardAttributesText = New TextDocument;
	AttributesText         = New TextDocument;
	TabularSectionAttributesText = New TextDocument;
	TabularSectionText     = New TextDocument;
	
	Parent = CurrentItem.GetParent();
	CurrentItems = CurrentItem.GetItems();
	
	ClassOfItems    = Parent.Data;
	ClassElement    = CurrentItem.Data;
	
	NewObject = ClassOfItems + "Object"; // This may well be not a New object, but an Object
	OldObject = "Old" + ClassOfItems;
	ObjectCreationStructure = FormAttributeToValue("Object").ObjectCreationStructureParameters();
	
	CodeText.AddLine(NewObject + " = " + Parent.Presentation + "." + ClassElement + ""
		+ ObjectCreationStructure[ClassOfItems]);
	CodeText.AddLine("");
	
	// Build the code text
	If UseFillPropertyValues Then
		
		For Each CurrentAttribute In CurrentItems Do
			
			If CurrentAttribute.Mark = 0 Then
				Continue;
			EndIf;
			
			AttributeName = CurrentAttribute.Data;
			IsTabularSection = CurrentAttribute.AttributeTypes = "TabularSection";
			
			// Attributes
			If Not IsTabularSection Then
				If Not IncludeStandardAttributes And CurrentAttribute.StandardAttribute Or IncludeStandardAttributes
					And CurrentItem.Mark = 1 // If all items of the object are marked, there is no need to list the attributes
				Then
					Continue;
				EndIf;
				
				AttributesText.AddLine(CurrentAttribute.Data);
				
			// Tabular section
			Else
				
				TabularSectionItems = CurrentAttribute.GetItems();
				TabularSectionAttributesString = "";
				If CurrentAttribute.Mark <> 1 Then // If all items of the tabular section are marked, there is no need to list the attributes
					For Each CurrentTabularSectionAttribute In TabularSectionItems Do
						If CurrentTabularSectionAttribute.Mark > 0 Then
							TabularSectionAttributesText.AddLine(CurrentTabularSectionAttribute.Data);
						EndIf;
					EndDo;
					
					TabularSectionAttributesString = StrReplace(TabularSectionAttributesText.GetText(), Chars.LF, ", ");
					TabularSectionAttributesString = Left(TabularSectionAttributesString, StrLen(TabularSectionAttributesString) - 2);
					TabularSectionAttributesString = ", """ + TabularSectionAttributesString + """";
					
				EndIf;
				
				TabularSectionText.AddLine("// fill the tabular section " + CurrentAttribute.Data + " ("
					+ CurrentAttribute.Presentation + ")");
				TabularSectionText.AddLine("For Each TextRow In " + OldObject + "." + AttributeName
					+ " Do");
				TabularSectionText.AddLine("	NewRow = " + NewObject + "." + AttributeName
					+ ".Add();");
				TabularSectionText.AddLine("	FillPropertyValues(NewRow, TextRow"
					+ TabularSectionAttributesString + ");");
				TabularSectionText.AddLine("EndDo;");
				
			EndIf;
		EndDo;
		
		AttributesString = "";
		If AttributesText.LineCount() > 0 Then
			AttributesString = StrReplace(AttributesText.GetText(), Chars.LF, ", ");
			AttributesString = Left(AttributesString, StrLen(AttributesString) - 2);
			AttributesString = ", """ + AttributesString + """";
		EndIf;
		
		CodeText.AddLine("FillPropertyValues(" + NewObject + "," + OldObject + AttributesString + ");");
		If TabularSectionText.LineCount() > 0 Then
			CodeText.AddLine(TabularSectionText.GetText());
		EndIf;
		
	Else
		
		StandardAttributesText.AddLine("// fill the standard attributes");
		AttributesText.AddLine("// fill the attributes");
		
		For Each CurrentAttribute In CurrentItems Do
			
			If CurrentAttribute.Mark = 0 Then
				Continue;
			EndIf;
			
			IsTabularSection = CurrentAttribute.AttributeTypes = "TabularSection";
			
			// Attributes
			If Not IsTabularSection Then
				
				If Not IncludeStandardAttributes And CurrentAttribute.StandardAttribute Then
					Continue;
				EndIf;
				
				AttributeCodeText = "" + NewObject + "." + CurrentAttribute.Data;
				SpaceCount = CurrentItem.NameLength - StrLen(CurrentAttribute.Data);
				
				For Counter = 0 To SpaceCount Do
					AttributeCodeText = AttributeCodeText + " ";
				EndDo;
				
				AttributeCodeText = AttributeCodeText + "= Undefined; // "
					+ AttributeTypesComment(CurrentAttribute.AttributeTypes);
				
				If CurrentAttribute.StandardAttribute Then
					StandardAttributesText.AddLine(AttributeCodeText);
				Else
					AttributesText.AddLine(AttributeCodeText);
				EndIf;
				
			// Tabular section
			Else
				
				TabularSectionAttributesText.Clear();
				TabularSectionAttributesText.AddLine("	");
				TabularSectionAttributesText.AddLine("	// fill the tabular section attributes");
				
				TabularSectionItems = CurrentAttribute.GetItems();
				For Each TabularSectionAttributeItem In TabularSectionItems Do
					
					If TabularSectionAttributeItem.Mark = 0 Then
						Continue;
					EndIf;
					
					AttributeCodeText = "	NewRow." + TabularSectionAttributeItem.Data;
					SpaceCount = CurrentAttribute.NameLength - StrLen(TabularSectionAttributeItem.Data);
					
					For Counter = 0 To SpaceCount Do
						AttributeCodeText = AttributeCodeText + " ";
					EndDo;
					
					AttributeCodeText = AttributeCodeText + "= Undefined; // "
						+ AttributeTypesComment(TabularSectionAttributeItem.AttributeTypes);
						
					TabularSectionAttributesText.AddLine(AttributeCodeText);
				EndDo;
				
				TabularSectionText.AddLine("");
				TabularSectionText.AddLine("// fill the tabular section " + CurrentAttribute.Data + " ("
					+ CurrentAttribute.Presentation + ")");
				TabularSectionText.AddLine("For Each TextRow In " + OldObject + "." + CurrentAttribute.Data
					+ " Do");
				TabularSectionText.AddLine("	NewRow = " + NewObject + "." + CurrentAttribute.Data
					+ ".Add();");
				TabularSectionText.AddLine(TabularSectionAttributesText.GetText());
				TabularSectionText.AddLine("EndDo;");
			EndIf;
		EndDo;
		
		If StandardAttributesText.LineCount() > 1 Then
			CodeText.AddLine(StandardAttributesText.GetText());
		EndIf;
		
		CodeText.AddLine(AttributesText.GetText());
		
		If TabularSectionText.LineCount() > 1 Then
			CodeText.AddLine(TabularSectionText.GetText());
		EndIf;
		
	EndIf;
	
	CodeText.AddLine(CodeText.GetText());
	
EndProcedure

&AtServerNoContext
Function AttributeTypesComment(AttributeTypes)
	AttributeTypesCommentText = StrReplace(AttributeTypes, Chars.LF, Chars.LF + "			//");
	Return AttributeTypesCommentText;
EndFunction

&AtServer
Function CreateMetadataGroup(Kind, GroupPresentation)
	NewGroup = MetadataTree.GetItems().Add();
	NewGroup.Presentation = GroupPresentation;
	NewGroup.Data          = Kind;
	NewGroup.Picture        = PictureLib[Kind];
	
	Return NewGroup;
EndFunction

&AtServer
Procedure AddMetadataGroup(Kind, CollectionName)
	
	MetadataToAdd = Metadata[CollectionName];
	
	NewGroup = CreateMetadataGroup(Kind, CollectionName);
	
	For Each MetadataObject In MetadataToAdd Do
		
		AddMetadata(NewGroup, MetadataObject);
		
	EndDo;

EndProcedure

&AtServer
Function AddMetadata(TreeGroup, MetadataObject)
	
	CurrentItem = MetadataObject;
	
	NewRow = TreeGroup.GetItems().Add();
	NewRow.Presentation = CurrentItem.Synonym;
	NewRow.Data        = CurrentItem.Name;
	NewRow.Picture      = TreeGroup.Picture;
	NewRow.NameLength      = 0;
	
	// Standard attributes
	For Each AttributeItem In CurrentItem.StandardAttributes Do
		NewAttribute = NewRow.GetItems().Add();
		NewAttribute.Presentation      = AttributeItem.Presentation();
		NewAttribute.Data             = AttributeItem.Name;
		NewAttribute.AttributeTypes     = TypesAsString(AttributeItem.Type);
		NewAttribute.StandardAttribute = True;
		NewAttribute.Picture           = AttributePicture;
		
		NameLength = StrLen(NewAttribute.Data);
		If NewRow.NameLength < NameLength Then
			NewRow.NameLength = NameLength;
		EndIf;
	EndDo;

	// Attributes
	For Each AttributeItem In CurrentItem.Attributes Do
		NewAttribute = NewRow.GetItems().Add();
		NewAttribute.Presentation  = AttributeItem.Presentation();
		NewAttribute.Data         = AttributeItem.Name;
		NewAttribute.AttributeTypes = TypesAsString(AttributeItem.Type);
		NewAttribute.Picture       = AttributePicture;
		
		NameLength = StrLen(NewAttribute.Data);
		If NewRow.NameLength < NameLength Then
			NewRow.NameLength = NameLength;
		EndIf;
	EndDo;

	// Tabular sections
	For Each TabularSectionItem In CurrentItem.TabularSections Do
		NewAttribute = NewRow.GetItems().Add();
		NewAttribute.Presentation  = TabularSectionItem.Presentation();
		NewAttribute.Data         = TabularSectionItem.Name;
		NewAttribute.Picture       = TabularSectionPicture;
		NewAttribute.AttributeTypes = "TabularSection";
		NewAttribute.NameLength = 0;
		
		TabularSectionAttributes = TabularSectionItem.Attributes;
		For Each TabularSectionAttributeItem In TabularSectionAttributes Do
			NewTabularSectionAttribute = NewAttribute.GetItems().Add();
			NewTabularSectionAttribute.Presentation  = TabularSectionAttributeItem.Presentation();
			NewTabularSectionAttribute.Data         = TabularSectionAttributeItem.Name;
			NewTabularSectionAttribute.AttributeTypes = TypesAsString(TabularSectionAttributeItem.Type);
			NewTabularSectionAttribute.Picture       = AttributePicture;
			
			NameLength = StrLen(NewTabularSectionAttribute.Data);
			If NewAttribute.NameLength < NameLength Then
				NewAttribute.NameLength = NameLength;
			EndIf;
		EndDo;
	EndDo;
	
	Return NewRow;
	
EndFunction

&AtServer
Function TypesAsString(ValueType, OutputAllTypes = False)
	
	If TypeOf(ValueType) = Type("TypeDescription") Then
		
		ResultText = New TextDocument;
		
		Types = ValueType.Types();
		
		Index = 0;
		While OutputAllTypes And Index < Types.Count() Or Not OutputAllTypes And Index = 0 Do
			CurrentType = Types[Index];
			Index = Index + 1;
			
			If CurrentType = Type("String") Then
				ResultText.AddLine("String (" + ValueType.StringQualifiers.Length
					+ ?(ValueType.StringQualifiers.AllowedLength = AllowedLength.Variable, "*", "!") + ")");
			ElsIf CurrentType = Type("Number") Then
				ResultText.AddLine("Number (" + ValueType.NumberQualifiers.Precision + "."
					+ ValueType.NumberQualifiers.Scale + ")");
			ElsIf CurrentType = Type("Date") Then
				ResultText.AddLine("Date (" + ValueType.DateQualifiers.DateFractions + ")");
			Else
				ResultText.AddLine(TypeAsString(CurrentType));
			EndIf;
			
		EndDo;
		
		ResultText = ResultText.GetText();
		Return Left(ResultText, StrLen(ResultText) - 1);
	Else
		Return TypeAsString(ValueType);
	EndIf;
	
EndFunction

&AtServerNoContext
Function TypeAsString(ValueType)

	CurrentType = ValueType;
	
	If CurrentType = Type("Boolean") Then
		Return "Boolean";
	ElsIf CurrentType = Type("String") Then
		Return "String";
	ElsIf CurrentType = Type("Number") Then
		Return "Number";
	ElsIf CurrentType = Type("Date") Then
		Return "Date";
	ElsIf Catalogs.AllRefsType().ContainsType(CurrentType) Then
		Result = "Catalog.";
	ElsIf Enums.AllRefsType().ContainsType(CurrentType) Then
		Result = "Enum.";
	ElsIf Documents.AllRefsType().ContainsType(CurrentType) Then
		Result = "Document.";
	Else
		Return String(CurrentType);
	EndIf;
	
	TypeMetadata = Metadata.FindByType(CurrentType);
	
	Return Result + TypeMetadata.Name + " (" + TypeMetadata.Presentation() + ")";
	
EndFunction

#Region ItemMarking

&AtClient
Procedure MetadataTreeMarkOnChange(Item)
	RowId = Items.MetadataTreeTable.CurrentRow;
	MarkValue = Items.MetadataTreeTable.CurrentData.Mark;
	If MarkValue = 2 Then
		MarkValue = 0;
		Items.MetadataTreeTable.CurrentData.Mark = MarkValue;
	EndIf;
	MarkSelectedItem(RowId, MarkValue);
EndProcedure

&AtClient
Procedure MarkSelectedItem(RowId, MarkValue)
	TreeItem = MetadataTree.FindById(RowId);
	TreeItem.Mark = MarkValue;
	MarkChildItems(TreeItem, MarkValue);
	MarkParentsOfSelectedItem(TreeItem);
EndProcedure

&AtClient
Procedure MarkParentsOfSelectedItem(TreeItem)

	TreeItem = TreeItem.GetParent();

	If TreeItem = Undefined Then
		Return;
	EndIf;

	HasMarked = CheckFlag(TreeItem, True);
	HasUnmarked = CheckFlag(TreeItem, False);

	If HasMarked And HasUnmarked Then
		TreeItem.Mark = 2;
	ElsIf HasMarked Then
		TreeItem.Mark = 1;
	Else
		TreeItem.Mark = 0;
	EndIf;

	MarkParentsOfSelectedItem(TreeItem);

EndProcedure

&AtClient
Procedure MarkChildItems(TreeItem, MarkValue)
	TreeItems = TreeItem.GetItems();
	For Each ChildItem In TreeItems Do
		ChildItem.Mark = MarkValue;
		MarkChildItems(ChildItem, MarkValue);
	EndDo;
EndProcedure

&AtClient
Function CheckFlag(TreeItem, Mark = True)
	Result = False;

	TreeItems = TreeItem.GetItems();
	For Each ChildItem In TreeItems Do
		If ChildItem.Mark = Mark Or Result Then
			Result = True;
			Break;
		EndIf;
		Result = CheckFlag(ChildItem, Mark);
	EndDo;

	Return Result;
EndFunction

#EndRegion

#EndRegion

&AtClient
Procedure ExecuteCodeCompletion(Result, AdditionalParameters) Export
	If Result = DialogReturnCode.Yes Then
		ExecuteCodeAtServer();
	EndIf;
EndProcedure

&AtServer
Procedure ExecuteCodeAtServer()
	
	YAxMethodsInternal.ExecuteExpression(CodeText.GetText());
	
EndProcedure

&AtClient
Procedure FileSelectionCompletion(Result, AdditionalParameters) Export

	If TypeOf(Result) = Type("Array") Then
		If AdditionalParameters = "Open" Then
			CodeText.Read(Result[0]);
		Else
			CodeText.Write(Result[0]);
		EndIf;
	EndIf;

EndProcedure

&AtServerNoContext
Function GenerateMovementsCodeAtServer(Val GenerationCodeType, Val Document, Val Registers)
	
	GenerationParameters = New Structure;
	GenerationParameters.Insert("CodeType", GenerationCodeType);
	
	Return DataProcessors.YAxCodeGenerator.GenerateMovementsCode(Document, Registers, GenerationParameters);
	
EndFunction

&AtClient
Procedure FillMovementAttributeNames()
	
	DocumentType = TypeOf(MovementsDocument);
	If DocumentType <> Movements_DocumentType Then
		Movements_DocumentType = DocumentType;
		RegisterNames.Clear();
		
		If MovementsDocument = Undefined Then
			Return;
		EndIf;
		
		Registers = YAxMetadata.DocumentMovementRegisters(MovementsDocument);
		For Each RegisterItem In Registers Do
			Description = YAxMetadata.MetadataObjectDescription(RegisterItem.Value);
			RegisterNames.Add(RegisterItem.Value, Description.Presentation, , PictureLib[Description.TypeDescription.Name]);
		EndDo;
		
		RegisterNames.SortByPresentation();
	EndIf;
	
EndProcedure

#EndRegion