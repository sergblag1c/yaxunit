// Tests of posting of Document.ItemReceipt

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests.InTransaction()
		.Tag("Purchasing")
		.AddTestSuite("Document ItemReceipt posting. All tests")
			.Before("TurnOptionsOff").After("RestoreFunctionalOptions")
			.AddServerTest("ReceivedGoods", "Posting. Debits inventory and credits goods that are received but not billed")
			.AddServerTest("Statuses", "Posting. Received quantity of ten ordered, statuses")
				.WithParameters(8, "Order Partially Received; ThisDocument Not Yet Billed")
				.WithParameters(10, "Order Received; ThisDocument Not Yet Billed")
			.AddServerTest("UnpostingAndReposting", "Clearing the posting and posting again. Records are removed and then are the same")
			.AddServerTest("MoreThanOrdered", "Posting. Refuses to receive more than is ordered when over-receiving is off")
			.AddServerTest("UnpostingOfSoldGoods", "Clearing the posting. Refuses when the goods are already sold")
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

Procedure ReceivedGoods() Export

	Data = CBK_TestPosting.NewAccountingData();

	Receipt = NewReceipt(Data, 8);
	CBK_TestPosting.Post(Receipt);

	YAxUnit.ExpectThat(CBK_TestPosting.Transactions(Receipt.Ref, Data)).Equal("Dr Inventory 40; Cr ReceivedNotBilled 40");
	CBK_TestPosting.CheckAnalyticsMatchJournal(Receipt.Ref, Data);
	YAxUnit.ExpectThat(CBK_TestPosting.StockMovements(Receipt.Ref, Data)).Equal("Receipt Item - 0 40; Receipt Item Location 8 0");
	YAxUnit.ExpectThat(CBK_TestPosting.Records(Receipt.Ref, "InventoryShippedReceipt", "RecordType, Company, Document, Product", "Quantity, Amount", Data))
		.Equal("Receipt Vendor ThisDocument Item 8 40");
	YAxUnit.ExpectThat(CBK_TestPosting.Records(Receipt.Ref, "InformationRegister.ItemLastCosts", "Product", "Cost", Data)).Equal("Item 5");

EndProcedure

Procedure Statuses(Quantity, ExpectedStatuses) Export

	Data = CBK_TestPosting.NewAccountingData();

	Receipt = NewReceipt(Data, Quantity);
	CBK_TestPosting.Post(Receipt);

	YAxUnit.ExpectThat(CBK_TestPosting.Statuses(Receipt.Ref, Data)).Equal(ExpectedStatuses);
	YAxUnit.ExpectThat(CBK_TestPosting.Records(Receipt.Ref, "OrderedItems", "RecordType, Product, Order", "QtyOnPO", Data))
		.Equal("Expense Item Order " + Quantity);

EndProcedure

Procedure UnpostingAndReposting() Export

	Data = CBK_TestPosting.NewAccountingData();

	Receipt = NewReceipt(Data, 8);
	CBK_TestPosting.Post(Receipt);

	CBK_TestPosting.CheckUnpostingAndReposting(Receipt.Ref, Data, "BackorderingStatuses: Order - Open");

EndProcedure

Procedure MoreThanOrdered() Export

	Data = CBK_TestPosting.NewAccountingData();

	CBK_TestPosting.CheckPostingIsRefused(NewReceipt(Data, 12), "exceeds");

EndProcedure

Procedure UnpostingOfSoldGoods() Export

	Data = CBK_TestPosting.NewAccountingData();

	Receipt = NewReceipt(Data, 8);
	CBK_TestPosting.Post(Receipt);
	CBK_TestPosting.NewPostedDocument("CashSale", '20240120', Data, Data.Item, 3, 20);

	CBK_TestPosting.CheckUnpostingIsRefused(Receipt.Ref, "insufficient balance of 3");

EndProcedure

#EndRegion

#EndRegion

#Region Private

// Ten items are ordered for 5.
Function NewReceipt(Data, Quantity)

	Order = CBK_TestPosting.NewPostedDocument("PurchaseOrder", '20240105', Data, Data.Item, 10, 5, New Structure("UseIR", True));
	Data.Insert("Order", Order);

	Receipt = CBK_TestPosting.NewDocumentObject("ItemReceipt", '20240110', Data);
	CBK_TestPosting.AddLine(Receipt, Data.Item, Quantity, 5, New Structure("Order, OrderLineID", Order, Order.LineItems[0].LineID));

	Return Receipt;

EndFunction

#EndRegion
