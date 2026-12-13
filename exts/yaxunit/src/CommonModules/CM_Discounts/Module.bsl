// Tests of CommonModule.Discounts

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests
		.Tag("Sales")
		.AddTestSuite("Common module Discounts. CheckDiscountAttributes()")
			.AddServerTest("CheckDiscountAttributes_Off", "CheckDiscountAttributes(). Clears line discounts when they are turned off")
			.AddServerTest("CheckDiscountAttributes_On", "CheckDiscountAttributes(). Keeps line discounts when they are turned on")
	;

EndProcedure

Procedure CheckDiscountAttributes_Off() Export

	Object = NewSalesData(False);

	Discounts.CheckDiscountAttributes(Object);

	YAxUnit.ExpectThat(Object.DefaultLineDiscountValue).Equal(0);
	YAxUnit.ExpectThat(Object.LineItems[0])
		.Property("Discount").Equal(0)
		.Property("DiscountPercent").Equal(0)
		.Property("Subtotal").Equal(20);

EndProcedure

Procedure CheckDiscountAttributes_On() Export

	Object = NewSalesData(True);

	Discounts.CheckDiscountAttributes(Object);

	YAxUnit.ExpectThat(Object.DefaultLineDiscountValue).Equal(10);
	YAxUnit.ExpectThat(Object.LineItems[0].Discount).Equal(2);

EndProcedure

#EndRegion

#Region Private

Function NewSalesData(DiscountLineItems)

	Line = New Structure("DiscountType, DiscountPercent, Discount, Subtotal, QtyUnits, PriceUnits",
		Enums.DiscountType.Percent, 10, 2, 18, 4, 5);
	Result = New Structure;
	Result.Insert("DiscountLineItems",        DiscountLineItems);
	Result.Insert("DefaultLineDiscountType",  Enums.DiscountType.Percent);
	Result.Insert("DefaultLineDiscountValue", 10);
	Result.Insert("LineItems",                New Array);
	Result.LineItems.Add(Line);

	Return Result;

EndFunction

#EndRegion
