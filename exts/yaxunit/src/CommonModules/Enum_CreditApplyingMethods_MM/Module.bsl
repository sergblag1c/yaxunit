// Tests of the manager module of Enum.CreditApplyingMethods

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests
		.Tag("Sales")
		.AddTestSuite("Enumeration CreditApplyingMethods. GetAvailableMethods()")
			.AddServerTest("GetAvailableMethods", "GetAvailableMethods(). Extended mode, number of methods")
				.WithParameters(True, 3)
				.WithParameters(False, 4)
	;

EndProcedure

Procedure GetAvailableMethods(ExtendedMode, ExpectedCount) Export

	Result = Enums.CreditApplyingMethods.GetAvailableMethods(Type("DocumentRef.SalesInvoice"), ExtendedMode);

	YAxUnit.ExpectThat(Result.Count()).Equal(ExpectedCount);
	YAxUnit.ExpectThat(Result.FindByValue("Options") = Undefined).Equal(ExtendedMode);

EndProcedure

#EndRegion
