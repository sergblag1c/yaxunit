// Tests of posting of Document.SerialNumbersAdjustment

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests.InTransaction()
		.Tag("Inventory")
		.AddTestSuite("Document SerialNumbersAdjustment posting. All tests")
			.Before("TurnLotsOn").After("RestoreFunctionalOptions")
			.AddServerTest("Receipt", "Posting. A positive quantity puts the serial number on hand")
			.AddServerTest("Expense", "Posting. A negative quantity takes it out of stock. Marked as sold, records of sold numbers")
				.WithParameters(False, "")
				.WithParameters(True, "Receipt SerialItem SerialNumber ThisDocument 1")
			.AddServerTest("ReturnOfSold", "Posting. A sold serial number that is put on hand again is not sold any more")
			.AddServerTest("UnpostingAndReposting", "Clearing the posting and posting again. Records are removed and then are the same")
			.AddServerTest("NotOnHand", "Posting. Refuses to take out a serial number that is not on hand")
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

Procedure Receipt() Export

	Data = CBK_TestPosting.NewAccountingData();

	Adjustment = NewAdjustment(Data, '20240110', 1);
	CBK_TestPosting.Post(Adjustment);

	YAxUnit.ExpectThat(CBK_TestPosting.AllRecords(Adjustment.Ref, Data)).Equal("SerialNumbersOnHand: Receipt SerialItem SerialNumber - 1");

EndProcedure

Procedure Expense(MarkAsSold, ExpectedSold) Export

	Data = CBK_TestPosting.NewAccountingData();

	CBK_TestPosting.Post(NewAdjustment(Data, '20240110', 1));
	Adjustment = NewAdjustment(Data, '20240111', -1, MarkAsSold);
	CBK_TestPosting.Post(Adjustment);

	YAxUnit.ExpectThat(CBK_TestPosting.Records(Adjustment.Ref, "SerialNumbersOnHand", "RecordType, Product, SerialNumber", "Quantity", Data))
		.Equal("Expense SerialItem SerialNumber 1");
	YAxUnit.ExpectThat(CBK_TestPosting.Records(Adjustment.Ref, "SerialNumbersSold", "RecordType, Product, SerialNumber, Document", "Quantity", Data))
		.Equal(ExpectedSold);

EndProcedure

Procedure ReturnOfSold() Export

	Data = CBK_TestPosting.NewAccountingData();

	CBK_TestPosting.Post(NewAdjustment(Data, '20240110', 1));
	Sale = NewAdjustment(Data, '20240111', -1, True);
	CBK_TestPosting.Post(Sale);
	Data.Insert("Sale", Sale.Ref);
	Adjustment = NewAdjustment(Data, '20240112', 1);
	CBK_TestPosting.Post(Adjustment);

	YAxUnit.ExpectThat(CBK_TestPosting.Records(Adjustment.Ref, "SerialNumbersSold", "RecordType, SerialNumber, Document", "Quantity", Data))
		.Equal("Expense SerialNumber Sale 1");

EndProcedure

Procedure UnpostingAndReposting() Export

	Data = CBK_TestPosting.NewAccountingData();

	Adjustment = NewAdjustment(Data, '20240110', 1);
	CBK_TestPosting.Post(Adjustment);

	CBK_TestPosting.CheckUnpostingAndReposting(Adjustment.Ref, Data);

EndProcedure

Procedure NotOnHand() Export

	Data = CBK_TestPosting.NewAccountingData();

	CBK_TestPosting.CheckPostingIsRefused(NewAdjustment(Data, '20240110', -1), "not available on hand");

EndProcedure

#EndRegion

#EndRegion

#Region Private

Function NewAdjustment(Data, DocumentDate, Quantity, MarkAsSold = False)

	If Not Data.Property("SerialItem") Then
		CBK_TestPosting.NewProduct(Data, "SerialItem", New Structure("UseSerialNumbers, UseSerialNumbersOnGoodsReception", True, True));
		Data.Insert("SerialNumber",
			CBK_TestData.NewCatalogItem("SerialNumbers", "Test serial number", New Structure("Owner", Data.SerialItem)));
	EndIf;

	Adjustment = CBK_TestPosting.NewDocumentObject("SerialNumbersAdjustment", DocumentDate, Data, New Structure("Product", Data.SerialItem));

	Line = Adjustment.SerialNumbers.Add();
	Line.SerialNumber = Data.SerialNumber;
	Line.Quantity     = Quantity;
	Line.MarkAsSold   = MarkAsSold;

	Return Adjustment;

EndFunction

#EndRegion
