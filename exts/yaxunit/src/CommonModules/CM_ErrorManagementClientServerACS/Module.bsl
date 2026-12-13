// Tests of CommonModule.ErrorManagementClientServerACS

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests
		.Tag("Tenant and platform services")
		.AddTestSuite("Common module ErrorManagementClientServerACS. AddError()")
			.AddServerTest("AddError", "AddError(). Numbers the errors of one batch")
			.AddServerTest("AddError_AdditionalParameters", "AddError(). Known keys go to the error, other keys to its parameters")
		.AddTestSuite("Common module ErrorManagementClientServerACS. Other methods")
			.AddServerTest("AddErrorField", "AddErrorField(). Adds a field with a hint")
			.AddServerTest("IsEncodedErrorMessage", "IsEncodedErrorMessage(). Checks the header of the message")
	;

EndProcedure

#Region AddError

Procedure AddError() Export

	Errors = ErrorManagementClientServerACS.InitializeErrorCollection();

	ErrorManagementClientServerACS.AddError(Errors, "First", "E-1");
	ErrorManagementClientServerACS.AddError(Errors, "Second", "E-2", "Do it again");

	YAxUnit.ExpectThat(Errors.Count()).Equal(2);
	YAxUnit.ExpectThat(Errors[0]).Property("MessageNumber").Equal(1).Property("ErrorCode").Equal("E-1");
	YAxUnit.ExpectThat(Errors[1])
		.Property("MessageNumber").Equal(2)
		.Property("ErrorDescription").Equal("Second")
		.Property("RecommendedAction").Equal("Do it again");
	YAxUnit.ExpectThat(Errors[1].BatchID).Equal(Errors[0].BatchID);

EndProcedure

Procedure AddError_AdditionalParameters() Export

	Errors     = ErrorManagementClientServerACS.InitializeErrorCollection();
	Parameters = New Structure("Field, DataPath, WriteToLog, Other", "Company", "Object", False, 5);

	ErrorManagementClientServerACS.AddError(Errors, "First", "E-1", Parameters);

	YAxUnit.ExpectThat(Errors[0])
		.Property("Field").Equal("Company")
		.Property("DataPath").Equal("Object")
		.Property("WriteToLog").IsFalse();
	YAxUnit.ExpectThat(Errors[0].AdditionalParameters.Count()).Equal(1);
	YAxUnit.ExpectThat(Errors[0].AdditionalParameters.Other).Equal(5);

EndProcedure

#EndRegion

#Region Othermethods

Procedure AddErrorField() Export

	Fields = New Array;

	ErrorManagementClientServerACS.AddErrorField(Fields, "Company", "Select a company");

	YAxUnit.ExpectThat(Fields.Count()).Equal(1);
	YAxUnit.ExpectThat(Fields[0]).Property("Name").Equal("Company").Property("HintText").Equal("Select a company");

EndProcedure

Procedure IsEncodedErrorMessage() Export

	Header = ErrorManagementClientServerACS.EncodedErrorMessageHeader();

	YAxUnit.ExpectThat(ErrorManagementClientServerACS.IsEncodedErrorMessage(Header + "data")).IsTrue();
	YAxUnit.ExpectThat(ErrorManagementClientServerACS.IsEncodedErrorMessage("data")).IsFalse();

EndProcedure

#EndRegion

#EndRegion
