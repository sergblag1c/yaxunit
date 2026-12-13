// Tests of CommonModule.CloudCommerceDataImport

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests
		.Tag("Third-party integrations")
		.AddTestSuite("Common module CloudCommerceDataImport. All methods")
			.AddServerTest("TypedTable", "TypedTable(). Empty table with columns")
				.WithParameters("Locations")
				.WithParameters("SalesPeople")
				.WithParameters("Customers")
				.WithParameters("Products")
				.WithParameters("Orders")
				.WithParameters("CashSales")
			.AddServerTest("FirstDataString", "FirstDataString(). Skips the row of headers")
	;

EndProcedure

Procedure TypedTable(TypeName) Export

	Result = CloudCommerceDataImport.TypedTable(Enums.CloudCommerceTypes[TypeName]);

	YAxUnit.ExpectThat(TypeOf(Result) = Type("ValueTable")).IsTrue();
	YAxUnit.ExpectThat(Result.Count()).Equal(0);
	YAxUnit.ExpectThat(Result.Columns.Count()).GreaterThan(0);

EndProcedure

Procedure FirstDataString() Export

	YAxUnit.ExpectThat(CloudCommerceDataImport.FirstDataString(True)).Equal(4);
	YAxUnit.ExpectThat(CloudCommerceDataImport.FirstDataString(False)).Equal(3);

EndProcedure

#EndRegion
