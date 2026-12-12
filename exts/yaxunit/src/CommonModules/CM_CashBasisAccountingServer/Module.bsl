// Tests of CommonModule.CashBasisAccountingServer
//
// Not tested here: UpdateCashBasisRecordsForExistingDocuments() and the successful branch of
// MarkAccountMappingAsFinished(), because they start background jobs.

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests.InTransaction()
		.Tag("Accounting core")
		.AddTestSuite("Common module CashBasisAccountingServer. Getters")
			.AddServerTest("GetCashBasisEquivalentByAccountType", "GetCashBasisEquivalentByAccountType(). Returns the equivalent from the settings")
			.AddServerTest("GetCashBasisEquivalentByAccountType_Empty", "GetCashBasisEquivalentByAccountType(). Returns an empty reference without an account type")
			.AddServerTest("GetAccountsThatRequireMapping", "GetAccountsThatRequireMapping(). Returns accounts without an equivalent")
			.AddServerTest("GetAccountsThatRequireMapping_AsOfDate", "GetAccountsThatRequireMapping(). Takes the date into account")
			.AddServerTest("GetAccountsThatRequireMapping_OptionalTypes", "GetAccountsThatRequireMapping(). CURRENT BEHAVIOR: includes types with optional mapping")
			.AddServerTest("GetCashBasisAccountEquivalentsMap", "GetCashBasisAccountEquivalentsMap(). Returns the latest equivalent")
		.AddTestSuite("Common module CashBasisAccountingServer. UseModifiedCashBasis()")
			.AddServerTest("UseModifiedCashBasis", "UseModifiedCashBasis(). Available, date, result")
				.WithParameters(True, '20241231', True)
				.WithParameters(True, '20250101', False)
				.WithParameters(False, '20240101', False)
		.AddTestSuite("Common module CashBasisAccountingServer. Availability")
			.AddServerTest("CashBasisWithInventoryIsAvailable", "CashBasisWithInventoryIsAvailable(). Inventory, reporting method, company type, result")
				.WithParameters(True, "AccrualAndCash", "Product", True)
				.WithParameters(True, "AccrualAndCash", "Both", True)
				.WithParameters(True, "AccrualAndCash", "Service", False)
				.WithParameters(True, "AccrualOnly", "Product", False)
			.AddServerTest("CashBasisPreviousVersionIsAvailable", "CashBasisPreviousVersionIsAvailable(). Follows the constant")
				.WithParameters(True)
				.WithParameters(False)
		.AddTestSuite("Common module CashBasisAccountingServer. Availability, inventory is on")
			.Before("TurnInventoryOn").After("RestoreFunctionalOptions")
			.AddServerTest("CashBasisWithInventoryIsAvailable_InventoryOn", "CashBasisWithInventoryIsAvailable(). Reads the settings without parameters")
		.AddTestSuite("Common module CashBasisAccountingServer. Availability, inventory is off")
			.Before("TurnInventoryOff").After("RestoreFunctionalOptions")
			.AddServerTest("CashBasisWithInventoryIsAvailable_InventoryOff", "CashBasisWithInventoryIsAvailable(). Not available without inventory")
		.AddTestSuite("Common module CashBasisAccountingServer. MarkAccountMappingAsFinished()")
			.AddServerTest("MarkAccountMappingAsFinished_RollbackToCash", "MarkAccountMappingAsFinished(). Failure returns to Cash when the previous version is available")
			.AddServerTest("MarkAccountMappingAsFinished_RollbackToPrevious", "MarkAccountMappingAsFinished(). Failure returns to the previous method")
			.AddServerTest("MarkAccountMappingAsFinished_SkipRollback", "MarkAccountMappingAsFinished(). Keeps settings when the rollback is skipped")
		.AddTestSuite("Common module CashBasisAccountingServer. WriteAccountMapping()")
			.AddServerTest("WriteAccountMapping_EmptyEquivalent", "WriteAccountMapping(). Raises an exception for an empty equivalent")
			.AddServerTest("WriteAccountMapping_First", "WriteAccountMapping(). Moves the first mapping to the minimum date")
			.AddServerTest("WriteAccountMapping_Next", "WriteAccountMapping(). Keeps the date of the next mapping")
		.AddTestSuite("Common module CashBasisAccountingServer. WriteAccountsMapping()")
			.AddServerTest("WriteAccountsMapping_New", "WriteAccountsMapping(). Adds mapping of several accounts")
			.AddServerTest("WriteAccountsMapping_Update", "WriteAccountsMapping(). Changes the mapping of the same date")
			.AddServerTest("WriteAccountsMapping_ParameterIsChanged", "WriteAccountsMapping(). CURRENT BEHAVIOR: removes updated accounts from the passed map")
		.AddTestSuite("Common module CashBasisAccountingServer. Deleting the mapping")
			.AddServerTest("DeleteFutureMapping", "DeleteFutureMapping(). Deletes only records after the date")
			.AddServerTest("DeleteFutureMapping_OneAccount", "DeleteFutureMapping(). Deletes records of the passed account only")
			.AddServerTest("DeleteAllExistingMapping", "DeleteAllExistingMapping(). Deletes all records")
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

#Region Getters

Procedure GetCashBasisEquivalentByAccountType() Export

	Equivalent = CBK_TestData.NewAccount("Income");
	CBK_TestData.SetAccountTypeSettings("AccountsReceivable", New Structure("DefaultCashBasisEquivalent", Equivalent));

	Result = CashBasisAccountingServer.GetCashBasisEquivalentByAccountType(Enums.AccountTypes.AccountsReceivable);

	YAxUnit.ExpectThat(Result).Equal(Equivalent);

EndProcedure

Procedure GetCashBasisEquivalentByAccountType_Empty() Export

	Result = CashBasisAccountingServer.GetCashBasisEquivalentByAccountType(Undefined);

	YAxUnit.ExpectThat(Result).Equal(ChartsOfAccounts.ChartOfAccounts.EmptyRef());

EndProcedure

Procedure GetAccountsThatRequireMapping() Export

	Mapped    = CBK_TestData.NewAccount("AccountsReceivable");
	NotMapped = CBK_TestData.NewAccount("AccountsReceivable");
	OtherType = CBK_TestData.NewAccount("Bank");
	NewMapping('20240101', Mapped, CBK_TestData.NewAccount("Income"));

	Result = CashBasisAccountingServer.GetAccountsThatRequireMapping(, Enums.CashBasisAccountingMethod.CashWithInventory);

	ExpectInArray(Result, NotMapped, True);
	ExpectInArray(Result, Mapped, False);
	ExpectInArray(Result, OtherType, False);

EndProcedure

Procedure GetAccountsThatRequireMapping_AsOfDate() Export

	Account = CBK_TestData.NewAccount("AccountsReceivable");
	Method  = Enums.CashBasisAccountingMethod.CashWithInventory;
	NewMapping('20240115120000', Account, CBK_TestData.NewAccount("Income"));

	ExpectInArray(CashBasisAccountingServer.GetAccountsThatRequireMapping('20240114', Method), Account, True);
	ExpectInArray(CashBasisAccountingServer.GetAccountsThatRequireMapping('20240115', Method), Account, False);

EndProcedure

// The function filters by AccountTypesSupportMapping(), not by AccountTypesRequireMapping(),
// so it also returns accounts whose mapping is optional.
Procedure GetAccountsThatRequireMapping_OptionalTypes() Export

	Account = CBK_TestData.NewAccount("OtherCurrentAsset");

	Result = CashBasisAccountingServer.GetAccountsThatRequireMapping(, Enums.CashBasisAccountingMethod.CashWithInventory);

	ExpectInArray(Result, Account, True);

EndProcedure

Procedure GetCashBasisAccountEquivalentsMap() Export

	Account          = CBK_TestData.NewAccount("AccountsReceivable");
	LatestEquivalent = CBK_TestData.NewAccount("OtherIncome");
	NewMapping('20240101', Account, CBK_TestData.NewAccount("Income"));
	NewMapping('20240201', Account, LatestEquivalent);

	YAxUnit.ExpectThat(CashBasisAccountingServer.GetCashBasisAccountEquivalentsMap().Get(Account)).Equal(LatestEquivalent);

EndProcedure

#EndRegion

#Region Availability

Procedure UseModifiedCashBasis(IsAvailable, Date, ExpectedResult) Export

	CBK_TestData.SetConstant("ModifiedCashAvailability", IsAvailable);
	CBK_TestData.SetConstant("CashBasisMappingDeadline", '20240615');
	CBK_TestData.SetConstant("FirstMonthOfFiscalYear", 1);

	YAxUnit.ExpectThat(CashBasisAccountingServer.UseModifiedCashBasis(Date)).Equal(ExpectedResult);

EndProcedure

Procedure CashBasisWithInventoryIsAvailable(InventoryAvailable, ReportingMethodName, ProductOrServiceName, ExpectedResult) Export

	Result = CashBasisAccountingServer.CashBasisWithInventoryIsAvailable(
		InventoryAvailable,
		Enums.ReportingMethod[ReportingMethodName],
		Enums.ProductOrService[ProductOrServiceName]);

	YAxUnit.ExpectThat(Result).Equal(ExpectedResult);

EndProcedure

Procedure CashBasisWithInventoryIsAvailable_InventoryOn() Export

	CBK_TestData.SetConstant("ReportingMethod", Enums.ReportingMethod.AccrualAndCash);

	YAxUnit.ExpectThat(CashBasisAccountingServer.CashBasisWithInventoryIsAvailable()).IsTrue();

EndProcedure

Procedure CashBasisWithInventoryIsAvailable_InventoryOff() Export

	CBK_TestData.SetConstant("ReportingMethod", Enums.ReportingMethod.AccrualAndCash);

	YAxUnit.ExpectThat(CashBasisAccountingServer.CashBasisWithInventoryIsAvailable()).IsFalse();

EndProcedure

Procedure CashBasisPreviousVersionIsAvailable(ConstantValue) Export

	CBK_TestData.SetConstant("ModifiedCashAvailability", ConstantValue);

	YAxUnit.ExpectThat(CashBasisAccountingServer.CashBasisPreviousVersionIsAvailable()).Equal(ConstantValue);

EndProcedure

#EndRegion

#Region MarkAccountMappingAsFinished

Procedure MarkAccountMappingAsFinished_RollbackToCash() Export

	SetMappingConstants(True, "CashWithInventory");

	CashBasisAccountingServer.MarkAccountMappingAsFinished(New Structure("Success", False));

	YAxUnit.ExpectThat(Constants.CashBasisAccountingMethod.Get()).Equal(Enums.CashBasisAccountingMethod.Cash);
	YAxUnit.ExpectThat(Constants.CashBasisAccountMappingCompleted.Get()).IsFalse();

EndProcedure

Procedure MarkAccountMappingAsFinished_RollbackToPrevious() Export

	SetMappingConstants(False, "CashWithInventory");

	CashBasisAccountingServer.MarkAccountMappingAsFinished(New Structure("Success", False));

	YAxUnit.ExpectThat(Constants.CashBasisAccountingMethod.Get()).Equal(Enums.CashBasisAccountingMethod.CashWithInventory);
	YAxUnit.ExpectThat(Constants.CashBasisAccountMappingCompleted.Get()).IsFalse();

EndProcedure

Procedure MarkAccountMappingAsFinished_SkipRollback() Export

	SetMappingConstants(True, "CashWithInventory");

	CashBasisAccountingServer.MarkAccountMappingAsFinished(New Structure("Success, SkipSettingsRollback", False, True));

	YAxUnit.ExpectThat(Constants.CashBasisAccountingMethod.Get()).Equal(Enums.CashBasisAccountingMethod.CashWithoutInventory);
	YAxUnit.ExpectThat(Constants.CashBasisAccountMappingCompleted.Get()).IsTrue();

EndProcedure

#EndRegion

#Region WritingMapping

Procedure WriteAccountMapping_EmptyEquivalent() Export

	YAxUnit.ExpectThat(CashBasisAccountingServer)
		.Method("WriteAccountMapping")
		.Parameter('20240101')
		.Parameter(CBK_TestData.NewAccount("AccountsReceivable"))
		.Parameter(ChartsOfAccounts.ChartOfAccounts.EmptyRef())
		.ThrowsException("Cash Basis Equivalent cannot be empty");

EndProcedure

Procedure WriteAccountMapping_First() Export

	Account    = CBK_TestData.NewAccount("AccountsReceivable");
	Equivalent = CBK_TestData.NewAccount("Income");

	CashBasisAccountingServer.WriteAccountMapping('20240101', Account, Equivalent);

	Mapping = MappingOf(Account);
	YAxUnit.ExpectThat(Mapping.Count()).Equal(1);
	YAxUnit.ExpectThat(Mapping[0].Period).Equal(MinimumDate());
	YAxUnit.ExpectThat(Mapping[0].Equivalent).Equal(Equivalent);

EndProcedure

Procedure WriteAccountMapping_Next() Export

	Account       = CBK_TestData.NewAccount("AccountsReceivable");
	NewEquivalent = CBK_TestData.NewAccount("OtherIncome");
	NewMapping(MinimumDate(), Account, CBK_TestData.NewAccount("Income"));

	CashBasisAccountingServer.WriteAccountMapping('20240201', Account, NewEquivalent);

	Mapping = MappingOf(Account);
	YAxUnit.ExpectThat(Mapping.Count()).Equal(2);
	YAxUnit.ExpectThat(Mapping[1].Period).Equal('20240201');
	YAxUnit.ExpectThat(Mapping[1].Equivalent).Equal(NewEquivalent);

EndProcedure

Procedure WriteAccountsMapping_New() Export

	Receivable  = CBK_TestData.NewAccount("AccountsReceivable");
	Payable     = CBK_TestData.NewAccount("AccountsPayable");
	Income      = CBK_TestData.NewAccount("Income");
	Expense     = CBK_TestData.NewAccount("Expense");
	Equivalents = New Map;
	Equivalents.Insert(Receivable, Income);
	Equivalents.Insert(Payable, Expense);

	CashBasisAccountingServer.WriteAccountsMapping(MinimumDate(), Equivalents);

	YAxUnit.ExpectThat(MappingOf(Receivable)[0].Equivalent).Equal(Income);
	YAxUnit.ExpectThat(MappingOf(Payable)[0].Equivalent).Equal(Expense);

EndProcedure

Procedure WriteAccountsMapping_Update() Export

	Account       = CBK_TestData.NewAccount("AccountsReceivable");
	NewEquivalent = CBK_TestData.NewAccount("OtherIncome");
	NewMapping(MinimumDate(), Account, CBK_TestData.NewAccount("Income"));
	Equivalents = New Map;
	Equivalents.Insert(Account, NewEquivalent);

	CashBasisAccountingServer.WriteAccountsMapping(MinimumDate(), Equivalents);

	Mapping = MappingOf(Account);
	YAxUnit.ExpectThat(Mapping.Count()).Equal(1);
	YAxUnit.ExpectThat(Mapping[0].Equivalent).Equal(NewEquivalent);

EndProcedure

// The parameter is declared with Val, but Val does not copy the map:
// accounts that already have a record for the date are removed from the caller's map.
Procedure WriteAccountsMapping_ParameterIsChanged() Export

	Account = CBK_TestData.NewAccount("AccountsReceivable");
	NewMapping(MinimumDate(), Account, CBK_TestData.NewAccount("Income"));
	Equivalents = New Map;
	Equivalents.Insert(Account, CBK_TestData.NewAccount("OtherIncome"));

	CashBasisAccountingServer.WriteAccountsMapping(MinimumDate(), Equivalents);

	YAxUnit.ExpectThat(Equivalents.Count()).Equal(0);

EndProcedure

#EndRegion

#Region DeletingMapping

Procedure DeleteFutureMapping() Export

	Account    = CBK_TestData.NewAccount("AccountsReceivable");
	Equivalent = CBK_TestData.NewAccount("Income");
	NewMapping('20240101', Account, Equivalent);
	NewMapping('20240201', Account, Equivalent);
	NewMapping('20240301', Account, Equivalent);

	CashBasisAccountingServer.DeleteFutureMapping('20240201');

	Mapping = MappingOf(Account);
	YAxUnit.ExpectThat(Mapping.Count()).Equal(2);
	YAxUnit.ExpectThat(Mapping[1].Period).Equal('20240201');

EndProcedure

Procedure DeleteFutureMapping_OneAccount() Export

	Account      = CBK_TestData.NewAccount("AccountsReceivable");
	OtherAccount = CBK_TestData.NewAccount("AccountsReceivable");
	Equivalent   = CBK_TestData.NewAccount("Income");
	NewMapping('20240201', Account, Equivalent);
	NewMapping('20240201', OtherAccount, Equivalent);

	CashBasisAccountingServer.DeleteFutureMapping('20240101', Account);

	YAxUnit.ExpectThat(MappingOf(Account).Count()).Equal(0);
	YAxUnit.ExpectThat(MappingOf(OtherAccount).Count()).Equal(1);

EndProcedure

Procedure DeleteAllExistingMapping() Export

	Account    = CBK_TestData.NewAccount("AccountsReceivable");
	Equivalent = CBK_TestData.NewAccount("Income");
	NewMapping(MinimumDate(), Account, Equivalent);
	NewMapping('20240201', Account, Equivalent);

	CashBasisAccountingServer.DeleteAllExistingMapping();

	YAxUnit.ExpectThat(CashBasisAccountingServer.GetCashBasisAccountEquivalentsMap().Count()).Equal(0);

EndProcedure

#EndRegion

#EndRegion

#Region Private

Function MinimumDate()

	Return AccountingSuiteServerReusable.GetMininumDateAllowed();

EndFunction

Procedure NewMapping(Period, Account, Equivalent)

	CBK_TestData.NewRegisterRecord("CashBasisEquivalents",
		New Structure("Period, Account, Equivalent", Period, Account, Equivalent));

EndProcedure

Function MappingOf(Account)

	Query = New Query("SELECT Period, Equivalent FROM InformationRegister.CashBasisEquivalents WHERE Account = &Account ORDER BY Period");
	Query.SetParameter("Account", Account);

	Return Query.Execute().Unload();

EndFunction

Procedure SetMappingConstants(PreviousVersionAvailable, PreviousMethodName)

	CBK_TestData.SetConstant("ModifiedCashAvailability", PreviousVersionAvailable);
	CBK_TestData.SetConstant("CashBasisPreviousAccountingMethod", Enums.CashBasisAccountingMethod[PreviousMethodName]);
	CBK_TestData.SetConstant("CashBasisAccountingMethod", Enums.CashBasisAccountingMethod.CashWithoutInventory);
	CBK_TestData.SetConstant("CashBasisAccountMappingCompleted", True);

EndProcedure

Procedure ExpectInArray(Array, Value, IsExpected)

	YAxUnit.ExpectThat(Array.Find(Value) <> Undefined, String(Value)).Equal(IsExpected);

EndProcedure

#EndRegion
