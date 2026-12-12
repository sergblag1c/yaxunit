// Tests of CommonModule.AccountingSettingsFormServerCall

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests.InTransaction()
		.Tag("Accounting core")
		.AddTestSuite("Common module AccountingSettingsFormServerCall. Code length")
			.AddServerTest("CheckExistingAccountCodesLength", "CheckExistingAccountCodesLength(). Counts accounts with codes of the length")
			.AddServerTest("GetChartOfAccountsCodeLengthTooltip", "GetChartOfAccountsCodeLengthTooltip(). Contains the length")
			.AddServerTest("GetChartOfAccountsCodeLengthErrorMessage", "GetChartOfAccountsCodeLengthErrorMessage(). Contains the length")
		.AddTestSuite("Common module AccountingSettingsFormServerCall. ChangeDefaultAccountAtServer()")
			.AddServerTest("ChangeDefaultAccountAtServer", "ChangeDefaultAccountAtServer(). Writes the constant and returns the equivalent")
			.AddServerTest("ChangeDefaultAccountAtServer_Inventory", "ChangeDefaultAccountAtServer(). Inventory has no equivalent in Cash with inventory")
	;

EndProcedure

Procedure CheckExistingAccountCodesLength() Export

	CountBefore = AccountingSettingsFormServerCall.CheckExistingAccountCodesLength(7);
	CBK_TestData.NewAccount("Bank", New Structure("Code", "ZZTEST1"));
	CBK_TestData.NewAccount("Bank", New Structure("Code", "ZZTEST"));

	Result = AccountingSettingsFormServerCall.CheckExistingAccountCodesLength(7);

	YAxUnit.ExpectThat(Result - CountBefore).Equal(1);

EndProcedure

Procedure GetChartOfAccountsCodeLengthTooltip() Export

	YAxUnit.ExpectThat(AccountingSettingsFormServerCall.GetChartOfAccountsCodeLengthTooltip(7))
		.Equal("Codes up to 7 characters will be allowed.");

EndProcedure

Procedure GetChartOfAccountsCodeLengthErrorMessage() Export

	YAxUnit.ExpectThat(AccountingSettingsFormServerCall.GetChartOfAccountsCodeLengthErrorMessage(7))
		.Contains("maximum code length is set at 7 characters");

EndProcedure

Procedure ChangeDefaultAccountAtServer() Export

	Account    = CBK_TestData.NewAccount("Expense");
	Equivalent = CBK_TestData.NewAccount("OtherExpense");
	NewMapping(Account, Equivalent);

	Result = AccountingSettingsFormServerCall.ChangeDefaultAccountAtServer("ExchangeLoss", Account, Enums.AccountTypes.Expense);

	YAxUnit.ExpectThat(Result)
		.Property("DataPath").Equal("ConstantsSet.ExchangeLoss")
		.Property("CashBasisAccountEquivalent").Equal(Equivalent);
	YAxUnit.ExpectThat(Constants.ExchangeLoss.Get()).Equal(Account);

EndProcedure

Procedure ChangeDefaultAccountAtServer_Inventory() Export

	Account = CBK_TestData.NewAccount("Inventory");
	NewMapping(Account, CBK_TestData.NewAccount("CostOfSales"));
	CBK_TestData.SetConstant("CashBasisAccountingMethod", Enums.CashBasisAccountingMethod.CashWithInventory);

	Result = AccountingSettingsFormServerCall.ChangeDefaultAccountAtServer("InventoryAccount", Account, Enums.AccountTypes.Inventory);

	YAxUnit.ExpectThat(Result).Property("CashBasisAccountEquivalent").Equal(ChartsOfAccounts.ChartOfAccounts.EmptyRef());

EndProcedure

#EndRegion

#Region Private

Procedure NewMapping(Account, Equivalent)

	CBK_TestData.NewRegisterRecord("CashBasisEquivalents",
		New Structure("Period, Account, Equivalent", '20240101', Account, Equivalent));

EndProcedure

#EndRegion
