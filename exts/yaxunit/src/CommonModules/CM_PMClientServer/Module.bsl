// Tests of CommonModule.PMClientServer

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests
		.Tag("Tenant and platform services")
		.AddTestSuite("Common module PMClientServer. OnlyLatinInString()")
			.AddServerTest("OnlyLatinInString", "OnlyLatinInString(). Text, check separators, allowed characters, result")
				.WithParameters("Smith", True, "", True)
				.WithParameters("John Smith", True, "", False)
				.WithParameters("John Smith", False, "", True)
				.WithParameters("A1", True, "1", True)
				.WithParameters("", True, "", True)
				.WithParameters(5, True, "", False)
	;

EndProcedure

Procedure OnlyLatinInString(Text, WithSeparators, AllowedChars, ExpectedResult) Export

	YAxUnit.ExpectThat(PMClientServer.OnlyLatinInString(Text, WithSeparators, AllowedChars)).Equal(ExpectedResult);

EndProcedure

#EndRegion
