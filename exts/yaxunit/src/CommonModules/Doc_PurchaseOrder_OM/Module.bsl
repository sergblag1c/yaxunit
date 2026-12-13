// Tests of posting of Document.PurchaseOrder

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests.InTransaction()
		.Tag("Purchasing")
		.AddTestSuite("Document PurchaseOrder posting. All tests")
			.Before("TurnOptionsOff").After("RestoreFunctionalOptions")
			.AddServerTest("OrderedItems", "Posting. Writes ordered quantities and opens the order, makes no accounting transaction")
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

Procedure OrderedItems() Export

	Data = CBK_TestPosting.NewAccountingData();

	Order = CBK_TestPosting.NewPostedDocument("PurchaseOrder", '20240110', Data, Data.Item, 10, 5);

	YAxUnit.ExpectThat(CBK_TestPosting.Records(Order, "OrderedItems", "RecordType, Product, Location, Order", "QtyOnPO, QtyOnSO", Data))
		.Equal("Receipt Item Location ThisDocument 10 0");
	YAxUnit.ExpectThat(CBK_TestPosting.Statuses(Order, Data)).Equal("ThisDocument Open");

EndProcedure

Procedure UnpostingAndReposting() Export

	Data = CBK_TestPosting.NewAccountingData();

	CBK_TestPosting.CheckUnpostingAndReposting(CBK_TestPosting.NewPostedDocument("PurchaseOrder", '20240110', Data, Data.Item, 10, 5), Data);

EndProcedure

#EndRegion

#EndRegion
