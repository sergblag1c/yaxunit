// Tests of CommonModule.DocumentBudgetClientServer

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests
		.Tag("Accounting core")
		.AddTestSuite("Common module DocumentBudgetClientServer. GetMonthShift()")
			.AddServerTest("GetMonthShift", "GetMonthShift(). Fiscal year, first month, shift")
				.WithParameters(True, 7, 6)
				.WithParameters(True, 1, 0)
				.WithParameters(False, 7, 0)
		.AddTestSuite("Common module DocumentBudgetClientServer. GetMonthPresentation()")
			.AddServerTest("GetMonthPresentation", "GetMonthPresentation(). Year, month, shift, expected date")
				.WithParameters(2023, 10, 0, '20231001')
				.WithParameters(2023, 1, 6, '20230701')
				.WithParameters(2023, 12, 6, '20240601')
	;

EndProcedure

Procedure GetMonthShift(FiscalYear, FirstMonth, ExpectedShift) Export

	YAxUnit.ExpectThat(DocumentBudgetClientServer.GetMonthShift(FiscalYear, FirstMonth)).Equal(ExpectedShift);

EndProcedure

Procedure GetMonthPresentation(Year, MonthIndex, MonthShift, ExpectedDate) Export

	Result = DocumentBudgetClientServer.GetMonthPresentation(Year, MonthIndex, MonthShift);

	YAxUnit.ExpectThat(Result).Equal(Format(ExpectedDate, "DF='MMM yyyy'"));

EndProcedure

#EndRegion
