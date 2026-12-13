// Tests of CommonModule.CpCloudPayables

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests
		.Tag("Third-party integrations")
		.AddTestSuite("Common module CpCloudPayables. Account types")
			.AddServerTest("AccountTypeMappings", "Mappings of account types. Restore the type after the export and the import")
				.WithParameters("AccountsPayable")
				.WithParameters("AccountsReceivable")
				.WithParameters("Bank")
				.WithParameters("CostOfSales")
				.WithParameters("Equity")
				.WithParameters("Expense")
				.WithParameters("FixedAsset")
				.WithParameters("Income")
				.WithParameters("LongTermLiability")
				.WithParameters("OtherNonCurrentAsset")
				.WithParameters("OtherCurrentAsset")
				.WithParameters("OtherCurrentLiability")
				.WithParameters("OtherExpense")
				.WithParameters("OtherIncome")
				.WithParameters("NonPosting")
			.AddServerTest("AccountTypeMappings_NotSupported", "Mappings of account types. Types that have no pair")
		.AddTestSuite("Common module CpCloudPayables. FieldMustBeFilled()")
			.AddServerTest("FieldMustBeFilled", "FieldMustBeFilled(). Field of a company, result")
				.WithParameters("Country", True)
				.WithParameters("FederalIDType", True)
				.WithParameters("Email", False)
	;

EndProcedure

#Region Accounttypes

Procedure AccountTypeMappings(TypeName) Export

	Value = Enums.AccountTypes[TypeName];

	Staging = CpCloudPayables.MappingAccountTypeValueExternalToStaging(CpCloudPayables.MappingAccountTypeValueLiveToExternal(Value));

	YAxUnit.ExpectThat(Staging).Equal(CpCloudPayables.MappingAccountTypeValueLiveToStaging(Value));
	YAxUnit.ExpectThat(CpCloudPayables.MappingAccountTypeValueStagingToLive(Staging)).Equal(Value);

EndProcedure

Procedure AccountTypeMappings_NotSupported() Export

	Unspecified = Enums.CpBillChartOfAccountType.Unspecified;

	YAxUnit.ExpectThat(CpCloudPayables.MappingAccountTypeValueLiveToExternal(Enums.AccountTypes.Inventory)).Equal("0");
	YAxUnit.ExpectThat(CpCloudPayables.MappingAccountTypeValueLiveToStaging(Enums.AccountTypes.Inventory)).Equal(Unspecified);
	YAxUnit.ExpectThat(CpCloudPayables.MappingAccountTypeValueStagingToLive(Unspecified)).Equal(Enums.AccountTypes.EmptyRef());
	YAxUnit.ExpectThat(CpCloudPayables.MappingAccountTypeValueExternalToStaging("99")).Equal(Enums.CpBillChartOfAccountType.EmptyRef());

EndProcedure

#EndRegion

#Region FieldMustBeFilled

Procedure FieldMustBeFilled(FieldName, ExpectedResult) Export

	YAxUnit.ExpectThat(CpCloudPayables.FieldMustBeFilled(Catalogs.Companies.EmptyRef(), FieldName)).Equal(ExpectedResult);
	YAxUnit.ExpectThat(CpCloudPayables.FieldMustBeFilled(Catalogs.Products.EmptyRef(), FieldName)).IsFalse();

EndProcedure

#EndRegion

#EndRegion
