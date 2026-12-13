// Tests of posting of Document.SalesReturn

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests.InTransaction()
		.Tag("Sales")
		.AddTestSuite("Document SalesReturn posting. Types of returns")
			.Before("TurnOptionsOff").After("RestoreFunctionalOptions")
			.AddServerTest("WithoutInvoice", "Posting. Return type, transaction")
				.WithParameters("Return", "Dr Inventory 5; Cr CostOfSales 5")
				.WithParameters("Refund", "Dr Income 50; Dr Inventory 5; Cr AccountsPayable 50; Cr CostOfSales 5")
				.WithParameters("CreditMemo", "Dr Income 50; Dr Inventory 5; Cr AccountsReceivable 50; Cr CostOfSales 5")
			.AddServerTest("ForInvoice", "Posting. A credit memo for an invoice returns the cost and opens the order again")
			.AddServerTest("UnpostingAndReposting", "Clearing the posting and posting again. Records are removed and then are the same")
		.AddTestSuite("Document SalesReturn posting. Sales tax")
			.Before("TurnSalesTaxOn").After("RestoreFunctionalOptions")
			.AddServerTest("SalesTax", "Posting. A credit memo decreases the collected tax")
	;

EndProcedure

#Region SuiteHandlers

Procedure TurnOptionsOff() Export

	CBK_TestPosting.SetFunctionalOptions();

EndProcedure

Procedure TurnSalesTaxOn() Export

	CBK_TestPosting.SetFunctionalOptions("SalesTaxCharging");

EndProcedure

Procedure RestoreFunctionalOptions() Export

	CBK_TestData.RestoreFunctionalOptionConstants();

EndProcedure

#EndRegion

#Region TypesOfReturns

Procedure WithoutInvoice(ReturnTypeName, ExpectedTransactions) Export

	Data = CBK_TestPosting.NewAccountingData();

	CBK_TestPosting.NewStock(Data, Data.Item, 10, 50);
	SalesReturn = CBK_TestPosting.NewDocumentObject("SalesReturn", '20240120', Data,
		New Structure("ReturnType, RefundAmount, RefundAmountRC", Enums.ReturnTypes[ReturnTypeName], 50, 50));
	CBK_TestPosting.AddLine(SalesReturn, Data.Item, 1, 20);
	CBK_TestPosting.AddLine(SalesReturn, Data.Service, 1, 30);
	CBK_TestPosting.Post(SalesReturn);

	YAxUnit.ExpectThat(CBK_TestPosting.Transactions(SalesReturn.Ref, Data)).Equal(ExpectedTransactions);
	CBK_TestPosting.CheckAnalyticsMatchJournal(SalesReturn.Ref, Data);
	YAxUnit.ExpectThat(CBK_TestPosting.StockMovements(SalesReturn.Ref, Data)).Equal("Receipt Item - 0 5; Receipt Item Location 1 0");

EndProcedure

Procedure ForInvoice() Export

	Data = CBK_TestPosting.NewAccountingData();

	Memo = NewMemoForInvoice(Data);

	YAxUnit.ExpectThat(CBK_TestPosting.Transactions(Memo, Data)).Equal("Dr Income 20; Dr Inventory 5; Cr AccountsReceivable 20; Cr CostOfSales 5");
	YAxUnit.ExpectThat(CBK_TestPosting.Records(Memo, "OrderedItems", "RecordType, Product, Order", "QtyOnSO", Data)).Equal("Receipt Item Order 1");
	YAxUnit.ExpectThat(CBK_TestPosting.Statuses(Memo, Data)).Equal("Order Partially Invoiced");

EndProcedure

Procedure UnpostingAndReposting() Export

	Data = CBK_TestPosting.NewAccountingData();

	CBK_TestPosting.CheckUnpostingAndReposting(NewMemoForInvoice(Data), Data, "BackorderingStatuses: Order - Closed");

EndProcedure

#EndRegion

#Region SalesTax

Procedure SalesTax() Export

	Data = CBK_TestPosting.NewAccountingData();

	CBK_TestPosting.NewSalesTax(Data);
	Memo = CBK_TestPosting.NewDocumentObject("SalesReturn", '20240120', Data, New Structure("ReturnType", Enums.ReturnTypes.CreditMemo));
	CBK_TestPosting.AddTaxedLine(Memo, Data, 20);
	CBK_TestPosting.Post(Memo);

	YAxUnit.ExpectThat(CBK_TestPosting.Transactions(Memo.Ref, Data)).Equal("Dr Income 20; Dr TaxPayable 2; Cr AccountsReceivable 22");
	YAxUnit.ExpectThat(CBK_TestPosting.Records(Memo.Ref, "SalesTaxCollected", "RecordType, AccountingMethod, Status", "TaxAmountRC", Data))
		.Equal("Receipt Accrual Charged -2; Receipt Cash Pending -2");

EndProcedure

#EndRegion

#EndRegion

#Region Private

// The invoice is for the whole order of four items, one item is returned.
Function NewMemoForInvoice(Data)

	CBK_TestPosting.NewStock(Data, Data.Item, 10, 50);
	Order       = CBK_TestPosting.NewPostedDocument("SalesOrder", '20240105', Data, Data.Item, 4, 20);
	OrderLineID = Order.LineItems[0].LineID;
	Invoice = CBK_TestPosting.NewPostedDocument("SalesInvoice", '20240112', Data, Data.Item, 4, 20, ,
		New Structure("Order, OrderLineID", Order, OrderLineID));
	Data.Insert("Order",   Order);
	Data.Insert("Invoice", Invoice);

	Return CBK_TestPosting.NewPostedDocument("SalesReturn", '20240120', Data, Data.Item, 1, 20,
		New Structure("ReturnType, ParentDocument", Enums.ReturnTypes.CreditMemo, Invoice),
		New Structure("Invoice, InvoiceLineID, Order, OrderLineID", Invoice, Invoice.LineItems[0].LineID, Order, OrderLineID));

EndFunction

#EndRegion
