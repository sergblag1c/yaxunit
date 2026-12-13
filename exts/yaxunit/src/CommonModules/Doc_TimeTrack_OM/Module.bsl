// Tests of posting of Document.TimeTrack

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests.InTransaction()
		.Tag("Projects and time")
		.AddTestSuite("Document TimeTrack posting. All tests")
			.Before("TurnOptionsOff").After("RestoreFunctionalOptions")
			.AddServerTest("Hours", "Posting. Writes the hours of the user by project, customer and task")
			.AddServerTest("UnpostingAndReposting", "Clearing the posting and posting again. Records are removed and then are the same")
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

Procedure Hours() Export

	Data = CBK_TestPosting.NewAccountingData();

	Entry = NewEntry(Data);

	YAxUnit.ExpectThat(CBK_TestPosting.Records(Entry, "TimeTracking", "Project, Company, User, Task", "Hours", Data)).Equal("Project Customer User Service 2.5");

EndProcedure

Procedure UnpostingAndReposting() Export

	Data = CBK_TestPosting.NewAccountingData();

	CBK_TestPosting.CheckUnpostingAndReposting(NewEntry(Data), Data);

EndProcedure

#EndRegion

#EndRegion

#Region Private

Function NewEntry(Data)

	Data.Insert("Project", CBK_TestData.NewCatalogItem("Projects", "Test project", New Structure("Customer", Data.Customer)));
	Data.Insert("User",    CBK_TestData.NewCatalogItem("Users", "Test user"));

	Entry = CBK_TestPosting.NewDocumentObject("TimeTrack", '20240110', Data);
	Entry.Project      = Data.Project;
	Entry.User         = Data.User;
	Entry.Task         = Data.Service;
	Entry.TimeComplete = 2.5;
	Entry.Price        = 40;
	Entry.Billable     = True;
	CBK_TestPosting.Post(Entry);

	Return Entry.Ref;

EndFunction

#EndRegion
