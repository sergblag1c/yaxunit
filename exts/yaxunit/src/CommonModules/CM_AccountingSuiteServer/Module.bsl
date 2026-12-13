// Tests of CommonModule.AccountingSuiteServer

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests.InTransaction()
		.Tag("Common utilities")
		.AddTestSuite("Common module AccountingSuiteServer. Checks of documents")
			.AddServerTest("CheckAPARAccount", "CheckAPARAccount(). Account type, kind of document, cancel")
				.WithParameters("AccountsPayable", "AP", False)
				.WithParameters("AccountsReceivable", "AP", True)
				.WithParameters("AccountsReceivable", "AR", False)
				.WithParameters("Bank", "AR", True)
			.AddServerTest("CheckLineItemsAndAccountsCount", "CheckLineItemsAndAccountsCount(). The document has an expense, cancel")
				.WithParameters(False, True)
				.WithParameters(True, False)
			.AddServerTest("DeleteFieldFromCheckedAttributes", "DeleteFieldFromCheckedAttributes(). Deletes a field, ignores a missing one")
	;

EndProcedure

Procedure CheckAPARAccount(AccountTypeName, APorAR, ExpectedCancel) Export

	Data = New Structure("Ref, Account", Documents.Deposit.EmptyRef(), CBK_TestData.NewAccount(AccountTypeName));
	Cancel = False;

	AccountingSuiteServer.CheckAPARAccount(Data, Cancel, "Account", APorAR);

	YAxUnit.ExpectThat(Cancel).Equal(ExpectedCancel);

EndProcedure

Procedure CheckLineItemsAndAccountsCount(AddExpense, ExpectedCancel) Export

	Document = Documents.PurchaseInvoice.CreateDocument();
	If AddExpense Then
		Document.Accounts.Add();
	EndIf;
	Cancel = False;

	AccountingSuiteServer.CheckLineItemsAndAccountsCount(Document, Cancel);

	YAxUnit.ExpectThat(Cancel).Equal(ExpectedCancel);

EndProcedure

Procedure DeleteFieldFromCheckedAttributes() Export

	Names = StrSplit("A,B", ",");

	AccountingSuiteServer.DeleteFieldFromCheckedAttributes(Names, "A");
	AccountingSuiteServer.DeleteFieldFromCheckedAttributes(Names, "Z");

	YAxUnit.ExpectThat(StrConcat(Names, ",")).Equal("B");

EndProcedure

#EndRegion
