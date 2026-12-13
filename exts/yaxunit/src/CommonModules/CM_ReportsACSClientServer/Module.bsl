// Tests of CommonModule.ReportsACSClientServer

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests
		.Tag("Reports")
		.AddTestSuite("Common module ReportsACSClientServer. Comparison types")
			.AddServerTest("DefaultComparisonTypes", "ReportDefaultComparisonType() and ReportDefaultInverseComparisonType(). Choice of, comparison, inverse")
				.WithParameters("Folders", "InListByHierarchy", "NotInListByHierarchy")
				.WithParameters("Items", "InList", "NotInList")
			.AddServerTest("ComparisonTypePresentation", "ComparisonTypePresentation(). Comparison, text")
				.WithParameters("Equal", "=")
				.WithParameters("NotEqual", "<>")
				.WithParameters("GreaterOrEqual", ">=")
				.WithParameters("InList", "in list")
				.WithParameters("NotInList", "all, except")
				.WithParameters("Filled", "filled")
		.AddTestSuite("Common module ReportsACSClientServer. Other methods")
			.AddServerTest("PeriodModes", "IsPeriodModeForPeriod() and IsPeriodModeOnDate(). Recognize the modes")
			.AddServerTest("OptionItemListPresentation", "OptionItemListPresentation(). Exceptions, number of items, text")
				.WithParameters(False, 1, "Show 1 item selected")
				.WithParameters(False, 2, "Show 2 items selected")
				.WithParameters(True, 2, "Show 2 items NOT selected")
			.AddServerTest("GetReportAttributeByPresentation", "GetReportAttributeByPresentation(). Presentation, name of the report")
				.WithParameters("Sales report", "Sales")
				.WithParameters("Missing", "")
			.AddServerTest("NewAttributeName", "NewAttributeName(). Unique names that are valid identifiers")
	;

EndProcedure

#Region Comparisontypes

Procedure DefaultComparisonTypes(ChoiceName, ExpectedName, ExpectedInverseName) Export

	Result        = ReportsACSClientServer.ReportDefaultComparisonType(FoldersAndItems[ChoiceName]);
	InverseResult = ReportsACSClientServer.ReportDefaultInverseComparisonType(FoldersAndItems[ChoiceName]);

	YAxUnit.ExpectThat(Result = DataCompositionComparisonType[ExpectedName]).IsTrue();
	YAxUnit.ExpectThat(InverseResult = DataCompositionComparisonType[ExpectedInverseName]).IsTrue();

EndProcedure

Procedure ComparisonTypePresentation(ComparisonName, ExpectedText) Export

	YAxUnit.ExpectThat(ReportsACSClientServer.ComparisonTypePresentation(DataCompositionComparisonType[ComparisonName])).Equal(ExpectedText);

EndProcedure

#EndRegion

#Region Othermethods

Procedure PeriodModes() Export

	ForPeriod = ReportsACSClientServer.PeriodModeForPeriod();
	OnDate    = ReportsACSClientServer.PeriodModeOnDate();

	YAxUnit.ExpectThat(ReportsACSClientServer.IsPeriodModeForPeriod(ForPeriod)).IsTrue();
	YAxUnit.ExpectThat(ReportsACSClientServer.IsPeriodModeForPeriod(OnDate)).IsFalse();
	YAxUnit.ExpectThat(ReportsACSClientServer.IsPeriodModeOnDate(OnDate)).IsTrue();
	YAxUnit.ExpectThat(ReportsACSClientServer.IsPeriodModeOnDate(ForPeriod)).IsFalse();

EndProcedure

Procedure OptionItemListPresentation(IsExceptionList, Count, ExpectedText) Export

	Result = ReportsACSClientServer.OptionItemListPresentation(IsExceptionList, Count);

	YAxUnit.ExpectThat(String(Result)).Equal(ExpectedText);

EndProcedure

Procedure GetReportAttributeByPresentation(Presentation, ExpectedName) Export

	Table = New ValueTable;
	Table.Columns.Add("Synonym");
	Table.Columns.Add("Name");
	Row = Table.Add();
	Row.Synonym = "Sales report";
	Row.Name    = "Sales";

	YAxUnit.ExpectThat(ReportsACSClientServer.GetReportAttributeByPresentation(Table, Presentation, "Name")).Equal(ExpectedName);

EndProcedure

Procedure NewAttributeName() Export

	Name1 = ReportsACSClientServer.NewAttributeName("Field", "id001");
	Name2 = ReportsACSClientServer.NewAttributeName("Field", "id001");
	Structure = New Structure(Name1);

	YAxUnit.ExpectThat(StrStartsWith(Name1, "id001Field")).IsTrue();
	YAxUnit.ExpectThat(Name1 = Name2).IsFalse();
	YAxUnit.ExpectThat(Structure.Count()).Equal(1);

EndProcedure

#EndRegion

#EndRegion
