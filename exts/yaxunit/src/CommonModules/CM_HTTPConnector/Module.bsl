// Tests of CommonModule.HTTPConnector
//
// Only methods that do not connect to a server are tested here.

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests
		.Tag("Common utilities")
		.AddTestSuite("Common module HTTPConnector. ParseURL()")
			.AddServerTest("ParseURL_Full", "ParseURL(). All parts of an address")
			.AddServerTest("ParseURL_Short", "ParseURL(). Default values for a host without other parts")
		.AddTestSuite("Common module HTTPConnector. Conversions")
			.AddServerTest("JSON", "ObjectToJson() and JsonToObject(). Restore the value as a map")
			.AddServerTest("HTTPStatusCodePresentation", "HTTPStatusCodePresentation(). Contains the code")
			.AddServerTest("DateFromString", "DateFromString(). Text, date")
				.WithParameters("20240115103000", '20240115103000')
				.WithParameters("wrong", '00010101')
			.AddServerTest("DateFromStringRFC7231", "DateFromStringRFC7231(). Text, date")
				.WithParameters("Mon, 15 Jan 2024 10:30:00 GMT", '20240115103000')
				.WithParameters("Mon, 15 Xxx 2024 10:30:00 GMT", '00010101')
	;

EndProcedure

#Region ParseURL

Procedure ParseURL_Full() Export

	Result = HTTPConnector.ParseURL("https://user:secret@example.com:8080/path/file?x=1&y=a%20b&x=2#part");

	YAxUnit.ExpectThat(Result)
		.Property("Scheme").Equal("https")
		.Property("Host").Equal("example.com")
		.Property("Port").Equal(8080)
		.Property("Path").Equal("/path/file")
		.Property("Fragment").Equal("part");
	YAxUnit.ExpectThat(Result.Authentication).Property("User").Equal("user").Property("Password").Equal("secret");
	YAxUnit.ExpectThat(Result.RequestParameters["y"]).Equal("a b");
	YAxUnit.ExpectThat(StrConcat(Result.RequestParameters["x"], ",")).Equal("1,2");

EndProcedure

Procedure ParseURL_Short() Export

	YAxUnit.ExpectThat(HTTPConnector.ParseURL("example.com"))
		.Property("Scheme").Equal("http")
		.Property("Host").Equal("example.com")
		.Property("Port").Equal(0)
		.Property("Path").Equal("/")
		.Property("Fragment").Equal("");

EndProcedure

#EndRegion

#Region Conversions

Procedure JSON() Export

	Result = HTTPConnector.JsonToObject(HTTPConnector.ObjectToJson(New Structure("number, text", 5, "A")));

	YAxUnit.ExpectThat(Result["number"]).Equal(5);
	YAxUnit.ExpectThat(Result["text"]).Equal("A");

EndProcedure

Procedure HTTPStatusCodePresentation() Export

	YAxUnit.ExpectThat(StrStartsWith(HTTPConnector.HTTPStatusCodePresentation(404), "404: ")).IsTrue();

EndProcedure

Procedure DateFromString(Text, ExpectedDate) Export

	YAxUnit.ExpectThat(HTTPConnector.DateFromString(Text)).Equal(ExpectedDate);

EndProcedure

Procedure DateFromStringRFC7231(Text, ExpectedDate) Export

	YAxUnit.ExpectThat(HTTPConnector.DateFromStringRFC7231(Text)).Equal(ExpectedDate);

EndProcedure

#EndRegion

#EndRegion
