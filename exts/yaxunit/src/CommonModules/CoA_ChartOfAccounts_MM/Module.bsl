// Tests of the manager module of ChartOfAccounts.ChartOfAccounts
//
// Not tested here: balances of accounts (they need register data of posted documents)
// and background jobs.

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests.InTransaction()
		.Tag("Accounting core")
		.AddTestSuite("Chart of accounts ChartOfAccounts. GetListOfAccounts()")
			.AddServerTest("GetListOfAccounts_ByName", "GetListOfAccounts(). Accepts a name of the account type")
			.AddServerTest("GetListOfAccounts_ByArray", "GetListOfAccounts(). Accepts an array of account types")
			.AddServerTest("GetListOfAccounts_InArchive", "GetListOfAccounts(). Skips inactive accounts")
		.AddTestSuite("Chart of accounts ChartOfAccounts. Hierarchy")
			.AddServerTest("AccountHasChildAccounts", "AccountHasChildAccounts(). Returns True only for a parent")
			.AddServerTest("GetTopParent", "GetTopParent(). Returns the account of the first level")
			.AddServerTest("GetTopParent_MainGroup", "GetTopParent(). Stops below an account group")
		.AddTestSuite("Chart of accounts ChartOfAccounts. GetIgnoredAttributesForDeduplicationTool()")
			.AddServerTest("GetIgnoredAttributesForDeduplicationTool", "GetIgnoredAttributesForDeduplicationTool(). Returns existing attributes")
	;

EndProcedure

#Region GetListOfAccounts

Procedure GetListOfAccounts_ByName() Export

	Bank    = CBK_TestData.NewAccount("Bank");
	Expense = CBK_TestData.NewAccount("Expense");

	Result = ChartsOfAccounts.ChartOfAccounts.GetListOfAccounts("Bank");

	ExpectInArray(Result, Bank, True);
	ExpectInArray(Result, Expense, False);

EndProcedure

Procedure GetListOfAccounts_ByArray() Export

	Bank         = CBK_TestData.NewAccount("Bank");
	Expense      = CBK_TestData.NewAccount("Expense");
	Income       = CBK_TestData.NewAccount("Income");
	AccountTypes = New Array;
	AccountTypes.Add(Enums.AccountTypes.Bank);
	AccountTypes.Add(Enums.AccountTypes.Expense);

	Result = ChartsOfAccounts.ChartOfAccounts.GetListOfAccounts(AccountTypes);

	ExpectInArray(Result, Bank, True);
	ExpectInArray(Result, Expense, True);
	ExpectInArray(Result, Income, False);

EndProcedure

Procedure GetListOfAccounts_InArchive() Export

	Account = CBK_TestData.NewAccount("Bank", New Structure("InArchive", True));

	ExpectInArray(ChartsOfAccounts.ChartOfAccounts.GetListOfAccounts("Bank"), Account, False);

EndProcedure

#EndRegion

#Region Hierarchy

Procedure AccountHasChildAccounts() Export

	Parent = CBK_TestData.NewAccount("Bank");
	Child  = CBK_TestData.NewAccount("Bank", New Structure("Parent", Parent));

	YAxUnit.ExpectThat(ChartsOfAccounts.ChartOfAccounts.AccountHasChildAccounts(Parent)).IsTrue();
	YAxUnit.ExpectThat(ChartsOfAccounts.ChartOfAccounts.AccountHasChildAccounts(Child)).IsFalse();

EndProcedure

Procedure GetTopParent() Export

	Top    = CBK_TestData.NewAccount("Bank");
	Middle = CBK_TestData.NewAccount("Bank", New Structure("Parent", Top));
	Bottom = CBK_TestData.NewAccount("Bank", New Structure("Parent", Middle));

	YAxUnit.ExpectThat(ChartsOfAccounts.ChartOfAccounts.GetTopParent(Bottom)).Equal(Top);
	YAxUnit.ExpectThat(ChartsOfAccounts.ChartOfAccounts.GetTopParent(Top)).Equal(Top);

EndProcedure

Procedure GetTopParent_MainGroup() Export

	Group   = CBK_TestData.NewAccount("Bank", New Structure("MainGroup", True));
	Account = CBK_TestData.NewAccount("Bank", New Structure("Parent", Group));
	Child   = CBK_TestData.NewAccount("Bank", New Structure("Parent", Account));

	YAxUnit.ExpectThat(ChartsOfAccounts.ChartOfAccounts.GetTopParent(Child)).Equal(Account);

EndProcedure

#EndRegion

Procedure GetIgnoredAttributesForDeduplicationTool() Export

	Result = ChartsOfAccounts.ChartOfAccounts.GetIgnoredAttributesForDeduplicationTool();

	YAxUnit.ExpectThat(Result.Count()).Equal(2);
	For Each Attribute In Result Do
		YAxUnit.ExpectThat(Metadata.ChartsOfAccounts.ChartOfAccounts.Attributes.Find(Attribute.Key), Attribute.Key).IsNotUndefined();
	EndDo;

EndProcedure

#EndRegion

#Region Private

Procedure ExpectInArray(Array, Value, IsExpected)

	YAxUnit.ExpectThat(Array.Find(Value) <> Undefined, String(Value)).Equal(IsExpected);

EndProcedure

#EndRegion
