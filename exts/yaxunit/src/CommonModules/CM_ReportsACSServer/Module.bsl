// Tests of CommonModule.ReportsACSServer

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests
		.Tag("Reports")
		.AddTestSuite("Common module ReportsACSServer. Conversions")
			.AddServerTest("CalcNumericFieldFromString", "CalcNumericFieldFromString(). Text, number")
				.WithParameters("15.5", 15.5)
				.WithParameters("ABC", 0)
				.WithParameters("", 0)
			.AddServerTest("AddIDtoAttributeName", "AddIDtoAttributeName(). Number, prefix")
				.WithParameters(5, "id005")
				.WithParameters(123, "id123")
				.WithParameters(0, "id000")
			.AddServerTest("GetReportHeaderPeriodDescription", "GetReportHeaderPeriodDescription(). Beginning, mode, preset, text")
				.WithParameters('20240101', "ForPeriod", "Last month", "01/01/2024 - 01/31/2024 (Last month)")
				.WithParameters('20240101', "ForPeriod", "Custom", "01/01/2024 - 01/31/2024")
				.WithParameters('00010101', "ForPeriod", "Custom", "Through 01/31/2024")
				.WithParameters('20240101', "OnDate", "Last month", "As of 01/31/2024 (Last month)")
		.AddTestSuite("Common module ReportsACSServer. StringIdentifiers()")
			.AddServerTest("StringIdentifiers", "StringIdentifiers(). Searched codes, include nested rows, indexes")
				.WithParameters("B", False, "1")
				.WithParameters("A,B", False, "0,1")
				.WithParameters("B", True, "0,1")
				.WithParameters("Z", True, "")
		.AddTestSuite("Common module ReportsACSServer. Finished report")
			.AddServerTest("CheckBalanceSheetBalance", "CheckBalanceSheetBalance(). Assets 100: liabilities and equity, state")
				.WithParameters("100", "OK")
				.WithParameters("90", "Warning")
			.AddServerTest("RemoveTechnicalRows", "RemoveTechnicalRows(). Deletes single technical rows")
			.AddServerTest("RemoveTechnicalRows_Adjacent", "RemoveTechnicalRows(). CURRENT BEHAVIOR: leaves the second of two adjacent technical rows")
	;

EndProcedure

#Region Conversions

Procedure CalcNumericFieldFromString(Text, ExpectedNumber) Export

	YAxUnit.ExpectThat(ReportsACSServer.CalcNumericFieldFromString(Text)).Equal(ExpectedNumber);

EndProcedure

Procedure AddIDtoAttributeName(ID, ExpectedName) Export

	YAxUnit.ExpectThat(ReportsACSServer.AddIDtoAttributeName(ID)).Equal(ExpectedName);

EndProcedure

Procedure GetReportHeaderPeriodDescription(StartDate, Mode, Preset, ExpectedText) Export

	Parameters = New Structure;
	Parameters.Insert("PeriodPresentation", New Structure("Default", True));
	Parameters.Insert("Period",             New Structure("StartDate, EndDate", StartDate, '20240131235959'));
	Parameters.Insert("ddStandardPeriods",  Preset);

	Result = ReportsACSServer.GetReportHeaderPeriodDescription(Parameters, Mode);

	YAxUnit.ExpectThat(TrimR(Result)).Equal(ExpectedText);

EndProcedure

#EndRegion

#Region StringIdentifiers

Procedure StringIdentifiers(Values, IncludingSub, ExpectedIndexes) Export

	Tree = New ValueTree;
	Tree.Columns.Add("Code");
	Row = Tree.Rows.Add();
	Row.Code = "A";
	Row.Rows.Add().Code = "B";
	Tree.Rows.Add().Code = "B";

	Result = ReportsACSServer.StringIdentifiers(Tree, New Structure("Code", StrSplit(Values, ",")), IncludingSub);

	YAxUnit.ExpectThat(StrConcat(Result, ",")).Equal(ExpectedIndexes);

EndProcedure

#EndRegion

#Region Finishedreport

Procedure CheckBalanceSheetBalance(Liabilities, ExpectedState) Export

	Spreadsheet = NewSpreadsheet("Total Assets,Other,Total Liabilities and Equity");
	Spreadsheet.Area(1, 2, 1, 2).Text = "100";
	Spreadsheet.Area(3, 2, 3, 2).Text = Liabilities;

	Result = ReportsACSServer.CheckBalanceSheetBalance(Spreadsheet);

	YAxUnit.ExpectThat(Result.State).Equal(ExpectedState);
	YAxUnit.ExpectThat(IsBlankString(Result.Message)).Equal(ExpectedState = "OK");

EndProcedure

Procedure RemoveTechnicalRows() Export

	Spreadsheet = NewSpreadsheet("A,$$RemoveThisLine,B,$$RemoveThisLine,C");

	ReportsACSServer.RemoveTechnicalRows(Spreadsheet);

	YAxUnit.ExpectThat(FirstColumn(Spreadsheet, 3)).Equal("A,B,C");

EndProcedure

// The loop goes down the sheet, so the row that moves up after a deletion is not checked.
Procedure RemoveTechnicalRows_Adjacent() Export

	Spreadsheet = NewSpreadsheet("A,$$RemoveThisLine,$$RemoveThisLine,B");

	ReportsACSServer.RemoveTechnicalRows(Spreadsheet);

	YAxUnit.ExpectThat(FirstColumn(Spreadsheet, 3)).Equal("A,$$RemoveThisLine,B");

EndProcedure

#EndRegion

#EndRegion

#Region Private

Function NewSpreadsheet(Texts)

	Result = New SpreadsheetDocument;
	RowNumber = 0;
	For Each Text In StrSplit(Texts, ",") Do
		RowNumber = RowNumber + 1;
		Result.Area(RowNumber, 1, RowNumber, 1).Text = Text;
	EndDo;

	Return Result;

EndFunction

Function FirstColumn(Spreadsheet, RowCount)

	Result = New Array;
	For RowNumber = 1 To RowCount Do
		Result.Add(Spreadsheet.Area(RowNumber, 1, RowNumber, 1).Text);
	EndDo;

	Return StrConcat(Result, ",");

EndFunction

#EndRegion
