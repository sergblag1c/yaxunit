// Tests of filling and posting of Document.SalesReturn

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests.InTransaction()
		.Tag("Sales")
		.AddTestSuite("Document SalesReturn posting. Types of returns")
			.Before("TurnOptionsOff").After("RestoreFunctionalOptions")
			.AddServerTest("WithoutInvoice", "Posting. Return type, transaction")
				.WithParameters("Return", "Dr Inventory 5; Cr CostOfSales 5")
				.WithParameters("Refund", "Dr Income 50; Dr Inventory 5; Cr AccountsPayable 50; Cr CostOfSales 5")
				.WithParameters("CreditMemo", "Dr Income 50; Dr Inventory 5; Cr AccountsReceivable 50; Cr CostOfSales 5")
			.AddServerTest("ForInvoice", "Posting. A credit memo for an invoice returns the cost and opens the order again")
			.AddServerTest("UnpostingAndReposting", "Clearing the posting and posting again. Records are removed and then are the same")
		.AddTestSuite("Document SalesReturn posting. Sales tax")
			.Before("TurnSalesTaxOn").After("RestoreFunctionalOptions")
			.AddServerTest("SalesTax", "Posting. A credit memo decreases the collected tax")
		.AddTestSuite("Document SalesReturn filling. Invoice")
			.Before("TurnOptionsOff").After("RestoreFunctionalOptions")
			.AddServerTest("Filling_Invoice", "Filling. A credit memo for an invoice has its customer and lines. Posting returns the goods")
			.AddServerTest("Filling_PartlyReturnedInvoice", "Filling. Takes only the quantity that is not returned yet")
			.AddServerTest("Filling_ReturnedInvoice", "Filling. A return for an invoice that is wholly returned has no lines")
			.AddServerTest("Filling_PaidInvoice", "Filling. A refund for a paid invoice has the paid amount to refund")
		.AddTestSuite("Document SalesReturn filling. Shipment")
			.Before("TurnShipmentsOn").After("RestoreFunctionalOptions")
			.AddServerTest("Filling_Shipment", "Filling. A return for a shipment has the shipped lines. Posting opens the order again")
			.AddServerTest("Filling_InvoicedShipment", "Filling. Refuses a shipment that is already invoiced")
		.AddTestSuite("Document SalesReturn filling. Prepayments")
			.Before("TurnOptionsOff").After("RestoreFunctionalOptions")
			.AddServerTest("Filling_PrepaidOrder", "Filling. A refund for a prepaid order has the prepayment and its amount")
			.AddServerTest("Filling_Prepayment", "Filling. A refund for a cash receipt with a prepayment has its order and amount")
			.AddServerTest("Filling_NotPrepaidOrder", "Filling. Refuses an order without prepayments")
			.AddServerTest("Filling_OrdinaryPayment", "Filling. Refuses a cash receipt that is not a prepayment")
	;

EndProcedure

#Region SuiteHandlers

Procedure TurnOptionsOff() Export

	CBK_TestPosting.SetFunctionalOptions();

EndProcedure

Procedure TurnSalesTaxOn() Export

	CBK_TestPosting.SetFunctionalOptions("SalesTaxCharging");

EndProcedure

Procedure TurnShipmentsOn() Export

	CBK_TestPosting.SetFunctionalOptions("EnhancedInventoryShipping");

EndProcedure

Procedure RestoreFunctionalOptions() Export

	CBK_TestData.RestoreFunctionalOptionConstants();

EndProcedure

#EndRegion

#Region TypesOfReturns

Procedure WithoutInvoice(ReturnTypeName, ExpectedTransactions) Export

	Data = CBK_TestPosting.NewAccountingData();

	CBK_TestPosting.NewStock(Data, Data.Item, 10, 50);
	SalesReturn = CBK_TestPosting.NewDocumentObject("SalesReturn", '20240120', Data,
		New Structure("ReturnType, RefundAmount, RefundAmountRC", Enums.ReturnTypes[ReturnTypeName], 50, 50));
	CBK_TestPosting.AddLine(SalesReturn, Data.Item, 1, 20);
	CBK_TestPosting.AddLine(SalesReturn, Data.Service, 1, 30);
	CBK_TestPosting.Post(SalesReturn);

	YAxUnit.ExpectThat(CBK_TestPosting.Transactions(SalesReturn.Ref, Data)).Equal(ExpectedTransactions);
	CBK_TestPosting.CheckAnalyticsMatchJournal(SalesReturn.Ref, Data);
	YAxUnit.ExpectThat(CBK_TestPosting.StockMovements(SalesReturn.Ref, Data)).Equal("Receipt Item - 0 5; Receipt Item Location 1 0");

EndProcedure

Procedure ForInvoice() Export

	Data = CBK_TestPosting.NewAccountingData();

	Memo = NewMemoForInvoice(Data);

	YAxUnit.ExpectThat(CBK_TestPosting.Transactions(Memo, Data)).Equal("Dr Income 20; Dr Inventory 5; Cr AccountsReceivable 20; Cr CostOfSales 5");
	YAxUnit.ExpectThat(CBK_TestPosting.Records(Memo, "OrderedItems", "RecordType, Product, Order", "QtyOnSO", Data)).Equal("Receipt Item Order 1");
	YAxUnit.ExpectThat(CBK_TestPosting.Statuses(Memo, Data)).Equal("Order Partially Invoiced");

EndProcedure

Procedure UnpostingAndReposting() Export

	Data = CBK_TestPosting.NewAccountingData();

	CBK_TestPosting.CheckUnpostingAndReposting(NewMemoForInvoice(Data), Data, "BackorderingStatuses: Order - Closed");

EndProcedure

#EndRegion

#Region SalesTax

Procedure SalesTax() Export

	Data = CBK_TestPosting.NewAccountingData();

	CBK_TestPosting.NewSalesTax(Data);
	Memo = CBK_TestPosting.NewDocumentObject("SalesReturn", '20240120', Data, New Structure("ReturnType", Enums.ReturnTypes.CreditMemo));
	CBK_TestPosting.AddTaxedLine(Memo, Data, 20);
	CBK_TestPosting.Post(Memo);

	YAxUnit.ExpectThat(CBK_TestPosting.Transactions(Memo.Ref, Data)).Equal("Dr Income 20; Dr TaxPayable 2; Cr AccountsReceivable 22");
	YAxUnit.ExpectThat(CBK_TestPosting.Records(Memo.Ref, "SalesTaxCollected", "RecordType, AccountingMethod, Status", "TaxAmountRC", Data))
		.Equal("Receipt Accrual Charged -2; Receipt Cash Pending -2");

EndProcedure

#EndRegion

#Region Filling

Procedure Filling_Invoice() Export

	Data = CBK_TestPosting.NewAccountingData();

	AddInvoice(Data);
	SalesReturn = CBK_TestPosting.NewFilledDocument("SalesReturn", Data.Invoice, '20240110');

	YAxUnit.ExpectThat(SalesReturn.ReturnType, "ReturnType").Equal(Enums.ReturnTypes.CreditMemo);
	YAxUnit.ExpectThat(CBK_TestPosting.AttributeValues(SalesReturn, "Company, ParentDocument, ARAccount, RefundAccount, DocumentTotal, RefundAmount", Data))
		.Equal("Customer Invoice AccountsReceivable SalesReturns 80 -");
	YAxUnit.ExpectThat(CBK_TestPosting.Lines(SalesReturn, "LineItems", "Product, QtyUnits, PriceUnits, LineTotal, Invoice, InvoiceLineID", Data))
		.Equal("Item 4 20 80 Invoice InvoiceLine");

	CBK_TestPosting.Post(SalesReturn);
	YAxUnit.ExpectThat(CBK_TestPosting.Transactions(SalesReturn.Ref, Data))
		.Equal("Dr Inventory 20; Dr SalesReturns 80; Cr AccountsReceivable 80; Cr CostOfSales 20");

EndProcedure

Procedure Filling_PartlyReturnedInvoice() Export

	Data = CBK_TestPosting.NewAccountingData();

	AddReturnedInvoice(Data, 1);
	SalesReturn = CBK_TestPosting.NewFilledDocument("SalesReturn", Data.Invoice, '20240110');

	YAxUnit.ExpectThat(CBK_TestPosting.Lines(SalesReturn, "LineItems", "Product, QtyUnits, LineTotal, InvoiceLineID", Data)).Equal("Item 3 60 InvoiceLine");
	YAxUnit.ExpectThat(SalesReturn.DocumentTotal, "DocumentTotal").Equal(60);

	CBK_TestPosting.Post(SalesReturn);
	YAxUnit.ExpectThat(CBK_TestPosting.Transactions(SalesReturn.Ref, Data))
		.Equal("Dr Inventory 15; Dr SalesReturns 60; Cr AccountsReceivable 60; Cr CostOfSales 15");

EndProcedure

// The user gets no message. An empty return cannot be posted.
Procedure Filling_ReturnedInvoice() Export

	Data = CBK_TestPosting.NewAccountingData();

	AddReturnedInvoice(Data, 4);
	SalesReturn = CBK_TestPosting.NewFilledDocument("SalesReturn", Data.Invoice, '20240110');

	YAxUnit.ExpectThat(CBK_TestPosting.AttributeValues(SalesReturn, "Company, ParentDocument, DocumentTotal", Data)).Equal("Customer Invoice -");
	YAxUnit.ExpectThat(SalesReturn.LineItems.Count(), "Number of lines").Equal(0);

EndProcedure

Procedure Filling_PaidInvoice() Export

	Data = CBK_TestPosting.NewAccountingData();

	AddInvoice(Data);
	CBK_TestPosting.AddPayment(Data, "Payment", "CashReceipt", Data.Invoice, 80);
	SalesReturn = CBK_TestPosting.NewFilledDocument("SalesReturn", Data.Invoice, '20240110');
	SalesReturn.ReturnType = Enums.ReturnTypes.Refund; // The form of a return does it for the command Refund.

	YAxUnit.ExpectThat(CBK_TestPosting.AttributeValues(SalesReturn, "ParentDocument, DocumentTotal, RefundAmount", Data)).Equal("Invoice 80 80");

	CBK_TestPosting.Post(SalesReturn);
	YAxUnit.ExpectThat(CBK_TestPosting.Transactions(SalesReturn.Ref, Data))
		.Equal("Dr Inventory 20; Dr SalesReturns 80; Cr AccountsPayable 80; Cr CostOfSales 20");

EndProcedure

Procedure Filling_Shipment() Export

	Data = CBK_TestPosting.NewAccountingData();

	AddShipment(Data);
	SalesReturn = CBK_TestPosting.NewFilledDocument("SalesReturn", Data.Shipment, '20240110');

	YAxUnit.ExpectThat(SalesReturn.ReturnType, "ReturnType").Equal(Enums.ReturnTypes.Return);
	YAxUnit.ExpectThat(CBK_TestPosting.AttributeValues(SalesReturn, "Company, ParentDocument, DocumentTotal", Data)).Equal("Customer Shipment 60");
	YAxUnit.ExpectThat(CBK_TestPosting.Lines(SalesReturn, "LineItems", "Product, QtyUnits, PriceUnits, LineTotal, Order, Shipment, DeliveryLineID", Data))
		.Equal("Item 3 20 60 Order Shipment ShipmentLine");

	CBK_TestPosting.Post(SalesReturn);
	YAxUnit.ExpectThat(CBK_TestPosting.Transactions(SalesReturn.Ref, Data)).Equal("Dr Inventory 15; Cr ShippedNotInvoiced 15");
	YAxUnit.ExpectThat(CBK_TestPosting.Statuses(SalesReturn.Ref, Data)).Equal("Order Open; Shipment Closed");

EndProcedure

Procedure Filling_InvoicedShipment() Export

	Data = CBK_TestPosting.NewAccountingData();

	AddShipment(Data);
	CBK_TestPosting.Post(CBK_TestPosting.NewFilledDocument("SalesInvoice", Data.Shipment, '20240107'));

	CBK_TestPosting.CheckFillingIsRefused("SalesReturn", Data.Shipment, "cannot be generated from a closed Shipment");

EndProcedure

Procedure Filling_PrepaidOrder() Export

	Data = CBK_TestPosting.NewAccountingData();

	AddPrepaidOrder(Data);

	CheckRefundOfPrepayment(CBK_TestPosting.NewFilledDocument("SalesReturn", Data.Order, '20240110'), Data);

EndProcedure

Procedure Filling_Prepayment() Export

	Data = CBK_TestPosting.NewAccountingData();

	AddPrepaidOrder(Data);

	CheckRefundOfPrepayment(CBK_TestPosting.NewFilledDocument("SalesReturn", Data.Prepayment, '20240110'), Data);

EndProcedure

Procedure Filling_NotPrepaidOrder() Export

	Data = CBK_TestPosting.NewAccountingData();

	CBK_TestPosting.AddPostedDocument(Data, "Order", "SalesOrder", '20240105', 4, 20);

	CBK_TestPosting.CheckFillingIsRefused("SalesReturn", Data.Order, "only based on a prepaid Sales Order");

EndProcedure

Procedure Filling_OrdinaryPayment() Export

	Data = CBK_TestPosting.NewAccountingData();

	CBK_TestPosting.AddPayment(Data, "Payment", "CashReceipt", Undefined, 80);

	CBK_TestPosting.CheckFillingIsRefused("SalesReturn", Data.Payment, "only based on prepayments");

EndProcedure

#EndRegion

#EndRegion

#Region Private

// The invoice is for the whole order of four items, one item is returned.
Function NewMemoForInvoice(Data)

	CBK_TestPosting.NewStock(Data, Data.Item, 10, 50);
	Order       = CBK_TestPosting.NewPostedDocument("SalesOrder", '20240105', Data, Data.Item, 4, 20);
	OrderLineID = Order.LineItems[0].LineID;
	Invoice = CBK_TestPosting.NewPostedDocument("SalesInvoice", '20240112', Data, Data.Item, 4, 20, ,
		New Structure("Order, OrderLineID", Order, OrderLineID));
	Data.Insert("Order",   Order);
	Data.Insert("Invoice", Invoice);

	Return CBK_TestPosting.NewPostedDocument("SalesReturn", '20240120', Data, Data.Item, 1, 20,
		New Structure("ReturnType, ParentDocument", Enums.ReturnTypes.CreditMemo, Invoice),
		New Structure("Invoice, InvoiceLineID, Order, OrderLineID", Invoice, Invoice.LineItems[0].LineID, Order, OrderLineID));

EndFunction

// An invoice for four items.
Procedure AddInvoice(Data)

	CBK_TestPosting.NewStock(Data, Data.Item, 10, 50);
	CBK_TestPosting.AddPostedDocument(Data, "Invoice", "SalesInvoice", '20240106', 4, 20);

EndProcedure

// An invoice for four items with a credit memo.
Procedure AddReturnedInvoice(Data, Quantity)

	AddInvoice(Data);
	CBK_TestPosting.AddPostedDocument(Data, "FirstReturn", "SalesReturn", '20240107', Quantity, 20,
		New Structure("ReturnType, ParentDocument, RefundAccount", Enums.ReturnTypes.CreditMemo, Data.Invoice, Data.SalesReturns),
		New Structure("Invoice, InvoiceLineID", Data.Invoice, Data.InvoiceLine));

EndProcedure

// An order for four items, three of them are shipped.
Procedure AddShipment(Data)

	CBK_TestPosting.NewStock(Data, Data.Item, 10, 50);
	CBK_TestPosting.AddPostedDocument(Data, "Order", "SalesOrder", '20240105', 4, 20, New Structure("UseShipment", True));
	CBK_TestPosting.AddPostedDocument(Data, "Shipment", "Shipment", '20240106', 3, 20, ,
		CBK_TestPosting.OrderLink(Data, "Order"));

EndProcedure

// An order for 80 that is wholly prepaid.
Procedure AddPrepaidOrder(Data)

	CBK_TestPosting.AddPostedDocument(Data, "Order", "SalesOrder", '20240105', 4, 20);
	CBK_TestPosting.AddPrepayment(Data, "Prepayment", "Order", 80);

EndProcedure

Procedure CheckRefundOfPrepayment(SalesReturn, Data)

	YAxUnit.ExpectThat(SalesReturn.ReturnType, "ReturnType").Equal(Enums.ReturnTypes.Refund);
	YAxUnit.ExpectThat(SalesReturn.PrepaymentRefund, "PrepaymentRefund").Equal(True);
	YAxUnit.ExpectThat(CBK_TestPosting.AttributeValues(SalesReturn, "Company, ParentDocument, Order, RefundAmount", Data))
		.Equal("Customer Prepayment Order 80");
	YAxUnit.ExpectThat(CBK_TestPosting.Lines(SalesReturn, "Accounts", "Account, Amount", Data)).Equal("CustomerPrepayments 80");

	CBK_TestPosting.Post(SalesReturn);
	YAxUnit.ExpectThat(CBK_TestPosting.Transactions(SalesReturn.Ref, Data)).Equal("Dr CustomerPrepayments 80; Cr AccountsPayable 80");

EndProcedure

#EndRegion
