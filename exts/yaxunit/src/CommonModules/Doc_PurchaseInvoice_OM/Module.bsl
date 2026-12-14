// Tests of filling and posting of Document.PurchaseInvoice

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests.InTransaction()
		.Tag("Purchasing")
		.AddTestSuite("Document PurchaseInvoice posting. Amounts and stock")
			.Before("TurnOptionsOff").After("RestoreFunctionalOptions")
			.AddServerTest("ProductServiceAndExpense", "Posting. Debits inventory and expenses and credits the payable account")
			.AddServerTest("CashBasis", "Posting. The expense waits for a payment in the cash basis")
			.AddServerTest("NotBaseUnit", "Posting. Receives the stock in base units")
			.AddServerTest("UnpostingAndReposting", "Clearing the posting and posting again. Records are removed and then are the same")
			.AddServerTest("UnpostingOfSoldGoods", "Clearing the posting. Refuses when the goods are already sold")
		.AddTestSuite("Document PurchaseInvoice posting. Orders")
			.Before("TurnOptionsOff").After("RestoreFunctionalOptions")
			.AddServerTest("WholeOrder", "Posting. A bill for the whole order receives the goods and closes the order")
		.AddTestSuite("Document PurchaseInvoice posting. Item receipts")
			.Before("TurnItemReceiptsOn").After("RestoreFunctionalOptions")
			.AddServerTest("ReceivedGoods", "Posting. A bill for received goods writes the difference in price to the purchase variance")
			.AddServerTest("MoreThanReceived", "Posting. Refuses to bill more than is received")
		.AddTestSuite("Document PurchaseInvoice posting. Foreign currency")
			.Before("TurnMultiCurrencyOn").After("RestoreFunctionalOptions")
			.AddServerTest("ForeignCurrency", "Posting. The payable is in the currency of the bill, the cost is converted")
		.AddTestSuite("Document PurchaseInvoice filling. Purchase order and dropship delivery")
			.Before("TurnOptionsOff").After("RestoreFunctionalOptions")
			.AddServerTest("Filling_Order", "Filling. A bill for an order has its vendor and lines. Posting closes the order")
			.AddServerTest("Filling_PartlyBilledOrder", "Filling. Takes only the quantity that is not billed yet")
			.AddServerTest("Filling_ClosedOrder", "Filling. Refuses a closed order")
			.AddServerTest("Filling_DraftOrder", "Filling. Refuses a draft order")
			.AddServerTest("Filling_DropshipDelivery", "Filling. A bill for a dropship delivery has the vendor and the purchase price")
		.AddTestSuite("Document PurchaseInvoice filling. Item receipts")
			.Before("TurnItemReceiptsOn").After("RestoreFunctionalOptions")
			.AddServerTest("Filling_Receipt", "Filling. A bill for a receipt has the received lines. Posting bills the receipt")
			.AddServerTest("Filling_OrderWithReceipt", "Filling. A bill for an order that uses item receipts has the lines of its receipt")
			.AddServerTest("Filling_OrderWithSeveralReceipts", "Filling. When an order has several receipts, the bill has no lines and the receipts are passed to the form")
			.AddServerTest("Filling_OrderNotReceived", "Filling. Refuses an order that uses item receipts and is not received")
			.AddServerTest("Filling_BilledReceipt", "Filling. Refuses a receipt that is already billed")
	;

EndProcedure

#Region SuiteHandlers

Procedure TurnOptionsOff() Export

	CBK_TestPosting.SetFunctionalOptions();

EndProcedure

Procedure TurnItemReceiptsOn() Export

	CBK_TestPosting.SetFunctionalOptions("EnhancedInventoryReceiving");

EndProcedure

Procedure TurnMultiCurrencyOn() Export

	CBK_TestPosting.SetFunctionalOptions("MultiCurrency");

EndProcedure

Procedure RestoreFunctionalOptions() Export

	CBK_TestData.RestoreFunctionalOptionConstants();

EndProcedure

#EndRegion

#Region AmountsAndStock

Procedure ProductServiceAndExpense() Export

	Data = CBK_TestPosting.NewAccountingData();

	Bill = CBK_TestPosting.NewDocumentObject("PurchaseInvoice", '20240110', Data);
	CBK_TestPosting.AddLine(Bill, Data.Item, 10, 5);
	CBK_TestPosting.AddLine(Bill, Data.Service, 1, 30);
	Line = Bill.Accounts.Add();
	Line.Account = Data.ShippingExpense;
	Line.Amount  = 20;
	CBK_TestPosting.SetTotals(Bill);
	CBK_TestPosting.Post(Bill);

	YAxUnit.ExpectThat(CBK_TestPosting.Transactions(Bill.Ref, Data)).Equal("Dr Expense 30; Dr Inventory 50; Dr ShippingExpense 20; Cr AccountsPayable 100");
	CBK_TestPosting.CheckAnalyticsMatchJournal(Bill.Ref, Data);
	YAxUnit.ExpectThat(CBK_TestPosting.StockMovements(Bill.Ref, Data)).Equal("Receipt Item - 0 50; Receipt Item Location 10 0");
	YAxUnit.ExpectThat(CBK_TestPosting.Records(Bill.Ref, "PaymentTransactionsByDocuments", "Document, Company", "Amount, PaymentAmount", Data))
		.Equal("ThisDocument Vendor 100 0");

EndProcedure

Procedure CashBasis() Export

	Data = CBK_TestPosting.NewAccountingData();

	Bill = CBK_TestPosting.NewPostedDocument("PurchaseInvoice", '20240110', Data, Data.Service, 1, 100);

	YAxUnit.ExpectThat(CBK_TestPosting.Records(Bill, "CashBasisPendingTransactions", "RecordType, Transaction, Account", "Amount", Data))
		.Equal("Receipt ThisDocument Expense 100");
	YAxUnit.ExpectThat(CBK_TestPosting.Records(Bill, "CashFlowData", "RecordType, Account", "AmountCashBasisRC", Data)).Equal("");

EndProcedure

Procedure NotBaseUnit() Export

	Data = CBK_TestPosting.NewAccountingData();

	Bill = CBK_TestPosting.NewPostedDocument("PurchaseInvoice", '20240110', Data, Data.Item, 10, 6, ,
		New Structure("Unit, QtyUnits, PriceUnits", Data.Box, 1, 60));

	YAxUnit.ExpectThat(CBK_TestPosting.Transactions(Bill, Data)).Equal("Dr Inventory 60; Cr AccountsPayable 60");
	YAxUnit.ExpectThat(CBK_TestPosting.StockMovements(Bill, Data)).Equal("Receipt Item - 0 60; Receipt Item Location 10 0");
	YAxUnit.ExpectThat(CBK_TestPosting.Records(Bill, "InformationRegister.ItemLastCosts", "Product", "Cost", Data)).Equal("Item 6");

EndProcedure

Procedure UnpostingAndReposting() Export

	Data = CBK_TestPosting.NewAccountingData();

	CBK_TestPosting.CheckUnpostingAndReposting(CBK_TestPosting.NewPostedDocument("PurchaseInvoice", '20240110', Data, Data.Item, 10, 5), Data);

EndProcedure

Procedure UnpostingOfSoldGoods() Export

	Data = CBK_TestPosting.NewAccountingData();

	Bill = CBK_TestPosting.NewPostedDocument("PurchaseInvoice", '20240110', Data, Data.Item, 10, 5);
	CBK_TestPosting.NewPostedDocument("CashSale", '20240120', Data, Data.Item, 3, 20);

	CBK_TestPosting.CheckUnpostingIsRefused(Bill, "insufficient balance of 3");

EndProcedure

#EndRegion

#Region Orders

Procedure WholeOrder() Export

	Data = CBK_TestPosting.NewAccountingData();

	Order = CBK_TestPosting.NewPostedDocument("PurchaseOrder", '20240105', Data, Data.Item, 10, 5);
	Data.Insert("Order", Order);
	Bill = CBK_TestPosting.NewPostedDocument("PurchaseInvoice", '20240112', Data, Data.Item, 10, 5, ,
		New Structure("Order, OrderLineID, OrderPriceUnits", Order, Order.LineItems[0].LineID, 5));

	YAxUnit.ExpectThat(CBK_TestPosting.Records(Bill, "OrderedItems", "RecordType, Product, Order", "QtyOnPO", Data)).Equal("Expense Item Order 10");
	YAxUnit.ExpectThat(CBK_TestPosting.Statuses(Bill, Data)).Equal("Order Closed");
	YAxUnit.ExpectThat(CBK_TestPosting.Transactions(Bill, Data)).Equal("Dr Inventory 50; Cr AccountsPayable 50");

EndProcedure

#EndRegion

#Region ItemReceipts

Procedure ReceivedGoods() Export

	Data = CBK_TestPosting.NewAccountingData();

	Bill = NewBillForReceipt(Data, 8, 6);
	CBK_TestPosting.Post(Bill);

	YAxUnit.ExpectThat(CBK_TestPosting.Transactions(Bill.Ref, Data)).Equal("Dr PurchaseVariance 8; Dr ReceivedNotBilled 40; Cr AccountsPayable 48");
	CBK_TestPosting.CheckAnalyticsMatchJournal(Bill.Ref, Data);
	// The goods came to the stock with the item receipt.
	YAxUnit.ExpectThat(CBK_TestPosting.StockMovements(Bill.Ref, Data)).Equal("");
	YAxUnit.ExpectThat(CBK_TestPosting.Records(Bill.Ref, "InventoryShippedReceipt", "RecordType, Document, Product", "Quantity, Amount", Data))
		.Equal("Expense Receipt Item 8 40");
	YAxUnit.ExpectThat(CBK_TestPosting.Statuses(Bill.Ref, Data)).Equal("Order Partially Received & Partially Billed; Receipt Billed");

EndProcedure

Procedure MoreThanReceived() Export

	Data = CBK_TestPosting.NewAccountingData();

	CBK_TestPosting.CheckPostingIsRefused(NewBillForReceipt(Data, 9, 5), "exceeds");

EndProcedure

#EndRegion

#Region ForeignCurrency

Procedure ForeignCurrency() Export

	Data = CBK_TestPosting.NewAccountingData();

	Currency = CBK_TestData.NewCurrency();
	Data.Insert("ForeignPayable", CBK_TestData.NewAccount("AccountsPayable",
		New Structure("Description, Currency", "Foreign payable", Currency), "Company,Document"));
	Bill = CBK_TestPosting.NewPostedDocument("PurchaseInvoice", '20240110', Data, Data.Item, 10, 10,
		New Structure("Currency, ExchangeRate, APAccount", Currency, 2, Data.ForeignPayable));

	YAxUnit.ExpectThat(CBK_TestPosting.Records(Bill, "AccountingRegister.GeneralJournal", "RecordType, Account", "Amount, AmountRC", Data))
		.Equal("Dr Inventory 0 200; Cr ForeignPayable 100 200");
	YAxUnit.ExpectThat(CBK_TestPosting.StockMovements(Bill, Data)).Equal("Receipt Item - 0 200; Receipt Item Location 10 0");

EndProcedure

#EndRegion

#Region Filling

Procedure Filling_Order() Export

	Data = CBK_TestPosting.NewAccountingData();

	CBK_TestPosting.AddPostedDocument(Data, "Order", "PurchaseOrder", '20240105', 10, 5);
	Bill = CBK_TestPosting.NewFilledDocument("PurchaseInvoice", Data.Order, '20240110');

	YAxUnit.ExpectThat(CBK_TestPosting.AttributeValues(Bill, "Company, CompanyAddress, APAccount, Location, Terms, DocumentTotal", Data))
		.Equal("Vendor VendorAddress AccountsPayable Location Terms 50");
	YAxUnit.ExpectThat(CBK_TestPosting.Lines(Bill, "LineItems", "Product, QtyUnits, PriceUnits, LineTotal, Order, OrderLineID", Data))
		.Equal("Item 10 5 50 Order OrderLine");

	CBK_TestPosting.Post(Bill);
	YAxUnit.ExpectThat(CBK_TestPosting.Transactions(Bill.Ref, Data)).Equal("Dr Inventory 50; Cr AccountsPayable 50");
	YAxUnit.ExpectThat(CBK_TestPosting.Statuses(Bill.Ref, Data)).Equal("Order Closed");

EndProcedure

Procedure Filling_PartlyBilledOrder() Export

	Data = CBK_TestPosting.NewAccountingData();

	AddBilledOrder(Data, 4);
	Bill = CBK_TestPosting.NewFilledDocument("PurchaseInvoice", Data.Order, '20240110');

	YAxUnit.ExpectThat(CBK_TestPosting.Lines(Bill, "LineItems", "Product, QtyUnits, LineTotal, OrderLineID", Data)).Equal("Item 6 30 OrderLine");
	YAxUnit.ExpectThat(Bill.DocumentTotal, "DocumentTotal").Equal(30);

	CBK_TestPosting.Post(Bill);
	YAxUnit.ExpectThat(CBK_TestPosting.Transactions(Bill.Ref, Data)).Equal("Dr Inventory 30; Cr AccountsPayable 30");
	YAxUnit.ExpectThat(CBK_TestPosting.Statuses(Bill.Ref, Data)).Equal("Order Closed");

EndProcedure

Procedure Filling_ClosedOrder() Export

	Data = CBK_TestPosting.NewAccountingData();

	AddBilledOrder(Data, 10);

	CBK_TestPosting.CheckFillingIsRefused("PurchaseInvoice", Data.Order, "cannot be generated from a closed Purchase Order");

EndProcedure

Procedure Filling_DraftOrder() Export

	Data = CBK_TestPosting.NewAccountingData();

	CBK_TestPosting.AddDraft(Data, "Order", "PurchaseOrder", '20240105', 10, 5);

	CBK_TestPosting.CheckFillingIsRefused("PurchaseInvoice", Data.Order, "cannot be generated from a draft Purchase Order");

EndProcedure

Procedure Filling_DropshipDelivery() Export

	Data = CBK_TestPosting.NewAccountingData();

	CBK_TestPosting.AddDropshipDelivery(Data);
	Bill = CBK_TestPosting.NewFilledDocument("PurchaseInvoice", Data.Delivery, '20240112');

	YAxUnit.ExpectThat(CBK_TestPosting.AttributeValues(Bill, "Company, APAccount, DropshipCompany, DocumentTotal", Data))
		.Equal("Vendor AccountsPayable Customer 20");
	YAxUnit.ExpectThat(CBK_TestPosting.Lines(Bill, "LineItems",
			"Product, QtyUnits, PriceUnits, LineTotal, Order, ItemReceipt, DeliveryLineID, Dropship", Data))
		.Equal("Item 4 5 20 PurchaseOrder Delivery DeliveryLine Yes");

	CBK_TestPosting.Post(Bill);
	YAxUnit.ExpectThat(CBK_TestPosting.Transactions(Bill.Ref, Data)).Equal("Dr DropshipClearing 20; Cr AccountsPayable 20");

EndProcedure

Procedure Filling_Receipt() Export

	Data = CBK_TestPosting.NewAccountingData();

	AddReceivedOrder(Data);
	Bill = CBK_TestPosting.NewFilledDocument("PurchaseInvoice", Data.Receipt, '20240110');

	YAxUnit.ExpectThat(CBK_TestPosting.AttributeValues(Bill, "Company, APAccount, DocumentTotal", Data)).Equal("Vendor AccountsPayable 20");
	YAxUnit.ExpectThat(CBK_TestPosting.Lines(Bill, "LineItems", "Product, QtyUnits, PriceUnits, LineTotal, Order, ItemReceipt, DeliveryLineID", Data))
		.Equal("Item 4 5 20 Order Receipt ReceiptLine");

	CBK_TestPosting.Post(Bill);
	YAxUnit.ExpectThat(CBK_TestPosting.Transactions(Bill.Ref, Data)).Equal("Dr ReceivedNotBilled 20; Cr AccountsPayable 20");
	YAxUnit.ExpectThat(CBK_TestPosting.Statuses(Bill.Ref, Data)).Equal("Order Partially Received & Partially Billed; Receipt Billed");

EndProcedure

Procedure Filling_OrderWithReceipt() Export

	Data = CBK_TestPosting.NewAccountingData();

	AddReceivedOrder(Data);
	Bill = CBK_TestPosting.NewFilledDocument("PurchaseInvoice", Data.Order, '20240110');

	YAxUnit.ExpectThat(CBK_TestPosting.Lines(Bill, "LineItems", "Product, QtyUnits, LineTotal, Order, ItemReceipt, DeliveryLineID", Data))
		.Equal("Item 4 20 Order Receipt ReceiptLine");

	CBK_TestPosting.Post(Bill);
	YAxUnit.ExpectThat(CBK_TestPosting.Transactions(Bill.Ref, Data)).Equal("Dr ReceivedNotBilled 20; Cr AccountsPayable 20");

EndProcedure

// The form gets the receipts through the temporary storage and asks the user to select some of them.
Procedure Filling_OrderWithSeveralReceipts() Export

	Data = CBK_TestPosting.NewAccountingData();

	AddReceivedOrder(Data);
	CBK_TestPosting.AddPostedDocument(Data, "SecondReceipt", "ItemReceipt", '20240107', 6, 5, ,
		CBK_TestPosting.OrderLink(Data, "Order", 5));
	Bill = CBK_TestPosting.NewFilledDocument("PurchaseInvoice", Data.Order, '20240110');

	YAxUnit.ExpectThat(Bill.Company, "Company").Equal(Data.Vendor);
	YAxUnit.ExpectThat(Bill.LineItems.Count(), "Number of lines").Equal(0);

	Receipts = GetFromTempStorage(Bill.Identifier);
	YAxUnit.ExpectThat(Receipts, "Receipts to select").HasLength(2).Contains(Data.Receipt).Contains(Data.SecondReceipt);

EndProcedure

Procedure Filling_OrderNotReceived() Export

	Data = CBK_TestPosting.NewAccountingData();

	CBK_TestPosting.AddPostedDocument(Data, "Order", "PurchaseOrder", '20240105', 10, 5, New Structure("UseIR", True));

	CBK_TestPosting.CheckFillingIsRefused("PurchaseInvoice", Data.Order, "is set to use Item receipts");

EndProcedure

Procedure Filling_BilledReceipt() Export

	Data = CBK_TestPosting.NewAccountingData();

	AddReceivedOrder(Data);
	CBK_TestPosting.Post(CBK_TestPosting.NewFilledDocument("PurchaseInvoice", Data.Receipt, '20240107'));

	CBK_TestPosting.CheckFillingIsRefused("PurchaseInvoice", Data.Receipt, "cannot be generated from a billed Item Receipt");

EndProcedure

#EndRegion

#EndRegion

#Region Private

// Ten items are ordered for 5 and eight of them are received.
Function NewBillForReceipt(Data, Quantity, Price)

	Order       = CBK_TestPosting.NewPostedDocument("PurchaseOrder", '20240105', Data, Data.Item, 10, 5, New Structure("UseIR", True));
	OrderLineID = Order.LineItems[0].LineID;
	Receipt = CBK_TestPosting.NewPostedDocument("ItemReceipt", '20240110', Data, Data.Item, 8, 5, ,
		New Structure("Order, OrderLineID", Order, OrderLineID));
	Data.Insert("Order",   Order);
	Data.Insert("Receipt", Receipt);

	Bill = CBK_TestPosting.NewDocumentObject("PurchaseInvoice", '20240112', Data);
	CBK_TestPosting.AddLine(Bill, Data.Item, Quantity, Price, New Structure("Order, OrderLineID, ItemReceipt, DeliveryLineID, OrderPriceUnits",
		Order, OrderLineID, Receipt, Receipt.LineItems[0].LineID, 5));

	Return Bill;

EndFunction

// An order for ten items with a bill.
Procedure AddBilledOrder(Data, Quantity)

	CBK_TestPosting.AddPostedDocument(Data, "Order", "PurchaseOrder", '20240105', 10, 5);
	CBK_TestPosting.AddPostedDocument(Data, "FirstBill", "PurchaseInvoice", '20240106', Quantity, 5, ,
		CBK_TestPosting.OrderLink(Data, "Order", 5));

EndProcedure

// An order for ten items, four of them are received.
Procedure AddReceivedOrder(Data)

	CBK_TestPosting.AddPostedDocument(Data, "Order", "PurchaseOrder", '20240105', 10, 5, New Structure("UseIR", True));
	CBK_TestPosting.AddPostedDocument(Data, "Receipt", "ItemReceipt", '20240106', 4, 5, ,
		CBK_TestPosting.OrderLink(Data, "Order", 5));

EndProcedure

#EndRegion
