// Tests of CommonModule.BusinessPulseClientServer

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests
		.Tag("Reports")
		.AddTestSuite("Common module BusinessPulseClientServer. Comparison periods")
			.AddServerTest("PreviousFloatingPeriod_Custom", "PreviousFloatingPeriod(). Period of the same length before the custom one")
			.AddServerTest("PreviousFloatingPeriod_Variant", "PreviousFloatingPeriod(). Period, previous period")
				.WithParameters("Today", "Yesterday")
				.WithParameters("FromBeginningOfThisWeek", "LastWeekTillSameWeekDay")
				.WithParameters("FromBeginningOfThisMonth", "LastMonthTillSameDate")
				.WithParameters("FromBeginningOfThisQuarter", "LastQuarterTillSameDate")
				.WithParameters("FromBeginningOfThisHalfYear", "LastHalfYearTillSameDate")
				.WithParameters("FromBeginningOfThisYear", "LastYearTillSameDate")
			.AddServerTest("SamePeriodOfLastYear_Custom", "SamePeriodOfLastYear(). Custom period, period of the last year")
				.WithParameters('20240301', '20240331235959', '20230301', '20230331235959')
				.WithParameters('20240229', '20240315235959', '20230228', '20230315235959')
				.WithParameters('20250201', '20250228235959', '20240201', '20240229235959')
			.AddServerTest("SamePeriodOfLastYear_EndsOnLeapDay", "SamePeriodOfLastYear(). CURRENT BEHAVIOR: fails when the period ends on February 29")
			.AddServerTest("Last7DaysExceptForCurrentDay", "Last7DaysExceptForCurrentDay(). Seven full days")
		.AddTestSuite("Common module BusinessPulseClientServer. Other methods")
			.AddServerTest("AddKeyToStructure", "AddKeyToStructure(). Does not replace an existing value")
			.AddServerTest("UniquenessKey", "UniquenessKey(). Variant, key")
				.WithParameters("Main", "Report.Sales/VariantKey.Main")
				.WithParameters("", "Report.Sales")
			.AddServerTest("ReportTypeAsString", "ReportTypeAsString(). Does not change a string")
			.AddServerTest("ReportTypeAsString_NotString", "ReportTypeAsString(). CURRENT BEHAVIOR: fails when the parameter is not a string")
	;

EndProcedure

#Region Comparisonperiods

Procedure PreviousFloatingPeriod_Custom() Export

	Result = BusinessPulseClientServer.PreviousFloatingPeriod(New StandardPeriod('20240111', '20240120235959'));

	YAxUnit.ExpectThat(Result.StartDate).Equal('20240101');
	YAxUnit.ExpectThat(Result.EndDate).Equal('20240110235959');

EndProcedure

Procedure PreviousFloatingPeriod_Variant(VariantName, ExpectedVariantName) Export

	Result = BusinessPulseClientServer.PreviousFloatingPeriod(New StandardPeriod(StandardPeriodVariant[VariantName]));

	YAxUnit.ExpectThat(Result.Variant = StandardPeriodVariant[ExpectedVariantName]).IsTrue();

EndProcedure

Procedure SamePeriodOfLastYear_Custom(StartDate, EndDate, ExpectedStart, ExpectedEnd) Export

	Result = BusinessPulseClientServer.SamePeriodOfLastYear(New StandardPeriod(StartDate, EndDate));

	YAxUnit.ExpectThat(Result.StartDate).Equal(ExpectedStart);
	YAxUnit.ExpectThat(Result.EndDate).Equal(ExpectedEnd);

EndProcedure

// The check for the end date is EndYear%4>0, the one for the start date is Year%4=0. The 29th is not replaced with the 28th.
Procedure SamePeriodOfLastYear_EndsOnLeapDay() Export

	YAxUnit.ExpectThat(BusinessPulseClientServer)
		.Method("SamePeriodOfLastYear").Parameter(New StandardPeriod('20240201', '20240229235959'))
		.ThrowsException("Date");

EndProcedure

Procedure Last7DaysExceptForCurrentDay() Export

	Result = BusinessPulseClientServer.Last7DaysExceptForCurrentDay();

	YAxUnit.ExpectThat(Result.EndDate - Result.StartDate + 1).Equal(7 * 86400);
	YAxUnit.ExpectThat(Result.StartDate).Equal(BegOfDay(Result.StartDate));

EndProcedure

#EndRegion

#Region Othermethods

Procedure AddKeyToStructure() Export

	Structure = New Structure("First", 1);

	BusinessPulseClientServer.AddKeyToStructure(Structure, "First", 5);
	BusinessPulseClientServer.AddKeyToStructure(Structure, "Second", 2);

	YAxUnit.ExpectThat(Structure).Property("First").Equal(1).Property("Second").Equal(2);

EndProcedure

Procedure UniquenessKey(VariantKey, ExpectedKey) Export

	YAxUnit.ExpectThat(BusinessPulseClientServer.UniquenessKey("Report.Sales", VariantKey)).Equal(ExpectedKey);

EndProcedure

Procedure ReportTypeAsString() Export

	YAxUnit.ExpectThat(BusinessPulseClientServer.ReportTypeAsString("Internal")).Equal("Internal");

EndProcedure

// The configuration has no enumeration ReportsTypes, so the check of the type raises an exception.
Procedure ReportTypeAsString_NotString() Export

	YAxUnit.ExpectThat(BusinessPulseClientServer)
		.Method("ReportTypeAsString").Parameter(Type("CatalogRef.MetadataObjectIDs"))
		.ThrowsException("ReportsTypes");

EndProcedure

#EndRegion

#EndRegion
