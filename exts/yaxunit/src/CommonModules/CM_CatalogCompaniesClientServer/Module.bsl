// Tests of CommonModule.CatalogCompaniesClientServer

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests
		.Tag("Shared lists")
		.AddTestSuite("Common module CatalogCompaniesClientServer. GetTaxID()")
			.AddServerTest("GetTaxID", "GetTaxID(). Type, number, digits, cancel")
				.WithParameters("EIN", "12-3456789", "123456789", False)
				.WithParameters("SSN", "123-45-6789", "123456789", False)
				.WithParameters("EIN", "12-345", "12345", True)
			.AddServerTest("GetTaxID_NoType", "GetTaxID(). Does not change the number without a type")
	;

EndProcedure

Procedure GetTaxID(TypeName, TaxID, ExpectedTaxID, ExpectedCancel) Export

	Cancel = False;

	Result = CatalogCompaniesClientServer.GetTaxID(TaxID, Enums.FederalIDType[TypeName], Cancel);

	YAxUnit.ExpectThat(Result).Equal(ExpectedTaxID);
	YAxUnit.ExpectThat(Cancel).Equal(ExpectedCancel);

EndProcedure

Procedure GetTaxID_NoType() Export

	YAxUnit.ExpectThat(CatalogCompaniesClientServer.GetTaxID("AB-1", Enums.FederalIDType.EmptyRef())).Equal("AB-1");

EndProcedure

#EndRegion
