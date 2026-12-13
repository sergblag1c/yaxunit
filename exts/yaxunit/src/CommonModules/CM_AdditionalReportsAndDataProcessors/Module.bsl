// Tests of CommonModule.AdditionalReportsAndDataProcessors

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests
		.Tag("Customizations and extensions")
		.AddTestSuite("Common module AdditionalReportsAndDataProcessors. Kinds of data processors")
			.AddServerTest("KindConversion", "KindToString(), GetDataProcessorKindByKindStringPresentation() and IsGlobalDataProcessor(). Kind, is global")
				.WithParameters("ObjectFilling", False)
				.WithParameters("Report", False)
				.WithParameters("PrintForm", False)
				.WithParameters("RelatedObjectCreation", False)
				.WithParameters("AdditionalDataProcessor", True)
				.WithParameters("AdditionalReport", True)
	;

EndProcedure

Procedure KindConversion(KindName, ExpectedIsGlobal) Export

	Kind = Enums.AdditionalReportAndDataProcessorKinds[KindName];

	Name = AdditionalReportsAndDataProcessors.KindToString(Kind);

	YAxUnit.ExpectThat(Name).Equal(KindName);
	YAxUnit.ExpectThat(AdditionalReportsAndDataProcessors.GetDataProcessorKindByKindStringPresentation(Name)).Equal(Kind);
	YAxUnit.ExpectThat(AdditionalReportsAndDataProcessors.IsGlobalDataProcessor(Kind)).Equal(ExpectedIsGlobal);

EndProcedure

#EndRegion
