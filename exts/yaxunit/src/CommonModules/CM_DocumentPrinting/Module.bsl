// Tests of CommonModule.DocumentPrinting

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests
		.Tag("Print forms and email")
		.AddTestSuite("Common module DocumentPrinting. Template and title")
			.AddServerTest("GetIndividualTemplateName", "GetIndividualTemplateName(). Document, template")
				.WithParameters("Document 1", "Template 1")
				.WithParameters("Document 2", "Template 2")
				.WithParameters("Document 3", Undefined)
			.AddServerTest("GetIndividualTemplateName_OneDocument", "GetIndividualTemplateName(). First template for a single document")
			.AddServerTest("GetDocumentTitle", "GetDocumentTitle(). Documents, title")
				.WithParameters("Invoice 1", "Invoice 1")
				.WithParameters("Invoice 1,Invoice 2", "Invoices")
				.WithParameters("", "")
	;

EndProcedure

Procedure GetIndividualTemplateName(Document, ExpectedName) Export

	Parameters = New Structure("TemplateName", StrSplit("Template 1,Template 2", ","));

	Result = DocumentPrinting.GetIndividualTemplateName(StrSplit("Document 1,Document 2,Document 3", ","), Document, Parameters);

	YAxUnit.ExpectThat(Result).Equal(ExpectedName);

EndProcedure

Procedure GetIndividualTemplateName_OneDocument() Export

	Parameters = New Structure("TemplateName", StrSplit("Template 1,Template 2", ","));

	YAxUnit.ExpectThat(DocumentPrinting.GetIndividualTemplateName("Document 1", "Document 1", Parameters)).Equal("Template 1");

EndProcedure

Procedure GetDocumentTitle(Documents, ExpectedTitle) Export

	Parameters = New Structure("Ref, Metadata", StrSplit(Documents, ",", False), New Structure("ListPresentation", "Invoices"));

	YAxUnit.ExpectThat(DocumentPrinting.GetDocumentTitle(Parameters)).Equal(ExpectedTitle);

EndProcedure

#EndRegion
