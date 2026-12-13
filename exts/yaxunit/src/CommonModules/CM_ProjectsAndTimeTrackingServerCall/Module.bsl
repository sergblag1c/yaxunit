// Tests of CommonModule.ProjectsAndTimeTrackingServerCall

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests
		.Tag("Projects and time")
		.AddTestSuite("Common module ProjectsAndTimeTrackingServerCall. Account types")
			.AddServerTest("ProjectAccountTypes", "GetProjectIncomeAccountTypes() and GetProjectExpenseAccountTypes(). Have no common types")
	;

EndProcedure

Procedure ProjectAccountTypes() Export

	IncomeTypes  = ProjectsAndTimeTrackingServerCall.GetProjectIncomeAccountTypes();
	ExpenseTypes = ProjectsAndTimeTrackingServerCall.GetProjectExpenseAccountTypes();

	YAxUnit.ExpectThat(IncomeTypes.Count()).Equal(2);
	YAxUnit.ExpectThat(IncomeTypes.Find(Enums.AccountTypes.Income)).IsNotUndefined();
	YAxUnit.ExpectThat(IncomeTypes.Find(Enums.AccountTypes.OtherIncome)).IsNotUndefined();
	YAxUnit.ExpectThat(ExpenseTypes.Count()).Equal(4);
	For Each IncomeType In IncomeTypes Do
		YAxUnit.ExpectThat(ExpenseTypes.Find(IncomeType)).IsUndefined();
	EndDo;

EndProcedure

#EndRegion
