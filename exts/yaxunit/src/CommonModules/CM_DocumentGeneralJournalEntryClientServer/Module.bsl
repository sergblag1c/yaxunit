// Tests of CommonModule.DocumentGeneralJournalEntryClientServer

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests.InTransaction()
		.Tag("Accounting core")
		.AddTestSuite("Common module DocumentGeneralJournalEntryClientServer. CheckVoidingDate()")
			.AddServerTest("CheckVoidingDate_Earlier", "CheckVoidingDate(). Moves an earlier date to the date of the voided document")
			.AddServerTest("CheckVoidingDate_NotEarlier", "CheckVoidingDate(). Does not change other dates")
				.WithParameters('20240115')
				.WithParameters('20240116')
			.AddServerTest("CheckVoidingDate_NoVoidingEntry", "CheckVoidingDate(). Does nothing without a voided document")
	;

EndProcedure

Procedure CheckVoidingDate_Earlier() Export

	Object = NewEntryData('20240110', CBK_TestData.NewDocument("GeneralJournalEntry", '20240115'));
	Cancel = False;

	DocumentGeneralJournalEntryClientServer.CheckVoidingDate(Object, Cancel);

	YAxUnit.ExpectThat(Cancel).IsTrue();
	YAxUnit.ExpectThat(Object.Date).Equal('20240115');
	YAxUnit.ExpectThat(Object.ExchangeRate).Equal(1);

EndProcedure

Procedure CheckVoidingDate_NotEarlier(Date) Export

	Object = NewEntryData(Date, CBK_TestData.NewDocument("GeneralJournalEntry", '20240115'));
	Cancel = False;

	DocumentGeneralJournalEntryClientServer.CheckVoidingDate(Object, Cancel);

	YAxUnit.ExpectThat(Cancel).IsFalse();
	YAxUnit.ExpectThat(Object.Date).Equal(Date);
	YAxUnit.ExpectThat(Object.ExchangeRate).Equal(1.5);

EndProcedure

Procedure CheckVoidingDate_NoVoidingEntry() Export

	Object = NewEntryData('20240110', Documents.GeneralJournalEntry.EmptyRef());
	Cancel = False;

	DocumentGeneralJournalEntryClientServer.CheckVoidingDate(Object, Cancel);

	YAxUnit.ExpectThat(Cancel).IsFalse();
	YAxUnit.ExpectThat(Object.Date).Equal('20240110');

EndProcedure

#EndRegion

#Region Private

// An empty currency has the rate 1, so the tested method does not request rates.
Function NewEntryData(Date, VoidingEntry)

	Return New Structure("Date, VoidingEntry, Currency, ExchangeRate",
		Date, VoidingEntry, Catalogs.Currencies.EmptyRef(), 1.5);

EndFunction

#EndRegion
