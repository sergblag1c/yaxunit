// Tests of CommonModule.MultiCurrencyServer
//
// Not tested here, because they call openexchangerates.org:
//  UpdateExchangeRatesForAllTenants(), UpdateCurrencyHistoryRates() and
//  UpdateCurrenciesExchangeRate() without the Rates parameter.

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests.InTransaction()
		.Tag("Accounting core")
		.AddTestSuite("Common module MultiCurrencyServer. TenantCurrencyExchangeRate()")
			.AddServerTest("TenantCurrencyExchangeRate_LatestOfTheDay", "TenantCurrencyExchangeRate(). Returns the latest rate of the day up to the time")
			.AddServerTest("TenantCurrencyExchangeRate_PreviousDay", "TenantCurrencyExchangeRate(). Ignores rates of previous days")
		.AddTestSuite("Common module MultiCurrencyServer. UnseparatedCurrencyExchangeRate()")
			.AddServerTest("UnseparatedCurrencyExchangeRate_LatestOfTheDay", "UnseparatedCurrencyExchangeRate(). Returns the latest rate of the day up to the time")
			.AddServerTest("UnseparatedCurrencyExchangeRate_PreviousDay", "UnseparatedCurrencyExchangeRate(). Ignores rates of previous days")
		.AddTestSuite("Common module MultiCurrencyServer. CurrencyExchangeRatesTableForAccounts()")
			.AddServerTest("CurrencyExchangeRatesTableForAccounts", "CurrencyExchangeRatesTableForAccounts(). Returns one row per currency")
		.AddTestSuite("Common module MultiCurrencyServer. UpdateCurrenciesExchangeRate()")
			.AddServerTest("UpdateCurrenciesExchangeRate_OneCurrency", "UpdateCurrenciesExchangeRate(). Writes the inverted rate")
			.AddServerTest("UpdateCurrenciesExchangeRate_Array", "UpdateCurrenciesExchangeRate(). Writes rates of several currencies")
			.AddServerTest("UpdateCurrenciesExchangeRate_NoRate", "UpdateCurrenciesExchangeRate(). Returns False when the source has no rate")
		.AddTestSuite("Common module MultiCurrencyServer. Document exchange rates, multi-currency is off")
			.Before("TurnMultiCurrencyOff").After("RestoreFunctionalOptions")
			.AddServerTest("SetDocumentExchangeRateOnCopy_SingleCurrency", "SetDocumentExchangeRateOnCopy(). Sets 1 when multi-currency is off")
		.AddTestSuite("Common module MultiCurrencyServer. Document exchange rates")
			.AddServerTest("UpdateDocumentExchangeRates_SameCurrency", "UpdateDocumentExchangeRates(). Uses one rate when the bank account has the document currency")
			.AddServerTest("UpdateDocumentExchangeRates_DifferentCurrencies", "UpdateDocumentExchangeRates(). Uses separate rates for different currencies")
			.AddServerTest("UpdateDocumentExchangeRatesIfNeeded", "UpdateDocumentExchangeRatesIfNeeded(). Current rate, expected rate")
				.WithParameters(0, 1.25)
				.WithParameters(1, 1.25)
				.WithParameters(1.5, 1.5)
	;

EndProcedure

#Region SuiteHandlers

Procedure TurnMultiCurrencyOff() Export

	CBK_TestData.SetFunctionalOptionConstant("MultiCurrency", False);

EndProcedure

Procedure RestoreFunctionalOptions() Export

	CBK_TestData.RestoreFunctionalOptionConstants();

EndProcedure

#EndRegion

#Region ReadingRates

Procedure TenantCurrencyExchangeRate_LatestOfTheDay() Export

	Currency = CBK_TestData.NewCurrency();
	NewTenantRate(Currency, '20240115080000', 1.1);
	NewTenantRate(Currency, '20240115120000', 1.2);
	NewTenantRate(Currency, '20240115180000', 1.3);

	YAxUnit.ExpectThat(MultiCurrencyServer.TenantCurrencyExchangeRate(Currency, '20240115150000')).Equal(1.2);

EndProcedure

Procedure TenantCurrencyExchangeRate_PreviousDay() Export

	Currency = CBK_TestData.NewCurrency();
	NewTenantRate(Currency, '20240114235959', 1.1);

	YAxUnit.ExpectThat(MultiCurrencyServer.TenantCurrencyExchangeRate(Currency, '20240115150000')).IsUndefined();

EndProcedure

Procedure UnseparatedCurrencyExchangeRate_LatestOfTheDay() Export

	NewSharedRate("QTA", '20240115080000', 1.1);
	NewSharedRate("QTA", '20240115120000', 1.2);
	NewSharedRate("QTA", '20240115180000', 1.3);

	YAxUnit.ExpectThat(MultiCurrencyServer.UnseparatedCurrencyExchangeRate("QTA", '20240115150000')).Equal(1.2);

EndProcedure

Procedure UnseparatedCurrencyExchangeRate_PreviousDay() Export

	NewSharedRate("QTA", '20240114235959', 1.1);

	YAxUnit.ExpectThat(MultiCurrencyServer.UnseparatedCurrencyExchangeRate("QTA", '20240115150000')).IsUndefined();

EndProcedure

Procedure CurrencyExchangeRatesTableForAccounts() Export

	Currency = CBK_TestData.NewCurrency();
	NewTenantRate(Currency, '20240115', 1.25);
	Accounts = New Array;
	Accounts.Add(CBK_TestData.NewAccount("Bank", New Structure("Currency", Currency)));
	Accounts.Add(CBK_TestData.NewAccount("AccountsReceivable", New Structure("Currency", Currency)));
	Accounts.Add(CBK_TestData.NewAccount("Expense"));

	Result = MultiCurrencyServer.CurrencyExchangeRatesTableForAccounts('20240115', Accounts);

	YAxUnit.ExpectThat(Result.Count()).Equal(1);
	YAxUnit.ExpectThat(Result[0].Currency).Equal(Currency);
	YAxUnit.ExpectThat(Result[0].ExchangeRate).Equal(1.25);

EndProcedure

#EndRegion

#Region UpdateCurrenciesExchangeRate

Procedure UpdateCurrenciesExchangeRate_OneCurrency() Export

	Currency = CBK_TestData.NewCurrency("QTA");

	Result = MultiCurrencyServer.UpdateCurrenciesExchangeRate(New Structure("QTA", 4), '20240115', Currency);

	YAxUnit.ExpectThat(Result).IsTrue();
	YAxUnit.ExpectThat(MultiCurrencyServer.TenantCurrencyExchangeRate(Currency, '20240115')).Equal(0.25);

EndProcedure

Procedure UpdateCurrenciesExchangeRate_Array() Export

	Currencies = New Array;
	Currencies.Add(CBK_TestData.NewCurrency("QTA"));
	Currencies.Add(CBK_TestData.NewCurrency("QTB"));

	Result = MultiCurrencyServer.UpdateCurrenciesExchangeRate(New Structure("QTA, QTB", 4, 2), '20240115', Currencies);

	YAxUnit.ExpectThat(Result).IsTrue();
	YAxUnit.ExpectThat(MultiCurrencyServer.TenantCurrencyExchangeRate(Currencies[0], '20240115')).Equal(0.25);
	YAxUnit.ExpectThat(MultiCurrencyServer.TenantCurrencyExchangeRate(Currencies[1], '20240115')).Equal(0.5);

EndProcedure

Procedure UpdateCurrenciesExchangeRate_NoRate() Export

	Currency = CBK_TestData.NewCurrency("QTA");

	Result = MultiCurrencyServer.UpdateCurrenciesExchangeRate(New Structure("QTB", 4), '20240115', Currency);

	YAxUnit.ExpectThat(Result).IsFalse();
	YAxUnit.ExpectThat(MultiCurrencyServer.TenantCurrencyExchangeRate(Currency, '20240115')).IsUndefined();

EndProcedure

#EndRegion

#Region DocumentExchangeRates

Procedure SetDocumentExchangeRateOnCopy_SingleCurrency() Export

	Document = New Structure("ExchangeRate", 1.5);

	MultiCurrencyServer.SetDocumentExchangeRateOnCopy(Document, Undefined);

	YAxUnit.ExpectThat(Document.ExchangeRate).Equal(1);

EndProcedure

Procedure UpdateDocumentExchangeRates_SameCurrency() Export

	Currency = CBK_TestData.NewCurrency();
	NewTenantRate(Currency, '20240115', 1.25);
	Document = NewDocumentData(Currency, Currency);

	MultiCurrencyServer.UpdateDocumentExchangeRates(Document);

	YAxUnit.ExpectThat(Document.ExchangeRate).Equal(1.25);
	YAxUnit.ExpectThat(Document.BankAccountCurrencyExchangeRate).Equal(1.25);

EndProcedure

Procedure UpdateDocumentExchangeRates_DifferentCurrencies() Export

	Currency     = CBK_TestData.NewCurrency("QTA");
	BankCurrency = CBK_TestData.NewCurrency("QTB");
	NewTenantRate(Currency,     '20240115', 1.25);
	NewTenantRate(BankCurrency, '20240115', 2);
	Document = NewDocumentData(Currency, BankCurrency);

	MultiCurrencyServer.UpdateDocumentExchangeRates(Document);

	YAxUnit.ExpectThat(Document.ExchangeRate).Equal(1.25);
	YAxUnit.ExpectThat(Document.BankAccountCurrencyExchangeRate).Equal(2);

EndProcedure

Procedure UpdateDocumentExchangeRatesIfNeeded(CurrentRate, ExpectedRate) Export

	Currency = CBK_TestData.NewCurrency();
	NewTenantRate(Currency, '20240115', 1.25);
	Document = NewDocumentData(Currency, Currency);
	Document.ExchangeRate = CurrentRate;

	MultiCurrencyServer.UpdateDocumentExchangeRatesIfNeeded(Document);

	YAxUnit.ExpectThat(Document.ExchangeRate).Equal(ExpectedRate);

EndProcedure

#EndRegion

#EndRegion

#Region Private

Function NewDocumentData(Currency, BankAccountCurrency)

	Return New Structure("Date, Currency, BankAccountCurrency, ExchangeRate, BankAccountCurrencyExchangeRate",
		'20240115', Currency, BankAccountCurrency, 0, 0);

EndFunction

Procedure NewTenantRate(Currency, Period, Rate)

	CBK_TestData.NewRegisterRecord("ExchangeRates", New Structure("Period, Currency, Rate", Period, Currency, Rate));

EndProcedure

Procedure NewSharedRate(CurrencyCode, Period, Rate)

	CBK_TestData.NewRegisterRecord("CurrencyExchangeRates", New Structure("Period, Currency, Rate", Period, CurrencyCode, Rate));

EndProcedure

#EndRegion
