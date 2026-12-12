// Tests of CommonModule.PeriodClosingServerCall

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests.InTransaction()
		.Tag("Accounting core")
		.AddTestSuite("Common module PeriodClosingServerCall. DocumentPeriodIsClosed()")
			.AddServerTest("DocumentPeriodIsClosed_NewDocument", "DocumentPeriodIsClosed(). New document: closing by module, date, result")
				.WithParameters(False, '20240131235959', True)
				.WithParameters(False, '20240201', False)
				.WithParameters(True, '20240131235959', True)
				.WithParameters(True, '20240201', False)
			.AddServerTest("DocumentPeriodIsClosed_ExistingDocument", "DocumentPeriodIsClosed(). Existing document: closing by module, old date, new date, result")
				.WithParameters(False, '20240215', '20240220', False)
				.WithParameters(False, '20240115', '20240220', True)
				.WithParameters(False, '20240215', '20240120', True)
				.WithParameters(True, '20240215', '20240220', False)
				.WithParameters(True, '20240115', '20240220', True)
				.WithParameters(True, '20240215', '20240120', True)
			.AddServerTest("DocumentPeriodIsClosed_ModuleDate", "DocumentPeriodIsClosed(). Date of the module overrides the common date")
			.AddServerTest("DocumentPeriodIsClosed_NotInDatabase", "DocumentPeriodIsClosed(). Returns True for a reference that is not in the database")
			.AddServerTest("DocumentPeriodIsClosed_NoClosingDate", "DocumentPeriodIsClosed(). Returns False when no closing date is set")
			.AddServerTest("DocumentObjectPeriodIsClosed", "DocumentObjectPeriodIsClosed(). Takes the reference and the date from the object")
		.AddTestSuite("Common module PeriodClosingServerCall. DocumentWritePermitted()")
			.AddServerTest("DocumentWritePermitted", "DocumentWritePermitted(). Option, entered value, result")
				.WithParameters("WarnAndRequirePassword", "Secret", True)
				.WithParameters("WarnAndRequirePassword", " Secret ", True)
				.WithParameters("WarnAndRequirePassword", "secret", False)
				.WithParameters("WarnAndRequirePassword", "Yes", False)
				.WithParameters("OnlyWarn", "Yes", True)
				.WithParameters("OnlyWarn", "No", False)
				.WithParameters("OnlyWarn", True, False)
			.AddServerTest("DocumentWritePermitted_NoPassword", "DocumentWritePermitted(). Returns False without the password property")
		.AddTestSuite("Common module PeriodClosingServerCall. GetClosingPeriodForDocuments()")
			.AddServerTest("GetClosingPeriodForDocuments", "GetClosingPeriodForDocuments(). Closing by module, date of the module")
				.WithParameters(True, '20240229')
				.WithParameters(False, '20240131')
		.AddTestSuite("Common module PeriodClosingServerCall. Event handlers")
			.AddServerTest("ClosedPeriodDeletionProtectionBeforeDelete", "ClosedPeriodDeletionProtectionBeforeDelete(). Date, write is permitted, cancel")
				.WithParameters('20240115', False, True)
				.WithParameters('20240115', True, False)
				.WithParameters('20240215', False, False)
			.AddServerTest("ClosedPeriodBeforeWriteBeforeWrite", "ClosedPeriodBeforeWriteBeforeWrite(). Date, write is permitted, cancel")
				.WithParameters('20240115', False, True)
				.WithParameters('20240115', True, False)
				.WithParameters('20240215', False, False)
	;

EndProcedure

#Region DocumentPeriodIsClosed

Procedure DocumentPeriodIsClosed_NewDocument(ByModule, Date, ExpectedResult) Export

	ClosePeriod('20240131', ByModule);

	Result = PeriodClosingServerCall.DocumentPeriodIsClosed(Documents.GeneralJournalEntry.EmptyRef(), Date);

	YAxUnit.ExpectThat(Result).Equal(ExpectedResult);

EndProcedure

Procedure DocumentPeriodIsClosed_ExistingDocument(ByModule, OldDate, NewDate, ExpectedResult) Export

	Document = CBK_TestData.NewDocument("GeneralJournalEntry", OldDate);
	ClosePeriod('20240131', ByModule);

	YAxUnit.ExpectThat(PeriodClosingServerCall.DocumentPeriodIsClosed(Document, NewDate)).Equal(ExpectedResult);

EndProcedure

Procedure DocumentPeriodIsClosed_ModuleDate() Export

	ClosePeriod('20240131', True);
	CloseModule("GeneralJournalEntry", '20240229');

	YAxUnit.ExpectThat(PeriodClosingServerCall.DocumentPeriodIsClosed(Documents.GeneralJournalEntry.EmptyRef(), '20240215')).IsTrue();
	YAxUnit.ExpectThat(PeriodClosingServerCall.DocumentPeriodIsClosed(Documents.Check.EmptyRef(), '20240215')).IsFalse();

EndProcedure

Procedure DocumentPeriodIsClosed_NotInDatabase() Export

	ClosePeriod('20240131', False);
	Document = CBK_TestData.NotExistingDocument("GeneralJournalEntry");

	YAxUnit.ExpectThat(PeriodClosingServerCall.DocumentPeriodIsClosed(Document, '20240215')).IsTrue();

EndProcedure

Procedure DocumentPeriodIsClosed_NoClosingDate() Export

	ClosePeriod('00010101', False);

	YAxUnit.ExpectThat(PeriodClosingServerCall.DocumentPeriodIsClosed(Documents.GeneralJournalEntry.EmptyRef(), '19910101')).IsFalse();

EndProcedure

Procedure DocumentObjectPeriodIsClosed() Export

	ClosePeriod('20240131', False);
	Object = New Structure("Ref, Date", Documents.GeneralJournalEntry.EmptyRef(), '20240115');

	YAxUnit.ExpectThat(PeriodClosingServerCall.DocumentObjectPeriodIsClosed(Object)).IsTrue();

EndProcedure

#EndRegion

#Region DocumentWritePermitted

Procedure DocumentWritePermitted(OptionName, EnteredValue, ExpectedResult) Export

	CBK_TestData.SetConstant("PeriodClosingOption", Enums.PeriodClosingOptions[OptionName]);
	CBK_TestData.SetConstant("PeriodClosingPassword", "Secret");

	Result = PeriodClosingServerCall.DocumentWritePermitted(New Structure("PeriodClosingPassword", EnteredValue));

	YAxUnit.ExpectThat(Result).Equal(ExpectedResult);

EndProcedure

Procedure DocumentWritePermitted_NoPassword() Export

	YAxUnit.ExpectThat(PeriodClosingServerCall.DocumentWritePermitted(New Structure)).IsFalse();

EndProcedure

#EndRegion

Procedure GetClosingPeriodForDocuments(ByModule, ExpectedModuleDate) Export

	ClosePeriod('20240131', ByModule);
	CloseModule("GeneralJournalEntry", '20240229');

	Result = PeriodClosingServerCall.GetClosingPeriodForDocuments();

	YAxUnit.ExpectThat(Result.Count()).Equal(Metadata.Documents.Count());
	YAxUnit.ExpectThat(Result.Get("GeneralJournalEntry")).Equal(ExpectedModuleDate);
	YAxUnit.ExpectThat(Result.Get("Check")).Equal('20240131');

EndProcedure

#Region EventHandlers

Procedure ClosedPeriodDeletionProtectionBeforeDelete(Date, WriteIsPermitted, ExpectedCancel) Export

	ClosePeriod('20240131', False);
	Cancel = False;

	PeriodClosingServerCall.ClosedPeriodDeletionProtectionBeforeDelete(NewSource(Date, WriteIsPermitted), Cancel);

	YAxUnit.ExpectThat(Cancel).Equal(ExpectedCancel);

EndProcedure

Procedure ClosedPeriodBeforeWriteBeforeWrite(Date, WriteIsPermitted, ExpectedCancel) Export

	ClosePeriod('20240131', False);
	Cancel = False;

	PeriodClosingServerCall.ClosedPeriodBeforeWriteBeforeWrite(
		NewSource(Date, WriteIsPermitted), Cancel, DocumentWriteMode.Write, DocumentPostingMode.Regular);

	YAxUnit.ExpectThat(Cancel).Equal(ExpectedCancel);

EndProcedure

#EndRegion

#EndRegion

#Region Private

Procedure ClosePeriod(ClosingDate, ByModule)

	CBK_TestData.SetConstant("PeriodClosingDate", ClosingDate);
	CBK_TestData.SetConstant("PeriodClosingByModule", ByModule);

EndProcedure

Procedure CloseModule(DocumentName, ClosingDate)

	CBK_TestData.NewRegisterRecord("PeriodClosingByModule",
		New Structure("Document, PeriodClosingDate", DocumentName, ClosingDate));

EndProcedure

Function NewSource(Date, WriteIsPermitted)

	Source = Documents.GeneralJournalEntry.CreateDocument();
	Source.Date = Date;
	If WriteIsPermitted Then
		Source.AdditionalProperties.Insert("PermitWrite", True);
	EndIf;

	Return Source;

EndFunction

#EndRegion
