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

#If Server Or ThickClientOrdinaryApplication Then

#Region VariableDescription

//@skip-check object-module-export-variable
Var Fields Export; // BSLLS:ExportVariables-off

// ValueTable - stores the data of the emulated object
Var Data;

#EndRegion

#Region Public

// BSLLS:NumberOfParams-off
// BSLLS:NumberOfOptionalParams-off

// Adds a record to the data set. This is the data that can be read through the RecordSet interface.
// The order of the values matches the order of the columns set during initialization.
// 
// Parameters:
//  Value1 - Arbitrary - value for the first column.
//  Value2 - Arbitrary - (optional) value for the second column.
//  Value3 - Arbitrary - (optional) value for the third column.
//  Value4 - Arbitrary - (optional) value for the fourth column.
//  Value5 - Arbitrary - (optional) value for the fifth column.
//  Value6 - Arbitrary - (optional) value for the sixth column.
//  Value7 - Arbitrary - (optional) value for the seventh column.
//  Value8 - Arbitrary - (optional) value for the eighth column.
//  Value9 - Arbitrary - (optional) value for the ninth column.
//  Value10 - Arbitrary - (optional) value for the tenth column.
// 
// Returns:
//  DataProcessorObject.YAxRecordSet - the current RecordSet emulator object for call chaining.
//
// Example:
//  RecordSet = YAxUnit.TestData().ADORecordSet();
//  RecordSet.Initialize("ID,Description,Price");
//  RecordSet.Add(1, "Product1", 100.50);
//  RecordSet.Add(2, "Product2", 250.00);
//@skip-check method-too-many-params
Function Add(Value1,
				Value2 = Undefined,
				Value3 = Undefined,
				Value4 = Undefined,
				Value5 = Undefined,
				Value6 = Undefined,
				Value7 = Undefined,
				Value8 = Undefined,
				Value9 = Undefined,
				Value10 = Undefined) Export
	
	ParameterCount = 10;
	Values = New Array(ParameterCount);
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
		
	Row = Data.Add();
	
	For Index = 0 To Data.Columns.Count() - 1 Do
		Row[Index] = Values[Index];
	EndDo;
	
	SetFlags();
	
	Return ThisObject;
	
EndFunction
// BSLLS:NumberOfParams-on
// BSLLS:NumberOfOptionalParams-on

// Moves to the first row of the set.
// Sets the current position to the first record in the data set.
//
// Example:
//  RecordSet = YAxUnit.TestData().ADORecordSet();
//  RecordSet.Initialize("Field1").Add("A").Add("B");
//  RecordSet.MoveFirst(); // Move to the row with the value "A"
//  While Not RecordSet.EOF() Do
//    Message(RecordSet.Fields(0).Value);
//    RecordSet.MoveNext();
//  EndDo;
Procedure MoveFirst() Export
	
	AbsolutePosition = 0;
	SetFlags();
	
EndProcedure

// Moves to the next row of the set.
// Shifts the current position to the next record in the data set.
//
// Example:
//  RecordSet = YAxUnit.TestData().ADORecordSet();
//  RecordSet.Initialize("Letter").Add("A").Add("B").Add("C");
//  RecordSet.MoveFirst();
//  RecordSet.MoveNext(); // The current record is "B"
Procedure MoveNext() Export
	
	AbsolutePosition = AbsolutePosition + 1;
	SetFlags();
	
EndProcedure

// Closes the set and clears the data.
// Releases the resources associated with the data set and clears its content.
//
// Example:
//  RecordSet = YAxUnit.TestData().ADORecordSet();
//  RecordSet.Initialize("Data").Add(123);
//  // ... working with RecordSet ...
//  RecordSet.Close(); // The data is cleared, EOF and BOF are True
Procedure Close() Export
	
	Data = Undefined;
	SetFlags();
	RefreshFields();
	
EndProcedure

// Returns information about a set column for the current record.
// 
// Parameters:
//  FieldIndex - Number - column index (starting from 0).
// 
// Returns:
//  Structure - column information:
//    * Name - String - column name.
//    * Value - Arbitrary - column value for the current set row.
//
// Example:
//  RecordSet = YAxUnit.TestData().ADORecordSet();
//  RecordSet.Initialize("ID,Description").Add(1, "Product A");
//  RecordSet.MoveFirst();
//  FirstColumnInfo = RecordSet.Fields(0); // {Name = "ID", Value = 1}
//  SecondColumnInfo = RecordSet.Fields(1); // {Name = "Description", Value = "Product A"}
Function Fields(FieldIndex) Export
	
	If Data <> Undefined And Data.Count() <> 0 Then
		Value = Data[AbsolutePosition][FieldIndex];
	Else
		Value = Undefined;
	EndIf;
	
	//@skip-check constructor-function-return-section
	Return New Structure("Name, Value", Data.Columns[FieldIndex].Name, Value);
	
EndFunction

// Returns whether all records of the set have been read (the end of the set is reached).
// 
// Returns:
//  Boolean - True if the end of the data set is reached (the cursor is after the last record), otherwise False.
//
// Example:
//  RecordSet = YAxUnit.TestData().ADORecordSet();
//  RecordSet.Initialize("Column1").Add("Value1");
//  RecordSet.MoveFirst();
//  While Not RecordSet.EOF() Do
//    // Process the record
//    RecordSet.MoveNext();
//  EndDo; // The loop ends when RecordSet.EOF() becomes True
Function EOF() Export
	
	Return EOF;
	
EndFunction

// Returns whether the current cursor position is before the first record.
// 
// Returns:
//  Boolean - True if the current cursor position is before the first record of the set, otherwise False.
//
// Example:
//  RecordSet = YAxUnit.TestData().ADORecordSet();
//  RecordSet.Initialize("Test");
//  // RecordSet.BOF() is True here when the set is empty, or when MoveFirst() has not been called yet after initializing a non-empty set.
//  If RecordSet.BOF() And RecordSet.EOF() Then
//    Message("The data set is empty.");
//  EndIf;
Function BOF() Export
	
	Return BOF;
	
EndFunction

#EndRegion

#Region Internal
// Initializes the RecordSet emulator. Sets the column information and the service data.
// This method must be called before adding data to the set.
// 
// Parameters:
//  Columns - String - column names separated by commas (for example, "Code,Description,Amount").
// 
// Returns:
//  DataProcessorObject.YAxRecordSet - the current RecordSet emulator object for call chaining.
//
// Example:
//  RecordSet = YAxUnit.TestData().ADORecordSet();
//  RecordSet.Initialize("SKU,StockQuantity");
//  RecordSet.Add("T001", 10).Add("T002", 5);
Function Initialize(Val Columns) Export
	
	Data = New ValueTable();
	
	Columns = YAxStrings.SplitString(Columns, ",");
	
	For Each Column In Columns Do
		Data.Columns.Add(Column);
	EndDo;
	
	RefreshFields();
	MoveFirst();
	
	Return ThisObject;
	
EndFunction
#EndRegion

#Region Private

Procedure SetFlags()
	
	EOF = Data = Undefined Or Data.Count() <= AbsolutePosition;
	BOF = Data = Undefined Or Data.Count() = 0 Or AbsolutePosition < 0;
	RecordCount = ?(Data = Undefined, 0, Data.Count());
	
EndProcedure

Procedure RefreshFields()
	
	Count = ?(Data = Undefined, 0, Data.Columns.Count());
	Fields = New Structure("Count", Count);
	
EndProcedure

#EndRegion

#EndIf
