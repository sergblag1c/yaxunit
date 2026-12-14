// Tests of filling and posting of Document.Shipment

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
		.AddTestSuite("Document Shipment filling. Sales order")
			.Before("TurnShipmentsOn").After("RestoreFunctionalOptions")
			.AddServerTest("Filling_Order", "Filling. A shipment for an order has its customer and lines. Posting ships the order")
			.AddServerTest("Filling_PartlyShippedOrder", "Filling. Takes only the quantity that is not shipped yet")
			.AddServerTest("Filling_ShippedOrder", "Filling. Refuses an order that is already shipped")
			.AddServerTest("Filling_OrderWithoutShipments", "Filling. Refuses an order that does not use shipments")
			.AddServerTest("Filling_DraftOrder", "Filling. Refuses a draft order")
	;

EndProcedure

#Region SuiteHandlers

Procedure TurnOptionsOff() Export

	CBK_TestPosting.SetFunctionalOptions();

EndProcedure

Procedure TurnShipmentsOn() Export

	CBK_TestPosting.SetFunctionalOptions("EnhancedInventoryShipping");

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

#Region Filling

Procedure Filling_Order() Export

	Data = CBK_TestPosting.NewAccountingData();

	CBK_TestPosting.NewStock(Data, Data.Item, 10, 50);
	CBK_TestPosting.AddPostedDocument(Data, "Order", "SalesOrder", '20240105', 4, 20, New Structure("UseShipment", True));
	Shipment = CBK_TestPosting.NewFilledDocument("Shipment", Data.Order, '20240110');

	YAxUnit.ExpectThat(CBK_TestPosting.AttributeValues(Shipment, "Company, ShipTo, Location, DocumentTotal", Data))
		.Equal("Customer CustomerAddress Location 80");
	YAxUnit.ExpectThat(CBK_TestPosting.Lines(Shipment, "LineItems", "Product, QtyUnits, PriceUnits, LineTotal, Order, OrderLineID", Data))
		.Equal("Item 4 20 80 Order OrderLine");

	CBK_TestPosting.Post(Shipment);
	YAxUnit.ExpectThat(CBK_TestPosting.Transactions(Shipment.Ref, Data)).Equal("Dr ShippedNotInvoiced 20; Cr Inventory 20");
	YAxUnit.ExpectThat(CBK_TestPosting.Statuses(Shipment.Ref, Data)).Equal("Order Shipped; ThisDocument Not Yet Invoiced");

EndProcedure

Procedure Filling_PartlyShippedOrder() Export

	Data = CBK_TestPosting.NewAccountingData();

	AddShippedOrder(Data, 3);
	Shipment = CBK_TestPosting.NewFilledDocument("Shipment", Data.Order, '20240110');

	YAxUnit.ExpectThat(CBK_TestPosting.Lines(Shipment, "LineItems", "Product, QtyUnits, LineTotal", Data)).Equal("Item 1 20");
	YAxUnit.ExpectThat(Shipment.DocumentTotal, "DocumentTotal").Equal(20);

	CBK_TestPosting.Post(Shipment);
	YAxUnit.ExpectThat(CBK_TestPosting.Transactions(Shipment.Ref, Data)).Equal("Dr ShippedNotInvoiced 5; Cr Inventory 5");
	YAxUnit.ExpectThat(CBK_TestPosting.Statuses(Shipment.Ref, Data)).Equal("Order Shipped; ThisDocument Not Yet Invoiced");

EndProcedure

Procedure Filling_ShippedOrder() Export

	Data = CBK_TestPosting.NewAccountingData();

	AddShippedOrder(Data, 4);

	CBK_TestPosting.CheckFillingIsRefused("Shipment", Data.Order, "cannot be generated from a shipped Sales Order");

EndProcedure

Procedure Filling_OrderWithoutShipments() Export

	Data = CBK_TestPosting.NewAccountingData();

	CBK_TestPosting.AddPostedDocument(Data, "Order", "SalesOrder", '20240105', 4, 20);

	CBK_TestPosting.CheckFillingIsRefused("Shipment", Data.Order, "the Use Shipment checkbox must be checked");

EndProcedure

Procedure Filling_DraftOrder() Export

	Data = CBK_TestPosting.NewAccountingData();

	CBK_TestPosting.AddDraft(Data, "Order", "SalesOrder", '20240105', 4, 20, New Structure("UseShipment", True));

	CBK_TestPosting.CheckFillingIsRefused("Shipment", Data.Order, "cannot be generated from a draft Sales Order");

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

// An order for four items with a shipment.
Procedure AddShippedOrder(Data, Quantity)

	CBK_TestPosting.NewStock(Data, Data.Item, 10, 50);
	CBK_TestPosting.AddPostedDocument(Data, "Order", "SalesOrder", '20240105', 4, 20, New Structure("UseShipment", True));
	CBK_TestPosting.AddPostedDocument(Data, "Shipment", "Shipment", '20240106', Quantity, 20, ,
		CBK_TestPosting.OrderLink(Data, "Order"));

EndProcedure

#EndRegion
