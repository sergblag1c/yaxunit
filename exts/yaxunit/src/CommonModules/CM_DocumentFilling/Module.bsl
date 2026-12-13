// Tests of CommonModule.DocumentFilling

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests.InTransaction()
		.Tag("Document engine")
		.AddTestSuite("Common module DocumentFilling. CalculateDueDate()")
			.AddServerTest("CalculateDueDate_Terms", "CalculateDueDate(). Adds the days of the terms to the date")
			.AddServerTest("CalculateDueDate_NoTerms", "CalculateDueDate(). Returns an empty date without terms")
			.AddServerTest("CalculateDueDate_NoDate", "CalculateDueDate(). Returns an empty date without a document date")
	;

EndProcedure

Procedure CalculateDueDate_Terms() Export

	Terms = CBK_TestData.NewCatalogItem("PaymentTerms", "Test terms", New Structure("Days", 30));

	YAxUnit.ExpectThat(DocumentFilling.CalculateDueDate('20240115', Terms)).Equal('20240214');

EndProcedure

Procedure CalculateDueDate_NoTerms() Export

	Result = DocumentFilling.CalculateDueDate('20240115', Catalogs.PaymentTerms.EmptyRef());

	YAxUnit.ExpectThat(Result).Equal('00010101');

EndProcedure

Procedure CalculateDueDate_NoDate() Export

	Terms = CBK_TestData.NewCatalogItem("PaymentTerms", "Test terms", New Structure("Days", 30));

	YAxUnit.ExpectThat(DocumentFilling.CalculateDueDate('00010101', Terms)).Equal('00010101');

EndProcedure

#EndRegion
