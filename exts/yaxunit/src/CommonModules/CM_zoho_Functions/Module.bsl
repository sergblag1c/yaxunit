// Tests of CommonModule.zoho_Functions

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests
		.Tag("Third-party integrations")
		.AddTestSuite("Common module zoho_Functions. All methods")
			.AddServerTest("ZohoJSONParser", "ZohoJSONParser(). Map of fields with an array of lines")
			.AddServerTest("Zoho_XMLEncoding", "Zoho_XMLEncoding(). Text, encoded text")
				.WithParameters("abc", "abc")
				.WithParameters("a&b", "a%26amp;b")
				.WithParameters("a<b", "a%26lt;b")
				.WithParameters("100%", "100%25")
				.WithParameters("a/b?c", "a%2Fb%3Fc")
	;

EndProcedure

Procedure ZohoJSONParser() Export

	Line = New Array;
	Line.Add(New Structure("val, content", "Product", "Item"));
	Products = New Array;
	Products.Add(New Structure("FL", Line));
	Fields = New Array;
	Fields.Add(New Structure("val, content", "Subject", "Order 1"));
	Fields.Add(New Structure("val, product", "Product Details", Products));

	Result = zoho_Functions.ZohoJSONParser(Fields);

	YAxUnit.ExpectThat(Result["Subject"]).Equal("Order 1");
	YAxUnit.ExpectThat(Result["Product Details"].Count()).Equal(1);
	YAxUnit.ExpectThat(Result["Product Details"][0]["Product"]).Equal("Item");

EndProcedure

Procedure Zoho_XMLEncoding(Text, ExpectedText) Export

	YAxUnit.ExpectThat(zoho_Functions.Zoho_XMLEncoding(Text)).Equal(ExpectedText);

EndProcedure

#EndRegion
