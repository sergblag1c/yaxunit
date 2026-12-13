// Tests of posting of Document.Check

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests.InTransaction()
		.Tag("Banking")
		.AddTestSuite("Document Check posting. All tests")
			.Before("TurnOptionsOff").After("RestoreFunctionalOptions")
			.AddServerTest("Expenses", "Posting. Debits the accounts of the lines and credits the bank")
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

Procedure Expenses() Export

	Data = CBK_TestPosting.NewAccountingData();

	Payment = NewCheck(Data);

	YAxUnit.ExpectThat(CBK_TestPosting.Transactions(Payment, Data)).Equal("Dr Expense 80; Dr ShippingExpense 20; Cr Bank 100");
	CBK_TestPosting.CheckAnalyticsMatchJournal(Payment, Data);
	YAxUnit.ExpectThat(CBK_TestPosting.Records(Payment, "BankReconciliation", "RecordType, Account", "Amount", Data)).Equal("Receipt Bank -100");
	YAxUnit.ExpectThat(CBK_TestPosting.Records(Payment, "CashFlowData", "RecordType, Account", "AmountCashBasisRC", Data))
		.Equal("Expense Bank 100; Receipt Expense 80; Receipt ShippingExpense 20");

EndProcedure

Procedure UnpostingAndReposting() Export

	Data = CBK_TestPosting.NewAccountingData();

	CBK_TestPosting.CheckUnpostingAndReposting(NewCheck(Data), Data);

EndProcedure

#EndRegion

#EndRegion

#Region Private

Function NewCheck(Data)

	Payment = CBK_TestPosting.NewDocumentObject("Check", '20240110', Data);

	Line = Payment.LineItems.Add();
	Line.Account = Data.Expense;
	Line.Amount  = 80;

	Line = Payment.LineItems.Add();
	Line.Account = Data.ShippingExpense;
	Line.Amount  = 20;

	Payment.DocumentTotal         = 100;
	Payment.DocumentTotalRC       = 100;
	Payment.BankStatementAmount   = 100;
	Payment.BankStatementAmountRC = 100;
	CBK_TestPosting.Post(Payment);

	Return Payment.Ref;

EndFunction

#EndRegion
