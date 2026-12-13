// Tests of CommonModule.PaymentDocumentMethodsClientServer

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests
		.Tag("Sales")
		.AddTestSuite("Common module PaymentDocumentMethodsClientServer. All methods")
			.AddServerTest("GetUpdatedDiscountAndPayment", "GetUpdatedDiscountAndPayment(). Balance 100: discount, payment, changed field, resulting discount and payment")
				.WithParameters(10, 95, "Payment", 5, 95)
				.WithParameters(10, 50, "Payment", 10, 50)
				.WithParameters(10, 95, "Discount", 10, 90)
				.WithParameters(150, 0, "Discount", 100, 0)
				.WithParameters(0, 150, "Payment", 0, 100)
			.AddServerTest("GetRowStructure", "GetRowStructure(). Copies the fields of the row")
	;

EndProcedure

Procedure GetUpdatedDiscountAndPayment(Discount, Payment, ChangeSource, ExpectedDiscount, ExpectedPayment) Export

	Result = PaymentDocumentMethodsClientServer.GetUpdatedDiscountAndPayment(100, Discount, Payment, ChangeSource);

	YAxUnit.ExpectThat(Result.Discount).Equal(ExpectedDiscount);
	YAxUnit.ExpectThat(Result.Payment).Equal(ExpectedPayment);

EndProcedure

Procedure GetRowStructure() Export

	Row = New Structure("Payment, Discount, Document, BalanceFCY, Extra", 1, 2, 3, 4, 5);

	Result = PaymentDocumentMethodsClientServer.GetRowStructure(Row);

	YAxUnit.ExpectThat(Result.Count()).Equal(4);
	YAxUnit.ExpectThat(Result)
		.Property("Payment").Equal(1)
		.Property("Discount").Equal(2)
		.Property("Document").Equal(3)
		.Property("BalanceFCY").Equal(4);

EndProcedure

#EndRegion
