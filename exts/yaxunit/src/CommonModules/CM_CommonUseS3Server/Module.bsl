// Tests of CommonModule.CommonUseS3Server

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests
		.Tag("Tenant and platform services")
		.AddTestSuite("Common module CommonUseS3Server. RemoveNonsecureResponseFields()")
			.AddServerTest("RemoveNonsecureResponseFields", "RemoveNonsecureResponseFields(). Keeps only the code and the message")
			.AddServerTest("RemoveNonsecureResponseFields_NotXML", "RemoveNonsecureResponseFields(). Does not change a value that is not XML")
	;

EndProcedure

Procedure RemoveNonsecureResponseFields() Export

	Result = CommonUseS3Server.RemoveNonsecureResponseFields(
		"<Error><Code>NoSuchKey</Code><Message>Not found</Message><Resource>secret-name</Resource></Error>");

	YAxUnit.ExpectThat(StrFind(Result, "NoSuchKey") > 0).IsTrue();
	YAxUnit.ExpectThat(StrFind(Result, "Not found") > 0).IsTrue();
	YAxUnit.ExpectThat(StrFind(Result, "secret-name")).Equal(0);

EndProcedure

Procedure RemoveNonsecureResponseFields_NotXML() Export

	YAxUnit.ExpectThat(CommonUseS3Server.RemoveNonsecureResponseFields("Plain text")).Equal("Plain text");
	YAxUnit.ExpectThat(CommonUseS3Server.RemoveNonsecureResponseFields(Undefined)).IsUndefined();

EndProcedure

#EndRegion
