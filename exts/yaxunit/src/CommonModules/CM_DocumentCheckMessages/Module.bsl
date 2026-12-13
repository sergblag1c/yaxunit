// Tests of CommonModule.DocumentCheckMessages

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests
		.Tag("Banking")
		.AddTestSuite("Common module DocumentCheckMessages. NounWithArticle()")
			.AddServerTest("NounWithArticle_Indefinite", "NounWithArticle(). Noun, text with an indefinite article")
				.WithParameters("account", "an account")
				.WithParameters("company", "a company")
				.WithParameters("hour", "an hour")
				.WithParameters("unit", "a unit")
				.WithParameters(" invoice ", "an invoice")
			.AddServerTest("NounWithArticle_Definite", "NounWithArticle(). Definite article, also capitalized")
		.AddTestSuite("Common module DocumentCheckMessages. Required fields")
			.AddServerTest("CheckUnitsFilling_Lines", "CheckUnitsFilling(). Cancels when a line has no unit")
			.AddServerTest("CheckUnitsFilling_Header", "CheckUnitsFilling(). Checks the unit of the header without a table name")
			.AddServerTest("CheckQuantityFilling", "CheckQuantityFilling(). Quantity, already checked, cancel")
				.WithParameters(0, False, True)
				.WithParameters(5, False, False)
				.WithParameters(0, True, False)
	;

EndProcedure

#Region NounWithArticle

Procedure NounWithArticle_Indefinite(Noun, ExpectedText) Export

	YAxUnit.ExpectThat(DocumentCheckMessages.NounWithArticle(Noun)).Equal(ExpectedText);

EndProcedure

Procedure NounWithArticle_Definite() Export

	YAxUnit.ExpectThat(DocumentCheckMessages.NounWithArticle("account", False)).Equal("the account");
	YAxUnit.ExpectThat(DocumentCheckMessages.NounWithArticle("account", False, True)).Equal("The account");
	YAxUnit.ExpectThat(DocumentCheckMessages.NounWithArticle("account", True, True)).Equal("An account");

EndProcedure

#EndRegion

#Region Requiredfields

Procedure CheckUnitsFilling_Lines() Export

	Data = New Structure("LineItems", New Array);
	Data.LineItems.Add(New Structure("LineNumber, Unit", 1, "ea"));
	Cancel = False;

	DocumentCheckMessages.CheckUnitsFilling(Data, Cancel);
	YAxUnit.ExpectThat(Cancel).IsFalse();

	Data.LineItems.Add(New Structure("LineNumber, Unit", 2, ""));
	DocumentCheckMessages.CheckUnitsFilling(Data, Cancel);
	YAxUnit.ExpectThat(Cancel).IsTrue();

EndProcedure

Procedure CheckUnitsFilling_Header() Export

	Cancel = False;

	DocumentCheckMessages.CheckUnitsFilling(New Structure("Unit", ""), Cancel, "");

	YAxUnit.ExpectThat(Cancel).IsTrue();

EndProcedure

Procedure CheckQuantityFilling(Quantity, AlreadyChecked, ExpectedCancel) Export

	Document = Documents.SalesOrder.CreateDocument();
	Document.LineItems.Add().QtyUM = Quantity;
	Document.AdditionalProperties.Insert("QuantityCheckedBeforeWrite", AlreadyChecked);
	Cancel = False;

	DocumentCheckMessages.CheckQuantityFilling(Document, Cancel);

	YAxUnit.ExpectThat(Cancel).Equal(ExpectedCancel);

EndProcedure

#EndRegion

#EndRegion
