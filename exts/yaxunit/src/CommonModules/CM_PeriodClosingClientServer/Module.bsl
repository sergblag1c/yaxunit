// Tests of CommonModule.PeriodClosingClientServer

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests
		.Tag("Accounting core")
		.AddTestSuite("Common module PeriodClosingClientServer. GetCheckingStructureForClosingPeriod()")
			.AddServerTest("GetCheckingStructureForClosingPeriod", "GetCheckingStructureForClosingPeriod(). Returns all passed values")
			.AddServerTest("GetCheckingStructureForClosingPeriod_Default", "GetCheckingStructureForClosingPeriod(). Presentation is empty by default")
	;

EndProcedure

Procedure GetCheckingStructureForClosingPeriod() Export

	Result = PeriodClosingClientServer.GetCheckingStructureForClosingPeriod("Row1", '20240115', "Check", "Check 1");

	YAxUnit.ExpectThat(Result)
		.Property("Key").Equal("Row1")
		.Property("Date").Equal('20240115')
		.Property("Module").Equal("Check")
		.Property("DataPresentation").Equal("Check 1");

EndProcedure

Procedure GetCheckingStructureForClosingPeriod_Default() Export

	Result = PeriodClosingClientServer.GetCheckingStructureForClosingPeriod("Row1", '20240115', "Check");

	YAxUnit.ExpectThat(Result).Property("DataPresentation").Equal("");

EndProcedure

#EndRegion
