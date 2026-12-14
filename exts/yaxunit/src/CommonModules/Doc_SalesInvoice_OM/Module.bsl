// Tests of filling and posting of Document.SalesInvoice

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests.InTransaction()
		.Tag("Sales")
		.AddTestSuite("Document SalesInvoice posting. Amounts and stock")
			.Before("TurnOptionsOff").After("RestoreFunctionalOptions")
			.AddServerTest("ProductServiceAndShipping", "Posting. Debits the receivable account, credits income and writes off the cost")
			.AddServerTest("CashBasis", "Posting. The income waits for a payment in the cash basis")
			.AddServerTest("Discount", "Posting. Debits the discounts account")
			.AddServerTest("NotBaseUnit", "Posting. Writes off the stock in base units")
			.AddServerTest("UnpostingAndReposting", "Clearing the posting and posting again. Records are removed and then are the same")
			.AddServerTest("ChangedDate", "Reposting. Records move to the new date")
			.AddServerTest("NotEnoughStock", "Posting. Refuses to sell more than there is in stock")
		.AddTestSuite("Document SalesInvoice posting. Orders")
			.Before("TurnOptionsOff").After("RestoreFunctionalOptions")
			.AddServerTest("WholeOrder", "Posting. An invoice for the whole order closes it")
			.AddServerTest("UnpostingOfOrderInvoice", "Clearing the posting and posting again. The order is open and then closed again")
		.AddTestSuite("Document SalesInvoice posting. Shipments")
			.Before("TurnShipmentsOn").After("RestoreFunctionalOptions")
			.AddServerTest("ShippedGoods", "Posting. An invoice for a shipment writes off goods that are shipped but not invoiced")
			.AddServerTest("MoreThanShipped", "Posting. Refuses to invoice more than is shipped")
		.AddTestSuite("Document SalesInvoice posting. Sales tax")
			.Before("TurnSalesTaxOn").After("RestoreFunctionalOptions")
			.AddServerTest("SalesTax", "Posting. Credits the tax payable account. In the cash basis the tax waits for a payment")
		.AddTestSuite("Document SalesInvoice posting. Foreign currency")
			.Before("TurnMultiCurrencyOn").After("RestoreFunctionalOptions")
			.AddServerTest("ForeignCurrency", "Posting. The receivable is in the currency of the invoice, the income is converted")
		.AddTestSuite("Document SalesInvoice filling. Quote and sales order")
			.Before("TurnOptionsOff").After("RestoreFunctionalOptions")
			.AddServerTest("Filling_Quote", "Filling. An invoice for a quote has its customer, lines and totals")
			.AddServerTest("Filling_OrderedQuote", "Filling. Refuses a quote that is already ordered")
			.AddServerTest("Filling_Order", "Filling. An invoice for an order has its customer and lines. Posting closes the order")
			.AddServerTest("Filling_PartlyInvoicedOrder", "Filling. Takes only the quantity that is not invoiced yet")
			.AddServerTest("Filling_ClosedOrder", "Filling. Refuses a closed order")
			.AddServerTest("Filling_DraftOrder", "Filling. Refuses a draft order")
		.AddTestSuite("Document SalesInvoice filling. Shipments")
			.Before("TurnShipmentsOn").After("RestoreFunctionalOptions")
			.AddServerTest("Filling_Shipment", "Filling. An invoice for a shipment has the shipped lines. Posting closes the shipment")
			.AddServerTest("Filling_OrderWithShipments", "Filling. An invoice for an order that uses shipments has the lines of all its shipments")
			.AddServerTest("Filling_OrderNotShipped", "Filling. Refuses an order that uses shipments and is not shipped")
			.AddServerTest("Filling_InvoicedShipment", "Filling. Refuses a shipment that is already invoiced")
		.AddTestSuite("Document SalesInvoice filling. Dropship delivery and time")
			.Before("TurnOptionsOff").After("RestoreFunctionalOptions")
			.AddServerTest("Filling_DropshipDelivery", "Filling. An invoice for a dropship delivery has the sale price and the customer")
			.AddServerTest("Filling_TimeTrack", "Filling. An invoice for a time entry has the service, hours and the hourly price")
			.AddServerTest("FillSalesInvoiceFromTimeTrack", "FillSalesInvoiceFromTimeTrack. Two time entries make two lines of one invoice")
	;

EndProcedure

#Region SuiteHandlers

Procedure TurnOptionsOff() Export

	CBK_TestPosting.SetFunctionalOptions();

EndProcedure

Procedure TurnShipmentsOn() Export

	CBK_TestPosting.SetFunctionalOptions("EnhancedInventoryShipping");

EndProcedure

Procedure TurnSalesTaxOn() Export

	CBK_TestPosting.SetFunctionalOptions("SalesTaxCharging");

EndProcedure

Procedure TurnMultiCurrencyOn() Export

	CBK_TestPosting.SetFunctionalOptions("MultiCurrency");

EndProcedure

Procedure RestoreFunctionalOptions() Export

	CBK_TestData.RestoreFunctionalOptionConstants();

EndProcedure

#EndRegion

#Region AmountsAndStock

Procedure ProductServiceAndShipping() Export

	Data = CBK_TestPosting.NewAccountingData();

	CBK_TestPosting.NewStock(Data, Data.Item, 10, 50);
	Invoice = CBK_TestPosting.NewDocumentObject("SalesInvoice", '20240110', Data);
	CBK_TestPosting.AddLine(Invoice, Data.Item, 4, 20);
	CBK_TestPosting.AddLine(Invoice, Data.Service, 1, 30);
	Invoice.Shipping = 7;
	CBK_TestPosting.SetTotals(Invoice);
	CBK_TestPosting.Post(Invoice);

	YAxUnit.ExpectThat(CBK_TestPosting.Transactions(Invoice.Ref, Data))
		.Equal("Dr AccountsReceivable 117; Dr CostOfSales 20; Cr Income 110; Cr Inventory 20; Cr ShippingIncome 7");
	CBK_TestPosting.CheckAnalyticsMatchJournal(Invoice.Ref, Data);
	YAxUnit.ExpectThat(CBK_TestPosting.StockMovements(Invoice.Ref, Data)).Equal("Expense Item - 0 20; Expense Item Location 4 0");
	YAxUnit.ExpectThat(CBK_TestPosting.Records(Invoice.Ref, "PaymentTransactionsByDocuments", "Document, Company", "Amount, PaymentAmount", Data))
		.Equal("ThisDocument Customer 117 0");

EndProcedure

Procedure CashBasis() Export

	Data = CBK_TestPosting.NewAccountingData();

	Invoice = CBK_TestPosting.NewPostedDocument("SalesInvoice", '20240110', Data, Data.Service, 1, 100);

	YAxUnit.ExpectThat(CBK_TestPosting.Records(Invoice, "CashBasisPendingTransactions", "RecordType, Transaction, Account", "Amount", Data))
		.Equal("Receipt ThisDocument Income 100");
	YAxUnit.ExpectThat(CBK_TestPosting.Records(Invoice, "CashFlowData", "RecordType, Account", "AmountCashBasisRC", Data)).Equal("");

EndProcedure

Procedure Discount() Export

	Data = CBK_TestPosting.NewAccountingData();

	Invoice = CBK_TestPosting.NewPostedDocument("SalesInvoice", '20240110', Data, Data.Service, 1, 200, New Structure("Discount", -20));

	YAxUnit.ExpectThat(CBK_TestPosting.Transactions(Invoice, Data)).Equal("Dr AccountsReceivable 180; Dr Discounts 20; Cr Income 200");

EndProcedure

Procedure NotBaseUnit() Export

	Data = CBK_TestPosting.NewAccountingData();

	CBK_TestPosting.NewStock(Data, Data.Item, 30, 150);
	Invoice = CBK_TestPosting.NewPostedDocument("SalesInvoice", '20240110', Data, Data.Item, 20, 10, ,
		New Structure("Unit, QtyUnits, PriceUnits", Data.Box, 2, 100));

	YAxUnit.ExpectThat(CBK_TestPosting.Transactions(Invoice, Data)).Equal("Dr AccountsReceivable 200; Dr CostOfSales 100; Cr Income 200; Cr Inventory 100");
	YAxUnit.ExpectThat(CBK_TestPosting.StockMovements(Invoice, Data)).Equal("Expense Item - 0 100; Expense Item Location 20 0");

EndProcedure

Procedure UnpostingAndReposting() Export

	Data = CBK_TestPosting.NewAccountingData();

	CBK_TestPosting.NewStock(Data, Data.Item, 10, 50);

	CBK_TestPosting.CheckUnpostingAndReposting(CBK_TestPosting.NewPostedDocument("SalesInvoice", '20240110', Data, Data.Item, 4, 20), Data);

EndProcedure

Procedure ChangedDate() Export

	Data = CBK_TestPosting.NewAccountingData();

	CBK_TestPosting.NewStock(Data, Data.Item, 10, 50);
	Invoice = CBK_TestPosting.NewPostedDocument("SalesInvoice", '20240110', Data, Data.Item, 4, 20).GetObject();
	Invoice.Date    = '20240120';
	Invoice.DueDate = '20240120';
	CBK_TestPosting.Post(Invoice);

	YAxUnit.ExpectThat(CBK_TestPosting.Records(Invoice.Ref, "AccountingRegister.GeneralJournal", "RecordType, Account, Period", "AmountRC", Data))
		.Equal("Dr AccountsReceivable 2024-01-20 80; Dr CostOfSales 2024-01-20 20; Cr Income 2024-01-20 80; Cr Inventory 2024-01-20 20");

EndProcedure

Procedure NotEnoughStock() Export

	Data = CBK_TestPosting.NewAccountingData();

	CBK_TestPosting.NewStock(Data, Data.Item, 10, 50);
	Invoice = CBK_TestPosting.NewDocumentObject("SalesInvoice", '20240110', Data);
	CBK_TestPosting.AddLine(Invoice, Data.Item, 12, 20);

	CBK_TestPosting.CheckPostingIsRefused(Invoice, "insufficient balance of 2");

EndProcedure

#EndRegion

#Region Orders

Procedure WholeOrder() Export

	Data = CBK_TestPosting.NewAccountingData();

	CBK_TestPosting.NewStock(Data, Data.Item, 10, 50);
	Order = NewOrder(Data, False);
	Invoice = CBK_TestPosting.NewPostedDocument("SalesInvoice", '20240112', Data, Data.Item, 4, 20, ,
		New Structure("Order, OrderLineID", Order, Order.LineItems[0].LineID));

	YAxUnit.ExpectThat(CBK_TestPosting.Records(Invoice, "OrderedItems", "RecordType, Product, Order", "QtyOnSO", Data)).Equal("Expense Item Order 4");
	YAxUnit.ExpectThat(CBK_TestPosting.Statuses(Invoice, Data)).Equal("Order Closed");
	YAxUnit.ExpectThat(CBK_TestPosting.Transactions(Invoice, Data)).Equal("Dr AccountsReceivable 80; Dr CostOfSales 20; Cr Income 80; Cr Inventory 20");

EndProcedure

Procedure UnpostingOfOrderInvoice() Export

	Data = CBK_TestPosting.NewAccountingData();

	CBK_TestPosting.NewStock(Data, Data.Item, 10, 50);
	Order = NewOrder(Data, False);
	Invoice = CBK_TestPosting.NewPostedDocument("SalesInvoice", '20240112', Data, Data.Item, 4, 20, ,
		New Structure("Order, OrderLineID", Order, Order.LineItems[0].LineID));

	CBK_TestPosting.CheckUnpostingAndReposting(Invoice, Data, "BackorderingStatuses: Order - Open");

EndProcedure

#EndRegion

#Region Shipments

Procedure ShippedGoods() Export

	Data = CBK_TestPosting.NewAccountingData();

	Invoice = NewInvoiceForShipment(Data, 2);
	CBK_TestPosting.Post(Invoice);

	YAxUnit.ExpectThat(CBK_TestPosting.Transactions(Invoice.Ref, Data))
		.Equal("Dr AccountsReceivable 40; Dr CostOfSales 10; Cr Income 40; Cr ShippedNotInvoiced 10");
	// The goods left the stock with the shipment.
	YAxUnit.ExpectThat(CBK_TestPosting.StockMovements(Invoice.Ref, Data)).Equal("");
	YAxUnit.ExpectThat(CBK_TestPosting.Records(Invoice.Ref, "InventoryShippedReceipt", "RecordType, Document, Product", "Quantity, Amount", Data))
		.Equal("Expense Shipment Item 2 10");
	YAxUnit.ExpectThat(CBK_TestPosting.Statuses(Invoice.Ref, Data)).Equal("Order Partially Shipped & Partially Invoiced; Shipment Partially Invoiced");

EndProcedure

Procedure MoreThanShipped() Export

	Data = CBK_TestPosting.NewAccountingData();

	CBK_TestPosting.CheckPostingIsRefused(NewInvoiceForShipment(Data, 4), "exceeds");

EndProcedure

#EndRegion

#Region SalesTax

Procedure SalesTax() Export

	Data = CBK_TestPosting.NewAccountingData();

	CBK_TestPosting.NewSalesTax(Data);
	Invoice = CBK_TestPosting.NewDocumentObject("SalesInvoice", '20240110', Data);
	CBK_TestPosting.AddTaxedLine(Invoice, Data, 100);
	CBK_TestPosting.Post(Invoice);

	YAxUnit.ExpectThat(CBK_TestPosting.Transactions(Invoice.Ref, Data)).Equal("Dr AccountsReceivable 110; Cr Income 100; Cr TaxPayable 10");
	YAxUnit.ExpectThat(CBK_TestPosting.Records(Invoice.Ref, "SalesTaxCollected", "RecordType, AccountingMethod, Agency, Status", "TaxAmountRC", Data))
		.Equal("Receipt Accrual Agency Charged 10; Receipt Cash Agency Pending 10");
	YAxUnit.ExpectThat(CBK_TestPosting.Records(Invoice.Ref, "SalesTaxBase", "ChargeDocument", "GrossSaleRC, TaxableSaleRC, TaxAmountRC", Data))
		.Equal("ThisDocument 100 100 10");

EndProcedure

#EndRegion

#Region ForeignCurrency

Procedure ForeignCurrency() Export

	Data = CBK_TestPosting.NewAccountingData();

	Currency = CBK_TestData.NewCurrency();
	Data.Insert("ForeignReceivable", CBK_TestData.NewAccount("AccountsReceivable",
		New Structure("Description, Currency", "Foreign receivable", Currency), "Company,Document"));
	Invoice = CBK_TestPosting.NewPostedDocument("SalesInvoice", '20240110', Data, Data.Service, 1, 100,
		New Structure("Currency, ExchangeRate, ARAccount", Currency, 2, Data.ForeignReceivable));

	YAxUnit.ExpectThat(CBK_TestPosting.Records(Invoice, "AccountingRegister.GeneralJournal", "RecordType, Account", "Amount, AmountRC", Data))
		.Equal("Dr ForeignReceivable 100 200; Cr Income 0 200");

EndProcedure

#EndRegion

#Region Filling

Procedure Filling_Quote() Export

	Data = CBK_TestPosting.NewAccountingData();

	CBK_TestPosting.NewStock(Data, Data.Item, 10, 50);
	CBK_TestPosting.AddDraft(Data, "Quote", "Quote", '20240103', 4, 20);
	Invoice = CBK_TestPosting.NewFilledDocument("SalesInvoice", Data.Quote, '20240110');

	YAxUnit.ExpectThat(CBK_TestPosting.AttributeValues(Invoice, "Company, ShipTo, ARAccount, BaseDocument, DocumentTotal", Data))
		.Equal("Customer CustomerAddress AccountsReceivable Quote 80");
	YAxUnit.ExpectThat(CBK_TestPosting.Lines(Invoice, "LineItems", "Product, QtyUnits, PriceUnits, LineTotal", Data)).Equal("Item 4 20 80");

	CBK_TestPosting.Post(Invoice);
	YAxUnit.ExpectThat(CBK_TestPosting.Transactions(Invoice.Ref, Data))
		.Equal("Dr AccountsReceivable 80; Dr CostOfSales 20; Cr Income 80; Cr Inventory 20");

EndProcedure

Procedure Filling_OrderedQuote() Export

	Data = CBK_TestPosting.NewAccountingData();

	CBK_TestPosting.AddDraft(Data, "Quote", "Quote", '20240103', 4, 20);
	CBK_TestPosting.Post(CBK_TestPosting.NewFilledDocument("SalesOrder", Data.Quote, '20240105'));

	CBK_TestPosting.CheckFillingIsRefused("SalesInvoice", Data.Quote, "is already closed");

EndProcedure

Procedure Filling_Order() Export

	Data = CBK_TestPosting.NewAccountingData();

	CBK_TestPosting.NewStock(Data, Data.Item, 10, 50);
	CBK_TestPosting.AddPostedDocument(Data, "Order", "SalesOrder", '20240105', 4, 20);
	Invoice = CBK_TestPosting.NewFilledDocument("SalesInvoice", Data.Order, '20240110');

	YAxUnit.ExpectThat(CBK_TestPosting.AttributeValues(Invoice, "Company, ShipTo, ARAccount, Location, DocumentTotal", Data))
		.Equal("Customer CustomerAddress AccountsReceivable Location 80");
	YAxUnit.ExpectThat(CBK_TestPosting.Lines(Invoice, "LineItems", "Product, QtyUnits, PriceUnits, LineTotal, Order, OrderLineID", Data))
		.Equal("Item 4 20 80 Order OrderLine");

	CBK_TestPosting.Post(Invoice);
	YAxUnit.ExpectThat(CBK_TestPosting.Transactions(Invoice.Ref, Data))
		.Equal("Dr AccountsReceivable 80; Dr CostOfSales 20; Cr Income 80; Cr Inventory 20");
	YAxUnit.ExpectThat(CBK_TestPosting.Statuses(Invoice.Ref, Data)).Equal("Order Closed");

EndProcedure

Procedure Filling_PartlyInvoicedOrder() Export

	Data = CBK_TestPosting.NewAccountingData();

	AddInvoicedOrder(Data, 1);
	Invoice = CBK_TestPosting.NewFilledDocument("SalesInvoice", Data.Order, '20240110');

	YAxUnit.ExpectThat(CBK_TestPosting.Lines(Invoice, "LineItems", "Product, QtyUnits, LineTotal, OrderLineID", Data)).Equal("Item 3 60 OrderLine");
	YAxUnit.ExpectThat(Invoice.DocumentTotal, "DocumentTotal").Equal(60);

	CBK_TestPosting.Post(Invoice);
	YAxUnit.ExpectThat(CBK_TestPosting.Transactions(Invoice.Ref, Data))
		.Equal("Dr AccountsReceivable 60; Dr CostOfSales 15; Cr Income 60; Cr Inventory 15");
	YAxUnit.ExpectThat(CBK_TestPosting.Statuses(Invoice.Ref, Data)).Equal("Order Closed");

EndProcedure

Procedure Filling_ClosedOrder() Export

	Data = CBK_TestPosting.NewAccountingData();

	AddInvoicedOrder(Data, 4);

	CBK_TestPosting.CheckFillingIsRefused("SalesInvoice", Data.Order, "cannot be generated from a closed Sales Order");

EndProcedure

Procedure Filling_DraftOrder() Export

	Data = CBK_TestPosting.NewAccountingData();

	CBK_TestPosting.AddDraft(Data, "Order", "SalesOrder", '20240105', 4, 20);

	CBK_TestPosting.CheckFillingIsRefused("SalesInvoice", Data.Order, "cannot be generated from a draft Sales Order");

EndProcedure

Procedure Filling_Shipment() Export

	Data = CBK_TestPosting.NewAccountingData();

	AddShippedOrder(Data);
	Invoice = CBK_TestPosting.NewFilledDocument("SalesInvoice", Data.Shipment, '20240110');

	YAxUnit.ExpectThat(CBK_TestPosting.AttributeValues(Invoice, "Company, ShipTo, ARAccount, DocumentTotal", Data))
		.Equal("Customer CustomerAddress AccountsReceivable 60");
	YAxUnit.ExpectThat(CBK_TestPosting.Lines(Invoice, "LineItems", "Product, QtyUnits, PriceUnits, LineTotal, Order, Shipment, DeliveryLineID", Data))
		.Equal("Item 3 20 60 Order Shipment ShipmentLine");

	CBK_TestPosting.Post(Invoice);
	YAxUnit.ExpectThat(CBK_TestPosting.Transactions(Invoice.Ref, Data))
		.Equal("Dr AccountsReceivable 60; Dr CostOfSales 15; Cr Income 60; Cr ShippedNotInvoiced 15");
	YAxUnit.ExpectThat(CBK_TestPosting.Statuses(Invoice.Ref, Data)).Equal("Order Partially Shipped & Partially Invoiced; Shipment Closed");

EndProcedure

Procedure Filling_OrderWithShipments() Export

	Data = CBK_TestPosting.NewAccountingData();

	AddShippedOrder(Data);
	CBK_TestPosting.AddPostedDocument(Data, "SecondShipment", "Shipment", '20240107', 1, 20, ,
		CBK_TestPosting.OrderLink(Data, "Order"));
	Invoice = CBK_TestPosting.NewFilledDocument("SalesInvoice", Data.Order, '20240110');

	YAxUnit.ExpectThat(CBK_TestPosting.Lines(Invoice, "LineItems", "Product, QtyUnits, LineTotal, Order, Shipment, DeliveryLineID", Data))
		.Equal("Item 3 60 Order Shipment ShipmentLine; Item 1 20 Order SecondShipment SecondShipmentLine");
	YAxUnit.ExpectThat(Invoice.DocumentTotal, "DocumentTotal").Equal(80);

	CBK_TestPosting.Post(Invoice);
	YAxUnit.ExpectThat(CBK_TestPosting.Transactions(Invoice.Ref, Data))
		.Equal("Dr AccountsReceivable 80; Dr CostOfSales 20; Cr Income 80; Cr ShippedNotInvoiced 20");

EndProcedure

Procedure Filling_OrderNotShipped() Export

	Data = CBK_TestPosting.NewAccountingData();

	CBK_TestPosting.AddPostedDocument(Data, "Order", "SalesOrder", '20240105', 4, 20, New Structure("UseShipment", True));

	CBK_TestPosting.CheckFillingIsRefused("SalesInvoice", Data.Order, "is set to use Shipments");

EndProcedure

Procedure Filling_InvoicedShipment() Export

	Data = CBK_TestPosting.NewAccountingData();

	AddShippedOrder(Data);
	CBK_TestPosting.Post(CBK_TestPosting.NewFilledDocument("SalesInvoice", Data.Shipment, '20240107'));

	CBK_TestPosting.CheckFillingIsRefused("SalesInvoice", Data.Shipment, "cannot be generated from a closed Shipment");

EndProcedure

Procedure Filling_DropshipDelivery() Export

	Data = CBK_TestPosting.NewAccountingData();

	CBK_TestPosting.AddDropshipDelivery(Data);
	Invoice = CBK_TestPosting.NewFilledDocument("SalesInvoice", Data.Delivery, '20240112');

	YAxUnit.ExpectThat(CBK_TestPosting.AttributeValues(Invoice, "Company, Dropship, ARAccount, DocumentTotal", Data))
		.Equal("Customer Yes AccountsReceivable 80");
	YAxUnit.ExpectThat(CBK_TestPosting.Lines(Invoice, "LineItems", "Product, QtyUnits, PriceUnits, LineTotal, Order, Shipment, DeliveryLineID", Data))
		.Equal("Item 4 20 80 Order Delivery DeliveryLine");

	CBK_TestPosting.Post(Invoice);
	YAxUnit.ExpectThat(CBK_TestPosting.Transactions(Invoice.Ref, Data))
		.Equal("Dr AccountsReceivable 80; Dr CostOfSales 20; Cr Income 80; Cr ShippedNotInvoiced 20");

EndProcedure

Procedure Filling_TimeTrack() Export

	Data = CBK_TestPosting.NewAccountingData();

	TimeEntry = NewTimeEntry(Data, 2);
	Invoice   = CBK_TestPosting.NewFilledDocument("SalesInvoice", TimeEntry, '20240115');

	YAxUnit.ExpectThat(CBK_TestPosting.AttributeValues(Invoice, "Company, DocumentTotal", Data)).Equal("Customer 80");
	YAxUnit.ExpectThat(CBK_TestPosting.Lines(Invoice, "LineItems", "Product, QtyUnits, PriceUnits, LineTotal, Project", Data))
		.Equal("Service 2 40 80 Project");

	CBK_TestPosting.Post(Invoice);
	YAxUnit.ExpectThat(CBK_TestPosting.Transactions(Invoice.Ref, Data)).Equal("Dr AccountsReceivable 80; Cr Income 80");

EndProcedure

// The form of a time entry calls this function and does not use the Filling handler.
Procedure FillSalesInvoiceFromTimeTrack() Export

	Data = CBK_TestPosting.NewAccountingData();

	TimeEntries = New Array;
	TimeEntries.Add(NewTimeEntry(Data, 2));
	TimeEntries.Add(NewTimeEntry(Data, 3));

	Invoice = CBK_TestPosting.NewFilledDocument("SalesInvoice", Undefined, '20240115');
	ProjectsAndTimeTrackingServerCall.FillSalesInvoiceFromTimeTrack(Invoice, TimeEntries, '20240115');

	YAxUnit.ExpectThat(CBK_TestPosting.AttributeValues(Invoice, "Date, Company, Project, DocumentTotal", Data))
		.Equal("2024-01-15 Customer Project 200");
	YAxUnit.ExpectThat(CBK_TestPosting.Lines(Invoice, "LineItems", "Product, QtyUnits, PriceUnits, LineTotal", Data))
		.Equal("Service 2 40 80; Service 3 40 120");

	CBK_TestPosting.Post(Invoice);
	YAxUnit.ExpectThat(CBK_TestPosting.Transactions(Invoice.Ref, Data)).Equal("Dr AccountsReceivable 200; Cr Income 200");

EndProcedure

#EndRegion

#EndRegion

#Region Private

Function NewOrder(Data, UseShipment)

	Order = CBK_TestPosting.NewPostedDocument("SalesOrder", '20240105', Data, Data.Item, 4, 20, New Structure("UseShipment", UseShipment));
	Data.Insert("Order", Order);

	Return Order;

EndFunction

// Four items are ordered and three of them are shipped.
Function NewInvoiceForShipment(Data, Quantity)

	CBK_TestPosting.NewStock(Data, Data.Item, 10, 50);
	Order       = NewOrder(Data, True);
	OrderLineID = Order.LineItems[0].LineID;
	Shipment = CBK_TestPosting.NewPostedDocument("Shipment", '20240110', Data, Data.Item, 3, 20, ,
		New Structure("Order, OrderLineID", Order, OrderLineID));
	Data.Insert("Shipment", Shipment);

	Invoice = CBK_TestPosting.NewDocumentObject("SalesInvoice", '20240112', Data);
	CBK_TestPosting.AddLine(Invoice, Data.Item, Quantity, 20, New Structure("Order, OrderLineID, Shipment, DeliveryLineID",
		Order, OrderLineID, Shipment, Shipment.LineItems[0].LineID));

	Return Invoice;

EndFunction

// An order for four items with an invoice.
Procedure AddInvoicedOrder(Data, Quantity)

	CBK_TestPosting.NewStock(Data, Data.Item, 10, 50);
	CBK_TestPosting.AddPostedDocument(Data, "Order", "SalesOrder", '20240105', 4, 20);
	CBK_TestPosting.AddPostedDocument(Data, "FirstInvoice", "SalesInvoice", '20240106', Quantity, 20, ,
		CBK_TestPosting.OrderLink(Data, "Order"));

EndProcedure

// An order for four items, three of them are shipped.
Procedure AddShippedOrder(Data)

	CBK_TestPosting.NewStock(Data, Data.Item, 10, 50);
	CBK_TestPosting.AddPostedDocument(Data, "Order", "SalesOrder", '20240105', 4, 20, New Structure("UseShipment", True));
	CBK_TestPosting.AddPostedDocument(Data, "Shipment", "Shipment", '20240106', 3, 20, ,
		CBK_TestPosting.OrderLink(Data, "Order"));

EndProcedure

// Billable hours of a service by 40 an hour.
Function NewTimeEntry(Data, Hours)

	If Not Data.Property("Project") Then
		Data.Insert("Project", CBK_TestData.NewCatalogItem("Projects", "Test project", New Structure("Customer", Data.Customer)));
		Data.Insert("User",    CBK_TestData.NewCatalogItem("Users", "Test user"));
	EndIf;

	TimeEntry = CBK_TestPosting.NewDocumentObject("TimeTrack", '20240110', Data,
		New Structure("Project, User, Task, TimeComplete, Price, Billable", Data.Project, Data.User, Data.Service, Hours, 40, True));
	CBK_TestPosting.Post(TimeEntry);

	Return TimeEntry.Ref;

EndFunction

#EndRegion
