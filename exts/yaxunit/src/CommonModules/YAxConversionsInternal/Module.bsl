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

// Reads a spreadsheet document into an array of structures
//
//	Parameters:
//		SpreadsheetDocument - SpreadsheetDocument - Source spreadsheet document
//		ColumnNumber - Number - Number of the table column from which reading should start
//		RowNumber - Number - Number of the table row from which reading should start
//	Returns:
//		Array of Structure - Spreadsheet document data
Function SpreadsheetDocumentData(SpreadsheetDocument, Val ColumnNumber = 1, Val RowNumber = 1) Export
	
	DataArray = New Array;
	ColumnsInfo = New Array;
	
	Replacements = YAxTestDataInternal.SubstringsToReplaceInPropertyNames();
	
	ColumnValue = SpreadsheetDocument.Area(RowNumber, ColumnNumber).Text;
	While ValueIsFilled(ColumnValue) Do
		
		For Each Replacement In Replacements Do
			SearchSubstring = Replacement.Key;
			ReplaceSubstring = Replacement.Value;
			ColumnName = StrReplace(ColumnValue, SearchSubstring, ReplaceSubstring);
		EndDo;
		
		Info = New Structure("ColumnNumber, ColumnName", ColumnNumber, ColumnName);
		ColumnsInfo.Add(Info);
		
		ColumnNumber = ColumnNumber + 1;
		ColumnValue = SpreadsheetDocument.Area(RowNumber, ColumnNumber).Text;
		
	EndDo;
	
	RowNumber = RowNumber + 1;
	
	While HasRowValues(SpreadsheetDocument, RowNumber, ColumnsInfo) Do
		
		Row = New Structure;
		
		For Each Info In ColumnsInfo Do
			Value = TrimAll(SpreadsheetDocument.Area(RowNumber, Info.ColumnNumber).Text);
			Row.Insert(Info.ColumnName, Value);
		EndDo;
		
		DataArray.Add(Row);
		
		RowNumber = RowNumber + 1;
		
	EndDo;
	
	Return DataArray;
	
EndFunction

Function AdjustValueToDate(ExpectedType, Val Value) Export
	
	DateParts = StrSplit(Value, ".,:T-/ ");
	
	PartsWithoutTime = 3;
	PartsWithTime = 7;
	Noon = 12;
	
	DayMonthLength = 2;
	YearLength = 4;
	
	DateFromString_CheckLength(DateParts.Count(), PartsWithoutTime, PartsWithTime);
	
	/////////////////////////////////////////////////////////////////////////////////
	
	DateFromString_ProcessDateArray(DateParts); // in case someone forgot to put something between the separators.
	
	DateFromString_CheckMonth(DateParts[1]); // month check, whether it is valid or not
	
	If DateParts.Count() = PartsWithTime Then // time in HH:mm:ss tt or H:mm:ss tt format
		
		LastIdx = DateParts.UBound();
		HourIdx = 3;
		
		DateParts[LastIdx] = Upper(DateParts[LastIdx]);
		HourOffset = ?(DateParts[LastIdx] = "PM", Noon, 0);
		DateParts.Delete(LastIdx);
		
		HoursPerDay = 24;
		// if a non-existent format was used anyway, let us try to interpret it adequately.
		DateParts[HourIdx] = String(?(Number(DateParts[HourIdx]) + HourOffset >= HoursPerDay, DateParts[HourIdx], Number(DateParts[HourIdx]) + HourOffset));
		
	EndIf;
	
	For Idx = 0 To DateParts.UBound() Do // add leading zeros to the d.M.yy, yy.M.d, H:mm:ss masks
		
		DateParts[Idx] = ZeroPad(Number(DateParts[Idx]), ?(StrLen(DateParts[Idx]) > DayMonthLength, YearLength, DayMonthLength));
		
	EndDo;
	
	YearIdx = 2;
	MonthIdx = 1;
	DayIdx = 0;
	
	// Check yyyy.mm.dd or dd.mm.yyyy
	If StrLen(DateParts[YearIdx]) = YearLength Then
		
		TempDate = DateParts[DayIdx];
		DateParts[DayIdx] = DateParts[YearIdx];
		DateParts[YearIdx] = TempDate;
		
	EndIf;
	
	// handling of the dd.MM.yy and yy.MM.dd masks, the first mask takes priority.
	If StrLen(DateParts[0]) = DayMonthLength And StrLen(DateParts[YearIdx]) = DayMonthLength Then
		
		CenturyBoundary = 66; // greater than it means the 20th century, less means the 21st
		CenturyPrefix = ?(Number(DateParts[YearIdx]) > CenturyBoundary, "19", "20");
		
		Try // let us try to turn it into a date
			
			// Actually, this is a check: an attempt to get a date
			//@skip-check module-unused-local-variable - Required to capture the result of parsing the date from the string.
			TestDate = Date(CenturyPrefix + DateParts[YearIdx] + DateParts[MonthIdx] + DateParts[DayIdx]);
			
			TempDate = DateParts[DayIdx];
			DateParts[DayIdx] = (CenturyPrefix + DateParts[YearIdx]);
			DateParts[YearIdx] = TempDate;
			
		Except // if it failed, the mask is yy.MM.dd
			
			DateParts[DayIdx] = (CenturyPrefix + DateParts[DayIdx]);
			
		EndTry;
		
	EndIf;
		
	Result = ExpectedType.AdjustValue(StrConcat(DateParts));
	
	Return Result;
	
EndFunction

Function AdjustValueToNumber(ExpectedType, Val Value) Export
	
	Value = StrReplace(Value, ",", ".");
	Result = ExpectedType.AdjustValue(Value);
	If ValueIsFilled(Result) Then
		Return Result;
	EndIf;
	
	Value = StrReplace(Value, " ", "");
	Value = StrReplace(Value, Chars.NBSp, "");
	Result = ExpectedType.AdjustValue(Value);
	
	Return Result;
	
EndFunction

#EndRegion

#Region Private

Function HasRowValues(SpreadsheetDocument, RowNumber, ColumnsInfo)
	
	HasFilledValues = False;
	
	For Each Info In ColumnsInfo Do
		If HasFilledValues Then
			Break;
		EndIf;
		ColumnNumber = Info.ColumnNumber;
		HasFilledValues = ValueIsFilled(SpreadsheetDocument.Area(RowNumber, ColumnNumber).Text);
	EndDo;
	
	Return HasFilledValues;
	
EndFunction

Procedure DateFromString_CheckLength(StringLength, LengthWithoutTime = 0, LengthWithTime = 0, DateString = "")
	
	If LengthWithoutTime = 0 Or LengthWithTime = 0 Then
		
		LengthWithoutTime = 6;
		LengthWithTime = 22;
		
	EndIf;
	
	// Time zones are not supported, however the date format in the zero zone falls within the valid length of other supported formats.
	UtcDateLength = 20;
	IsUtcZone = StringLength = UtcDateLength And StrEndsWith(DateString, "Z");
	
	If StringLength < LengthWithoutTime Or StringLength > LengthWithTime Or IsUtcZone Then
		Raise YAxExceptions.IncorrectMethodParameters("AdjustValueToDate", "The date string does not match any of the supported masks.");
	EndIf;
	
EndProcedure

Procedure DateFromString_ProcessDateArray(DateParts)
	
	For Idx = 0 To DateParts.UBound() Do
		
		DateParts[Idx] = ?(StrLen(DateParts[Idx]) = 0, "0", DateParts[Idx]);
		
	EndDo;
	
EndProcedure

Procedure DateFromString_CheckMonth(MonthText)
	
	MonthsInYear = 12;
	If Number(MonthText) > MonthsInYear Or Number(MonthText) = 0 Then
		Raise YAxExceptions.IncorrectMethodParameters("AdjustValueToDate", "The month is outside the valid range.");
	EndIf;
	
EndProcedure

// Left-pads a number with zeros up to the specified width.
//
// Parameters:
//  Value - Number - Value to pad
//  Width - Number - Minimum width of the resulting text
//
// Returns:
//  String
Function ZeroPad(Value, Width)
	
	Text = Format(Value, "NG=0");
	While StrLen(Text) < Width Do
		Text = "0" + Text;
	EndDo;
	
	Return Text;
	
EndFunction

#EndRegion
