// Tests of posting of Document.ItemAdjustment

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests.InTransaction()
		.Tag("Inventory")
		.AddTestSuite("Document ItemAdjustment posting. All tests")
			.Before("TurnOptionsOff").After("RestoreFunctionalOptions")
			.AddServerTest("Increase", "Posting. Puts the quantity and the amount in stock")
			.AddServerTest("QuantityOnly", "Posting. A quantity without an amount does not change the cost")
			.AddServerTest("Decrease", "Posting. Takes the quantity and the amount out of stock")
			.AddServerTest("UnpostingAndReposting", "Clearing the posting and posting again. Records are removed and then are the same")
			.AddServerTest("NotEnoughStock", "Posting. Refuses to take out more than there is in stock")
			.AddServerTest("UnpostingOfUsedStock", "Clearing the posting. Refuses when the stock is already sold")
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

Procedure Increase() Export

	Data = CBK_TestPosting.NewAccountingData();

	Adjustment = CBK_TestPosting.NewStock(Data, Data.Item, 10, 50);

	YAxUnit.ExpectThat(CBK_TestPosting.Transactions(Adjustment, Data)).Equal("Dr Inventory 50; Cr Expense 50");
	CBK_TestPosting.CheckAnalyticsMatchJournal(Adjustment, Data);
	YAxUnit.ExpectThat(CBK_TestPosting.StockMovements(Adjustment, Data)).Equal("Receipt Item - 0 50; Receipt Item Location 10 0");

EndProcedure

Procedure QuantityOnly() Export

	Data = CBK_TestPosting.NewAccountingData();

	CBK_TestPosting.NewStock(Data, Data.Item, 10, 50);
	Adjustment = CBK_TestPosting.NewStock(Data, Data.Item, -4, 0, '20240111');

	YAxUnit.ExpectThat(CBK_TestPosting.Transactions(Adjustment, Data)).Equal("");
	YAxUnit.ExpectThat(CBK_TestPosting.StockMovements(Adjustment, Data)).Equal("Expense Item Location 4 0");

EndProcedure

Procedure Decrease() Export

	Data = CBK_TestPosting.NewAccountingData();

	CBK_TestPosting.NewStock(Data, Data.Item, 10, 50);
	Adjustment = CBK_TestPosting.NewStock(Data, Data.Item, -4, -20, '20240111');

	YAxUnit.ExpectThat(CBK_TestPosting.Transactions(Adjustment, Data)).Equal("Dr Expense 20; Cr Inventory 20");
	YAxUnit.ExpectThat(CBK_TestPosting.StockMovements(Adjustment, Data)).Equal("Expense Item - 0 20; Expense Item Location 4 0");

EndProcedure

Procedure UnpostingAndReposting() Export

	Data = CBK_TestPosting.NewAccountingData();

	CBK_TestPosting.CheckUnpostingAndReposting(CBK_TestPosting.NewStock(Data, Data.Item, 10, 50), Data);

EndProcedure

Procedure NotEnoughStock() Export

	Data = CBK_TestPosting.NewAccountingData();

	CBK_TestPosting.NewStock(Data, Data.Item, 10, 50);
	Adjustment = CBK_TestPosting.NewDocumentObject("ItemAdjustment", '20240111', Data,
		New Structure("Product, IncomeExpenseAccount, Quantity", Data.Item, Data.Expense, -12));

	CBK_TestPosting.CheckPostingIsRefused(Adjustment, "insufficient balance of 2");

EndProcedure

Procedure UnpostingOfUsedStock() Export

	Data = CBK_TestPosting.NewAccountingData();

	Adjustment = CBK_TestPosting.NewStock(Data, Data.Item, 10, 50);
	CBK_TestPosting.NewPostedDocument("CashSale", '20240110', Data, Data.Item, 4, 20);

	CBK_TestPosting.CheckUnpostingIsRefused(Adjustment, "insufficient balance of 4");

EndProcedure

#EndRegion

#EndRegion
