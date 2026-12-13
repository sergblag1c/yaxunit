// Tests of CommonModule.DiscountsClientServer

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests
		.Tag("Sales")
		.AddTestSuite("Common module DiscountsClientServer. Amounts")
			.AddServerTest("DiscountIsTaxable", "DiscountIsTaxable(). Document setting, product setting, result")
				.WithParameters("Taxable", False, True)
				.WithParameters("NonTaxable", True, False)
				.WithParameters("ByProductSetting", True, True)
				.WithParameters("ByProductSetting", False, False)
			.AddServerTest("RowsAmounts", "GetDiscountedRowsAmount() and GetSubtotalAmount(). Ignore negative rows")
			.AddServerTest("CalculateDiscountAttributes", "CalculateDiscountAttributes(). Base 200: type, amount, percent, resulting amount and percent")
				.WithParameters("FixedAmount", 50, 0, 50, 25)
				.WithParameters("FixedAmount", 300, 0, 200, 100)
				.WithParameters("Percent", 0, 12.5, 25, 12.5)
				.WithParameters("Percent", 0, 150, 200, 100)
			.AddServerTest("CalculateDiscountAttributes_NoBase", "CalculateDiscountAttributes(). No discount without a base amount")
		.AddTestSuite("Common module DiscountsClientServer. DistributeDiscountByBase()")
			.AddServerTest("DistributeDiscountByBase", "DistributeDiscountByBase(). Distributes by the base, the rounding difference goes to the greatest row")
			.AddServerTest("DistributeDiscountByBase_Nothing", "DistributeDiscountByBase(). Changes nothing without an amount or a base")
				.WithParameters(0, "10,20")
				.WithParameters(5, "0,0")
	;

EndProcedure

#Region Amounts

Procedure DiscountIsTaxable(TaxabilityName, RowIsTaxable, ExpectedResult) Export

	Result = DiscountsClientServer.DiscountIsTaxable(Enums.DiscountTaxability[TaxabilityName], RowIsTaxable);

	YAxUnit.ExpectThat(Result).Equal(ExpectedResult);

EndProcedure

Procedure RowsAmounts() Export

	Rows = New Array;
	Rows.Add(New Structure("LineTotal, Subtotal", 10, 12));
	Rows.Add(New Structure("LineTotal, Subtotal", -5, -6));
	Rows.Add(New Structure("LineTotal, Subtotal", 7, 8));

	YAxUnit.ExpectThat(DiscountsClientServer.GetDiscountedRowsAmount(Rows)).Equal(17);
	YAxUnit.ExpectThat(DiscountsClientServer.GetSubtotalAmount(Rows)).Equal(20);

EndProcedure

Procedure CalculateDiscountAttributes(TypeName, Discount, Percent, ExpectedDiscount, ExpectedPercent) Export

	Result = DiscountsClientServer.CalculateDiscountAttributes(200, Enums.DiscountType[TypeName], Discount, Percent);

	YAxUnit.ExpectThat(Result.Discount).Equal(ExpectedDiscount);
	YAxUnit.ExpectThat(Result.DiscountPercent).Equal(ExpectedPercent);

EndProcedure

Procedure CalculateDiscountAttributes_NoBase() Export

	Result = DiscountsClientServer.CalculateDiscountAttributes(0, Enums.DiscountType.FixedAmount, 50, 10);

	YAxUnit.ExpectThat(Result.Discount).Equal(0);

EndProcedure

#EndRegion

#Region DistributeDiscountByBase

Procedure DistributeDiscountByBase() Export

	Lines = NewLines("10,10,10.01");

	DiscountsClientServer.DistributeDiscountByBase(Lines, 10, "Base", "Discount", "Total");

	YAxUnit.ExpectThat(Lines[0].Discount).Equal(3.33);
	YAxUnit.ExpectThat(Lines[1].Discount).Equal(3.33);
	YAxUnit.ExpectThat(Lines[2].Discount).Equal(3.34);
	YAxUnit.ExpectThat(Lines[2].Total).Equal(6.67);

EndProcedure

Procedure DistributeDiscountByBase_Nothing(Amount, Bases) Export

	Lines = NewLines(Bases);

	DiscountsClientServer.DistributeDiscountByBase(Lines, Amount, "Base", "Discount", "Total");

	YAxUnit.ExpectThat(Lines[0].Discount).Equal(0);
	YAxUnit.ExpectThat(Lines[1].Discount).Equal(0);

EndProcedure

#EndRegion

#EndRegion

#Region Private

Function NewLines(Bases)

	Result = New Array;
	For Each Base In StrSplit(Bases, ",") Do
		Result.Add(New Structure("Base, Discount, Total", Number(Base), 0, Number(Base)));
	EndDo;

	Return Result;

EndFunction

#EndRegion
