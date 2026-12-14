// Tests of filling and posting of Document.GeneralJournalEntry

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
		.AddTestSuite("Document GeneralJournalEntry filling. Voiding and reversing entries")
			.Before("TurnOptionsOff").After("RestoreFunctionalOptions")
			.AddServerTest("Filling_VoidedDocument", "Filling. A voiding entry has the date of voiding and reverses the document. Document, transaction")
				.WithParameters("Check",          "Dr Bank 80; Cr Expense 80")
				.WithParameters("CashSale",       "Dr Income 80; Cr Bank 80")
				.WithParameters("CashReceipt",    "Dr AccountsReceivable 80; Cr Bank 80")
				.WithParameters("InvoicePayment", "Dr Bank 80; Cr AccountsPayable 80")
				.WithParameters("SalesInvoice",   "Dr Income 80; Cr AccountsReceivable 80")
			.AddServerTest("Filling_ReversedEntry", "Filling. A reversing entry has the opposite lines and the first day of the next month")
			.AddServerTest("Filling_ReversedAccrualEntry", "Filling. CURRENT BEHAVIOR: the reverse of an accrual entry changes the cash basis data too")
			.AddServerTest("Filling_ReversedVoidingEntry", "Filling. A reverse of a voiding entry repeats the transaction of the voided invoice")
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

#Region Filling

Procedure Filling_VoidedDocument(DocumentName, ExpectedTransactions) Export

	Data = CBK_TestPosting.NewAccountingData();

	Data.Insert("VoidedDocument", NewDocumentToVoid(Data, DocumentName));
	Entry = CBK_TestPosting.NewFilledDocument("GeneralJournalEntry",
		New Structure("BaseDocument, VoidDate", Data.VoidedDocument, '20240120'), '20240120');

	YAxUnit.ExpectThat(CBK_TestPosting.AttributeValues(Entry, "VoidingEntry, Currency, ExchangeRate", Data)).Equal("VoidedDocument Currency 1");
	YAxUnit.ExpectThat(Entry.Memo, "Memo").Contains("Voiding entry for");

	CBK_TestPosting.Post(Entry);
	YAxUnit.ExpectThat(CBK_TestPosting.Transactions(Entry.Ref, Data)).Equal(ExpectedTransactions);

EndProcedure

Procedure Filling_ReversedEntry() Export

	Data = CBK_TestPosting.NewAccountingData();

	Entry = NewEntry(Data, "Expense", "Bank", 80);
	CBK_TestPosting.Post(Entry);
	Reverse = NewReverse(Entry.Ref);

	YAxUnit.ExpectThat(CBK_TestPosting.AttributeValues(Reverse, "Date, Currency, ExchangeRate, VoidingEntry", Data)).Equal("2024-02-01 Currency 1 -");
	YAxUnit.ExpectThat(CBK_TestPosting.Lines(Reverse, "LineItems", "Account, AmountDr, AmountCr", Data)).Equal("Expense - 80; Bank 80 -");
	YAxUnit.ExpectThat(Reverse.Memo, "Memo").Contains("Reverse of");

	CBK_TestPosting.Post(Reverse);
	YAxUnit.ExpectThat(CBK_TestPosting.Transactions(Reverse.Ref, Data)).Equal("Dr Bank 80; Cr Expense 80");

EndProcedure

// The accounting modes are not copied, a new entry has both of them.
Procedure Filling_ReversedAccrualEntry() Export

	Data = CBK_TestPosting.NewAccountingData();

	Entry = NewEntry(Data, "Expense", "Bank", 80);
	Entry.Adjusting           = True;
	Entry.AccrualAccounting   = True;
	Entry.CashBasisAccounting = False;
	CBK_TestPosting.Post(Entry);
	Reverse = NewReverse(Entry.Ref);

	YAxUnit.ExpectThat(CBK_TestPosting.AttributeValues(Reverse, "Adjusting, AccrualAccounting", Data)).Equal("Yes Yes");
	YAxUnit.ExpectThat(Reverse.CashBasisAccounting, "CashBasisAccounting").Equal(True); // It must be False as in the entry.

	CBK_TestPosting.Post(Reverse);
	YAxUnit.ExpectThat(CashBasisRecords(Entry.Ref, Data), "Cash basis records of the entry").Equal("");
	YAxUnit.ExpectThat(CashBasisRecords(Reverse.Ref, Data), "Cash basis records of the reverse").Equal("Expense Expense 80; Receipt Bank 80");

EndProcedure

Procedure Filling_ReversedVoidingEntry() Export

	Data = CBK_TestPosting.NewAccountingData();

	Data.Insert("VoidedDocument", NewDocumentToVoid(Data, "SalesInvoice"));
	VoidingEntry = CBK_TestPosting.NewFilledDocument("GeneralJournalEntry",
		New Structure("BaseDocument, VoidDate", Data.VoidedDocument, '20240120'), '20240120');
	CBK_TestPosting.Post(VoidingEntry);
	Data.Insert("VoidingEntry", VoidingEntry.Ref);
	Reverse = NewReverse(Data.VoidingEntry);

	YAxUnit.ExpectThat(CBK_TestPosting.AttributeValues(Reverse, "Date, VoidingEntry, VoidingReverse", Data)).Equal("2024-02-01 VoidingEntry Yes");

	CBK_TestPosting.Post(Reverse);
	YAxUnit.ExpectThat(CBK_TestPosting.Transactions(Reverse.Ref, Data)).Equal("Dr AccountsReceivable 80; Cr Income 80");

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

// A document for 80.
Function NewDocumentToVoid(Data, DocumentName)

	If DocumentName = "SalesInvoice" Or DocumentName = "CashSale" Then
		Return CBK_TestPosting.NewPostedDocument(DocumentName, '20240106', Data, Data.Service, 1, 80);
	EndIf;

	If DocumentName = "Check" Then
		Check = CBK_TestPosting.NewDocumentObject("Check", '20240107', Data,
			New Structure("DocumentTotal, DocumentTotalRC, BankStatementAmount, BankStatementAmountRC", 80, 80, 80, 80));
		Line = Check.LineItems.Add();
		Line.Account = Data.Expense;
		Line.Amount  = 80;
		CBK_TestPosting.Post(Check);
		Return Check.Ref;
	EndIf;

	PaidDocumentName = ?(DocumentName = "CashReceipt", "SalesInvoice", "PurchaseInvoice");
	PaidDocument     = CBK_TestPosting.NewPostedDocument(PaidDocumentName, '20240106', Data, Data.Service, 1, 80);
	CBK_TestPosting.AddPayment(Data, "VoidedDocument", DocumentName, PaidDocument, 80);

	Return Data.VoidedDocument;

EndFunction

Function CashBasisRecords(Recorder, Data)

	Return CBK_TestPosting.Records(Recorder, "CashFlowData", "RecordType, Account", "AmountCashBasisRC", Data);

EndFunction

// The handler sets the date itself, so the document is not created with NewFilledDocument().
Function NewReverse(Entry)

	Reverse = Documents.GeneralJournalEntry.CreateDocument();
	Reverse.Fill(New Structure("BaseDocument", Entry));
	CBK_TestPosting.SetDateAndNumber(Reverse, Reverse.Date);

	Return Reverse;

EndFunction

#EndRegion
