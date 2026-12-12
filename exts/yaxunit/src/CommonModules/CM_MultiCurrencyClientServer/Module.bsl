// Tests of CommonModule.MultiCurrencyClientServer

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests.InTransaction()
		.Tag("Accounting core")
		.AddTestSuite("Common module MultiCurrencyClientServer. Multi-currency is off")
			.Before("TurnMultiCurrencyOff").After("RestoreFunctionalOptions")
			.AddServerTest("DefaultCurrencyIsUSD_SingleCurrency", "DefaultCurrencyIsUSD(). True when multi-currency is off")
		.AddTestSuite("Common module MultiCurrencyClientServer. Multi-currency is on")
			.Before("TurnMultiCurrencyOn").After("RestoreFunctionalOptions")
			.AddServerTest("DefaultCurrencyIsUSD_OtherCurrency", "DefaultCurrencyIsUSD(). False when another currency is the default")
			.AddServerTest("GetCurrencyAlphaCode_Default", "GetCurrencyAlphaCode(). Uses the default currency without a parameter")
		.AddTestSuite("Common module MultiCurrencyClientServer. Currency properties")
			.AddServerTest("GetCurrencySymbol", "GetCurrencySymbol(). Returns the symbol of the currency")
			.AddServerTest("GetCurrencyAlphaCode", "GetCurrencyAlphaCode(). Returns the code of the currency")
		.AddTestSuite("Common module MultiCurrencyClientServer. RateByAmounts()")
			.AddServerTest("RateByAmounts", "RateByAmounts(). Base amount, foreign amount, rate")
				.WithParameters(150, 100, 1.5)
				.WithParameters(100, 100, 1)
				.WithParameters(0, 100, 0)
				.WithParameters(100, 0, 0)
				.WithParameters(-50, 100, -0.5)
				.WithParameters(1, 3, 0.33333333)
				.WithParameters(2, 3, 0.66666667)
		.AddTestSuite("Common module MultiCurrencyClientServer. FillCurrencyDataFromClassifier()")
			.AddServerTest("FillCurrencyDataFromClassifier", "FillCurrencyDataFromClassifier(). Imported from the Internet, rate setting method")
				.WithParameters(True, "ImportFromInternet")
				.WithParameters(False, "ManualInput")
		.AddTestSuite("Common module MultiCurrencyClientServer. GetAmountWithCurrencyPresentation()")
			.AddServerTest("GetAmountWithCurrencyPresentation_Symbol", "GetAmountWithCurrencyPresentation(). Puts the symbol before the amount")
			.AddServerTest("GetAmountWithCurrencyPresentation_NoSymbol", "GetAmountWithCurrencyPresentation(). Puts the code after the amount when there is no symbol")
			.AddServerTest("GetAmountWithCurrencyPresentation_Format", "GetAmountWithCurrencyPresentation(). Applies the passed format")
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

Procedure DefaultCurrencyIsUSD_SingleCurrency() Export

	YAxUnit.ExpectThat(MultiCurrencyClientServer.DefaultCurrencyIsUSD()).IsTrue();

EndProcedure

Procedure DefaultCurrencyIsUSD_OtherCurrency() Export

	CBK_TestData.SetConstant("DefaultCurrency", CBK_TestData.NewCurrency());

	YAxUnit.ExpectThat(MultiCurrencyClientServer.DefaultCurrencyIsUSD()).IsFalse();

EndProcedure

Procedure GetCurrencySymbol() Export

	Currency = CBK_TestData.NewCurrency("QTA", New Structure("Symbol", "Q"));

	YAxUnit.ExpectThat(MultiCurrencyClientServer.GetCurrencySymbol(Currency)).Equal("Q");

EndProcedure

Procedure GetCurrencyAlphaCode() Export

	YAxUnit.ExpectThat(MultiCurrencyClientServer.GetCurrencyAlphaCode(CBK_TestData.NewCurrency("QTA"))).Equal("QTA");

EndProcedure

Procedure GetCurrencyAlphaCode_Default() Export

	CBK_TestData.SetConstant("DefaultCurrency", CBK_TestData.NewCurrency("QTA"));

	YAxUnit.ExpectThat(MultiCurrencyClientServer.GetCurrencyAlphaCode()).Equal("QTA");

EndProcedure

Procedure RateByAmounts(BaseCurrencyAmount, ForeignCurrencyAmount, ExpectedRate) Export

	Result = MultiCurrencyClientServer.RateByAmounts(BaseCurrencyAmount, ForeignCurrencyAmount);

	YAxUnit.ExpectThat(Result).Equal(ExpectedRate);

EndProcedure

Procedure FillCurrencyDataFromClassifier(ImportFromInternet, ExpectedMethodName) Export

	Currency = Catalogs.Currencies.CreateItem();
	ClassifierData = New Structure;
	ClassifierData.Insert("Code",                           "997");
	ClassifierData.Insert("Description",                    "QTA");
	ClassifierData.Insert("LongDescription",                "Test currency");
	ClassifierData.Insert("Symbol",                         "Q");
	ClassifierData.Insert("InWordParametersInHomeLanguage", "");
	ClassifierData.Insert("ImportFromInternet",             ImportFromInternet);

	MultiCurrencyClientServer.FillCurrencyDataFromClassifier(Currency, ClassifierData);

	YAxUnit.ExpectThat(Currency)
		.Property("Code").Equal("997")
		.Property("Description").Equal("QTA")
		.Property("LongDescription").Equal("Test currency")
		.Property("Symbol").Equal("Q")
		.Property("AddedFromClassificator").IsTrue()
		.Property("RateSettingMethod").Equal(Enums.CurrencyRateSettingMethods[ExpectedMethodName]);

EndProcedure

Procedure GetAmountWithCurrencyPresentation_Symbol() Export

	Currency = CBK_TestData.NewCurrency("QTA", New Structure("Symbol", "Q"));

	Result = MultiCurrencyClientServer.GetAmountWithCurrencyPresentation(100, Currency);

	YAxUnit.ExpectThat(Result).Equal("Q" + Format(100, "NFD=2"));

EndProcedure

Procedure GetAmountWithCurrencyPresentation_NoSymbol() Export

	Result = MultiCurrencyClientServer.GetAmountWithCurrencyPresentation(100, CBK_TestData.NewCurrency("QTA"));

	YAxUnit.ExpectThat(Result).Equal(Format(100, "NFD=2") + " QTA");

EndProcedure

Procedure GetAmountWithCurrencyPresentation_Format() Export

	Result = MultiCurrencyClientServer.GetAmountWithCurrencyPresentation(100, CBK_TestData.NewCurrency("QTA"), "NFD=0");

	YAxUnit.ExpectThat(Result).Equal("100 QTA");

EndProcedure

#EndRegion
