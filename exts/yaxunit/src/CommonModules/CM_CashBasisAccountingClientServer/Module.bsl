// Tests of CommonModule.CashBasisAccountingClientServer

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests.InTransaction()
		.Tag("Accounting core")
		.AddTestSuite("Common module CashBasisAccountingClientServer. AccountTypesSupportMapping()")
			.AddServerTest("AccountTypesSupportMapping", "AccountTypesSupportMapping(). Method, account types")
				.WithParameters("CashWithInventory", "AccountsReceivable,AccountsPayable,OtherCurrentAsset,OtherCurrentLiability")
				.WithParameters("CashWithoutInventory", "AccountsReceivable,AccountsPayable,Inventory,OtherCurrentAsset,OtherCurrentLiability")
				.WithParameters("Cash", "")
			.AddServerTest("AccountTypesSupportMapping_FromConstant", "AccountTypesSupportMapping(). Takes the method from the constant by default")
		.AddTestSuite("Common module CashBasisAccountingClientServer. AccountTypesRequireMapping()")
			.AddServerTest("AccountTypesRequireMapping", "AccountTypesRequireMapping(). Method, account types")
				.WithParameters("CashWithInventory", "AccountsReceivable,AccountsPayable")
				.WithParameters("CashWithoutInventory", "AccountsReceivable,AccountsPayable,Inventory")
				.WithParameters("Cash", "")
			.AddServerTest("AccountTypesRequireMapping_FromConstant", "AccountTypesRequireMapping(). Takes the method from the constant by default")
		.AddTestSuite("Common module CashBasisAccountingClientServer. Cash equivalents")
			.AddServerTest("AccountTypesAllowedInCashEquivalent", "AccountTypesAllowedInCashEquivalent(). Returns income and expense types")
			.AddServerTest("GetCashBasisEquivalentDefaultAccountTypes", "GetCashBasisEquivalentDefaultAccountTypes(). Account type, equivalent types")
				.WithParameters("AccountsReceivable", "Income,OtherIncome")
				.WithParameters("Inventory", "CostOfSales")
				.WithParameters("OtherCurrentAsset", "Expense,OtherExpense")
				.WithParameters("AccountsPayable", "Expense,OtherExpense")
				.WithParameters("OtherCurrentLiability", "Expense,OtherExpense")
			.AddServerTest("GetCashBasisEquivalentDefaultAccountTypes_Undefined", "GetCashBasisEquivalentDefaultAccountTypes(). Returns Undefined for other types")
		.AddTestSuite("Common module CashBasisAccountingClientServer. Account type checks")
			.AddServerTest("IsAccountTypeSupportsMapping", "IsAccountTypeSupportsMapping(). Method, account type, result")
				.WithParameters("CashWithInventory", "OtherCurrentAsset", True)
				.WithParameters("CashWithInventory", "Inventory", False)
				.WithParameters("CashWithoutInventory", "Inventory", True)
				.WithParameters("Cash", "AccountsReceivable", False)
			.AddServerTest("IsAccountTypeRequiresMapping", "IsAccountTypeRequiresMapping(). Method, account type, result")
				.WithParameters("CashWithInventory", "AccountsPayable", True)
				.WithParameters("CashWithInventory", "OtherCurrentAsset", False)
				.WithParameters("CashWithoutInventory", "Inventory", True)
				.WithParameters("Cash", "AccountsReceivable", False)
	;

EndProcedure

Procedure AccountTypesSupportMapping(MethodName, ExpectedTypeNames) Export

	Result = CashBasisAccountingClientServer.AccountTypesSupportMapping(Enums.CashBasisAccountingMethod[MethodName]);

	YAxUnit.ExpectThat(Result).Equal(AccountTypes(ExpectedTypeNames));

EndProcedure

Procedure AccountTypesSupportMapping_FromConstant() Export

	SetMethod("CashWithInventory");

	YAxUnit.ExpectThat(CashBasisAccountingClientServer.AccountTypesSupportMapping())
		.Equal(AccountTypes("AccountsReceivable,AccountsPayable,OtherCurrentAsset,OtherCurrentLiability"));

EndProcedure

Procedure AccountTypesRequireMapping(MethodName, ExpectedTypeNames) Export

	Result = CashBasisAccountingClientServer.AccountTypesRequireMapping(Enums.CashBasisAccountingMethod[MethodName]);

	YAxUnit.ExpectThat(Result).Equal(AccountTypes(ExpectedTypeNames));

EndProcedure

Procedure AccountTypesRequireMapping_FromConstant() Export

	SetMethod("CashWithoutInventory");

	YAxUnit.ExpectThat(CashBasisAccountingClientServer.AccountTypesRequireMapping())
		.Equal(AccountTypes("AccountsReceivable,AccountsPayable,Inventory"));

EndProcedure

Procedure AccountTypesAllowedInCashEquivalent() Export

	YAxUnit.ExpectThat(CashBasisAccountingClientServer.AccountTypesAllowedInCashEquivalent())
		.Equal(AccountTypes("Income,CostOfSales,Expense,OtherIncome,OtherExpense,IncomeTaxExpense"));

EndProcedure

Procedure GetCashBasisEquivalentDefaultAccountTypes(AccountTypeName, ExpectedTypeNames) Export

	Result = CashBasisAccountingClientServer.GetCashBasisEquivalentDefaultAccountTypes(Enums.AccountTypes[AccountTypeName]);

	YAxUnit.ExpectThat(Result.UnloadValues()).Equal(AccountTypes(ExpectedTypeNames));

EndProcedure

Procedure GetCashBasisEquivalentDefaultAccountTypes_Undefined() Export

	Result = CashBasisAccountingClientServer.GetCashBasisEquivalentDefaultAccountTypes(Enums.AccountTypes.Bank);

	YAxUnit.ExpectThat(Result).IsUndefined();

EndProcedure

Procedure IsAccountTypeSupportsMapping(MethodName, AccountTypeName, ExpectedResult) Export

	SetMethod(MethodName);

	YAxUnit.ExpectThat(CashBasisAccountingClientServer.IsAccountTypeSupportsMapping(Enums.AccountTypes[AccountTypeName]))
		.Equal(ExpectedResult);

EndProcedure

Procedure IsAccountTypeRequiresMapping(MethodName, AccountTypeName, ExpectedResult) Export

	SetMethod(MethodName);

	YAxUnit.ExpectThat(CashBasisAccountingClientServer.IsAccountTypeRequiresMapping(Enums.AccountTypes[AccountTypeName]))
		.Equal(ExpectedResult);

EndProcedure

#EndRegion

#Region Private

Procedure SetMethod(MethodName)

	CBK_TestData.SetConstant("CashBasisAccountingMethod", Enums.CashBasisAccountingMethod[MethodName]);

EndProcedure

Function AccountTypes(Names)

	Result = New Array;
	If Not IsBlankString(Names) Then
		For Each Name In StrSplit(Names, ",") Do
			Result.Add(Enums.AccountTypes[Name]);
		EndDo;
	EndIf;

	Return Result;

EndFunction

#EndRegion
