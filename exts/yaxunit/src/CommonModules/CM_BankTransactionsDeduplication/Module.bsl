// Tests of CommonModule.BankTransactionsDeduplication

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests
		.Tag("Banking")
		.AddTestSuite("Common module BankTransactionsDeduplication. MatchTransaction()")
			.AddServerTest("MatchTransaction", "MatchTransaction(). Copies the existing transaction and links both rows")
	;

EndProcedure

Procedure MatchTransaction() Export

	Existing = New Structure;
	Existing.Insert("ExistingID",           "E1");
	Existing.Insert("ExistingAmount",       100);
	Existing.Insert("ExistingDescription",  "Coffee");
	Existing.Insert("ExistingCheckNumber",  "15");
	Existing.Insert("ExistingMerchantName", "Shop");
	Existing.Insert("ExistingPostDate",     '20240115');
	Existing.Insert("ExistingCurrency",     "USD");
	Expected = New FixedStructure(Existing);

	Match = New Structure("NewID, Exclude, Reviewed", "N1", False, False);
	For Each Property In Expected Do
		Match.Insert(Property.Key, Undefined);
	EndDo;
	Existing.Insert("NewID", "");
	Existing.Insert("Match", False);

	BankTransactionsDeduplication.MatchTransaction(Match, Existing);

	For Each Property In Expected Do
		YAxUnit.ExpectThat(Match[Property.Key], Property.Key).Equal(Property.Value);
	EndDo;
	YAxUnit.ExpectThat(Match.Exclude).IsTrue();
	YAxUnit.ExpectThat(Match.Reviewed).IsTrue();
	YAxUnit.ExpectThat(Existing.NewID).Equal("N1");
	YAxUnit.ExpectThat(Existing.Match).IsTrue();

EndProcedure

#EndRegion
