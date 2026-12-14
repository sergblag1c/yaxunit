// Tests of filling and posting of Document.SalesOrder

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests.InTransaction()
		.Tag("Sales")
		.AddTestSuite("Document SalesOrder posting. All tests")
			.Before("TurnOptionsOff").After("RestoreFunctionalOptions")
			.AddServerTest("OrderedItems", "Posting. Writes ordered quantities and opens the order, makes no accounting transaction")
			.AddServerTest("UnpostingAndReposting", "Clearing the posting and posting again. Records are removed and then are the same")
			.AddServerTest("Dropship", "Posting. Writes the quantity to order from a vendor")
		.AddTestSuite("Document SalesOrder filling. Quote")
			.Before("TurnOptionsOff").After("RestoreFunctionalOptions")
			.AddServerTest("Filling_Quote", "Filling. An order for a quote has its customer, lines and totals. Posting opens the order")
			.AddServerTest("Filling_PartlyOrderedQuote", "Filling. CURRENT BEHAVIOR: only the rest of the lines is copied, but the totals are of the whole quote")
			.AddServerTest("Filling_OrderedQuote", "Filling. Refuses a quote that is already ordered")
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

#Region Filling

Procedure Filling_Quote() Export

	Data = CBK_TestPosting.NewAccountingData();

	CBK_TestPosting.AddDraft(Data, "Quote", "Quote", '20240103', 4, 20);
	Order = CBK_TestPosting.NewFilledDocument("SalesOrder", Data.Quote, '20240110');

	YAxUnit.ExpectThat(CBK_TestPosting.AttributeValues(Order, "Company, ShipTo, Location, BaseDocument, DocumentTotal", Data))
		.Equal("Customer CustomerAddress Location Quote 80");
	YAxUnit.ExpectThat(CBK_TestPosting.Lines(Order, "LineItems", "Product, QtyUnits, PriceUnits, LineTotal", Data)).Equal("Item 4 20 80");
	YAxUnit.ExpectThat(Order.LineItems[0].LineID, "LineID").Filled().NotEqual(Data.QuoteLine);

	CBK_TestPosting.Post(Order);
	YAxUnit.ExpectThat(CBK_TestPosting.Statuses(Order.Ref, Data)).Equal("ThisDocument Open");

EndProcedure

Procedure Filling_PartlyOrderedQuote() Export

	Data = CBK_TestPosting.NewAccountingData();

	CBK_TestPosting.AddDraft(Data, "Quote", "Quote", '20240103', 4, 20);
	OrderOneItem(Data.Quote);
	Order = CBK_TestPosting.NewFilledDocument("SalesOrder", Data.Quote, '20240110');

	YAxUnit.ExpectThat(CBK_TestPosting.Lines(Order, "LineItems", "Product, QtyUnits, PriceUnits, LineTotal", Data)).Equal("Item 3 20 60");
	YAxUnit.ExpectThat(CBK_TestPosting.AttributeValues(Order, "LineSubtotal, DocumentTotal", Data)).Equal("80 80"); // It must be 60.

EndProcedure

Procedure Filling_OrderedQuote() Export

	Data = CBK_TestPosting.NewAccountingData();

	CBK_TestPosting.AddDraft(Data, "Quote", "Quote", '20240103', 4, 20);
	CBK_TestPosting.Post(CBK_TestPosting.NewFilledDocument("SalesOrder", Data.Quote, '20240105'));

	CBK_TestPosting.CheckFillingIsRefused("SalesOrder", Data.Quote, "is already closed");

EndProcedure

#EndRegion

#EndRegion

#Region Private

Procedure OrderOneItem(Quote)

	Order = CBK_TestPosting.NewFilledDocument("SalesOrder", Quote, '20240105');
	Order.LineItems[0].QtyUnits  = 1;
	Order.LineItems[0].QtyUM     = 1;
	Order.LineItems[0].LineTotal = 20;
	CBK_TestPosting.SetTotals(Order);
	CBK_TestPosting.Post(Order);

EndProcedure

#EndRegion
