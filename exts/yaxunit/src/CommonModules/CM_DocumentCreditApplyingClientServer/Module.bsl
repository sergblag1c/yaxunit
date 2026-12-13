// Tests of CommonModule.DocumentCreditApplyingClientServer

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests
		.Tag("Sales")
		.AddTestSuite("Common module DocumentCreditApplyingClientServer. All methods")
			.AddServerTest("RecalculateAddedColumnsInRow", "RecalculateAddedColumnsInRow(). Applied amount, update the mark, balance due, mark")
				.WithParameters(30, True, 70, True)
				.WithParameters(0, True, 100, False)
				.WithParameters(30, False, 70, False)
			.AddServerTest("TablesHeaders", "TablesHeaders() and isApplyCustomerCreditsMode(). Operation, customer mode, titles")
				.WithParameters("ApplyCustomerCredits", True, "Sales documents", "Customer credits")
				.WithParameters("ApplyVendorCredits", False, "Purchase documents", "Vendor credits")
			.AddServerTest("LeftTablesNames", "LeftTablesNames(). Four table names")
	;

EndProcedure

Procedure RecalculateAddedColumnsInRow(AppliedAmount, SetCheck, ExpectedBalance, ExpectedCheck) Export

	Row = New Structure("Balance, AppliedAmount, BalanceDue, Check", 100, AppliedAmount, 0, False);

	DocumentCreditApplyingClientServer.RecalculateAddedColumnsInRow(Row, SetCheck);

	YAxUnit.ExpectThat(Row.BalanceDue).Equal(ExpectedBalance);
	YAxUnit.ExpectThat(Row.Check).Equal(ExpectedCheck);

EndProcedure

Procedure TablesHeaders(OperationTypeName, IsCustomer, LeftTitle, RightTitle) Export

	OperationType = Enums.CreditApplyingOperationTypes[OperationTypeName];

	Result = DocumentCreditApplyingClientServer.TablesHeaders(OperationType);

	YAxUnit.ExpectThat(DocumentCreditApplyingClientServer.isApplyCustomerCreditsMode(OperationType)).Equal(IsCustomer);
	YAxUnit.ExpectThat(Result.LeftTableTitle).Equal(LeftTitle);
	YAxUnit.ExpectThat(Result.RightTableTitle).Equal(RightTitle);

EndProcedure

Procedure LeftTablesNames() Export

	Result = DocumentCreditApplyingClientServer.LeftTablesNames();

	YAxUnit.ExpectThat(StrConcat(Result, ",")).Equal("SalesDocuments,PurchaseDocuments,OtherAccountsReceivable,OtherAccountsPayable");

EndProcedure

#EndRegion
