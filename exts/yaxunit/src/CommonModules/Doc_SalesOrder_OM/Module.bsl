// Tests of posting of Document.SalesOrder

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests.InTransaction()
		.Tag("Sales")
		.AddTestSuite("Document SalesOrder posting. All tests")
			.Before("TurnOptionsOff").After("RestoreFunctionalOptions")
			.AddServerTest("OrderedItems", "Posting. Writes ordered quantities and opens the order, makes no accounting transaction")
			.AddServerTest("UnpostingAndReposting", "Clearing the posting and posting again. Records are removed and then are the same")
			.AddServerTest("Dropship", "Posting. Writes the quantity to order from a vendor")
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

Procedure OrderedItems() Export

	Data = CBK_TestPosting.NewAccountingData();

	Order = CBK_TestPosting.NewPostedDocument("SalesOrder", '20240110', Data, Data.Item, 4, 20);

	YAxUnit.ExpectThat(CBK_TestPosting.Records(Order, "OrderedItems", "RecordType, Product, Location, Order", "QtyOnPO, QtyOnSO", Data))
		.Equal("Receipt Item Location ThisDocument 0 4");
	YAxUnit.ExpectThat(CBK_TestPosting.Records(Order, "OrderTransactions", "RecordType, Order", "Amount", Data)).Equal("Receipt ThisDocument 80");
	YAxUnit.ExpectThat(CBK_TestPosting.Statuses(Order, Data)).Equal("ThisDocument Open");

EndProcedure

Procedure UnpostingAndReposting() Export

	Data = CBK_TestPosting.NewAccountingData();

	CBK_TestPosting.CheckUnpostingAndReposting(CBK_TestPosting.NewPostedDocument("SalesOrder", '20240110', Data, Data.Item, 4, 20), Data);

EndProcedure

Procedure Dropship() Export

	Data = CBK_TestPosting.NewAccountingData();

	Order = CBK_TestPosting.NewPostedDocument("SalesOrder", '20240110', Data, Data.Item, 4, 20,
		New Structure("Dropship, DropshipCompany, DropshipShipTo", True, Data.Customer, Data.CustomerAddress),
		New Structure("Dropship", True));

	YAxUnit.ExpectThat(CBK_TestPosting.Records(Order, "DropshipOrderItems", "RecordType, SalesOrder, Product", "Quantity", Data))
		.Equal("Receipt ThisDocument Item 4");
	YAxUnit.ExpectThat(CBK_TestPosting.Records(Order, "InformationRegister.DropshipStatuses", "SalesOrder, Status", "", Data)).Equal("ThisDocument Open");

EndProcedure

#EndRegion

#EndRegion
