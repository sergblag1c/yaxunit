// Tests of posting of Document.CashSale

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests.InTransaction()
		.Tag("Sales")
		.AddTestSuite("Document CashSale posting. Amounts and stock")
			.Before("TurnOptionsOff").After("RestoreFunctionalOptions")
			.AddServerTest("ProductAndService", "Posting. Debits the bank, credits income and writes off the cost")
			.AddServerTest("Undeposited", "Posting. An undeposited sale debits the undeposited funds account and waits for a deposit")
			.AddServerTest("FIFO", "Posting. Writes off the earliest layers of a FIFO product first")
			.AddServerTest("UnpostingAndReposting", "Clearing the posting and posting again. Records are removed and then are the same")
			.AddServerTest("NotEnoughStock", "Posting. Refuses to sell more than there is in stock")
			.AddServerTest("StockReceivedLater", "Posting. Refuses to sell the stock that was received later")
		.AddTestSuite("Document CashSale posting. Sales tax")
			.Before("TurnSalesTaxOn").After("RestoreFunctionalOptions")
			.AddServerTest("SalesTax", "Posting. Credits the tax payable account and writes the collected tax for both accounting methods")
		.AddTestSuite("Document CashSale posting. Lots and serial numbers")
			.Before("TurnLotsOn").After("RestoreFunctionalOptions")
			.AddServerTest("Lot", "Posting. Writes off the lot of the line")
			.AddServerTest("SerialNumber", "Posting. Takes the serial number out of stock and marks it as sold")
			.AddServerTest("SoldSerialNumber", "Posting. Refuses to sell the same serial number again")
	;

EndProcedure

#Region SuiteHandlers

Procedure TurnOptionsOff() Export

	CBK_TestPosting.SetFunctionalOptions();

EndProcedure

Procedure TurnSalesTaxOn() Export

	CBK_TestPosting.SetFunctionalOptions("SalesTaxCharging");

EndProcedure

Procedure TurnLotsOn() Export

	CBK_TestPosting.SetFunctionalOptions("EnableLots");

EndProcedure

Procedure RestoreFunctionalOptions() Export

	CBK_TestData.RestoreFunctionalOptionConstants();

EndProcedure

#EndRegion

#Region AmountsAndStock

Procedure ProductAndService() Export

	Data = CBK_TestPosting.NewAccountingData();

	CBK_TestPosting.NewStock(Data, Data.Item, 10, 50);
	Sale = CBK_TestPosting.NewDocumentObject("CashSale", '20240110', Data);
	CBK_TestPosting.AddLine(Sale, Data.Item, 4, 20);
	CBK_TestPosting.AddLine(Sale, Data.Service, 1, 30);
	CBK_TestPosting.Post(Sale);

	YAxUnit.ExpectThat(CBK_TestPosting.Transactions(Sale.Ref, Data)).Equal("Dr Bank 110; Dr CostOfSales 20; Cr Income 110; Cr Inventory 20");
	CBK_TestPosting.CheckAnalyticsMatchJournal(Sale.Ref, Data);
	YAxUnit.ExpectThat(CBK_TestPosting.StockMovements(Sale.Ref, Data)).Equal("Expense Item - 0 20; Expense Item Location 4 0");
	YAxUnit.ExpectThat(CBK_TestPosting.Records(Sale.Ref, "BankReconciliation", "RecordType, Account", "Amount", Data)).Equal("Receipt Bank 110");
	// The cost is not shown in the cash basis without inventory.
	YAxUnit.ExpectThat(CBK_TestPosting.Records(Sale.Ref, "CashFlowData", "RecordType, Account", "AmountCashBasisRC", Data))
		.Equal("Expense Income 110; Receipt Bank 110");

EndProcedure

Procedure Undeposited() Export

	Data = CBK_TestPosting.NewAccountingData();

	Sale = CBK_TestPosting.NewPostedDocument("CashSale", '20240110', Data, Data.Service, 1, 30,
		New Structure("DepositType, BankAccount", "1", Data.Undeposited));

	YAxUnit.ExpectThat(CBK_TestPosting.Transactions(Sale, Data)).Equal("Dr Undeposited 30; Cr Income 30");
	YAxUnit.ExpectThat(CBK_TestPosting.Records(Sale, "UndepositedDocuments", "RecordType, Document", "AmountRC", Data)).Equal("Receipt ThisDocument 30");

EndProcedure

Procedure FIFO() Export

	Data = CBK_TestPosting.NewAccountingData();

	CBK_TestPosting.NewProduct(Data, "FifoItem", New Structure("CostingMethod", Enums.InventoryCosting.FIFO));
	Data.Insert("FirstLayer",  CBK_TestPosting.NewStock(Data, Data.FifoItem, 5, 10, '20240101'));
	Data.Insert("SecondLayer", CBK_TestPosting.NewStock(Data, Data.FifoItem, 5, 20, '20240102'));
	Sale = CBK_TestPosting.NewPostedDocument("CashSale", '20240110', Data, Data.FifoItem, 6, 20);

	YAxUnit.ExpectThat(CBK_TestPosting.Records(Sale, "InventoryJournal", "RecordType, Product, Layer", "Quantity, Amount", Data))
		.Equal("Expense FifoItem FirstLayer 5 10; Expense FifoItem SecondLayer 1 4");
	YAxUnit.ExpectThat(CBK_TestPosting.Transactions(Sale, Data)).Equal("Dr Bank 120; Dr CostOfSales 14; Cr Income 120; Cr Inventory 14");

EndProcedure

Procedure UnpostingAndReposting() Export

	Data = CBK_TestPosting.NewAccountingData();

	CBK_TestPosting.NewStock(Data, Data.Item, 10, 50);

	CBK_TestPosting.CheckUnpostingAndReposting(CBK_TestPosting.NewPostedDocument("CashSale", '20240110', Data, Data.Item, 4, 20), Data);

EndProcedure

Procedure NotEnoughStock() Export

	Data = CBK_TestPosting.NewAccountingData();

	CBK_TestPosting.NewStock(Data, Data.Item, 10, 50);
	Sale = CBK_TestPosting.NewDocumentObject("CashSale", '20240110', Data);
	CBK_TestPosting.AddLine(Sale, Data.Item, 11, 20);

	CBK_TestPosting.CheckPostingIsRefused(Sale, "insufficient balance of 1 at the Test location");

EndProcedure

Procedure StockReceivedLater() Export

	Data = CBK_TestPosting.NewAccountingData();

	CBK_TestPosting.NewStock(Data, Data.Item, 10, 50, '20240115');
	Sale = CBK_TestPosting.NewDocumentObject("CashSale", '20240110', Data);
	CBK_TestPosting.AddLine(Sale, Data.Item, 4, 20);

	CBK_TestPosting.CheckPostingIsRefused(Sale, "insufficient balance of 4");

EndProcedure

#EndRegion

#Region SalesTax

Procedure SalesTax() Export

	Data = CBK_TestPosting.NewAccountingData();

	CBK_TestPosting.NewSalesTax(Data);
	Sale = CBK_TestPosting.NewDocumentObject("CashSale", '20240110', Data);
	CBK_TestPosting.AddTaxedLine(Sale, Data, 40);
	CBK_TestPosting.Post(Sale);

	YAxUnit.ExpectThat(CBK_TestPosting.Transactions(Sale.Ref, Data)).Equal("Dr Bank 44; Cr Income 40; Cr TaxPayable 4");
	YAxUnit.ExpectThat(CBK_TestPosting.Records(Sale.Ref, "SalesTaxCollected", "RecordType, AccountingMethod, Agency, Status", "TaxAmountRC", Data))
		.Equal("Receipt Accrual Agency Charged 4; Receipt Cash Agency Charged 4");
	YAxUnit.ExpectThat(CBK_TestPosting.Records(Sale.Ref, "SalesTaxBase", "ChargeDocument", "GrossSaleRC, TaxableSaleRC, TaxAmountRC", Data))
		.Equal("ThisDocument 40 40 4");

EndProcedure

#EndRegion

#Region LotsAndSerialNumbers

Procedure Lot() Export

	Data = CBK_TestPosting.NewAccountingData();

	CBK_TestPosting.NewProduct(Data, "LotItem", New Structure("UseLots", True));
	Data.Insert("Lot", CBK_TestData.NewCatalogItem("Lots", "Test lot", New Structure("Owner", Data.LotItem)));
	CBK_TestPosting.NewStock(Data, Data.LotItem, 10, 50);
	CBK_TestPosting.Post(CBK_TestPosting.NewDocumentObject("LotsAdjustment", '20240102', Data,
		New Structure("Product, Lot, Quantity", Data.LotItem, Data.Lot, 10)));

	Sale = CBK_TestPosting.NewPostedDocument("CashSale", '20240110', Data, Data.LotItem, 4, 20, , New Structure("Lot", Data.Lot));

	YAxUnit.ExpectThat(CBK_TestPosting.Records(Sale, "Lots", "RecordType, Product, Location, Lot", "Quantity", Data))
		.Equal("Expense LotItem Location Lot 4");

EndProcedure

Procedure SerialNumber() Export

	Data = CBK_TestPosting.NewAccountingData();

	Sale = NewSaleOfSerialNumber(Data, '20240110');
	CBK_TestPosting.Post(Sale);

	YAxUnit.ExpectThat(CBK_TestPosting.Records(Sale.Ref, "SerialNumbersOnHand", "RecordType, SerialNumber", "Quantity", Data)).Equal("Expense SerialNumber 1");
	YAxUnit.ExpectThat(CBK_TestPosting.Records(Sale.Ref, "SerialNumbersSold", "RecordType, SerialNumber, Document", "Quantity", Data))
		.Equal("Receipt SerialNumber ThisDocument 1");

EndProcedure

Procedure SoldSerialNumber() Export

	Data = CBK_TestPosting.NewAccountingData();

	CBK_TestPosting.Post(NewSaleOfSerialNumber(Data, '20240110'));

	CBK_TestPosting.CheckPostingIsRefused(NewSaleOfSerialNumber(Data, '20240111'), "not available on hand");

EndProcedure

#EndRegion

#EndRegion

#Region Private

Function NewSaleOfSerialNumber(Data, DocumentDate)

	If Not Data.Property("SerialItem") Then
		CBK_TestPosting.NewProduct(Data, "SerialItem", New Structure("UseSerialNumbers, UseSerialNumbersOnGoodsReception", True, True));
		Data.Insert("SerialNumber",
			CBK_TestData.NewCatalogItem("SerialNumbers", "Test serial number", New Structure("Owner", Data.SerialItem)));
		CBK_TestPosting.NewStock(Data, Data.SerialItem, 3, 15);

		Adjustment = CBK_TestPosting.NewDocumentObject("SerialNumbersAdjustment", '20240102', Data, New Structure("Product", Data.SerialItem));
		FillPropertyValues(Adjustment.SerialNumbers.Add(), New Structure("SerialNumber, Quantity", Data.SerialNumber, 1));
		CBK_TestPosting.Post(Adjustment);
	EndIf;

	Sale = CBK_TestPosting.NewDocumentObject("CashSale", DocumentDate, Data);
	Line = CBK_TestPosting.AddLine(Sale, Data.SerialItem, 1, 20);
	FillPropertyValues(Sale.SerialNumbers.Add(), New Structure("LineItemsLineID, SerialNumber", Line.LineID, Data.SerialNumber));

	Return Sale;

EndFunction

#EndRegion
