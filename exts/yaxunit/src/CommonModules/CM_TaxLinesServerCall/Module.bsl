// Tests of CommonModule.TaxLinesServerCall

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests.InTransaction()
		.Tag("Accounting core")
		.AddTestSuite("Common module TaxLinesServerCall. Tax line of an account")
			.AddServerTest("SetTaxLineForAccount_ForYear", "SetTaxLineForAccount(). Writes the tax line for the passed year")
			.AddServerTest("SetTaxLineForAccount_LatestYear", "SetTaxLineForAccount(). Uses the latest year by default")
			.AddServerTest("SetTaxLineForAccount_Replace", "SetTaxLineForAccount(). Replaces the tax line of the same year")
			.AddServerTest("GetLatestTaxLine_Empty", "GetLatestTaxLine(). Returns an empty reference without history")
			.AddServerTest("GetTableOfTaxLines", "GetTableOfTaxLines(). Returns a row for each year")
		.AddTestSuite("Common module TaxLinesServerCall. CheckEmptyTaxLinesTaxYear()")
			.AddServerTest("CheckEmptyTaxLinesTaxYear_Empty", "CheckEmptyTaxLinesTaxYear(). Fills an empty constant and returns the year")
			.AddServerTest("CheckEmptyTaxLinesTaxYear_Filled", "CheckEmptyTaxLinesTaxYear(). Does not change a filled constant")
		.AddTestSuite("Common module TaxLinesServerCall. GetMinimalTransactionDate()")
			.AddServerTest("GetMinimalTransactionDate", "GetMinimalTransactionDate(). Is between 2015 and the latest tax year")
		.AddTestSuite("Common module TaxLinesServerCall. FillTheTaxLinesFromTemplate()")
			.AddServerTest("FillTheTaxLinesFromTemplate", "FillTheTaxLinesFromTemplate(). Second run does not add items")
	;

EndProcedure

Procedure SetTaxLineForAccount_ForYear() Export

	Account = CBK_TestData.NewAccount("Expense");
	TaxLine = NewTaxLine();
	CBK_TestData.SetConstant("CurrentTaxYearForTaxLines", 2020);

	TaxLinesServerCall.SetTaxLineForAccount(Account, TaxLine, 2019);

	YAxUnit.ExpectThat(TaxLineFromHistory(Account, 2019)).Equal(TaxLine);
	YAxUnit.ExpectThat(TaxLineFromHistory(Account, 2020)).IsUndefined();

EndProcedure

Procedure SetTaxLineForAccount_LatestYear() Export

	Account = CBK_TestData.NewAccount("Expense");
	TaxLine = NewTaxLine();
	CBK_TestData.SetConstant("CurrentTaxYearForTaxLines", 2020);

	TaxLinesServerCall.SetTaxLineForAccount(Account, TaxLine);

	YAxUnit.ExpectThat(TaxLineFromHistory(Account, 2020)).Equal(TaxLine);
	YAxUnit.ExpectThat(TaxLinesServerCall.GetLatestTaxLine(Account)).Equal(TaxLine);

EndProcedure

Procedure SetTaxLineForAccount_Replace() Export

	Account = CBK_TestData.NewAccount("Expense");
	TaxLine = NewTaxLine();
	TaxLinesServerCall.SetTaxLineForAccount(Account, NewTaxLine(), 2019);

	TaxLinesServerCall.SetTaxLineForAccount(Account, TaxLine, 2019);

	YAxUnit.ExpectThat(TaxLineFromHistory(Account, 2019)).Equal(TaxLine);

EndProcedure

Procedure GetLatestTaxLine_Empty() Export

	Result = TaxLinesServerCall.GetLatestTaxLine(CBK_TestData.NewAccount("Expense"));

	YAxUnit.ExpectThat(Result).Equal(Catalogs.TaxLines.EmptyRef());

EndProcedure

Procedure GetTableOfTaxLines() Export

	Account = CBK_TestData.NewAccount("Expense");
	TaxLine = NewTaxLine();
	CBK_TestData.SetConstant("CurrentTaxYearForTaxLines", 2020);
	TaxLinesServerCall.SetTaxLineForAccount(Account, TaxLine, 2020);

	Result = TaxLinesServerCall.GetTableOfTaxLines(Account);

	LastRow = Result[Result.Count() - 1];
	YAxUnit.ExpectThat(Result.Count()).Equal(TaxLinesReusable.GetListOfTaxLineYears().Count());
	YAxUnit.ExpectThat(LastRow.TaxLineYear).Equal(2020);
	YAxUnit.ExpectThat(LastRow.YearPresentation).Equal("2020");
	YAxUnit.ExpectThat(LastRow.TaxLine).Equal(TaxLine);

EndProcedure

Procedure CheckEmptyTaxLinesTaxYear_Empty() Export

	CBK_TestData.SetConstant("CurrentTaxYearForTaxLines", 0);
	TaxYear = Undefined;

	TaxLinesServerCall.CheckEmptyTaxLinesTaxYear(TaxYear);

	ExpectedYear = ?(Month(CurrentDate()) > 6, Year(CurrentDate()), Year(CurrentDate()) - 1);
	YAxUnit.ExpectThat(TaxYear).Equal(ExpectedYear);
	YAxUnit.ExpectThat(Constants.CurrentTaxYearForTaxLines.Get()).Equal(ExpectedYear);

EndProcedure

Procedure CheckEmptyTaxLinesTaxYear_Filled() Export

	CBK_TestData.SetConstant("CurrentTaxYearForTaxLines", 2020);
	TaxYear = Undefined;

	TaxLinesServerCall.CheckEmptyTaxLinesTaxYear(TaxYear);

	YAxUnit.ExpectThat(TaxYear).IsUndefined();
	YAxUnit.ExpectThat(Constants.CurrentTaxYearForTaxLines.Get()).Equal(2020);

EndProcedure

Procedure GetMinimalTransactionDate() Export

	CBK_TestData.SetConstant("CurrentTaxYearForTaxLines", 2016);
	CBK_TestData.NewGeneralJournalRecord('20200102', "Debit", CBK_TestData.NewAccount("Expense"), New Structure("AmountRC", 1));

	Result = TaxLinesServerCall.GetMinimalTransactionDate();

	YAxUnit.ExpectThat(Year(Result)).GreaterOrEqual(2015).LessOrEqual(2016);

EndProcedure

Procedure FillTheTaxLinesFromTemplate() Export

	TaxLinesServerCall.FillTheTaxLinesFromTemplate();
	CountAfterFirstRun = TaxLineCount();

	TaxLinesServerCall.FillTheTaxLinesFromTemplate();

	YAxUnit.ExpectThat(CountAfterFirstRun).GreaterThan(0);
	YAxUnit.ExpectThat(TaxLineCount()).Equal(CountAfterFirstRun);

EndProcedure

#EndRegion

#Region Private

Function NewTaxLine()

	Return CBK_TestData.NewCatalogItem("TaxLines", "Test tax line", New Structure("FormName", "Test form"));

EndFunction

Function TaxLineFromHistory(Account, FormYear)

	Query = New Query("SELECT TaxLine FROM InformationRegister.TaxLinesHistory WHERE Account = &Account AND FormYear = &FormYear");
	Query.SetParameter("Account",  Account);
	Query.SetParameter("FormYear", FormYear);

	Selection = Query.Execute().Select();

	Return ?(Selection.Next(), Selection.TaxLine, Undefined);

EndFunction

Function TaxLineCount()

	Query = New Query("SELECT Ref FROM Catalog.TaxLines");

	Return Query.Execute().Unload().Count();

EndFunction

#EndRegion
