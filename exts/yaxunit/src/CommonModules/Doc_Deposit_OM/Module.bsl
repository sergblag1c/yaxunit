// Tests of posting of Document.Deposit

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests.InTransaction()
		.Tag("Banking")
		.AddTestSuite("Document Deposit posting. All tests")
			.Before("TurnOptionsOff").After("RestoreFunctionalOptions")
			.AddServerTest("UndepositedCashSale", "Posting. Moves an undeposited cash sale and other income to the bank")
			.AddServerTest("UnpostingAndReposting", "Clearing the posting and posting again. Records are removed and then are the same")
			.AddServerTest("DepositedDocumentIsLocked", "Changing a deposited cash sale. Refuses while the deposit is posted")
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

Procedure UndepositedCashSale() Export

	Data = CBK_TestPosting.NewAccountingData();

	Deposit = NewDeposit(Data);

	YAxUnit.ExpectThat(CBK_TestPosting.Transactions(Deposit, Data)).Equal("Dr Bank 35; Cr OtherIncome 5; Cr Undeposited 30");
	CBK_TestPosting.CheckAnalyticsMatchJournal(Deposit, Data);
	YAxUnit.ExpectThat(CBK_TestPosting.Records(Deposit, "UndepositedDocuments", "RecordType, Document", "AmountRC", Data)).Equal("Expense CashSale 30");
	YAxUnit.ExpectThat(CBK_TestPosting.Records(Deposit, "BankReconciliation", "RecordType, Account", "Amount", Data))
		.Equal("Receipt Bank 35; Receipt Undeposited -30");

EndProcedure

Procedure UnpostingAndReposting() Export

	Data = CBK_TestPosting.NewAccountingData();

	CBK_TestPosting.CheckUnpostingAndReposting(NewDeposit(Data), Data);

EndProcedure

Procedure DepositedDocumentIsLocked() Export

	Data = CBK_TestPosting.NewAccountingData();

	NewDeposit(Data);

	CashSale = Data.CashSale.GetObject();
	CashSale.LineItems[0].LineTotal = 40;
	CBK_TestPosting.SetTotals(CashSale);

	CBK_TestPosting.CheckPostingIsRefused(CashSale, "Unpost the Deposit document first");

EndProcedure

#EndRegion

#EndRegion

#Region Private

Function NewDeposit(Data)

	CashSale = CBK_TestPosting.NewPostedDocument("CashSale", '20240110', Data, Data.Service, 1, 30,
		New Structure("DepositType, BankAccount", "1", Data.Undeposited));
	Data.Insert("CashSale", CashSale);

	Deposit = CBK_TestPosting.NewDocumentObject("Deposit", '20240115', Data);

	Line = Deposit.LineItems.Add();
	FillPropertyValues(Line, New Structure("Document, Customer, Currency, DocumentTotal, DocumentTotalRC, Payment, PaymentFCY",
		CashSale, Data.Customer, Data.Currency, 30, 30, True, 30));

	Line = Deposit.Accounts.Add();
	Line.Account  = Data.OtherIncome;
	Line.Amount   = 5;
	Line.Currency = Data.Currency;

	Deposit.TotalDeposits        = 30;
	Deposit.TotalDepositsRC      = 30;
	Deposit.DocumentTotal        = 35;
	Deposit.DocumentTotalRC      = 35;
	Deposit.DepositedTotal       = 35;
	Deposit.DepositedTotalRC     = 35;
	Deposit.IncomingCurrencyRate = 1;
	CBK_TestPosting.Post(Deposit);

	Return Deposit.Ref;

EndFunction

#EndRegion
