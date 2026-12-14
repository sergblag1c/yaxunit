// Tests of filling and posting of Document.DropshipDelivery

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests.InTransaction()
		.Tag("Sales")
		.AddTestSuite("Document DropshipDelivery posting. All tests")
			.Before("TurnOptionsOff").After("RestoreFunctionalOptions")
			.AddServerTest("Delivery", "Posting. Debits goods that are shipped but not invoiced and credits the dropship clearing account")
			.AddServerTest("Statuses", "Posting. Completes both orders, the delivery waits for a bill and an invoice")
			.AddServerTest("BillAndInvoice", "Posting of a bill and an invoice for the delivery. Closes the clearing account and writes off the cost")
			.AddServerTest("UnpostingAndReposting", "Clearing the posting and posting again. Records are removed and then are the same")
		.AddTestSuite("Document DropshipDelivery filling. Purchase order")
			.Before("TurnOptionsOff").After("RestoreFunctionalOptions")
			.AddServerTest("Filling_PurchaseOrder", "Filling. A delivery has the customer, the vendor and links to both orders")
			.AddServerTest("Filling_DeliveredOrder", "Filling. Refuses an order that is already delivered")
			.AddServerTest("Filling_NotDropshipOrder", "Filling. Refuses a purchase order without dropship")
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

Procedure Delivery() Export

	Data = CBK_TestPosting.NewAccountingData();

	Delivery = NewDelivery(Data);

	YAxUnit.ExpectThat(CBK_TestPosting.Transactions(Delivery, Data)).Equal("Dr ShippedNotInvoiced 20; Cr DropshipClearing 20");
	CBK_TestPosting.CheckAnalyticsMatchJournal(Delivery, Data);
	YAxUnit.ExpectThat(CBK_TestPosting.Records(Delivery, "OrderedItems", "RecordType, Product, Order", "QtyOnPO, QtyOnSO", Data))
		.Equal("Expense Item PurchaseOrder 4 0; Expense Item SalesOrder 0 4");

EndProcedure

Procedure Statuses() Export

	Data = CBK_TestPosting.NewAccountingData();

	Delivery = NewDelivery(Data);

	YAxUnit.ExpectThat(CBK_TestPosting.Statuses(Delivery, Data)).Equal("PurchaseOrder Received; SalesOrder Shipped; ThisDocument Not Yet Billed; ThisDocument Not Yet Invoiced");
	YAxUnit.ExpectThat(CBK_TestPosting.Records(Delivery, "InformationRegister.DropshipStatuses", "SalesOrder, Status", "", Data)).Equal("SalesOrder Complete");

EndProcedure

Procedure BillAndInvoice() Export

	Data = CBK_TestPosting.NewAccountingData();

	Delivery = NewDelivery(Data);
	DeliveryLineID = Delivery.LineItems[0].LineID;

	BillLine = New Structure("Order, OrderLineID, ItemReceipt, DeliveryLineID", Data.PurchaseOrder, Data.PurchaseOrderLineID, Delivery, DeliveryLineID);
	BillLine.Insert("OrderPriceUnits", 5);
	BillLine.Insert("Dropship",        True);
	BillLine.Insert("Location",        Undefined);
	Bill = CBK_TestPosting.NewPostedDocument("PurchaseInvoice", '20240112', Data, Data.Item, 4, 5, , BillLine);

	InvoiceLine = New Structure("Order, OrderLineID, Shipment, DeliveryLineID", Data.SalesOrder, Data.SalesOrderLineID, Delivery, DeliveryLineID);
	InvoiceLine.Insert("Dropship", True);
	InvoiceLine.Insert("Location", Undefined);
	Invoice = CBK_TestPosting.NewPostedDocument("SalesInvoice", '20240113', Data, Data.Item, 4, 20, DropshipAttributes(Data), InvoiceLine);

	YAxUnit.ExpectThat(CBK_TestPosting.Transactions(Bill, Data)).Equal("Dr DropshipClearing 20; Cr AccountsPayable 20");
	YAxUnit.ExpectThat(CBK_TestPosting.Transactions(Invoice, Data)).Equal("Dr AccountsReceivable 80; Dr CostOfSales 20; Cr Income 80; Cr ShippedNotInvoiced 20");

EndProcedure

Procedure UnpostingAndReposting() Export

	Data = CBK_TestPosting.NewAccountingData();

	ExpectedStatuses = "BackorderingStatuses: PurchaseOrder - Open; SalesOrder - Open" + Chars.LF
		+ "DropshipStatuses: SalesOrder Ordered & Not Yet Shipped";

	CBK_TestPosting.CheckUnpostingAndReposting(NewDelivery(Data), Data, ExpectedStatuses);

EndProcedure

#EndRegion

#Region Filling

Procedure Filling_PurchaseOrder() Export

	Data = CBK_TestPosting.NewAccountingData();

	CBK_TestPosting.AddDropshipPurchaseOrder(Data);
	Delivery = CBK_TestPosting.NewFilledDocument("DropshipDelivery", Data.PurchaseOrder, '20240110');

	YAxUnit.ExpectThat(CBK_TestPosting.AttributeValues(Delivery, "Company, ShipTo, Vendor, SalesOrder, DocumentTotal", Data))
		.Equal("Customer CustomerAddress Vendor Order 20");
	YAxUnit.ExpectThat(CBK_TestPosting.Lines(Delivery, "LineItems",
			"Product, QtyUnits, PriceUnits, LineTotal, PurchaseOrder, PurchaseOrderLineID, SalesOrderLineID", Data))
		.Equal("Item 4 5 20 PurchaseOrder PurchaseOrderLine OrderLine");

	CBK_TestPosting.Post(Delivery);
	YAxUnit.ExpectThat(CBK_TestPosting.Transactions(Delivery.Ref, Data)).Equal("Dr ShippedNotInvoiced 20; Cr DropshipClearing 20");

EndProcedure

Procedure Filling_DeliveredOrder() Export

	Data = CBK_TestPosting.NewAccountingData();

	CBK_TestPosting.AddDropshipDelivery(Data);

	CBK_TestPosting.CheckFillingIsRefused("DropshipDelivery", Data.PurchaseOrder, "cannot be generated from a received Purchase Order");

EndProcedure

Procedure Filling_NotDropshipOrder() Export

	Data = CBK_TestPosting.NewAccountingData();

	CBK_TestPosting.AddPostedDocument(Data, "PurchaseOrder", "PurchaseOrder", '20240105', 10, 5);

	CBK_TestPosting.CheckFillingIsRefused("DropshipDelivery", Data.PurchaseOrder, "not marked as Dropship Purchase Order");

EndProcedure

#EndRegion

#EndRegion

#Region Private

Function DropshipAttributes(Data)

	Return New Structure("Dropship, DropshipCompany, DropshipShipTo", True, Data.Customer, Data.CustomerAddress);

EndFunction

// Four items are ordered by the customer for 20 and from the vendor for 5.
Function NewDelivery(Data)

	SalesOrder = CBK_TestPosting.NewPostedDocument("SalesOrder", '20240105', Data, Data.Item, 4, 20,
		DropshipAttributes(Data), New Structure("Dropship", True));
	Data.Insert("SalesOrder",       SalesOrder);
	Data.Insert("SalesOrderLineID", SalesOrder.LineItems[0].LineID);

	OrderAttributes = DropshipAttributes(Data);
	OrderAttributes.Insert("BaseDocument", SalesOrder);
	OrderAttributes.Insert("UseIR",        True);
	PurchaseOrder = CBK_TestPosting.NewPostedDocument("PurchaseOrder", '20240106', Data, Data.Item, 4, 5, OrderAttributes,
		New Structure("SalesOrder, SalesOrderLineID", SalesOrder, Data.SalesOrderLineID));
	Data.Insert("PurchaseOrder",       PurchaseOrder);
	Data.Insert("PurchaseOrderLineID", PurchaseOrder.LineItems[0].LineID);

	DeliveryAttributes = DropshipAttributes(Data);
	DeliveryAttributes.Insert("SalesOrder",     SalesOrder);
	DeliveryAttributes.Insert("Vendor",         Data.Vendor);
	DeliveryAttributes.Insert("VendorShipFrom", Data.VendorAddress);

	Return CBK_TestPosting.NewPostedDocument("DropshipDelivery", '20240110', Data, Data.Item, 4, 5, DeliveryAttributes,
		New Structure("PurchaseOrder, PurchaseOrderLineID, SalesOrderLineID", PurchaseOrder, Data.PurchaseOrderLineID, Data.SalesOrderLineID));

EndFunction

#EndRegion
