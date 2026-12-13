// Tests of posting of Document.LotsAdjustment

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests.InTransaction()
		.Tag("Inventory")
		.AddTestSuite("Document LotsAdjustment posting. All tests")
			.Before("TurnLotsOn").After("RestoreFunctionalOptions")
			.AddServerTest("Increase", "Posting. A positive quantity is a receipt of the lot")
			.AddServerTest("Decrease", "Posting. A negative quantity is an expense of the lot")
			.AddServerTest("UnpostingAndReposting", "Clearing the posting and posting again. Records are removed and then are the same")
			.AddServerTest("NotEnoughLot", "Posting. Refuses to take out more than there is of the lot")
	;

EndProcedure

#Region SuiteHandlers

Procedure TurnLotsOn() Export

	CBK_TestPosting.SetFunctionalOptions("EnableLots");

EndProcedure

Procedure RestoreFunctionalOptions() Export

	CBK_TestData.RestoreFunctionalOptionConstants();

EndProcedure

#EndRegion

#Region AllTests

Procedure Increase() Export

	Data = CBK_TestPosting.NewAccountingData();

	Adjustment = NewAdjustment(Data, 10);
	CBK_TestPosting.Post(Adjustment);

	YAxUnit.ExpectThat(CBK_TestPosting.AllRecords(Adjustment.Ref, Data)).Equal("Lots: Receipt LotItem Location Lot 10");

EndProcedure

Procedure Decrease() Export

	Data = CBK_TestPosting.NewAccountingData();

	CBK_TestPosting.Post(NewAdjustment(Data, 10));
	Adjustment = NewAdjustment(Data, -7);
	CBK_TestPosting.Post(Adjustment);

	YAxUnit.ExpectThat(CBK_TestPosting.AllRecords(Adjustment.Ref, Data)).Equal("Lots: Expense LotItem Location Lot 7");

EndProcedure

Procedure UnpostingAndReposting() Export

	Data = CBK_TestPosting.NewAccountingData();

	Adjustment = NewAdjustment(Data, 10);
	CBK_TestPosting.Post(Adjustment);

	CBK_TestPosting.CheckUnpostingAndReposting(Adjustment.Ref, Data);

EndProcedure

Procedure NotEnoughLot() Export

	Data = CBK_TestPosting.NewAccountingData();

	CBK_TestPosting.Post(NewAdjustment(Data, 10));

	CBK_TestPosting.CheckPostingIsRefused(NewAdjustment(Data, -12), "insufficient balance of 2");

EndProcedure

#EndRegion

#EndRegion

#Region Private

Function NewAdjustment(Data, Quantity)

	If Not Data.Property("LotItem") Then
		CBK_TestPosting.NewProduct(Data, "LotItem", New Structure("UseLots", True));
		Data.Insert("Lot", CBK_TestData.NewCatalogItem("Lots", "Test lot", New Structure("Owner", Data.LotItem)));
		CBK_TestPosting.NewStock(Data, Data.LotItem, 10, 50);
	EndIf;

	// Later documents have later dates.
	Return CBK_TestPosting.NewDocumentObject("LotsAdjustment", ?(Quantity > 0, '20240110', '20240111'), Data,
		New Structure("Product, Lot, Quantity", Data.LotItem, Data.Lot, Quantity));

EndFunction

#EndRegion
