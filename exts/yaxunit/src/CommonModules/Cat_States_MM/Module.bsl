// Tests of the manager module of Catalog.States

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests
		.Tag("Shared lists")
		.AddTestSuite("Catalog States. StateInUS()")
			.AddServerTest("StateInUS", "StateInUS(). Code, name, result")
				.WithParameters("NY", "New York", True)
				.WithParameters("NY", "Texas", False)
				.WithParameters("QQ", "Nowhere", False)
	;

EndProcedure

Procedure StateInUS(Code, Name, ExpectedResult) Export

	YAxUnit.ExpectThat(Catalogs.States.StateInUS(Code, Name)).Equal(ExpectedResult);

EndProcedure

#EndRegion
