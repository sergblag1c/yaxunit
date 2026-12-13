// Tests of posting of Document.BankReconciliation

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests.InTransaction()
		.Tag("Banking")
		.AddTestSuite("Document BankReconciliation posting. All tests")
			.Before("TurnOptionsOff").After("RestoreFunctionalOptions")
			.AddServerTest("ClearedTransactions", "Posting. Writes off cleared transactions and posts the bank charge and the interest")
			.AddServerTest("Reposting", "Posting again. Records are the same")
			.AddServerTest("Unposting", "Clearing the posting. Refuses")
			.AddServerTest("ReconciledDocumentIsLocked", "Changing a reconciled bank transfer. Refuses")
	;

EndProcedure

#Region SuiteHandlers

Procedure TurnOptionsOff() Export

	CBK_TestPosting.SetFunctionalOptions();

EndProcedure

Procedure RestoreFunctionalOptions() Export

	CBK_TestData.RestoreFunctionalOptionConstants();

EndProcedure

#EndRegion

#Region AllTests

Procedure ClearedTransactions() Export

	Data = CBK_TestPosting.NewAccountingData();

	Reconciliation = NewReconciliation(Data);

	YAxUnit.ExpectThat(CBK_TestPosting.Transactions(Reconciliation, Data)).Equal("Dr Expense 10; Dr SecondBank 2; Cr OtherIncome 2; Cr SecondBank 10");
	CBK_TestPosting.CheckAnalyticsMatchJournal(Reconciliation, Data);
	YAxUnit.ExpectThat(CBK_TestPosting.Records(Reconciliation, "BankReconciliation", "RecordType, Document, Account", "Amount", Data))
		.Equal("Expense Transfer SecondBank 100");

EndProcedure

Procedure Reposting() Export

	Data = CBK_TestPosting.NewAccountingData();

	CBK_TestPosting.CheckReposting(NewReconciliation(Data), Data);

EndProcedure

Procedure Unposting() Export

	Data = CBK_TestPosting.NewAccountingData();

	CBK_TestPosting.CheckUnpostingIsRefused(NewReconciliation(Data), "Clearing posting is not available");

EndProcedure

Procedure ReconciledDocumentIsLocked() Export

	Data = CBK_TestPosting.NewAccountingData();

	NewReconciliation(Data);

	Transfer = Data.Transfer.GetObject();
	Transfer.Amount   = 150;
	Transfer.AmountTo = 150;

	CBK_TestPosting.CheckPostingIsRefused(Transfer, "has been reconciled");

EndProcedure

#EndRegion

#EndRegion

#Region Private

Function NewReconciliation(Data)

	Transfer = CBK_TestPosting.NewDocumentObject("BankTransfer", '20240110', Data,
		New Structure("AccountFrom, AccountTo, Amount, AmountTo", Data.Bank, Data.SecondBank, 100, 100));
	CBK_TestPosting.Post(Transfer);
	Data.Insert("Transfer", Transfer.Ref);

	Attributes = New Structure;
	Attributes.Insert("BankAccount",           Data.SecondBank);
	Attributes.Insert("EndingBalance",         92);
	Attributes.Insert("ServiceCharge",         10);
	Attributes.Insert("ServiceChargeDate",     '20240131');
	Attributes.Insert("ServiceChargeAccount",  Data.Expense);
	Attributes.Insert("InterestEarned",        2);
	Attributes.Insert("InterestEarnedDate",    '20240131');
	Attributes.Insert("InterestEarnedAccount", Data.OtherIncome);
	Reconciliation = CBK_TestPosting.NewDocumentObject("BankReconciliation", '20240131', Data, Attributes);

	Line = Reconciliation.LineItems.Add();
	Line.Transaction       = Transfer.Ref;
	Line.TransactionAmount = 100;
	Line.Cleared           = True;

	CBK_TestPosting.Post(Reconciliation);

	Return Reconciliation.Ref;

EndFunction

#EndRegion
