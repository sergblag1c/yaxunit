// Tests of CommonModule.UsersACS

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests
		.Tag("Administration and access")
		.AddTestSuite("Common module UsersACS. GetExternalAccountantStatusEnumValue()")
			.AddServerTest("GetExternalAccountantStatusEnumValue", "GetExternalAccountantStatusEnumValue(). Status, enumeration value")
				.WithParameters(1, "Verified")
				.WithParameters("2", "Pending")
				.WithParameters(3, "Rejected")
			.AddServerTest("GetExternalAccountantStatusEnumValue_Other", "GetExternalAccountantStatusEnumValue(). Empty for zero, Undefined for an unknown number")
			.AddServerTest("GetExternalAccountantStatusEnumValue_WrongType", "GetExternalAccountantStatusEnumValue(). CURRENT BEHAVIOR: fails for Undefined instead of returning an empty value")
	;

EndProcedure

Procedure GetExternalAccountantStatusEnumValue(Status, ExpectedName) Export

	YAxUnit.ExpectThat(UsersACS.GetExternalAccountantStatusEnumValue(Status)).Equal(Enums.ExternalAccountantStatus[ExpectedName]);

EndProcedure

Procedure GetExternalAccountantStatusEnumValue_Other() Export

	YAxUnit.ExpectThat(UsersACS.GetExternalAccountantStatusEnumValue(0)).Equal(Enums.ExternalAccountantStatus.EmptyRef());
	YAxUnit.ExpectThat(UsersACS.GetExternalAccountantStatusEnumValue(9)).IsUndefined();

EndProcedure

// The type is taken from the text "StatusValue", not from the parameter, so the check of the type never works.
Procedure GetExternalAccountantStatusEnumValue_WrongType() Export

	YAxUnit.ExpectThat(UsersACS)
		.Method("GetExternalAccountantStatusEnumValue").Parameter(Undefined)
		.ThrowsException("Numeric");

EndProcedure

#EndRegion
