// Tests of posting of Document.Disassembly

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests.InTransaction()
		.Tag("Inventory")
		.AddTestSuite("Document Disassembly posting. All tests")
			.Before("TurnOptionsOff").After("RestoreFunctionalOptions")
			.AddServerTest("Components", "Posting. Moves the cost of the kit to the components")
			.AddServerTest("UnpostingAndReposting", "Clearing the posting and posting again. Records are removed and then are the same")
			.AddServerTest("NotEnoughKits", "Posting. Refuses when there are not enough kits in stock")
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

Procedure Components() Export

	Data = CBK_TestPosting.NewAccountingData();

	Disassembly = NewDisassembly(Data, 1);
	CBK_TestPosting.Post(Disassembly);

	YAxUnit.ExpectThat(CBK_TestPosting.Transactions(Disassembly.Ref, Data)).Equal("Dr Inventory 18; Cr Inventory 18");
	CBK_TestPosting.CheckAnalyticsMatchJournal(Disassembly.Ref, Data);
	YAxUnit.ExpectThat(CBK_TestPosting.StockMovements(Disassembly.Ref, Data))
		.Equal("Expense Kit - 0 18; Expense Kit Location 1 0; Receipt Item - 0 18; Receipt Item Location 3 0");
	YAxUnit.ExpectThat(CBK_TestPosting.Records(Disassembly.Ref, "InformationRegister.ItemLastCosts", "Product", "Cost", Data)).Equal("Item 6");

EndProcedure

Procedure UnpostingAndReposting() Export

	Data = CBK_TestPosting.NewAccountingData();

	Disassembly = NewDisassembly(Data, 1);
	CBK_TestPosting.Post(Disassembly);

	CBK_TestPosting.CheckUnpostingAndReposting(Disassembly.Ref, Data);

EndProcedure

Procedure NotEnoughKits() Export

	Data = CBK_TestPosting.NewAccountingData();

	Disassembly = NewDisassembly(Data, 3);

	CBK_TestPosting.CheckPostingIsRefused(Disassembly, "insufficient balance of 1");

EndProcedure

#EndRegion

#EndRegion

#Region Private

// A kit has three items. There are two kits in stock for 18 each.
Function NewDisassembly(Data, Quantity)

	CBK_TestPosting.NewProduct(Data, "Kit", New Structure("Disassembly", True));
	CBK_TestPosting.NewStock(Data, Data.Kit, 2, 36);

	Attributes = New Structure("Product, UnitSet, Unit, QtyUnits, QtyUM", Data.Kit, Data.UnitSet, Data.Unit, Quantity, Quantity);
	Attributes.Insert("WasteAccount",              Data.Waste);
	Attributes.Insert("DisassemblyExpenseAccount", Data.DisassemblyExpense);
	Attributes.Insert("LaborCostAllocation",       Enums.LaborCostAllocationTypes.OnExpenseAccount);
	Disassembly = CBK_TestPosting.NewDocumentObject("Disassembly", '20240110', Data, Attributes);

	CBK_TestPosting.AddLine(Disassembly, Data.Item, 3 * Quantity, 6, New Structure("QtyItem, CostPercent", 3, 100));

	Return Disassembly;

EndFunction

#EndRegion
