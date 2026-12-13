// Tests of CommonModule.ReportsACSServerReusable

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests
		.Tag("Reports")
		.AddTestSuite("Common module ReportsACSServerReusable. Account types")
			.AddServerTest("AccountTypes", "GetBalanceSheetAccountTypes() and GetIncomeStatementAccountTypes(). Have no common types")
			.AddServerTest("GetNegativeAmountAccountTypes", "GetNegativeAmountAccountTypes(). Type, is shown with the opposite sign")
				.WithParameters("AccountsPayable", True)
				.WithParameters("Equity", True)
				.WithParameters("Income", True)
				.WithParameters("Bank", False)
				.WithParameters("Expense", False)
	;

EndProcedure

Procedure AccountTypes() Export

	BalanceSheetTypes    = ReportsACSServerReusable.GetBalanceSheetAccountTypes();
	IncomeStatementTypes = ReportsACSServerReusable.GetIncomeStatementAccountTypes();

	YAxUnit.ExpectThat(BalanceSheetTypes.Count()).Equal(10);
	YAxUnit.ExpectThat(IncomeStatementTypes.Count()).Equal(6);
	For Each CurrentType In IncomeStatementTypes Do
		YAxUnit.ExpectThat(BalanceSheetTypes.Find(CurrentType)).IsUndefined();
	EndDo;

EndProcedure

Procedure GetNegativeAmountAccountTypes(TypeName, ExpectedResult) Export

	Result = ReportsACSServerReusable.GetNegativeAmountAccountTypes();

	YAxUnit.ExpectThat(Result.Find(Enums.AccountTypes[TypeName]) <> Undefined).Equal(ExpectedResult);

EndProcedure

#EndRegion
