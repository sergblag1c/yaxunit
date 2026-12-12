// Tests of the manager module of Catalog.TaxLines

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests.InTransaction()
		.Tag("Accounting core")
		.AddTestSuite("Catalog TaxLines. Manager module")
			.AddServerTest("NaturalKeyFields", "NaturalKeyFields(). Returns the form name and the description")
			.AddServerTest("PresentationGetProcessing", "Presentation. Consists of the form name and the description")
	;

EndProcedure

Procedure NaturalKeyFields() Export

	Result = Catalogs.TaxLines.NaturalKeyFields();

	YAxUnit.ExpectThat(Result.Count()).Equal(2);
	YAxUnit.ExpectThat(Result[0]).Equal("FormName");
	YAxUnit.ExpectThat(Result[1]).Equal("Description");

EndProcedure

Procedure PresentationGetProcessing() Export

	TaxLine = CBK_TestData.NewCatalogItem("TaxLines", "Test tax line", New Structure("FormName", "Test form"));

	YAxUnit.ExpectThat(String(TaxLine)).Equal("Test form: Test tax line");

EndProcedure

#EndRegion
