// Tests of filling and posting of Document.InvoicePayment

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
		.AddTestSuite("Document InvoicePayment filling. Bills and prepayments to vendors")
			.Before("TurnOptionsOff").After("RestoreFunctionalOptions")
			.AddServerTest("Filling_Bill", "Filling. A payment has the vendor and the bill. After the user enters the amount it is posted")
			.AddServerTest("Filling_PartlyPaidBill", "Filling. Takes only the balance of a bill")
			.AddServerTest("Filling_PurchaseOrder", "Filling. A prepayment has the order and its total")
			.AddServerTest("Filling_PartlyPrepaidOrder", "Filling. Takes only the amount of an order that is not prepaid yet")
			.AddServerTest("Filling_PrepaymentsTurnedOff", "Filling. A payment for a purchase order is empty when prepayments are turned off")
		.AddTestSuite("Document InvoicePayment filling. Refunds to customers")
			.Before("TurnOptionsOff").After("RestoreFunctionalOptions")
			.AddServerTest("Filling_CustomerRefund", "Filling. Pays the refund of a sales return")
			.AddServerTest("Filling_PrepaidSalesOrder", "Filling. Returns the prepayment of a sales order")
			.AddServerTest("Filling_CustomerPrepayment", "Filling. Returns the prepayment received with a cash receipt")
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

#Region Filling

Procedure Filling_Bill() Export

	Data = CBK_TestPosting.NewAccountingData();

	CBK_TestPosting.AddPostedDocument(Data, "Bill", "PurchaseInvoice", '20240106', 10, 5);
	Payment = CBK_TestPosting.NewFilledDocument("InvoicePayment", Data.Bill, '20240110');

	YAxUnit.ExpectThat(Payment.OperationType, "OperationType").Equal(Enums.ReceiptPaymentOperationTypes.Payment);
	YAxUnit.ExpectThat(CBK_TestPosting.AttributeValues(Payment, "Company, RemitTo, BankAccount, AmountApplied, UnappliedPayment, CashPayment", Data))
		.Equal("Vendor VendorAddress Bank 50 -50 -");
	YAxUnit.ExpectThat(CBK_TestPosting.Lines(Payment, "LineItems", "Document, Account, Payment", Data)).Equal("Bill AccountsPayable 50");

	PostWithAmount(Payment, 50);
	YAxUnit.ExpectThat(CBK_TestPosting.Transactions(Payment.Ref, Data)).Equal("Dr AccountsPayable 50; Cr Bank 50");

EndProcedure

Procedure Filling_PartlyPaidBill() Export

	Data = CBK_TestPosting.NewAccountingData();

	CBK_TestPosting.AddPostedDocument(Data, "Bill", "PurchaseInvoice", '20240106', 10, 5);
	CBK_TestPosting.AddPayment(Data, "FirstPayment", "InvoicePayment", Data.Bill, 20);
	Payment = CBK_TestPosting.NewFilledDocument("InvoicePayment", Data.Bill, '20240110');

	YAxUnit.ExpectThat(CBK_TestPosting.Lines(Payment, "LineItems", "Document, Account, Payment", Data)).Equal("Bill AccountsPayable 30");

	PostWithAmount(Payment, 30);
	YAxUnit.ExpectThat(CBK_TestPosting.Transactions(Payment.Ref, Data)).Equal("Dr AccountsPayable 30; Cr Bank 30");

EndProcedure

Procedure Filling_PurchaseOrder() Export

	Data = CBK_TestPosting.NewAccountingData();

	CBK_TestData.SetConstant("UsePOPrepayment", True);
	CBK_TestPosting.AddPostedDocument(Data, "Order", "PurchaseOrder", '20240105', 10, 5);
	Payment = CBK_TestPosting.NewFilledDocument("InvoicePayment", Data.Order, '20240110');

	YAxUnit.ExpectThat(Payment.OperationType, "OperationType").Equal(Enums.ReceiptPaymentOperationTypes.Prepayment);
	YAxUnit.ExpectThat(CBK_TestPosting.AttributeValues(Payment, "Company, PurchaseOrder, CashPayment", Data)).Equal("Vendor Order 50");

	PostWithAmount(Payment, 50);
	YAxUnit.ExpectThat(CBK_TestPosting.Transactions(Payment.Ref, Data)).Equal("Dr VendorPrepayments 50; Cr Bank 50");

EndProcedure

Procedure Filling_PartlyPrepaidOrder() Export

	Data = CBK_TestPosting.NewAccountingData();

	CBK_TestPosting.AddPostedDocument(Data, "Order", "PurchaseOrder", '20240105', 10, 5);
	CBK_TestPosting.AddPrepayment(Data, "Prepayment", "Order", 30);
	Payment = CBK_TestPosting.NewFilledDocument("InvoicePayment", Data.Order, '20240110');

	YAxUnit.ExpectThat(CBK_TestPosting.AttributeValues(Payment, "PurchaseOrder, CashPayment", Data)).Equal("Order 20");

EndProcedure

Procedure Filling_PrepaymentsTurnedOff() Export

	Data = CBK_TestPosting.NewAccountingData();

	CBK_TestPosting.AddPostedDocument(Data, "Order", "PurchaseOrder", '20240105', 10, 5);
	Payment = CBK_TestPosting.NewFilledDocument("InvoicePayment", Data.Order, '20240110');

	YAxUnit.ExpectThat(CBK_TestPosting.AttributeValues(Payment, "Company, PurchaseOrder, CashPayment", Data)).Equal("- - -");
	YAxUnit.ExpectThat(Payment.LineItems.Count(), "Number of lines").Equal(0);

EndProcedure

Procedure Filling_CustomerRefund() Export

	Data = CBK_TestPosting.NewAccountingData();

	SalesReturn = CBK_TestPosting.NewDocumentObject("SalesReturn", '20240106', Data,
		New Structure("ReturnType, RefundAccount, RefundAmount, RefundAmountRC", Enums.ReturnTypes.Refund, Data.SalesReturns, 100, 100));
	CBK_TestPosting.AddLine(SalesReturn, Data.Service, 1, 100);
	CBK_TestPosting.Post(SalesReturn);
	Data.Insert("Return", SalesReturn.Ref);

	CheckRefund("Return", "Return AccountsPayable 100", 100, "Dr AccountsPayable 100; Cr Bank 100", Data);

EndProcedure

Procedure Filling_PrepaidSalesOrder() Export

	Data = CBK_TestPosting.NewAccountingData();

	CBK_TestPosting.AddPostedDocument(Data, "Order", "SalesOrder", '20240105', 4, 20);
	CBK_TestPosting.AddPrepayment(Data, "Prepayment", "Order", 80);

	CheckRefund("Order", "Prepayment CustomerPrepayments 80", 80, "Dr CustomerPrepayments 80; Cr Bank 80", Data);

EndProcedure

Procedure Filling_CustomerPrepayment() Export

	Data = CBK_TestPosting.NewAccountingData();

	CBK_TestPosting.AddPostedDocument(Data, "Order", "SalesOrder", '20240105', 4, 20);
	CBK_TestPosting.AddPrepayment(Data, "Prepayment", "Order", 80);

	CheckRefund("Prepayment", "Prepayment CustomerPrepayments 80", 80, "Dr CustomerPrepayments 80; Cr Bank 80", Data);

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

// A user enters the amount and the method of a payment, then the form recalculates the totals.
Procedure PostWithAmount(Payment, Amount)

	Payment.CashPayment   = Amount;
	Payment.PaymentMethod = Catalogs.PaymentMethods.Cash;
	PaymentDocumentMethods.RecalculateTotals(Payment);

	CBK_TestPosting.Post(Payment);

EndProcedure

Procedure CheckRefund(BasisName, ExpectedLines, Amount, ExpectedTransactions, Data)

	Payment = CBK_TestPosting.NewFilledDocument("InvoicePayment", Data[BasisName], '20240110');

	YAxUnit.ExpectThat(Payment.Refund, "Refund").Equal(True);
	YAxUnit.ExpectThat(Payment.Company, "Company").Equal(Data.Customer);
	YAxUnit.ExpectThat(CBK_TestPosting.Lines(Payment, "LineItems", "Document, Account, Payment", Data)).Equal(ExpectedLines);

	PostWithAmount(Payment, Amount);
	YAxUnit.ExpectThat(CBK_TestPosting.Transactions(Payment.Ref, Data)).Equal(ExpectedTransactions);

EndProcedure

#EndRegion
