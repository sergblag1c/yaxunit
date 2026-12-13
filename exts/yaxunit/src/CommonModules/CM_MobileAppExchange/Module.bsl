// Tests of CommonModule.MobileAppExchange

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests
		.Tag("API, webhooks and data mart")
		.AddTestSuite("Common module MobileAppExchange. Kinds of metadata objects")
			.AddServerTest("MetadataKinds", "IsChartOfAccount() and IsEnum(). Recognize metadata objects")
	;

EndProcedure

Procedure MetadataKinds() Export

	YAxUnit.ExpectThat(MobileAppExchange.IsChartOfAccount(Metadata.ChartsOfAccounts.ChartOfAccounts)).IsTrue();
	YAxUnit.ExpectThat(MobileAppExchange.IsChartOfAccount(Metadata.Catalogs.Companies)).IsFalse();
	YAxUnit.ExpectThat(MobileAppExchange.IsEnum(Metadata.Enums.FOB)).IsTrue();
	YAxUnit.ExpectThat(MobileAppExchange.IsEnum(Metadata.Catalogs.Companies)).IsFalse();
	YAxUnit.ExpectThat(MobileAppExchange.IsEnum("FOB")).IsFalse();

EndProcedure

#EndRegion
