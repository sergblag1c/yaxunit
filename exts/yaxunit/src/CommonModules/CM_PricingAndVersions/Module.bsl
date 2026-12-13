// Tests of CommonModule.PricingAndVersions

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests
		.Tag("Administration and access")
		.AddTestSuite("Common module PricingAndVersions. CheckVersionNumber()")
			.AddServerTest("CheckVersionNumber", "CheckVersionNumber(). Version, result")
				.WithParameters("0", True)
				.WithParameters("9", True)
				.WithParameters("10", False)
				.WithParameters("-1", False)
				.WithParameters("ABC", False)
	;

EndProcedure

Procedure CheckVersionNumber(VersionNumber, ExpectedResult) Export

	YAxUnit.ExpectThat(PricingAndVersions.CheckVersionNumber(VersionNumber)).Equal(ExpectedResult);

EndProcedure

#EndRegion
