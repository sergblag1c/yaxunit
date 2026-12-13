// Tests of posting of Document.CreditApplying

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests.InTransaction()
		.Tag("Sales")
		.AddTestSuite("Document CreditApplying posting. All tests")
			.Before("TurnOptionsOff").After("RestoreFunctionalOptions")
			.AddServerTest("CustomerCredits", "Posting. Moves an unapplied payment of a customer to an invoice")
			.AddServerTest("VendorCredits", "Posting. Moves an unapplied payment to a vendor to a bill")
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

Procedure CustomerCredits() Export

	Data = CBK_TestPosting.NewAccountingData();

	Applying = NewCustomerApplying(Data);

	YAxUnit.ExpectThat(CBK_TestPosting.Records(Applying, "GeneralJournalAnalyticsDimensions", "RecordType, Account, Document", "AmountRC", Data))
		.Equal("Expense AccountsReceivable Invoice 15; Receipt AccountsReceivable Credit 15");
	CBK_TestPosting.CheckAnalyticsMatchJournal(Applying, Data);
	YAxUnit.ExpectThat(CBK_TestPosting.Records(Applying, "CashBasisPendingTransactions", "RecordType, Transaction, Account", "Amount", Data))
		.Equal("Expense Invoice Income 15");
	YAxUnit.ExpectThat(CBK_TestPosting.Records(Applying, "CashBasisUnappliedPaymentTransactions", "RecordType, Transaction, Account", "AmountRC", Data))
		.Equal("Expense Credit Income 15");

EndProcedure

Procedure VendorCredits() Export

	Data = CBK_TestPosting.NewAccountingData();

	Payment = CBK_TestPosting.NewDocumentObject("InvoicePayment", '20240105', Data, New Structure("CashPayment", 15));
	CBK_TestPosting.Post(Payment);
	Data.Insert("Credit", Payment.Ref);
	Data.Insert("Bill",   CBK_TestPosting.NewPostedDocument("PurchaseInvoice", '20240110', Data, Data.Service, 1, 40));

	Applying = CBK_TestPosting.NewDocumentObject("CreditApplying", '20240115', Data,
		New Structure("Type, Company", Enums.CreditApplyingOperationTypes.ApplyVendorCredits, Data.Vendor));
	FillPropertyValues(Applying.PurchaseDocuments.Add(),
		New Structure("Document, Account, AppliedAmount", Data.Bill, Data.AccountsPayable, 15));
	FillPropertyValues(Applying.VendorCredits.Add(),
		New Structure("Document, Account, AppliedAmount", Data.Credit, Data.AccountsPayable, 15));
	CBK_TestPosting.Post(Applying);

	YAxUnit.ExpectThat(CBK_TestPosting.Records(Applying.Ref, "GeneralJournalAnalyticsDimensions", "RecordType, Account, Document", "AmountRC", Data))
		.Equal("Expense AccountsPayable Credit 15; Receipt AccountsPayable Bill 15");

EndProcedure

Procedure UnpostingAndReposting() Export

	Data = CBK_TestPosting.NewAccountingData();

	CBK_TestPosting.CheckUnpostingAndReposting(NewCustomerApplying(Data), Data);

EndProcedure

#EndRegion

#EndRegion

#Region Private

// An unapplied receipt of 15 is applied to an invoice of 40.
Function NewCustomerApplying(Data)

	Receipt = CBK_TestPosting.NewDocumentObject("CashReceipt", '20240105', Data, New Structure("CashPayment", 15));
	CBK_TestPosting.Post(Receipt);
	Data.Insert("Credit",  Receipt.Ref);
	Data.Insert("Invoice", CBK_TestPosting.NewPostedDocument("SalesInvoice", '20240110', Data, Data.Service, 1, 40));

	Applying = CBK_TestPosting.NewDocumentObject("CreditApplying", '20240115', Data,
		New Structure("Type, Company", Enums.CreditApplyingOperationTypes.ApplyCustomerCredits, Data.Customer));
	FillPropertyValues(Applying.SalesDocuments.Add(),
		New Structure("Document, Account, AppliedAmount", Data.Invoice, Data.AccountsReceivable, 15));
	FillPropertyValues(Applying.CustomerCredits.Add(),
		New Structure("Document, Account, AppliedAmount", Data.Credit, Data.AccountsReceivable, 15));
	CBK_TestPosting.Post(Applying);

	Return Applying.Ref;

EndFunction

#EndRegion
