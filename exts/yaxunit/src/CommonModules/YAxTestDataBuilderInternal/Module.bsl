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

Procedure Set(Context, AttributeName, Value) Export
	
	CheckContextInitialization(Context);
	
	AttributeDescription(Context, AttributeName); // Check that the attribute exists
	
	Record = CurrentRecord(Context);
	Record.Insert(AttributeName, Value);
	
EndProcedure

Procedure SetAttributes(Context, AttributeValues) Export
	
	CheckContextInitialization(Context);
	RecordAttributes = Attributes(Context);
	Record = CurrentRecord(Context);
	
	IsStructure = YAxDataTypesInternal.IsKeyValue(AttributeValues);
	If Not IsStructure Then
		Keys = YAxCollections.UnloadValues(RecordAttributes, "Key");
		EmptyValue = New UUID();
		ValuesStructure = YAxCollections.ArrayToStructure(Keys, EmptyValue);
		FillPropertyValues(ValuesStructure, AttributeValues);
	Else
		ValuesStructure = AttributeValues;
	EndIf;
	
	For Each AttributeValue In ValuesStructure Do
		
		If RecordAttributes.Property(AttributeValue.Key) And (IsStructure Or AttributeValue.Value <> EmptyValue) Then
			Record.Insert(AttributeValue.Key, AttributeValue.Value);
		EndIf;
		
	EndDo;
	
EndProcedure

Procedure Fake(Context, AttributeName, FillAttributes, Val TypeLimit) Export
	
	CheckContextInitialization(Context);
	
	YAxChecksInternal.CheckParameterType(TypeLimit, "Type, TypeDescription, String", "Fake", "YAxTestDataBuilder", True);
	
	Record = CurrentRecord(Context);
	AttributeDesc = AttributeDescription(Context, AttributeName);
	
	If TypeLimit <> Undefined Then
		FullAttributeName = YAxStrings.AppendString(Context.CurrentTabularSection, AttributeName, ".");
		ValueType = IntersectTypes(AttributeDesc.Type, TypeLimit, FullAttributeName);
	Else
		ValueType = AttributeDesc.Type;
	EndIf;
	
	Value = YAxTestDataInternal.Fake(ValueType, FillAttributes);
	Record.Insert(AttributeName, Value);
	
EndProcedure

Procedure FakeRequiredFields(Context) Export
	
	CheckContextInitialization(Context);
	
	Attrs = Attributes(Context);
	Record = CurrentRecord(Context);
	
	AttributeDescriptions = New Structure;
	For Each Item In Attrs Do
		Attribute = Item.Value;
		If Attribute.Required And Not Record.Property(Attribute.Name) Then
			AttributeDescriptions.Insert(Attribute.Name, Attribute.Type);
		EndIf;
	EndDo;
	
	FakeRecordAttributes(Record, AttributeDescriptions);
	
EndProcedure

Procedure FakeAttributes(Context, AttributeNames, OnlyEmpty, Exclude = False) Export
	
	CheckContextInitialization(Context);
	
	Record = CurrentRecord(Context);
	AttributeDescriptions = New Structure;
	
	AttributeNamesSet = AttributeNamesArray(AttributeNames);
	CheckMissingAttributes(Context, AttributeNamesSet);
	
	AllAttributes = Attributes(Context);
	For Each Attribute In AllAttributes Do
		AttributeInList = AttributeNamesSet.Find(Attribute.Key) <> Undefined;
		
		If AttributeInList = Exclude Then
			Continue;
		EndIf;
		
		If OnlyEmpty Then
			AttributeValue = YAxCollections.StructureValue(Record, Attribute.Key);
			If ValueIsFilled(AttributeValue) Then
				Continue;
			EndIf;
		EndIf;
		
		AttributeDescriptions.Insert(Attribute.Key, Attribute.Value.Type);
	EndDo;
	
	FakeRecordAttributes(Record, AttributeDescriptions);
	
EndProcedure

Procedure TabularSection(Context, TabularSectionName) Export
	
	CheckContextInitialization(Context);
	
	Context.CurrentTabularSection = TabularSectionName;
	
	If TabularSectionName <> Undefined Then
		Context.Data.Insert(TabularSectionName, New Array());
	EndIf;
	
EndProcedure

Procedure AddRecordSetRow(Context, AttributeValues) Export
	
	YAxChecksInternal.CheckParameterType(AttributeValues,
										Type("Structure"),
										"YAxTestDataBuilderInternal.AddRecordSetRow",
										"AttributeValues",
										True);
	CheckContextInitialization(Context);
	
	Context.Data.Add(New Structure);
	
	If AttributeValues <> Undefined Then
		SetAttributes(Context, AttributeValues);
	EndIf;
	
EndProcedure

Procedure AddRow(Context, AttributeValues) Export
	
	CheckContextInitialization(Context);
	
	Record = New Structure();
	TabularSectionData(Context).Add(Record);
	
	If AttributeValues <> Undefined Then
		SetAttributes(Context, AttributeValues);
	EndIf;
	
EndProcedure

Procedure SetAdditionalProperty(Context, PropertyName, Value = Undefined) Export
	
	CheckContextInitialization(Context);
	
	Context.AdditionalProperties.Insert(PropertyName, Value);
	
EndProcedure

Procedure SetNewObjectRef(Context, Value) Export
	
	CheckContextInitialization(Context);
	
	If TypeOf(Value) = Type("UUID") Then
		RefUUID = Value;
	ElsIf YAxStrings.IsUuidString(Value) Then
		RefUUID = New UUID(Value);
	Else
		Raise "Invalid value type for the new object reference";
	EndIf;
	
	Context.RefUuid = RefUUID;
	
EndProcedure

Function NewObject(Context) Export
	
	CheckContextInitialization(Context);
	
	Return YAxTestDataInternal.NewObject(Context.Manager,
										Context.Data,
										Context.AdditionalProperties,
										Context.RefUuid);
	
EndFunction

Function TabularSectionRowData(Context) Export
	
	CheckContextInitialization(Context);
	
	If IsBlankString(Context.CurrentTabularSection) Then
		Return Undefined;
	EndIf;
	
	TabularData = TabularSectionData(Context);
	
	If ValueIsFilled(TabularData) Then
		Return TabularData[TabularData.UBound()];
	Else
		Raise "You must add a tabular section row first";
	EndIf;
	
EndFunction

Function CollectionRowData(Context) Export
	
	CheckContextInitialization(Context);
	
	If ValueIsFilled(Context.Data) Then
		Return Context.Data[Context.Data.UBound()];
	Else
		Raise "You must add a row first";
	EndIf;
	
EndFunction

Function ObjectData(Context) Export
	
	CheckContextInitialization(Context);
	
	Return Context.Data;
	
EndFunction

#Region Write

Function Write(Context, ReturnObject = False, DataExchangeLoad = Undefined) Export
	
	CheckContextInitialization(Context);
	
	WriteParams = YAxCommon.WriteParameters();
	WriteParams.AdditionalProperties = Context.AdditionalProperties;
	WriteParams.RefUUID = Context.RefUuid;
	If DataExchangeLoad <> Undefined Then
		WriteParams.DataExchangeLoading = DataExchangeLoad;
	EndIf;
	
	Ref = YAxTestDataInternal.CreateRecord(Context.Manager, Context.Data, WriteParams, ReturnObject);
	
	Return Ref;
	
EndFunction

Function Post(Context, ReturnObject = False) Export
	
	CheckContextInitialization(Context);
	
	WriteParams = YAxCommon.WriteParameters();
	WriteParams.AdditionalProperties = Context.AdditionalProperties;
	WriteParams.RefUUID = Context.RefUuid;
	WriteParams.WriteMode = DocumentWriteMode.Posting;
	WriteParams.DataExchangeLoading = False;
	
	Ref = YAxTestDataInternal.CreateRecord(Context.Manager, Context.Data, WriteParams, ReturnObject);
	
	Return Ref;
	
EndFunction

Procedure WriteDocumentMovements(Context, DataExchangeLoad) Export
	
	CheckContextInitialization(Context);
	
	If YAxDataTypesInternal.IsRefType(TypeOf(Context.Document)) Then
		DocumentRef = Context.Document;
	ElsIf ValueIsFilled(Context.Document.Ref) Then
		DocumentRef = Context.Document.Ref;
	Else
		Raise "The document is not written";
	EndIf;
	
	If Not ValueIsFilled(DocumentRef) Then
		Raise "The reference to the document owning the movements is not set";
	EndIf;
	
	WriteParams = YAxCommon.WriteParameters();
	WriteParams.AdditionalProperties = Context.AdditionalProperties;
	If DataExchangeLoad <> Undefined Then
		WriteParams.DataExchangeLoading = DataExchangeLoad;
	EndIf;
	
	YAxTestDataInternal.WriteRegistrarMovements(DocumentRef, Context.Data, Context.Metadata, WriteParams);
	
EndProcedure

#EndRegion

#Region BuilderInitialization

// Initializes the test data builder
// 
// Parameters:
//  Manager - String - Manager name. Examples: Catalogs.Products, Documents.GoodsReceipt
// 
// Returns:
//  DataProcessorObject.YAxTestDataBuilder
Function Initialize(Manager) Export
	
#If Server Or ThickClientOrdinaryApplication Then
	Builder = DataProcessors.YAxTestDataBuilder.Create();
#Else
	//@skip-check use-non-recommended-method
	Builder = GetForm("DataProcessor.YAxTestDataBuilder.Form.ClientConstructor"); // BSLLS:GetFormMethod-off
#EndIf
	
	//@skip-check unknown-method-property
	Builder.Initialize(Manager);
	
	Return Builder;
	
EndFunction

Function InitializeMovementsBuilder(Document, RegisterName) Export
	
	YAxChecksInternal.CheckParameterType(RegisterName,
										"String",
										"YAxUnit.TestData().MovementsBuilder",
										"RegisterName");
	
	If Not YAxMetadata.IsDocument(Document) Or YAxDataTypesInternal.IsManager(TypeOf(Document)) Then
		ErrorText = StrTemplate("Invalid type of the `Document` parameter of the `YAxUnit.TestData().MovementsBuilder` method.
								|Expected a document (reference or object), got `%1` (%2)",
								TypeOf(Document),
								Document);
		Raise ErrorText;
	EndIf;
	
#If Server Or ThickClientOrdinaryApplication Then
	Builder = DataProcessors.YAxMovementBuilder.Create();
#Else
	//@skip-check use-non-recommended-method
	Builder = GetForm("DataProcessor.YAxMovementBuilder.Form.ClientConstructor"); // BSLLS:GetFormMethod-off
#EndIf
	
	//@skip-check unknown-method-property
	Builder.Initialize(Document, RegisterName);
	
	Return Builder;
	
EndFunction

#EndRegion

#EndRegion

#Region Private

#Region ContextBuilders

// New builder context.
// 
// Parameters:
//  Manager - Arbitrary
// 
// Returns:
//  Structure - New builder context:
//  * Manager - Arbitrary
//  * Data - Structure
//  * Metadata - see YAxMetadata.MetadataObjectDescriptionStructure
//  * CurrentTabularSection - String
//  * AdditionalProperties - Structure
//  * RefUuid - UUID
//							  		- Undefined
Function NewBuilderContext(Manager) Export
	
	Context = New Structure();
	Context.Insert("Manager", Manager);
	Context.Insert("Data", New Structure());
	Context.Insert("Metadata", YAxMetadata.MetadataObjectDescription(Manager));
	Context.Insert("CurrentTabularSection", "");
	Context.Insert("AdditionalProperties", New Structure());
	Context.Insert("RefUuid", Undefined);
	
	//@skip-check constructor-function-return-section
	Return Context;
	
EndFunction

Function NewMovementsBuilderContext(Document, RegisterName) Export
	
	RegisterDescription = YAxMetadata.DocumentMovementRegisterDescription(Document, RegisterName);
	
	If RegisterDescription = Undefined Then
		Raise StrTemplate("Document %1 does not make movements for the register ""%2""", Document, RegisterName);
	EndIf;
	
	Context = New Structure();
	Context.Insert("Document", Document);
	Context.Insert("Data", New Array());
	Context.Insert("Metadata", RegisterDescription);
	Context.Insert("AdditionalProperties", New Structure());
	
	//@skip-check constructor-function-return-section
	Return Context;
	
EndFunction

#EndRegion

Function TabularSectionData(Context)
	
	Return Context.Data[Context.CurrentTabularSection];
	
EndFunction

Function IntersectTypes(Val TypeDesc, Val TypeLimit, AttributeName)
	
	LimitType = TypeOf(TypeLimit);
	
	If LimitType = Type("String") Then
		TypeLimit = New TypeDescription(TypeLimit);
		LimitType = Type("TypeDescription");
	EndIf;
	
	If LimitType = Type("Type") And TypeDesc.ContainsType(TypeLimit) And TypeLimit <> Type("Undefined") Then
		Result = YAxCollections.ValueToArray(TypeLimit);
	ElsIf LimitType = Type("TypeDescription") Then
		Result = YAxCollections.ArrayIntersection(TypeDesc.Types(), TypeLimit.Types());
	Else
		Result = Undefined;
	EndIf;
	
	If Not ValueIsFilled(Result) Then
		
		MessageText = StrTemplate("Fix the type restriction for attribute `%1` (`%2`), it is not part of the attribute type set (`%3`)",
								AttributeName,
								TypeLimit,
								TypeDesc);
		Raise MessageText;
		
	EndIf;
	
	Return New TypeDescription(Result,
								TypeDesc.NumberQualifiers,
								TypeDesc.StringQualifiers,
								TypeDesc.DateQualifiers,
								TypeDesc.BinaryDataQualifiers);
	
EndFunction

Function Attributes(Context)
	
	If IsTabularSectionFocused(Context) Then
		Return Context.Metadata.TabularSections[Context.CurrentTabularSection];
	Else
		Return Context.Metadata.Attributes;
	EndIf;
	
EndFunction

Function AttributeDescription(Context, AttributeName)
	
	Attrs = Attributes(Context);
	
	If Not Attrs.Property(AttributeName) Then
		MainTableName = YAxMetadata.NormalizedTableName(Context.Metadata);
		If IsTabularSectionFocused(Context) Then
			Explanation = StrTemplate("Tabular section `%1.%2` does not contain attribute `%3`", MainTableName, Context.CurrentTabularSection, AttributeName);
		Else
			Explanation = StrTemplate("`%1` does not contain attribute `%2`", MainTableName, AttributeName);
		EndIf;
		
		Raise Explanation;
	EndIf;
	
	Return Attrs[AttributeName];
	
EndFunction

Function CurrentRecord(Context)
	
	If IsTabularSectionFocused(Context) Then
		Return TabularSectionRowData(Context);
	ElsIf IsCollectionBuilder(Context) Then
		Return CollectionRowData(Context);
	Else
		Return Context.Data;
	EndIf;
	
EndFunction

Procedure FakeRecordAttributes(Record, AttributeDescriptions)
	
	AttributeValues = YAxTestDataInternal.FakeValues(AttributeDescriptions);
	YAxCollections.AppendStructure(Record, AttributeValues);
	
EndProcedure

Function IsTabularSectionFocused(Context)
	
	Return Context.Property("CurrentTabularSection") And ValueIsFilled(Context.CurrentTabularSection);
	
EndFunction

Function IsCollectionBuilder(Context)
	
	Return YAxDataTypesInternal.IsArray(TypeOf(Context.Data));
	
EndFunction

Procedure CheckContextInitialization(Context)
	
	If Context = Undefined Then
		Raise "Context is not initialized. Call the appropriate builder method from `YAxUnit.TestData()` before use.";
	EndIf;
	
EndProcedure

Function AttributeNamesArray(AttributeNames)
	If TypeOf(AttributeNames) = Type("String") Then
		AttributeNamesCollection = YAxStrings.SplitString(AttributeNames, ",");
	Else
		AttributeNamesCollection = AttributeNames;
	EndIf;
	
	Return AttributeNamesCollection;
EndFunction

Procedure CheckMissingAttributes(Context, AttributeNamesSet)
	MissingAttributes = New Array;
	AllAttributes = Attributes(Context);
	
	For Each AttributeName In AttributeNamesSet Do
		If Not AllAttributes.Property(AttributeName) Then
			MissingAttributes.Add(AttributeName);
		EndIf;
	EndDo;
	
	If MissingAttributes.Count() > 0 Then
		MainTableName = YAxMetadata.NormalizedTableName(Context.Metadata);
		If IsTabularSectionFocused(Context) Then
			ErrorTemplate = "Tabular section `%1.%2` does not contain attributes: `%3`";
			ErrorText = StrTemplate(ErrorTemplate,
				MainTableName,
				Context.CurrentTabularSection,
				StrConcat(MissingAttributes, "`, `"));
		Else
			ErrorTemplate = "`%1` does not contain attributes: `%2`";
			ErrorText = StrTemplate(ErrorTemplate,
				MainTableName,
				StrConcat(MissingAttributes, "`, `"));
		EndIf;
		Raise ErrorText;
	EndIf;
	
EndProcedure

#EndRegion
