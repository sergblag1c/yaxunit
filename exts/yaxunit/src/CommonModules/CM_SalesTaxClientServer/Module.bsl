// Tests of CommonModule.SalesTaxClientServer

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests
		.Tag("Sales tax")
		.AddTestSuite("Common module SalesTaxClientServer. GetSalesTaxRatePresentation()")
			.AddServerTest("GetSalesTaxRatePresentation", "GetSalesTaxRatePresentation(). Rate, presentation")
				.WithParameters(8.25, "NY (8.25%)")
				.WithParameters(7, "NY (7%)")
	;

EndProcedure

Procedure GetSalesTaxRatePresentation(Rate, ExpectedText) Export

	YAxUnit.ExpectThat(SalesTaxClientServer.GetSalesTaxRatePresentation("NY", Rate)).Equal(ExpectedText);

EndProcedure

#EndRegion
