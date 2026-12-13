// Tests of CommonModule.DisableEnableObjects

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests
		.Tag("Administration and access")
		.AddTestSuite("Common module DisableEnableObjects. AccountTypeCanBeDisabled()")
			.AddServerTest("AccountTypeCanBeDisabled", "AccountTypeCanBeDisabled(). Type, result")
				.WithParameters("Inventory", False)
				.WithParameters("Bank", True)
	;

EndProcedure

Procedure AccountTypeCanBeDisabled(TypeName, ExpectedResult) Export

	Account = New Structure("AccountType", Enums.AccountTypes[TypeName]);

	YAxUnit.ExpectThat(DisableEnableObjects.AccountTypeCanBeDisabled(Account)).Equal(ExpectedResult);

EndProcedure

#EndRegion
