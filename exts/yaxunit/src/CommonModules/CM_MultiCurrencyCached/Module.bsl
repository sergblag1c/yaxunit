// Tests of CommonModule.MultiCurrencyCached

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests.InTransaction()
		.Tag("Accounting core")
		.AddTestSuite("Common module MultiCurrencyCached. GetExchangeRate()")
			.AddServerTest("GetExchangeRate", "GetExchangeRate(). Returns the rate for the day")
	;

EndProcedure

Procedure GetExchangeRate() Export

	Currency = CBK_TestData.NewCurrency();
	CBK_TestData.NewRegisterRecord("ExchangeRates", New Structure("Period, Currency, Rate", '20240115', Currency, 1.25));

	YAxUnit.ExpectThat(MultiCurrencyCached.GetExchangeRate('20240115', Currency)).Equal(1.25);

EndProcedure

#EndRegion
