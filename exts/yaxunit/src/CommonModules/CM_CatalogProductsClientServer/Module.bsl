// Tests of CommonModule.CatalogProductsClientServer

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests
		.Tag("Inventory")
		.AddTestSuite("Common module CatalogProductsClientServer. CheckNegativePrice()")
			.AddServerTest("CheckNegativePrice", "CheckNegativePrice(). Price, cost, cancel")
				.WithParameters(10, 5, False)
				.WithParameters(0, 0, False)
				.WithParameters(-1, 5, True)
				.WithParameters(10, -1, True)
	;

EndProcedure

Procedure CheckNegativePrice(Price, Cost, ExpectedCancel) Export

	Cancel = False;

	CatalogProductsClientServer.CheckNegativePrice(New Structure("Price, Cost", Price, Cost), Cancel, True);

	YAxUnit.ExpectThat(Cancel).Equal(ExpectedCancel);

EndProcedure

#EndRegion
