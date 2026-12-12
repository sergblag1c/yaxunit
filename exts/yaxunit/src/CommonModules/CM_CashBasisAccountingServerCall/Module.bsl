// Tests of CommonModule.CashBasisAccountingServerCall

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests.InTransaction()
		.Tag("Accounting core")
		.AddTestSuite("Common module CashBasisAccountingServerCall. GetEquivalentByAccount()")
			.AddServerTest("GetEquivalentByAccount_ForPeriod", "GetEquivalentByAccount(). Returns the equivalent for the date")
			.AddServerTest("GetEquivalentByAccount_NotMapped", "GetEquivalentByAccount(). Returns an empty reference for an account without mapping")
		.AddTestSuite("Common module CashBasisAccountingServerCall. GetCashBasisAccountingMethodVisibility()")
			.AddServerTest("GetCashBasisAccountingMethodVisibility", "GetCashBasisAccountingMethodVisibility(). Accounting method, previous version available, result")
				.WithParameters("Cash", True, True)
				.WithParameters("Cash", False, False)
				.WithParameters("Accrual", True, False)
		.AddTestSuite("Common module CashBasisAccountingServerCall. GetAvailableCashBasisAccountingMethodList(), inventory is on")
			.Before("TurnInventoryOn").After("RestoreFunctionalOptions")
			.AddServerTest("GetAvailableCashBasisAccountingMethodList", "GetAvailableCashBasisAccountingMethodList(). With inventory: previous version, methods")
				.WithParameters(True, "Cash,CashWithInventory,CashWithoutInventory")
				.WithParameters(False, "CashWithInventory,CashWithoutInventory")
		.AddTestSuite("Common module CashBasisAccountingServerCall. GetAvailableCashBasisAccountingMethodList(), inventory is off")
			.Before("TurnInventoryOff").After("RestoreFunctionalOptions")
			.AddServerTest("GetAvailableCashBasisAccountingMethodList", "GetAvailableCashBasisAccountingMethodList(). Without inventory: previous version, methods")
				.WithParameters(True, "Cash,CashWithoutInventory")
				.WithParameters(False, "CashWithoutInventory")
		.AddTestSuite("Common module CashBasisAccountingServerCall. GetAvailableCashBasisAccountingMethodList(), for a report")
			.AddServerTest("GetAvailableCashBasisAccountingMethodList_ForReport", "GetAvailableCashBasisAccountingMethodList(). For a report: mapping completed, methods")
				.WithParameters(True, "Cash,CashWithInventory")
				.WithParameters(False, "Cash")
	;

EndProcedure

#Region SuiteHandlers

Procedure TurnInventoryOn() Export

	CBK_TestData.SetFunctionalOptionConstant("EnableAdvancedInventory", True);

EndProcedure

Procedure TurnInventoryOff() Export

	CBK_TestData.SetFunctionalOptionConstant("EnableAdvancedInventory", False);

EndProcedure

Procedure RestoreFunctionalOptions() Export

	CBK_TestData.RestoreFunctionalOptionConstants();

EndProcedure

#EndRegion

Procedure GetEquivalentByAccount_ForPeriod() Export

	Account          = CBK_TestData.NewAccount("AccountsReceivable");
	FirstEquivalent  = CBK_TestData.NewAccount("Income");
	SecondEquivalent = CBK_TestData.NewAccount("OtherIncome");
	NewMapping('20240101', Account, FirstEquivalent);
	NewMapping('20240201', Account, SecondEquivalent);

	YAxUnit.ExpectThat(CashBasisAccountingServerCall.GetEquivalentByAccount(Account, '20240115')).Equal(FirstEquivalent);
	YAxUnit.ExpectThat(CashBasisAccountingServerCall.GetEquivalentByAccount(Account, '20240215')).Equal(SecondEquivalent);

EndProcedure

Procedure GetEquivalentByAccount_NotMapped() Export

	Result = CashBasisAccountingServerCall.GetEquivalentByAccount(CBK_TestData.NewAccount("AccountsReceivable"), '20240115');

	YAxUnit.ExpectThat(Result).Equal(ChartsOfAccounts.ChartOfAccounts.EmptyRef());

EndProcedure

Procedure GetCashBasisAccountingMethodVisibility(AccountingMethodName, PreviousVersionAvailable, ExpectedResult) Export

	SetConstants(PreviousVersionAvailable, True);

	Result = CashBasisAccountingServerCall.GetCashBasisAccountingMethodVisibility(Enums.AccountingMethod[AccountingMethodName]);

	YAxUnit.ExpectThat(Result).Equal(ExpectedResult);

EndProcedure

Procedure GetAvailableCashBasisAccountingMethodList(PreviousVersionAvailable, ExpectedMethodNames) Export

	SetConstants(PreviousVersionAvailable, True);
	CBK_TestData.SetConstant("ReportingMethod", Enums.ReportingMethod.AccrualAndCash);

	Result = CashBasisAccountingServerCall.GetAvailableCashBasisAccountingMethodList();

	YAxUnit.ExpectThat(Result.UnloadValues()).Equal(Methods(ExpectedMethodNames));

EndProcedure

Procedure GetAvailableCashBasisAccountingMethodList_ForReport(MappingCompleted, ExpectedMethodNames) Export

	SetConstants(True, MappingCompleted);

	Result = CashBasisAccountingServerCall.GetAvailableCashBasisAccountingMethodList(True);

	YAxUnit.ExpectThat(Result.UnloadValues()).Equal(Methods(ExpectedMethodNames));

EndProcedure

#EndRegion

#Region Private

Procedure SetConstants(PreviousVersionAvailable, MappingCompleted)

	CBK_TestData.SetConstant("ModifiedCashAvailability", PreviousVersionAvailable);
	CBK_TestData.SetConstant("CashBasisAccountMappingCompleted", MappingCompleted);
	CBK_TestData.SetConstant("CashBasisAccountingMethod", Enums.CashBasisAccountingMethod.CashWithInventory);

EndProcedure

Procedure NewMapping(Period, Account, Equivalent)

	CBK_TestData.NewRegisterRecord("CashBasisEquivalents",
		New Structure("Period, Account, Equivalent", Period, Account, Equivalent));

EndProcedure

Function Methods(Names)

	Result = New Array;
	For Each Name In StrSplit(Names, ",") Do
		Result.Add(Enums.CashBasisAccountingMethod[Name]);
	EndDo;

	Return Result;

EndFunction

#EndRegion
