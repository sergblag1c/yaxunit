// Tests of posting of Document.CashReceipt

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests.InTransaction()
		.Tag("Sales")
		.AddTestSuite("Document CashReceipt posting. Payments")
			.Before("TurnOptionsOff").After("RestoreFunctionalOptions")
			.AddServerTest("PaidInvoice", "Posting. Debits the bank and credits the receivable account")
			.AddServerTest("CashBasis", "Posting. The income of the invoice is recognized in proportion to the payment")
				.WithParameters(100)
				.WithParameters(40)
			.AddServerTest("CreditMemoDiscountAndUnapplied", "Posting. Cash, a credit memo and a discount pay an invoice, the rest is unapplied")
			.AddServerTest("Prepayment", "Posting. A prepayment for an order is written to the balance of the order")
			.AddServerTest("VendorRefund", "Posting. Receives the refund of a purchase return")
			.AddServerTest("UnpostingAndReposting", "Clearing the posting and posting again. Records are removed and then are the same")
		.AddTestSuite("Document CashReceipt posting. Sales tax")
			.Before("TurnSalesTaxOn").After("RestoreFunctionalOptions")
			.AddServerTest("SalesTax", "Posting. A partial payment makes a part of the pending tax charged")
			.AddServerTest("SalesTaxOwed", "Posting. CURRENT BEHAVIOR: the obsolete register gets the whole tax 10 when a half of 110 is paid. Payment, tax")
				.WithParameters(33, 3)
				.WithParameters(55, 10)
				.WithParameters(110, 10)
		.AddTestSuite("Document CashReceipt posting. Foreign currency")
			.Before("TurnMultiCurrencyOn").After("RestoreFunctionalOptions")
			.AddServerTest("ExchangeGain", "Posting. The difference between the rates of the invoice and the payment is an exchange gain")
	;

EndProcedure

#Region SuiteHandlers

Procedure TurnOptionsOff() Export

	CBK_TestPosting.SetFunctionalOptions();

EndProcedure

Procedure TurnSalesTaxOn() Export

	CBK_TestPosting.SetFunctionalOptions("SalesTaxCharging");

EndProcedure

Procedure TurnMultiCurrencyOn() Export

	CBK_TestPosting.SetFunctionalOptions("MultiCurrency");

EndProcedure

Procedure RestoreFunctionalOptions() Export

	CBK_TestData.RestoreFunctionalOptionConstants();

EndProcedure

#EndRegion

#Region Payments

Procedure PaidInvoice() Export

	Data = CBK_TestPosting.NewAccountingData();

	Receipt = NewReceipt(Data, 100);

	YAxUnit.ExpectThat(CBK_TestPosting.Transactions(Receipt, Data)).Equal("Dr Bank 100; Cr AccountsReceivable 100");
	CBK_TestPosting.CheckAnalyticsMatchJournal(Receipt, Data);
	YAxUnit.ExpectThat(CBK_TestPosting.Records(Receipt, "GeneralJournalAnalyticsDimensions", "RecordType, Account, Document", "AmountRC", Data))
		.Equal("Expense AccountsReceivable Invoice 100; Receipt Bank ThisDocument 100");
	YAxUnit.ExpectThat(CBK_TestPosting.Records(Receipt, "BankReconciliation", "RecordType, Account", "Amount", Data)).Equal("Receipt Bank 100");
	YAxUnit.ExpectThat(CBK_TestPosting.Records(Receipt, "PaymentTransactionsByDocuments", "Document, Company", "Amount, PaymentAmount", Data))
		.Equal("Invoice Customer 0 100");

EndProcedure

Procedure CashBasis(Payment) Export

	Data = CBK_TestPosting.NewAccountingData();

	Receipt = NewReceipt(Data, Payment);

	YAxUnit.ExpectThat(CBK_TestPosting.Records(Receipt, "CashBasisPendingTransactions", "RecordType, Transaction, Account", "Amount", Data))
		.Equal("Expense Invoice Income " + Payment);
	YAxUnit.ExpectThat(CBK_TestPosting.Records(Receipt, "CashFlowData", "RecordType, Account", "AmountCashBasisRC", Data))
		.Equal(StrTemplate("Expense Income %1; Receipt Bank %1", Payment));

EndProcedure

Procedure CreditMemoDiscountAndUnapplied() Export

	Data = CBK_TestPosting.NewAccountingData();

	Invoice = CBK_TestPosting.NewPostedDocument("SalesInvoice", '20240110', Data, Data.Service, 1, 100);
	Memo    = CBK_TestPosting.NewPostedDocument("SalesReturn", '20240111', Data, Data.Service, 1, 30,
		New Structure("ReturnType", Enums.ReturnTypes.CreditMemo));
	Data.Insert("Invoice", Invoice);
	Data.Insert("Memo",    Memo);

	Receipt = CBK_TestPosting.NewDocumentObject("CashReceipt", '20240115', Data, New Structure("CashPayment", 75));
	CBK_TestPosting.AddPaidDocument(Receipt, Invoice, 90, 10);
	FillPropertyValues(Receipt.CreditMemos.Add(), New Structure("Document, Payment", Memo, 30));
	CBK_TestPosting.Post(Receipt);

	// 75 + 30 = 90 + 15 unapplied.
	YAxUnit.ExpectThat(CBK_TestPosting.Records(Receipt.Ref, "GeneralJournalAnalyticsDimensions", "RecordType, Account, Document", "AmountRC", Data))
		.Equal("Expense AccountsReceivable Invoice 100; Expense AccountsReceivable ThisDocument 15; "
			+ "Receipt AccountsReceivable Memo 30; Receipt Bank ThisDocument 75; Receipt Discounts - 10");
	YAxUnit.ExpectThat(CBK_TestPosting.Records(Receipt.Ref, "CashBasisPendingTransactions", "RecordType, Transaction, Account", "Amount", Data))
		.Equal("Expense Invoice Income 100; Expense Memo Income 30");
	YAxUnit.ExpectThat(CBK_TestPosting.Records(Receipt.Ref, "CashBasisUnappliedPaymentTransactions", "RecordType, Transaction, Account", "AmountRC", Data))
		.Equal("Receipt ThisDocument Income 15");

EndProcedure

Procedure Prepayment() Export

	Data = CBK_TestPosting.NewAccountingData();

	Order = CBK_TestPosting.NewPostedDocument("SalesOrder", '20240105', Data, Data.Service, 1, 100);
	Data.Insert("Order", Order);
	Receipt = CBK_TestPosting.NewDocumentObject("CashReceipt", '20240110', Data,
		New Structure("OperationType, SalesOrder, CashPayment", Enums.ReceiptPaymentOperationTypes.Prepayment, Order, 60));
	CBK_TestPosting.Post(Receipt);

	YAxUnit.ExpectThat(CBK_TestPosting.Transactions(Receipt.Ref, Data)).Equal("Dr Bank 60; Cr AccountsReceivable 60");
	YAxUnit.ExpectThat(CBK_TestPosting.Records(Receipt.Ref, "OrderTransactions", "RecordType, Order", "Amount", Data)).Equal("Expense Order 60");

EndProcedure

Procedure VendorRefund() Export

	Data = CBK_TestPosting.NewAccountingData();

	CBK_TestPosting.NewStock(Data, Data.Item, 10, 50);
	Refund = CBK_TestPosting.NewPostedDocument("PurchaseReturn", '20240110', Data, Data.Item, 2, 7,
		New Structure("ReturnType, RefundAmount, RefundAmountRC", Enums.ReturnTypes.Refund, 14, 14));
	Receipt = CBK_TestPosting.NewDocumentObject("CashReceipt", '20240115', Data,
		New Structure("Company, OperationType, CashPayment", Data.Vendor, Enums.ReceiptPaymentOperationTypes.Refund, 14));
	CBK_TestPosting.AddPaidDocument(Receipt, Refund, 14);
	CBK_TestPosting.Post(Receipt);

	YAxUnit.ExpectThat(CBK_TestPosting.Transactions(Receipt.Ref, Data)).Equal("Dr Bank 14; Cr AccountsReceivable 14");

EndProcedure

Procedure UnpostingAndReposting() Export

	Data = CBK_TestPosting.NewAccountingData();

	CBK_TestPosting.CheckUnpostingAndReposting(NewReceipt(Data, 100), Data);

EndProcedure

#EndRegion

#Region SalesTax

Procedure SalesTax() Export

	Data = CBK_TestPosting.NewAccountingData();

	Receipt = NewReceiptOfTaxedInvoice(Data, 55);

	YAxUnit.ExpectThat(CBK_TestPosting.Records(Receipt, "SalesTaxCollected", "RecordType, AccountingMethod, ChargeDocument, Status", "TaxAmountRC", Data))
		.Equal("Expense Cash Invoice Pending 5; Receipt Cash Invoice Charged 5");

EndProcedure

// The balance of the invoice is read after the records of the receipt are written, so the payment is
// subtracted twice and a payment of a half or more is taken for the last one. Must be 5 for the payment of 55.
// See AddSalesTaxOwedRecords() in the manager module of CashReceipt.
Procedure SalesTaxOwed(Payment, ExpectedTax) Export

	Data = CBK_TestPosting.NewAccountingData();

	Receipt = NewReceiptOfTaxedInvoice(Data, Payment);

	YAxUnit.ExpectThat(CBK_TestPosting.Records(Receipt, "SalesTaxOwed", "RecordType, ChargeType, Agency", "TaxPayable", Data))
		.Equal("Receipt Cash Agency " + ExpectedTax);

EndProcedure

#EndRegion

#Region ForeignCurrency

Procedure ExchangeGain() Export

	Data = CBK_TestPosting.NewAccountingData();

	Currency = CBK_TestData.NewCurrency();
	Data.Insert("ForeignReceivable", CBK_TestData.NewAccount("AccountsReceivable",
		New Structure("Description, Currency", "Foreign receivable", Currency), "Company,Document"));
	Invoice = CBK_TestPosting.NewPostedDocument("SalesInvoice", '20240110', Data, Data.Service, 1, 100,
		New Structure("Currency, ExchangeRate, ARAccount", Currency, 2, Data.ForeignReceivable));

	Receipt = CBK_TestPosting.NewDocumentObject("CashReceipt", '20240115', Data,
		New Structure("Currency, ExchangeRate, CrossExchangeRate, ARAccount, CashPayment", Currency, 2.5, 2.5, Data.ForeignReceivable, 100));
	CBK_TestPosting.AddPaidDocument(Receipt, Invoice, 100);
	CBK_TestPosting.Post(Receipt);

	YAxUnit.ExpectThat(CBK_TestPosting.Records(Receipt.Ref, "AccountingRegister.GeneralJournal", "RecordType, Account", "Amount, AmountRC", Data))
		.Equal("Dr Bank 250 250; Cr ExchangeLoss 0 50; Cr ForeignReceivable 100 200");

EndProcedure

#EndRegion

#EndRegion

#Region Private

// A receipt for an invoice of 100.
Function NewReceipt(Data, Payment)

	Data.Insert("Invoice", CBK_TestPosting.NewPostedDocument("SalesInvoice", '20240110', Data, Data.Service, 1, 100));

	Return NewReceiptOfInvoice(Data, Payment);

EndFunction

// A receipt for an invoice of 100 plus a tax of 10.
Function NewReceiptOfTaxedInvoice(Data, Payment)

	CBK_TestPosting.NewSalesTax(Data);
	Invoice = CBK_TestPosting.NewDocumentObject("SalesInvoice", '20240110', Data);
	CBK_TestPosting.AddTaxedLine(Invoice, Data, 100);
	CBK_TestPosting.Post(Invoice);
	Data.Insert("Invoice", Invoice.Ref);

	Return NewReceiptOfInvoice(Data, Payment);

EndFunction

Function NewReceiptOfInvoice(Data, Payment)

	Receipt = CBK_TestPosting.NewDocumentObject("CashReceipt", '20240115', Data, New Structure("CashPayment", Payment));
	CBK_TestPosting.AddPaidDocument(Receipt, Data.Invoice, Payment);
	CBK_TestPosting.Post(Receipt);

	Return Receipt.Ref;

EndFunction

#EndRegion
