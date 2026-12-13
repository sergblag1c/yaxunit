// Tests of CommonModule.BackorderingClientServer

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests
		.Tag("Sales")
		.AddTestSuite("Common module BackorderingClientServer. GetLineItemsBackorderQuantity()")
			.AddServerTest("GetLineItemsBackorderQuantity", "GetLineItemsBackorderQuantity(). Subtracts all lines of the product, takes the edited quantity of the current line")
			.AddServerTest("GetLineItemsBackorderQuantity_OneLine", "GetLineItemsBackorderQuantity(). Uses only the current line when the product is not repeated")
	;

EndProcedure

Procedure GetLineItemsBackorderQuantity() Export

	Table = NewLineItems();
	AddLine(Table, 1, "A", 2);
	AddLine(Table, 2, "A", 3);
	AddLine(Table, 3, "B", 100);
	CurrentRow = New Structure("LineNumber, Product, QtyUnits, BackorderInf", 1, "A", 4, 10);

	Result = BackorderingClientServer.GetLineItemsBackorderQuantity(Table, CurrentRow, New Structure("Product"));

	YAxUnit.ExpectThat(Result).Equal(3);

EndProcedure

Procedure GetLineItemsBackorderQuantity_OneLine() Export

	Table = NewLineItems();
	AddLine(Table, 1, "A", 2);
	CurrentRow = New Structure("LineNumber, Product, QtyUnits, BackorderInf", 1, "A", 4, 10);

	Result = BackorderingClientServer.GetLineItemsBackorderQuantity(Table, CurrentRow, New Structure("Product"));

	YAxUnit.ExpectThat(Result).Equal(6);

EndProcedure

#EndRegion

#Region Private

Function NewLineItems()

	Result = New ValueTable;
	Result.Columns.Add("LineNumber");
	Result.Columns.Add("Product");
	Result.Columns.Add("QtyUnits");

	Return Result;

EndFunction

Procedure AddLine(Table, LineNumber, Product, Quantity)

	Row = Table.Add();
	Row.LineNumber = LineNumber;
	Row.Product    = Product;
	Row.QtyUnits   = Quantity;

EndProcedure

#EndRegion
