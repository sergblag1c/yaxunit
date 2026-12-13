// Tests of CommonModule.IncomingWebhooks

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests
		.Tag("API, webhooks and data mart")
		.AddTestSuite("Common module IncomingWebhooks. SuccessfulResponse()")
			.AddServerTest("SuccessfulResponse", "SuccessfulResponse(). Code 200 and the text")
	;

EndProcedure

Procedure SuccessfulResponse() Export

	Result = IncomingWebhooks.SuccessfulResponse();

	YAxUnit.ExpectThat(Result.StatusCode).Equal(200);
	YAxUnit.ExpectThat(Result.GetBodyAsString()).Equal("Success");

EndProcedure

#EndRegion
