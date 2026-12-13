// Tests of the manager module of DataProcessor.CloudPayroll

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests
		.Tag("Payroll")
		.AddTestSuite("Data processor CloudPayroll. IsReadOnlyAccess()")
			.AddServerTest("IsReadOnlyAccess_RolesExist", "IsReadOnlyAccess(). Every flow section except contractor payments has a role")
			.AddServerTest("IsReadOnlyAccess_ContractorPayments", "IsReadOnlyAccess(). CURRENT BEHAVIOR: fails for contractor payments")
			.AddServerTest("IsReadOnlyAccess_Unknown", "IsReadOnlyAccess(). Raises an exception for an unknown section")
	;

EndProcedure

Procedure IsReadOnlyAccess_RolesExist() Export

	For Each Section In GustoIntegrationClientServer.GetFlowSectionCommandMapping() Do
		If Section.Key = "contractor_payments" Then
			Continue;
		EndIf;
		Result = DataProcessors.CloudPayroll.IsReadOnlyAccess(Section.Key);
		YAxUnit.ExpectThat(TypeOf(Result) = Type("Boolean"), Section.Key).IsTrue();
	EndDo;

EndProcedure

// The section is in the mapping, but there is no role UseCloudPayrollOpenFlowContractorPayments.
Procedure IsReadOnlyAccess_ContractorPayments() Export

	YAxUnit.ExpectThat(DataProcessors.CloudPayroll)
		.Method("IsReadOnlyAccess").Parameter("contractor_payments")
		.ThrowsException("role is not found");

EndProcedure

Procedure IsReadOnlyAccess_Unknown() Export

	YAxUnit.ExpectThat(DataProcessors.CloudPayroll)
		.Method("IsReadOnlyAccess").Parameter("unknown")
		.ThrowsException("role is not found");

EndProcedure

#EndRegion
