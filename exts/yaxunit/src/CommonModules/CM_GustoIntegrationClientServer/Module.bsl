// Tests of CommonModule.GustoIntegrationClientServer

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests
		.Tag("Payroll")
		.AddTestSuite("Common module GustoIntegrationClientServer. All methods")
			.AddServerTest("FlowSectionMappings", "GetFlowSectionCommandMapping() and GetCommandFlowSectionMapping(). Are inverse to each other")
			.AddServerTest("PolicyTypes", "PolicyTypes(). Has the holiday pay policy")
			.AddServerTest("AssignAccrualMethod", "AssignAccrualMethod(). A value of the accrual method list when the policy is not limited")
	;

EndProcedure

Procedure FlowSectionMappings() Export

	Commands = GustoIntegrationClientServer.GetFlowSectionCommandMapping();
	Sections = GustoIntegrationClientServer.GetCommandFlowSectionMapping();

	YAxUnit.ExpectThat(Sections.Count()).Equal(Commands.Count());
	For Each Section In Commands Do
		YAxUnit.ExpectThat(Sections["CloudPayrollOpenFlow" + Section.Value], Section.Key).Equal(Section.Key);
	EndDo;

EndProcedure

Procedure PolicyTypes() Export

	Result = GustoIntegrationClientServer.PolicyTypes();

	YAxUnit.ExpectThat(Result.Count()).Equal(3);
	YAxUnit.ExpectThat(Result.FindByValue(GustoIntegrationClientServer.HolidayPayPolicyNameInternal()).Presentation)
		.Equal(GustoIntegrationClientServer.HolidayPayPolicyName());

EndProcedure

Procedure AssignAccrualMethod() Export

	Result = GustoIntegrationClientServer.AssignAccrualMethod(False, "");

	YAxUnit.ExpectThat(GustoIntegrationClientServer.AccrualMethods().FindByValue(Result) = Undefined).IsFalse();
	YAxUnit.ExpectThat(GustoIntegrationClientServer.AssignAccrualMethod(True, "")).IsUndefined();

EndProcedure

#EndRegion
