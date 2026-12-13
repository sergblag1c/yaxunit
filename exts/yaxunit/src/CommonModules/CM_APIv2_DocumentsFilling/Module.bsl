// Tests of CommonModule.APIv2_DocumentsFilling

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests
		.Tag("API, webhooks and data mart")
		.AddTestSuite("Common module APIv2_DocumentsFilling. SetSerialNumbers()")
			.AddServerTest("SetSerialNumbers", "SetSerialNumbers(). Links the numbers to the line, creates a missing identifier")
				.WithParameters("Line 1")
				.WithParameters("")
	;

EndProcedure

Procedure SetSerialNumbers(LineID) Export

	LineItem = New Structure("LineID", LineID);
	Table = New ValueTable;
	Table.Columns.Add("LineItemsLineID");
	Table.Columns.Add("SerialNumber");

	APIv2_DocumentsFilling.SetSerialNumbers(LineItem, StrSplit("A1,A2", ","), Table);

	YAxUnit.ExpectThat(Table.Count()).Equal(2);
	YAxUnit.ExpectThat(Table[1].SerialNumber).Equal("A2");
	YAxUnit.ExpectThat(Table[0].LineItemsLineID).Equal(LineItem.LineID);
	YAxUnit.ExpectThat(IsBlankString(LineItem.LineID)).IsFalse();
	YAxUnit.ExpectThat(LineID = "" Or LineItem.LineID = LineID).IsTrue();

EndProcedure

#EndRegion
