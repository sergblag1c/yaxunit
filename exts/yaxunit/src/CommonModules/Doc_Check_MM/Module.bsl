// Tests of the manager module of Document.Check

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests.InTransaction()
		.Tag("Banking")
		.AddTestSuite("Document Check. CheckRemitToAddress()")
			.AddServerTest("CheckRemitToAddress_NoAddress", "CheckRemitToAddress(). Cancels when the company has no address selected")
			.AddServerTest("CheckRemitToAddress_NoCompany", "CheckRemitToAddress(). Does not require an address without a company")
	;

EndProcedure

Procedure CheckRemitToAddress_NoAddress() Export

	Document = Documents.Check.CreateDocument();
	Document.Company = CBK_TestData.NewCatalogItem("Companies", "Test company");
	Cancel = False;

	Documents.Check.CheckRemitToAddress(Document, Cancel);

	YAxUnit.ExpectThat(Cancel).IsTrue();

EndProcedure

Procedure CheckRemitToAddress_NoCompany() Export

	Cancel = False;

	Documents.Check.CheckRemitToAddress(Documents.Check.CreateDocument(), Cancel);

	YAxUnit.ExpectThat(Cancel).IsFalse();

EndProcedure

#EndRegion
