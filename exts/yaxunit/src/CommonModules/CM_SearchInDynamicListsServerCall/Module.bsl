// Tests of CommonModule.SearchInDynamicListsServerCall

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests
		.Tag("Administration and access")
		.AddTestSuite("Common module SearchInDynamicListsServerCall. EscapeQueryLikeSpecialSymbols()")
			.AddServerTest("EscapeQueryLikeSpecialSymbols", "EscapeQueryLikeSpecialSymbols(). Text, text for the query")
				.WithParameters("abc", "abc")
				.WithParameters("10%_a", "10\%\_a")
				.WithParameters("a\b", "a\\b")
				.WithParameters("[a-b]^", "\[a-b\]\^")
				.WithParameters("5""", "5""""")
	;

EndProcedure

Procedure EscapeQueryLikeSpecialSymbols(Text, ExpectedText) Export

	YAxUnit.ExpectThat(SearchInDynamicListsServerCall.EscapeQueryLikeSpecialSymbols(Text)).Equal(ExpectedText);

EndProcedure

#EndRegion
