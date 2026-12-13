// Tests of CommonModule.IntegrationApplications

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests
		.Tag("Third-party integrations")
		.AddTestSuite("Common module IntegrationApplications. JSONFormatIsValid()")
			.AddServerTest("JSONFormatIsValid", "JSONFormatIsValid(). Event, result")
				.WithParameters("create", True)
				.WithParameters("CREATE", True)
				.WithParameters("other", False)
				.WithParameters(5, False)
			.AddServerTest("JSONFormatIsValid_RequiredKey", "JSONFormatIsValid(). False without a required key")
			.AddServerTest("JSONFormatIsValid_Length", "JSONFormatIsValid(). Limits from 2 to 5: text, result")
				.WithParameters("ABC", True)
				.WithParameters("A", False)
				.WithParameters("ABCDEF", False)
			.AddServerTest("JSONFormatIsValid_LengthLimits", "JSONFormatIsValid(). CURRENT BEHAVIOR: does not accept the minimal and the maximal length")
				.WithParameters("AB")
				.WithParameters("ABCDE")
		.AddTestSuite("Common module IntegrationApplications. Other methods")
			.AddServerTest("URLsAreCorrect", "URLsAreCorrect(). Address, result")
				.WithParameters("https://example.com/hook", True)
				.WithParameters(" HTTPS://example.com ", True)
				.WithParameters("http://example.com", False)
				.WithParameters("https://example.com#part", False)
			.AddServerTest("AddError", "AddError(). Adds a description of the error by its code")
			.AddServerTest("GetErrorResponse", "GetErrorResponse(). Response with the error in JSON")
			.AddServerTest("GetErrorResponse_UnknownCode", "GetErrorResponse(). Raises an exception for an unknown code")
			.AddServerTest("GetSuccessfulResponse", "GetSuccessfulResponse(). Code 200 and the message")
	;

EndProcedure

#Region JSONFormatIsValid

Procedure JSONFormatIsValid(Event, ExpectedResult) Export

	Details = "";

	Result = IntegrationApplications.JSONFormatIsValid(New Structure("Event", Event), NewSpecification(), Details);

	YAxUnit.ExpectThat(Result).Equal(ExpectedResult);
	YAxUnit.ExpectThat(IsBlankString(Details)).Equal(ExpectedResult);

EndProcedure

Procedure JSONFormatIsValid_RequiredKey() Export

	Details = "";

	YAxUnit.ExpectThat(IntegrationApplications.JSONFormatIsValid(New Structure("Other", 1), NewSpecification(), Details)).IsFalse();
	YAxUnit.ExpectThat(StrFind(Details, "Event") > 0).IsTrue();

EndProcedure

Procedure JSONFormatIsValid_Length(Text, ExpectedResult) Export

	Data = New Structure("Event, Name", "create", Text);

	YAxUnit.ExpectThat(IntegrationApplications.JSONFormatIsValid(Data, NewSpecification())).Equal(ExpectedResult);

EndProcedure

// The length is compared with >= and <=, so the limits themselves are not allowed.
Procedure JSONFormatIsValid_LengthLimits(Text) Export

	Data = New Structure("Event, Name", "create", Text);

	YAxUnit.ExpectThat(IntegrationApplications.JSONFormatIsValid(Data, NewSpecification())).IsFalse();

EndProcedure

#EndRegion

#Region Othermethods

Procedure URLsAreCorrect(URL, ExpectedResult) Export

	Data = New Structure("Webhooks", New Array);
	Data.Webhooks.Add(New Structure("URL, DataType, Event", URL, "Invoice", "create"));
	Details = "";

	YAxUnit.ExpectThat(IntegrationApplications.URLsAreCorrect(Data, Undefined, Details)).Equal(ExpectedResult);
	YAxUnit.ExpectThat(IsBlankString(Details)).Equal(ExpectedResult);

EndProcedure

Procedure AddError() Export

	Errors = New Array;

	IntegrationApplications.AddError(Errors, 1010, " Details ");

	YAxUnit.ExpectThat(Errors.Count()).Equal(1);
	YAxUnit.ExpectThat(StrEndsWith(Errors[0].Code, "-1010")).IsTrue();
	YAxUnit.ExpectThat(Errors[0].Description).Equal("Universal JSON message parse error");
	YAxUnit.ExpectThat(Errors[0].Details).Equal("Details");

EndProcedure

Procedure GetErrorResponse() Export

	Response = IntegrationApplications.GetErrorResponse(102, "Details", 422);
	Body     = GeneralFunctions.DecodeJSON(Response.GetBodyAsString());

	YAxUnit.ExpectThat(Response.StatusCode).Equal(422);
	YAxUnit.ExpectThat(Body.success).IsFalse();
	YAxUnit.ExpectThat(Body.errors[0].Details).Equal("Details");

EndProcedure

Procedure GetErrorResponse_UnknownCode() Export

	YAxUnit.ExpectThat(IntegrationApplications).Method("GetErrorResponse").Parameter(999).ThrowsException("Unknown error code");

EndProcedure

Procedure GetSuccessfulResponse() Export

	Response = IntegrationApplications.GetSuccessfulResponse("Done");
	Body     = GeneralFunctions.DecodeJSON(Response.GetBodyAsString());

	YAxUnit.ExpectThat(Response.StatusCode).Equal(200);
	YAxUnit.ExpectThat(Body.success).IsTrue();
	YAxUnit.ExpectThat(Body.message).Equal("Done");

EndProcedure

#EndRegion

#EndRegion

#Region Private

// The key Event is required and has two values, the length of Name is limited.
Function NewSpecification()

	Properties = New Structure;
	Properties.Insert("Event", New Structure("Type, Enum", Type("String"), StrSplit("create,update", ",")));
	Properties.Insert("Name",  New Structure("Type, minLength, maxLength", Type("String"), 2, 5));

	Return New Structure("Required, Properties", StrSplit("Event", ","), Properties);

EndFunction

#EndRegion
