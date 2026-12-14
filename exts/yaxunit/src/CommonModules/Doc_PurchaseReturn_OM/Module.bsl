// Tests of filling and posting of Document.PurchaseReturn

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests.InTransaction()
		.Tag("Purchasing")
		.AddTestSuite("Document PurchaseReturn posting. All tests")
			.Before("TurnOptionsOff").After("RestoreFunctionalOptions")
			.AddServerTest("WithoutBill", "Posting. Return type, transaction")
				.WithParameters("Return", "Dr ReceivedNotBilled 14; Cr Inventory 10; Cr PurchaseVariance 4")
				.WithParameters("Refund", "Dr AccountsReceivable 14; Cr Inventory 10; Cr PurchaseVariance 4")
				.WithParameters("CreditMemo", "Dr AccountsPayable 14; Cr Inventory 10; Cr PurchaseVariance 4")
			.AddServerTest("ForBill", "Posting. A credit memo for a bill opens the order again")
			.AddServerTest("UnpostingAndReposting", "Clearing the posting and posting again. Records are removed and then are the same")
			.AddServerTest("NotEnoughStock", "Posting. Refuses to return more than there is in stock")
		.AddTestSuite("Document PurchaseReturn filling. Bill")
			.Before("TurnOptionsOff").After("RestoreFunctionalOptions")
			.AddServerTest("Filling_Bill", "Filling. A credit memo for a bill has its vendor and lines. Posting writes off the goods")
			.AddServerTest("Filling_PartlyReturnedBill", "Filling. Takes only the quantity that is not returned yet")
			.AddServerTest("Filling_PaidBill", "Filling. A refund for a paid bill has the paid amount to refund")
		.AddTestSuite("Document PurchaseReturn filling. Item receipt")
			.Before("TurnItemReceiptsOn").After("RestoreFunctionalOptions")
			.AddServerTest("Filling_Receipt", "Filling. A return for a receipt has the received lines")
			.AddServerTest("Filling_BilledReceipt", "Filling. Refuses a receipt that is already billed")
		.AddTestSuite("Document PurchaseReturn filling. Prepayments")
			.Before("TurnOptionsOff").After("RestoreFunctionalOptions")
			.AddServerTest("Filling_PrepaidOrder", "Filling. A refund for a prepaid order has the prepayment and its amount")
			.AddServerTest("Filling_Prepayment", "Filling. A refund for a bill payment with a prepayment has its order and amount")
			.AddServerTest("Filling_NotPrepaidOrder", "Filling. Refuses an order without prepayments")
			.AddServerTest("Filling_OrdinaryPayment", "Filling. Refuses a bill payment that is not a prepayment")
	;

EndProcedure

#Region SuiteHandlers

Procedure TurnOptionsOff() Export

	CBK_TestPosting.SetFunctionalOptions();

EndProcedure

Procedure TurnItemReceiptsOn() Export

	CBK_TestPosting.SetFunctionalOptions("EnhancedInventoryReceiving");

EndProcedure

Procedure RestoreFunctionalOptions() Export

	CBK_TestData.RestoreFunctionalOptionConstants();

EndProcedure

#EndRegion

#Region AllTests

Procedure WithoutBill(ReturnTypeName, ExpectedTransactions) Export

	Data = CBK_TestPosting.NewAccountingData();

	CBK_TestPosting.NewStock(Data, Data.Item, 10, 50);
	PurchaseReturn = CBK_TestPosting.NewPostedDocument("PurchaseReturn", '20240120', Data, Data.Item, 2, 7,
		New Structure("ReturnType, RefundAmount, RefundAmountRC", Enums.ReturnTypes[ReturnTypeName], 14, 14));

	// The stock is written off at the average cost of 5.
	YAxUnit.ExpectThat(CBK_TestPosting.Transactions(PurchaseReturn, Data)).Equal(ExpectedTransactions);
	CBK_TestPosting.CheckAnalyticsMatchJournal(PurchaseReturn, Data);
	YAxUnit.ExpectThat(CBK_TestPosting.StockMovements(PurchaseReturn, Data)).Equal("Expense Item - 0 10; Expense Item Location 2 0");

EndProcedure

Procedure ForBill() Export

	Data = CBK_TestPosting.NewAccountingData();

	Memo = NewMemoForBill(Data);

	YAxUnit.ExpectThat(CBK_TestPosting.Transactions(Memo, Data)).Equal("Dr AccountsPayable 12; Cr Inventory 10; Cr PurchaseVariance 2");
	YAxUnit.ExpectThat(CBK_TestPosting.Records(Memo, "OrderedItems", "RecordType, Product, Order", "QtyOnPO", Data)).Equal("Receipt Item Order 2");

EndProcedure

Procedure UnpostingAndReposting() Export

	Data = CBK_TestPosting.NewAccountingData();

	CBK_TestPosting.CheckUnpostingAndReposting(NewMemoForBill(Data), Data, "BackorderingStatuses: Order - Partially Billed; Receipt - Billed");

EndProcedure

Procedure NotEnoughStock() Export

	Data = CBK_TestPosting.NewAccountingData();

	CBK_TestPosting.NewStock(Data, Data.Item, 10, 50);
	Memo = CBK_TestPosting.NewDocumentObject("PurchaseReturn", '20240120', Data, New Structure("ReturnType", Enums.ReturnTypes.CreditMemo));
	CBK_TestPosting.AddLine(Memo, Data.Item, 12, 5);

	CBK_TestPosting.CheckPostingIsRefused(Memo, "insufficient balance of 2");

EndProcedure

#EndRegion

#Region Filling

Procedure Filling_Bill() Export

	Data = CBK_TestPosting.NewAccountingData();

	CBK_TestPosting.AddPostedDocument(Data, "Bill", "PurchaseInvoice", '20240106', 10, 5);
	PurchaseReturn = CBK_TestPosting.NewFilledDocument("PurchaseReturn", Data.Bill, '20240110');

	YAxUnit.ExpectThat(PurchaseReturn.ReturnType, "ReturnType").Equal(Enums.ReturnTypes.CreditMemo);
	YAxUnit.ExpectThat(CBK_TestPosting.AttributeValues(PurchaseReturn, "Company, ParentDocument, APAccount, DocumentTotal, RefundAmount", Data))
		.Equal("Vendor Bill AccountsPayable 50 -");
	YAxUnit.ExpectThat(CBK_TestPosting.Lines(PurchaseReturn, "LineItems", "Product, QtyUnits, PriceUnits, LineTotal, Invoice, InvoiceLineID", Data))
		.Equal("Item 10 5 50 Bill BillLine");

	CBK_TestPosting.Post(PurchaseReturn);
	YAxUnit.ExpectThat(CBK_TestPosting.Transactions(PurchaseReturn.Ref, Data)).Equal("Dr AccountsPayable 50; Cr Inventory 50");

EndProcedure

Procedure Filling_PartlyReturnedBill() Export

	Data = CBK_TestPosting.NewAccountingData();

	CBK_TestPosting.AddPostedDocument(Data, "Bill", "PurchaseInvoice", '20240106', 10, 5);
	CBK_TestPosting.AddPostedDocument(Data, "FirstReturn", "PurchaseReturn", '20240107', 2, 5,
		New Structure("ReturnType, ParentDocument", Enums.ReturnTypes.CreditMemo, Data.Bill),
		New Structure("Invoice, InvoiceLineID", Data.Bill, Data.BillLine));
	PurchaseReturn = CBK_TestPosting.NewFilledDocument("PurchaseReturn", Data.Bill, '20240110');

	YAxUnit.ExpectThat(CBK_TestPosting.Lines(PurchaseReturn, "LineItems", "Product, QtyUnits, LineTotal, InvoiceLineID", Data)).Equal("Item 8 40 BillLine");
	YAxUnit.ExpectThat(PurchaseReturn.DocumentTotal, "DocumentTotal").Equal(40);

	CBK_TestPosting.Post(PurchaseReturn);
	YAxUnit.ExpectThat(CBK_TestPosting.Transactions(PurchaseReturn.Ref, Data)).Equal("Dr AccountsPayable 40; Cr Inventory 40");

EndProcedure

Procedure Filling_PaidBill() Export

	Data = CBK_TestPosting.NewAccountingData();

	CBK_TestPosting.AddPostedDocument(Data, "Bill", "PurchaseInvoice", '20240106', 10, 5);
	CBK_TestPosting.AddPayment(Data, "Payment", "InvoicePayment", Data.Bill, 50);
	PurchaseReturn = CBK_TestPosting.NewFilledDocument("PurchaseReturn",
		New Structure("ParentDocument, ReturnType", Data.Bill, Enums.ReturnTypes.Refund), '20240110');

	YAxUnit.ExpectThat(PurchaseReturn.ReturnType, "ReturnType").Equal(Enums.ReturnTypes.Refund);
	YAxUnit.ExpectThat(CBK_TestPosting.AttributeValues(PurchaseReturn, "ParentDocument, DocumentTotal, RefundAmount", Data)).Equal("Bill 50 50");

	CBK_TestPosting.Post(PurchaseReturn);
	YAxUnit.ExpectThat(CBK_TestPosting.Transactions(PurchaseReturn.Ref, Data)).Equal("Dr AccountsReceivable 50; Cr Inventory 50");

EndProcedure

Procedure Filling_Receipt() Export

	Data = CBK_TestPosting.NewAccountingData();

	AddReceipt(Data);
	PurchaseReturn = CBK_TestPosting.NewFilledDocument("PurchaseReturn", Data.Receipt, '20240110');

	YAxUnit.ExpectThat(PurchaseReturn.ReturnType, "ReturnType").Equal(Enums.ReturnTypes.Return);
	YAxUnit.ExpectThat(CBK_TestPosting.AttributeValues(PurchaseReturn, "Company, ParentDocument, DocumentTotal", Data)).Equal("Vendor Receipt 20");
	YAxUnit.ExpectThat(CBK_TestPosting.Lines(PurchaseReturn, "LineItems", "Product, QtyUnits, PriceUnits, LineTotal, Order, ItemReceipt, DeliveryLineID", Data))
		.Equal("Item 4 5 20 Order Receipt ReceiptLine");

	CBK_TestPosting.Post(PurchaseReturn);
	YAxUnit.ExpectThat(CBK_TestPosting.Transactions(PurchaseReturn.Ref, Data)).Equal("Dr ReceivedNotBilled 20; Cr Inventory 20");

EndProcedure

Procedure Filling_BilledReceipt() Export

	Data = CBK_TestPosting.NewAccountingData();

	AddReceipt(Data);
	CBK_TestPosting.Post(CBK_TestPosting.NewFilledDocument("PurchaseInvoice", Data.Receipt, '20240107'));

	CBK_TestPosting.CheckFillingIsRefused("PurchaseReturn", Data.Receipt, "This Item Receipt has been billed");

EndProcedure

Procedure Filling_PrepaidOrder() Export

	Data = CBK_TestPosting.NewAccountingData();

	AddPrepaidOrder(Data);

	CheckRefundOfPrepayment(CBK_TestPosting.NewFilledDocument("PurchaseReturn", Data.Order, '20240110'), Data);

EndProcedure

Procedure Filling_Prepayment() Export

	Data = CBK_TestPosting.NewAccountingData();

	AddPrepaidOrder(Data);

	CheckRefundOfPrepayment(CBK_TestPosting.NewFilledDocument("PurchaseReturn", Data.Prepayment, '20240110'), Data);

EndProcedure

Procedure Filling_NotPrepaidOrder() Export

	Data = CBK_TestPosting.NewAccountingData();

	CBK_TestPosting.AddPostedDocument(Data, "Order", "PurchaseOrder", '20240105', 10, 5);

	CBK_TestPosting.CheckFillingIsRefused("PurchaseReturn", Data.Order, "only based on a prepaid Purchase Order");

EndProcedure

Procedure Filling_OrdinaryPayment() Export

	Data = CBK_TestPosting.NewAccountingData();

	CBK_TestPosting.AddPayment(Data, "Payment", "InvoicePayment", Undefined, 50);

	CBK_TestPosting.CheckFillingIsRefused("PurchaseReturn", Data.Payment, "only based on prepayments");

EndProcedure

#EndRegion

#EndRegion

#Region Private

// Ten items are ordered, eight are received for 5 and billed for 6, two are returned.
Function NewMemoForBill(Data)

	Order       = CBK_TestPosting.NewPostedDocument("PurchaseOrder", '20240105', Data, Data.Item, 10, 5, New Structure("UseIR", True));
	OrderLineID = Order.LineItems[0].LineID;
	Receipt = CBK_TestPosting.NewPostedDocument("ItemReceipt", '20240110', Data, Data.Item, 8, 5, ,
		New Structure("Order, OrderLineID", Order, OrderLineID));
	Data.Insert("Order",   Order);
	Data.Insert("Receipt", Receipt);

	Links = New Structure("Order, OrderLineID, ItemReceipt, DeliveryLineID",
		Order, OrderLineID, Receipt, Receipt.LineItems[0].LineID);
	Links.Insert("OrderPriceUnits", 5);
	Bill = CBK_TestPosting.NewPostedDocument("PurchaseInvoice", '20240112', Data, Data.Item, 8, 6, , Links);
	Data.Insert("Bill", Bill);

	Links.Delete("OrderPriceUnits");
	Links.Insert("Invoice",       Bill);
	Links.Insert("InvoiceLineID", Bill.LineItems[0].LineID);

	Return CBK_TestPosting.NewPostedDocument("PurchaseReturn", '20240120', Data, Data.Item, 2, 6,
		New Structure("ReturnType, ParentDocument", Enums.ReturnTypes.CreditMemo, Bill), Links);

EndFunction

// An order for ten items, four of them are received.
Procedure AddReceipt(Data)

	CBK_TestPosting.AddPostedDocument(Data, "Order", "PurchaseOrder", '20240105', 10, 5, New Structure("UseIR", True));
	CBK_TestPosting.AddPostedDocument(Data, "Receipt", "ItemReceipt", '20240106', 4, 5, ,
		CBK_TestPosting.OrderLink(Data, "Order", 5));

EndProcedure

// An order for 50, 30 is prepaid.
Procedure AddPrepaidOrder(Data)

	CBK_TestPosting.AddPostedDocument(Data, "Order", "PurchaseOrder", '20240105', 10, 5);
	CBK_TestPosting.AddPrepayment(Data, "Prepayment", "Order", 30);

EndProcedure

Procedure CheckRefundOfPrepayment(PurchaseReturn, Data)

	YAxUnit.ExpectThat(PurchaseReturn.ReturnType, "ReturnType").Equal(Enums.ReturnTypes.Refund);
	YAxUnit.ExpectThat(PurchaseReturn.PrepaymentRefund, "PrepaymentRefund").Equal(True);
	YAxUnit.ExpectThat(CBK_TestPosting.AttributeValues(PurchaseReturn, "Company, ParentDocument, Order, RefundAmount", Data))
		.Equal("Vendor Prepayment Order 30");
	YAxUnit.ExpectThat(CBK_TestPosting.Lines(PurchaseReturn, "Accounts", "Account, Amount", Data)).Equal("VendorPrepayments 30");

	CBK_TestPosting.Post(PurchaseReturn);
	YAxUnit.ExpectThat(CBK_TestPosting.Transactions(PurchaseReturn.Ref, Data)).Equal("Dr AccountsReceivable 30; Cr VendorPrepayments 30");

EndProcedure

#EndRegion
