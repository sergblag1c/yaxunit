// Tests of posting of Document.Assembly

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests.InTransaction()
		.Tag("Inventory")
		.AddTestSuite("Document Assembly posting. All tests")
			.Before("TurnOptionsOff").After("RestoreFunctionalOptions")
			.AddServerTest("ComponentsServicesAndWaste", "Posting. The cost of the kit is components less waste plus services")
			.AddServerTest("LastCost", "Posting. Sets the last cost of the kit to the cost of one unit")
			.AddServerTest("UnpostingAndReposting", "Clearing the posting and posting again. Records are removed and then are the same")
			.AddServerTest("NotEnoughComponents", "Posting. Refuses when there are not enough components in stock")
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

Procedure ComponentsServicesAndWaste() Export

	Data = CBK_TestPosting.NewAccountingData();

	Assembly = NewAssembly(Data);
	CBK_TestPosting.Post(Assembly);

	// Components 30 - waste 15 + services 20 = 35.
	YAxUnit.ExpectThat(CBK_TestPosting.Transactions(Assembly.Ref, Data)).Equal("Dr Inventory 35; Dr Waste 15; Cr Expense 20; Cr Inventory 30");
	CBK_TestPosting.CheckAnalyticsMatchJournal(Assembly.Ref, Data);
	YAxUnit.ExpectThat(CBK_TestPosting.StockMovements(Assembly.Ref, Data))
		.Equal("Expense Item - 0 30; Expense Item Location 6 0; Receipt Kit - 0 35; Receipt Kit Location 2 0");

EndProcedure

Procedure LastCost() Export

	Data = CBK_TestPosting.NewAccountingData();

	Assembly = NewAssembly(Data);
	CBK_TestPosting.Post(Assembly);

	YAxUnit.ExpectThat(CBK_TestPosting.Records(Assembly.Ref, "InformationRegister.ItemLastCosts", "Product", "Cost", Data)).Contains("Kit 17.5");

EndProcedure

Procedure UnpostingAndReposting() Export

	Data = CBK_TestPosting.NewAccountingData();

	Assembly = NewAssembly(Data);
	CBK_TestPosting.Post(Assembly);

	CBK_TestPosting.CheckUnpostingAndReposting(Assembly.Ref, Data);

EndProcedure

Procedure NotEnoughComponents() Export

	Data = CBK_TestPosting.NewAccountingData();

	Assembly = NewAssembly(Data, 5);

	CBK_TestPosting.CheckPostingIsRefused(Assembly, "insufficient balance of 1");

EndProcedure

#EndRegion

#EndRegion

#Region Private

// Two kits of three items each, a half of the items is waste. There are also services for 20.
Function NewAssembly(Data, ItemsInStock = 10)

	CBK_TestPosting.NewStock(Data, Data.Item, ItemsInStock, ItemsInStock * 5);
	CBK_TestPosting.NewProduct(Data, "Kit", New Structure("Assembly", True));

	Assembly = CBK_TestPosting.NewDocumentObject("Assembly", '20240110', Data);
	FillPropertyValues(Assembly, New Structure("Product, UnitSet, Unit, QtyUnits, QtyUM, WasteAccount",
		Data.Kit, Data.UnitSet, Data.Unit, 2, 2, Data.Waste));

	CBK_TestPosting.AddLine(Assembly, Data.Item, 6, 5,
		New Structure("QtyItem, WastePercent, WasteQtyUnits, WasteQtyUM, WasteTotal", 3, 50, 3, 3, 15));

	Service = Assembly.Services.Add();
	FillPropertyValues(Service, New Structure("LineID, Product, UnitSet, Unit", New UUID, Data.Service, Data.UnitSet, Data.Unit));
	FillPropertyValues(Service, New Structure("QtyItem, QtyUnits, QtyUM, PriceUnits, LineTotal", 1, 2, 2, 10, 20));

	Assembly.WasteSubtotal    = 15;
	Assembly.ServicesSubtotal = 20;
	Assembly.DocumentTotal    = 50;

	Return Assembly;

EndFunction

#EndRegion
