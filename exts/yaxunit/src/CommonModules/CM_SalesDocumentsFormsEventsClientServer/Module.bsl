// Tests of CommonModule.SalesDocumentsFormsEventsClientServer

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests
		.Tag("Sales")
		.AddTestSuite("Common module SalesDocumentsFormsEventsClientServer. ClearAttributesOnCopy()")
			.AddServerTest("ClearAttributesOnCopy", "ClearAttributesOnCopy(). Clears the listed attributes of the header and of the lines")
	;

EndProcedure

Procedure ClearAttributesOnCopy() Export

	Object = New Structure("Number, Memo, LineItems", "15", "Memo", New Array);
	Object.LineItems.Add(New Structure("Order, Quantity", "Order 1", 5));
	Form = New Structure("Object", Object);

	SalesDocumentsFormsEventsClientServer.ClearAttributesOnCopy(Form, New Structure("Object, LineItems", "Number", "Order"));

	YAxUnit.ExpectThat(Object.Number).IsUndefined();
	YAxUnit.ExpectThat(Object.Memo).Equal("Memo");
	YAxUnit.ExpectThat(Object.LineItems[0].Order).IsUndefined();
	YAxUnit.ExpectThat(Object.LineItems[0].Quantity).Equal(5);

EndProcedure

#EndRegion
