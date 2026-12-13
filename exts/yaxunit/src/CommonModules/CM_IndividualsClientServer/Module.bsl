// Tests of CommonModule.IndividualsClientServer

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests
		.Tag("Shared lists")
		.AddTestSuite("Common module IndividualsClientServer. Names")
			.AddServerTest("FullName_OneWord", "FullName(). One word is the last name")
			.AddServerTest("FullName_SeveralWords", "FullName(). CURRENT BEHAVIOR: a name of several words is not split")
				.WithParameters("John Smith")
				.WithParameters("John Paul Smith")
			.AddServerTest("IndividualShortName_Parts", "IndividualShortName(). Parts of the name, short name")
				.WithParameters("John", "Paul", "Smith", "J. P. Smith")
				.WithParameters("John", "", "Smith", "J. Smith")
				.WithParameters("", "", "Smith", "Smith")
				.WithParameters("John", "", "", "")
			.AddServerTest("IndividualShortName_SeveralWords", "IndividualShortName(). CURRENT BEHAVIOR: returns an empty string for a full name of several words")
			.AddServerTest("FullNameWrittenCorrectly", "FullNameWrittenCorrectly(). Name, result")
				.WithParameters("Anna-Maria Smith", True)
				.WithParameters("Smith 2", False)
	;

EndProcedure

Procedure FullName_OneWord() Export

	YAxUnit.ExpectThat(IndividualsClientServer.FullName("Smith").LastName).Equal("Smith");

EndProcedure

// The branches for two and more words are nested in the condition for one word and never run.
Procedure FullName_SeveralWords(FullName) Export

	Result = IndividualsClientServer.FullName(FullName);

	YAxUnit.ExpectThat(Result.Name).IsUndefined();
	YAxUnit.ExpectThat(Result.LastName).IsUndefined();

EndProcedure

Procedure IndividualShortName_Parts(Name, MiddleName, LastName, ExpectedName) Export

	YAxUnit.ExpectThat(IndividualsClientServer.IndividualShortName(Undefined, Name, MiddleName, LastName)).Equal(ExpectedName);

EndProcedure

// The same nesting mistake as in FullName().
Procedure IndividualShortName_SeveralWords() Export

	YAxUnit.ExpectThat(IndividualsClientServer.IndividualShortName("John Smith")).Equal("");

EndProcedure

Procedure FullNameWrittenCorrectly(FullName, ExpectedResult) Export

	YAxUnit.ExpectThat(IndividualsClientServer.FullNameWrittenCorrectly(FullName)).Equal(ExpectedResult);

EndProcedure

#EndRegion
