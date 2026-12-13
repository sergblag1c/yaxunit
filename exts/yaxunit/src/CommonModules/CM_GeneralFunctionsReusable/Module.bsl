// Tests of CommonModule.GeneralFunctionsReusable

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests.InTransaction()
		.Tag("Common utilities")
		.AddTestSuite("Common module GeneralFunctionsReusable. Account types")
			.AddServerTest("CurrencyUsedAccountType", "CurrencyUsedAccountType(). Type, credit card, result")
				.WithParameters("Bank", False, True)
				.WithParameters("AccountsPayable", False, True)
				.WithParameters("AccountsReceivable", False, True)
				.WithParameters("OtherCurrentLiability", True, True)
				.WithParameters("OtherCurrentLiability", False, False)
				.WithParameters("Income", True, False)
			.AddServerTest("IsAccount1099Allowed", "IsAccount1099Allowed(). Type, result")
				.WithParameters("Expense", True)
				.WithParameters("Equity", True)
				.WithParameters("Bank", False)
				.WithParameters("AccountsPayable", False)
			.AddServerTest("GetListOfAccountTypesWithCompanyDimensionAllowed", "GetListOfAccountTypesWithCompanyDimensionAllowed(). Includes AP and AR, excludes banks")
		.AddTestSuite("Common module GeneralFunctionsReusable. Formats")
			.AddServerTest("PricePrecision", "PricePrecisionForOneItem(). Precision of the item, result")
				.WithParameters(0, "2")
				.WithParameters(2, "2")
				.WithParameters(4, "4")
			.AddServerTest("PriceFormatForOneItem", "PriceFormatForOneItem(). Uses the passed precision and shows zero when needed")
			.AddServerTest("DefaultFormats", "DefaultAmountFormat() and DefaultTotalsFormat(). Two decimal places, zero is shown")
	;

EndProcedure

#Region Accounttypes

Procedure CurrencyUsedAccountType(TypeName, CreditCard, ExpectedResult) Export

	YAxUnit.ExpectThat(GeneralFunctionsReusable.CurrencyUsedAccountType(Enums.AccountTypes[TypeName], CreditCard)).Equal(ExpectedResult);

EndProcedure

Procedure IsAccount1099Allowed(TypeName, ExpectedResult) Export

	YAxUnit.ExpectThat(GeneralFunctionsReusable.IsAccount1099Allowed(Enums.AccountTypes[TypeName])).Equal(ExpectedResult);

EndProcedure

Procedure GetListOfAccountTypesWithCompanyDimensionAllowed() Export

	Result = GeneralFunctionsReusable.GetListOfAccountTypesWithCompanyDimensionAllowed();

	YAxUnit.ExpectThat(Result.FindByValue(Enums.AccountTypes.AccountsPayable) = Undefined).IsFalse();
	YAxUnit.ExpectThat(Result.FindByValue(Enums.AccountTypes.AccountsReceivable) = Undefined).IsFalse();
	YAxUnit.ExpectThat(Result.FindByValue(Enums.AccountTypes.Bank) = Undefined).IsTrue();

EndProcedure

#EndRegion

#Region Formats

Procedure PricePrecision(ItemPrecision, ExpectedPrecision) Export

	Product = CBK_TestData.NewCatalogItem("Products", "Test product", New Structure("PricePrecision", ItemPrecision));

	YAxUnit.ExpectThat(GeneralFunctionsReusable.PricePrecisionForOneItem(Product)).Equal(ExpectedPrecision);

EndProcedure

Procedure PriceFormatForOneItem() Export

	YAxUnit.ExpectThat(GeneralFunctionsReusable.PriceFormatForOneItem(Undefined, 3)).Equal("ND=16; NFD=3");
	YAxUnit.ExpectThat(GeneralFunctionsReusable.PriceFormatForOneItem(Undefined, 3, True)).Equal("ND=16; NFD=3; NZ=");

EndProcedure

Procedure DefaultFormats() Export

	For Each FormatString In StrSplit(GeneralFunctionsReusable.DefaultAmountFormat() + "|" + GeneralFunctionsReusable.DefaultTotalsFormat(), "|") Do
		YAxUnit.ExpectThat(Format(0, FormatString)).Equal("0.00");
		YAxUnit.ExpectThat(Format(5.126, FormatString)).Equal("5.13");
	EndDo;

EndProcedure

#EndRegion

#EndRegion
