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

#If Server Or ThickClientOrdinaryApplication Or ExternalConnection Then

#Region Internal

// Generates code from object references.
//
// Parameters:
//  ObjectRefs           - Array of CatalogRef
//                       - Array of DocumentRef
//  GenerationParameters - Structure:
//      * CodeType              - String  - options: MainCode, YAxUnitObjectBuilder, YAxUnitMarkdownTable
//      * CodeForUpdateHandlers - Boolean - Used with CodeType = "MainCode": writes objects for update handlers
//
// Returns:
//   TextDocument - code generated for the array of references.
//
Function GenerateCodeByObjectRefs(ObjectRefs, GenerationParameters) Export
	
	Code1CText = New TextDocument;
	
	If GenerationParameters.CodeType = "YAxUnitMarkdownTable" Then
		
		GenerationResult = GenerateMarkdownTableByRefs(ObjectRefs, GenerationParameters);
		
		Return GenerationResult.Code1CText;
		
	Else
		
		For Each RefValue In ObjectRefs Do
			
			MetadataObjectParameters = DataByMetadataObject(RefValue);
			
			If Not ValueIsFilled(MetadataObjectParameters.ObjectKind) Then
				Continue;
			EndIf;
			
			ReadyCodeByRef = GenerateCodeByRef(GenerationParameters, MetadataObjectParameters, RefValue);
			
			Code1CText.AddLine(ReadyCodeByRef.GetText());
			
		EndDo;
		
	EndIf;
	
	Return Code1CText;
	
EndFunction

// Returns object creation code fragments by metadata object kind.
// Keys and values are target configuration literals: the fragments are pasted into the generated code.
//
// Returns:
//   Structure - key is the metadata object kind, value is the object creation code fragment:
//      * Document                  - String - document creation code
//      * Catalog                   - String - catalog item creation code
//      * ChartOfCharacteristicTypes - String - characteristic type creation code
//      * Task                      - String - task creation code
//
Function ObjectCreationStructureParameters() Export
	
	ObjectCreationStructure = New Structure;
	ObjectCreationStructure.Insert("Document", ".CreateDocument();");
	ObjectCreationStructure.Insert("Catalog", ".CreateItem();");
	ObjectCreationStructure.Insert("ChartOfCharacteristicTypes", ".CreateItem();");
	ObjectCreationStructure.Insert("Task", ".CreateItem();");
	
	Return ObjectCreationStructure;
	
EndFunction

#EndRegion

#Region Private

// Appends an attribute description to the array of structures.
//
// Parameters:
//  AttributeArray      - Array of Structure - destination array, each item:
//      * Presentation      - String
//      * Data              - String  - attribute name
//      * AttributeTypes    - String
//      * StandardAttribute - Boolean - True for a standard attribute
//      * Width             - Number  - attribute width
//  Attribute           - StandardAttributeDescription - data source for the filled values
//  IsStandardAttribute - Boolean - flags the attribute as a standard one
//
Procedure AddAttribute(AttributeArray, Attribute, IsStandardAttribute = False)
	
	NewAttribute = New Structure;
	
	NewAttribute.Insert("Presentation", Attribute.Presentation()); // Use ".Presentation()" instead of ".Synonym"
	NewAttribute.Insert("Data", Attribute.Name);
	AttributeWidth = 40;
	NewAttribute.Insert("AttributeTypes", TypesAsString(Attribute.Type, , AttributeWidth));
	NewAttribute.Insert("StandardAttribute", IsStandardAttribute);
	
	ColumnNameLength = StrLen(Attribute.Name);
	ColumnWidth = ?(ColumnNameLength > AttributeWidth, ColumnNameLength, AttributeWidth);
	NewAttribute.Insert("Width", ColumnWidth);
	NewAttribute.Insert("TypeForTypeDescription", TypeAsStringFromTypeDescription(Attribute.Type));
	
	AttributeArray.Add(NewAttribute);
	
EndProcedure

// Appends a tabular section description to the array of structures.
//
// Parameters:
//  TabularSectionsArray - Array of Structure - destination array
//  TabularSection       - TabularSection - metadata description of the tabular section
//
Procedure AddTabularSectionAttributes(TabularSectionsArray, TabularSection)
	
	NewTabularSection = New Structure;
	
	NewTabularSection.Insert("Presentation", TabularSection.Presentation()); // Use ".Presentation()" instead of ".Synonym"
	NewTabularSection.Insert("Data", TabularSection.Name);
	NewTabularSection.Insert("AttributeTypes", "TabularSection");
	NewTabularSection.Insert("Attributes", New Array);
	
	TabularSectionAttributes = TabularSection.Attributes;
	For Each TabularSectionAttribute In TabularSectionAttributes Do
		AddAttribute(NewTabularSection.Attributes, TabularSectionAttribute);
	EndDo;
	
	TabularSectionsArray.Add(NewTabularSection);
	
EndProcedure

// Collects attribute and tabular section descriptions of the metadata object the reference points to.
//
// Parameters:
//  ObjectRef - CatalogRef
//            - DocumentRef
//
// Returns:
//   Structure - metadata object description:
//      * ObjectKind         - String - metadata object kind, empty when the kind is not supported
//      * MetadataObjectName - String
//      * Attributes         - Array of Structure - see AddAttribute
//      * TabularSections    - Array of Structure - see AddTabularSectionAttributes
//      * MetadataObject     - MetadataObject, String - empty until the object is resolved
//
Function DataByMetadataObject(ObjectRef)
	
	ObjectParameters = New Structure;
	ObjectParameters.Insert("ObjectKind", "");
	ObjectParameters.Insert("MetadataObjectName", "");
	ObjectParameters.Insert("Attributes", New Array);
	ObjectParameters.Insert("TabularSections", New Array);
	ObjectParameters.Insert("MetadataObject", "");
	
	MetadataObject = ObjectRef.Metadata();
	
	ObjectParameters.MetadataObject = MetadataObject;
	ObjectParameters.MetadataObjectName = MetadataObject.Name;
	
	// BSLLS:EmptyCodeBlock-off
	If Metadata.Catalogs.Contains(MetadataObject) Then
		ObjectParameters.ObjectKind = "Catalog";
	ElsIf Metadata.Documents.Contains(MetadataObject) Then
		ObjectParameters.ObjectKind = "Document";
	ElsIf Metadata.ChartsOfCharacteristicTypes.Contains(MetadataObject) Then
		ObjectParameters.ObjectKind = "ChartOfCharacteristicTypes";
	Else
		// not processed
	EndIf;
	// BSLLS:EmptyCodeBlock-on
	
	// Standard attributes
	For Each Attribute In MetadataObject.StandardAttributes Do
		
		If Attribute.Name = "PredefinedDataName"
			Or Attribute.Name = "Predefined" Then
			Continue;
		EndIf;
		
		AddAttribute(ObjectParameters.Attributes, Attribute, True);
		
	EndDo;
	
	// Attributes
	For Each Attribute In MetadataObject.Attributes Do
		
		AddAttribute(ObjectParameters.Attributes, Attribute);
		
	EndDo;
	
	// Tabular sections
	For Each TabularSection In MetadataObject.TabularSections Do
		
		AddTabularSectionAttributes(ObjectParameters.TabularSections, TabularSection);
		
	EndDo;
	
	Return ObjectParameters;
	
EndFunction

#Region CodeGenerationByRef

// Generates the code of a single object.
//
// Parameters:
//  GenerationParameters     - Structure - see GenerateCodeByObjectRefs
//  MetadataObjectParameters - Structure - see DataByMetadataObject
//  RefValue                 - AnyRef
//
// Returns:
//   TextDocument - generated code.
//
Function GenerateCodeByRef(GenerationParameters, MetadataObjectParameters, RefValue)
	
	CodeText                     = New TextDocument;
	StandardAttributesText       = New TextDocument;
	AttributesText               = New TextDocument;
	TabularSectionAttributesText = New TextDocument;
	TabularSectionText           = New TextDocument;
	
	Attributes = MetadataObjectParameters.Attributes;
	TabularSections = MetadataObjectParameters.TabularSections;
	
	ObjectKind = MetadataObjectParameters.ObjectKind;
	MetadataObjectName = MetadataObjectParameters.MetadataObjectName;
	
	ObjectPath = ObjectKind + "." + MetadataObjectName;
	
	CodeText.AddLine("");
	CodeText.AddLine(StrTemplate("// - Creating %1", ObjectPath));
	
	// 1. Header code.
	// For the "YAxUnitObjectBuilder" code type a generated line looks like this: creating an item of the
	// catalog "Counterparties" through the YAxUnit.TestData().ObjectBuilder test data builder.
	
	// * Call the universal code filling function.
	FillLine = FillCodeElementByRef("FillHeaderCodeByRef", GenerationParameters, MetadataObjectParameters, RefValue);
	
	CodeText.AddLine(FillLine);
	
	// 2. Attributes
	
	For Each CurrentAttribute In Attributes Do
		
		DoesNotBelongToBaseFillField = CurrentAttribute.Data <> "Description"
			And CurrentAttribute.Data <> "ValueType"
			And CurrentAttribute.Data <> "Parent";
			
		If CurrentAttribute.StandardAttribute
			And DoesNotBelongToBaseFillField
			Then
			Continue;
		EndIf;
		
		If Not ValueIsFilled(RefValue[CurrentAttribute.Data]) Then
			Continue;
		EndIf;
		
		// * Call the universal code filling function.
		AttributeCodeText = FillCodeElementByRef("FillAttributeCodeByRef",
			GenerationParameters, MetadataObjectParameters, RefValue, CurrentAttribute);
		
		If CurrentAttribute.StandardAttribute Then
			StandardAttributesText.AddLine(AttributeCodeText);
		Else
			AttributesText.AddLine(AttributeCodeText);
		EndIf;
		
	EndDo;
	
	If StandardAttributesText.LineCount() > 1 Then
		CodeText.AddLine(TrimR(StandardAttributesText.GetText()));
	EndIf;
	
	CodeText.AddLine(TrimR(AttributesText.GetText()));
	
	// 3. Tabular sections
	For Each CurrentTabularSection In TabularSections Do
		
		If RefValue[CurrentTabularSection.Data].Count() = 0 Then
			Continue;
		EndIf;
		
		TabularSectionAttributesText.Clear();
		
		TabularSectionElements = CurrentTabularSection.Attributes;
		
		// * Call the universal code filling function.
		AttributeCodeText = FillCodeElementByRef("FillTabularSectionHeaderCodeByRef",
			GenerationParameters, MetadataObjectParameters, RefValue, CurrentTabularSection);
		
		TabularSectionAttributesText.AddLine(AttributeCodeText);
		
		RowIndex = 0;
		For Each TabularSectionRow In RefValue[CurrentTabularSection.Data] Do
			
			// * Call the universal code filling function.
			AttributeCodeText = FillCodeElementByRef("FillNewTabularSectionRowHeaderCodeByRef",
				GenerationParameters, MetadataObjectParameters, RefValue, CurrentTabularSection);
			
			TabularSectionAttributesText.AddLine(AttributeCodeText);
			
			RowIndex = RowIndex + 1;
			
			For Each TabularSectionAttribute In TabularSectionElements Do
				
				If Not ValueIsFilled(TabularSectionRow[TabularSectionAttribute.Data]) Then
					Continue;
				EndIf;
				
				TabularSectionAttributeParameters = New Structure;
				TabularSectionAttributeParameters.Insert("TabularSectionRow", TabularSectionRow);
				TabularSectionAttributeParameters.Insert("TabularSectionAttribute", TabularSectionAttribute);
				// * Call the universal code filling function.
				AttributeCodeText = FillCodeElementByRef("FillTabularSectionAttributeCodeByRef",
					GenerationParameters, MetadataObjectParameters, RefValue, CurrentTabularSection, TabularSectionAttributeParameters);
				
				TabularSectionAttributesText.AddLine(AttributeCodeText);
			EndDo;
		EndDo;
		
		TabularSectionText.AddLine(TrimR(TabularSectionAttributesText.GetText()));
		
	EndDo;
	
	If TabularSectionText.LineCount() > 1 Then
		CodeText.AddLine(TrimR(TabularSectionText.GetText()));
	EndIf;
	
	// 4. Resulting actions
	// * Call the universal code filling function.
	FillLine = FillCodeElementByRef("FillFooterCodeByRef", GenerationParameters, MetadataObjectParameters, RefValue);
	
	CodeText.AddLine(FillLine);
	
	Return CodeText;
	
EndFunction

// Universal function that returns a code element built from the attribute values.
//
// Parameters:
//  FunctionNamePrefix                - String - prefix of the called function (example: FillHeaderCodeByRef)
//  GenerationParameters              - Structure - see GenerateCodeByObjectRefs
//  MetadataObjectParameters          - Structure - see DataByMetadataObject
//  RefValue                          - AnyRef
//  CurrentAttribute                  - Structure - see AddAttribute
//                                    - Undefined
//  TabularSectionAttributeParameters - Structure:
//      * TabularSectionRow           - TabularSectionRow
//      * TabularSectionAttribute     - Structure - see AddAttribute
//                                    - Undefined
//
// Returns:
//   String - generated code.
//
Function FillCodeElementByRef(FunctionNamePrefix, GenerationParameters, MetadataObjectParameters, RefValue,
		CurrentAttribute = Undefined, TabularSectionAttributeParameters = Undefined)
	
	MainParameters = New Structure;
	MainParameters.Insert("GenerationParameters", GenerationParameters);
	MainParameters.Insert("MetadataObjectParameters", MetadataObjectParameters);
	MainParameters.Insert("RefValue", RefValue);
	
	// Examples:
	//	* FillHeaderCodeByRef_MainCode()
	//	* FillHeaderCodeByRef_YAxUnitObjectBuilder()
	CodeTemplate = "%1_%2(MainParameters%3%4)";
	ThirdParameter = ?(CurrentAttribute = Undefined, "", ", CurrentAttribute");
	FourthParameter = ?(TabularSectionAttributeParameters = Undefined, "", ", TabularSectionAttributeParameters");
	
	ExpressionToEvaluate = StrTemplate(CodeTemplate, FunctionNamePrefix, GenerationParameters.CodeType, ThirdParameter, FourthParameter);
	
	Result = Eval(ExpressionToEvaluate);
	
	Return Result;
	
EndFunction

#Region FillCodeElementByRefFunctions

////////////////////////////////////////////////////////////////////////////////
// Filling by code type - MainCode

Function FillHeaderCodeByRef_MainCode(MainParameters) Export
	
	MetadataObjectParameters = MainParameters.MetadataObjectParameters;
	RefValue                 = MainParameters.RefValue;
	
	ObjectKind         = MetadataObjectParameters.ObjectKind;
	MetadataObjectName = MetadataObjectParameters.MetadataObjectName;
	
	NewObject = ObjectKind + "Object";
	ObjectTypePath = ObjectKind + "." + MetadataObjectName;
	ObjectCreationStructure = ObjectCreationStructureParameters();
	
	CodeText = New TextDocument;
	
	CodeText.AddLine("");
	CodeText.AddLine(StrTemplate("// - Creating object %1: ""%2""", ObjectTypePath, RefValue));
	
	If ObjectKind = "Document" Then
		
		CodeText.AddLine(NewObject + " = " + ObjectTypePath + ObjectCreationStructure[ObjectKind]);
		
	Else
		
		CreateElementText = ?(RefValue.IsFolder, "CreateFolder()", "CreateItem()");
		DescriptionText = ValueAsText(RefValue, "Description");
		ObjectCreationText = StrTemplate("Description = %1;
										|FoundItem = Catalogs.ObjectMetadataName.FindByDescription(Description, True);
										|If Not ValueIsFilled(FoundItem) Then
										|	CatalogObject = Catalogs.ObjectMetadataName.%2;
										|Else
										|	CatalogObject = FoundItem.GetObject();
										|EndIf;", DescriptionText, CreateElementText);
		
		ObjectCreationText = StrReplace(ObjectCreationText, "Catalogs.ObjectMetadataName", ObjectTypePath);
		ObjectCreationText = StrReplace(ObjectCreationText, "CatalogObject", NewObject);
		CodeText.AddLine(ObjectCreationText);
		
	EndIf;
	
	CodeText.AddLine("");
	
	// Document date
	If ObjectKind = "Document" Then
		
		AttributeCodeText = "" + NewObject + ".Date";
		
		AttributeCodeText = AttributeCodeText + " = CurrentDate();";
		CodeText.AddLine(AttributeCodeText);
		
	EndIf;
	
	Return CodeText.GetText();
	
EndFunction

Function FillAttributeCodeByRef_MainCode(MainParameters, CurrentAttribute) Export
	
	MetadataObjectParameters = MainParameters.MetadataObjectParameters;
	RefValue                 = MainParameters.RefValue;
	
	ObjectKind = MetadataObjectParameters.ObjectKind;
	NewObject  = ObjectKind + "Object";
	
	LeftVariable = "" + NewObject + "." + CurrentAttribute.Data;
	FillLine = LeftVariable + " = " + ValueAsText(RefValue, CurrentAttribute.Data) + ";";
	
	Return FillLine;
	
EndFunction

Function FillTabularSectionHeaderCodeByRef_MainCode(MainParameters, CurrentTabularSection) Export
	
	MetadataObjectParameters = MainParameters.MetadataObjectParameters;
	
	ObjectKind = MetadataObjectParameters.ObjectKind;
	NewObject  = ObjectKind + "Object";
	
	FillLine = "	//#" + CurrentTabularSection.Data;
	
	NewLine = StrTemplate("	%1.%2.Clear();", NewObject, CurrentTabularSection.Data);
	AppendStringWithLineBreak(FillLine, NewLine);
	
	Return FillLine;
	
EndFunction

Function FillNewTabularSectionRowHeaderCodeByRef_MainCode(MainParameters, CurrentTabularSection) Export
	
	MetadataObjectParameters = MainParameters.MetadataObjectParameters;
	
	ObjectKind = MetadataObjectParameters.ObjectKind;
	NewObject  = ObjectKind + "Object";
	
	FillLine = StrTemplate("	NewRow = %1.%2.Add();", NewObject, CurrentTabularSection.Data);
	
	Return FillLine;
	
EndFunction

Function FillTabularSectionAttributeCodeByRef_MainCode(MainParameters, CurrentTabularSection, TabularSectionAttributeParameters) Export
	
	TabularSectionRow = TabularSectionAttributeParameters.TabularSectionRow;
	TabularSectionAttribute = TabularSectionAttributeParameters.TabularSectionAttribute;
	
	LeftVariable = "	NewRow." + TabularSectionAttribute.Data;
	
	FillLine = LeftVariable + " = " + ValueAsText(TabularSectionRow, TabularSectionAttribute.Data) + ";";
	
	Return FillLine;
	
EndFunction

Function FillFooterCodeByRef_MainCode(MainParameters) Export
	
	GenerationParameters     = MainParameters.GenerationParameters;
	MetadataObjectParameters = MainParameters.MetadataObjectParameters;
	
	ObjectKind = MetadataObjectParameters.ObjectKind;
	NewObject  = ObjectKind + "Object";
	
	If GenerationParameters.CodeForUpdateHandlers Then
		FillLine = StrTemplate("// Disabling all business logic on write. Disabling the object registration mechanism.
										|DataUpdate.WriteData(%1);", NewObject);
		
	ElsIf ObjectKind = "Document" Then
		FillLine = NewObject + ".Write(DocumentWriteMode.Posting);";
	Else
		FillLine = NewObject + ".Write();";
	EndIf;
	
	Return FillLine;
	
EndFunction

////////////////////////////////////////////////////////////////////////////////
// Filling by code type - YAxUnitObjectBuilder

Function FillHeaderCodeByRef_YAxUnitObjectBuilder(MainParameters) Export
	
	MetadataObjectParameters = MainParameters.MetadataObjectParameters;
	
	ObjectKind         = MetadataObjectParameters.ObjectKind;
	MetadataObjectName = MetadataObjectParameters.MetadataObjectName;
	ObjectPresentation = IdentifierForFormulas(MetadataObjectParameters.MetadataObject.ObjectPresentation);
	
	FillTemplate = "%1Ref = YAxUnit.TestData().ObjectBuilder(""%2.%3"")";
	FillLine = StrTemplate(FillTemplate, ObjectPresentation, ObjectKind, MetadataObjectName);
	
	NewLine = "	.FakeRequiredFields() // Fill the required fields automatically";
	AppendStringWithLineBreak(FillLine, NewLine);
	
	// Document date
	If ObjectKind = "Document" Then
		
		NewLine = "	.Set(""Date"", CurrentSessionDate())";
		AppendStringWithLineBreak(FillLine, NewLine);
		
	Else
		
		NewLine = "	.Set(""Description"", ""Test value"")";
		
	EndIf;
	
	Return FillLine;
	
EndFunction

Function FillAttributeCodeByRef_YAxUnitObjectBuilder(MainParameters, CurrentAttribute) Export
	
	RefValue = MainParameters.RefValue;
	
	FillTemplate = "	.Set(""%1"", %2) %3";
	AdditionalComment = "";
	ValueText = ValueAsText(RefValue, CurrentAttribute.Data, , AdditionalComment);
	FillLine = StrTemplate(FillTemplate, CurrentAttribute.Data, ValueText, AdditionalComment);
	
	Return FillLine;
	
EndFunction

Function FillTabularSectionHeaderCodeByRef_YAxUnitObjectBuilder(MainParameters, CurrentTabularSection) Export
	
	FillLine = StrTemplate("		.TabularSection(""%1"")", CurrentTabularSection.Data);
	
	Return FillLine;
	
EndFunction

Function FillNewTabularSectionRowHeaderCodeByRef_YAxUnitObjectBuilder(MainParameters, CurrentTabularSection) Export
	
	FillLine = "			.AddRow()";
	
	Return FillLine;
	
EndFunction

Function FillTabularSectionAttributeCodeByRef_YAxUnitObjectBuilder(MainParameters,
																	CurrentTabularSection,
																	TabularSectionAttributeParameters) Export
	
	TabularSectionRow = TabularSectionAttributeParameters.TabularSectionRow;
	TabularSectionAttribute = TabularSectionAttributeParameters.TabularSectionAttribute;
	
	FillTemplate = "				.Set(""%1"", %2) %3";
	AdditionalComment = "";
	ValueText = ValueAsText(TabularSectionRow, TabularSectionAttribute.Data, , AdditionalComment);
	
	FillLine = StrTemplate(FillTemplate, TabularSectionAttribute.Data, ValueText, AdditionalComment);
	
	Return FillLine;
	
EndFunction

Function FillFooterCodeByRef_YAxUnitObjectBuilder(MainParameters) Export
	
	MetadataObjectParameters = MainParameters.MetadataObjectParameters;
	
	ObjectKind = MetadataObjectParameters.ObjectKind;
	
	If ObjectKind = "Document" Then
		FillLine = "	.Post() // Post the document and return the reference";
	Else
		FillLine = "	.Write()";
	EndIf;
	AppendStringWithLineBreak(FillLine, "	;");
	
	Return FillLine;
	
EndFunction

////////////////////////////////////////////////////////////////////////////////
// Filling by code type - YAxUnitMarkdownTable

Function GenerateMarkdownTableByRefs(ObjectRefs, GenerationParameters) Export
	
	Result = New Structure;
	Result.Insert("Code1CText", New TextDocument);
	Result.Insert("MarkdownTablesText", "");
	
	// Group references by type.
	DataGroupsByType = New Map;
	
	For Each CurrentRef In ObjectRefs Do
		
		RefValueType = TypeOf(CurrentRef);
		DataParameters = DataGroupsByType.Get(RefValueType);
		
		If DataParameters = Undefined Then
			
			MetadataObjectParameters = DataByMetadataObject(CurrentRef);
			If Not ValueIsFilled(MetadataObjectParameters.ObjectKind) Then
				Continue;
			EndIf;
			
			DataParameters = New Structure;
			DataParameters.Insert("RefsArray", New Array);
			DataParameters.Insert("MetadataObjectParameters", MetadataObjectParameters);
			
			DataGroupsByType.Insert(TypeOf(CurrentRef), DataParameters);
			
		EndIf;
		
		DataParameters.RefsArray.Add(CurrentRef);
		
	EndDo;
	
	// Build a Markdown code block for each reference type.
	ResultLines = New Array;
	MarkdownTableLines = New Array;
	
	For Each CurrentValue In DataGroupsByType Do
		
		Attributes = CurrentValue.Value.MetadataObjectParameters.Attributes;
		MetadataObjectName = CurrentValue.Value.MetadataObjectParameters.MetadataObjectName;
		
		ResultLines.Add(StrTemplate("// - Table from %1", MetadataObjectName));
		
		ResultLines.Add("MarkdownTable = NStr(""en = '''");
		
		FillMarkdownColumnNames(Attributes, ResultLines);
		FillMarkdownHeaderSeparator(Attributes, ResultLines);
		
		MarkdownTableLines.Add(StrTemplate("#Region Region%1", MetadataObjectName));
		MarkdownTableLines.Add("");
		NoStringFraming = False;
		FillMarkdownColumnNames(Attributes, MarkdownTableLines, NoStringFraming);
		FillMarkdownHeaderSeparator(Attributes, MarkdownTableLines, NoStringFraming);
		
		For Each CurrentRef In CurrentValue.Value.RefsArray Do
			
			FillMarkdownColumnValues(Attributes, CurrentRef, ResultLines);
			
			FillMarkdownColumnValues(Attributes, CurrentRef, MarkdownTableLines, NoStringFraming);
			
		EndDo;
		
		ResultLines.Add("|'"");");
		ResultLines.Add("");
		MarkdownTableLines.Add("");
		MarkdownTableLines.Add("#EndRegion");
		MarkdownTableLines.Add("");
		
		// Type descriptions.
		ResultLines.Add("TypeDescriptions = New Map;");
		
		For Each CurrentAttribute In Attributes Do
			
			FillLine = StrTemplate("TypeDescriptions.Insert(""%1"", New TypeDescription(""%2""));",
				CurrentAttribute.Data, CurrentAttribute.TypeForTypeDescription);
			ResultLines.Add(FillLine);
			
		EndDo;
		
		ResultLines.Add("");
		
		FillLine = StrTemplate("// Building a value table from Markdown for further processing.
			|Data%1 = YAxUnit.TestData().LoadFromTemplate(TrimAll(MarkdownTable), TypeDescriptions);", MetadataObjectName);
		
		ResultLines.Add(FillLine);
		
		ResultLines.Add("");
		
	EndDo;
	
	// Build the resulting string
	ResultString = StrConcat(ResultLines, Chars.LF);
	MarkdownTableResultString = StrConcat(MarkdownTableLines, Chars.LF);
	
	Result.Code1CText.SetText(ResultString);
	Result.MarkdownTablesText = MarkdownTableResultString;
	
	Return Result;
	
EndFunction

Procedure FillMarkdownColumnNames(ColumnArray, Result, FrameString = True)
	
	CurrentLine = "|";
	
	For Each Column In ColumnArray Do
		
		CurrentLine = CurrentLine
			+ " "
			+ PadString(Column.Data, Column.Width)
			+ " |";
		
	EndDo;
	
	// Wrap into code.
	If FrameString Then
		CurrentLine = StrTemplate("|%1", CurrentLine);
	EndIf;
	
	Result.Add(CurrentLine);
	
EndProcedure

Procedure FillMarkdownHeaderSeparator(ColumnArray, Result, FrameString = True)
	
	CurrentLine = "|";
	
	For Each Column In ColumnArray Do
		
		CurrentLine = CurrentLine
			+ PadString("", Column.Width + 2, "-")
			+ "|";
		
	EndDo;
	
	// Wrap into code.
	If FrameString Then
		CurrentLine = StrTemplate("|%1", CurrentLine);
	EndIf;
	
	Result.Add(CurrentLine);
	
EndProcedure

Procedure FillMarkdownColumnValues(ColumnArray, CurrentRef, Result, FrameString = True)
	
	CurrentLine = "|";
	
	For Each Column In ColumnArray Do
		
		CurrentValue = CurrentRef[Column.Data];
		ValueForOutput = "";
		
		If CurrentValue <> Undefined
			And YAxDataTypesInternal.IsRefType(TypeOf(CurrentValue)) Then
			
			If YAxMetadata.IsDocument(CurrentValue) Then
				ValueForOutput = CurrentValue.Number;
			ElsIf YAxMetadata.IsCatalog(CurrentValue) Then
				ValueForOutput = CurrentValue.Description;
			Else
				ValueForOutput = CurrentValue;
			EndIf;
			
		Else
			
			ValueForOutput = CurrentValue;
			
		EndIf;
		
		ValueForOutput = EscapeString(ValueForOutput);
		
		CurrentLine = CurrentLine
			+ " "
			+ PadString(ValueForOutput, Column.Width)
			+ " |";
		
	EndDo;
	
	// Wrap into code.
	If FrameString Then
		CurrentLine = StrTemplate("|%1", CurrentLine);
	EndIf;
	
	Result.Add(CurrentLine);
	
EndProcedure

Function PadString(SourceString, ExpectedLength, Character = " ")
	
	StringLength = StrLen(SourceString);
	PaddingString = "";
	
	For Counter = 1 To (ExpectedLength - StringLength) Do
		PaddingString = PaddingString + Character;
	EndDo;
	
	Return "" + SourceString + PaddingString;
	
EndFunction

#EndRegion

#EndRegion

Function ValueAsText(RefValue, AttributeName, TabularSectionName = Undefined, AdditionalComment = "")
	Try
		
		AdditionalComment = "";
		
		If TabularSectionName = Undefined Then
			Value = RefValue[AttributeName];
		Else
			Value = RefValue[TabularSectionName][AttributeName];
		EndIf;
		
		Return DataProcessors.YAxCodeGenerator.ValueToString(Value, AdditionalComment);
		
	Except
		
		Return ErrorDescription();
		
	EndTry;
EndFunction

Function TypesAsString(ValueType, OutputAllTypes = False, AttributeLength = 40)
	
	If TypeOf(ValueType) = Type("TypeDescription") Then
		
		ResultText = New TextDocument;
		
		Types = ValueType.Types();
		Index = 0;
		While OutputAllTypes And Index < Types.Count()
			Or Not OutputAllTypes And Index = 0
		Do
			CurrentType = Types[Index];
			Index = Index + 1;
			
			If CurrentType = Type("String") Then
				ResultText.AddLine("String (" + ValueType.StringQualifiers.Length
					+ ?(ValueType.StringQualifiers.AllowedLength = AllowedLength.Variable, "*", "!") + ")");
				AttributeLength = ValueType.StringQualifiers.Length;
			ElsIf CurrentType = Type("Number") Then
				ResultText.AddLine("Number (" + ValueType.NumberQualifiers.Precision + "." + ValueType.NumberQualifiers.Scale + ")");
				AttributeLength = ValueType.NumberQualifiers.Precision + ValueType.NumberQualifiers.Scale;
			ElsIf CurrentType = Type("Date") Then
				ResultText.AddLine("Date (" + ValueType.DateQualifiers.DateFractions + ")");
				AttributeLength = 25;
			Else
				ResultText.AddLine(TypeAsString(CurrentType));
				
				If CurrentType = Type("Boolean") Then
					AttributeLength = 7;
				EndIf;
				
			EndIf;
			
		EndDo;
		
		ResultText = ResultText.GetText();
		Return Left(ResultText, StrLen(ResultText) - 1);
	Else
		
		Return TypeAsString(ValueType);
	EndIf;
	
EndFunction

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

// Returns the type name as it is written in the target configuration code.
// The result is pasted into the generated code, so the type names keep the target language variant.
//
Function TypeAsStringFromTypeDescription(ValueType)
	
	Result = Undefined;
	
	For Each CurrentType In ValueType.Types() Do
		
		TypeMetadata = Metadata.FindByType(CurrentType);
		
		If CurrentType = Type("Boolean") Then
			Result = "Boolean";
		ElsIf CurrentType = Type("String") Then
			Result = "String";
		ElsIf CurrentType = Type("Number") Then
			Result = "Number";
		ElsIf CurrentType = Type("Date") Then
			Result = "Date";
		ElsIf Catalogs.AllRefsType().ContainsType(CurrentType) Then
			Result = "CatalogRef." + TypeMetadata.Name;
		ElsIf Enums.AllRefsType().ContainsType(CurrentType) Then
			Result = "EnumRef." + TypeMetadata.Name;
		ElsIf Documents.AllRefsType().ContainsType(CurrentType) Then
			Result = "DocumentRef." + TypeMetadata.Name;
		Else
			Result = String(CurrentType);
		EndIf;
		
	EndDo;
	
	Return Result;
	
EndFunction

Function EscapeString(Value)
	
	EscapedDescription = "" + Value;
	EscapedDescription = StrReplace(EscapedDescription, Chars.LF, Chars.LF + "|");
	EscapedDescription = StrReplace(EscapedDescription, "'", "''");
	EscapedDescription = StrReplace(EscapedDescription, """", """"""); // Replace one quote with two
	
	Return EscapedDescription;
	
EndFunction

Procedure AppendStringWithLineBreak(MainString, AppendedString)
	
	MainString = MainString + Chars.LF + AppendedString;
	
EndProcedure

// Computes an identifier from a string according to the variable naming rules.
//
// Parameters:
//  PresentationString - String - name to build the identifier from
//  Exceptions         - String - characters that must not be removed from the presentation string (comma separated). For example: (,)
//
// Returns:
//   String - identifier matching the identifier naming rules.
//
Function IdentifierForFormulas(PresentationString, Exceptions = "")
	
	SpecialCharactersList = SpecialCharacters();
	
	// Remove the special characters listed in the exceptions.
	ExceptionList = StrSplit(Exceptions, ",", True);
	For Each CurrentException In ExceptionList Do
		SpecialCharactersList = StrReplace(SpecialCharactersList, CurrentException, "");
	EndDo;
	
	Identifier = "";
	WasSpecialCharacter = False;
	
	For CharacterNumber = 1 To StrLen(PresentationString) Do
		
		Character = Mid(PresentationString, CharacterNumber, 1);
		
		If StrFind(SpecialCharactersList, Character) <> 0 Then
			WasSpecialCharacter = True;
			If Character = "_" Then
				Identifier = Identifier + Character;
			EndIf;
		ElsIf WasSpecialCharacter
			Or CharacterNumber = 1 Then
			WasSpecialCharacter = False;
			Identifier = Identifier + Upper(Character);
		Else
			Identifier = Identifier + Character;
		EndIf;
		
	EndDo;
	
	Return Identifier;
	
EndFunction

Function SpecialCharacters()
	Ranges = New Array;
	Ranges.Add(New Structure("MinValue, MaxValue", 0, 32));
	Ranges.Add(New Structure("MinValue, MaxValue", 127, 191));
	
	SpecialCharactersList = " .,+,-,/,*,?,=,<,>,(,)%!@#$%&*""№:;{}[]?()\|/`~'^_";
	For Each CurrentRange In Ranges Do
		For CharacterCode = CurrentRange.MinValue To CurrentRange.MaxValue Do
			SpecialCharactersList = SpecialCharactersList + Char(CharacterCode);
		EndDo;
	EndDo;
	Return SpecialCharactersList;
EndFunction

#EndRegion

#Else

Raise "Object call on the client is not allowed.";

#EndIf
