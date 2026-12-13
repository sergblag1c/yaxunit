// Tests of CommonModule.JWT

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests
		.Tag("Common utilities")
		.AddTestSuite("Common module JWT. All methods")
			.AddServerTest("EncodeAndDecode", "Encode() and Decode(). Restore the data")
			.AddServerTest("Decode_WrongKey", "Decode(). Raises an exception for a wrong key, reads data without verification")
			.AddServerTest("Decode_WrongFormat", "Decode(). Raises an exception when the token does not have three parts")
			.AddServerTest("JSON", "ComposeJSON() and ParseJSON(). Convert a structure, empty values")
	;

EndProcedure

Procedure EncodeAndDecode() Export

	Token = JWT.Encode("secret", New Structure("user, level", "John", 5));

	Result = JWT.Decode(Token, "secret");

	YAxUnit.ExpectThat(StrSplit(Token, ".").Count()).Equal(3);
	YAxUnit.ExpectThat(Result).Property("user").Equal("John").Property("level").Equal(5);

EndProcedure

Procedure Decode_WrongKey() Export

	Token = JWT.Encode("secret", New Structure("user", "John"));

	YAxUnit.ExpectThat(JWT).Method("Decode").Parameter(Token).Parameter("other").ThrowsException("Invalid signature");
	YAxUnit.ExpectThat(JWT.Decode(Token, "other", False).user).Equal("John");

EndProcedure

Procedure Decode_WrongFormat() Export

	YAxUnit.ExpectThat(JWT).Method("Decode").Parameter("a.b").Parameter("secret").ThrowsException("3 delimited by dot parts");

EndProcedure

Procedure JSON() Export

	YAxUnit.ExpectThat(JWT.ComposeJSON(New Structure("a", 1))).Equal("{""a"":1}");
	YAxUnit.ExpectThat(JWT.ComposeJSON(Undefined)).Equal("");
	YAxUnit.ExpectThat(JWT.ParseJSON("{""a"":1}").a).Equal(1);
	YAxUnit.ExpectThat(JWT.ParseJSON("")).IsUndefined();

EndProcedure

#EndRegion
