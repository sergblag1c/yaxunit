// Tests of the manager module of Document.PurchaseReturn

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests
		.Tag("Purchasing")
		.AddTestSuite("Document PurchaseReturn. ApplyCreditsRequired()")
			.AddServerTest("ApplyCreditsRequired", "ApplyCreditsRequired(). Return type, method of applying credits, result")
				.WithParameters("Return", "ApplyAutomatically", False)
				.WithParameters("Refund", "ApplyAutomatically", True)
				.WithParameters("CreditMemo", "ApplyManually", True)
				.WithParameters("CreditMemo", "NotApply", False)
	;

EndProcedure

Procedure ApplyCreditsRequired(ReturnTypeName, MethodName, ExpectedResult) Export

	Data = New Structure("ReturnType, ApplyCredit",
		Enums.ReturnTypes[ReturnTypeName], Enums.CreditApplyingMethods[MethodName]);

	YAxUnit.ExpectThat(Documents.PurchaseReturn.ApplyCreditsRequired(Data)).Equal(ExpectedResult);

EndProcedure

#EndRegion
