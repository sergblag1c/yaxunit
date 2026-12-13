// Tests of CommonModule.DataImportToolStagingFormProcessingServer

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests
		.Tag("Data import and conversion")
		.AddTestSuite("Common module DataImportToolStagingFormProcessingServer. CapitalizedImportTypeName()")
			.AddServerTest("CapitalizedImportTypeName", "CapitalizedImportTypeName(). Name, result")
				.WithParameters("chart of accounts", "Chart of Accounts")
				.WithParameters("sales  invoices", "Sales Invoices")
				.WithParameters("", "")
	;

EndProcedure

Procedure CapitalizedImportTypeName(Name, ExpectedName) Export

	YAxUnit.ExpectThat(DataImportToolStagingFormProcessingServer.CapitalizedImportTypeName(Name)).Equal(ExpectedName);

EndProcedure

#EndRegion
