// Tests of posting of Document.WarehouseTransfer

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests.InTransaction()
		.Tag("Inventory")
		.AddTestSuite("Document WarehouseTransfer posting. All tests")
			.Before("TurnOptionsOff").After("RestoreFunctionalOptions")
			.AddServerTest("Transfer", "Posting. Moves the quantity between locations and makes no accounting transaction")
			.AddServerTest("UnpostingAndReposting", "Clearing the posting and posting again. Records are removed and then are the same")
			.AddServerTest("NotEnoughStock", "Posting. Refuses to transfer more than there is in stock")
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

Procedure Transfer() Export

	Data = CBK_TestPosting.NewAccountingData();

	Transfer = NewTransfer(Data, 3);
	CBK_TestPosting.Post(Transfer);

	YAxUnit.ExpectThat(CBK_TestPosting.StockMovements(Transfer.Ref, Data)).Equal("Expense Item Location 3 0; Receipt Item SecondLocation 3 0");
	YAxUnit.ExpectThat(CBK_TestPosting.Transactions(Transfer.Ref, Data)).Equal("");

EndProcedure

Procedure UnpostingAndReposting() Export

	Data = CBK_TestPosting.NewAccountingData();

	Transfer = NewTransfer(Data, 3);
	CBK_TestPosting.Post(Transfer);

	CBK_TestPosting.CheckUnpostingAndReposting(Transfer.Ref, Data);

EndProcedure

Procedure NotEnoughStock() Export

	Data = CBK_TestPosting.NewAccountingData();

	Transfer = NewTransfer(Data, 30);

	CBK_TestPosting.CheckPostingIsRefused(Transfer, "insufficient balance of 20 at the Test location");

EndProcedure

#EndRegion

#EndRegion

#Region Private

Function NewTransfer(Data, Quantity)

	CBK_TestPosting.NewStock(Data, Data.Item, 10, 50);

	Transfer = CBK_TestPosting.NewDocumentObject("WarehouseTransfer", '20240110', Data,
		New Structure("LocationFrom, LocationTo", Data.Location, Data.SecondLocation));
	CBK_TestPosting.AddLine(Transfer, Data.Item, Quantity, 0);

	Return Transfer;

EndFunction

#EndRegion
