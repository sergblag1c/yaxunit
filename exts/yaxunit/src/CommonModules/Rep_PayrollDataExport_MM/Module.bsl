// Tests of the manager module of Report.PayrollDataExport

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests
		.Tag("Reports")
		.AddTestSuite("Report PayrollDataExport. TabsList()")
			.AddServerTest("TabsList", "TabsList(). All tabs are selected")
	;

EndProcedure

Procedure TabsList() Export

	Result = Reports.PayrollDataExport.TabsList();

	YAxUnit.ExpectThat(Result.Count()).Equal(7);
	For Each Tab In Result Do
		YAxUnit.ExpectThat(Tab.Value, Tab.Key).IsTrue();
	EndDo;

EndProcedure

#EndRegion
