// Tests of CommonModule.ErrorManagementACS

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests
		.Tag("Tenant and platform services")
		.AddTestSuite("Common module ErrorManagementACS. Encoding of messages")
			.AddServerTest("EncodeAndDecode", "EncodeErrorMessageToString() and DecodeErrorMessageFromString(). Restore the message")
			.AddServerTest("Decode_PlainText", "DecodeErrorMessageFromString(). Does not change plain text")
		.AddTestSuite("Common module ErrorManagementACS. Links")
			.AddServerTest("CreateLinkOpenForm", "CreateLinkOpenForm(). Registers the action with the identifier from the link")
			.AddServerTest("CreateLinkOpenForm_Color", "CreateLinkOpenForm(). CURRENT BEHAVIOR: adds a style with a wrong colour when no colour is passed")
			.AddServerTest("CreateLinkGotoURL", "CreateLinkGotoURL(). Presentation, text of the link")
				.WithParameters("Site", "Site")
				.WithParameters("", "https://example.com")
			.AddServerTest("GenerateHrefForAction", "GenerateHrefForAction(). Uses the presentation from the parameters")
		.AddTestSuite("Common module ErrorManagementACS. StringContainsOnlyNumbers()")
			.AddServerTest("StringContainsOnlyNumbers", "StringContainsOnlyNumbers(). Text, result")
				.WithParameters("123", True)
				.WithParameters("12a", False)
				.WithParameters("", False)
	;

EndProcedure

#Region Encodingofmessages

Procedure EncodeAndDecode() Export

	Text = ErrorManagementACS.EncodeErrorMessageToString(New Structure("ErrorCode, ErrorDescription", "E-1", "Test"));

	Result = ErrorManagementACS.DecodeErrorMessageFromString(Text);

	YAxUnit.ExpectThat(ErrorManagementClientServerACS.IsEncodedErrorMessage(Text)).IsTrue();
	YAxUnit.ExpectThat(Result).Property("ErrorCode").Equal("E-1").Property("ErrorDescription").Equal("Test");

EndProcedure

Procedure Decode_PlainText() Export

	YAxUnit.ExpectThat(ErrorManagementACS.DecodeErrorMessageFromString("Test")).Equal("Test");

EndProcedure

#EndRegion

#Region Links

Procedure CreateLinkOpenForm() Export

	Actions = ErrorManagementACS.InitializeRecommendedActions();

	Result = ErrorManagementACS.CreateLinkOpenForm(Actions, "Form.Test", "Open", New Structure("Key", 1));

	YAxUnit.ExpectThat(Actions.HyperlinkActions.Count()).Equal(1);
	For Each Action In Actions.HyperlinkActions Do
		YAxUnit.ExpectThat(Action.Value.Type).Equal("OpenForm");
		YAxUnit.ExpectThat(Action.Value.Parameter).Equal("Form.Test");
		YAxUnit.ExpectThat(Action.Value.AdditionalParameters.Key).Equal(1);
		YAxUnit.ExpectThat(StrFind(Result, Action.Key) > 0).IsTrue();
	EndDo;
	YAxUnit.ExpectThat(StrEndsWith(Result, ">Open</A>")).IsTrue();

EndProcedure

// The call passes the result of the comparison Color = Undefined instead of the colour.
Procedure CreateLinkOpenForm_Color() Export

	Result = ErrorManagementACS.CreateLinkOpenForm(ErrorManagementACS.InitializeRecommendedActions(), "Form.Test", "Open");

	YAxUnit.ExpectThat(StrFind(Result, "style=""color:" + String(True)) > 0).IsTrue();

EndProcedure

Procedure CreateLinkGotoURL(Presentation, ExpectedText) Export

	Result = ErrorManagementACS.CreateLinkGotoURL(ErrorManagementACS.InitializeRecommendedActions(), "https://example.com", Presentation);

	YAxUnit.ExpectThat(StrFind(Result, "href=""https://example.com""") > 0).IsTrue();
	YAxUnit.ExpectThat(StrEndsWith(Result, ">" + ExpectedText + "</A>")).IsTrue();

EndProcedure

Procedure GenerateHrefForAction() Export

	Result = ErrorManagementACS.GenerateHrefForAction("id1", "{""Presentation"":""Open""}");

	YAxUnit.ExpectThat(Result).Equal("<A id=""id1"" href="""">Open</A>");

EndProcedure

#EndRegion

#Region StringContainsOnlyNumbers

Procedure StringContainsOnlyNumbers(Text, ExpectedResult) Export

	YAxUnit.ExpectThat(ErrorManagementACS.StringContainsOnlyNumbers(Text)).Equal(ExpectedResult);

EndProcedure

#EndRegion

#EndRegion
