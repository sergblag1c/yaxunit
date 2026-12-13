// Tests of CommonModule.PrintFormCustomizationToolServerCall

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests
		.Tag("Print forms and email")
		.AddTestSuite("Common module PrintFormCustomizationToolServerCall. TemplateType()")
			.AddServerTest("TemplateType", "TemplateType(). Template, type")
				.WithParameters("CommonTemplate.PF_MXL_Invoice", "MXL")
				.WithParameters("CommonTemplate.PF_DOC_Invoice", "DOC")
				.WithParameters("CommonTemplate.PF_ODT_Invoice", "ODT")
				.WithParameters("CommonTemplate.Invoice", Undefined)
	;

EndProcedure

Procedure TemplateType(TemplateName, ExpectedType) Export

	YAxUnit.ExpectThat(PrintFormCustomizationToolServerCall.TemplateType(TemplateName)).Equal(ExpectedType);

EndProcedure

#EndRegion
