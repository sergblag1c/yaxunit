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

Function ValueTablesEqual(ActualValue, ExpectedValue, ComparisonParameters) Export
	
	Differences = ValueTableDifferences(ActualValue, ExpectedValue, ComparisonParameters);
	Return Not ValueIsFilled(Differences);
	
EndFunction

Function ValueTableDifferences(ActualValue, ExpectedValue, ComparisonParameters) Export
	
	Differences = New Array;
	
	If ActualValue.Count() <> ExpectedValue.Count() Then
		MessageText = StrTemplate("Different number of rows. Expected `%1`, got `%2`",
								  ExpectedValue.Count(),
								  ActualValue.Count());
		Differences.Add(MessageText);
		Return Differences;
	EndIf;
	
	If ActualValue.Columns.Count() <> ExpectedValue.Columns.Count() Then
		MessageText = StrTemplate("Different number of columns. Expected `%1`, got `%2`",
								  ExpectedValue.Columns.Count(),
								  ActualValue.Columns.Count());
		Differences.Add(MessageText);
		Return Differences;
	EndIf;
	
	For Each Column In ExpectedValue.Columns Do
		
		If ActualValue.Columns.Find(Column.Name) = Undefined Then
			MessageText = StrTemplate("The actual table has no column '%1'", Column.Name);
			Differences.Add(MessageText);
			Continue;
		EndIf;
		
		Index = ActualValue.Count() - 1;
		
		While Index >= 0 Do
			
			ValuesMatch = YAxComparisonInternalClientServer.ValuesEqual(ActualValue[Index][Column.Name],
																		ExpectedValue[Index][Column.Name],
																		ComparisonParameters);
			If Not ValuesMatch Then
				MessageText = StrTemplate("Row # %1; column '%2'; expected %3, got %4",
										  Index + 1,
										  Column.Name,
										  YAxMessagesInternal.ValuePresentation(ExpectedValue[Index][Column.Name]),
										  YAxMessagesInternal.ValuePresentation(ActualValue[Index][Column.Name]));
				Differences.Add(MessageText);
			EndIf;
			
			Index = Index - 1;
			
		EndDo;
		
	EndDo;
	
	Return Differences;
	
EndFunction

Function SpreadsheetDocumentDifferences(ActualSpreadsheetDocument, ExpectedSpreadsheetDocument, ComparisonParameters) Export
	
	ActualValue = GetValueTableFromSpreadsheetDocument(ActualSpreadsheetDocument);
	ExpectedValue = GetValueTableFromSpreadsheetDocument(ExpectedSpreadsheetDocument);
	
	Return ValueTableDifferences(ActualValue, ExpectedValue, ComparisonParameters);
	
EndFunction

Function SpreadsheetDocumentsEqual(ActualSpreadsheetDocument, ExpectedSpreadsheetDocument, ComparisonParameters) Export
	
	Differences = SpreadsheetDocumentDifferences(ActualSpreadsheetDocument, ExpectedSpreadsheetDocument, ComparisonParameters);
	Return Not ValueIsFilled(Differences);
	
EndFunction

// Checks whether the string contains a substring matching the regular expression
// 
// Parameters:
//  CheckedString - Arbitrary - The checked value, it is cast to String
//  RegularExpression - String - The regular expression
// 
// Returns:
//  Boolean - True if a substring matching the pattern is found
Function MatchesPattern(CheckedString, RegularExpression) Export
	
	// StrFindByRegularExpression is available since 8.3.23. Eval lets the module compile on earlier versions
	MatchResult = Eval("StrFindByRegularExpression(String(CheckedString), RegularExpression)");
	
	Return MatchResult.StartIndex <> 0;
	
EndFunction

#EndRegion

#Region Private

Function GetValueTableFromSpreadsheetDocument(SpreadsheetDocument, VisibleColumnsOnly = False, VisibleRowsOnly = False)
	// https://github.com/vanessa-opensource/add 
	// ported from Functest
	
	YAxChecksInternal.CheckParameterType(SpreadsheetDocument,
											Type("SpreadsheetDocument"),
											"YAxComparisonInternalServer.GetValueTableFromSpreadsheetDocument",
											"SpreadsheetDocument");
	
	If VisibleColumnsOnly And VisibleRowsOnly Then
		YAxTestDataInternalServer.ValueTableFromSpreadsheetDocument(SpreadsheetDocument);
	EndIf;
	
	NewValueTable = New ValueTable;
	
	CountedColumnsList = CountedColumns(SpreadsheetDocument, NewValueTable, VisibleColumnsOnly);
	
	ColumnsUBound = CountedColumnsList.UBound();
	LastRowNumber = SpreadsheetDocument.TableHeight;
	
	For RowNumber = 1 To LastRowNumber Do
		
		SkipRow = VisibleRowsOnly And Not SpreadsheetDocument.Area(RowNumber, , RowNumber).Visible;
		If SkipRow Then
			Continue;
		EndIf;
		
		NewRow = NewValueTable.Add();
		
		For Index = 0 To ColumnsUBound Do
			Area = SpreadsheetDocument.Area(RowNumber, CountedColumnsList[Index]);
			NewRow[Index] = Area.Text;
		EndDo;
		
	EndDo;
	
	Return NewValueTable;
	
EndFunction

Function CountedColumns(SpreadsheetDocument, ValueTable, VisibleColumnsOnly)
	
	StringType = New TypeDescription("String");
	LastColumnNumber = SpreadsheetDocument.TableWidth;
	Columns = ValueTable.Columns;
	
	// Visibility is determined without taking multiple row formats into account; currently the column visibility is determined by the format of the first row
	CountedColumnsList = New Array;
	For ColumnNumber = 1 To LastColumnNumber Do
		
		ColumnArea = SpreadsheetDocument.Area(1, ColumnNumber);
		TakeColumn = Not VisibleColumnsOnly Or ColumnArea.Visible;
		
		If TakeColumn Then
			CountedColumnsList.Add(ColumnNumber);
			ColumnName = "C" + String(Columns.Count() + 1);
			Columns.Add(ColumnName, StringType);
		EndIf;
	EndDo;
	
	Return CountedColumnsList;
	
EndFunction

#EndRegion
