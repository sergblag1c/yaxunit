// Tests of CommonModule.YodleeREST

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests
		.Tag("Banking")
		.AddTestSuite("Common module YodleeREST. Helpers")
			.AddServerTest("JSONRestoreDate", "JSONRestoreDate(). Reads an ISO date")
			.AddServerTest("GeneratePassword", "GeneratePassword(). Letters and digits of the requested length")
	;

EndProcedure

Procedure JSONRestoreDate() Export

	YAxUnit.ExpectThat(YodleeREST.JSONRestoreDate("date", "2024-01-15T10:30:00", Undefined)).Equal('20240115103000');

EndProcedure

Procedure GeneratePassword() Export

	Result = YodleeREST.GeneratePassword(50);

	YAxUnit.ExpectThat(StrLen(Result)).Equal(50);
	YAxUnit.ExpectThat(StringFunctionsClientServerACS.OnlyLatinInString(Result, True, "0123456789")).IsTrue();

EndProcedure

#EndRegion
