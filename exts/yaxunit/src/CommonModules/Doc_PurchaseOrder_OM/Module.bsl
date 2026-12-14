// Tests of filling and posting of Document.PurchaseOrder

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests.InTransaction()
		.Tag("Purchasing")
		.AddTestSuite("Document PurchaseOrder posting. All tests")
			.Before("TurnOptionsOff").After("RestoreFunctionalOptions")
			.AddServerTest("OrderedItems", "Posting. Writes ordered quantities and opens the order, makes no accounting transaction")
			.AddServerTest("UnpostingAndReposting", "Clearing the posting and posting again. Records are removed and then are the same")
		.AddTestSuite("Document PurchaseOrder filling. Sales order")
			.Before("TurnOptionsOff").After("RestoreFunctionalOptions")
			.AddServerTest("Filling_SalesOrder", "Filling. A purchase order has the ordered items with the last cost and no vendor")
			.AddServerTest("Filling_DropshipLines", "Filling. A dropship order has the vendor, the customer to deliver to and links to the sales order")
			.AddServerTest("Filling_OnlyDropshipLines", "Filling. Refuses a sales order that has only dropship lines")
			.AddServerTest("Filling_OrderedDropshipLines", "Filling. Refuses dropship lines that are already ordered")
			.AddServerTest("Filling_ClosedSalesOrder", "Filling. Refuses a closed sales order")
			.AddServerTest("Filling_DraftSalesOrder", "Filling. Refuses a draft sales order")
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

#Region Filling

Procedure Filling_SalesOrder() Export

	Data = CBK_TestPosting.NewAccountingData();

	CBK_TestPosting.NewStock(Data, Data.Item, 10, 50);
	CBK_TestPosting.AddPostedDocument(Data, "Order", "SalesOrder", '20240105', 4, 20);
	PurchaseOrder = CBK_TestPosting.NewFilledDocument("PurchaseOrder", Data.Order, '20240110');

	YAxUnit.ExpectThat(CBK_TestPosting.AttributeValues(PurchaseOrder, "Company, BaseDocument, DocumentTotal", Data)).Equal("- Order 20");
	YAxUnit.ExpectThat(CBK_TestPosting.Lines(PurchaseOrder, "LineItems", "Product, QtyUnits, PriceUnits, LineTotal", Data)).Equal("Item 4 5 20");

	// A user selects the vendor.
	PurchaseOrder.Company        = Data.Vendor;
	PurchaseOrder.CompanyAddress = Data.VendorAddress;
	CBK_TestPosting.Post(PurchaseOrder);
	YAxUnit.ExpectThat(CBK_TestPosting.Statuses(PurchaseOrder.Ref, Data)).Equal("ThisDocument Open");

EndProcedure

Procedure Filling_DropshipLines() Export

	Data = CBK_TestPosting.NewAccountingData();

	CBK_TestPosting.AddDropshipOrder(Data);
	PurchaseOrder = CBK_TestPosting.NewFilledDocument("PurchaseOrder", DropshipFillingData(Data), '20240110');

	YAxUnit.ExpectThat(CBK_TestPosting.AttributeValues(PurchaseOrder, "Company, Dropship, DropshipCompany, DropshipShipTo, BaseDocument", Data))
		.Equal("Vendor Yes Customer CustomerAddress Order");
	YAxUnit.ExpectThat(CBK_TestPosting.Lines(PurchaseOrder, "LineItems", "Product, QtyUnits, SalesOrder, SalesOrderLineID", Data))
		.Equal("Item 4 Order OrderLine");

	CBK_TestPosting.Post(PurchaseOrder);
	YAxUnit.ExpectThat(CBK_TestPosting.Records(PurchaseOrder.Ref, "InformationRegister.DropshipStatuses", "SalesOrder, Status", "", Data))
		.Equal("Order Ordered & Not Yet Shipped");

EndProcedure

Procedure Filling_OnlyDropshipLines() Export

	Data = CBK_TestPosting.NewAccountingData();

	CBK_TestPosting.AddDropshipOrder(Data);

	CBK_TestPosting.CheckFillingIsRefused("PurchaseOrder", Data.Order, "available for Purchase order");

EndProcedure

Procedure Filling_OrderedDropshipLines() Export

	Data = CBK_TestPosting.NewAccountingData();

	CBK_TestPosting.AddDropshipOrder(Data);
	FillingData = DropshipFillingData(Data);
	CBK_TestPosting.Post(CBK_TestPosting.NewFilledDocument("PurchaseOrder", FillingData, '20240106'));

	CBK_TestPosting.CheckFillingIsRefused("PurchaseOrder", FillingData, "available for Dropship");

EndProcedure

Procedure Filling_ClosedSalesOrder() Export

	Data = CBK_TestPosting.NewAccountingData();

	CBK_TestPosting.NewStock(Data, Data.Item, 10, 50);
	CBK_TestPosting.AddPostedDocument(Data, "Order", "SalesOrder", '20240105', 4, 20);
	CBK_TestPosting.AddPostedDocument(Data, "Invoice", "SalesInvoice", '20240106', 4, 20, ,
		CBK_TestPosting.OrderLink(Data, "Order"));

	CBK_TestPosting.CheckFillingIsRefused("PurchaseOrder", Data.Order, "cannot be generated from a closed Sales Order");

EndProcedure

Procedure Filling_DraftSalesOrder() Export

	Data = CBK_TestPosting.NewAccountingData();

	CBK_TestPosting.AddDraft(Data, "Order", "SalesOrder", '20240105', 4, 20);

	CBK_TestPosting.CheckFillingIsRefused("PurchaseOrder", Data.Order, "cannot be generated from a draft Sales Order");

EndProcedure

#EndRegion

#EndRegion

#Region Private

// The form of a sales order passes these filling values for a vendor of its dropship lines.
Function DropshipFillingData(Data)

	DropshipData = CommonUseACS.GetSalesOrderDropShipLinesAndAvailableVendors(Data.Order);

	Return New Structure("SalesOrder, DropshipLines", Data.Order, DropshipData.Lines);

EndFunction

#EndRegion
