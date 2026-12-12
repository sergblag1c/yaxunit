// Tests of the manager module of Catalog.Currencies

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests.InTransaction()
		.Tag("Accounting core")
		.AddTestSuite("Catalog Currencies. CheckCurrencyInBaseOrClassificator()")
			.AddServerTest("CheckCurrencyInBaseOrClassificator_Unique", "CheckCurrencyInBaseOrClassificator(). Accepts a unique currency")
			.AddServerTest("CheckCurrencyInBaseOrClassificator_SameRef", "CheckCurrencyInBaseOrClassificator(). Does not compare the currency with itself")
			.AddServerTest("CheckCurrencyInBaseOrClassificator_Duplicate", "CheckCurrencyInBaseOrClassificator(). Raises an exception for a used code")
			.AddServerTest("CheckCurrencyInBaseOrClassificator_Classifier", "CheckCurrencyInBaseOrClassificator(). Classifier: numeric code, alphabetical code, error")
				.WithParameters("978", "QTA", "Numeric code 978")
				.WithParameters("000", "EUR", "Alpabetical code EUR")
		.AddTestSuite("Catalog Currencies. Other methods")
			.AddServerTest("GetCurreciesClassifier", "GetCurreciesClassifier(). Contains the euro")
			.AddServerTest("GetIgnoredAttributesForDeduplicationTool", "GetIgnoredAttributesForDeduplicationTool(). Returns existing attributes")
	;

EndProcedure

#Region CheckCurrencyInBaseOrClassificator

Procedure CheckCurrencyInBaseOrClassificator_Unique() Export

	Catalogs.Currencies.CheckCurrencyInBaseOrClassificator(Catalogs.Currencies.EmptyRef(), "000", "QTA", True);

	// The method returns no value: a test without an exception is a passed test.
	YAxUnit.ExpectThat(True).IsTrue();

EndProcedure

Procedure CheckCurrencyInBaseOrClassificator_SameRef() Export

	Currency = CBK_TestData.NewCurrency("QTA");

	Catalogs.Currencies.CheckCurrencyInBaseOrClassificator(Currency, "000", "QTA");

	YAxUnit.ExpectThat(True).IsTrue();

EndProcedure

Procedure CheckCurrencyInBaseOrClassificator_Duplicate() Export

	CBK_TestData.NewCurrency("QTA");

	YAxUnit.ExpectThat(Catalogs.Currencies)
		.Method("CheckCurrencyInBaseOrClassificator")
		.Parameter(Catalogs.Currencies.EmptyRef())
		.Parameter("000")
		.Parameter("QTA")
		.ThrowsException("is not unique");

EndProcedure

Procedure CheckCurrencyInBaseOrClassificator_Classifier(NumericCode, AlphaCode, ExpectedError) Export

	// The database may already contain the currency, its reference excludes it from the first check.
	Currency = Catalogs.Currencies.FindByDescription(AlphaCode, True);

	YAxUnit.ExpectThat(Catalogs.Currencies)
		.Method("CheckCurrencyInBaseOrClassificator")
		.Parameter(Currency)
		.Parameter(NumericCode)
		.Parameter(AlphaCode)
		.Parameter(True)
		.ThrowsException(ExpectedError);

EndProcedure

#EndRegion

Procedure GetCurreciesClassifier() Export

	Result = Catalogs.Currencies.GetCurreciesClassifier();

	Row = Result.Find("EUR", "CodeSymbol");
	YAxUnit.ExpectThat(Row).IsNotUndefined();
	YAxUnit.ExpectThat(Row.Code).Equal("978");

EndProcedure

Procedure GetIgnoredAttributesForDeduplicationTool() Export

	Result = Catalogs.Currencies.GetIgnoredAttributesForDeduplicationTool();

	YAxUnit.ExpectThat(Result.Count()).Equal(4);
	For Each Attribute In Result Do
		YAxUnit.ExpectThat(Metadata.Catalogs.Currencies.Attributes.Find(Attribute.Key), Attribute.Key).IsNotUndefined();
	EndDo;

EndProcedure

#EndRegion
