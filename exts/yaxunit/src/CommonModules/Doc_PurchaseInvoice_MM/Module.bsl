// Tests of the manager module of Document.PurchaseInvoice

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests
		.Tag("Purchasing")
		.AddTestSuite("Document PurchaseInvoice. All methods")
			.AddServerTest("CheckTotalAmount", "CheckTotalAmount(). Total, cancel")
				.WithParameters(-0.01, True)
				.WithParameters(0, False)
				.WithParameters(10, False)
			.AddServerTest("ApplyCreditsRequired", "ApplyCreditsRequired(). Method of applying credits, result")
				.WithParameters("ApplyAutomatically", True)
				.WithParameters("ApplyManually", True)
				.WithParameters("NotApply", False)
	;

EndProcedure

Procedure CheckTotalAmount(DocumentTotal, ExpectedCancel) Export

	Cancel = False;

	Documents.PurchaseInvoice.CheckTotalAmount(Documents.PurchaseInvoice.EmptyRef(), DocumentTotal, Cancel);

	YAxUnit.ExpectThat(Cancel).Equal(ExpectedCancel);

EndProcedure

Procedure ApplyCreditsRequired(MethodName, ExpectedResult) Export

	Data = New Structure("ApplyCredit", Enums.CreditApplyingMethods[MethodName]);

	YAxUnit.ExpectThat(Documents.PurchaseInvoice.ApplyCreditsRequired(Data)).Equal(ExpectedResult);

EndProcedure

#EndRegion
