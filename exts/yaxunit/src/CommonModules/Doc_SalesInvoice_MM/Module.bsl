// Tests of the manager module of Document.SalesInvoice

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests
		.Tag("Sales")
		.AddTestSuite("Document SalesInvoice. ApplyCreditsRequired()")
			.AddServerTest("ApplyCreditsRequired", "ApplyCreditsRequired(). Method of applying credits, result")
				.WithParameters("ApplyAutomatically", True)
				.WithParameters("ApplyManually", True)
				.WithParameters("NotApply", False)
	;

EndProcedure

Procedure ApplyCreditsRequired(MethodName, ExpectedResult) Export

	Data = New Structure("ApplyCredit", Enums.CreditApplyingMethods[MethodName]);

	YAxUnit.ExpectThat(Documents.SalesInvoice.ApplyCreditsRequired(Data)).Equal(ExpectedResult);

EndProcedure

#EndRegion
