// Tests of CommonModule.DocumentsBeforeWrite

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests
		.Tag("Document engine")
		.AddTestSuite("Common module DocumentsBeforeWrite. FillLineId()")
			.AddServerTest("FillLineId", "FillLineId(). Fills empty identifiers and keeps the existing ones")
	;

EndProcedure

Procedure FillLineId() Export

	Table = New ValueTable;
	Table.Columns.Add("LineID", New TypeDescription("String"));
	Table.Add().LineID = "existing";
	Table.Add();
	Table.Add();

	DocumentsBeforeWrite.FillLineId(Table);

	YAxUnit.ExpectThat(Table[0].LineID).Equal("existing");
	YAxUnit.ExpectThat(StrLen(Table[1].LineID)).Equal(36);
	YAxUnit.ExpectThat(Table[1].LineID = Table[2].LineID).IsFalse();

EndProcedure

#EndRegion
