// Tests of posting of Document.Shipment

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests.InTransaction()
		.Tag("Sales")
		.AddTestSuite("Document Shipment posting. All tests")
			.Before("TurnOptionsOff").After("RestoreFunctionalOptions")
			.AddServerTest("ShippedGoods", "Posting. Moves the cost from inventory to goods that are shipped but not invoiced")
			.AddServerTest("Statuses", "Posting. Shipped quantity of four ordered, statuses")
				.WithParameters(3, "Order Partially Shipped; ThisDocument Not Yet Invoiced")
				.WithParameters(4, "Order Shipped; ThisDocument Not Yet Invoiced")
			.AddServerTest("UnpostingAndReposting", "Clearing the posting and posting again. Records are removed and then are the same")
			.AddServerTest("NotEnoughStock", "Posting. Refuses to ship more than there is in stock")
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

Procedure ShippedGoods() Export

	Data = CBK_TestPosting.NewAccountingData();

	Shipment = NewShipment(Data, 3);
	CBK_TestPosting.Post(Shipment);

	YAxUnit.ExpectThat(CBK_TestPosting.Transactions(Shipment.Ref, Data)).Equal("Dr ShippedNotInvoiced 15; Cr Inventory 15");
	CBK_TestPosting.CheckAnalyticsMatchJournal(Shipment.Ref, Data);
	YAxUnit.ExpectThat(CBK_TestPosting.StockMovements(Shipment.Ref, Data)).Equal("Expense Item - 0 15; Expense Item Location 3 0");
	YAxUnit.ExpectThat(CBK_TestPosting.Records(Shipment.Ref, "InventoryShippedReceipt", "RecordType, Company, Document, Product", "Quantity, Amount", Data))
		.Equal("Receipt Customer ThisDocument Item 3 15");

EndProcedure

Procedure Statuses(Quantity, ExpectedStatuses) Export

	Data = CBK_TestPosting.NewAccountingData();

	Shipment = NewShipment(Data, Quantity);
	CBK_TestPosting.Post(Shipment);

	YAxUnit.ExpectThat(CBK_TestPosting.Statuses(Shipment.Ref, Data)).Equal(ExpectedStatuses);
	YAxUnit.ExpectThat(CBK_TestPosting.Records(Shipment.Ref, "OrderedItems", "RecordType, Product, Order", "QtyOnSO", Data))
		.Equal("Expense Item Order " + Quantity);

EndProcedure

Procedure UnpostingAndReposting() Export

	Data = CBK_TestPosting.NewAccountingData();

	Shipment = NewShipment(Data, 3);
	CBK_TestPosting.Post(Shipment);

	CBK_TestPosting.CheckUnpostingAndReposting(Shipment.Ref, Data, "BackorderingStatuses: Order - Open");

EndProcedure

Procedure NotEnoughStock() Export

	Data = CBK_TestPosting.NewAccountingData();

	Shipment = NewShipment(Data, 4, 3);

	CBK_TestPosting.CheckPostingIsRefused(Shipment, "insufficient balance of 1");

EndProcedure

#EndRegion

#EndRegion

#Region Private

// Four items are ordered.
Function NewShipment(Data, Quantity, ItemsInStock = 10)

	CBK_TestPosting.NewStock(Data, Data.Item, ItemsInStock, ItemsInStock * 5);
	Order = CBK_TestPosting.NewPostedDocument("SalesOrder", '20240105', Data, Data.Item, 4, 20, New Structure("UseShipment", True));
	Data.Insert("Order", Order);

	Shipment = CBK_TestPosting.NewDocumentObject("Shipment", '20240110', Data);
	CBK_TestPosting.AddLine(Shipment, Data.Item, Quantity, 20, New Structure("Order, OrderLineID", Order, Order.LineItems[0].LineID));

	Return Shipment;

EndFunction

#EndRegion
