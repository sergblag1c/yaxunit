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
		.AddTest("ValueTableDifferences_DifferentColumnCount")
			.WithParameters(False)
				.Presentation("ValueTableDifferences_DifferentColumnCount")
			.WithParameters(True)
				.Presentation("ValueTableDifferences_DifferentColumnCount (empty tables)")
		.AddTest("ValueTableDifferences_DifferentRowCount")
		.AddTest("ValueTableDifferences_DifferentColumns")
			.WithParameters(False)
				.Presentation("ValueTableDifferences_DifferentColumns")
			.WithParameters(True)
				.Presentation("ValueTableDifferences_DifferentColumns (empty tables)")
		.AddTest("ValueTableDifferences_DifferentValues");
	
EndProcedure

Procedure ValueTableDifferences_DifferentColumnCount(EmptyTables) Export
	
	ActualValue = NewTable(1);
	ExpectedValue = NewTable(2);
	
	If Not EmptyTables Then
		ActualValue.Add();
		ExpectedValue.Add();
	EndIf;
	
	Differences = YAxComparisonInternalServer.ValueTableDifferences(ActualValue, ExpectedValue, Undefined);
	
	YAxUnit.ExpectThat(Differences, "Table differences")
		.HasLength(1)
		.Contains("Different number of columns. Expected `2`, got `1`");
	
EndProcedure

Procedure ValueTableDifferences_DifferentRowCount() Export
	
	ActualValue = NewTable(1);
	ExpectedValue = NewTable(1);
	
	ActualValue.Add();
	
	Differences = YAxComparisonInternalServer.ValueTableDifferences(ActualValue, ExpectedValue, Undefined);
	
	YAxUnit.ExpectThat(Differences, "Table differences")
		.HasLength(1)
		.Contains("Different number of rows. Expected `0`, got `1`");
	
EndProcedure

Procedure ValueTableDifferences_DifferentColumns(EmptyTables) Export
	
	ActualValue = NewTable(1);
	ExpectedValue = NewTable(1);
	ExpectedValue.Columns[0].Name = "MissingColumn";
	
	If Not EmptyTables Then
		ActualValue.Add();
		ExpectedValue.Add();
	EndIf;
	
	Differences = YAxComparisonInternalServer.ValueTableDifferences(ActualValue, ExpectedValue, Undefined);
	
	YAxUnit.ExpectThat(Differences, "Table differences")
		.HasLength(1)
		.Contains("The actual table has no column 'MissingColumn'");
	
EndProcedure

Procedure ValueTableDifferences_DifferentValues() Export
	
	ActualValue = NewTable(1);
	ExpectedValue = NewTable(1);
	
	ActualValue.Add().Value1 = 1;
	ExpectedValue.Add().Value1 = "1";
	
	Differences = YAxComparisonInternalServer.ValueTableDifferences(ActualValue, ExpectedValue, Undefined);
	
	YAxUnit.ExpectThat(Differences, "Table differences")
		.HasLength(1)
		.Contains("Row # 1; column 'Value1'; expected `1`, got `1`");
	
EndProcedure

#EndRegion

#Region Private

Function NewTable(ColumnCount = 1)
	
	Table = New ValueTable();
	
	For Idx = 1 To ColumnCount Do
		Table.Columns.Add("Value" + Idx);
	EndDo;
	
	Return Table;
	
EndFunction

#EndRegion
