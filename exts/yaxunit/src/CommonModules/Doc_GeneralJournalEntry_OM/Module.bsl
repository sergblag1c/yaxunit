// Tests of posting of Document.GeneralJournalEntry

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests.InTransaction()
		.Tag("Accounting core")
		.AddTestSuite("Document GeneralJournalEntry posting. One currency")
			.Before("TurnOptionsOff").After("RestoreFunctionalOptions")
			.AddServerTest("ExpenseAndBank", "Posting. Writes the lines as they are")
			.AddServerTest("ReceivableAccount", "Posting. The entry is a document to settle on a receivable account")
			.AddServerTest("AdjustingAccrualOnly", "Posting. An adjusting entry for accrual accounting does not change the cash basis data")
			.AddServerTest("UnpostingAndReposting", "Clearing the posting and posting again. Records are removed and then are the same")
			.AddServerTest("VoidingEntry", "Posting. A voiding entry reverses the records of the voided check")
			.AddServerTest("Unbalanced", "Filling check. Refuses an entry with different debit and credit")
			.AddServerTest("NoAccountingMode", "Filling check. Refuses an entry without an accounting mode")
		.AddTestSuite("Document GeneralJournalEntry posting. Foreign currency")
			.Before("TurnMultiCurrencyOn").After("RestoreFunctionalOptions")
			.AddServerTest("ForeignCurrency", "Posting. Converts the amounts with the exchange rate of the entry")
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

Procedure ExpenseAndBank() Export

	Data = CBK_TestPosting.NewAccountingData();

	Entry = NewEntry(Data, "Expense", "Bank", 80);
	CBK_TestPosting.Post(Entry);

	YAxUnit.ExpectThat(CBK_TestPosting.Transactions(Entry.Ref, Data)).Equal("Dr Expense 80; Cr Bank 80");
	CBK_TestPosting.CheckAnalyticsMatchJournal(Entry.Ref, Data);
	YAxUnit.ExpectThat(CBK_TestPosting.Records(Entry.Ref, "BankReconciliation", "RecordType, Account", "Amount", Data)).Equal("Receipt Bank -80");
	YAxUnit.ExpectThat(CBK_TestPosting.Records(Entry.Ref, "CashFlowData", "RecordType, Account", "AmountCashBasisRC", Data))
		.Equal("Expense Bank 80; Receipt Expense 80");

EndProcedure

Procedure ReceivableAccount() Export

	Data = CBK_TestPosting.NewAccountingData();

	Entry = NewEntry(Data, "AccountsReceivable", "Income", 80);
	Entry.LineItems[0].Company = Data.Customer;
	CBK_TestPosting.Post(Entry);

	YAxUnit.ExpectThat(CBK_TestPosting.Records(Entry.Ref, "GeneralJournalAnalyticsDimensions", "RecordType, Account, Company, Document", "AmountRC", Data))
		.Equal("Expense Income - - 80; Receipt AccountsReceivable Customer ThisDocument 80");

EndProcedure

Procedure AdjustingAccrualOnly() Export

	Data = CBK_TestPosting.NewAccountingData();

	Entry = NewEntry(Data, "Expense", "Bank", 80);
	Entry.Adjusting           = True;
	Entry.CashBasisAccounting = False;
	CBK_TestPosting.Post(Entry);

	YAxUnit.ExpectThat(CBK_TestPosting.Transactions(Entry.Ref, Data)).Equal("Dr Expense 80; Cr Bank 80");
	YAxUnit.ExpectThat(CBK_TestPosting.Records(Entry.Ref, "CashFlowData", "RecordType, Account", "AmountCashBasisRC", Data)).Equal("");

EndProcedure

Procedure UnpostingAndReposting() Export

	Data = CBK_TestPosting.NewAccountingData();

	Entry = NewEntry(Data, "Expense", "Bank", 80);
	CBK_TestPosting.Post(Entry);

	CBK_TestPosting.CheckUnpostingAndReposting(Entry.Ref, Data);

EndProcedure

Procedure VoidingEntry() Export

	Data = CBK_TestPosting.NewAccountingData();

	Payment = CBK_TestPosting.NewDocumentObject("Check", '20240110', Data,
		New Structure("DocumentTotal, DocumentTotalRC, BankStatementAmount, BankStatementAmountRC", 80, 80, 80, 80));
	Line = Payment.LineItems.Add();
	Line.Account = Data.Expense;
	Line.Amount  = 80;
	CBK_TestPosting.Post(Payment);

	Entry = CBK_TestPosting.NewDocumentObject("GeneralJournalEntry", '20240120', Data,
		New Structure("AccrualAccounting, CashBasisAccounting, VoidingEntry", True, True, Payment.Ref));
	CBK_TestPosting.Post(Entry);

	YAxUnit.ExpectThat(CBK_TestPosting.Transactions(Payment.Ref, Data)).Equal("Dr Expense 80; Cr Bank 80");
	YAxUnit.ExpectThat(CBK_TestPosting.Transactions(Entry.Ref, Data)).Equal("Dr Bank 80; Cr Expense 80");

EndProcedure

Procedure Unbalanced() Export

	Data = CBK_TestPosting.NewAccountingData();

	Entry = NewEntry(Data, "Expense", "Bank", 80);
	Entry.LineItems[1].AmountCr = 70;

	CBK_TestPosting.CheckPostingIsRefused(Entry, "unbalanced");

EndProcedure

Procedure NoAccountingMode() Export

	Data = CBK_TestPosting.NewAccountingData();

	Entry = NewEntry(Data, "Expense", "Bank", 80);
	Entry.AccrualAccounting   = False;
	Entry.CashBasisAccounting = False;

	CBK_TestPosting.CheckPostingIsRefused(Entry, "Select at least one mode");

EndProcedure

#EndRegion

#Region ForeignCurrency

Procedure ForeignCurrency() Export

	Data = CBK_TestPosting.NewAccountingData();

	Currency = CBK_TestData.NewCurrency();
	Data.Insert("ForeignBank",
		CBK_TestData.NewAccount("Bank", New Structure("Description, Currency", "Foreign bank", Currency)));

	Entry = NewEntry(Data, "Expense", "ForeignBank", 80);
	Entry.Currency     = Currency;
	Entry.ExchangeRate = 2;
	CBK_TestPosting.Post(Entry);

	YAxUnit.ExpectThat(CBK_TestPosting.Records(Entry.Ref, "AccountingRegister.GeneralJournal", "RecordType, Account", "Amount, AmountRC", Data))
		.Equal("Dr Expense 0 160; Cr ForeignBank 80 160");

EndProcedure

#EndRegion

#EndRegion

#Region Private

Function NewEntry(Data, DebitAccount, CreditAccount, Amount)

	Entry = CBK_TestPosting.NewDocumentObject("GeneralJournalEntry", '20240110', Data,
		New Structure("AccrualAccounting, CashBasisAccounting", True, True));

	Line = Entry.LineItems.Add();
	Line.Account  = Data[DebitAccount];
	Line.AmountDr = Amount;

	Line = Entry.LineItems.Add();
	Line.Account  = Data[CreditAccount];
	Line.AmountCr = Amount;

	Return Entry;

EndFunction

#EndRegion
