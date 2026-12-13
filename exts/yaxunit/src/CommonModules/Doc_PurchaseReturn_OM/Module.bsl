// Tests of posting of Document.PurchaseReturn

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests.InTransaction()
		.Tag("Purchasing")
		.AddTestSuite("Document PurchaseReturn posting. All tests")
			.Before("TurnOptionsOff").After("RestoreFunctionalOptions")
			.AddServerTest("WithoutBill", "Posting. Return type, transaction")
				.WithParameters("Return", "Dr ReceivedNotBilled 14; Cr Inventory 10; Cr PurchaseVariance 4")
				.WithParameters("Refund", "Dr AccountsReceivable 14; Cr Inventory 10; Cr PurchaseVariance 4")
				.WithParameters("CreditMemo", "Dr AccountsPayable 14; Cr Inventory 10; Cr PurchaseVariance 4")
			.AddServerTest("ForBill", "Posting. A credit memo for a bill opens the order again")
			.AddServerTest("UnpostingAndReposting", "Clearing the posting and posting again. Records are removed and then are the same")
			.AddServerTest("NotEnoughStock", "Posting. Refuses to return more than there is in stock")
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

Procedure WithoutBill(ReturnTypeName, ExpectedTransactions) Export

	Data = CBK_TestPosting.NewAccountingData();

	CBK_TestPosting.NewStock(Data, Data.Item, 10, 50);
	PurchaseReturn = CBK_TestPosting.NewPostedDocument("PurchaseReturn", '20240120', Data, Data.Item, 2, 7,
		New Structure("ReturnType, RefundAmount, RefundAmountRC", Enums.ReturnTypes[ReturnTypeName], 14, 14));

	// The stock is written off at the average cost of 5.
	YAxUnit.ExpectThat(CBK_TestPosting.Transactions(PurchaseReturn, Data)).Equal(ExpectedTransactions);
	CBK_TestPosting.CheckAnalyticsMatchJournal(PurchaseReturn, Data);
	YAxUnit.ExpectThat(CBK_TestPosting.StockMovements(PurchaseReturn, Data)).Equal("Expense Item - 0 10; Expense Item Location 2 0");

EndProcedure

Procedure ForBill() Export

	Data = CBK_TestPosting.NewAccountingData();

	Memo = NewMemoForBill(Data);

	YAxUnit.ExpectThat(CBK_TestPosting.Transactions(Memo, Data)).Equal("Dr AccountsPayable 12; Cr Inventory 10; Cr PurchaseVariance 2");
	YAxUnit.ExpectThat(CBK_TestPosting.Records(Memo, "OrderedItems", "RecordType, Product, Order", "QtyOnPO", Data)).Equal("Receipt Item Order 2");

EndProcedure

Procedure UnpostingAndReposting() Export

	Data = CBK_TestPosting.NewAccountingData();

	CBK_TestPosting.CheckUnpostingAndReposting(NewMemoForBill(Data), Data, "BackorderingStatuses: Order - Partially Billed; Receipt - Billed");

EndProcedure

Procedure NotEnoughStock() Export

	Data = CBK_TestPosting.NewAccountingData();

	CBK_TestPosting.NewStock(Data, Data.Item, 10, 50);
	Memo = CBK_TestPosting.NewDocumentObject("PurchaseReturn", '20240120', Data, New Structure("ReturnType", Enums.ReturnTypes.CreditMemo));
	CBK_TestPosting.AddLine(Memo, Data.Item, 12, 5);

	CBK_TestPosting.CheckPostingIsRefused(Memo, "insufficient balance of 2");

EndProcedure

#EndRegion

#EndRegion

#Region Private

// Ten items are ordered, eight are received for 5 and billed for 6, two are returned.
Function NewMemoForBill(Data)

	Order       = CBK_TestPosting.NewPostedDocument("PurchaseOrder", '20240105', Data, Data.Item, 10, 5, New Structure("UseIR", True));
	OrderLineID = Order.LineItems[0].LineID;
	Receipt = CBK_TestPosting.NewPostedDocument("ItemReceipt", '20240110', Data, Data.Item, 8, 5, ,
		New Structure("Order, OrderLineID", Order, OrderLineID));
	Data.Insert("Order",   Order);
	Data.Insert("Receipt", Receipt);

	Links = New Structure("Order, OrderLineID, ItemReceipt, DeliveryLineID",
		Order, OrderLineID, Receipt, Receipt.LineItems[0].LineID);
	Links.Insert("OrderPriceUnits", 5);
	Bill = CBK_TestPosting.NewPostedDocument("PurchaseInvoice", '20240112', Data, Data.Item, 8, 6, , Links);
	Data.Insert("Bill", Bill);

	Links.Delete("OrderPriceUnits");
	Links.Insert("Invoice",       Bill);
	Links.Insert("InvoiceLineID", Bill.LineItems[0].LineID);

	Return CBK_TestPosting.NewPostedDocument("PurchaseReturn", '20240120', Data, Data.Item, 2, 6,
		New Structure("ReturnType, ParentDocument", Enums.ReturnTypes.CreditMemo, Bill), Links);

EndFunction

#EndRegion
