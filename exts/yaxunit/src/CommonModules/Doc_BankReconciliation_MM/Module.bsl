// Tests of the manager module of Document.BankReconciliation

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests.InTransaction()
		.Tag("Banking")
		.AddTestSuite("Document BankReconciliation. IdentifyTypeOfBankAccount()")
			.AddServerTest("IdentifyTypeOfBankAccount", "IdentifyTypeOfBankAccount(). Follows the credit card flag of the account")
				.WithParameters(True)
				.WithParameters(False)
			.AddServerTest("IdentifyTypeOfBankAccount_Empty", "IdentifyTypeOfBankAccount(). False for an empty account")
	;

EndProcedure

Procedure IdentifyTypeOfBankAccount(IsCreditCard) Export

	Account    = CBK_TestData.NewAccount("OtherCurrentLiability", New Structure("CreditCard", IsCreditCard));
	CreditCard = Not IsCreditCard;

	Documents.BankReconciliation.IdentifyTypeOfBankAccount(Account, CreditCard);

	YAxUnit.ExpectThat(CreditCard).Equal(IsCreditCard);

EndProcedure

Procedure IdentifyTypeOfBankAccount_Empty() Export

	CreditCard = True;

	Documents.BankReconciliation.IdentifyTypeOfBankAccount(ChartsOfAccounts.ChartOfAccounts.EmptyRef(), CreditCard);

	YAxUnit.ExpectThat(CreditCard).IsFalse();

EndProcedure

#EndRegion
