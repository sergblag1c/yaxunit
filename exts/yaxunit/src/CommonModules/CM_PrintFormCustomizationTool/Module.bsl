// Tests of CommonModule.PrintFormCustomizationTool

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests
		.Tag("Print forms and email")
		.AddTestSuite("Common module PrintFormCustomizationTool. Custom fields")
			.AddServerTest("AddCustomField", "AddCustomField(). Adds a row to the table of custom fields")
	;

EndProcedure

Procedure AddCustomField() Export

	Table = PrintFormCustomizationTool.GetCustomFieldsTableDescription();

	Result = PrintFormCustomizationTool.AddCustomField(Table, "Total", "Total amount", "Header", "Amount", 2, "LineItems");

	YAxUnit.ExpectThat(Table.Count()).Equal(1);
	YAxUnit.ExpectThat(Result.Field).Equal("Total");
	YAxUnit.ExpectThat(Result.Title).Equal("Total amount");
	YAxUnit.ExpectThat(Result.Place).Equal("Header");
	YAxUnit.ExpectThat(Result.CalcFields).Equal("Amount");
	YAxUnit.ExpectThat(Result.Group).Equal(2);
	YAxUnit.ExpectThat(Result.Table).Equal("LineItems");
	YAxUnit.ExpectThat(Result.CustomQuery).Equal("");

EndProcedure

#EndRegion
