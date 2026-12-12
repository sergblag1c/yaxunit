// Tests of CommonModule.CashBasisAccountingServerReusable

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests.InTransaction()
		.Tag("Accounting core")
		.AddTestSuite("Common module CashBasisAccountingServerReusable. GetEndOfFiscalYearsOfMappingDeadline()")
			.AddServerTest("GetEndOfFiscalYearsOfMappingDeadline", "GetEndOfFiscalYearsOfMappingDeadline(). Deadline, first month of fiscal year, result")
				.WithParameters('20240615', 1, '20241231235959')
				.WithParameters('20240615', 7, '20240630235959')
				.WithParameters('20240715', 7, '20250630235959')
	;

EndProcedure

Procedure GetEndOfFiscalYearsOfMappingDeadline(Deadline, FirstMonth, ExpectedResult) Export

	CBK_TestData.SetConstant("CashBasisMappingDeadline", Deadline);
	CBK_TestData.SetConstant("FirstMonthOfFiscalYear", FirstMonth);

	YAxUnit.ExpectThat(CashBasisAccountingServerReusable.GetEndOfFiscalYearsOfMappingDeadline()).Equal(ExpectedResult);

EndProcedure

#EndRegion
