// Tests of CommonModule.MultiCurrencyReusable

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests.InTransaction()
		.Tag("Accounting core")
		.AddTestSuite("Common module MultiCurrencyReusable. Multi-currency is off")
			.Before("TurnMultiCurrencyOff").After("RestoreFunctionalOptions")
			.AddServerTest("MultiCurrencyEnabled_Off", "MultiCurrencyEnabled(). False when the constant is off")
			.AddServerTest("DefaultCurrency_SingleCurrency", "DefaultCurrency(). Returns USD when multi-currency is off, whatever the constant is")
		.AddTestSuite("Common module MultiCurrencyReusable. Multi-currency is on")
			.Before("TurnMultiCurrencyOn").After("RestoreFunctionalOptions")
			.AddServerTest("MultiCurrencyEnabled_On", "MultiCurrencyEnabled(). True when the constant is on")
			.AddServerTest("DefaultCurrency_FromConstant", "DefaultCurrency(). Returns the constant when multi-currency is on")
			.AddServerTest("DefaultCurrency_EmptyConstant", "DefaultCurrency(). Returns USD when the constant is empty")
			.AddServerTest("GetCurrencyProperties_DefaultCurrency", "GetCurrencyProperties(). Uses the default currency without a parameter")
		.AddTestSuite("Common module MultiCurrencyReusable. GetCurrencyProperties()")
			.AddServerTest("GetCurrencyProperties_AllProperties", "GetCurrencyProperties(). Returns the currency attributes")
			.AddServerTest("GetCurrencyProperties_EmptyRef", "GetCurrencyProperties(). Returns empty values for an empty reference")
		.AddTestSuite("Common module MultiCurrencyReusable. GetCurrencyExchangeRatePrecision()")
			.AddServerTest("GetCurrencyExchangeRatePrecision", "GetCurrencyExchangeRatePrecision(). Returns 8 digits")
	;

EndProcedure

#Region SuiteHandlers

Procedure TurnMultiCurrencyOn() Export

	CBK_TestData.SetFunctionalOptionConstant("MultiCurrency", True);

EndProcedure

Procedure TurnMultiCurrencyOff() Export

	CBK_TestData.SetFunctionalOptionConstant("MultiCurrency", False);

EndProcedure

Procedure RestoreFunctionalOptions() Export

	CBK_TestData.RestoreFunctionalOptionConstants();

EndProcedure

#EndRegion

Procedure MultiCurrencyEnabled_Off() Export

	YAxUnit.ExpectThat(MultiCurrencyReusable.MultiCurrencyEnabled()).IsFalse();

EndProcedure

Procedure MultiCurrencyEnabled_On() Export

	YAxUnit.ExpectThat(MultiCurrencyReusable.MultiCurrencyEnabled()).IsTrue();

EndProcedure

Procedure DefaultCurrency_SingleCurrency() Export

	CBK_TestData.SetConstant("DefaultCurrency", CBK_TestData.NewCurrency());

	YAxUnit.ExpectThat(MultiCurrencyReusable.DefaultCurrency()).Equal(Catalogs.Currencies.USD);

EndProcedure

Procedure DefaultCurrency_FromConstant() Export

	Currency = CBK_TestData.NewCurrency();
	CBK_TestData.SetConstant("DefaultCurrency", Currency);

	YAxUnit.ExpectThat(MultiCurrencyReusable.DefaultCurrency()).Equal(Currency);

EndProcedure

Procedure DefaultCurrency_EmptyConstant() Export

	CBK_TestData.SetConstant("DefaultCurrency", Catalogs.Currencies.EmptyRef());

	YAxUnit.ExpectThat(MultiCurrencyReusable.DefaultCurrency()).Equal(Catalogs.Currencies.USD);

EndProcedure

Procedure GetCurrencyProperties_AllProperties() Export

	Attributes = New Structure;
	Attributes.Insert("Code",                "997");
	Attributes.Insert("Symbol",              "Q");
	Attributes.Insert("DefaultARAccount",    CBK_TestData.NewAccount("AccountsReceivable"));
	Attributes.Insert("DefaultAPAccount",    CBK_TestData.NewAccount("AccountsPayable"));
	Attributes.Insert("DefaultPrepaymentAR", CBK_TestData.NewAccount("AccountsReceivable"));
	Attributes.Insert("DefaultPrepaymentAP", CBK_TestData.NewAccount("AccountsPayable"));
	Currency = CBK_TestData.NewCurrency("QTA", Attributes);

	Result = MultiCurrencyReusable.GetCurrencyProperties(Currency);

	YAxUnit.ExpectThat(Result)
		.Property("AlphaCode").Equal("QTA")
		.Property("IsDefaultCurrency").IsFalse();
	For Each Attribute In Attributes Do
		YAxUnit.ExpectThat(Result).Property(Attribute.Key).Equal(Attribute.Value);
	EndDo;

EndProcedure

Procedure GetCurrencyProperties_EmptyRef() Export

	Result = MultiCurrencyReusable.GetCurrencyProperties(Catalogs.Currencies.EmptyRef());

	YAxUnit.ExpectThat(Result)
		.Property("AlphaCode").Equal("")
		.Property("Symbol").Equal("")
		.Property("IsDefaultCurrency").IsFalse()
		.Property("DefaultARAccount").Equal(ChartsOfAccounts.ChartOfAccounts.EmptyRef());

EndProcedure

Procedure GetCurrencyProperties_DefaultCurrency() Export

	CBK_TestData.SetConstant("DefaultCurrency", CBK_TestData.NewCurrency("QTA"));

	YAxUnit.ExpectThat(MultiCurrencyReusable.GetCurrencyProperties())
		.Property("AlphaCode").Equal("QTA")
		.Property("IsDefaultCurrency").IsTrue();

EndProcedure

Procedure GetCurrencyExchangeRatePrecision() Export

	YAxUnit.ExpectThat(MultiCurrencyReusable.GetCurrencyExchangeRatePrecision()).Equal(8);

EndProcedure

#EndRegion
