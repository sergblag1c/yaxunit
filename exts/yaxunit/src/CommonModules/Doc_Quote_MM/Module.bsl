// Tests of the manager module of Document.Quote

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests.InTransaction()
		.Tag("Sales")
		.AddTestSuite("Document Quote. IsOpen()")
			.AddServerTest("IsOpen", "IsOpen(). Cancelled, result")
				.WithParameters(False, True)
				.WithParameters(True, False)
			.AddServerTest("IsOpen_Empty", "IsOpen(). True for a new document")
	;

EndProcedure

Procedure IsOpen(Cancelled, ExpectedResult) Export

	Document = CBK_TestData.NewDocument("Quote", '20240115', New Structure("Cancelled", Cancelled));

	YAxUnit.ExpectThat(Documents.Quote.IsOpen(Document)).Equal(ExpectedResult);

EndProcedure

Procedure IsOpen_Empty() Export

	YAxUnit.ExpectThat(Documents.Quote.IsOpen(Documents.Quote.EmptyRef())).IsTrue();

EndProcedure

#EndRegion
