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

// Returns the required structure field. If the field is missing, returns the default value
// 
// Parameters:
//  SourceStructure - Structure - The source structure
//  FieldName - String - The structure field name
//  DefaultValue - Arbitrary - The value returned if the structure has no such field
// 
// Returns:
//  Arbitrary - The value of the required structure field
Function StructureValue(SourceStructure, FieldName, DefaultValue = Undefined) Export
	
	If Not ValueIsFilled(SourceStructure) Or IsBlankString(FieldName) Then
		Return DefaultValue;
	EndIf;
	
	FieldValue = Undefined;
	
	If SourceStructure.Property(FieldName, FieldValue) Then
		Return FieldValue;
	EndIf;
	
	Return DefaultValue;
	
EndFunction

// Returns the required map value by key. If the key is missing, returns the default value
// 
// Parameters:
//  SourceMap - Map of Arbitrary - The source map
//  Key - Arbitrary - The lookup key
//  DefaultValue - Arbitrary - The value returned if the map has no such key
// 
// Returns:
//  Arbitrary - The map key value
Function MapValue(SourceMap, Key, DefaultValue = Undefined) Export
	
	If Not ValueIsFilled(SourceMap) Or IsBlankString(Key) Then
		Return DefaultValue;
	EndIf;
	
	Value = SourceMap.Get(Key);

	If Value = Undefined Then
		Return DefaultValue;
	EndIf;
	
	Return Value;
	
EndFunction

// Adds the source data to the receiver, values are replaced when the keys match
// 
// Parameters:
//  Receiver - Structure
//  Source - Map of Arbitrary
//           - Structure
Procedure AppendStructure(Receiver, Source) Export
	
	For Each Item In Source Do
		Receiver.Insert(Item.Key, Item.Value);
	EndDo;
	
EndProcedure

// Adds all the source elements to the receiver
// 
// Parameters:
//  Receiver - Array of Arbitrary
//  Source - Array of Arbitrary
Procedure AppendArray(Receiver, Source) Export
	
	For Each Item In Source Do
		Receiver.Add(Item);
	EndDo;
	
EndProcedure

// Creates a new array by merging the input ones.
// 
// Parameters:
//  Collection1 - Array of Arbitrary
//  Collection2 - Array of Arbitrary
//  Collection3 - Array of Arbitrary
//  Collection4 - Array of Arbitrary
// 
// Returns:
//  Array of Arbitrary - The merge result
//
// Example:
// Array1 = New Array;
// Array1.Add("Element1");
// Array1.Add("Element2");
// 
// Array2 = New Array;
// Array2.Add("Element3");
// 
// Array3 = New Array;
// Array3.Add("Element4");
// Array3.Add("Element5");
// 
// Result = YAxCollections.MergeArrays(Array1, Array2, Array3);
// // The result will contain the elements: "Element1", "Element2", "Element3", "Element4", "Element5"
//
Function MergeArrays(Collection1, Collection2, Collection3 = Undefined, Collection4 = Undefined) Export
	
	Collections = New Array;
	If ValueIsFilled(Collection1) Then
		Collections.Add(Collection1);
	EndIf;
	
	If ValueIsFilled(Collection2) Then
		Collections.Add(Collection2);
	EndIf;
	
	If ValueIsFilled(Collection3) Then
		Collections.Add(Collection3);
	EndIf;
	
	If ValueIsFilled(Collection4) Then
		Collections.Add(Collection4);
	EndIf;
	
	If Not ValueIsFilled(Collections) Then
		Return New Array;
	EndIf;
	
	Size = 0;
	For Each Collection In Collections Do
		Size = Size + Collection.Count();
	EndDo;
	
	Result = New Array(Size);
	Position = 0;
	
	For Each Collection In Collections Do
		Size = Size + Collection.Count();
		
		For Ind = 0 To Collection.UBound() Do
			Result[Position] = Collection[Ind];
			Position = Position + 1;
		EndDo;
	EndDo;
	
	Return Result;
	
EndFunction

// Creates a copy of the specified object instance.
// Note:
// The function cannot be used for object types (CatalogObject, DocumentObject, etc.).
//
// Parameters:
//  Source - Arbitrary - the object to copy.
// 
// Returns:
//  Arbitrary - a copy of the object passed in the Source parameter.
//
// Example:
// SourceStructure = New Structure;
// SourceStructure.Insert("Key1", "Value1");
// SourceStructure.Insert("Key2", New Array);
// SourceStructure.Key2.Add("Element1");
// 
// StructureCopy = YAxCollections.CopyRecursive(SourceStructure);
// // StructureCopy will contain a complete copy of the source structure,
// // including the nested array
//
Function CopyRecursive(Source) Export
	
	Var Receiver;
	
	CopyByAssignment = False;
	
	SourceType = TypeOf(Source);
	
	If YAxDataTypesInternal.IsStructure(SourceType) Then
		Receiver = CopyStructure(Source, True);
	ElsIf YAxDataTypesInternal.IsMap(SourceType) Then
		Receiver = CopyMap(Source, True);
	ElsIf YAxDataTypesInternal.IsArray(SourceType) Then
		Receiver = CopyArray(Source, True);
	ElsIf SourceType = Type("ValueList") Then
		Receiver = CopyValueList(Source, True);
	Else
		
		CopyByAssignment = True;
#If Server Or ThickClientOrdinaryApplication Or ExternalConnection Then
		
		If SourceType = Type("ValueTable") Or SourceType = Type("ValueTree") Then
			
			CopyByAssignment = False;
			Receiver = Source.Copy();
			
		EndIf;
#EndIf
		
	EndIf;
	
	If CopyByAssignment Then
		Receiver = Source;
	EndIf;
	
	Return Receiver;
	
EndFunction

// Creates a structure copy
//
// Parameters:
//  Source - Structure, FixedStructure - the structure to copy
//  Recursively - Boolean - Create a "deep" copy, copying nested elements
// Returns:
//  Structure - a copy of the source structure.
Function CopyStructure(Source, Recursively = True) Export
	
	Result = New Structure;
	
	For Each KeyAndValue In Source Do
		Result.Insert(KeyAndValue.Key, ?(Recursively, CopyRecursive(KeyAndValue.Value), KeyAndValue.Value));
	EndDo;
	
	Return Result;
	
EndFunction

// Creates a map copy
//
// Parameters:
//  Source - Map of Arbitrary
//         - FixedMap of Arbitrary
//  Recursively - Boolean - Create a "deep" copy, copying nested elements
// 
// Returns:
//  Map of Arbitrary - a copy of the source map.
//
Function CopyMap(Source, Recursively = True) Export
	
	Result = New Map;
	
	For Each KeyAndValue In Source Do
		
		If Recursively Then
			NewKey = CopyRecursive(KeyAndValue.Key);
			NewValue = CopyRecursive(KeyAndValue.Value);
			Result.Insert(NewKey, NewValue);
		Else
			Result.Insert(KeyAndValue.Key, KeyAndValue.Value);
		EndIf;
		
	EndDo;
	
	Return Result;
	
EndFunction

// Creates an array copy
//
// Parameters:
//  Source - Array of Arbitrary
//         - FixedArray of Arbitrary
//  Recursively - Boolean - Create a "deep" copy, copying nested elements
// 
// Returns:
//  Array of Arbitrary - a copy of the source array.
Function CopyArray(Source, Recursively = True) Export
	
	If Not ValueIsFilled(Source) Then
		Return New Array;
	EndIf;
	
	Size = Source.Count();
	Result = New Array(Size);
	
	For Ind = 0 To Size - 1 Do
		Result[Ind] = ?(Recursively, CopyRecursive(Source[Ind]), Source[Ind]);
	EndDo;
	
	Return Result;
	
EndFunction

// Creates a value list copy
//
// Parameters:
//  Source - ValueList of Arbitrary
//  Recursively - Boolean - Create a "deep" copy, copying nested elements
// 
// Returns:
//  ValueList of Arbitrary
//
Function CopyValueList(Source, Recursively = True) Export
	
	Result = New ValueList;
	
	For Each ListItem In Source Do
		
		Value = ?(Recursively, CopyRecursive(ListItem.Value), ListItem.Value);
		Result.Add(Value, ListItem.Presentation, ListItem.Check, ListItem.Picture);
		
	EndDo;
	
	Return Result;
	
EndFunction

// Unloads the values of a "column" of the collection of elements.
// 
// Parameters:
//  Collection - Arbitrary - An iterable collection
//  AttributeName - String - The name of the collection elements attribute
// 
// Returns:
//  Array of Arbitrary
Function UnloadValues(Collection, AttributeName) Export
	
	Result = New Array();
	
	For Each CollectionItem In Collection Do
		Result.Add(CollectionItem[AttributeName]);
	EndDo;
	
	Return Result;
	
EndFunction

// Computes the collection containing the common elements of two arrays.
// 
// Parameters:
//  Collection1 - Array of Arbitrary
//  Collection2 - Array of Arbitrary
// 
// Returns:
//  Array of Arbitrary - The array intersection
Function ArrayIntersection(Collection1, Collection2) Export
	
	Result = New Array;
	
	For Each Item In Collection1 Do
		
		If Collection2.Find(Item) <> Undefined Then
			Result.Add(Item);
		EndIf;
		
	EndDo;
	
	Return Result;
	
EndFunction

// Creates an array with the passed values
// 
// Parameters:
//  Value1 - Arbitrary
//  Value2 - Arbitrary
//  Value3 - Arbitrary
//  Value4 - Arbitrary
//  Value5 - Arbitrary
//  Value6 - Arbitrary
//  Value7 - Arbitrary
//  Value8 - Arbitrary
//  Value9 - Arbitrary 
//  Value10 - Arbitrary
// 
// Returns:
//  Array of Arbitrary - An array of the passed values
//@skip-check method-too-many-params
// BSLLS:NumberOfOptionalParams-off
// BSLLS:NumberOfParams-off
// BSLLS:DuplicateStringLiteral-off
Function ValueToArray(Value1,
						 Value2 = "_!%*",
						 Value3 = "_!%*",
						 Value4 = "_!%*",
						 Value5 = "_!%*",
						 Value6 = "_!%*",
						 Value7 = "_!%*",
						 Value8 = "_!%*",
						 Value9 = "_!%*",
						 Value10 = "_!%*") Export
	
	Return YAxCommonInternal.ValueInArrayOrDefault(Undefined,
														 Value1,
														 Value2,
														 Value3,
														 Value4,
														 Value5,
														 Value6,
														 Value7,
														 Value8,
														 Value9,
														 Value10);
	
EndFunction
// BSLLS:DuplicateStringLiteral-onsud
// BSLLS:NumberOfOptionalParams-on
// BSLLS:NumberOfParams-on

// Returns a map of the passed collection elements, the values of the specified collection element field act as keys.
// 
// Parameters:
// 	Collection - Arbitrary - a value for which an iterator is defined and whose element fields can be accessed using square brackets.
// 	KeyFieldName - String - the name of the collection element field that will be the map key.
// 	ValueFieldName - String - if specified, the result values will be the values of the corresponding collection element fields rather than the elements themselves.
// Returns:
// 	Map of Arbitrary - the resulting map.
Function ToMap(Collection, KeyFieldName, ValueFieldName = Undefined) Export
	
	Result = New Map();
	
	For Each CollectionItem In Collection Do
		
		Value = ?(ValueFieldName = Undefined, CollectionItem, CollectionItem[ValueFieldName]);
		
		Result.Insert(CollectionItem[KeyFieldName], Value);
		
	EndDo;
	
	Return Result;
	
EndFunction

// Returns a structure of the passed collection elements, the values of the specified collection element field act as keys.
// 
// Parameters:
// 	Collection - Arbitrary - a value for which an iterator is defined and whose element fields can be accessed using square brackets.
// 	KeyFieldName - String - the name of the collection element field that will be the map key.
// 	ValueFieldName - String - if specified, the result values will be the values of the corresponding collection element fields rather than the elements themselves.
// Returns:
// 	Structure of Arbitrary - the resulting structure.
Function ToStructure(Collection, KeyFieldName, ValueFieldName = Undefined) Export
	
	Result = New Structure();
	
	For Each CollectionItem In Collection Do
		
		Value = ?(ValueFieldName = Undefined, CollectionItem, CollectionItem[ValueFieldName]);
		
		Result.Insert(CollectionItem[KeyFieldName], Value);
		
	EndDo;
	
	Return Result;
	
EndFunction

// Builds a text representation of an array.
// Example of the result - "[1, 2, 3]"
// 
// Parameters:
//  Data - Array of String
// 
// Returns:
//  String
Function ArrayPresentation(Data) Export
	
	Return StrTemplate("[%1]", StrConcat(Data, ", "));
	
EndFunction

// Creates a structure from an array.
// The array elements will be the keys, and the `StructureValue` parameter will be the value of each structure element
// 
// Parameters:
//  Values - Array of String
//  StructureValue - Arbitrary
// 
// Returns:
//  Structure
Function ArrayToStructure(Values, StructureValue = Undefined) Export
	
	Result = New Structure();
	
	If Not ValueIsFilled(Values) Then
		Return Result;
	EndIf;
	
	For Each Value In Values Do
		Result.Insert(Value, StructureValue);
	EndDo;
	
	Return Result;
	
EndFunction

// Returns an array with the reversed order of elements
// 
// Parameters:
//  Values - Array of Arbitrary
// 
// Returns:
//  Array of Arbitrary - The reversed array
Function ReverseOrder(Values) Export
	
	If Not ValueIsFilled(Values) Then
		Return New Array;
	EndIf;
	
	UBound = Values.UBound();
	Result = New Array(Values.Count());
	
	For Ind = 0 To UBound Do
		Result[Ind] = Values[UBound - Ind];
	EndDo;
	
	Return Result;
	
EndFunction

#If Server Or ThickClientOrdinaryApplication Then
// Converts a table to an array of structures
// 
// Parameters:
//  Table - ValueTable
// 
// Returns:
//  Array of Structure - An array of structures from the table
Function ArrayOfStructuresFromTable(Table) Export
	
	If Table.Count() = 0 Then
		Return New Array();
	EndIf;
	
	Attributes = StrConcat(UnloadValues(Table.Columns, "Name"), ",");
	Result = New Array(Table.Count());
	
	For Ind = 0 To Table.Count() - 1 Do
		Record = New Structure(Attributes);
		FillPropertyValues(Record, Table[Ind]);
		Result[Ind] = Record;
	EndDo;
	
	Return Result;
	
EndFunction

// Converts an array of structures to a value table
// 
// Parameters:
//  ArrayOfStructures - Array of Structure
// 
// Returns:
//  ValueTable
Function ArrayOfStructuresToTable(ArrayOfStructures) Export
	
	Result = New ValueTable();
	
	For Each Item In ArrayOfStructures Do
		
		NewRow = Result.Add();
		
		For Each Field In Item Do
			
			If Result.Columns.Find(Field.Key) = Undefined Then
				Result.Columns.Add(Field.Key);
			EndIf;
			
			NewRow[Field.Key] = Field.Value;
			
		EndDo;
		
	EndDo;
	
	Return Result;
	
EndFunction

// Converts a value table to a string
//	Parameters:
//		ValueTable - ValueTable
//	Returns:
//		String		
Function TablePresentation(ValueTable) Export
	
	PresentationTable = PresentationTable(ValueTable);
	SetColumnWidths(PresentationTable);
	
	PresentationRows = New Array;
	
	AppendColumnNames(PresentationRows, PresentationTable);
	AppendHeaderSeparator(PresentationRows, PresentationTable);
		
	For Each TableRow In PresentationTable Do
		AppendColumnValues(PresentationRows, TableRow);
	EndDo;
	
	Return StrConcat(PresentationRows, Chars.LF);
	 	
EndFunction
#EndIf

// Converts a value table row to a structure.
// The structure properties and their values match the columns of the passed row.
//
// Parameters:
//  ValueTableRow - ValueTableRow
//
// Returns:
//  Structure - the converted value table row.
//
Function ValueTableRowToStructure(ValueTableRow) Export
	
	Structure = New Structure;
	For Each Column In ValueTableRow.Owner().Columns Do
		Structure.Insert(Column.Name, ValueTableRow[Column.Name]);
	EndDo;
	
	Return Structure;
	
EndFunction

#EndRegion

#Region Private

#If Server Or ThickClientOrdinaryApplication Then
Function PresentationTable(ValueTable)
	
	ColumnNames = New Array;
	PresentationTable = New ValueTable;
	StringType = New TypeDescription("String");
	
	For Each Column In ValueTable.Columns Do
		PresentationTable.Columns.Add(Column.Name, StringType);
		ColumnNames.Add(Column.Name);
	EndDo;
	
	For Each TableRow In ValueTable Do
		
		NewRow = PresentationTable.Add();
		
		For Each ColumnName In ColumnNames Do
			NewRow[ColumnName]	= ValuePresentation(TableRow[ColumnName]);
		EndDo;
		
	EndDo;
	
	Return PresentationTable;
	
EndFunction
		
Function ValuePresentation(Value)

	ValueType = TypeOf(Value);
	If YAxDataTypesInternal.IsRefType(ValueType) And ValueIsFilled(Value) Then
		ValuePresentation = StrTemplate("%1 (%2)", TrimAll(Value), XMLString(Value));
	ElsIf ValueType = Type("Number") Then
		ValuePresentation = Format(Value, "ЧРД=.; ЧН=0;");
	ElsIf YAxDataTypesInternal.IsSystemEnum(ValueType) And ValueIsFilled(Value) Then
		Manager = YAxMethodsInternal.EvaluateSafely(YAxDataTypesInternal.SystemEnumName(ValueType));
		Try
			ValuePresentation = TrimAll(Manager[Value]);
		Except
			ValuePresentation = TrimAll(Value);
		EndTry;
	Else
		ValuePresentation = TrimAll(Value);
	EndIf;
		
	Return ValuePresentation;
	
EndFunction
		
Procedure SetColumnWidths(ValueTable)
	
	For Each Column In ValueTable.Columns Do
		
		ColumnWidth = StrLen(Column.Name);
		
		For Each TableRow In ValueTable Do
			Value = TableRow[Column.Name];
			ColumnWidth = Max(ColumnWidth, StrLen(Value));
		EndDo;
		
		Column.Width = ColumnWidth;
		
	EndDo;
	
EndProcedure

Procedure AppendColumnNames(PresentationRows, DataTable)
	
	CurrentRow = "|";

	For Each Column In DataTable.Columns Do
		ColumnName = PadString(Column.Name, Column.Width);
		CurrentRow = StrTemplate("%1 %2 |", CurrentRow, ColumnName);
	EndDo;

	PresentationRows.Add(CurrentRow);

EndProcedure

Procedure AppendHeaderSeparator(PresentationRows, DataTable)
	
	CurrentRow = "|";

	For Each Column In DataTable.Columns Do
		Separators = PadString("", Column.Width + 2, "-", False);
		CurrentRow = StrTemplate("%1%2|", CurrentRow, Separators);
	EndDo;

	PresentationRows.Add(CurrentRow);

EndProcedure

Procedure AppendColumnValues(PresentationRows, TableRow)
	
	CurrentRow = "|";

	For Each Column In TableRow.Owner().Columns Do
		ColumnValue = PadString(TableRow[Column.Name], Column.Width);
		CurrentRow = StrTemplate("%1 %2 |", CurrentRow, ColumnValue);
	EndDo;

	PresentationRows.Add(CurrentRow);

EndProcedure

#EndIf

Function PadString(SourceString, ExpectedLength, Character = " ", CenterAlign = True)
	
	Result = New Array;
	
	StringLength = StrLen(SourceString);
	StringPadding = "";
		
	If CenterAlign Then
		
		LeftIndent = Int((ExpectedLength - StringLength) / 2);
		RightIndent = (ExpectedLength - StringLength - LeftIndent);
		For Counter = 1 To LeftIndent Do
			Result.Add(Character);
		EndDo;
		For Counter = 1 To RightIndent Do
			StringPadding = StringPadding + Character;
		EndDo;
		Result.Add(SourceString);
		Result.Add(StringPadding);
			
	Else
				
		For Counter = 1 To (ExpectedLength - StringLength) Do
			StringPadding = StringPadding + Character;
		EndDo;
		
		Result.Add(SourceString);
		Result.Add(StringPadding);
		
	EndIf;
	
	Return StrConcat(Result);
	
EndFunction

#EndRegion
