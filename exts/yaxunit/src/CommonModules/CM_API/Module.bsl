// Tests of CommonModule.API

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests
		.Tag("API, webhooks and data mart")
		.AddTestSuite("Common module API. Conversion of values")
			.AddServerTest("ConvertNumberValue", "ConvertNumberValue(). Value, converted, number")
				.WithParameters(5, True, 5)
				.WithParameters("5.5", True, 5.5)
				.WithParameters("ABC", False, Undefined)
			.AddServerTest("ConvertBooleanValue", "ConvertBooleanValue(). Value, converted, result")
				.WithParameters(True, True, True)
				.WithParameters(0, True, False)
				.WithParameters("ABC", False, Undefined)
			.AddServerTest("ConvertDataValue", "ConvertDataValue(). Value, converted, date")
				.WithParameters('20240115', True, '20240115')
				.WithParameters("2024-01-15t10:30:00", True, '20240115103000')
				.WithParameters("ABC", False, Undefined)
			.AddServerTest("CheckNumber", "CheckNumber(). Text, digits only")
				.WithParameters("123", True)
				.WithParameters("12.3", False)
				.WithParameters("12a", False)
		.AddTestSuite("Common module API. JSON and headers")
			.AddServerTest("GetStructureFromJSON", "GetStructureFromJSON() and JSONFromString(). Undefined for wrong JSON")
			.AddServerTest("JSONFromString_Dates", "JSONFromString(). Converts the listed properties to dates")
			.AddServerTest("GetHeaderValue", "GetHeaderValue(). Ignores the case of the name")
		.AddTestSuite("Common module API. Response")
			.AddServerTest("GetErrorStructure", "GetErrorStructure(). Text, text in the response")
				.WithParameters("Wrong value", "Wrong value.")
				.WithParameters(" Wrong value. ", "Wrong value.")
				.WithParameters("", "")
			.AddServerTest("AddError", "AddError(). Adds the error to the list of errors")
			.AddServerTest("AddError_NoErrorsProperty", "AddError(). CURRENT BEHAVIOR: fails when the structure has no Errors yet")
			.AddServerTest("AddPagination", "AddPagination(). Copies the parameters and adds the total")
			.AddServerTest("GetStructureFromObjectVersion", "GetStructureFromObjectVersion(). Selects the fields of one property")
	;

EndProcedure

#Region Conversionofvalues

Procedure ConvertNumberValue(Value, ExpectedResult, ExpectedNumber) Export

	Number = Undefined;

	YAxUnit.ExpectThat(API.ConvertNumberValue(Value, Number)).Equal(ExpectedResult);
	YAxUnit.ExpectThat(Number).Equal(ExpectedNumber);

EndProcedure

Procedure ConvertBooleanValue(Value, ExpectedResult, ExpectedValue) Export

	Result = Undefined;

	YAxUnit.ExpectThat(API.ConvertBooleanValue(Value, Result)).Equal(ExpectedResult);
	YAxUnit.ExpectThat(Result).Equal(ExpectedValue);

EndProcedure

Procedure ConvertDataValue(Value, ExpectedResult, ExpectedDate) Export

	Date = Undefined;

	YAxUnit.ExpectThat(API.ConvertDataValue(Value, Date)).Equal(ExpectedResult);
	YAxUnit.ExpectThat(Date).Equal(ExpectedDate);

EndProcedure

Procedure CheckNumber(Text, ExpectedResult) Export

	YAxUnit.ExpectThat(API.CheckNumber(Text)).Equal(ExpectedResult);

EndProcedure

#EndRegion

#Region JSONandheaders

Procedure GetStructureFromJSON() Export

	YAxUnit.ExpectThat(API.GetStructureFromJSON("{""a"":1}").a).Equal(1);
	YAxUnit.ExpectThat(API.GetStructureFromJSON("{a")).IsUndefined();
	YAxUnit.ExpectThat(API.JSONFromString("{a")).IsUndefined();

EndProcedure

Procedure JSONFromString_Dates() Export

	Result = API.JSONFromString("{""date"":""2024-01-15T10:30:00"",""text"":""2024-01-15T10:30:00""}", "date");

	YAxUnit.ExpectThat(Result.date).Equal('20240115103000');
	YAxUnit.ExpectThat(Result.text).Equal("2024-01-15T10:30:00");

EndProcedure

Procedure GetHeaderValue() Export

	Headers = New Map;
	Headers.Insert("Content-Type", "application/json");

	YAxUnit.ExpectThat(API.GetHeaderValue(Headers, "content-type")).Equal("application/json");
	YAxUnit.ExpectThat(API.GetHeaderValue(Headers, "accept")).IsUndefined();

EndProcedure

#EndRegion

#Region Response

Procedure GetErrorStructure(Text, ExpectedText) Export

	Result = API.GetErrorStructure("API-1", Text);

	YAxUnit.ExpectThat(Result["Code"]).Equal("API-1");
	YAxUnit.ExpectThat(Result["TechnicalDescription"]).Equal(ExpectedText);

EndProcedure

Procedure AddError() Export

	Alerts = API.GetAllertsStructure();

	API.AddError(Alerts, "API-1", "Wrong value");

	YAxUnit.ExpectThat(Alerts.Errors.Count()).Equal(1);
	YAxUnit.ExpectThat(Alerts.Errors[0]["Code"]).Equal("API-1");

EndProcedure

// The method checks and creates the property Error, but adds the error to Errors.
Procedure AddError_NoErrorsProperty() Export

	YAxUnit.ExpectThat(API)
		.Method("AddError").Parameter(New Structure).Parameter("API-1").Parameter("Wrong value")
		.ThrowsException("Errors");

EndProcedure

Procedure AddPagination() Export

	Response = New Structure;

	API.AddPagination(Response, 25, New Structure("Start, Limit, Other", 10, 5, 1));

	YAxUnit.ExpectThat(Response.Pagination.Count()).Equal(3);
	YAxUnit.ExpectThat(Response.Pagination)
		.Property("Start").Equal(10)
		.Property("Limit").Equal(5)
		.Property("Total").Equal(25);

EndProcedure

Procedure GetStructureFromObjectVersion() Export

	Version = New Map;
	Version.Insert(API.WebhookAdditionalPropertyName() + "_Company_Code", "A1");
	Version.Insert(API.WebhookAdditionalPropertyName() + "_Project_Code", "B1");
	Version.Insert("Company", "Other");

	Result = API.GetStructureFromObjectVersion(Version, "Company");

	YAxUnit.ExpectThat(Result.Count()).Equal(1);
	YAxUnit.ExpectThat(Result.Code).Equal("A1");

EndProcedure

#EndRegion

#EndRegion
