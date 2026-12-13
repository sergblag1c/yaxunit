// Tests of CommonModule.EmailHandling

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests
		.Tag("Print forms and email")
		.AddTestSuite("Common module EmailHandling. GetObjectDocumentHTMLFromHTMLText()")
			.AddServerTest("GetObjectDocumentHTMLFromHTMLText", "GetObjectDocumentHTMLFromHTMLText(). Reads the body of the document")
	;

EndProcedure

Procedure GetObjectDocumentHTMLFromHTMLText() Export

	Result = EmailHandling.GetObjectDocumentHTMLFromHTMLText("<html><body><p>Hello</p></body></html>");

	YAxUnit.ExpectThat(TrimAll(Result.Body.TextContent)).Equal("Hello");

EndProcedure

#EndRegion
