// Tests of CommonModule.AccountGroupsServerCall

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests.InTransaction()
		.Tag("Accounting core")
		.AddTestSuite("Common module AccountGroupsServerCall. CheckAccountGroupCorrespondsToParent()")
			.AddServerTest("CheckAccountGroupCorrespondsToParent_NoParent", "CheckAccountGroupCorrespondsToParent(). No question without a parent")
			.AddServerTest("CheckAccountGroupCorrespondsToParent_SameGroup", "CheckAccountGroupCorrespondsToParent(). No question when the groups are the same")
			.AddServerTest("CheckAccountGroupCorrespondsToParent_ParentIsGroup", "CheckAccountGroupCorrespondsToParent(). No question when the parent is the group")
			.AddServerTest("CheckAccountGroupCorrespondsToParent_DifferentGroups", "CheckAccountGroupCorrespondsToParent(). Asks: account group, parent group")
				.WithParameters(True, True)
				.WithParameters(True, False)
				.WithParameters(False, True)
			.AddServerTest("CheckAccountGroupCorrespondsToParent_Object", "CheckAccountGroupCorrespondsToParent(). Accepts an account object")
		.AddTestSuite("Common module AccountGroupsServerCall. GetSubordinateAccountsQty()")
			.AddServerTest("GetSubordinateAccountsQty", "GetSubordinateAccountsQty(). Counts accounts of all levels")
			.AddServerTest("GetSubordinateAccountsQty_EmptyRef", "GetSubordinateAccountsQty(). Returns 0 for an empty reference")
	;

EndProcedure

#Region CheckAccountGroupCorrespondsToParent

Procedure CheckAccountGroupCorrespondsToParent_NoParent() Export

	Result = AccountGroupsServerCall.CheckAccountGroupCorrespondsToParent(
		CBK_TestData.NewAccount("Bank"), NewGroup(), ChartsOfAccounts.ChartOfAccounts.EmptyRef());

	YAxUnit.ExpectThat(Result.ShowQueryBox).IsFalse();

EndProcedure

Procedure CheckAccountGroupCorrespondsToParent_SameGroup() Export

	Group  = NewGroup();
	Parent = CBK_TestData.NewAccount("Bank", New Structure("AccountGroup", Group));

	Result = AccountGroupsServerCall.CheckAccountGroupCorrespondsToParent(CBK_TestData.NewAccount("Bank"), Group, Parent);

	YAxUnit.ExpectThat(Result.ShowQueryBox).IsFalse();
	YAxUnit.ExpectThat(Result.ParentAccountGroup).Equal(Group);

EndProcedure

Procedure CheckAccountGroupCorrespondsToParent_ParentIsGroup() Export

	Group = NewGroup();

	Result = AccountGroupsServerCall.CheckAccountGroupCorrespondsToParent(CBK_TestData.NewAccount("Bank"), Group, Group);

	YAxUnit.ExpectThat(Result.ShowQueryBox).IsFalse();

EndProcedure

Procedure CheckAccountGroupCorrespondsToParent_DifferentGroups(AccountHasGroup, ParentHasGroup) Export

	EmptyRef    = ChartsOfAccounts.ChartOfAccounts.EmptyRef();
	Group       = ?(AccountHasGroup, NewGroup(), EmptyRef);
	ParentGroup = ?(ParentHasGroup,  NewGroup(), EmptyRef);
	Parent      = CBK_TestData.NewAccount("Bank", New Structure("AccountGroup", ParentGroup));

	Result = AccountGroupsServerCall.CheckAccountGroupCorrespondsToParent(CBK_TestData.NewAccount("Bank"), Group, Parent);

	ExpectQuestion(Result);
	YAxUnit.ExpectThat(Result.ParentAccountGroup).Equal(ParentGroup);

EndProcedure

Procedure CheckAccountGroupCorrespondsToParent_Object() Export

	Parent  = CBK_TestData.NewAccount("Bank", New Structure("AccountGroup", NewGroup()));
	Account = CBK_TestData.NewAccount("Bank").GetObject();

	Result = AccountGroupsServerCall.CheckAccountGroupCorrespondsToParent(Account, NewGroup(), Parent);

	ExpectQuestion(Result);
	YAxUnit.ExpectThat(Result.QueryButtons[1].Presentation).Contains(TrimAll(Account.Code) + " " + Account.Description);

EndProcedure

#EndRegion

#Region GetSubordinateAccountsQty

Procedure GetSubordinateAccountsQty() Export

	Account    = CBK_TestData.NewAccount("Bank");
	Child      = CBK_TestData.NewAccount("Bank", New Structure("Parent", Account));
	Grandchild = CBK_TestData.NewAccount("Bank", New Structure("Parent", Child));

	YAxUnit.ExpectThat(AccountGroupsServerCall.GetSubordinateAccountsQty(Account)).Equal(2);
	YAxUnit.ExpectThat(AccountGroupsServerCall.GetSubordinateAccountsQty(Grandchild)).Equal(0);

EndProcedure

Procedure GetSubordinateAccountsQty_EmptyRef() Export

	Result = AccountGroupsServerCall.GetSubordinateAccountsQty(ChartsOfAccounts.ChartOfAccounts.EmptyRef());

	YAxUnit.ExpectThat(Result).Equal(0);

EndProcedure

#EndRegion

#EndRegion

#Region Private

Function NewGroup()

	Return CBK_TestData.NewAccount("Bank", New Structure("MainGroup", True));

EndFunction

Procedure ExpectQuestion(Result)

	YAxUnit.ExpectThat(Result.ShowQueryBox).IsTrue();
	YAxUnit.ExpectThat(String(Result.MessageText)).Filled();
	YAxUnit.ExpectThat(Result.QueryButtons.Count()).Equal(2);
	YAxUnit.ExpectThat(Result.QueryButtons[0].Value).Equal("ChangeParent");
	YAxUnit.ExpectThat(Result.QueryButtons[1].Value).Equal("ChangeAccountGroup");

EndProcedure

#EndRegion
