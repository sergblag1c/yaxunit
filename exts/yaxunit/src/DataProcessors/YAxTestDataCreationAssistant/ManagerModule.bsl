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

#Region Public

// Prepares the data for creating a test object.
//
// Parameters:
//  ObjectRef            - AnyRef - reference to a database object
//  SelectedMovements    - Array - names of the movement registers
//  GenerationSettings   - Structure - code generation settings
//
// Returns:
//  Structure:
//		* TestModuleCode - String - code that creates the objects
//		* DataProcessorManagerModuleCode - String - code that loads the templates into value tables
//		* ReferenceTemplates - Array - spreadsheet documents with the document movements
//
Function PreparedDataForTestObjectCreation(ObjectRef, SelectedMovements, GenerationSettings) Export
	
	CreationCode = New Structure;
	
	CreationCode.Insert("TestModuleCode", "");
	CreationCode.Insert("DataProcessorManagerModuleCode", "");
	CreationCode.Insert("ReferenceTemplates", New Array);
	
	ObjectData = PreparedObjectData(ObjectRef, SelectedMovements);
	
	Variables = NewVariables();
	
	AttributesBuilder = YAxTextUtils.TextBuilder();
	GenerateAttributesCode(ObjectData, AttributesBuilder, Variables);
	
	TabularSectionsBuilder = YAxTextUtils.TextBuilder();
	
	If GenerationSettings.UseTabularSectionTemplates Then
		GenerateTabularSectionsWithTemplatesCode(ObjectData.TabularSections, TabularSectionsBuilder, Variables);
		NeedReplacementValues = True;
	Else
		GenerateTabularSectionsCode(ObjectData.TabularSections, TabularSectionsBuilder, Variables);
		NeedReplacementValues = False;
	EndIf;
	
	If ObjectData.IsDocument And ObjectData.ObjectMovements.Count() Then
		PrepareMovementsData(
				ObjectData,
				CreationCode,
				Variables,
				GenerationSettings.InlineMovementTemplates);
		NeedReplacementValues = True;
	EndIf;
	
	ReplacementValuesBuilder = YAxTextUtils.TextBuilder();
	If NeedReplacementValues Then
		GenerateReplacementValuesCode(ReplacementValuesBuilder, Variables);
	EndIf;
	
	VariablesBuilder = YAxTextUtils.TextBuilder();
	GenerateVariablesCode(VariablesBuilder, Variables);
	
	Builder = YAxTextUtils.TextBuilder()
		.AddText(VariablesBuilder.Text()).LineBreak()
		.NewLineByTemplate(ObjectBuilderCallTemplate(), ObjectData.ObjectType)
		.AddText(AttributesBuilder.Text()).LineBreak()
		.AddText(ReplacementValuesBuilder.Text()).LineBreak()
		.AddText(TabularSectionsBuilder.Text());
	
	CreationCode.TestModuleCode = Builder.Text();
	
	Return CreationCode;
	
EndFunction

// Prepares the data for loading the movements.
//
// Parameters:
//  ObjectRef            - AnyRef - reference to a database object
//  SelectedMovements    - Array - names of the movement registers
//  GenerationSettings   - Structure - code generation settings
//
// Returns:
//  Structure:
//		* MovementFillingCode - String - code that creates the objects
//
Function PreparedDataForMovementsLoading(ObjectRef, SelectedMovements, GenerationSettings) Export
	
	FillCode = New Structure;
	FillCode.Insert("MovementFillingCode", "");
	
	ObjectData = PreparedObjectData(ObjectRef, SelectedMovements);
	
	Variables = NewVariables();
	
	Registrar = PreparedAttributeData("Registrar", ObjectRef);
	AddNewVariable(Variables, Registrar);
	
	UseMovementRegisterTemplates = GenerationSettings.UseRegisterMovementTemplates;
	
	MainCodeBuilder =
		YAxTextUtils.TextBuilder();
		
	For Each MovementSet In ObjectData.ObjectMovementsData Do
		If UseMovementRegisterTemplates Then
			GenerateMovementsBuilderWithInlineTemplatesCode(MainCodeBuilder, MovementSet, Variables, ObjectRef);
		Else
			GenerateMovementsBuilderCode(MainCodeBuilder, MovementSet, Variables, ObjectRef);
		EndIf;
	EndDo;
		
	VariablesBuilder = YAxTextUtils.TextBuilder();
	GenerateVariablesCode(VariablesBuilder, Variables);
	
	Builder = YAxTextUtils.TextBuilder()
		.AddText(VariablesBuilder.Text()).LineBreak()
		.AddText(MainCodeBuilder.Text()).LineBreak();
	
	FillCode.MovementFillingCode = Builder.Text();
	
	Return FillCode;
	
EndFunction

#EndRegion

#Region Private

Function PreparedObjectData(ObjectRef, SelectedMovements)
	
	Object = ObjectRef.GetObject();
	ObjectData = FilledAttributeValues(Object);
	
	If ObjectData.IsDocument Then
		ObjectMovements = PrepareDocumentMovements(Object, SelectedMovements);
		ObjectData.Insert("ObjectMovements", ObjectMovements);
		
		ObjectMovementsData = PrepareDocumentMovementsData(ObjectMovements);
		ObjectData.Insert("ObjectMovementsData", ObjectMovementsData);
	EndIf;
	
	Return ObjectData;
	
EndFunction

Procedure PrepareMovementsData(ObjectData, CreationCode, Variables, InlineTemplate)
	
	Builder =
		YAxTextUtils.TextBuilder();
	
	MovementTemplates = DocumentMovementTemplates(ObjectData.ObjectMovements, Variables);
	
	GenerateTemplatesPreparationCode(MovementTemplates, Variables, Builder, InlineTemplate);
	
	CreationCode.DataProcessorManagerModuleCode = Builder.Text();
	
	If Not InlineTemplate Then
		TemplateLayouts = MovementTemplateLayouts(MovementTemplates);
		CreationCode.ReferenceTemplates = TemplateLayouts;
	EndIf;

EndProcedure

Function FilledAttributeValues(ObjectData)
	
	ObjectMetadata = ObjectData.Metadata();
	MetadataFullName = ObjectMetadata.FullName();
	
	AttributeValues = New Structure;
	AttributeValues.Insert("ObjectType", MetadataFullName); // replace with getting the object name from the metadata tree
	
	IsDocument = StrFind(MetadataFullName, "Document") <> 0;
	AttributeValues.Insert("IsDocument", IsDocument);
	
	For Each Attribute In ObjectMetadata.StandardAttributes Do
		If IsAttributeExcluded(Attribute) Then
			Continue;
		EndIf;
		
		AddAttributeValueToStructure(ObjectData, AttributeValues, Attribute.Name);
	EndDo;
	
	For Each Attribute In ObjectMetadata.Attributes Do
		AddAttributeValueToStructure(ObjectData, AttributeValues, Attribute.Name);
	EndDo;
	
	TabularSections = New Array;
	
	For Each TabularSection In ObjectMetadata.TabularSections Do
		TabularSectionRows = Undefined;
		
		Execute("TabularSectionRows = ObjectData." + TabularSection.Name);
		
		TabularSectionAttributes = TabularSection.Attributes;
		TabularSectionRowsData = New Array;
		
		For Each TabularSectionRow In TabularSectionRows Do
			RowData = New Structure;
			
			For Each TabularSectionAttribute In TabularSectionAttributes Do
				AddAttributeValueToStructure(TabularSectionRow, RowData, TabularSectionAttribute.Name, TabularSectionRow.LineNumber);
			EndDo;
			
			TabularSectionRowsData.Add(RowData);
		EndDo;
		
		If TabularSectionRowsData.Count() Then
			TabularSections.Add(PreparedTabularSectionData(TabularSection.Name, TabularSectionRowsData, TabularSectionRows.Unload()));
		EndIf;
	EndDo;
	 
	AttributeValues.Insert("TabularSections", TabularSections);
	
	Return AttributeValues;
	
EndFunction

Procedure AddAttributeValueToStructure(ObjectData, AttributeValues, AttributeName, LineNumber = "")
	
	AttributeValue = ObjectData[AttributeName];
	
	If IsAttributeValueFilled(AttributeValue) Then
	
		AttributeData = PreparedAttributeData(AttributeName, AttributeValue, LineNumber);
		
		DefaultInitializationCode = DefaultAttributeInitializationCode(AttributeName);
		
		If ValueIsFilled(DefaultInitializationCode) Then
			AttributeData.InitCode = DefaultInitializationCode;
		ElsIf AttributeData.IsPrimitiveType Then
			AttributeData.InitCode = CodeForPrimitiveValue(AttributeValue);
		Else
			AttributeData.InitCode = InitializationCodeByValue(AttributeValue);
		EndIf;
		
		AttributeValues.Insert(AttributeName, AttributeData);
	EndIf;
	
EndProcedure

Function PrepareDocumentMovements(ObjectData, SelectedMovements)
	
	ObjectMetadata = ObjectData.Metadata();
	
	MovementsCollection = New Structure;
	
	For Each MovementMetadata In ObjectMetadata.RegisterRecords Do
		If SelectedMovements.Find(MovementMetadata.FullName()) <> Undefined Then
			MovementsCollection.Insert(MovementMetadata.Name);
		EndIf;
	EndDo;
	
	For Each Movement In MovementsCollection Do
		RegisterMovements = ObjectData.RegisterRecords[Movement.Key];
		RegisterMovements.Read();
		
		If RegisterMovements.Count() Then
			MovementsCollection[Movement.Key] = RegisterMovementsTable(RegisterMovements);
		Else
			MovementsCollection.Delete(Movement.Key);
		EndIf;
	EndDo;
	
	Return MovementsCollection;
	
EndFunction

Function PrepareDocumentMovementsData(MovementsCollection)
	
	ObjectMovementsData = New Array;
	
	For Each Movement In MovementsCollection Do
		MovementData = New Array;
		
		For Each MovementRow In Movement.Value Do
			RowData = New Structure;
			
			For Each MovementAttribute In Movement.Value.Columns Do
				AddAttributeValueToStructure(MovementRow, RowData, MovementAttribute.Name, MovementRow.LineNumber);
			EndDo;
			
			MovementData.Add(RowData);
		EndDo;
		
		If MovementData.Count() Then
			ObjectMovementsData.Add(PreparedTabularSectionData(Movement.Key,
											MovementData,
											Movement.Value));
		EndIf;
	EndDo;
	
	Return ObjectMovementsData;
		
EndFunction

Function RegisterMovementsTable(RegisterMovements)
	RegisterMetadata = RegisterMovements.Metadata();
	
	If YAxMetadata.IsAccountingRegister(RegisterMetadata) Then
		MovementsTable = RegisterMovements.Unload();
		MovementsTable = MovementsTable.CopyColumns();
		
		For Each Movement In RegisterMovements Do
			NewRow = MovementsTable.Add();
			FillPropertyValues(NewRow, Movement);
			
			For Each SubcontoDr In Movement.AccountDr.ExtDimensionTypes Do
				NewRow["ExtDimensionDebit" + SubcontoDr.LineNumber] = Movement.ExtDimensionDr[SubcontoDr.ExtDimensionType];
			EndDo;
			
			For Each SubcontoCr In Movement.AccountCr.ExtDimensionTypes Do
				NewRow["ExtDimensionCredit" + SubcontoCr.LineNumber] = Movement.ExtDimensionCr[SubcontoCr.ExtDimensionType];
			EndDo;
		EndDo;
		
	Else
		MovementsTable = RegisterMovements.Unload();
	EndIf;
	
	Return MovementsTable;

EndFunction

#Region CodeGeneration

Procedure GenerateAttributesCode(AttributeValues, Builder, Variables)
	
	For Each AttributeItem In AttributeValues Do
		AttributeData = AttributeItem.Value;
		
		SkippedProperties = StrSplit("ObjectType,IsDocument,ObjectMovements", ",");
		
		If SkippedProperties.Find(AttributeItem.Key) <> Undefined Then
			Continue;
		EndIf;
		
		If TypeOf(AttributeData) = Type("Array") Then
			Continue;
		EndIf;
	
		If AttributeData.IsPrimitiveType Then
			Builder
				.NewLineByTemplate(".Set(""%1"", %2)",
										AttributeData.Name,
										AttributeData.InitCode)
				.Tabulation(3);
		Else
			Builder
				.NewLineByTemplate(".Set(""%1"", %2)",
										AttributeData.Name,
										AttributeData.NameOfVariable)
				.Tabulation(3);
				
			AddNewVariable(Variables, AttributeData);
		EndIf;
		
	EndDo;
	
	Builder.NewLine(";").Tabulation(1);
	
EndProcedure

Procedure GenerateTabularSectionsCode(TabularSections, Builder, Variables)
	
	For Each TabularSection In TabularSections Do
		
		Builder.NewLineByTemplate(TabularSectionContextTemplate(), TabularSection.Name);
		
		For Each TabularSectionRow In TabularSection.Rows Do
			
			Builder.NewLine(".AddRow()").Tabulation(2);
			
			For Each TabularSectionAttribute In TabularSectionRow Do
				AttributeData = TabularSectionAttribute.Value;
				
				If AttributeData.IsPrimitiveType Then
					Builder
						.NewLineByTemplate(".Set(""%1"", %2)",
												AttributeData.Name,
												AttributeData.InitCode)
						.Tabulation(3);
				
				Else
					FoundValue = Variables.Find(AttributeData.Value, "Value");
					
					If FoundValue = Undefined Then
						AddNewVariable(Variables, AttributeData);
						
						VariableName = AttributeData.NameOfVariable;
					Else
						VariableName = FoundValue.NameOfVariable;
					EndIf;
					
					Builder
						.NewLineByTemplate(".Set(""%1"", %2)",
											AttributeData.Name,
											VariableName)
						.Tabulation(3);
				EndIf;
			EndDo;
			
		EndDo;
		
		Builder
			.NewLine(";")
				.Tabulation(1)
			.LineBreak();
	EndDo;
	
EndProcedure

Procedure GenerateTabularSectionsWithTemplatesCode(TabularSections, Builder, Variables)

	TypesCache = New Map;
	PreparedTabularSections = New Array;

	For Each TabularSection In TabularSections Do
		TemplateName = StrTemplate("Template%1", TabularSection.Name);
		TemplateData = PrepareValueTableTemplate(TabularSection.TabularSectionDataCopy, Variables);

		PreparedTabularSections.Add(New Structure("Name, TemplateName, TabularSectionReference", TabularSection.Name, TemplateName, TemplateData));
	EndDo;

	For Each TabularSectionTemplateData In PreparedTabularSections Do

		TabularSectionTemplate = MarkdownTableToVariableCode(TabularSectionTemplateData.TabularSectionReference.TemplateTable, TabularSectionTemplateData.NameTemplate);

		Builder
			.NewLineByTemplate("// Tabular section ""%1""", TabularSectionTemplateData.Name);

		ColumnTypes = TabularSectionTemplateData.TabularSectionReference.ColumnTypes;

		GenerateTypeMappingCode(Builder, ColumnTypes, TypesCache, TabularSectionTemplateData.Name);

		Builder
			.AddText(TabularSectionTemplate)
				.LineBreak()
			.NewLine("ObjectCreationParameters = New Structure(""RequiredFieldsStub,DataExchangeLoad"", True, True);")
			.NewLineByTemplate(
					"TabularSectionData%1 = YAxUnit.TestData().LoadFromTemplate(%2, TypeMap%1,, ReplacedValues, ObjectCreationParameters);",
					TabularSectionTemplateData.Name,
					TabularSectionTemplateData.NameTemplate)
				.LineBreak()
			.NewLineByTemplate("TabularSection%1 = %2.TabularSection(""%1"");", TabularSectionTemplateData.Name, MainVariable())
			.NewLineByTemplate("For Each TSRow In TabularSectionData%1 Do", TabularSectionTemplateData.Name)
				.NewLine("RowData = YAxCollections.ValueTableRowToStructure(TSRow);").Tabulation(1)
				.NewLineByTemplate("TabularSection%1.AddRow(RowData)", TabularSectionTemplateData.Name).Tabulation(1)
			.NewLine("EndDo;")
				.LineBreak();

	EndDo;

EndProcedure

Procedure GenerateMovementsBuilderCode(Builder, MovementSet, Variables, ObjectRef)

	Shift = 1;

	Builder
		.NewLineByTemplate(MovementsBuilderCallTemplate(), ObjectRef, "Registrar", MovementSet.Name, "");

	For Each SetRow In MovementSet.Rows Do
		
		Builder.NewLine(".AddRow()").Tabulation(Shift);
		
		For Each ColumnItem In SetRow Do
			AttributeData = ColumnItem.Value;
			
			If AttributeData.IsPrimitiveType Then
				Builder
					.NewLineByTemplate(".Set(""%1"", %2)",
						AttributeData.Name,
						AttributeData.InitCode)
					.Tabulation(Shift + 1);
				
			Else
				FoundValue = Variables.Find(AttributeData.Value, "Value");
				
				If FoundValue = Undefined Then
					AddNewVariable(Variables, AttributeData);
					
					VariableName = AttributeData.NameOfVariable;
				Else
					VariableName = FoundValue.NameOfVariable;
				EndIf;
				
				Builder
					.NewLineByTemplate(".Set(""%1"", %2)",
						AttributeData.Name,
						VariableName)
					.Tabulation(Shift + 1);
			EndIf;
		EndDo;
	EndDo;

	Builder
		.NewLine(".Write();")
		.LineBreak();

EndProcedure

Procedure GenerateMovementsBuilderWithInlineTemplatesCode(Builder, MovementSet, Variables, ObjectRef)

	Shift = 1;
		
	TemplateName = StrTemplate("Template%1", MovementSet.Name);
	PreparedData = PrepareValueTableTemplate(MovementSet.TabularSectionDataCopy, Variables);
	TabularSectionTemplate = MarkdownTableToVariableCode(PreparedData.TemplateTable, TemplateName);
		
	GenerateReplacementValuesCode(Builder, Variables);

	Builder
		.LineBreak()
		.NewLineByTemplate("// Movements ""%1""", MovementSet.Name);

	ColumnTypes = PreparedData.ColumnTypes;
		
	TypesCache = New Map;
	GenerateTypeMappingCode(Builder, ColumnTypes, TypesCache, MovementSet.Name);

	Builder
		.AddText(TabularSectionTemplate, Shift - 1)
			.LineBreak()
		.NewLineByTemplate(MovementsBuilderCallTemplate(), ObjectRef, "Registrar", MovementSet.Name, ";")
			.LineBreak()
		.NewLine("ObjectCreationParameters = New Structure(""RequiredFieldsStub,DataExchangeLoad"", True, True);")
		.NewLineByTemplate(
				"MovementData%1 = YAxUnit.TestData().LoadFromTemplate(%2, TypeMap%1,, ReplacedValues, ObjectCreationParameters);",
				MovementSet.Name, TemplateName)
			.LineBreak()
		.NewLineByTemplate("For Each TSRow In MovementData%1 Do", MovementSet.Name)
			.NewLine("RowData = YAxCollections.ValueTableRowToStructure(TSRow);").Tabulation(Shift)
			.NewLineByTemplate("Movements%1.AddRow(RowData);", MovementSet.Name).Tabulation(Shift)
		.NewLine("EndDo;")
			.LineBreak();

	Builder
		.NewLineByTemplate("Movements%1.Write();", MovementSet.Name)
			.LineBreak();

EndProcedure

Procedure GenerateVariablesCode(Builder, Variables, ShiftStep = 0)
	
	Variables.Collapse("Order, VariableName,Name,Type,Value,InitCode,RowNumber");
	Variables.Sort("Order DESC, RowNumber");
	
	For Each VariableItem In Variables Do
		ValueAssignmentCode = StrTemplate("%1 = %2", VariableItem.NameOfVariable, VariableItem.InitCode);
		Builder.InsertFirstLine(ValueAssignmentCode).Tabulation(ShiftStep);
	EndDo;
		
	Builder.InsertFirstLine("// Variables");

EndProcedure

Procedure GenerateReplacementValuesCode(Builder, Variables)
	
	Builder
		.NewLine("// Replaced values")
		.NewLine("ReplacedValues = New Map;");

	For Each VariableItem In Variables Do
		Builder
			.NewLineByTemplate("ReplacedValues.Insert(""%1"", %2);", VariableItem.NameOfVariable, VariableItem.NameOfVariable);
	EndDo;

EndProcedure

Function VariableName(AttributeData)

	If AttributeData.RowNumber = "" Then
		VariableName = StrTemplate("%1%2", AttributeData.Name, AttributeData.RowNumber);
	Else
		VariableName = StrTemplate("%1Str%2", AttributeData.Name, AttributeData.RowNumber);
	EndIf;

	Return VariableName;

EndFunction

Function IsAttributeExcluded(Val AttributeData)

	Return StrFind("Posted,Ref,DeletionMark,Predefined,IsFolder,PredefinedDataName", AttributeData.Name) <> 0;

EndFunction

#EndRegion

#Region MovementTemplates

Function DocumentMovementTemplates(ObjectMovements, Variables)

	MovementTemplates = New Structure;

	For Each Movement In ObjectMovements Do
		MovementTemplate = PrepareValueTableTemplate(Movement.Value, Variables);
		MovementTemplates.Insert(Movement.Key, MovementTemplate);
	EndDo;

	Return MovementTemplates;

EndFunction

Function PrepareValueTableTemplate(TableToLoad, Variables)

	TemplateData = New Structure;
	TemplateData.Insert("ColumnTypes");
	TemplateData.Insert("TemplateTable");

	ColumnTypes = New Structure;
	TableForTemplate = New ValueTable;

	For Each Column In TableToLoad.Columns Do
		If Column.Name = "Registrar"
			Or Column.Name = "PointInTime"
			Or StrStartsWith(Column.Name, "ExtDimensionType") Then
			Continue;
		EndIf;
		
		TableForTemplate.Columns.Add(Column.Name);
	EndDo;

	For Each RowItem In TableToLoad Do
		NewRow = TableForTemplate.Add();
		
		For Each Column In TableToLoad.Columns Do
			
			If Column.Name = "Registrar"
				Or Column.Name = "PointInTime"
				Or StrStartsWith(Column.Name, "ExtDimensionType") Then
				Continue;
			EndIf;
			
			Value = RowItem[Column.Name];

			If Not IsAttributeValueFilled(Value) Then
				Continue;
			EndIf;
			
			If IsPrimitiveType(Value) Then
				NewRow[Column.Name] = Value;
			Else
				FoundValue = Variables.Find(Value, "Value");
				
				If FoundValue = Undefined Then
					EnrichedValue = PreparedAttributeData(Column.Name, Value, RowItem.LineNumber);
					AddNewVariable(Variables, EnrichedValue);
					
					NewRow[Column.Name] = EnrichedValue.NameOfVariable;
				Else
					NewRow[Column.Name] = FoundValue.NameOfVariable;
				EndIf;
			EndIf;
			
			If ColumnTypes.Property(Column.Name) Then
				TypeArray = ColumnTypes[Column.Name].Types();
				TypeArray.Add(TypeOf(Value));
			Else
				TypeArray = New Array;
				TypeArray.Add(TypeOf(Value));
			EndIf;
			
			ColumnTypes.Insert(Column.Name, New TypeDescription(TypeArray));
		EndDo;
		
	EndDo;

	TemplateData.ColumnTypes = ColumnTypes;
	TemplateData.TemplateTable = TableForTemplate;

	Return TemplateData;

EndFunction

Procedure GenerateTemplatesPreparationCode(MovementTemplates, Variables, Builder, InlineTemplate)
			
	TypesCache = New Map;

	For Each Template In MovementTemplates Do
		
		TemplateData = Template.Value;
		
		FunctionParameters = ?(InlineTemplate, "ReplacedValues", "TemplateName, ReplacedValues");
		
		Builder
			.NewLineByTemplate("Function MovementData%1(%2) Export",
				Template.Key, FunctionParameters)
				.LineBreak();
				
		ColumnTypes = TemplateData.ColumnTypes;
		
		GenerateTypeMappingCode(Builder, ColumnTypes, TypesCache, , 1);
		
		If InlineTemplate Then
			TemplateCode = MarkdownTableToVariableCode(Template.Value.TemplateTable);
			
			Builder
				.AddText(TemplateCode, 1)
				.LineBreak();
		Else
			Builder.NewLine("Template = GetTemplate(TemplateName);");
		EndIf;
		
		Builder
			.NewLine("ObjectCreationParameters = New Structure(""RequiredFieldsStub,DataExchangeLoad"", True, True);")
				.Tabulation(1)
			.NewLine("DataForWrite = YAxUnit.TestData().LoadFromTemplate(Template, TypeMap,, ReplacedValues, ObjectCreationParameters);")
				.Tabulation(1)
				.LineBreak()
			.NewLine("Return DataForWrite;")
				.Tabulation(1)
				.LineBreak()
			.NewLine("EndFunction")
				.LineBreak();
	EndDo;

EndProcedure

Function MovementTemplateLayouts(MovementTemplates)
	
	TemplateLayouts = New Structure;

	For Each Template In MovementTemplates Do
		TemplateLayouts.Insert(Template.Key, SpreadsheetFromTable(Template.Value.TemplateTable));
	EndDo;

	Return TemplateLayouts;

EndFunction

Procedure GenerateTypeMappingCode(Builder, ColumnTypes, TypesCache, VariablePostfix = "", Shift = 0)
	
	Builder
			.NewLine("FieldTypes = New Map;").Tabulation(Shift);
			
	For Each ColumnTypeItem In ColumnTypes Do
		
		PossibleObjectTypes = ColumnTypeItem.Value.Types();
		
		ObjectTypes = New Array;
		
		For Each ObjectType In PossibleObjectTypes Do
			TypePresentation = TypesCache[ObjectType];
			
			If TypePresentation = Undefined Then
				TypePresentation = TypeStringPresentation(ObjectType);
				TypesCache[ObjectType] = TypePresentation;
			EndIf;
			
			ObjectTypes.Add(TypePresentation);
		EndDo;
			
		Builder
			.NewLineByTemplate("FieldTypes.Insert(""%1"", YAxCollections.ValueToArray(%2));",
				ColumnTypeItem.Key, StrConcat(ObjectTypes, ", "))
			.Tabulation(Shift);
		
	EndDo;

	Builder
	.LineBreak()
		.NewLineByTemplate("TypeMap%1 = New Map;", VariablePostfix).Tabulation(Shift)
		.NewLine("For each FieldType In FieldTypes Do").Tabulation(Shift)
			.NewLine("FieldName = FieldType.Key;").Tabulation(Shift + 1)
			.NewLine("TypeDescription = New TypeDescription(FieldType.Value);").Tabulation(Shift + 1)
			.NewLineByTemplate("TypeMap%1.Insert(FieldName, TypeDescription);", VariablePostfix).Tabulation(Shift + 1)
		.NewLine("EndDo;").Tabulation(Shift)
	.LineBreak();

EndProcedure

#EndRegion

#Region Builders

Function NewVariables()
	
	Variables = New ValueTable;
	Variables.Columns.Add("VariableName");
	Variables.Columns.Add("Name");
	Variables.Columns.Add("Type");
	Variables.Columns.Add("Value");
	Variables.Columns.Add("InitCode");
	Variables.Columns.Add("RowNumber");
	Variables.Columns.Add("Order");

	Return Variables;

EndFunction

Procedure AddNewVariable(Variables, AttributeData)

	NewVariable = Variables.Add();
	FillPropertyValues(NewVariable, AttributeData);
	
	VariableSortOrder = YAxTestDataOverridable.VariableSortOrder();

	Order = VariableSortOrder[NewVariable.Type];
	NewVariable.Order = ?(Order = Undefined, 99, Order);

	If ValueIsFilled(NewVariable.InitCode) Then
		Return;
	EndIf;

	InitializationCodeByValue = InitializationCodeByValue(AttributeData.Value);
	NewVariable.InitCode = InitializationCodeByValue;

EndProcedure

Function PreparedAttributeData(AttributeName, Value, LineNumber = "", InitializationCode = "")

	AttributeData = New Structure;
	AttributeData.Insert("Name", AttributeName);
	AttributeData.Insert("Value", Value);
	AttributeData.Insert("Type", TypeOf(Value));
	AttributeData.Insert("IsPrimitiveType", IsPrimitiveType(Value));
	AttributeData.Insert("RowNumber", LineNumber);
	AttributeData.Insert("InitCode", InitializationCode);
	AttributeData.Insert("VariableName", VariableName(AttributeData));

	Return AttributeData;

EndFunction

Function PreparedTabularSectionData(Name, Rows, TabularSectionDataCopy)

	TabularSectionData = New Structure;
	TabularSectionData.Insert("Name", Name);
	TabularSectionData.Insert("Rows", Rows);
	TabularSectionData.Insert("TabularSectionDataCopy", TabularSectionDataCopy);

	Return TabularSectionData;

EndFunction

#EndRegion

#Region CodeTemplates

Function MainVariable()

	Return "TestObject";

EndFunction

Function ObjectBuilderCallTemplate()

	Template = StrTemplate("// Object builder '%2'
							|%1 = YAxUnit.TestData()
							|		.ObjectBuilder(""%2"")", MainVariable(), "%1");

	Return Template;

EndFunction

Function MovementsBuilderCallTemplate()

	Template = "// Movements builder of document %1 for the register '%3'
			|Movements%3 = YAxUnit.TestData()
			|	.MovementsBuilder(%2, ""%3"")%4";

	Return Template;

EndFunction

Function TabularSectionContextTemplate()

	Template = StrTemplate("// Tabular section '%2'
							|TS = %1
							|	.TabularSection(""%2"")",
						MainVariable(),
						"%1");

	Return Template;

EndFunction

Function NewInitializationCodeByTypes()

	InitializationCode = New Map;

	YAxTestDataOverridable.InitializationCodeByTypes(InitializationCode);

	Return InitializationCode;
	
EndFunction

Function InitializationCodeByValue(Value)

	If IsPrimitiveType(Value) Then
		Return CodeForPrimitiveValue(Value);
	EndIf;

	ValueType = TypeOf(Value);

	If Metadata.FindByType(ValueType) = Undefined Then
		Return StrTemplate("%1.%2;", String(ValueType), String(Value));
	EndIf;

	ValueMetadata = Value.Metadata();
	InitializationCodeTemplate = "PredefinedValue(""%1.%2"");";

	If YAxMetadata.IsEnum(ValueMetadata) Then
		Return StrTemplate(InitializationCodeTemplate, ValueMetadata.FullName(), XMLString(Value));
		
	ElsIf YAxMetadata.IsCatalog(ValueMetadata)
			Or YAxMetadata.IsChartOfAccounts(ValueMetadata)
			Or YAxMetadata.IsChartOfCharacteristicTypes(ValueMetadata) Then
			
		If Value.Predefined Then
			Return StrTemplate(InitializationCodeTemplate, ValueMetadata.FullName(), Value.PredefinedDataName);
		Else
			ConstantData = YAxTestDataOverridable.ConstantData();
			
			LookupField = ConstantData[ValueType];
			
			If Not LookupField = Undefined Then
				MetadataObjectDescription = YAxMetadata.MetadataObjectDescription(Value.Metadata());
				
				If LookupField = "Code" Then
					Return StrTemplate("%1.%2.FindByCode(""%3""); // %4",
						MetadataObjectDescription.TypeDescription.NameCollections,
						MetadataObjectDescription.Name,
						Value.Code,
						Value.Description);
				ElsIf LookupField = "Description" Then
					Return StrTemplate("%1.%2.FindByDescription(""%3"");",
						MetadataObjectDescription.TypeDescription.NameCollections,
						MetadataObjectDescription.Name,
						Value.Description);
				EndIf;
			EndIf;
			
			InitializationCodeByTypes = NewInitializationCodeByTypes();
			InitializationCodeByType = InitializationCodeByTypes[ValueType];
			
			If ValueIsFilled(InitializationCodeByType) Then
				Return StrTemplate(InitializationCodeByType, String(Value));
			Else
				ValueFullName =  Value.Metadata().FullName();
				Return StrTemplate("YAxUnit.TestData().CreateItem(""%1"", ""%2""); // %2", ValueFullName, String(Value));
			EndIf;

		EndIf;
	ElsIf YAxMetadata.IsDocument(ValueMetadata) Then
		ValueFullName =  Value.Metadata().FullName();
		Return StrTemplate("YAxUnit.TestData().CreateDocument(""%1""); // %2", ValueFullName, String(Value));
	Else
		Return "Undefined;";
	EndIf;
		
EndFunction

Function IsPrimitiveType(Value)

	Return TypeOf(Value) = Type("Boolean")
		Or TypeOf(Value) = Type("String")
		Or TypeOf(Value) = Type("Date")
		Or TypeOf(Value) = Type("PointInTime")
		Or TypeOf(Value) = Type("Number")
		Or TypeOf(Value) = Type("Undefined")
		Or TypeOf(Value) = Type("Null");

EndFunction

Function CodeForPrimitiveValue(Value)

	ValueType = TypeOf(Value);

	If ValueType = Type("Boolean") Then
		
		Result = Format(Value, "BF=False; BT=True");
		
	ElsIf ValueType = Type("String") Then
		
		EscapedDescription = EscapeString(Value);
		
		Result = "NStr(""en = '" + EscapedDescription + "'"")";
		
	ElsIf ValueType = Type("Number") Then
		
		Result = Format(Value, "NG=;NDS='.'");
		
	ElsIf ValueType = Type("Date") Then
		
		Result = "'" + Format(Value, "DF='yyyy.MM.dd HH:mm:ss';") + "'";
		
	Else
		
		Result = StrTemplate("XMLValue(Type(""%1""), ""%2"")", ValueType, XMLString(Value));
		
	EndIf;

	Return Result;

EndFunction

Function DefaultAttributeInitializationCode(AttributeName)

	AttributeInitializationCode = YAxTestDataOverridable.DefaultAttributeValueReplacement();
	AttributeInitializationCodeValue = AttributeInitializationCode[AttributeName];

	If AttributeInitializationCodeValue = Undefined Then
		AttributeInitializationCodeValue = "";
	EndIf;

	Return AttributeInitializationCodeValue;

EndFunction

Function MarkdownTableToVariableCode(TableToConvert, VariableName = "Template")

	MarkdownTable =
		DataProcessors.YAxTestDataTemplateEditor.ConvertToTextDocument(
														SpreadsheetFromTable(TableToConvert));

	PreparedMarkdownTable = StrReplace(MarkdownTable, Chars.LF, Chars.LF + "|");
	Template = StrTemplate("%1 = ""%2"";",
						VariableName,
						TrimAll(PreparedMarkdownTable));
						
	Return Template;

EndFunction
#EndRegion

#Region GeneralPurpose

Function IsAttributeValueFilled(Val AttributeValue)

	Return ValueIsFilled(AttributeValue) And AttributeValue <> False;

EndFunction

Function SpreadsheetFromTable(Table)

	Spreadsheet = New SpreadsheetDocument;
	Line = New Line(SpreadsheetDocumentCellLineType.Solid, 1);

	// Output the table header
	ColumnIndex = 0;
	While ColumnIndex < Table.Columns.Count() Do
		Column = Table.Columns[ColumnIndex];
		Cell = Spreadsheet.Area(1, ColumnIndex + 1, 1, ColumnIndex + 1);
		Cell.Text = Column.Name;
		
		Cell.BorderTop = Line;
		Cell.BorderLeft = Line;
		Cell.BorderRight = Line;
		Cell.BorderBottom = Line;

		ColumnIndex = ColumnIndex + 1;
	EndDo;

	// Output the table rows
	RowIndex = 0;
	While RowIndex < Table.Count() Do
		TableRow = Table[RowIndex];
		ColumnIndex = 0;
		While ColumnIndex < Table.Columns.Count() Do
			Column = Table.Columns[ColumnIndex];
			Cell = Spreadsheet.Area(RowIndex + 2, ColumnIndex + 1, RowIndex + 2, ColumnIndex + 1);
			Cell.Text = Format(TableRow[Column.Name], "NG=0");

			Cell.BorderTop = Line;
			Cell.BorderLeft = Line;
			Cell.BorderRight = Line;
			Cell.BorderBottom = Line;

			ColumnIndex = ColumnIndex + 1;
		EndDo;
		RowIndex = RowIndex + 1;
	EndDo;

	Return Spreadsheet;

EndFunction

Function IsRef(CheckedType)

	Return CheckedType <> Type("Undefined") And AllRefsTypeDescription().ContainsType(CheckedType);

EndFunction

Function AllRefsTypeDescription()

	Return New TypeDescription(New TypeDescription(New TypeDescription(New TypeDescription(New TypeDescription(
		New TypeDescription(New TypeDescription(New TypeDescription(New TypeDescription(
			Catalogs.AllRefsType(),
			Documents.AllRefsType().Types()),
			ExchangePlans.AllRefsType().Types()),
			Enums.AllRefsType().Types()),
			ChartsOfCharacteristicTypes.AllRefsType().Types()),
			ChartsOfAccounts.AllRefsType().Types()),
			ChartsOfCalculationTypes.AllRefsType().Types()),
			BusinessProcesses.AllRefsType().Types()),
			BusinessProcesses.RoutePointsAllRefsType().Types()),
			Tasks.AllRefsType().Types());

EndFunction

Function EscapeString(Value)

	EscapedDescription = String(Value);
	EscapedDescription = StrReplace(EscapedDescription, Chars.LF, Chars.LF + "|");
	EscapedDescription = StrReplace(EscapedDescription, "'", "''");
	EscapedDescription = StrReplace(EscapedDescription, """", """"""); // Replace one quote with two

	Return EscapedDescription;

EndFunction

Function TypeStringPresentation(ValueType)

	Presentation = "";

	If IsRef(ValueType) Then

		FullName = Metadata.FindByType(ValueType).FullName();
		ObjectName = StrSplit(FullName, ".")[1];
		
		If Catalogs.AllRefsType().ContainsType(ValueType) Then
			Presentation = "CatalogRef";
		
		ElsIf Documents.AllRefsType().ContainsType(ValueType) Then
			Presentation = "DocumentRef";
		
		ElsIf BusinessProcesses.AllRefsType().ContainsType(ValueType) Then
			Presentation = "BusinessProcessRef";
		
		ElsIf ChartsOfCharacteristicTypes.AllRefsType().ContainsType(ValueType) Then
			Presentation = "ChartOfCharacteristicTypesRef";
		
		ElsIf ChartsOfAccounts.AllRefsType().ContainsType(ValueType) Then
			Presentation = "ChartOfAccountsRef";
		
		ElsIf ChartsOfCalculationTypes.AllRefsType().ContainsType(ValueType) Then
			Presentation = "ChartOfCalculationTypesRef";
		
		ElsIf Tasks.AllRefsType().ContainsType(ValueType) Then
			Presentation = "TaskRef";
		
		ElsIf ExchangePlans.AllRefsType().ContainsType(ValueType) Then
			Presentation = "ExchangePlanRef";
		
		ElsIf Enums.AllRefsType().ContainsType(ValueType) Then
			Presentation = "EnumRef";
		
		EndIf;
		
		Presentation = ?(Presentation = "", Presentation, Presentation + "." + ObjectName);
		
	Else
		
		Presentation = String(ValueType);
		
	EndIf;

	Result = StrTemplate("Type(""%1"")", Presentation);

	Return Result;

EndFunction

#EndRegion

#EndRegion
