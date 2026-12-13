// Tests of CommonModule.ObjectNumberingACS

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests
		.Tag("Document engine")
		.AddTestSuite("Common module ObjectNumberingACS. GetAccountCodeRangeEnd()")
			.AddServerTest("GetAccountCodeRangeEnd", "GetAccountCodeRangeEnd(). Start of the range, start of the next range, end of the range")
				.WithParameters("1000", "2000", "1999")
				.WithParameters("A100", "A200", "A199")
				.WithParameters("0100", "0200", "0199")
				.WithParameters("ABC", "2000", "ABC")
			.AddServerTest("GetAccountCodeRangeEnd_LastRange", "GetAccountCodeRangeEnd(). The greatest code when the next range has another prefix or length")
				.WithParameters("9000", "", "9999")
				.WithParameters("A100", "B200", "A999")
				.WithParameters("100", "2000", "999")
	;

EndProcedure

Procedure GetAccountCodeRangeEnd(StartCode, NextStartCode, ExpectedCode) Export

	YAxUnit.ExpectThat(ObjectNumberingACS.GetAccountCodeRangeEnd(StartCode, NextStartCode)).Equal(ExpectedCode);

EndProcedure

Procedure GetAccountCodeRangeEnd_LastRange(StartCode, NextStartCode, ExpectedCode) Export

	YAxUnit.ExpectThat(ObjectNumberingACS.GetAccountCodeRangeEnd(StartCode, NextStartCode)).Equal(ExpectedCode);

EndProcedure

#EndRegion
