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

Procedure ExecutableScenarios() Export
	
	YAxTests
		.AddTest("AppendStructure")
		.AddTest("StructureValue")
		.AddTest("MapValue")
		.AddTest("AppendArray")
		.AddTest("CopyRecursive")
		.AddTest("CopyStructure")
		.AddTest("CopyMap")
		.AddTest("CopyArray")
		.AddTest("CopyValueList")
		.AddTest("UnloadValues")
		.AddTest("ArrayIntersection")
		.AddTest("ValueToArray")
		.AddTest("ToMap")
		.AddTest("ToStructure")
		.AddTest("ArrayPresentation")
		.AddTest("MergeArrays")
		.AddTest("ValueToArray_Performance1")
		.AddTest("ValueToArray_Performance2")
		.AddTest("ValueToArray_Performance3")
		.AddTest("ArrayOfStructuresFromTable")
		.AddTest("ArrayOfStructuresToTable");

EndProcedure

Procedure AppendStructure() Export
	
	Variants = YAxUnit.Variants("Description, Source, Added, Result")
		.Add("Structures without intersection", "String, Number", "Date",          "String, Number, Date")
		.Add("Structures with intersection",    "String, Number", "Date, Number",   "String, Number, Date")
		.Add("Adding an empty structure",       "String, Number", "",              "String, Number")
		.Add("Adding to an empty structure",    "",              "String, Number", "String, Number")
		.GetVariants();

	For Each Variant In Variants Do
		
		For Mode = 1 To 3 Do
			
			SourceIsMap = Mode = 1 OR Mode = 3;
			AddedIsMap = Mode = 2 OR Mode = 3;
			
			Source = StructureForMerge(Variant.Source, SourceIsMap);
			Added = StructureForMerge(Variant.Added, AddedIsMap);
			
			YAxCollections.AppendStructure(Source, Added);
			
			Expectation = YAxUnit.ExpectThat(Source, Variant.Description)
				.Filled();
			
			For Each KeyName In StrSplit(Variant.Result, ", ", False) Do
				
				HasKey = AddedIsMap And Added[KeyName] <> Undefined
					OR NOT AddedIsMap And Added.Property(KeyName);
				If HasKey Then
					Expectation.Property(KeyName).Equal(Added[KeyName]);
				Else
					Expectation.Property(KeyName).Equal(Source[KeyName]);
				EndIf;
				
			EndDo;
			
		EndDo;
		
	EndDo;

EndProcedure

Procedure StructureValue() Export
	
	SourceStructure = New Structure;
	SourceStructure.Insert("Field1", "Value1");
	SourceStructure.Insert("Field2", 4242);

	Result = YAxCollections.StructureValue(SourceStructure, "Field1", "DefaultValue");
	YAxUnit.ExpectThat(Result, "Check of an existing field").Equal("Value1");

	Result = YAxCollections.StructureValue(SourceStructure, "Field2", "DefaultValue");
	YAxUnit.ExpectThat(Result, "Check of a numeric field").Equal(4242);

	Result = YAxCollections.StructureValue(SourceStructure, "Field3", "DefaultValue");
	YAxUnit.ExpectThat(Result, "Check of a non-existent field").Equal("DefaultValue");

	Result = YAxCollections.StructureValue(Undefined, "Field", "DefaultValue");
	YAxUnit.ExpectThat(Result, "Check of the function call with the Undefined value").Equal("DefaultValue");

EndProcedure

Procedure MapValue() Export
	
	SourceMap = New Map;
	SourceMap.Insert("Field1", "Value1");
	SourceMap.Insert(42, 24);

	Result = YAxCollections.MapValue(SourceMap, "Field1", "DefaultValue");
	YAxUnit.ExpectThat(Result, "Check of an existing field").Equal("Value1");

	Result = YAxCollections.MapValue(SourceMap, 42, "DefaultValue");
	YAxUnit.ExpectThat(Result, "Check of a numeric field").Equal(24);

	Result = YAxCollections.MapValue(SourceMap, "Field3", "DefaultValue");
	YAxUnit.ExpectThat(Result, "Check of a non-existent field").Equal("DefaultValue");

	Result = YAxCollections.MapValue(Undefined, "Field", "DefaultValue");
	YAxUnit.ExpectThat(Result, "Check of the function call with the Undefined value").Equal("DefaultValue");

EndProcedure

Procedure AppendArray() Export
	
	Receiver = New Array;
	Source = New Array;

	// Generate random values for the source
	For Counter = 1 To YAxUnit.TestData().RandomNumber(, 10) Do
		Source.Add(YAxUnit.TestData().RandomNumber(, 100));
	EndDo;

	YAxCollections.AppendArray(Receiver, Source);

	// Check that all the source items were added to the receiver
	YAxUnit.ExpectThat(Receiver).HasLength(Source.Count());
	For Each Element In Source Do
		YAxUnit.ExpectThat(Receiver).Contains(Element);
	EndDo;

EndProcedure

Procedure CopyRecursive() Export
	
	// Generate random values for the source
	Source = New Structure;
	Source.Insert("Number", YAxUnit.TestData().RandomNumber(100));
	Source.Insert("String", YAxUnit.TestData().RandomString());
	Source.Insert("Date", YAxUnit.TestData().RandomDate());

	// Keep a copy of the source for the subsequent check
	SourceCopy = New FixedStructure(Source);

	Receiver = YAxCollections.CopyRecursive(Source);

	// Check that all the source items were copied to the receiver
	YAxUnit.ExpectThat(Receiver).HasType("Structure");
	For Each Element In SourceCopy Do
		YAxUnit.ExpectThat(Receiver).Property(Element.Key).Equal(Element.Value);
	EndDo;

	// Check that the receiver and the source do not reference the same object
	Source.Insert("NewValue", YAxUnit.TestData().RandomString());
	YAxUnit.ExpectThat(Receiver).DoesNotContain("NewValue");

	// Check the function behaviour with arrays
	SourceArray = New Array;
	For Counter = 1 To YAxUnit.TestData().RandomNumber(, 10) Do
		SourceArray.Add(YAxUnit.TestData().RandomNumber(100));
	EndDo;
	ReceiverArray = YAxCollections.CopyRecursive(SourceArray);
	YAxUnit.ExpectThat(ReceiverArray).HasType("Array");
	For Each Element In SourceArray Do
		YAxUnit.ExpectThat(ReceiverArray).Contains(Element);
	EndDo;

	// Check that the receiver and the source do not reference the same object
	SourceArray.Add(YAxUnit.TestData().RandomNumber(100));
	YAxUnit.ExpectThat(ReceiverArray).DoesNotContain(SourceArray[SourceArray.Count() - 1]);EndProcedure

Procedure CopyStructure() Export
	
	// Generate random values for the source
	Source = New Structure;
	Source.Insert("Number", YAxUnit.TestData().RandomNumber(100));
	Source.Insert("String", YAxUnit.TestData().RandomString());
	Source.Insert("Date", YAxUnit.TestData().RandomDate());

	// Keep a copy of the source for the subsequent check
	SourceCopy = New FixedStructure(Source);

	Receiver = YAxCollections.CopyStructure(Source);

	// Check that all the source items were copied to the receiver
	YAxUnit.ExpectThat(Receiver).HasType("Structure");
	For Each Element In SourceCopy Do
		YAxUnit.ExpectThat(Receiver).Property(Element.Key).Equal(Element.Value);
	EndDo;

	// Check that the source was not modified by the function call
	YAxUnit.ExpectThat(Source).HasType("Structure");
	For Each Element In SourceCopy Do
		YAxUnit.ExpectThat(Source).Property(Element.Key).Equal(Element.Value);
	EndDo;

	// Check that the receiver and the source do not reference the same object
	Source.Insert("NewValue", YAxUnit.TestData().RandomString());
	YAxUnit.ExpectThat(Receiver).DoesNotContain("NewValue");

	// Check the function behaviour with nested structures
	NestedStructure = New Structure;
	NestedStructure.Insert("NestedNumber", YAxUnit.TestData().RandomNumber(100));
	Source.Insert("NestedStructure", NestedStructure);

	Receiver = YAxCollections.CopyStructure(Source);

	YAxUnit.ExpectThat(Receiver).Property("NestedStructure").HasType("Structure");
	YAxUnit.ExpectThat(Receiver.NestedStructure).Property("NestedNumber").Equal(NestedStructure.NestedNumber);

	// Check that the receiver and the source do not reference the same object
	NestedStructure.Insert("NewNestedValue", YAxUnit.TestData().RandomString());
	YAxUnit.ExpectThat(Receiver.NestedStructure).DoesNotContain("NewNestedValue");

EndProcedure

Procedure CopyMap() Export
	
	Source = New Map;
	Source.Insert(YAxUnit.TestData().RandomString(), YAxUnit.TestData().RandomString());
	Source.Insert(YAxUnit.TestData().RandomString(), YAxUnit.TestData().RandomString());
	Source.Insert(YAxUnit.TestData().RandomString(), YAxUnit.TestData().RandomString());

	Result = YAxCollections.CopyMap(Source);

	YAxUnit.ExpectThat(Result)
		.Equal(Source)
		.HasType("Map")
		.HasLength(3);
EndProcedure

Procedure CopyArray() Export
	
	Source = New Array;
	Source.Add(YAxUnit.TestData().RandomString());
	Source.Add(YAxUnit.TestData().RandomNumber());
	Source.Add(YAxUnit.TestData().RandomDate());

	Result = YAxCollections.CopyArray(Source);

	YAxUnit.ExpectThat(Result)
		.Equal(Source)
		.HasType("Array")
		.HasLength(Source.Count());

EndProcedure

Procedure CopyValueList() Export
	
	Source = New ValueList;
	Source.Add(YAxUnit.TestData().RandomString(), "String presentation");
	Source.Add(YAxUnit.TestData().RandomNumber(), "Number presentation");
	Source.Add(YAxUnit.TestData().RandomDate(), "Date presentation");

	Result = YAxCollections.CopyValueList(Source);

	YAxUnit.ExpectThat(Result, "Value list after copying")
		.Equal(Source)
		.HasType("ValueList")
		.HasLength(Source.Count());

	For Idx = 0 To Result.Count() - 1 Do
		YAxUnit.ExpectThat(Result[Idx], "Value list item after copying")
			.Property("Value").Equal(Source[Idx].Value)
			.Property("Presentation").Filled();
	EndDo;

EndProcedure

Procedure UnloadValues() Export
	
	Collection = New Array;
	Collection.Add(New Structure("AttributeName", YAxUnit.TestData().RandomString()));
	Collection.Add(New Structure("AttributeName", YAxUnit.TestData().RandomString()));
	Collection.Add(New Structure("AttributeName", YAxUnit.TestData().RandomString()));

	Result = YAxCollections.UnloadValues(Collection, "AttributeName");

	YAxUnit.ExpectThat(Result, "Array of values after unloading")
		.HasType("Array")
		.HasLength(Collection.Count());

	For Idx = 0 To Result.Count() - 1 Do
		YAxUnit.ExpectThat(Result).Item(Idx).Equal(Collection[Idx].AttributeName);
	EndDo;

EndProcedure

Procedure ArrayIntersection() Export
	
	Collection1 = New Array;
	Collection1.Add(YAxUnit.TestData().RandomString());
	Collection1.Add(YAxUnit.TestData().RandomString());
	Collection1.Add(YAxUnit.TestData().RandomString());

	Collection2 = New Array;
	Collection2.Add(Collection1[0]);
	Collection2.Add(YAxUnit.TestData().RandomString());
	Collection2.Add(YAxUnit.TestData().RandomString());

	Result = YAxCollections.ArrayIntersection(Collection1, Collection2);

	YAxUnit.ExpectThat(Result, "Array of values after intersection")
		.HasType("Array")
		.HasLength(1)
		.Item(0).Equal(Collection1[0]);
EndProcedure

Procedure ValueToArray() Export
	
	Value1 = YAxUnit.TestData().RandomString();
	Value2 = YAxUnit.TestData().RandomString();
	Value3 = YAxUnit.TestData().RandomString();
	Value4 = YAxUnit.TestData().RandomString();
	Value5 = Undefined;
	Value6 = YAxUnit.TestData().RandomString();
	Value7 = YAxUnit.TestData().RandomString();
	Value8 = YAxUnit.TestData().RandomString();
	Value9 = YAxUnit.TestData().RandomString();
	Value10 = YAxUnit.TestData().RandomString();

	Result = YAxCollections.ValueToArray(Value1, Value2, Value3, Value4, , Value6, Value7, Value8, Value9, Value10);

	YAxUnit.ExpectThat(Result, "Array of values after adding")
		.HasType("Array")
		.HasLength(10)
		.Item(0).Equal(Value1)
		.Item(1).Equal(Value2)
		.Item(2).Equal(Value3)
		.Item(3).Equal(Value4)
		.Item(4).Equal(Value5)
		.Item(5).Equal(Value6)
		.Item(6).Equal(Value7)
		.Item(7).Equal(Value8)
		.Item(8).Equal(Value9)
		.Item(9).Equal(Value10);

	YAxUnit.ExpectThat(YAxCollections.ValueToArray(Value1), "Single item")
		.HasType("Array")
		.HasLength(1)
		.Item(0).Equal(Value1);

	YAxUnit.ExpectThat(YAxCollections.ValueToArray(Value1, , Value3), "Skipped item")
		.HasType("Array")
		.HasLength(3)
		.Item(0).Equal(Value1)
		.Item(1).Equal(Undefined)
		.Item(2).Equal(Value3);

EndProcedure

Procedure ValueToArray_Performance1() Export
	
	Iteration = 10000;

	For Idx = 1 To Iteration Do
		YAxCollections.ValueToArray(1);
	EndDo;

EndProcedure

Procedure ValueToArray_Performance2() Export
	
	Iteration = 10000;

	For Idx = 1 To Iteration Do
		ValueToArray2(1);
	EndDo;

EndProcedure

Procedure ValueToArray_Performance3() Export
	
	Iteration = 10000;

	For Idx = 1 To Iteration Do
		ValueToArray3(1);
	EndDo;

EndProcedure

Procedure ToMap() Export
	
	Collection = New Array;
	Key1 = YAxUnit.TestData().RandomString();
	Value1 = YAxUnit.TestData().RandomString();
	Key2 = YAxUnit.TestData().RandomString();
	Value2 = YAxUnit.TestData().RandomString();
	Key3 = YAxUnit.TestData().RandomString();
	Value3 = YAxUnit.TestData().RandomString();

	Collection.Add(New Structure("Key, Value", Key1, Value1));
	Collection.Add(New Structure("Key, Value", Key2, Value2));
	Collection.Add(New Structure("Key, Value", Key3, Value3));

	Result = YAxCollections.ToMap(Collection, "Key", "Value");

	YAxUnit.ExpectThat(Result, "Map after conversion")
		.HasType("Map")
		.HasLength(Collection.Count())
		.Item(Key1).Equal(Value1)
		.Item(Key2).Equal(Value2)
		.Item(Key3).Equal(Value3);

	// Check the case when the last parameter is omitted
	Result = YAxCollections.ToMap(Collection, "Key");
	YAxUnit.ExpectThat(Result, "Map after conversion without the last parameter")
		.HasType("Map")
		.HasLength(Collection.Count())
		.Item(Key1).Equal(Collection[0])
		.Item(Key2).Equal(Collection[1])
		.Item(Key3).Equal(Collection[2]);

EndProcedure

Procedure ToStructure() Export
	
	Collection = New Array;
	Key1 = YAxUnit.TestData().RandomIdentifier();
	Value1 = YAxUnit.TestData().RandomString();
	Key2 = YAxUnit.TestData().RandomIdentifier();
	Value2 = YAxUnit.TestData().RandomString();
	Key3 = YAxUnit.TestData().RandomIdentifier();
	Value3 = YAxUnit.TestData().RandomString();

	Collection.Add(New Structure("Key, Value", Key1, Value1));
	Collection.Add(New Structure("Key, Value", Key2, Value2));
	Collection.Add(New Structure("Key, Value", Key3, Value3));

	Result = YAxCollections.ToStructure(Collection, "Key", "Value");

	YAxUnit.ExpectThat(Result, "Structure after conversion")
		.HasType("Structure")
		.HasLength(Collection.Count())
		.Property(Key1).Equal(Value1)
		.Property(Key2).Equal(Value2)
		.Property(Key3).Equal(Value3);

	// Check the case when the last parameter is omitted
	Result = YAxCollections.ToStructure(Collection, "Key");

	YAxUnit.ExpectThat(Result, "Structure after conversion without the last parameter")
		.HasType("Structure")
		.HasLength(Collection.Count())
		.Property(Key1).Equal(Collection[0])
		.Property(Key2).Equal(Collection[1])
		.Property(Key3).Equal(Collection[2]);

EndProcedure

Procedure ArrayPresentation() Export
	
	Data = New Array;
	Value1 = YAxUnit.TestData().RandomString();
	Value2 = YAxUnit.TestData().RandomString();
	Value3 = YAxUnit.TestData().RandomString();

	Data.Add(Value1);
	Data.Add(Value2);
	Data.Add(Value3);

	Result = YAxCollections.ArrayPresentation(Data);

	ExpectedPresentation = StrTemplate("[%1, %2, %3]", Value1, Value2, Value3);

	YAxUnit.ExpectThat(Result, "Array presentation")
		.Equal(ExpectedPresentation);

EndProcedure

Procedure MergeArrays() Export
	
	Collection1 = YAxCollections.ValueToArray(1, 2);
	Collection2 = New Array;
	Collection3 = YAxCollections.ValueToArray(3);
	Collection4 = YAxCollections.ValueToArray(4, 5);

	Result = YAxCollections.MergeArrays(Collection1, Collection2, Collection3, Collection4);
	YAxUnit.ExpectThat(Result)
		.HasType("Array")
		.Filled()
		.Equal(YAxCollections.ValueToArray(1, 2, 3, 4, 5))
		.HasLength(5);

EndProcedure

#EndRegion

#Region Private

Function StructureForMerge(KeysString, IsMap)
	
	Keys = StrSplit(KeysString, ", ", False);

	If IsMap Then
		Result = New Map();
	Else
		Result = New Structure();
	EndIf;

	For Each KeyName In Keys Do
		
		If StrCompare(KeyName, "Number") Then
			Value = YAxUnit.TestData().RandomNumber();
		ElsIf StrCompare(KeyName, "Date") Then
			Value = YAxUnit.TestData().RandomDate();
		Else
			Value = YAxUnit.TestData().RandomString();
		EndIf;
		
		Result.Insert(KeyName, Value);
		
	EndDo;

	Return Result;

EndFunction

Function ValueToArray2(Value1,
						Value2 = "_!%*",
						Value3 = "_!%*",
						Value4 = "_!%*",
						Value5 = "_!%*",
						Value6 = "_!%*",
						Value7 = "_!%*",
						Value8 = "_!%*",
						Value9 = "_!%*",
						Value10 = "_!%*")

	Result = Undefined;

	AddValueToArray(Result, Value10, 9);
	AddValueToArray(Result, Value9, 8);
	AddValueToArray(Result, Value8, 7);
	AddValueToArray(Result, Value7, 6);
	AddValueToArray(Result, Value6, 5);
	AddValueToArray(Result, Value5, 4);
	AddValueToArray(Result, Value4, 3);
	AddValueToArray(Result, Value3, 2);
	AddValueToArray(Result, Value2, 1);
	AddValueToArray(Result, Value1, 0);

	Return Result;

EndFunction

Function ValueToArray3(Value1,
						Value2 = "_!%*",
						Value3 = "_!%*",
						Value4 = "_!%*",
						Value5 = "_!%*",
						Value6 = "_!%*",
						Value7 = "_!%*",
						Value8 = "_!%*",
						Value9 = "_!%*",
						Value10 = "_!%*")

	Values = New Array(10);
	Values[0] = Value1;
	Values[1] = Value2;
	Values[2] = Value3;
	Values[3] = Value4;
	Values[4] = Value5;
	Values[5] = Value6;
	Values[6] = Value7;
	Values[7] = Value8;
	Values[8] = Value9;
	Values[9] = Value10;

	For Idx = -9 To 0 Do
		If Values[-Idx] <> "_!%*" Then
			Result = New Array(1 - Idx);
			Break;
		EndIf;
	EndDo;

	For Idx = 0 To Result.UBound() Do
		If Values[Idx] <> "_!%*" Then
			Result[Idx] = Values[Idx];
		Else
			Result[Idx] = Undefined;
		EndIf;
	EndDo;

	Return Result;

EndFunction

Procedure AddValueToArray(Result, Value, Index)

	If Result = Undefined And Value = "_!%*" Then
		Return;
	ElsIf Result <> Undefined And Value = "_!%*" Then
		Result[Index] = Undefined;
	ElsIf Result <> Undefined Then
		Result[Index] = Value;
	Else
		Result = New Array(Index + 1);
		Result[Index] = Value;
	EndIf;

EndProcedure

Procedure ArrayOfStructuresFromTable() Export
	
	#If Server Or ThickClientOrdinaryApplication Then
		
	// New table
	Data = New ValueTable();

	Result = YAxCollections.ArrayOfStructuresFromTable(Data);

	YAxUnit.ExpectThat(Result, "New table")
		.Equal(New Array());
		
	// Empty table with columns
	Data = New ValueTable();
	Data.Columns.Add("Field1");
	Data.Columns.Add("Field2");

	Result = YAxCollections.ArrayOfStructuresFromTable(Data);

	YAxUnit.ExpectThat(Result, "Empty table with columns")
		.Equal(New Array());

	// Filled table
	Data = New ValueTable();
	Data.Columns.Add("Field1");
	Data.Columns.Add("Field2");

	NewRow = Data.Add();
	NewRow.Field1 = 10;
	NewRow.Field2 = "20";
	NewRow = Data.Add();
	NewRow.Field1 = False;
	NewRow.Field2 = '2026-05-01';
	NewRow = Data.Add();
	NewRow.Field1 = New Structure("Key1, Key2", 1, 2);

	Result = YAxCollections.ArrayOfStructuresFromTable(Data);

	YAxUnit.ExpectThat(Result, "Filled table")
		.HasType(Type("Array"))
		.HasLength(3)
		.EveryItemMatchesPredicate(YAxUnit.Predicate()
			.HasType(Type("Structure"))
			.HasLength(2)
			.HasProperty("Field1")
			.HasProperty("Field2"))
		.Property("[0].Field1").Equal(10)
		.Property("[0].Field2").Equal("20")
		.Property("[1].Field1").Equal(False)
		.Property("[1].Field2").Equal('2026-05-01')
		.Property("[2].Field1").HasType(Type("Structure"))
		.Property("[2].Field1.Key1").Equal(1)
		.Property("[2].Field1.Key2").Equal(2)
		.Property("[2].Field2").IsUndefined();

	#Else
		
	YAxUnit.Skip("Not available on the client");
		
	#EndIf
		
EndProcedure

Procedure ArrayOfStructuresToTable() Export
	
	#If Server Or ThickClientOrdinaryApplication Then
		
	// Empty array
	Data = New Array();

	Result = YAxCollections.ArrayOfStructuresToTable(Data);

	YAxUnit.ExpectThat(Result, "Empty array")
		.Equal(New ValueTable());
		
	// Array with empty structures
	Data = New Array();
	Data.Add(New Structure());
	Data.Add(New Structure());

	Result = YAxCollections.ArrayOfStructuresToTable(Data);

	YAxUnit.ExpectThat(Result, "Array with empty structures")
		.HasType(Type("ValueTable"))
		.HasLength(2)
		.Property("Columns").HasLength(0);

	// Array of identical structures
	Data = New Array();
	Data.Add(New Structure("Field1, Field2", 10, "20"));
	Data.Add(New Structure("Field1, Field2", False, '2026-05-01'));
	Data.Add(New Structure("Field1, Field2", New Structure("Key1, Key2", 1, 2)));

	Result = YAxCollections.ArrayOfStructuresToTable(Data);

	YAxUnit.ExpectThat(Result, "Array of identical structures")
		.HasType(Type("ValueTable"))
		.HasLength(3)
		.Property("[0].Field1").Equal(10)
		.Property("[0].Field2").Equal("20")
		.Property("[1].Field1").Equal(False)
		.Property("[1].Field2").Equal('2026-05-01')
		.Property("[2].Field1").HasType(Type("Structure"))
		.Property("[2].Field1.Key1").Equal(1)
		.Property("[2].Field1.Key2").Equal(2)
		.Property("[2].Field2").IsUndefined();

	// Array of different structures
	Data = New Array();
	Data.Add(New Structure("Field1, Field2", 10, "20"));
	Data.Add(New Structure("Field2, Field3", False, '2026-05-01'));
	Data.Add(New Structure("Field4", New Structure("Key1, Key2", 1, 2)));

	Result = YAxCollections.ArrayOfStructuresToTable(Data);

	YAxUnit.ExpectThat(Result, "Array of different structures")
		.HasType(Type("ValueTable"))
		.HasLength(3)
		.Property("Columns").HasLength(4)
		.Property("[0].Field1").Equal(10)
		.Property("[0].Field2").Equal("20")
		.Property("[0].Field3").IsUndefined()
		.Property("[0].Field4").IsUndefined()
		.Property("[1].Field1").IsUndefined()
		.Property("[1].Field2").Equal(False)
		.Property("[1].Field3").Equal('2026-05-01')
		.Property("[1].Field4").IsUndefined()
		.Property("[2].Field1").IsUndefined()
		.Property("[2].Field2").IsUndefined()
		.Property("[2].Field3").IsUndefined()
		.Property("[2].Field4").HasType(Type("Structure"))
		.Property("[2].Field4.Key1").Equal(1)
		.Property("[2].Field4.Key2").Equal(2);

	#Else
		
	YAxUnit.Skip("Not available on the client");
		
	#EndIf
		
EndProcedure

#EndRegion
