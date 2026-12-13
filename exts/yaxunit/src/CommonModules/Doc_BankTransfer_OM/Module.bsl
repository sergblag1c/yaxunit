// Tests of posting of Document.BankTransfer

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests.InTransaction()
		.Tag("Banking")
		.AddTestSuite("Document BankTransfer posting. One currency")
			.Before("TurnOptionsOff").After("RestoreFunctionalOptions")
			.AddServerTest("Transfer", "Posting. Debits the receiving bank account and credits the paying one")
			.AddServerTest("UnpostingAndReposting", "Clearing the posting and posting again. Records are removed and then are the same")
			.AddServerTest("ChangedAmount", "Reposting. Records follow the changed amount")
			.AddServerTest("SameAccount", "Filling check. Refuses a transfer to the same account")
		.AddTestSuite("Document BankTransfer posting. Two currencies")
			.Before("TurnMultiCurrencyOn").After("RestoreFunctionalOptions")
			.AddServerTest("ToForeignCurrency", "Posting. The receiving account gets the amount in its own currency")
	;

EndProcedure

#Region SuiteHandlers

Procedure TurnOptionsOff() Export

	CBK_TestPosting.SetFunctionalOptions();

EndProcedure

Procedure TurnMultiCurrencyOn() Export

	CBK_TestPosting.SetFunctionalOptions("MultiCurrency");

EndProcedure

Procedure RestoreFunctionalOptions() Export

	CBK_TestData.RestoreFunctionalOptionConstants();

EndProcedure

#EndRegion

#Region OneCurrency

Procedure Transfer() Export

	Data = CBK_TestPosting.NewAccountingData();

	Transfer = NewTransfer(Data, 100);

	YAxUnit.ExpectThat(CBK_TestPosting.Transactions(Transfer, Data)).Equal("Dr SecondBank 100; Cr Bank 100");
	CBK_TestPosting.CheckAnalyticsMatchJournal(Transfer, Data);
	YAxUnit.ExpectThat(CBK_TestPosting.Records(Transfer, "BankReconciliation", "RecordType, Account", "Amount", Data))
		.Equal("Receipt Bank -100; Receipt SecondBank 100");
	YAxUnit.ExpectThat(CBK_TestPosting.Records(Transfer, "CashFlowData", "RecordType, Account", "AmountCashBasisRC", Data))
		.Equal("Expense Bank 100; Receipt SecondBank 100");

EndProcedure

Procedure UnpostingAndReposting() Export

	Data = CBK_TestPosting.NewAccountingData();

	CBK_TestPosting.CheckUnpostingAndReposting(NewTransfer(Data, 100), Data);

EndProcedure

Procedure ChangedAmount() Export

	Data = CBK_TestPosting.NewAccountingData();

	Transfer = NewTransfer(Data, 100).GetObject();
	Transfer.Amount   = 150;
	Transfer.AmountTo = 150;
	CBK_TestPosting.Post(Transfer);

	YAxUnit.ExpectThat(CBK_TestPosting.Transactions(Transfer.Ref, Data)).Equal("Dr SecondBank 150; Cr Bank 150");

EndProcedure

Procedure SameAccount() Export

	Data = CBK_TestPosting.NewAccountingData();

	Transfer = CBK_TestPosting.NewDocumentObject("BankTransfer", '20240110', Data,
		New Structure("AccountFrom, AccountTo, Amount, AmountTo", Data.Bank, Data.Bank, 100, 100));

	CBK_TestPosting.CheckPostingIsRefused(Transfer, "cannot be the same");

EndProcedure

#EndRegion

#Region TwoCurrencies

Procedure ToForeignCurrency() Export

	Data = CBK_TestPosting.NewAccountingData();

	Currency    = CBK_TestData.NewCurrency();
	ForeignBank = CBK_TestData.NewAccount("Bank", New Structure("Description, Currency", "Foreign bank", Currency));
	Data.Insert("ForeignBank", ForeignBank);

	Transfer = CBK_TestPosting.NewDocumentObject("BankTransfer", '20240110', Data,
		New Structure("AccountFrom, AccountTo, Amount, AmountTo, ExchangeRate", Data.Bank, ForeignBank, 100, 40, 0.4));
	CBK_TestPosting.Post(Transfer);

	YAxUnit.ExpectThat(CBK_TestPosting.Records(Transfer.Ref, "AccountingRegister.GeneralJournal", "RecordType, Account", "Amount, AmountRC", Data))
		.Equal("Dr ForeignBank 40 100; Cr Bank 100 100");

EndProcedure

#EndRegion

#EndRegion

#Region Private

Function NewTransfer(Data, Amount)

	Transfer = CBK_TestPosting.NewDocumentObject("BankTransfer", '20240110', Data,
		New Structure("AccountFrom, AccountTo, Amount, AmountTo", Data.Bank, Data.SecondBank, Amount, Amount));
	CBK_TestPosting.Post(Transfer);

	Return Transfer.Ref;

EndFunction

#EndRegion
