// Tests of posting of Document.PurchaseInvoice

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

#EndRegion
