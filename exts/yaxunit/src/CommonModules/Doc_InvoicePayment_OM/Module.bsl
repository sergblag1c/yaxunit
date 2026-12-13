// Tests of posting of Document.InvoicePayment

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests.InTransaction()
		.Tag("Sales")
		.AddTestSuite("Document InvoicePayment posting. Payments")
			.Before("TurnOptionsOff").After("RestoreFunctionalOptions")
			.AddServerTest("PaidBill", "Posting. Debits the payable account and credits the bank")
			.AddServerTest("CashBasis", "Posting. The expense of the bill is recognized in proportion to the payment")
				.WithParameters(100)
				.WithParameters(40)
			.AddServerTest("CreditMemoDiscountAndUnapplied", "Posting. Cash, a credit memo and a discount pay a bill, the rest is unapplied")
			.AddServerTest("CashBasisOfCreditMemo", "Posting. CURRENT BEHAVIOR: pending cash basis transactions of an applied credit memo stay open")
			.AddServerTest("Prepayment", "Posting. A prepayment for an order debits the payable account")
			.AddServerTest("CustomerRefund", "Posting. Pays the refund of a sales return")
			.AddServerTest("UnpostingAndReposting", "Clearing the posting and posting again. Records are removed and then are the same")
		.AddTestSuite("Document InvoicePayment posting. Foreign currency")
			.Before("TurnMultiCurrencyOn").After("RestoreFunctionalOptions")
			.AddServerTest("ExchangeLoss", "Posting. The difference between the rates of the bill and the payment is an exchange loss")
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

#Region Payments

Procedure PaidBill() Export

	Data = CBK_TestPosting.NewAccountingData();

	Payment = NewPayment(Data, 100);

	YAxUnit.ExpectThat(CBK_TestPosting.Transactions(Payment, Data)).Equal("Dr AccountsPayable 100; Cr Bank 100");
	CBK_TestPosting.CheckAnalyticsMatchJournal(Payment, Data);
	YAxUnit.ExpectThat(CBK_TestPosting.Records(Payment, "GeneralJournalAnalyticsDimensions", "RecordType, Account, Document", "AmountRC", Data))
		.Equal("Expense Bank ThisDocument 100; Receipt AccountsPayable Bill 100");
	YAxUnit.ExpectThat(CBK_TestPosting.Records(Payment, "BankReconciliation", "RecordType, Account", "Amount", Data)).Equal("Receipt Bank -100");
	YAxUnit.ExpectThat(CBK_TestPosting.Records(Payment, "PaymentTransactionsByDocuments", "Document, Company", "Amount, PaymentAmount", Data))
		.Equal("Bill Vendor 0 100");

EndProcedure

Procedure CashBasis(Amount) Export

	Data = CBK_TestPosting.NewAccountingData();

	Payment = NewPayment(Data, Amount);

	YAxUnit.ExpectThat(CBK_TestPosting.Records(Payment, "CashBasisPendingTransactions", "RecordType, Transaction, Account", "Amount", Data))
		.Equal("Expense Bill Expense " + Amount);
	YAxUnit.ExpectThat(CBK_TestPosting.Records(Payment, "CashFlowData", "RecordType, Account", "AmountCashBasisRC", Data))
		.Equal(StrTemplate("Expense Bank %1; Receipt Expense %1", Amount));

EndProcedure

Procedure CreditMemoDiscountAndUnapplied() Export

	Data = CBK_TestPosting.NewAccountingData();

	Payment = NewPaymentWithCreditMemo(Data);

	// 75 + 30 = 90 + 15 unapplied.
	YAxUnit.ExpectThat(CBK_TestPosting.Records(Payment, "GeneralJournalAnalyticsDimensions", "RecordType, Account, Document", "AmountRC", Data))
		.Equal("Expense AccountsPayable Memo 30; Expense Bank ThisDocument 75; Expense DiscountsReceived - 10; "
			+ "Receipt AccountsPayable Bill 100; Receipt AccountsPayable ThisDocument 15");
	YAxUnit.ExpectThat(CBK_TestPosting.Records(Payment, "CashBasisUnappliedPaymentTransactions", "RecordType, Transaction, Account", "AmountRC", Data))
		.Equal("Receipt ThisDocument Expense 15");

EndProcedure

// CashReceipt writes them off: "Expense Memo ...". Here QueryText_TablePendingTransactionsPreliminary()
// takes only the paid documents and not the credits, so the memo stays in CashBasisPendingTransactions.
Procedure CashBasisOfCreditMemo() Export

	Data = CBK_TestPosting.NewAccountingData();

	Payment = NewPaymentWithCreditMemo(Data);

	YAxUnit.ExpectThat(CBK_TestPosting.Records(Payment, "CashBasisPendingTransactions", "RecordType, Transaction, Account", "Amount", Data))
		.Equal("Expense Bill Expense 100");

EndProcedure

Procedure Prepayment() Export

	Data = CBK_TestPosting.NewAccountingData();

	Order = CBK_TestPosting.NewPostedDocument("PurchaseOrder", '20240105', Data, Data.Service, 1, 100);
	Payment = CBK_TestPosting.NewDocumentObject("InvoicePayment", '20240110', Data,
		New Structure("OperationType, PurchaseOrder, CashPayment", Enums.ReceiptPaymentOperationTypes.Prepayment, Order, 60));
	CBK_TestPosting.Post(Payment);

	YAxUnit.ExpectThat(CBK_TestPosting.Transactions(Payment.Ref, Data)).Equal("Dr AccountsPayable 60; Cr Bank 60");

EndProcedure

Procedure CustomerRefund() Export

	Data = CBK_TestPosting.NewAccountingData();

	Refund = CBK_TestPosting.NewPostedDocument("SalesReturn", '20240110', Data, Data.Service, 1, 20,
		New Structure("ReturnType, RefundAmount, RefundAmountRC", Enums.ReturnTypes.Refund, 20, 20));
	Payment = CBK_TestPosting.NewDocumentObject("InvoicePayment", '20240115', Data,
		New Structure("Company, RemitTo, OperationType, Refund, CashPayment",
			Data.Customer, Data.CustomerAddress, Enums.ReceiptPaymentOperationTypes.Refund, True, 20));
	CBK_TestPosting.AddPaidDocument(Payment, Refund, 20);
	CBK_TestPosting.Post(Payment);

	YAxUnit.ExpectThat(CBK_TestPosting.Transactions(Payment.Ref, Data)).Equal("Dr AccountsPayable 20; Cr Bank 20");

EndProcedure

Procedure UnpostingAndReposting() Export

	Data = CBK_TestPosting.NewAccountingData();

	CBK_TestPosting.CheckUnpostingAndReposting(NewPayment(Data, 100), Data);

EndProcedure

#EndRegion

#Region ForeignCurrency

Procedure ExchangeLoss() Export

	Data = CBK_TestPosting.NewAccountingData();

	Currency = CBK_TestData.NewCurrency();
	Data.Insert("ForeignPayable", CBK_TestData.NewAccount("AccountsPayable",
		New Structure("Description, Currency", "Foreign payable", Currency), "Company,Document"));
	Data.Insert("ForeignBank", CBK_TestData.NewAccount("Bank", New Structure("Description, Currency", "Foreign bank", Currency)));
	Bill = CBK_TestPosting.NewPostedDocument("PurchaseInvoice", '20240110', Data, Data.Service, 1, 100,
		New Structure("Currency, ExchangeRate, APAccount", Currency, 2, Data.ForeignPayable));

	Payment = CBK_TestPosting.NewDocumentObject("InvoicePayment", '20240115', Data);
	Payment.Currency                        = Currency;
	Payment.ExchangeRate                    = 2.5;
	Payment.CashPayment                     = 100;
	Payment.CashPaymentRC                   = 250;
	Payment.BankAccount                     = Data.ForeignBank;
	Payment.BankAccountCurrency             = Currency;
	Payment.BankAccountCurrencyExchangeRate = 2.5;
	Payment.CreditedAmount                  = 100;
	Payment.CreditedAmountRC                = 250;
	CBK_TestPosting.AddPaidDocument(Payment, Bill, 100);
	CBK_TestPosting.Post(Payment);

	YAxUnit.ExpectThat(CBK_TestPosting.Records(Payment.Ref, "AccountingRegister.GeneralJournal", "RecordType, Account", "Amount, AmountRC", Data))
		.Equal("Dr ExchangeLoss 0 50; Dr ForeignPayable 100 200; Cr ForeignBank 100 250");

EndProcedure

#EndRegion

#EndRegion

#Region Private

// A payment for a bill of 100.
Function NewPayment(Data, Amount)

	Bill = CBK_TestPosting.NewPostedDocument("PurchaseInvoice", '20240110', Data, Data.Service, 1, 100);
	Data.Insert("Bill", Bill);

	Payment = CBK_TestPosting.NewDocumentObject("InvoicePayment", '20240115', Data, New Structure("CashPayment", Amount));
	CBK_TestPosting.AddPaidDocument(Payment, Bill, Amount);
	CBK_TestPosting.Post(Payment);

	Return Payment.Ref;

EndFunction

// Cash 75 and a credit memo of 30 pay 90 of a bill of 100, the discount is 10.
Function NewPaymentWithCreditMemo(Data)

	Bill = CBK_TestPosting.NewPostedDocument("PurchaseInvoice", '20240110', Data, Data.Service, 1, 100);
	Memo = CBK_TestPosting.NewPostedDocument("PurchaseReturn", '20240111', Data, Data.Service, 1, 30,
		New Structure("ReturnType", Enums.ReturnTypes.CreditMemo));
	Data.Insert("Bill", Bill);
	Data.Insert("Memo", Memo);

	Payment = CBK_TestPosting.NewDocumentObject("InvoicePayment", '20240115', Data, New Structure("CashPayment", 75));
	CBK_TestPosting.AddPaidDocument(Payment, Bill, 90, 10);
	FillPropertyValues(Payment.Credits.Add(), New Structure("Document, Payment", Memo, 30));
	CBK_TestPosting.Post(Payment);

	Return Payment.Ref;

EndFunction

#EndRegion
