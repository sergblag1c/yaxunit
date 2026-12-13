// Tests of posting of Document.Budget

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests.InTransaction()
		.Tag("Accounting core")
		.AddTestSuite("Document Budget posting. All tests")
			.Before("TurnOptionsOff").After("RestoreFunctionalOptions")
			.AddServerTest("MonthlyAmounts", "Posting. Writes an amount for each month, income is negative")
			.AddServerTest("UnpostingAndReposting", "Clearing the posting and posting again. Records are removed and then are the same")
	;

EndProcedure

#Region SuiteHandlers

Procedure TurnOptionsOff() Export

	CBK_TestPosting.SetFunctionalOptions();

EndProcedure

Procedure RestoreFunctionalOptions() Export

	CBK_TestData.RestoreFunctionalOptionConstants();

EndProcedure

#EndRegion

#Region AllTests

Procedure MonthlyAmounts() Export

	Data = CBK_TestPosting.NewAccountingData();

	Budget = NewBudget(Data);

	YAxUnit.ExpectThat(CBK_TestPosting.Records(Budget, "BudgetTurnovers", "PlanningPeriod, Account", "Amount", Data))
		.Equal("2024-01-01 Income -100; 2024-02-01 Expense 40; 2024-12-01 Income -50");

EndProcedure

Procedure UnpostingAndReposting() Export

	Data = CBK_TestPosting.NewAccountingData();

	CBK_TestPosting.CheckUnpostingAndReposting(NewBudget(Data), Data);

EndProcedure

#EndRegion

#EndRegion

#Region Private

Function NewBudget(Data)

	Budget = CBK_TestPosting.NewDocumentObject("Budget", '20240110', Data,
		New Structure("BudgetType, Year, FirstMonthOfFiscalYear, Description", Enums.BudgetTypes.IncomeStatement, 2024, 1, "Test budget"));

	Line = Budget.LineItems.Add();
	Line.Account = Data.Income;
	Line.Month1  = 100;
	Line.Month12 = 50;
	Line.Total   = 150;

	Line = Budget.LineItems.Add();
	Line.Account = Data.Expense;
	Line.Month2  = 40;
	Line.Total   = 40;

	CBK_TestPosting.Post(Budget);

	Return Budget.Ref;

EndFunction

#EndRegion
