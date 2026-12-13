// Tests of the manager module of DataProcessor.DataImportV20

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests
		.Tag("Data import and conversion")
		.AddTestSuite("Data processor DataImportV20. Attribute lists")
			.AddServerTest("CheckAttibuteCanBeCreatedByName", "CheckAttibuteCanBeCreatedByName(). Import type, column, type")
				.WithParameters("Items", "UoM", "CatalogRef.UnitSets")
				.WithParameters("Items", "ProductCategory", "CatalogRef.ProductCategories")
				.WithParameters("CustomersVendors", "CustomerPriceLevel", "CatalogRef.PriceLevels")
				.WithParameters("Addresses", "SalesPerson", "CatalogRef.SalesPeople")
			.AddServerTest("CheckAttributeHasComplexStringAndReferenceType", "CheckAttributeHasComplexStringAndReferenceType(). Import type, column, type")
				.WithParameters("Items", "ProductParent", "CatalogRef.Products")
				.WithParameters("Classes", "SubClassOf", "CatalogRef.Classes")
				.WithParameters("ChartOfAccounts", "AccountParent", "ChartOfAccountsRef.ChartOfAccounts")
			.AddServerTest("UnknownAttributes", "CheckAttibuteCanBeCreatedByName() and CheckAttributeHasComplexStringAndReferenceType(). Undefined for unknown names")
				.WithParameters("Items", "Missing")
				.WithParameters("Missing", "UoM")
			.AddServerTest("GetAvailableBillPaymentLineDocTypes", "GetAvailableBillPaymentLineDocTypes(). Names of existing documents")
	;

EndProcedure

Procedure CheckAttibuteCanBeCreatedByName(ActionType, ColumnName, ExpectedTypeName) Export

	Result = DataProcessors.DataImportV20.CheckAttibuteCanBeCreatedByName(ActionType, ColumnName);

	YAxUnit.ExpectThat(Result.ColumnType = Type(ExpectedTypeName)).IsTrue();

EndProcedure

Procedure CheckAttributeHasComplexStringAndReferenceType(ActionType, ColumnName, ExpectedTypeName) Export

	Result = DataProcessors.DataImportV20.CheckAttributeHasComplexStringAndReferenceType(ActionType, ColumnName);

	YAxUnit.ExpectThat(Result.ColumnType = Type(ExpectedTypeName)).IsTrue();

EndProcedure

Procedure UnknownAttributes(ActionType, ColumnName) Export

	YAxUnit.ExpectThat(DataProcessors.DataImportV20.CheckAttibuteCanBeCreatedByName(ActionType, ColumnName)).IsUndefined();
	YAxUnit.ExpectThat(DataProcessors.DataImportV20.CheckAttributeHasComplexStringAndReferenceType(ActionType, ColumnName)).IsUndefined();

EndProcedure

Procedure GetAvailableBillPaymentLineDocTypes() Export

	For Each Item In DataProcessors.DataImportV20.GetAvailableBillPaymentLineDocTypes() Do
		YAxUnit.ExpectThat(Metadata.Documents.Find(Item.MetadataName), Item.Name).IsNotUndefined();
	EndDo;

EndProcedure

#EndRegion
