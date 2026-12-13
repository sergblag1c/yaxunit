// Tests of CommonModule.CustomizationHandlers

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests
		.Tag("Customizations and extensions")
		.AddTestSuite("Common module CustomizationHandlers. MatchURLTemplate()")
			.AddServerTest("MatchURLTemplate", "MatchURLTemplate(). Address, templates, matched template")
				.WithParameters("/orders/5", "/orders/{id},/items/{id}", "/orders/{id}")
				.WithParameters("/orders/new", "/orders/{id},/orders/new", "/orders/new")
				.WithParameters("/orders/5/lines", "/orders/*", "/orders/*")
				.WithParameters("/orders", "orders/", "/orders")
				.WithParameters("/orders/5", "/orders,/items/{id}", Undefined)
				.WithParameters("/Orders/5", "/orders/{id}", Undefined)
				.WithParameters("/a/b", "/{id}/{id}", Undefined)
	;

EndProcedure

Procedure MatchURLTemplate(URL, Templates, ExpectedTemplate) Export

	YAxUnit.ExpectThat(CustomizationHandlers.MatchURLTemplate(URL, StrSplit(Templates, ","))).Equal(ExpectedTemplate);

EndProcedure

#EndRegion
