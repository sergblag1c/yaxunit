// Tests of CommonModule.AccountingCoreServer

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests.InTransaction()
		.Tag("Accounting core")
		.AddTestSuite("Common module AccountingCoreServer. SetExtDimension()")
			.AddServerTest("SetExtDimension_ByName", "SetExtDimension(). Sets a dimension by its name")
			.AddServerTest("SetExtDimension_ByRef", "SetExtDimension(). Sets a dimension by its reference")
			.AddServerTest("SetExtDimension_AccountHasNoSuchDimension", "SetExtDimension(). Ignores a dimension the account does not have")
			.AddServerTest("SetExtDimension_EmptyName", "SetExtDimension(). Ignores an empty dimension name")
			.AddServerTest("SetExtDimension_WrongValueType", "SetExtDimension(). Ignores a value of a wrong type")
			.AddServerTest("SetExtDimension_NumberGreaterThanCount", "SetExtDimension(). Ignores a number greater than the dimension count")
			.AddServerTest("SetExtDimension_ByNumberFails", "SetExtDimension(). CURRENT BEHAVIOR: fails when the dimension is passed by number")
		.AddTestSuite("Common module AccountingCoreServer. FillAccountingRecords()")
			.AddServerTest("FillAccountingRecords_CopiesRows", "FillAccountingRecords(). Copies rows and sets dimensions")
			.AddServerTest("FillAccountingRecords_TypeAndValueColumns", "FillAccountingRecords(). Reads dimensions from type and value columns")
		.AddTestSuite("Common module AccountingCoreServer. GetDefaultCashFlowSection()")
			.AddServerTest("GetDefaultCashFlowSection_FromSettings", "GetDefaultCashFlowSection(). Returns the section from the account type settings")
			.AddServerTest("GetDefaultCashFlowSection_NoSettings", "GetDefaultCashFlowSection(). Returns Undefined without settings")
		.AddTestSuite("Common module AccountingCoreServer. IsBankOrCreditCardAccount()")
			.AddServerTest("IsBankOrCreditCardAccount", "IsBankOrCreditCardAccount(). Account type, credit card, result")
				.WithParameters("Bank", False, True)
				.WithParameters("Bank", True, True)
				.WithParameters("OtherCurrentLiability", True, True)
				.WithParameters("OtherCurrentLiability", False, False)
				.WithParameters("Expense", True, False)
		.AddTestSuite("Common module AccountingCoreServer. AccountMustHaveCurrencyAccounting()")
			.AddServerTest("AccountMustHaveCurrencyAccounting", "AccountMustHaveCurrencyAccounting(). Account type, credit card, result")
				.WithParameters("Bank", False, True)
				.WithParameters("AccountsReceivable", False, True)
				.WithParameters("AccountsPayable", False, True)
				.WithParameters("OtherCurrentLiability", True, True)
				.WithParameters("OtherCurrentLiability", False, False)
				.WithParameters("Income", False, False)
		.AddTestSuite("Common module AccountingCoreServer. AddBalancingRecordForUnbalancedTransaction(), multi-currency is off")
			.Before("TurnMultiCurrencyOff").After("RestoreFunctionalOptions")
			.AddServerTest("AddBalancingRecord_Balanced", "AddBalancingRecordForUnbalancedTransaction(). Adds nothing to a balanced set")
			.AddServerTest("AddBalancingRecord_DebitIsGreater", "AddBalancingRecordForUnbalancedTransaction(). Adds a credit record when debit is greater")
			.AddServerTest("AddBalancingRecord_CreditIsGreater", "AddBalancingRecordForUnbalancedTransaction(). Adds a debit record when credit is greater")
			.AddServerTest("AddBalancingRecord_JournalEntry", "AddBalancingRecordForUnbalancedTransaction(). Skips journal entries")
		.AddTestSuite("Common module AccountingCoreServer. AddBalancingRecordForUnbalancedTransaction(), multi-currency is on")
			.Before("TurnMultiCurrencyOn").After("RestoreFunctionalOptions")
			.AddServerTest("AddBalancingRecord_ForeignCurrency", "AddBalancingRecordForUnbalancedTransaction(). Uses the exchange loss account for a foreign currency")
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

#Region SetExtDimension

Procedure SetExtDimension_ByName() Export

	Company = CBK_TestData.NewCatalogItem("Companies", "Test company");
	Record  = NewJournalRecord("Company,Document");

	AccountingCoreServer.SetExtDimension(Record.Account, Record.ExtDimensions, "Company", Company);

	YAxUnit.ExpectThat(Record.ExtDimensions[ChartsOfCharacteristicTypes.Dimensions.Company]).Equal(Company);

EndProcedure

Procedure SetExtDimension_ByRef() Export

	Company = CBK_TestData.NewCatalogItem("Companies", "Test company");
	Record  = NewJournalRecord("Company,Document");

	AccountingCoreServer.SetExtDimension(Record.Account, Record.ExtDimensions, ChartsOfCharacteristicTypes.Dimensions.Company, Company);

	YAxUnit.ExpectThat(Record.ExtDimensions[ChartsOfCharacteristicTypes.Dimensions.Company]).Equal(Company);

EndProcedure

Procedure SetExtDimension_AccountHasNoSuchDimension() Export

	Company = CBK_TestData.NewCatalogItem("Companies", "Test company");
	Record  = NewJournalRecord("Document");

	AccountingCoreServer.SetExtDimension(Record.Account, Record.ExtDimensions, "Company", Company);

	YAxUnit.ExpectThat(Record.ExtDimensions.Count()).Equal(0);

EndProcedure

Procedure SetExtDimension_EmptyName() Export

	Record = NewJournalRecord("Company,Document");

	AccountingCoreServer.SetExtDimension(Record.Account, Record.ExtDimensions, "", Catalogs.Companies.EmptyRef());

	YAxUnit.ExpectThat(Record.ExtDimensions.Count()).Equal(0);

EndProcedure

Procedure SetExtDimension_WrongValueType() Export

	Record = NewJournalRecord("Company,Document");

	AccountingCoreServer.SetExtDimension(Record.Account, Record.ExtDimensions, "Company", Documents.SalesInvoice.EmptyRef());

	YAxUnit.ExpectThat(Record.ExtDimensions.Count()).Equal(0);

EndProcedure

Procedure SetExtDimension_NumberGreaterThanCount() Export

	Record = NewJournalRecord("Company");

	AccountingCoreServer.SetExtDimension(Record.Account, Record.ExtDimensions, 2, Catalogs.Companies.EmptyRef());

	YAxUnit.ExpectThat(Record.ExtDimensions.Count()).Equal(0);

EndProcedure

// The method description allows a number, but ExtDimensionType is never set in that branch.
// When the method is fixed, replace this test with a check that the dimension is set.
Procedure SetExtDimension_ByNumberFails() Export

	Record = NewJournalRecord("Company,Document");
	Failed = False;

	Try
		AccountingCoreServer.SetExtDimension(Record.Account, Record.ExtDimensions, 1, Catalogs.Companies.EmptyRef());
	Except
		Failed = True;
	EndTry;

	YAxUnit.ExpectThat(Failed).IsTrue();

EndProcedure

#EndRegion

#Region FillAccountingRecords

Procedure FillAccountingRecords_CopiesRows() Export

	Company = CBK_TestData.NewCatalogItem("Companies", "Test company");
	Account = CBK_TestData.NewAccount("AccountsReceivable", , "Company,Document");

	Source = New ValueTable;
	Source.Columns.Add("Period");
	Source.Columns.Add("RecordType");
	Source.Columns.Add("Account");
	Source.Columns.Add("AmountRC");
	Source.Columns.Add("ExtDimension_Company");
	Row = Source.Add();
	Row.Period     = '20240115';
	Row.RecordType = AccountingRecordType.Debit;
	Row.Account    = Account;
	Row.AmountRC   = 125.50;
	Row.ExtDimension_Company = Company;

	RecordSet = AccountingRegisters.GeneralJournal.CreateRecordSet();
	AccountingCoreServer.FillAccountingRecords(RecordSet, Source);

	YAxUnit.ExpectThat(RecordSet.Count()).Equal(1);
	YAxUnit.ExpectThat(RecordSet[0].Period).Equal('20240115');
	YAxUnit.ExpectThat(RecordSet[0].Account).Equal(Account);
	YAxUnit.ExpectThat(RecordSet[0].AmountRC).Equal(125.50);
	YAxUnit.ExpectThat(RecordSet[0].ExtDimensions[ChartsOfCharacteristicTypes.Dimensions.Company]).Equal(Company);

EndProcedure

Procedure FillAccountingRecords_TypeAndValueColumns() Export

	Company = CBK_TestData.NewCatalogItem("Companies", "Test company");

	Source = New ValueTable;
	Source.Columns.Add("Account");
	Source.Columns.Add("ExtDimensionType1");
	Source.Columns.Add("ExtDimension1");
	Row = Source.Add();
	Row.Account           = CBK_TestData.NewAccount("AccountsReceivable", , "Company,Document");
	Row.ExtDimensionType1 = ChartsOfCharacteristicTypes.Dimensions.Company;
	Row.ExtDimension1     = Company;

	RecordSet = AccountingRegisters.GeneralJournal.CreateRecordSet();
	AccountingCoreServer.FillAccountingRecords(RecordSet, Source);

	YAxUnit.ExpectThat(RecordSet[0].ExtDimensions[ChartsOfCharacteristicTypes.Dimensions.Company]).Equal(Company);

EndProcedure

#EndRegion

#Region AccountTypes

Procedure GetDefaultCashFlowSection_FromSettings() Export

	CBK_TestData.SetAccountTypeSettings("FixedAsset", New Structure("CashFlowSection", Enums.CashFlowSections.Investing));

	Result = AccountingCoreServer.GetDefaultCashFlowSection(Enums.AccountTypes.FixedAsset);

	YAxUnit.ExpectThat(Result).Equal(Enums.CashFlowSections.Investing);

EndProcedure

Procedure GetDefaultCashFlowSection_NoSettings() Export

	Result = AccountingCoreServer.GetDefaultCashFlowSection(Enums.AccountTypes.EmptyRef());

	YAxUnit.ExpectThat(Result).IsUndefined();

EndProcedure

Procedure IsBankOrCreditCardAccount(AccountTypeName, CreditCard, ExpectedResult) Export

	AccountProperties = New Structure("AccountType, CreditCard", Enums.AccountTypes[AccountTypeName], CreditCard);

	YAxUnit.ExpectThat(AccountingCoreServer.IsBankOrCreditCardAccount(AccountProperties)).Equal(ExpectedResult);

EndProcedure

Procedure AccountMustHaveCurrencyAccounting(AccountTypeName, CreditCard, ExpectedResult) Export

	AccountProperties = New Structure("AccountType, CreditCard", Enums.AccountTypes[AccountTypeName], CreditCard);

	YAxUnit.ExpectThat(AccountingCoreServer.AccountMustHaveCurrencyAccounting(AccountProperties)).Equal(ExpectedResult);

EndProcedure

#EndRegion

#Region AddBalancingRecordForUnbalancedTransaction

Procedure AddBalancingRecord_Balanced() Export

	SetBalancingAccounts();
	RecordSet = NewJournalRecordSet(CBK_TestData.NewDocument("Deposit", '20240115'), 100, 100);

	AccountingCoreServer.AddBalancingRecordForUnbalancedTransaction(RecordSet);

	YAxUnit.ExpectThat(RecordSet.Count()).Equal(2);

EndProcedure

Procedure AddBalancingRecord_DebitIsGreater() Export

	BalancingAccounts = SetBalancingAccounts();
	RecordSet = NewJournalRecordSet(CBK_TestData.NewDocument("Deposit", '20240115'), 100, 99.99);

	AccountingCoreServer.AddBalancingRecordForUnbalancedTransaction(RecordSet);

	YAxUnit.ExpectThat(RecordSet.Count()).Equal(3);
	YAxUnit.ExpectThat(RecordSet[2].RecordType).Equal(AccountingRecordType.Credit);
	YAxUnit.ExpectThat(RecordSet[2].AmountRC).Equal(0.01);
	YAxUnit.ExpectThat(RecordSet[2].Account).Equal(BalancingAccounts.AskCPA);
	YAxUnit.ExpectThat(RecordSet[2].Period).Equal('20240115');

EndProcedure

Procedure AddBalancingRecord_CreditIsGreater() Export

	SetBalancingAccounts();
	RecordSet = NewJournalRecordSet(CBK_TestData.NewDocument("Deposit", '20240115'), 99, 100);

	AccountingCoreServer.AddBalancingRecordForUnbalancedTransaction(RecordSet);

	YAxUnit.ExpectThat(RecordSet.Count()).Equal(3);
	YAxUnit.ExpectThat(RecordSet[2].RecordType).Equal(AccountingRecordType.Debit);
	YAxUnit.ExpectThat(RecordSet[2].AmountRC).Equal(1);

EndProcedure

Procedure AddBalancingRecord_ForeignCurrency() Export

	BalancingAccounts = SetBalancingAccounts();
	CBK_TestData.SetConstant("DefaultCurrency", CBK_TestData.NewCurrency("QTA"));
	ForeignCurrency   = CBK_TestData.NewCurrency("QTB");
	Receipt   = CBK_TestData.NewDocument("CashReceipt", '20240115', New Structure("Currency", ForeignCurrency));
	RecordSet = NewJournalRecordSet(Receipt, 100, 99.99);

	AccountingCoreServer.AddBalancingRecordForUnbalancedTransaction(RecordSet);

	YAxUnit.ExpectThat(RecordSet.Count()).Equal(3);
	YAxUnit.ExpectThat(RecordSet[2].Account).Equal(BalancingAccounts.ExchangeLoss);

EndProcedure

Procedure AddBalancingRecord_JournalEntry() Export

	RecordSet = NewJournalRecordSet(CBK_TestData.NotExistingDocument("GeneralJournalEntry"), 100, 50);

	AccountingCoreServer.AddBalancingRecordForUnbalancedTransaction(RecordSet);

	YAxUnit.ExpectThat(RecordSet.Count()).Equal(2);

EndProcedure

#EndRegion

#EndRegion

#Region Private

Function NewJournalRecord(ExtDimensionNames)

	Record = AccountingRegisters.GeneralJournal.CreateRecordSet().Add();
	Record.Account = CBK_TestData.NewAccount("AccountsReceivable", , ExtDimensionNames);

	Return Record;

EndFunction

Function NewJournalRecordSet(Recorder, DebitAmount, CreditAmount)

	RecordSet = AccountingRegisters.GeneralJournal.CreateRecordSet();
	RecordSet.Filter.Recorder.Set(Recorder);

	Record = RecordSet.AddDebit();
	Record.Period   = '20240115';
	Record.Account  = CBK_TestData.NewAccount("AccountsReceivable");
	Record.AmountRC = DebitAmount;

	Record = RecordSet.AddCredit();
	Record.Period   = '20240115';
	Record.Account  = CBK_TestData.NewAccount("Income");
	Record.AmountRC = CreditAmount;

	Return RecordSet;

EndFunction

Function SetBalancingAccounts()

	Result = New Structure;
	Result.Insert("AskCPA",       CBK_TestData.NewAccount("Expense"));
	Result.Insert("ExchangeLoss", CBK_TestData.NewAccount("OtherExpense"));

	CBK_TestData.SetConstant("AskCPAAccount", Result.AskCPA);
	CBK_TestData.SetConstant("ExchangeLoss",  Result.ExchangeLoss);

	Return Result;

EndFunction

#EndRegion
