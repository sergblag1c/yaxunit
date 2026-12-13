// Tests of the manager module of Catalog.TemplateTypes

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests
		.Tag("Print forms and email")
		.AddTestSuite("Catalog TemplateTypes. PredefinedItemsDescription()")
			.AddServerTest("PredefinedItemsDescription", "PredefinedItemsDescription(). Every item has a placement of two levels")
	;

EndProcedure

Procedure PredefinedItemsDescription() Export

	For Each Item In Catalogs.TemplateTypes.PredefinedItemsDescription() Do
		YAxUnit.ExpectThat(StrSplit(Item.Value.Placement, "/").Count(), Item.Key).Equal(2);
	EndDo;

EndProcedure

#EndRegion
