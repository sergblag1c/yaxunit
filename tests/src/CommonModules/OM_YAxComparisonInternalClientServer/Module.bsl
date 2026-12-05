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

/////////////////////////////////////////////////////////////////////////////////
// Exported procedures and functions intended for use by other
// configuration objects or other programs
/////////////////////////////////////////////////////////////////////////////////
#Region Internal

Procedure ExecutableScenarios() Export
	
	Array = YAxCollections.ValueToArray(1, 2, "3");
	Structure = New Structure("String, Number, Array", "1", 1, Array);
	Map = New Map();
	Map.Insert("String", "1");
	Map.Insert(2, "Number");
	Map.Insert("Array", Array);
	
	ArrayCopy = CreateCopy(Array);
	ArrayCopy.Add(1);
	
	StructureCopy = CreateCopy(Structure);
	StructureCopy.Insert("New", 8);
	StructureCopy2 = CreateCopy(Structure);
	StructureCopy2.String = 1;
	
	MapCopy = CreateCopy(Map);
	MapCopy.Insert("New", 8);
	MapCopy2 = CreateCopy(Map);
	MapCopy2.Insert("String", 1);
	
	YAxTests
		.AddTest("ValuesEqual")
			.WithParameters(1)
			.WithParameters("1")
			.WithParameters(True)
			.WithParameters(CurrentDate())
			.WithParameters(New UUID())
			.WithParameters(Array)
			.WithParameters(Structure)
			.WithParameters(Map)
			.WithParameters(New FixedStructure(Structure))
			.WithParameters(New FixedMap(Map))
			.WithParameters(New FixedArray(Array))
			.WithParameters(PredefinedValue("Enum.PushNotifications.UseAuxiliaryService"))
			.WithParameters(PredefinedValue("Catalog.PriceTypes.Purchase"))
		.AddTest("ValuesNotEqual")
			.WithParameters(1, 2)
			.WithParameters("1", 1)
			.WithParameters(Array, ArrayCopy)
			.WithParameters(Structure, StructureCopy)
			.WithParameters(Structure, StructureCopy2)
			.WithParameters(Map, MapCopy)
			.WithParameters(Map, MapCopy2)
		.AddServerTest("ValuesEqual_ValueTable")
		.AddServerTest("ValuesEqual_ValueStorage")
			.WithParameters(Array)
			.WithParameters(Structure)
			.WithParameters(Map)
			.WithParameters(New FixedStructure(Structure))
			.WithParameters(New FixedMap(Map))
			.WithParameters(New FixedArray(Array))
		.AddTest("ValuesEqual_SpreadsheetDocument")
		.AddTest("DataMatches");
	
EndProcedure

Procedure ValuesEqual(Value) Export
	
	Description = String(TypeOf(Value));
	Copy = CreateCopy(Value);
	
	Result = YAxComparisonInternalClientServer.ValuesEqual(Value, Copy);
	YAxUnit.ExpectThat(Result, Description)
		.IsTrue();
	
EndProcedure

Procedure ValuesNotEqual(Value1, Value2) Export
	
	Description = String(TypeOf(Value1));
	
	Result = YAxComparisonInternalClientServer.ValuesEqual(Value1, Value2);
	YAxUnit.ExpectThat(Result, Description)
		.IsFalse();
	
	Result = YAxComparisonInternalClientServer.ValuesEqual(Value2, Value1);
	YAxUnit.ExpectThat(Result, Description + ". Swapped")
		.IsFalse();
	
EndProcedure

#If Server Then

Procedure ValuesEqual_ValueStorage(Value) Export
	
	Description = String(TypeOf(Value));
	Copy = CreateCopy(Value);
	
	Compression = New Deflation(1);
	Result = YAxComparisonInternalClientServer.ValuesEqual(New ValueStorage(Value, Compression),
														  New ValueStorage(Copy, Compression));
	
	YAxUnit.ExpectThat(Result, Description)
		.IsTrue();
	
EndProcedure

Procedure ValuesEqual_ValueTable() Export
	
	Variants = YAxUnit.Variants("Value, Description");
	
	Table = New ValueTable();
	Variants.Add(CreateCopy(Table), "Empty table");
	
	For Idx = 1 To YAxUnit.TestData().RandomNumber(3, 9) Do
		Table.Columns.Add("C" + Idx);
	EndDo;
	Variants.Add(CreateCopy(Table), "Empty table with column descriptions");
	
	For Idx = 1 To YAxUnit.TestData().RandomNumber(3, 9) Do
		
		Row = Table.Add();
		Row[0] = YAxUnit.TestData().RandomDate();
		Row[1] = YAxUnit.TestData().RandomNumber();
		Row[2] = YAxUnit.TestData().RandomBoolean();
		For Column = 3 To Table.Columns.Count() - 1 Do
			Row[Column] = YAxUnit.TestData().RandomString();
		EndDo;
		
	EndDo;
	
	Variants.Add(CreateCopy(Table), "Filled table");
	
	For Each Variant In Variants.GetVariants() Do
		
		Copy = CreateCopy(Variant.Value);
		
		Result = YAxComparisonInternalClientServer.ValuesEqual(Variant.Value, Copy);
		YAxUnit.ExpectThat(Result, Variant.Description)
			.IsTrue();
		
	EndDo;
	
EndProcedure

#EndIf

Procedure ValuesEqual_SpreadsheetDocument() Export
	
	Equal = YAxUnit.Variants("Area1, Area2")
		.Add("R2C1:R3C2", "R2C3:R3C4")
		.Add("R2C1:R2C2", "R2C3:R2C4")
		.Add("R4C2", "R4C6");
	
	For Each Variant In Equal.GetVariants() Do
		Template1 = YAxCommon.Template("CommonTemplate.YAx_SpreadsheetComparison." + Variant.Area1);
		Template2 = YAxCommon.Template("CommonTemplate.YAx_SpreadsheetComparison." + Variant.Area2);
		
		Description = StrTemplate("Equal areas: `%1` and `%2`", Variant.Area1, Variant.Area2);
		YAxUnit.ExpectThat(Template1, Description)
			.Equal(Template2);
	EndDo;
	
	NotEqual = YAxUnit.Variants("Area1, Area2")
		.Add("R1C1:R4C2", "R1C3:R4C4")
		.Add("R1C1:R3C2", "R1C3:R3C4")
		.Add("R2C1:R4C2", "R2C3:R4C4")
		.Add("R1C2:R2C2", "R1C4:R2C4")
		.Add("R1C2:R2C2", "R1C4:R2C4")
		.Add("R1C2:R1C3", "R1C4:R1C5")
		.Add("R4C2", "R4C4");
	
	For Each Variant In NotEqual.GetVariants() Do
		Template1 = YAxCommon.Template("CommonTemplate.YAx_SpreadsheetComparison." + Variant.Area1);
		Template2 = YAxCommon.Template("CommonTemplate.YAx_SpreadsheetComparison." + Variant.Area2);
		
		Description = StrTemplate("Different areas: `%1` and `%2`", Variant.Area1, Variant.Area2);
		YAxUnit.ExpectThat(Template1, Description)
			.NotEqual(Template2);
	EndDo;
	
EndProcedure

Procedure DataMatches() Export
	
	Array = YAxCollections.ValueToArray(1, 2, "3");
	Structure = New Structure("String, Number, Array", "1", 1, Array);
	Map = New Map();
	Map.Insert("String", "1");
	Map.Insert(2, "Number");
	Map.Insert("Array", Array);
	
	Variants = YAxUnit.Variants("Value")
		.Add(Array)
		.Add(Structure)
		.Add(Map)
		.Add(New FixedArray(Array))
		.Add(New FixedStructure(Structure))
		.Add(New FixedMap(Map))
		.GetVariants();
	
	For Each Variant In Variants Do
		
		Description = String(TypeOf(Variant.Value));
		
		YAxUnit.ExpectThat(YAxComparisonInternalClientServer.ValuesEqual(Variant.Value, Variant.Value), Description)
			.IsTrue();
		
	EndDo;
	
EndProcedure

#EndRegion

#Region Private

Function CreateCopy(Value)
	
	Return TestingAssistantServerCall.CreateCopy(Value);
	
EndFunction

#EndRegion
