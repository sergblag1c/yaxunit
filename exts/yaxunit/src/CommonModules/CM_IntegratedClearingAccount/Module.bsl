// Tests of CommonModule.IntegratedClearingAccount

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests.InTransaction()
		.Tag("Accounting core")
		.AddTestSuite("Common module IntegratedClearingAccount. Accounts")
			.AddServerTest("GetUndepositedFunds_Existing", "GetUndepositedFunds(). Returns the existing account")
			.AddServerTest("GetClearingAccount_Existing", "GetClearingAccount(). Returns the existing account: type, description")
				.WithParameters("PayPal", "PayPal Clearing Account")
				.WithParameters("Stripe", "Stripe Clearing Account")
			.AddServerTest("GetDefaultPaypalClearingAccount", "GetDefaultPaypalClearingAccount(). Returns the account of the PayPal method")
		.AddTestSuite("Common module IntegratedClearingAccount. CheckPaymentMethod()")
			.AddServerTest("CheckPaymentMethod_Integrated", "CheckPaymentMethod(). Returns the existing integrated method")
			.AddServerTest("CheckPaymentMethod_NotIntegrated", "CheckPaymentMethod(). CURRENT BEHAVIOR: converts the existing method but returns Undefined")
			.AddServerTest("CheckPaymentMethod_New", "CheckPaymentMethod(). Creates a missing method")
			.AddServerTest("CheckPaymentMethod_Undefined", "CheckPaymentMethod(). Returns Undefined for Undefined")
	;

EndProcedure

#Region Accounts

Procedure GetUndepositedFunds_Existing() Export

	RenameExistingObjects();
	Account = NewUndepositedFunds();

	YAxUnit.ExpectThat(IntegratedClearingAccount.GetUndepositedFunds()).Equal(Account);

EndProcedure

Procedure GetClearingAccount_Existing(Type, Description) Export

	RenameExistingObjects();
	Account = NewClearingAccount(Description);

	YAxUnit.ExpectThat(IntegratedClearingAccount.GetClearingAccount(Type)).Equal(Account);

EndProcedure

Procedure GetDefaultPaypalClearingAccount() Export

	RenameExistingObjects();
	Account = CBK_TestData.NewAccount("OtherCurrentAsset");
	NewPaymentMethod("PayPal", True, Account);

	YAxUnit.ExpectThat(IntegratedClearingAccount.GetDefaultPaypalClearingAccount()).Equal(Account);

EndProcedure

#EndRegion

#Region CheckPaymentMethod

Procedure CheckPaymentMethod_Integrated() Export

	RenameExistingObjects();
	PaymentMethod = NewPaymentMethod("Stripe", True);

	YAxUnit.ExpectThat(IntegratedClearingAccount.CheckPaymentMethod("Stripe")).Equal(PaymentMethod);

EndProcedure

// The branch that converts an existing method has no Return statement,
// so the caller gets Undefined instead of the payment method.
Procedure CheckPaymentMethod_NotIntegrated() Export

	RenameExistingObjects();
	ClearingAccount = NewClearingAccount("Stripe Clearing Account");
	PaymentMethod   = NewPaymentMethod("Stripe", False);
	AllowWritingObjects();

	Result = IntegratedClearingAccount.CheckPaymentMethod("Stripe");

	YAxUnit.ExpectThat(PaymentMethod.Integrated).IsTrue();
	YAxUnit.ExpectThat(PaymentMethod.ClearingAccount).Equal(ClearingAccount);
	YAxUnit.ExpectThat(Result).IsUndefined();

EndProcedure

Procedure CheckPaymentMethod_New() Export

	RenameExistingObjects();
	ClearingAccount = NewClearingAccount("Stripe Clearing Account");
	AllowWritingObjects();

	Result = IntegratedClearingAccount.CheckPaymentMethod("Stripe");

	YAxUnit.ExpectThat(Result.Description).Equal("Stripe");
	YAxUnit.ExpectThat(Result.Integrated).IsTrue();
	YAxUnit.ExpectThat(Result.ClearingAccount).Equal(ClearingAccount);

EndProcedure

Procedure CheckPaymentMethod_Undefined() Export

	YAxUnit.ExpectThat(IntegratedClearingAccount.CheckPaymentMethod(Undefined)).IsUndefined();

EndProcedure

#EndRegion

#EndRegion

#Region Private

// The tested functions search by description. Objects of the database are renamed
// inside the test transaction so that only objects of the test are found.
Procedure RenameExistingObjects()

	Query = New Query(
	"SELECT Ref FROM Catalog.PaymentMethods WHERE Description IN (&MethodNames)
	|UNION ALL
	|SELECT Ref FROM ChartOfAccounts.ChartOfAccounts WHERE Description IN (&AccountNames)");
	Query.SetParameter("MethodNames",  StrSplit("PayPal,Stripe", ","));
	Query.SetParameter("AccountNames", StrSplit("Undeposited Funds,PayPal Clearing Account,Stripe Clearing Account", ","));

	For Each Row In Query.Execute().Unload() Do
		Object = Row.Ref.GetObject();
		Object.Description = "Renamed " + Object.Description;
		Object.DataExchange.Load = True;
		Object.Write();
	EndDo;

EndProcedure

// The tested function writes a catalog item with all checks, and one of them
// cancels writing when the trial period has expired and there is no subscription.
Procedure AllowWritingObjects()

	CBK_TestData.SetConstant("SubStatus", "active");

EndProcedure

Function NewUndepositedFunds()

	Return CBK_TestData.NewAccount("OtherCurrentAsset", New Structure("Description", "Undeposited Funds"));

EndFunction

Function NewClearingAccount(Description)

	Return CBK_TestData.NewAccount("OtherCurrentAsset",
		New Structure("Description, Parent", Description, NewUndepositedFunds()));

EndFunction

Function NewPaymentMethod(Description, Integrated, ClearingAccount = Undefined)

	Return CBK_TestData.NewCatalogItem("PaymentMethods", Description,
		New Structure("Integrated, ClearingAccount", Integrated, ClearingAccount));

EndFunction

#EndRegion
