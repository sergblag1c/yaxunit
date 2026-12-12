// Tests of CommonModule.AccountingSettingsFormClientServer

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests
		.Tag("Accounting core")
		.AddTestSuite("Common module AccountingSettingsFormClientServer. AccountIsEditableInCurrencyCardOnly()")
			.AddServerTest("AccountIsEditableInCurrencyCardOnly", "AccountIsEditableInCurrencyCardOnly(). Constant, result")
				.WithParameters("DefCurrencyAPAccount", True)
				.WithParameters("DefCurrencyARAccount", True)
				.WithParameters("DefCurrencyPrepaymentAPAccount", True)
				.WithParameters("DefCurrencyPrepaymentARAccount", True)
				.WithParameters("ExchangeLoss", False)
				.WithParameters("", False)
	;

EndProcedure

Procedure AccountIsEditableInCurrencyCardOnly(ConstantName, ExpectedResult) Export

	YAxUnit.ExpectThat(AccountingSettingsFormClientServer.AccountIsEditableInCurrencyCardOnly(ConstantName)).Equal(ExpectedResult);

EndProcedure

#EndRegion
