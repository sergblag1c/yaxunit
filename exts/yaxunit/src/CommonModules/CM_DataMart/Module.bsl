// Tests of CommonModule.DataMart

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests.InTransaction()
		.Tag("API, webhooks and data mart")
		.AddTestSuite("Common module DataMart. References")
			.AddServerTest("EmptyReferences", "RefUUID(), RefCode(), RefPresentation() and RefAccountType(). Empty values, use Undefined")
				.WithParameters(True)
				.WithParameters(False)
			.AddServerTest("References", "RefUUID(), RefCode() and RefAccountType(). Return data of the account and keep it in the cache")
		.AddTestSuite("Common module DataMart. Records")
			.AddServerTest("RecordTurnovers", "RecordTurnovers(). Account type, record type, debit, credit, turnover")
				.WithParameters("Bank", "Receipt", 100, 0, 100)
				.WithParameters("Bank", "Expense", 0, 100, -100)
				.WithParameters("Income", "Receipt", 100, 0, -100)
				.WithParameters("Income", "Expense", 0, 100, 100)
			.AddServerTest("RecordTurnovers_AccumulatedDepreciation", "RecordTurnovers(). CURRENT BEHAVIOR: zero turnover for accumulated depreciation")
			.AddServerTest("RecordTurnovers_CashBasis", "RecordTurnovers(). Uses the cash basis amount")
			.AddServerTest("RecordSplit", "RecordSplit(). Second amount, record type, line, index of the other account")
				.WithParameters(100, "Expense", 1, 1)
				.WithParameters(100, "Expense", 2, 0)
				.WithParameters(60, "Expense", 1, Undefined)
				.WithParameters(100, "Receipt", 1, Undefined)
				.WithParameters(100, "Expense", 3, Undefined)
		.AddTestSuite("Common module DataMart. NodeContainsTargets()")
			.AddServerTest("NodeContainsTargets", "NodeContainsTargets(). Target, result")
				.WithParameters("A", True)
				.WithParameters("B", False)
	;

EndProcedure

#Region References

Procedure EmptyReferences(UseUndefined) Export

	Ref   = ?(UseUndefined, Undefined, ChartsOfAccounts.ChartOfAccounts.EmptyRef());
	Cache = New Map;

	YAxUnit.ExpectThat(String(DataMart.RefUUID(Ref, Cache))).Equal("00000000-0000-0000-0000-000000000000");
	YAxUnit.ExpectThat(DataMart.RefCode(Ref, Cache)).Equal("");
	YAxUnit.ExpectThat(DataMart.RefPresentation(Ref, Cache)).Equal("");
	YAxUnit.ExpectThat(DataMart.RefAccountType(Ref, Cache)).Equal(Enums.AccountTypes.EmptyRef());

EndProcedure

Procedure References() Export

	Account = CBK_TestData.NewAccount("Bank");
	Cache   = New Map;

	YAxUnit.ExpectThat(DataMart.RefUUID(Account, Cache)).Equal(Account.UUID());
	YAxUnit.ExpectThat(DataMart.RefCode(Account, Cache)).Equal(Account.Code);
	YAxUnit.ExpectThat(DataMart.RefAccountType(Account, Cache)).Equal(Enums.AccountTypes.Bank);
	YAxUnit.ExpectThat(Cache[Account]).Equal(Account.UUID());
	YAxUnit.ExpectThat(Cache["RefCode"][Account]).Equal(Account.Code);

EndProcedure

#EndRegion

#Region Records

Procedure RecordTurnovers(AccountTypeName, RecordTypeName, ExpectedDr, ExpectedCr, ExpectedTurnover) Export

	Record = NewRecord(CBK_TestData.NewAccount(AccountTypeName), RecordTypeName, 100);

	Result = DataMart.RecordTurnovers(Record, New Map);

	YAxUnit.ExpectThat(Result)
		.Property("DrTurnover").Equal(ExpectedDr)
		.Property("CrTurnover").Equal(ExpectedCr)
		.Property("Turnover").Equal(ExpectedTurnover);

EndProcedure

// AccumulatedDepreciation is neither in the list of debit types nor in the list of credit types.
Procedure RecordTurnovers_AccumulatedDepreciation() Export

	Record = NewRecord(CBK_TestData.NewAccount("AccumulatedDepreciation"), "Expense", 100);

	Result = DataMart.RecordTurnovers(Record, New Map);

	YAxUnit.ExpectThat(Result).Property("CrTurnover").Equal(100).Property("Turnover").Equal(0);

EndProcedure

Procedure RecordTurnovers_CashBasis() Export

	Result = DataMart.RecordTurnovers(NewRecord(CBK_TestData.NewAccount("Bank"), "Receipt", 100), New Map, True);

	YAxUnit.ExpectThat(Result.DrTurnover).Equal(40);

EndProcedure

Procedure RecordSplit(SecondAmount, SecondTypeName, LineNumber, ExpectedIndex) Export

	Records = New Array;
	Records.Add(NewRecord(CBK_TestData.NewAccount("Bank"), "Receipt", 100));
	Records.Add(NewRecord(CBK_TestData.NewAccount("Income"), SecondTypeName, SecondAmount));

	Result = DataMart.RecordSplit(Records, LineNumber, New Map);

	ExpectedSplit = "-Split-";
	If ExpectedIndex <> Undefined Then
		ExpectedSplit = Records[ExpectedIndex].Account.Code;
	EndIf;
	YAxUnit.ExpectThat(Result).Equal(ExpectedSplit);

EndProcedure

#EndRegion

#Region NodeContainsTargets

Procedure NodeContainsTargets(ObjectID, ExpectedResult) Export

	Node = New Structure("Targets", New Array);
	Node.Targets.Add(New Structure("MetadataObjectID", ObjectID));
	Targets = New Map;
	Targets.Insert("A", True);

	YAxUnit.ExpectThat(DataMart.NodeContainsTargets(Node, Targets)).Equal(ExpectedResult);

EndProcedure

#EndRegion

#EndRegion

#Region Private

Function NewRecord(Account, RecordTypeName, Amount)

	Return New Structure("Account, RecordType, AmountRC, AmountCashBasisRC",
		Account, AccumulationRecordType[RecordTypeName], Amount, 40);

EndFunction

#EndRegion
