// Tests of posting of Document.OrderClosing

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests.InTransaction()
		.Tag("Purchasing")
		.AddTestSuite("Document OrderClosing posting. All tests")
			.Before("TurnOptionsOff").After("RestoreFunctionalOptions")
			.AddServerTest("SalesOrder", "Posting. Writes off the quantity that is not shipped and closes the order")
			.AddServerTest("PurchaseOrder", "Posting. Writes off the ordered quantity and cancels an order when nothing is received")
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

Procedure SalesOrder() Export

	Data = CBK_TestPosting.NewAccountingData();

	CBK_TestPosting.NewStock(Data, Data.Item, 10, 50);
	Order = CBK_TestPosting.NewPostedDocument("SalesOrder", '20240105', Data, Data.Item, 4, 20, New Structure("UseShipment", True));
	Data.Insert("Order", Order);
	CBK_TestPosting.NewPostedDocument("Shipment", '20240110', Data, Data.Item, 3, 20, ,
		New Structure("Order, OrderLineID", Order, Order.LineItems[0].LineID));
	Closing = NewClosing(Data);

	YAxUnit.ExpectThat(CBK_TestPosting.Records(Closing, "OrderedItems", "RecordType, Product, Order", "QtyOnPO, QtyOnSO", Data)).Equal("Expense Item Order 0 1");
	YAxUnit.ExpectThat(CBK_TestPosting.Statuses(Closing, Data)).Equal("Order Closed");

EndProcedure

Procedure PurchaseOrder() Export

	Data = CBK_TestPosting.NewAccountingData();

	Data.Insert("Order", CBK_TestPosting.NewPostedDocument("PurchaseOrder", '20240105', Data, Data.Item, 10, 5));
	Closing = NewClosing(Data);

	YAxUnit.ExpectThat(CBK_TestPosting.Records(Closing, "OrderedItems", "RecordType, Product, Order", "QtyOnPO, QtyOnSO", Data)).Equal("Expense Item Order 10 0");
	YAxUnit.ExpectThat(CBK_TestPosting.Statuses(Closing, Data)).Equal("Order Cancelled");

EndProcedure

Procedure UnpostingAndReposting() Export

	Data = CBK_TestPosting.NewAccountingData();

	Data.Insert("Order", CBK_TestPosting.NewPostedDocument("SalesOrder", '20240105', Data, Data.Item, 4, 20));

	CBK_TestPosting.CheckUnpostingAndReposting(NewClosing(Data), Data);

EndProcedure

#EndRegion

#EndRegion

#Region Private

Function NewClosing(Data)

	Closing = CBK_TestPosting.NewDocumentObject("OrderClosing", '20240115', Data, New Structure("Order", Data.Order));
	CBK_TestPosting.Post(Closing);

	Return Closing.Ref;

EndFunction

#EndRegion
