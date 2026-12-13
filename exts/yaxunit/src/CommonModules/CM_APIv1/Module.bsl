// Tests of CommonModule.APIv1

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests
		.Tag("API, webhooks and data mart")
		.AddTestSuite("Common module APIv1. DecodeJSON()")
			.AddServerTest("DecodeJSON", "DecodeJSON(). Converts dates of an invoice")
	;

EndProcedure

Procedure DecodeJSON() Export

	Result = APIv1.DecodeJSON("{""Date"":""2024-01-15T10:30:00"",""Number"":""15""}");

	YAxUnit.ExpectThat(Result.Date).Equal('20240115103000');
	YAxUnit.ExpectThat(Result.Number).Equal("15");

EndProcedure

#EndRegion
