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

Function LoadFromTemplate(Template, TypeDescriptions, ValueCache, ReplacementValues, FillParameters, ValueTable) Export
	
	Table = LoadIntoTableFromTemplate(Template, TypeDescriptions, ValueCache, ReplacementValues, FillParameters);
	
	If ValueTable Then
		Return Table;
	EndIf;
	
	Return YAxCollections.ArrayOfStructuresFromTable(Table);
	
EndFunction

Procedure LoadMovementsFromTemplate(Document, RegisterName, Template, CommonAttributes, TemplateLoadParameters) Export
	
	ObjectDescription = YAxMetadata.DocumentMovementRegisterDescription(Document, RegisterName);
	TypeDescriptions = YAxMetadata.AttributeTypes(ObjectDescription, True);
	
	If TemplateLoadParameters = Undefined Then
		TemplateLoadParameters = YAxTestData.TemplateLoadParameters();
	EndIf;
	
	FillParameters = YAxFactoryInternal.ValueTableFillParameters(TemplateLoadParameters.ObjectCreationParameters);
	Table = LoadIntoTableFromTemplate(Template,
									TypeDescriptions,
									TemplateLoadParameters.ValueCache,
									TemplateLoadParameters.ReplacementValues,
									FillParameters);
	
	WriteRegistrarMovements(Document, Table, ObjectDescription, TemplateLoadParameters.RecordParameters, CommonAttributes);
	
EndProcedure

Procedure LoadFromTemplateIntoTable(TableName, Template, CommonAttributes, TemplateLoadParameters) Export
	
	ObjectDescription = YAxMetadata.MetadataObjectDescription(TableName);
	TypeDescriptions = YAxMetadata.AttributeTypes(ObjectDescription, True);
	
	If TemplateLoadParameters = Undefined Then
		TemplateLoadParameters = YAxTestData.TemplateLoadParameters();
	EndIf;
	
	FillParameters = YAxFactoryInternal.ValueTableFillParameters(TemplateLoadParameters.ObjectCreationParameters);
	Data = LoadIntoTableFromTemplate(Template,
									TypeDescriptions,
									TemplateLoadParameters.ValueCache,
									TemplateLoadParameters.ReplacementValues,
									FillParameters);
	
	If ObjectDescription.TypeDescription.IsRef Then
		CreateReferences(ObjectDescription, CommonAttributes, Data, TemplateLoadParameters.RecordParameters);
	ElsIf ObjectDescription.TypeDescription.Register Then
		CreateRegisterRecords(ObjectDescription, CommonAttributes, Data, TemplateLoadParameters.RecordParameters);
	Else
		Raise "Unsupported infobase table type " + TableName;
	EndIf;
	
EndProcedure

Function ValueTableFromSpreadsheetDocument(SpreadsheetDocument) Export
	
	Return QueryToSpreadsheetDocument(SpreadsheetDocument).Unload();
	
EndFunction

Function CreateRecord(Manager, Data, WriteParams, ReturnObject) Export
	
	WriteParams = WriteParameters(WriteParams);
	
	Object = NewObject(Manager, Data, WriteParams.AdditionalProperties, WriteParams.RefUUID);
	
	RecordKeyValue = WriteObject(Object, WriteParams);
	
	If ReturnObject Then
		Return Object;
	Else
		Return RecordKeyValue;
	EndIf;
	
EndFunction

Procedure WriteRegistrarMovements(Registrar, Data, RegisterMetadata, WriteParams, CommonAttributes = Undefined) Export
	
	Manager = YAxCommon.Manager(RegisterMetadata);
	RecordSet = Manager.CreateRecordSet();
	RegistrarPresentation = String(Registrar);
	// done through Load, because subconto of an accounting register cannot be filled through FillPropertyValues
	FillMovementsThroughLoad = YAxMetadata.IsAccountingRegister(RegisterMetadata);
	
	RegistrarDate = YAxQueries.AttributeValue(Registrar, "Date");
	RecordSet.Filter.Recorder.Set(Registrar);
	
	Container = RecordSet;
	If FillMovementsThroughLoad Then
		Container = New ValueTable();
		For Each Item In RegisterMetadata.Attributes Do
			Container.Columns.Add(Item.Key, Item.Value.Type);
		EndDo;
	EndIf;

	ActiveAttributeName = "Active";
	For Each Row In Data Do
		Record = Container.Add();
		Record[ActiveAttributeName] = True; // set the default value for the FillMovementsThroughLoad mode
		If CommonAttributes <> Undefined Then
			FillPropertyValues(Record, CommonAttributes);
		EndIf;
		FillPropertyValues(Record, Row);
		If Not ValueIsFilled(Record.Period) Then
			Record.Period = RegistrarDate;
		EndIf;
	EndDo;
	
	If FillMovementsThroughLoad Then
		RecordSet.Load(Container);
	EndIf;
	
	If WriteParams.DataExchangeLoading Then
		RecordSet.DataExchange.Load = True;
	EndIf;
	
	Try
		RecordSet.Write();
	Except
		MessageText = StrTemplate("Failed to write movements `%1` for %2", RegisterMetadata.Name, RegistrarPresentation);
		YAxErrorRegistration.AddErrorExplanation(MessageText);
		Raise;
	EndTry;
	
EndProcedure

Function NewObject(Val Manager, Data, AdditionalProperties, RefUUID, MetadataObjectDescription = Undefined) Export
	
	MetadataObjectDescription = YAxMetadata.MetadataObjectDescription(Manager);
	Manager = YAxCommon.Manager(MetadataObjectDescription); // The manager may be a table name or something else
	
	Return NewFilledObject(Manager, MetadataObjectDescription, Data, Undefined, AdditionalProperties, RefUUID);
	
EndFunction

Procedure Delete(Refs, Privileged) Export
	
	If TypeOf(Refs) <> Type("Array") Then
		Refs = YAxCollections.ValueToArray(Refs);
	EndIf;
	
	Errors = New Array;
	
	If Privileged And Not PrivilegedMode() Then
		SetPrivilegedMode(True);
	EndIf;
	
	For Each Ref In Refs Do
		
		DeleteReference(Ref, Errors);
		
	EndDo;
	
	RefreshObjectsNumbering();
	
	If ValueIsFilled(Errors) Then
		Raise StrConcat(Errors, Chars.LF);
	EndIf;
	
EndProcedure

Function FakeInfobaseValue(ValueType, FillAttributes) Export
	
	MetadataObject = Metadata.FindByType(ValueType);
	
	If MetadataObject = Undefined Then
		Return Undefined;
	EndIf;
	
	If Metadata.Enums.Contains(MetadataObject) Then
		
		Return RandomEnumValue(MetadataObject);
		
	EndIf;
	
	MetadataObjectDescription = YAxMetadata.MetadataObjectDescription(MetadataObject);
	Manager = YAxCommon.Manager(MetadataObject);
	
	Object = CreateObject(Manager, MetadataObjectDescription.TypeDescription, FillAttributes);
	
	If ValueIsFilled(FillAttributes) Then
		FillPropertyValues(Object, FillAttributes);
	EndIf;
	
	FillBaseAttributes(Object, MetadataObjectDescription);
	
	Return WriteObject(Object, WriteParameters());
	
EndFunction

Function RandomEnumValue(Enum) Export
	
	Manager = YAxCommon.Manager(Enum);
	
	ValueNumber = YAxTestData.RandomPositiveNumber(Manager.Count());
	Return Manager.Get(ValueNumber - 1);
	
EndFunction

Function RandomPredefinedValue(Manager, Filter) Export
	
	TableName = YAxMetadata.NormalizedTableName(Manager);
	Conditions = YAxUnit.Predicate(Filter)
		.Attribute("Predefined").Equal(True);
	
	QueryDescription = YAxQueriesInternalClientServer.QueryDescription(TableName, Conditions, "Ref");
	
	Data = YAxQueries.QueryResult(QueryDescription);
	
	If Data.Count() = 1 Then
		Value = Data[0].Ref;
	ElsIf Data.Count() > 1 Then
		Idx = YAxUnit.TestData().RandomNumber(0, Data.Count() - 1);
		Value = Data[Idx].Ref;
	Else
		Value = Undefined;
	EndIf;
	
	Return Value;
	
EndFunction

Procedure SetAttributeValues(RefValue, AttrValues, WriteParams) Export
	
	Object = RefValue.GetObject();
	WriteParams = WriteParameters(WriteParams);
	
	For Each Item In AttrValues Do
		Object[Item.Key] = Item.Value;
	EndDo;
	
	WriteObject(Object, WriteParams);
	
EndProcedure

Procedure SetBackgroundLock(Lock, Duration) Export
	
	LockDesc = LockDescription(Lock);
	Parameters = YAxCollections.ValueToArray(LockDesc, Duration);
	
	Job = BackgroundJobs.Execute("YAxTestDataInternalServer.SetLock", Parameters);
	
	If Job.State = BackgroundJobState.Active Then
		//@skip-check empty-except-statement
		Try
			BackgroundJobs.WaitForCompletion(YAxCollections.ValueToArray(Job), 1);
		Except
			// The wait may be interrupted by a timeout, this is normal behaviour.
		EndTry;
		Job = BackgroundJobs.FindByUUID(Job.UUID);
	EndIf;
	
	If Job.State = BackgroundJobState.Failed Then
		Raise Job.ErrorInfo;
	ElsIf Job.State <> BackgroundJobState.Active Then
		Raise "The background job with the lock has completed";
	EndIf;
	
EndProcedure

Procedure SetLock(LockDesc, Duration) Export
	
	DataLock = New DataLock();
	
	For Each ItemDescription In LockDesc Do
		Item = DataLock.Add();
		FillPropertyValues(Item, ItemDescription, "Region, Mode");
		
		For Each FieldDescription In ItemDescription.Fields Do
			Item.SetValue(FieldDescription.Field, FieldDescription.Value);
		EndDo;
	EndDo;
	
	// BSLLS:BeginTransactionBeforeTryCatch-off 
	// BSLLS:PairingBrokenTransaction-off
	// BSLLS:PairingBrokenTransaction-off
	BeginTransaction(DataLockControlMode.Managed);
	// BSLLS:BeginTransactionBeforeTryCatch-on
	// BSLLS:PairingBrokenTransaction-on
	// BSLLS:PairingBrokenTransaction-on
	//@skip-check lock-out-of-try
	DataLock.Lock();
	YAxCommon.Sleep(Duration);
	
EndProcedure

// Find a reference by attribute.
// 
// Parameters:
//  ObjectMetadata - MetadataObject - metadata
//                 - Arbitrary - manager
//                 - see YAxMetadata.MetadataObjectDescription
//                 - String - full name of the metadata or the manager
//                 - Type, TypeDescription - value type
//  AttributeName - String
//  AttributeValue - Arbitrary
// 
// Returns:
//  AnyRef - Reference found by attribute
Function RefByAttribute(ObjectMetadata, AttributeName, AttributeValue) Export
	TableName = MetadataObjectName(ObjectMetadata);
	
	Predicate = YAxUnit.Predicate()
		.Attribute(AttributeName).Equal(AttributeValue);
	
	Return YAxQueries.RefByConditions(TableName, Predicate);
EndFunction

// Random reference.
// 
// Parameters:
//  ObjectMetadata - MetadataObject - metadata
//                 - Arbitrary - manager
//                 - see YAxMetadata.MetadataObjectDescription
//                 - String - full name of the metadata or the manager
//                 - Type, TypeDescription - value type
//  Value - String, Number, UUID - Search value
//  Filters - Array of see YAxFactory.PredicateExpression - Set of conditions, see YAxPredicates.Get
//          - see YAxFactory.PredicateExpression
//          - CommonModule.YAxPredicates - Predicate configuration module, see YAxUnit.Predicate
//          - Structure, Map of Arbitrary - Set of conditions
//          - Undefined - Checks that the table is not empty
// 
// Returns:
//  AnyRef - Random reference
Function Ref(ObjectMetadata, Value, Filters = Undefined) Export
	MetadataObjectDescription = YAxMetadata.MetadataObjectDescription(ObjectMetadata, True);
	
	If YAxMetadata.IsEnum(MetadataObjectDescription) Then
		Return DeserializeEnum(MetadataObjectDescription, Value);
	EndIf;
	
	If TableContainsPredefined(MetadataObjectDescription, Value) Then
		Manager = YAxCommon.Manager(MetadataObjectDescription);
		Return Manager[Value];
	EndIf;
	
	TableName = MetadataObjectName(MetadataObjectDescription);
	SearchAttrs = SearchAttributes(MetadataObjectDescription);
	
	For Each SearchAttribute In SearchAttrs Do
		SearchValue = SearchAttribute.Value.AdjustValue(Value);
		If SearchValue = Undefined Then
			Continue;
		EndIf;
		
		Predicate = YAxUnit.Predicate(Filters)
			.Attribute(SearchAttribute.Key).Equal(SearchValue);
		
		Result = YAxQueries.RefByConditions(TableName, Predicate);
		
		If Result <> Undefined Then
			Return Result;
		EndIf;
	EndDo;
	
	Return Undefined;
	
EndFunction

#EndRegion

#Region Private

Function SelectionFromSpreadsheetDocument(SpreadsheetDocument)
	
	Return QueryToSpreadsheetDocument(SpreadsheetDocument).Select();
	
EndFunction

Function LoadIntoTableFromTemplate(Template, TypeDescriptions, ValueCache, ReplacementValues, FillParameters)
	
	TemplateDataValue = TemplateData(Template);
	TemplateDataType = TypeOf(TemplateDataValue);
	
	If TemplateDataType = Type("SpreadsheetDocument") Then
		Result = LoadDataFromSpreadsheetDocument(TemplateDataValue, TypeDescriptions, ReplacementValues, ValueCache, FillParameters);
	ElsIf TemplateDataType = Type("TextDocument") Or TemplateDataType = Type("String") Then
		Result = LoadDataFromString(TemplateDataValue, TypeDescriptions, ReplacementValues, ValueCache, FillParameters);
	Else
		Raise "The template must be either a spreadsheet document or a text document";
	EndIf;
	
	Return Result;
	
EndFunction

Function LoadDataFromSpreadsheetDocument(TemplateDataValue, TypeDescriptions, ReplacementValues, ValueCache, FillParameters)
	
	TemplateColumns = New Array();
	For Idx = 1 To TemplateDataValue.TableWidth Do
		ColumnName = TemplateDataValue.Area(1, Idx).Text;
		TemplateColumns.Add(ColumnName);
	EndDo;
	
	LoadParams = LoadParameters(TemplateColumns, TypeDescriptions, ReplacementValues, ValueCache, FillParameters);
	
	Selection = SelectionFromSpreadsheetDocument(TemplateDataValue);
	
	While Selection.Next() Do
		
		Row = LoadParams.Table.Add();
		
		For Each ColumnDesc In LoadParams.ColumnDescriptions Do
			
			PresentationValue = Selection[ColumnDesc.Index];
			
			If IsBlankString(PresentationValue) Then
				Continue;
			EndIf;
			
			Value = CellValue(Selection,
							PresentationValue,
							ColumnDesc,
							ReplacementValues,
							ValueCache,
							LoadParams.CreationParameters);
			Row[ColumnDesc.Name] = Value;
			
		EndDo;
		
	EndDo;
	
	Return LoadParams.Table;
	
EndFunction

Function LoadDataFromString(TemplateDataValue, TypeDescriptions, ReplacementValues, ValueCache, FillParameters)
	
	Separator = "|";
	IteratorParams = IteratorParameters(TemplateDataValue);
	
	While NextRow(IteratorParams) Do
		
		Row = TrimAll(IteratorParams.String);
		
		If Not StrStartsWith(Row, Separator) Then
			Continue;
		EndIf;
		
		TemplateColumns = YAxStrings.SplitString(Row, Separator);
		
		NextRow(IteratorParams);
		Break;
		
	EndDo;
	
	LoadParams = LoadParameters(TemplateColumns, TypeDescriptions, ReplacementValues, ValueCache, FillParameters);
	
	While NextRow(IteratorParams) Do
		
		Row = TrimAll(IteratorParams.String);
		
		If IsBlankString(Row) Then
			Continue;
		ElsIf Not StrStartsWith(Row, Separator) Then
			Break;
		EndIf;
		
		DataRow = LoadParams.Table.Add();
		Blocks = YAxStrings.SplitString(Row, Separator);
		
		For Each ColumnDesc In LoadParams.ColumnDescriptions Do
			
			PresentationValue = Blocks[ColumnDesc.Index];
			
			If IsBlankString(PresentationValue) Then
				Continue;
			EndIf;
			
			Value = CellValue(Blocks,
							PresentationValue,
							ColumnDesc,
							ReplacementValues,
							ValueCache,
							LoadParams.CreationParameters);
			DataRow[ColumnDesc.Name] = Value;
			
		EndDo;
		
	EndDo;
	
	Return LoadParams.Table;
	
EndFunction

Function IteratorParameters(Source)
	
	ReadParameters = New Structure;
	
	ReadParameters.Insert("FromTextDocument", False);
	ReadParameters.Insert("FromTextRead", False);
	ReadParameters.Insert("FromSelection", False);
	ReadParameters.Insert("ReachedEnd", False);
	ReadParameters.Insert("String", Undefined);
	
	ValueType = TypeOf(Source);
	
	If ValueType = Type("TextDocument") Then
		ReadParameters.FromTextDocument = True;
		ReadParameters.Insert("TextDocument", Source);
		ReadParameters.Insert("RowCount", Source.LineCount());
		ReadParameters.Insert("RowIndex", 0);
	ElsIf ValueType = Type("String") Then
		ReadParameters.FromTextRead = True;
		Encoding = TextEncoding.UTF8;
		SourceWithoutSpaces = TrimAll(Source);
		Stream = GetBinaryDataFromString(SourceWithoutSpaces, Encoding).OpenStreamForRead();
		Reader = New TextReader(Stream, Encoding);
		ReadParameters.Insert("Reading", Reader);
		ReadParameters.Insert("Stream", Stream);
	ElsIf ValueType = Type("QueryResultSelection") Then
		ReadParameters.FromSelection = True;
		ReadParameters.Insert("Selection", Source);
	Else
		Raise YAxExceptions.IncorrectMethodParameters("LoadFromTemplate", "unsupported source");
	EndIf;
	
	Return ReadParameters;
	
EndFunction

Function NextRow(ReadParameters)
	
	If ReadParameters.ReachedEnd Then
		Raise "Line-by-line reading is already complete. An attempt to read a finished stream was detected";
	EndIf;
	
	If ReadParameters.FromTextDocument Then
		
		YAxCommon.Increment(ReadParameters.RowIndex);
		If ReadParameters.RowIndex > ReadParameters.RowCount Then
			ReadParameters.ReachedEnd = True;
			Return False;
		EndIf;
		ReadParameters.String = ReadParameters.TextDocument.GetLine(ReadParameters.RowIndex);
		
	ElsIf ReadParameters.FromTextRead Then
		
		ReadParameters.String = ReadParameters.Reading.ReadLine();
		
		If ReadParameters.String = Undefined Then
			ReadParameters.Reading.Close();
			ReadParameters.Stream.Close();
			ReadParameters.ReachedEnd = True;
			Return False;
		EndIf;
		
	ElsIf ReadParameters.FromSelection Then
		
		If ReadParameters.Selection.Next() Then
			ReadParameters.String = ReadParameters.Selection;
		Else
			ReadParameters.ReachedEnd = True;
			ReadParameters.String = Undefined;
			Return False;
		EndIf;
		
	Else
		Raise YAxExceptions.IncorrectMethodParameters("LoadFromTemplate", "Invalid/unsupported read parameters");
		
	EndIf;
	
	Return True;
	
EndFunction

Function TemplateData(Template)
	
	ParameterType = TypeOf(Template);
	TemplateDataValue = Undefined;
	
	ParametersContainData = ParameterType = Type("SpreadsheetDocument")
						  Or ParameterType = Type("TextDocument")
						  Or ParameterType = Type("String") And StrStartsWith(Template, "|");
	
	If ParametersContainData Then
		TemplateDataValue = Template;
	ElsIf ParameterType = Type("String") Then
		TemplateDataValue = YAxCommonInternalServerCall.Template(Template);
	Else
		Raise YAxExceptions.UnsupportedMethodParameter("YAxTestDataInternalServer.TemplateData", Template);
	EndIf;
	
	Return TemplateDataValue;
	
EndFunction

Function CellValue(DataRow, PresentationValue, ColumnDesc, ReplacementValues, ValueCache, CreationParameters)
	
	Value = ReplacementValues[PresentationValue];
	
	CacheValue = Value = Undefined
				 And ColumnDesc.IsRef
				 And ColumnDesc.Manager <> Undefined;
	
	If CacheValue Then
		TypesList = ColumnDesc.TypeDescription.Types();
		If TypesList.Count() > 1 Then
			Value = CompositeTypeValueFromCache(ValueCache, TypesList, PresentationValue);
		EndIf;
		If Value = Undefined Then
			If ValueCache[ColumnDesc.ValueTypeKey] = Undefined Then
				ValueCache.Insert(ColumnDesc.ValueTypeKey, New Map());
			Else
				Value = ValueCache[ColumnDesc.ValueTypeKey][PresentationValue];
			EndIf;
		EndIf;
	EndIf;
	
	If Value <> Undefined Then
		Return Value;
	EndIf;
	
	AttrValues = AttributeValues(DataRow, ColumnDesc, ReplacementValues, ValueCache, CreationParameters);
	Value = AdjustColumnValue(ColumnDesc, PresentationValue, AttrValues, CreationParameters);
	
	If CacheValue Then
		ValueCache[ColumnDesc.ValueTypeKey].Insert(PresentationValue, Value);
	EndIf;
	
	Return Value;
	
EndFunction

Procedure PrepareTableFillParameters(ValueCache, ReplacementValues, FillParameters, Columns)
	
	If ReplacementValues = Undefined Then
		ReplacementValues = New Map;
	EndIf;
	
	If Not ValueIsFilled(ValueCache) Then
		ValueCache = New Map;
	EndIf;
	
	For Each Column In Columns Do
		
		If Not Column.IsRef Then
			Continue;
		EndIf;
		
		If ValueCache[Column.ValueTypeKey] = Undefined Then
			ValueCache.Insert(Column.ValueTypeKey, New Map);
		EndIf;
		
	EndDo;
	
EndProcedure

Function CompositeTypeValueFromCache(ValueCache, TypesList, PresentationValue)
	
	Value = Undefined;
	
	For Each ValueType In TypesList Do
		ValueTypeKey = YAxDataTypesInternal.TypeId(ValueType);
		CacheMap = ValueCache[ValueTypeKey];
		If ValueIsFilled(CacheMap) Then
			Value = CacheMap.Get(PresentationValue);
			If Value <> Undefined Then
				Break;
			EndIf;
		EndIf;
	EndDo;
	
	Return Value;
	
EndFunction

Function AttributeValues(TableRow, ColumnDesc, ReplacementValues, ValueCache, Parameters)
	
	AttrValues = New Structure();
	
	For Each NestedColumnDesc In ColumnDesc.AdditionalAttributes Do
		
		NestedPresentationValue = TableRow[NestedColumnDesc.Index];
		If IsBlankString(NestedPresentationValue) Then
			Continue;
		EndIf;
		
		Value = CellValue(TableRow, NestedPresentationValue, NestedColumnDesc, ReplacementValues, ValueCache, Parameters);
		AttrValues.Insert(NestedColumnDesc.Name, Value);
		
	EndDo;
	
	MetadataObjectDescription = ColumnDesc.MetadataObjectDescription;
	
	If MetadataObjectDescription <> Undefined And YAxMetadata.IsCatalog(MetadataObjectDescription) Then
		AttributeName = YAxMetadataInternalServerCall.CatalogMainPresentationField(
			Metadata.Catalogs[MetadataObjectDescription.Name]);
		If Not IsBlankString(AttributeName) Then
			AttrValues.Insert(AttributeName, TableRow[ColumnDesc.Index]);
		EndIf;
	EndIf;
	
	Return AttrValues;
	
EndFunction

Function AdjustColumnValue(ColumnDesc, PresentationValue, AttrValues, WriteParams)
	
	If ColumnDesc.IsEnum Then
		Value = ColumnDesc.Manager[PresentationValue];
	ElsIf ColumnDesc.IsRef Then
		Value = CreateNewRecord(ColumnDesc, AttrValues, WriteParams);
	ElsIf ColumnDesc.IsDate Then
		Value = YAxConversionsInternal.AdjustValueToDate(ColumnDesc.TypeDescription, PresentationValue);
	ElsIf ColumnDesc.IsNumber Then
		Value = YAxConversionsInternal.AdjustValueToNumber(ColumnDesc.TypeDescription, PresentationValue);
	ElsIf ColumnDesc.IsSystemEnum And ValueIsFilled(PresentationValue) Then
		Try
			Value = ColumnDesc.Manager[PresentationValue];
		Except
			Raise StrTemplate("Failed to evaluate the value `%1` of the system enum `%2`",
							PresentationValue,
							ColumnDesc.Manager);
		EndTry;
	Else
		Value = ColumnDesc.TypeDescription.AdjustValue(PresentationValue);
	EndIf;
	
	Return Value;
	
EndFunction

Function CreateNewRecord(ColumnDesc, AttrValues, WriteParams)
	
	Builder = YAxTestData.ObjectBuilder(ColumnDesc.Manager);
	
	If ValueIsFilled(AttrValues) Then
		For Each ValueData In AttrValues Do
			Builder.Set(ValueData.Key, ValueData.Value);
		EndDo;
	EndIf;
	
	If WriteParams.RequiredFieldsStub Then
		Builder.RequiredFieldsStub();
	EndIf;
	
	Return Builder.Write( , WriteParams.RecordParameters.DataExchangeLoading);
	
EndFunction

Function NewTable(ColumnDescriptions)
	
	ValueTable = New ValueTable();
	
	For Each ColumnDesc In ColumnDescriptions Do
		ValueTable.Columns.Add(ColumnDesc.Name, ColumnDesc.TypeDescription);
	EndDo;
	
	Return ValueTable;
	
EndFunction

Function LoadParameters(TemplateColumns, TypeDescriptions, ReplacementValues, ValueCache, FillParameters)
	
	ColumnsInfo = ColumnDescriptions(TemplateColumns, TypeDescriptions);
	PrepareTableFillParameters(ValueCache, ReplacementValues, FillParameters, ColumnsInfo);
	CreationParameters = FillParameters.MetadataObjectCreation;
	
	ValueTable = NewTable(ColumnsInfo);
	
	LoadParams = New Structure;
	
	LoadParams.Insert("ColumnDescriptions", ColumnsInfo);
	LoadParams.Insert("CreationParameters", CreationParameters);
	LoadParams.Insert("Table", ValueTable);
	
	Return LoadParams;
	
EndFunction

#Region ColumnDescriptions

Function ColumnDescriptions(TemplateColumns, TypeDescriptions)
	
	MainColumns = TemplateMainColumns(TemplateColumns);
	
	If TypeOf(TypeDescriptions) = Type("Structure") Then
		TypeDescriptions = YAxCollections.ToMap(TypeDescriptions, "Key", "Value");
	EndIf;
	
	LoadedColumns = New Array();
	
	For Each Item In MainColumns Do
		
		ColumnTypeDescription = TypeDescriptions[Item.Key];
		
		If ColumnTypeDescription = Undefined Then
			Continue;
		EndIf;
		
		MainColumn = Item.Value;
		LoadedColumns.Add(MainColumn);
		
		MainColumn.TypeDescription = ColumnTypeDescription;
		CompleteColumnDescription(MainColumn);
		
		AdditionalColumns = MainColumn.AdditionalAttributes;
		MainColumn.AdditionalAttributes = New Array();
		
		For Each NestedColumn In AdditionalColumns Do
			
			NestedColumn.TypeDescription = NestedColumnTypeDescription(TypeDescriptions, MainColumn, NestedColumn);
			
			If NestedColumn.TypeDescription = Undefined Then
				Continue;
			EndIf;
			
			MainColumn.AdditionalAttributes.Add(NestedColumn);
			CompleteColumnDescription(NestedColumn);
			
		EndDo;
		
		MainColumn.Composite = ValueIsFilled(MainColumn.AdditionalAttributes);
		
	EndDo;
	
	Return LoadedColumns;
	
EndFunction

Function NestedColumnTypeDescription(TypeDescriptions, MainColumn, NestedColumn)
	
	FullName = StrTemplate("%1.%2", MainColumn.Name, NestedColumn.Name);
	TypeDesc = TypeDescriptions[FullName];
	
	If TypeDesc = Undefined Then
		Attributes = MainColumn.MetadataObjectDescription.Attributes;
		
		If Attributes.Property(NestedColumn.Name) Then
			TypeDesc = Attributes[NestedColumn.Name].Type;
		EndIf;
	EndIf;
	
	Return TypeDesc;
	
EndFunction

Function ColumnDescription(Index)
	
	ColumnDesc = New Structure;
	ColumnDesc.Insert("Index", Index);
	ColumnDesc.Insert("Name", "");
	
	ColumnDesc.Insert("TypeDescription", Undefined);
	ColumnDesc.Insert("ValueType", Undefined);
	ColumnDesc.Insert("IsRef", False);
	ColumnDesc.Insert("AdditionalAttributes", New Array());
	ColumnDesc.Insert("Composite", False);
	ColumnDesc.Insert("Manager", Undefined);
	ColumnDesc.Insert("ValueTypeKey", Undefined);
	ColumnDesc.Insert("MetadataObjectDescription", Undefined);
	ColumnDesc.Insert("IsEnum", False);
	ColumnDesc.Insert("IsSystemEnum", False);
	ColumnDesc.Insert("IsNumber", False);
	ColumnDesc.Insert("IsDate", False);
	
	Return ColumnDesc;
	
EndFunction

Function TemplateMainColumns(TemplateColumns)
	
	MainColumns = New Structure();
	
	SecondNestingLevel = 2;
	
	// First, collect the main columns
	For Idx = 0 To TemplateColumns.UBound() Do
		
		ColumnName = TemplateColumns[Idx];
		NameParts = StrSplit(ColumnName, ".");
		
		If IsBlankString(ColumnName) Or NameParts.Count() = SecondNestingLevel Then
			Continue;
		ElsIf NameParts.Count() > SecondNestingLevel Then
			MessageText = StrTemplate("Invalid template column name `%1`, at most 1 nesting level is allowed", ColumnName);
			Raise MessageText;
		Else
			ColumnDesc = ColumnDescription(Idx);
			ColumnDesc.Name = ColumnName;
			
			MainColumns.Insert(ColumnName, ColumnDesc);
		EndIf;
		
	EndDo;
	
	For Idx = 0 To TemplateColumns.UBound() Do
		
		NameParts = StrSplit(TemplateColumns[Idx], ".");
		
		If NameParts.Count() <> SecondNestingLevel Then
			Continue;
		EndIf;
		
		If Not MainColumns.Property(NameParts[0]) Then
			MessageText = StrTemplate("The main column named `%2` was not found in the template for column `%1`", ColumnName, NameParts[0]);
			Raise MessageText;
		EndIf;
		
		MainColumn = MainColumns[NameParts[0]];
		ColumnDesc = ColumnDescription(Idx);
		ColumnDesc.Name = NameParts[1];
		
		MainColumn.AdditionalAttributes.Add(ColumnDesc);
		
	EndDo;
	
	Return MainColumns;
	
EndFunction

Procedure CompleteColumnDescription(ColumnDesc)
	
	ValueType = ColumnDesc.TypeDescription.Types()[0];
	ColumnDesc.ValueType = ValueType;
	
	ColumnDesc.IsRef = YAxDataTypesInternal.IsRefType(ValueType);
	ColumnDesc.IsNumber = ValueType = Type("Number");
	ColumnDesc.IsDate = ValueType = Type("Date");
	ColumnDesc.IsSystemEnum = YAxDataTypesInternal.IsSystemEnum(ValueType);
	
	If ColumnDesc.IsSystemEnum Then
		ColumnDesc.Manager = YAxMethodsInternal.EvaluateSafely(YAxDataTypesInternal.SystemEnumName(ValueType));
	EndIf;
	
	If ColumnDesc.IsRef Then
		ColumnDesc.MetadataObjectDescription = YAxMetadata.MetadataObjectDescription(ValueType);
		ColumnDesc.IsEnum = YAxMetadata.IsEnum(ColumnDesc.MetadataObjectDescription);
		ColumnDesc.Manager = YAxCommon.Manager(ColumnDesc.MetadataObjectDescription);
		ColumnDesc.ValueTypeKey = YAxDataTypesInternal.TypeId(ValueType);
	EndIf;
	
EndProcedure

#EndRegion

Function QueryToSpreadsheetDocument(SpreadsheetDocument)
	
	TotalRows = SpreadsheetDocument.TableHeight;
	TotalColumns = SpreadsheetDocument.TableWidth;
	
	Area = SpreadsheetDocument.Area(1, 1, TotalRows, TotalColumns);
	
	DataSource = New DataSourceDescription(Area);
	ReportBuilder = New ReportBuilder;
	ReportBuilder.DataSource = DataSource;
	ReportBuilder.Execute();
	
	Return ReportBuilder.Result;
	
EndFunction

Function NewFilledObject(Manager,
						MetadataObjectDescription,
						Data,
						CommonAttributes,
						AdditionalProperties,
						RefUUID = Undefined)
	
	IsRegister = YAxMetadata.IsRegister(MetadataObjectDescription);
	
	Object = CreateObject(Manager, MetadataObjectDescription.TypeDescription, Data);
	
	If AdditionalProperties <> Undefined Then
		YAxCollections.AppendStructure(Object.AdditionalProperties, AdditionalProperties);
	EndIf;
	
	If RefUUID <> Undefined And MetadataObjectDescription.TypeDescription.IsRef Then
		RefValue = Manager.GetRef(RefUUID);
		Object.SetNewRef(RefValue);
	EndIf;
	
	If IsRegister Then
		FillRegisterRecordSet(Object, Data);
		Return Object;
	EndIf;
	
	If ValueIsFilled(CommonAttributes) Then
		FillPropertyValues(Object, CommonAttributes);
	EndIf;
	FillPropertyValues(Object, Data);
	
	If MetadataObjectDescription.TypeDescription.TabularSections Then
		
		For Each TabularSectionDescription In MetadataObjectDescription.TabularSections Do
			
			TabularSectionName = TabularSectionDescription.Key;
			TabularSectionData = YAxCommon.VariableProperty(Data, TabularSectionName);
			If TabularSectionData = Undefined Then
				Continue;
			EndIf;
			
			For Each Record In TabularSectionData Do
				Row = Object[TabularSectionName].Add();
				FillPropertyValues(Row, Record);
			EndDo;
			
		EndDo;
		
	EndIf;
	
	FillBaseAttributes(Object, MetadataObjectDescription);
	
	Return Object;
	
EndFunction
Function CreateObject(Manager, TypeDesc, Data)
	
	If TypeDesc.Constructor = "CreateItem" Then
		
		IsFolder = ?(Data = Undefined, False, YAxCommon.VariableProperty(Data, "IsFolder", False));
		If IsFolder Then
			Result = Manager.CreateFolder();
		Else
			Result = Manager.CreateItem();
		EndIf;
		
	ElsIf TypeDesc.Constructor = "CreateDocument" Then
		Result = Manager.CreateDocument();
	ElsIf TypeDesc.Constructor = "CreateAccount" Then
		Result = Manager.CreateAccount();
	ElsIf TypeDesc.Constructor = "CreateCalculationType" Then
		Result = Manager.CreateCalculationType();
	ElsIf TypeDesc.Constructor = "CreateNode" Then
		Result = Manager.CreateNode();
	ElsIf TypeDesc.Constructor = "CreateRecordSet" Then
		Result = Manager.CreateRecordSet();
	ElsIf TypeDesc.Constructor = "CreateRecordManager" Then
		Result = Manager.CreateRecordManager();
	ElsIf TypeDesc.Constructor = "CreateBusinessProcess" Then
		Result = Manager.CreateBusinessProcess();
	ElsIf TypeDesc.Constructor = "CreateTask" Then
		Result = Manager.CreateTask();
	Else
		Raise StrTemplate("Creating infobase records is not supported for %1", TypeDesc.Name);
	EndIf;
	
	Return Result;
	
EndFunction

Function WriteObject(Object, WriteParams)
	
	If WriteParams.DataExchangeLoading Then
		Object.DataExchange.Load = True;
	EndIf;
	
	Try
		
		If WriteParams.WriteMode <> Undefined Then
			Object.Write(WriteParams.WriteMode);
		Else
			Object.Write();
		EndIf;
		
		If WriteParams.DataExchangeLoading Then
			Object.DataExchange.Load = False;
		EndIf;
		
		RecordKeyValue = RecordKey(Object);
		YAxTestDataInternal.AddTestRecord(RecordKeyValue);
		Return RecordKeyValue;
		
	Except
		
		YAxErrorRegistration.AddErrorExplanation(StrTemplate("Failed to write the object `%1` (%2)", Object, TypeOf(Object)));
		Raise;
		
	EndTry;
	
EndFunction

Procedure FillBaseAttributes(Object, MetadataObjectDescription)
	
	CodeAttributeName = "Code";
	DescriptionAttributeName = "Description";
	
	If YAxMetadata.IsDocument(MetadataObjectDescription) Then
		If Not ValueIsFilled(Object.Date) Then
			Object.Date = CurrentSessionDate();
		EndIf;
		If Not ValueIsFilled(Object.Number) Then
			Object.SetNewNumber();
		EndIf;
	EndIf;
	
	SetNewCode = MetadataObjectDescription.TypeDescription.SetNewCode
		And MetadataObjectDescription.Attributes.Property(CodeAttributeName)
		And MetadataObjectDescription.Attributes[CodeAttributeName].Required
		And Not ValueIsFilled(Object.Code);
	
	SetDescription = MetadataObjectDescription.Attributes.Property(DescriptionAttributeName)
		And MetadataObjectDescription.Attributes[DescriptionAttributeName].Required
		And Not ValueIsFilled(Object.Description);
	
	If SetNewCode Then
		Object.SetNewCode();
	EndIf;
	
	If SetDescription Then
		DescriptionAttribute = MetadataObjectDescription.Attributes[DescriptionAttributeName];
		Object.Description = YAxTestData.Fake(DescriptionAttribute.Type);
	EndIf;
	
	EndProcedure

Function RecordKey(Object)
	
	ValueType = TypeOf(Object);
	
	If YAxDataTypesInternal.IsObjectType(ValueType) Then
		
		Return Object.Ref;
		
	ElsIf YAxDataTypesInternal.IsRecordManager(ValueType) Then
		
		Description = YAxMetadata.MetadataObjectDescription(Object);
		
		KeyAttributes = New Structure();
		For Each Attribute In Description.Attributes Do
			If Attribute.Value.IsKey Then
				KeyAttributes.Insert(Attribute.Key, Object[Attribute.Key]);
			EndIf;
		EndDo;
		
		Manager = YAxCommon.Manager(Description);
		Return Manager.CreateRecordKey(KeyAttributes);
		
	ElsIf YAxDataTypesInternal.IsRecordSetType(ValueType) Then
		
		KeyAttributes = New Structure();
		
		For Each FilterItem In Object.Filter Do
			KeyAttributes.Insert(FilterItem.Name, FilterItem.Value);
		EndDo;
		
		Manager = YAxCommon.Manager(Object);
		Return Manager.CreateRecordKey(KeyAttributes);
		
	Else
		
		MessageText = YAxExceptions.UnsupportedMethodParameter("YAxTestDataInternalServer.RecordKey", Object);
		Raise MessageText;
		
	EndIf;
	
EndFunction

Function WriteParameters(IncomingWriteParameters = Undefined)
	
	If IncomingWriteParameters = Undefined Then
		Return YAxCommon.WriteParameters();
	Else
		WriteParams = YAxCommon.WriteParameters();
		FillPropertyValues(WriteParams, IncomingWriteParameters);
		Return WriteParams;
	EndIf;
	
EndFunction

Procedure FillRegisterRecordSet(RecordSet, RecordData)
	
	Record = RecordSet.Add();
	FillPropertyValues(Record, RecordData);
	
	For Each FilterItem In RecordSet.Filter Do
		FilterItem.Set(Record[FilterItem.Name]);
	EndDo;
	
EndProcedure

Procedure DeleteReference(Value, ProcessingErrors)
	
	ValueType = TypeOf(Value);
	
	If Value = Undefined Or YAxDataTypesInternal.IsEnumType(ValueType) Then
		Return;
	EndIf;
	
	Try
		
		If YAxDataTypesInternal.IsObjectType(ValueType) Then
			If Not Value.IsNew() Then
				Value.Read();
				Value.Delete();
			EndIf;
		ElsIf YAxDataTypesInternal.IsRefType(ValueType) Then
			Object = Value.GetObject();
			If Object <> Undefined Then
				Object.Delete();
			EndIf;
		Else
			Manager = YAxCommon.Manager(ValueType);
			Record = Manager.CreateRecordManager();
			FillPropertyValues(Record, Value);
			Record.Read();
			Record.Delete();
		EndIf;
		
	Except
		
		ProcessingErrors.Add(YAxErrorRegistrationInternal.ErrorPresentation("Deleting " + Value, ErrorInfo()));
		
	EndTry;
	
EndProcedure

Function LockDescription(Lock)
	
	Description = New Array();
	
	For Each Item In Lock Do
		Description.Add(LockItemDescription(Item));
	EndDo;
	
	Return Description;
	
EndFunction

Function LockItemDescription(LockItem)
	
	Description = New Structure;
	Description.Insert("Region", LockItem.Region);
	Description.Insert("Mode", LockItem.Mode);
	Description.Insert("Fields", New Array);
	
	For Each Field In LockItem.Fields Do
		FieldDescription = New Structure;
		FieldDescription.Insert("Field", Field.Field);
		FieldDescription.Insert("Value", Field.Value);
	EndDo;
	
	Return Description;
	
EndFunction

Procedure CreateReferences(MetadataObjectDescription, CommonAttributes, Data, WriteParams)
	
	WriteParams = WriteParameters(WriteParams);
	Manager = YAxCommon.Manager(MetadataObjectDescription);
	
	For Each Row In Data Do
		RefUUID = YAxCommon.VariableProperty(Row, "UniqueIdentifier");
		Object = NewFilledObject(Manager,
								MetadataObjectDescription,
								Row,
								CommonAttributes,
								WriteParams.AdditionalProperties,
								RefUUID);
		WriteObject(Object, WriteParams);
	EndDo;
	
EndProcedure

Procedure CreateRegisterRecords(MetadataObjectDescription, CommonAttributes, Data, WriteParams) Export
	
	WriteParams = WriteParameters(WriteParams);
	Manager = YAxCommon.Manager(MetadataObjectDescription);
	
	AddCommonAttributesToData(Data, CommonAttributes);
	RecordSets = New ValueTable();
	RecordSets.Columns.Add("_________RecordSet");
	KeyAttributes = RecordSetKeyAttributes(Data, MetadataObjectDescription, RecordSets);
	
	Selection = New Structure();
	
	For Each DataRow In Data Do
		For Each Attribute In KeyAttributes Do
			Value = RecordSets.Columns[Attribute].ValueType.AdjustValue(DataRow[Attribute]);
			Selection.Insert(Attribute, Value);
		EndDo;
		
		FoundRecordSets = RecordSets.FindRows(Selection);
		If FoundRecordSets.Count() Then
			RecordSet = FoundRecordSets[0]._________RecordSet;
		Else
			RecordSet = CreateObject(Manager, MetadataObjectDescription.TypeDescription, Data);
			If WriteParams.AdditionalProperties <> Undefined Then
				YAxCollections.AppendStructure(RecordSet.AdditionalProperties, WriteParams.AdditionalProperties);
			EndIf;
			For Each Attribute In KeyAttributes Do
				RecordSet.Filter[Attribute].Set(Selection[Attribute]);
			EndDo;
			RecordSetRow = RecordSets.Add();
			FillPropertyValues(RecordSetRow, Selection);
			RecordSetRow._________RecordSet = RecordSet;
		EndIf;
		Record = RecordSet.Add();
		FillPropertyValues(Record, DataRow);
	EndDo;
	
	For Each RecordSetRow In RecordSets Do
		WriteObject(RecordSetRow._________RecordSet, WriteParams);
	EndDo;
	
EndProcedure

Procedure AddCommonAttributesToData(Data, CommonAttributes)
	
	If CommonAttributes <> Undefined Then
		For Each Item In CommonAttributes Do
			Data.Columns.Add(Item.Key);
			Data.FillValues(Item.Value, Item.Key);
		EndDo;
	EndIf;
	
EndProcedure

Function RecordSetKeyAttributes(Data, MetadataObjectDescription, RecordSets)
	
	KeyAttributes = New Array();
	For Each Item In MetadataObjectDescription.Attributes Do
		If Item.Value.IsKey And Data.Columns.Find(Item.Key) <> Undefined Then
			KeyAttributes.Add(Item.Key);
			RecordSets.Columns.Add(Item.Key, Item.Value.Type);
		EndIf;
	EndDo;
	
	Return KeyAttributes;
	
EndFunction

// Get the full name of the metadata object
//
// Parameters:
//  ObjectMetadata - MetadataObject - metadata object
//                 - Type - infobase object type
//                 - String - full name of the metadata object
//                 - see YAxMetadata.MetadataObjectDescription
//                 - Arbitrary - infobase object
//
// Returns:
//  String - Full name of the metadata object
Function MetadataObjectName(ObjectMetadata)
	Description = YAxMetadata.MetadataObjectDescription(ObjectMetadata, True);
	
	Return StrTemplate("%1.%2", Description.TypeDescription.Name, Description.Name);
EndFunction

Function SearchAttributes(MetadataObjectDescription)
	BaseAttributes = BaseSearchAttributes(MetadataObjectDescription);
	
	SearchAttrs = New Structure;
	For Each AttributeName In BaseAttributes Do
		Attribute = Undefined;
		If MetadataObjectDescription.Attributes.Property(AttributeName, Attribute) Then
			SearchAttrs.Insert(AttributeName, Attribute.Type);
		EndIf;
	EndDo;
	
	Return SearchAttrs;
EndFunction

Function BaseSearchAttributes(MetadataObjectDescription)
	ContainsCode = YAxMetadata.IsCatalog(MetadataObjectDescription)
		Or YAxMetadata.IsChartOfCharacteristicTypes(MetadataObjectDescription)
		Or YAxMetadata.IsChartOfAccounts(MetadataObjectDescription)
		Or YAxMetadata.IsChartOfCalculationTypes(MetadataObjectDescription)
		Or YAxMetadata.IsExchangePlan(MetadataObjectDescription);
	If ContainsCode Then
		Attributes = "Code,Description";
	ElsIf YAxMetadata.IsDocument(MetadataObjectDescription)
		Or YAxMetadata.IsBusinessProcess(MetadataObjectDescription)
		Or YAxMetadata.IsTask(MetadataObjectDescription) Then
		Attributes = "Number";
	ElsIf YAxMetadata.IsEnum(MetadataObjectDescription) Then
		Attributes = "Name,Presentation";
	Else
		Attributes = "";
	EndIf;
	
	Return StrSplit(Attributes, ",");
EndFunction

Function DeserializeEnum(MetadataObjectDescription, Identifier)
	
	Manager = YAxCommon.Manager(MetadataObjectDescription);
	
	For Each Value In Manager Do
		
		If StrCompare(String(Value), Identifier) = 0 Then
			Return Value;
		EndIf;
		
	EndDo;
	
	ExpectedType = YAxDataTypesInternal.NewRefType(MetadataObjectDescription);
	Try
		Return XMLValue(ExpectedType, Identifier);
	Except
		Raise StrTemplate("Failed to determine the enum value '%1' (%2)", Identifier, ExpectedType);
	EndTry;
	
	Return Undefined;
	
EndFunction

Function TableContainsPredefined(MetadataObjectDescription, PredefinedName) Export
	
	If Not MetadataObjectDescription.TypeDescription.PredefinedItems Then
		Return False;
	EndIf;
	
	MetadataObject = Metadata[MetadataObjectDescription.TypeDescription.NameCollections][MetadataObjectDescription.Name];
	
	If MetadataObject.GetPredefinedNames().Find(PredefinedName) <> Undefined Then
		Return True;
	EndIf;
	
	Result = False;
	
	For Each ItemName In MetadataObject.GetPredefinedNames() Do
		If StrCompare(ItemName, PredefinedName) = 0 Then
			Result = True;
			Break;
		EndIf;
	EndDo;
	
	Return Result;
	
EndFunction

#EndRegion
