// Tests of the manager module of Catalog.Products

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests
		.Tag("Inventory")
		.AddTestSuite("Catalog Products. Attributes by product type")
			.AddServerTest("AttributesExist", "ProductRelatesAttributes() and ServiceRelatedAttributes(). Return names of existing attributes")
	;

EndProcedure

Procedure AttributesExist() Export

	Names = Catalogs.Products.ProductRelatesAttributes();
	For Each Name In Catalogs.Products.ServiceRelatedAttributes() Do
		Names.Add(Name);
	EndDo;

	For Each Name In Names Do
		YAxUnit.ExpectThat(Metadata.Catalogs.Products.Attributes.Find(Name), Name).IsNotUndefined();
	EndDo;

EndProcedure

#EndRegion
