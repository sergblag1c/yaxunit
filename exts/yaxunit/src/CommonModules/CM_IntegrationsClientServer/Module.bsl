// Tests of CommonModule.IntegrationsClientServer

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests
		.Tag("Third-party integrations")
		.AddTestSuite("Common module IntegrationsClientServer. IsCloudCommerceSource()")
			.AddServerTest("IsCloudCommerceSource", "IsCloudCommerceSource(). Source, result")
				.WithParameters("DIT", True)
				.WithParameters("INTCC", True)
				.WithParameters("INTCP", True)
				.WithParameters("APIV2", False)
	;

EndProcedure

Procedure IsCloudCommerceSource(SourceName, ExpectedResult) Export

	YAxUnit.ExpectThat(IntegrationsClientServer.IsCloudCommerceSource(Enums.DataSources[SourceName])).Equal(ExpectedResult);

EndProcedure

#EndRegion
