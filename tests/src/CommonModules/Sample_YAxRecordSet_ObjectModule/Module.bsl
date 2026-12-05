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
	
	YAxTests.Tag("Mocking")
		.AddTest("Initialize")
		.AddTest("Add")
		.AddTest("MoveFirst")
		.AddTest("MoveNext")
		.AddTest("Close")
		.AddTest("Fields");
	
EndProcedure

Procedure Initialize() Export
	
	RecordSet = YAxUnit.TestData().ADORecordSet("Column1, Column2");
	
	YAxUnit.ExpectThat(RecordSet)
		.Property("EOF").IsTrue()
		.Property("BOF").IsTrue()
		.Property("AbsolutePosition").Equal(0)
		.Property("RecordCount").Equal(0)
		.Property("Fields.Count").Equal(2)
	
EndProcedure

Procedure Add() Export
	
	RecordSet = YAxUnit.TestData().ADORecordSet("Column1, Column2");
	
	YAxUnit.ExpectThat(RecordSet, "Initialized record set")
		.Property("EOF").IsTrue()
		.Property("RecordCount").Equal(0);
	
	YAxUnit.ExpectThat(RecordSet.Add(1, 2), "Record set with one record")
		.Property("EOF").IsFalse()
		.Property("RecordCount").Equal(1);
	
	YAxUnit.ExpectThat(RecordSet.Add(2, 1), "Record set with two records")
		.Property("EOF").IsFalse()
		.Property("RecordCount").Equal(2);
	
EndProcedure

Procedure MoveFirst() Export
	
	RecordSet = YAxUnit.TestData().ADORecordSet("Column1, Column2");
	
	RecordSet.Add(1, 2);
	RecordSet.Add(3, 4);
	
	RecordSet.MoveNext();
	RecordSet.MoveNext();
	RecordSet.MoveNext();
	YAxUnit.ExpectThat(RecordSet, "After moving to the end")
		.Property("AbsolutePosition").Equal(3)
		.Property("EOF").IsTrue();
	RecordSet.MoveFirst();
	YAxUnit.ExpectThat(RecordSet, "After moving to the start")
		.Property("AbsolutePosition").Equal(0)
		.Property("EOF").IsFalse();
	
EndProcedure

Procedure MoveNext() Export
	
	RecordSet = YAxUnit.TestData().ADORecordSet("Column1, Column2");
	
	RecordSet.Add(1, 2);
	RecordSet.Add(3, 4);
	
	For Idx = 1 To 4 Do
		RecordSet.MoveNext();
		YAxUnit.ExpectThat(RecordSet, "After moving " + Idx)
			.Property("AbsolutePosition").Equal(Idx)
			.Property("EOF").Equal(Idx >= 2);
	EndDo;
	
EndProcedure

Procedure Close() Export
	
	RecordSet = YAxUnit.TestData().ADORecordSet("Column1, Column2");
	
	RecordSet.Add(1, 2);
	
	RecordSet.Close();
	YAxUnit.ExpectThat(RecordSet)
		.Property("EOF").IsTrue()
		.Property("BOF").IsTrue()
		.Property("AbsolutePosition").Equal(0)
		.Property("RecordCount").Equal(0)
		.Property("Fields.Count").Equal(0)
	
EndProcedure

Procedure Fields() Export
	
	RecordSet = YAxUnit.TestData().ADORecordSet("Column1, Column2");
	
	YAxUnit.ExpectThat(RecordSet)
		.Property("Fields.Count").Equal(2);
	
	YAxUnit.ExpectThat(RecordSet.Fields(0))
		.Property("Name").Equal("Column1")
		.Property("Value").Equal(Undefined);
	YAxUnit.ExpectThat(RecordSet.Fields(1))
		.Property("Name").Equal("Column2")
		.Property("Value").Equal(Undefined);
	
	RecordSet.Add(1, 2);
	RecordSet.Add(3, 4);
	
	YAxUnit.ExpectThat(RecordSet.Fields(0))
		.Property("Value").Equal(1);
	YAxUnit.ExpectThat(RecordSet.Fields(1))
		.Property("Value").Equal(2);
	
	RecordSet.MoveNext();
	YAxUnit.ExpectThat(RecordSet.Fields(0))
		.Property("Value").Equal(3);
	YAxUnit.ExpectThat(RecordSet.Fields(1))
		.Property("Value").Equal(4);
	
EndProcedure

#EndRegion

#Region Private

#EndRegion
