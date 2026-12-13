// Tests of CommonModule.UniversalReportClientServer

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests
		.Tag("Reports")
		.AddTestSuite("Common module UniversalReportClientServer. Periods")
			.AddServerTest("GetPeriodType", "GetPeriodType(). Beginning, end, type")
				.WithParameters('20240115', '20240115', "Day")
				.WithParameters('20240101', '20240110', "Decade")
				.WithParameters('20240111', '20240120', "Decade")
				.WithParameters('20240201', '20240229', "Month")
				.WithParameters('20240401', '20240630', "Quarter")
				.WithParameters('20240101', '20240630', "HalfYear")
				.WithParameters('20240701', '20241231', "HalfYear")
				.WithParameters('20240101', '20241231', "Year")
				.WithParameters('20240103', '20240205', "Arbitrary")
				.WithParameters('00010101', '20240205', "Arbitrary")
			.AddServerTest("GetPeriodType_Week", "GetPeriodType(). Week, its first day depends on the regional settings")
			.AddServerTest("GetPeriodType_LastDecade", "GetPeriodType(). CURRENT BEHAVIOR: the last ten days of a month are an arbitrary period")
			.AddServerTest("GetPeriodType_Minimum", "GetPeriodType(). Not less than the minimum type")
			.AddServerTest("EndOfPeriod", "EndOfPeriod(). Date, periodicity number, end of the period")
				.WithParameters('20240115', 6, '20240115235959')
				.WithParameters('20240101', 8, '20240110235959')
				.WithParameters('20240221', 8, '20240229235959')
				.WithParameters('20240115', 9, '20240131235959')
				.WithParameters('20240115', 10, '20240331235959')
				.WithParameters('20240115', 11, '20240630235959')
				.WithParameters('20240715', 11, '20241231235959')
				.WithParameters('20240115', 12, '20241231235959')
				.WithParameters('20240115', 0, '20240115')
			.AddServerTest("GetPeriodPresentation_Empty", "GetPeriodPresentation(). Empty for empty or wrong dates")
				.WithParameters('00010101', '00010101')
				.WithParameters('20240201', '20240101')
			.AddServerTest("FillPeriodTypeChoiceList", "FillPeriodTypeChoiceList(). Types from the minimum one, arbitrary by default")
		.AddTestSuite("Common module UniversalReportClientServer. Settings")
			.AddServerTest("AddFilter", "AddFilter(). Equality by default, other comparison when passed")
			.AddServerTest("SetOutputParameter", "SetOutputParameter() and GetOutputParameter(). Set and read the title")
			.AddServerTest("SetParameter_Missing", "SetParameter(). Undefined for a missing parameter")
			.AddServerTest("SimpleType", "SimpleType(). Recognizes primitive types")
	;

EndProcedure

#Region Periods

Procedure GetPeriodType(StartDate, EndDate, ExpectedName) Export

	YAxUnit.ExpectThat(UniversalReportClientServer.GetPeriodType(StartDate, EndDate)).Equal(Enums.AvailableReportPeriods[ExpectedName]);

EndProcedure

Procedure GetPeriodType_Week() Export

	Date = '20240117';

	YAxUnit.ExpectThat(UniversalReportClientServer.GetPeriodType(BegOfWeek(Date), EndOfWeek(Date))).Equal(Enums.AvailableReportPeriods.Week);
	YAxUnit.ExpectThat(UniversalReportClientServer.EndOfPeriod(Date, 7)).Equal(EndOfWeek(Date));

EndProcedure

// The condition for the last ten-day period compares the beginning with the 1st day of the month, not with the 21st.
Procedure GetPeriodType_LastDecade() Export

	YAxUnit.ExpectThat(UniversalReportClientServer.GetPeriodType('20240121', '20240131')).Equal(Enums.AvailableReportPeriods.Arbitrary);

EndProcedure

Procedure GetPeriodType_Minimum() Export

	Month = Enums.AvailableReportPeriods.Month;

	YAxUnit.ExpectThat(UniversalReportClientServer.GetPeriodType('20240115', '20240115', Month)).Equal(Month);
	YAxUnit.ExpectThat(UniversalReportClientServer.GetPeriodType('20240101', '20241231', Month)).Equal(Enums.AvailableReportPeriods.Year);

EndProcedure

Procedure EndOfPeriod(Date, Periodicity, ExpectedDate) Export

	YAxUnit.ExpectThat(UniversalReportClientServer.EndOfPeriod(Date, Periodicity)).Equal(ExpectedDate);

EndProcedure

Procedure GetPeriodPresentation_Empty(StartDate, EndDate) Export

	YAxUnit.ExpectThat(UniversalReportClientServer.GetPeriodPresentation(StartDate, EndDate)).Equal("");

EndProcedure

Procedure FillPeriodTypeChoiceList() Export

	List = New ValueList;
	DefaultValue = Undefined;

	UniversalReportClientServer.FillPeriodTypeChoiceList(Enums.AvailableReportPeriods.Month, List, DefaultValue);

	YAxUnit.ExpectThat(List[0].Value).Equal(Enums.AvailableReportPeriods.Month);
	YAxUnit.ExpectThat(List.FindByValue(Enums.AvailableReportPeriods.Day) = Undefined).IsTrue();
	YAxUnit.ExpectThat(DefaultValue).Equal(Enums.AvailableReportPeriods.Arbitrary);

EndProcedure

#EndRegion

#Region Settings

Procedure AddFilter() Export

	Settings = New DataCompositionSettings;

	UniversalReportClientServer.AddFilter(Settings, "Company", 5);
	UniversalReportClientServer.AddFilter(Settings.Filter, "Amount", 10, DataCompositionComparisonType.Greater, False);

	YAxUnit.ExpectThat(Settings.Filter.Items.Count()).Equal(2);
	YAxUnit.ExpectThat(Settings.Filter.Items[0].RightValue).Equal(5);
	YAxUnit.ExpectThat(Settings.Filter.Items[0].ComparisonType = DataCompositionComparisonType.Equal).IsTrue();
	YAxUnit.ExpectThat(Settings.Filter.Items[1].ComparisonType = DataCompositionComparisonType.Greater).IsTrue();
	YAxUnit.ExpectThat(Settings.Filter.Items[1].Use).IsFalse();

EndProcedure

Procedure SetOutputParameter() Export

	Settings = New DataCompositionSettings;

	UniversalReportClientServer.SetOutputParameter(Settings, "Title", "Test report");

	Result = UniversalReportClientServer.GetOutputParameter(Settings, "Title");
	YAxUnit.ExpectThat(Result.Value).Equal("Test report");
	YAxUnit.ExpectThat(Result.Use).IsTrue();

EndProcedure

Procedure SetParameter_Missing() Export

	YAxUnit.ExpectThat(UniversalReportClientServer.SetParameter(New DataCompositionSettings, "Missing", 1)).IsUndefined();

EndProcedure

Procedure SimpleType() Export

	YAxUnit.ExpectThat(UniversalReportClientServer.SimpleType(5)).IsTrue();
	YAxUnit.ExpectThat(UniversalReportClientServer.SimpleType("A")).IsTrue();
	YAxUnit.ExpectThat(UniversalReportClientServer.SimpleType(Catalogs.Companies.EmptyRef())).IsFalse();

EndProcedure

#EndRegion

#EndRegion
