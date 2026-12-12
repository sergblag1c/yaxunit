// Tests of the manager module of Document.GeneralJournalEntry

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests.InTransaction()
		.Tag("Accounting core")
		.AddTestSuite("Document GeneralJournalEntry. CheckNumberUniqness()")
			.AddServerTest("CheckNumberUniqness_EmptyNumber", "CheckNumberUniqness(). Returns True for an empty number")
			.AddServerTest("CheckNumberUniqness_Unique", "CheckNumberUniqness(). Returns True for a unique number")
			.AddServerTest("CheckNumberUniqness_SameRef", "CheckNumberUniqness(). Does not compare the document with itself")
		.AddTestSuite("Document GeneralJournalEntry. CheckCurrencyUsedAccountType()")
			.AddServerTest("CheckCurrencyUsedAccountType_NoCurrencyAccounting", "CheckCurrencyUsedAccountType(). Returns True for an account without currency accounting")
			.AddServerTest("CheckCurrencyUsedAccountType_SameCurrency", "CheckCurrencyUsedAccountType(). Returns True for the currency of the account")
			.AddServerTest("CheckCurrencyUsedAccountType_OtherCurrency", "CheckCurrencyUsedAccountType(). Returns False for another currency")
		.AddTestSuite("Document GeneralJournalEntry. CheckCurrencyUsedAccountType(), multi-currency is on")
			.Before("TurnMultiCurrencyOn").After("RestoreFunctionalOptions")
			.AddServerTest("CheckCurrencyUsedAccountType_EmptyCurrency", "CheckCurrencyUsedAccountType(). Fills an empty currency with the default one")
		.AddTestSuite("Document GeneralJournalEntry. GetIgnoredAttributesForDeduplicationTool()")
			.AddServerTest("GetIgnoredAttributesForDeduplicationTool", "GetIgnoredAttributesForDeduplicationTool(). Returns existing attributes")
	;

EndProcedure

#Region SuiteHandlers

Procedure TurnMultiCurrencyOn() Export

	CBK_TestData.SetFunctionalOptionConstant("MultiCurrency", True);

EndProcedure

Procedure RestoreFunctionalOptions() Export

	CBK_TestData.RestoreFunctionalOptionConstants();

EndProcedure

#EndRegion

#Region CheckNumberUniqness

Procedure CheckNumberUniqness_EmptyNumber() Export

	Source = New Structure("Ref, Number", Documents.GeneralJournalEntry.EmptyRef(), "");

	YAxUnit.ExpectThat(Documents.GeneralJournalEntry.CheckNumberUniqness(Source)).IsTrue();

EndProcedure

Procedure CheckNumberUniqness_Unique() Export

	Source = New Structure("Ref, Number", Documents.GeneralJournalEntry.EmptyRef(), "ZZ-UNIQUE-TEST");

	YAxUnit.ExpectThat(Documents.GeneralJournalEntry.CheckNumberUniqness(Source)).IsTrue();

EndProcedure

Procedure CheckNumberUniqness_SameRef() Export

	Document = CBK_TestData.NewDocument("GeneralJournalEntry", '20240115', New Structure("Number", "ZZ-UNIQUE-TEST"));

	YAxUnit.ExpectThat(Documents.GeneralJournalEntry.CheckNumberUniqness(Document)).IsTrue();

EndProcedure

#EndRegion

#Region CheckCurrencyUsedAccountType

Procedure CheckCurrencyUsedAccountType_NoCurrencyAccounting() Export

	Object = New Structure("Currency", CBK_TestData.NewCurrency());

	Result = Documents.GeneralJournalEntry.CheckCurrencyUsedAccountType(Object, CBK_TestData.NewAccount("Expense"));

	YAxUnit.ExpectThat(Result).IsTrue();

EndProcedure

Procedure CheckCurrencyUsedAccountType_SameCurrency() Export

	Currency = CBK_TestData.NewCurrency();
	Account  = CBK_TestData.NewAccount("Bank", New Structure("Currency", Currency));

	Result = Documents.GeneralJournalEntry.CheckCurrencyUsedAccountType(New Structure("Currency", Currency), Account);

	YAxUnit.ExpectThat(Result).IsTrue();

EndProcedure

Procedure CheckCurrencyUsedAccountType_OtherCurrency() Export

	Account = CBK_TestData.NewAccount("Bank", New Structure("Currency", CBK_TestData.NewCurrency("QTA")));
	Object  = Documents.GeneralJournalEntry.CreateDocument();
	Object.Currency = CBK_TestData.NewCurrency("QTB");

	Result = Documents.GeneralJournalEntry.CheckCurrencyUsedAccountType(Object, Account);

	YAxUnit.ExpectThat(Result).IsFalse();

EndProcedure

Procedure CheckCurrencyUsedAccountType_EmptyCurrency() Export

	Currency = CBK_TestData.NewCurrency();
	CBK_TestData.SetConstant("DefaultCurrency", Currency);
	Account = CBK_TestData.NewAccount("Bank", New Structure("Currency", Currency));
	Object  = Documents.GeneralJournalEntry.CreateDocument();

	Result = Documents.GeneralJournalEntry.CheckCurrencyUsedAccountType(Object, Account);

	YAxUnit.ExpectThat(Result).IsTrue();
	YAxUnit.ExpectThat(Object.Currency).Equal(Currency);

EndProcedure

#EndRegion

Procedure GetIgnoredAttributesForDeduplicationTool() Export

	Result = Documents.GeneralJournalEntry.GetIgnoredAttributesForDeduplicationTool();

	YAxUnit.ExpectThat(Result.Count()).Equal(5);
	For Each Attribute In Result Do
		YAxUnit.ExpectThat(Metadata.Documents.GeneralJournalEntry.Attributes.Find(Attribute.Key), Attribute.Key).IsNotUndefined();
	EndDo;

EndProcedure

#EndRegion
