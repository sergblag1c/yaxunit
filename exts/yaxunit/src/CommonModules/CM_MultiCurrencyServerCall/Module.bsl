// Tests of CommonModule.MultiCurrencyServerCall
//
// GetExchangeRate() asks openexchangerates.org when the database has no rate for the day.
// That branch is not tested: every test here either needs no rate or prepares one.

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests.InTransaction()
		.Tag("Accounting core")
		.AddTestSuite("Common module MultiCurrencyServerCall. GetExchangeRate(), multi-currency is on")
			.Before("TurnMultiCurrencyOn").After("RestoreFunctionalOptions")
			.AddServerTest("GetExchangeRate_DefaultCurrency", "GetExchangeRate(). Returns 1 for the default currency")
		.AddTestSuite("Common module MultiCurrencyServerCall. GetExchangeRate()")
			.AddServerTest("GetExchangeRate_EmptyCurrency", "GetExchangeRate(). Returns 1 for an empty currency")
			.AddServerTest("GetExchangeRate_TenantRate", "GetExchangeRate(). Prefers the tenant rate to the shared rate")
			.AddServerTest("GetExchangeRate_SharedRate", "GetExchangeRate(). Uses the shared rate when the tenant has none")
			.AddServerTest("GetExchangeRate_PointInTime", "GetExchangeRate(). Accepts a point in time")
			.AddServerTest("GetExchangeRate_Boundary", "GetExchangeRate(). Accepts a boundary")
	;

EndProcedure

#Region SuiteHandlers

Procedure TurnMultiCurrencyOn() Export

	CBK_TestData.SetFunctionalOptionConstant("MultiCurrency", True);

EndProcedure

Procedure RestoreFunctionalOptions() Export

	CBK_TestData.RestoreFunctionalOptionConstants();

EndProcedure

#EndRegion

Procedure GetExchangeRate_DefaultCurrency() Export

	Currency = CBK_TestData.NewCurrency();
	CBK_TestData.SetConstant("DefaultCurrency", Currency);
	NewTenantRate(Currency, '20240115', 2);

	YAxUnit.ExpectThat(MultiCurrencyServerCall.GetExchangeRate('20240115', Currency)).Equal(1);

EndProcedure

Procedure GetExchangeRate_EmptyCurrency() Export

	YAxUnit.ExpectThat(MultiCurrencyServerCall.GetExchangeRate('20240115', Catalogs.Currencies.EmptyRef())).Equal(1);

EndProcedure

Procedure GetExchangeRate_TenantRate() Export

	Currency = CBK_TestData.NewCurrency("QTA");
	NewTenantRate(Currency, '20240115', 1.25);
	NewSharedRate("QTA", '20240115', 3);

	YAxUnit.ExpectThat(MultiCurrencyServerCall.GetExchangeRate('20240115', Currency)).Equal(1.25);

EndProcedure

Procedure GetExchangeRate_SharedRate() Export

	Currency = CBK_TestData.NewCurrency("QTA");
	NewSharedRate("QTA", '20240115', 3);

	YAxUnit.ExpectThat(MultiCurrencyServerCall.GetExchangeRate('20240115', Currency)).Equal(3);

EndProcedure

Procedure GetExchangeRate_PointInTime() Export

	Currency = CBK_TestData.NewCurrency();
	NewTenantRate(Currency, '20240115', 1.25);

	YAxUnit.ExpectThat(MultiCurrencyServerCall.GetExchangeRate(New PointInTime('20240115'), Currency)).Equal(1.25);

EndProcedure

Procedure GetExchangeRate_Boundary() Export

	Currency = CBK_TestData.NewCurrency();
	NewTenantRate(Currency, '20240115', 1.25);
	Moment = New Boundary(New PointInTime('20240115'), BoundaryType.Including);

	YAxUnit.ExpectThat(MultiCurrencyServerCall.GetExchangeRate(Moment, Currency)).Equal(1.25);

EndProcedure

#EndRegion

#Region Private

Procedure NewTenantRate(Currency, Period, Rate)

	CBK_TestData.NewRegisterRecord("ExchangeRates", New Structure("Period, Currency, Rate", Period, Currency, Rate));

EndProcedure

Procedure NewSharedRate(CurrencyCode, Period, Rate)

	CBK_TestData.NewRegisterRecord("CurrencyExchangeRates", New Structure("Period, Currency, Rate", Period, CurrencyCode, Rate));

EndProcedure

#EndRegion
