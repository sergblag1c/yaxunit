// Tests of CommonModule.AccountingCoreCached

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests.InTransaction()
		.Tag("Accounting core")
		.AddTestSuite("Common module AccountingCoreCached. GetMaximumExtDimensionCount()")
			.AddServerTest("GetMaximumExtDimensionCount", "GetMaximumExtDimensionCount(). Returns the limit from the metadata")
		.AddTestSuite("Common module AccountingCoreCached. GetAccountProperties()")
			.AddServerTest("GetAccountProperties_EmptyAccount", "GetAccountProperties(). Returns default values for an empty account")
			.AddServerTest("GetAccountProperties_MainProperties", "GetAccountProperties(). Returns the account attributes")
			.AddServerTest("GetAccountProperties_ExtDimensions", "GetAccountProperties(). Returns the account dimensions")
	;

EndProcedure

Procedure GetMaximumExtDimensionCount() Export

	YAxUnit.ExpectThat(AccountingCoreCached.GetMaximumExtDimensionCount()).Equal(2);

EndProcedure

Procedure GetAccountProperties_EmptyAccount() Export

	Result = AccountingCoreCached.GetAccountProperties(ChartsOfAccounts.ChartOfAccounts.EmptyRef());

	YAxUnit.ExpectThat(Result)
		.Property("Ref").Equal(ChartsOfAccounts.ChartOfAccounts.EmptyRef())
		.Property("AccountType").Equal(Enums.AccountTypes.EmptyRef())
		.Property("CurrencyAccounting").IsFalse()
		.Property("ExtDimensionsCount").Equal(0)
		.Property("ExtDimension1").IsUndefined()
		.Property("ExtDimension2").IsUndefined();

EndProcedure

Procedure GetAccountProperties_MainProperties() Export

	Currency = CBK_TestData.NewCurrency();
	Account  = CBK_TestData.NewAccount("OtherCurrentLiability", New Structure("Currency, CreditCard", Currency, True));

	Result = AccountingCoreCached.GetAccountProperties(Account);

	YAxUnit.ExpectThat(Result)
		.Property("Ref").Equal(Account)
		.Property("AccountType").Equal(Enums.AccountTypes.OtherCurrentLiability)
		.Property("CurrencyAccounting").IsTrue()
		.Property("Currency").Equal(Currency)
		.Property("CreditCard").IsTrue()
		.Property("ExtDimensionsCount").Equal(0)
		.Property("HasAnalyticsByCompany").IsFalse()
		.Property("HasAnalyticsByDocument").IsFalse();

EndProcedure

Procedure GetAccountProperties_ExtDimensions() Export

	Account = CBK_TestData.NewAccount("AccountsReceivable", , "Company,Document");

	Result = AccountingCoreCached.GetAccountProperties(Account);

	YAxUnit.ExpectThat(Result)
		.Property("ExtDimensionsCount").Equal(2)
		.Property("ExtDimension1").Equal(ChartsOfCharacteristicTypes.Dimensions.Company)
		.Property("ExtDimension2").Equal(ChartsOfCharacteristicTypes.Dimensions.Document)
		.Property("HasAnalyticsByCompany").IsTrue()
		.Property("HasAnalyticsByDocument").IsTrue();

EndProcedure

#EndRegion
