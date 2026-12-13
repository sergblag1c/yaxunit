// Tests of CommonModule.ChecksNumbering

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests
		.Tag("Banking")
		.AddTestSuite("Common module ChecksNumbering. StringToNumber()")
			.AddServerTest("StringToNumber", "StringToNumber(). String, number")
				.WithParameters("125", 125)
				.WithParameters("00125", 125)
				.WithParameters("", 0)
				.WithParameters("ABC", 0)
	;

EndProcedure

Procedure StringToNumber(StringValue, ExpectedNumber) Export

	YAxUnit.ExpectThat(ChecksNumbering.StringToNumber(StringValue)).Equal(ExpectedNumber);

EndProcedure

#EndRegion
