// Tests of CommonModule.ItemAdjustmentClientServer
//
// The item has 10 pieces, 5.00 each, 50.00 in total.

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests
		.Tag("Inventory")
		.AddTestSuite("Common module ItemAdjustmentClientServer. Adjustment of quantity")
			.AddServerTest("QuantityAdjustmentOnChange_Growth", "QuantityAdjustmentOnChange(). New pieces get the current cost")
			.AddServerTest("QuantityAdjustmentOnChange_WriteOff", "QuantityAdjustmentOnChange(). Weighted average write-off takes a share of the amount")
			.AddServerTest("QuantityAfterOnChange", "QuantityAfterOnChange(). Calculates the adjustment from the new quantity")
			.AddServerTest("CostUnitOnChange", "CostUnitOnChange(). Recalculates the amount by the entered cost")
			.AddServerTest("AmountOnChange", "AmountOnChange(). Recalculates the cost by the entered amount")
		.AddTestSuite("Common module ItemAdjustmentClientServer. Adjustment of value")
			.AddServerTest("CostAdjustmentOnChange", "CostAdjustmentOnChange(). A change of the cost changes the amount of all pieces")
			.AddServerTest("CostAfterOnChange", "CostAfterOnChange(). Calculates the adjustment from the new cost")
			.AddServerTest("AmountAdjustmentOnChange", "AmountAdjustmentOnChange(). Calculates the cost from the changed amount")
			.AddServerTest("AmountAfterOnChange", "AmountAfterOnChange(). Calculates the adjustment from the new amount")
			.AddServerTest("ClearAdjustmentValues", "ClearAdjustmentValues(). Clears the entered values only")
		.AddTestSuite("Common module ItemAdjustmentClientServer. GetFIFOCostAmount()")
			.AddServerTest("GetFIFOCostAmount", "GetFIFOCostAmount(). Layers of 4 for 10.00 and 6 for 40.00: quantity, amount")
				.WithParameters(-4, -10)
				.WithParameters(-7, -30)
				.WithParameters(-10, -50)
				.WithParameters(-12, -60)
	;

EndProcedure

#Region Adjustmentofquantity

Procedure QuantityAdjustmentOnChange_Growth() Export

	Data = NewAdjustment("WeightedAverage", False);
	Data.Quantity = 4;

	ItemAdjustmentClientServer.QuantityAdjustmentOnChange(Data);

	YAxUnit.ExpectThat(Data)
		.Property("QuantityAfter").Equal(14)
		.Property("CostUnit").Equal(5)
		.Property("Amount").Equal(20)
		.Property("AmountAfter").Equal(70)
		.Property("CostAfter").Equal(5)
		.Property("CostAdjustment").Equal(0);

EndProcedure

Procedure QuantityAdjustmentOnChange_WriteOff() Export

	Data = NewAdjustment("WeightedAverage", False);
	Data.Quantity = -4;

	ItemAdjustmentClientServer.QuantityAdjustmentOnChange(Data);

	YAxUnit.ExpectThat(Data)
		.Property("QuantityAfter").Equal(6)
		.Property("Amount").Equal(-20)
		.Property("AmountAfter").Equal(30)
		.Property("CostAfter").Equal(5);

EndProcedure

Procedure QuantityAfterOnChange() Export

	Data = NewAdjustment("WeightedAverage", False);
	Data.QuantityAfter = 12;

	ItemAdjustmentClientServer.QuantityAfterOnChange(Data);

	YAxUnit.ExpectThat(Data)
		.Property("Quantity").Equal(2)
		.Property("QuantityRevaluated").Equal(12)
		.Property("Amount").Equal(10);

EndProcedure

Procedure CostUnitOnChange() Export

	Data = NewAdjustment("WeightedAverage", False);
	Data.Quantity           = 10;
	Data.QuantityAfter      = 20;
	Data.QuantityRevaluated = 20;
	Data.CostUnit           = 8;

	ItemAdjustmentClientServer.CostUnitOnChange(Data);

	YAxUnit.ExpectThat(Data)
		.Property("Amount").Equal(80)
		.Property("AmountAfter").Equal(130)
		.Property("CostAfter").Equal(6.5)
		.Property("CostAdjustment").Equal(1.5);

EndProcedure

Procedure AmountOnChange() Export

	Data = NewAdjustment("WeightedAverage", False);
	Data.Quantity           = 10;
	Data.QuantityAfter      = 20;
	Data.QuantityRevaluated = 20;
	Data.Amount             = 80;

	ItemAdjustmentClientServer.AmountOnChange(Data);

	YAxUnit.ExpectThat(Data.CostUnit).Equal(8);
	YAxUnit.ExpectThat(Data.AmountAfter).Equal(130);

EndProcedure

#EndRegion

#Region Adjustmentofvalue

Procedure CostAdjustmentOnChange() Export

	Data = NewAdjustment("WeightedAverage", True);
	Data.CostAdjustment = 1;

	ItemAdjustmentClientServer.CostAdjustmentOnChange(Data);

	YAxUnit.ExpectThat(Data)
		.Property("CostAfter").Equal(6)
		.Property("AmountAfter").Equal(60)
		.Property("Amount").Equal(10);

EndProcedure

Procedure CostAfterOnChange() Export

	Data = NewAdjustment("WeightedAverage", True);
	Data.CostAfter = 4;

	ItemAdjustmentClientServer.CostAfterOnChange(Data);

	YAxUnit.ExpectThat(Data)
		.Property("CostAdjustment").Equal(-1)
		.Property("AmountAfter").Equal(40)
		.Property("Amount").Equal(-10);

EndProcedure

Procedure AmountAdjustmentOnChange() Export

	Data = NewAdjustment("WeightedAverage", True);
	Data.Amount = 10;

	ItemAdjustmentClientServer.AmountAdjustmentOnChange(Data);

	YAxUnit.ExpectThat(Data)
		.Property("AmountAfter").Equal(60)
		.Property("CostAfter").Equal(6)
		.Property("CostAdjustment").Equal(1);

EndProcedure

Procedure AmountAfterOnChange() Export

	Data = NewAdjustment("WeightedAverage", True);
	Data.AmountAfter = 75;

	ItemAdjustmentClientServer.AmountAfterOnChange(Data);

	YAxUnit.ExpectThat(Data)
		.Property("Amount").Equal(25)
		.Property("CostAfter").Equal(7.5);

EndProcedure

Procedure ClearAdjustmentValues() Export

	Data = NewAdjustment("WeightedAverage", True);
	Data.Quantity = 1;
	Data.Amount   = 2;
	Data.CostUnit = 3;

	ItemAdjustmentClientServer.ClearAdjustmentValues(Data);

	YAxUnit.ExpectThat(Data)
		.Property("Quantity").Equal(0)
		.Property("Amount").Equal(0)
		.Property("CostUnit").Equal(0)
		.Property("QuantityBefore").Equal(10);

EndProcedure

#EndRegion

#Region GetFIFOCostAmount

Procedure GetFIFOCostAmount(Quantity, ExpectedAmount) Export

	Data = NewAdjustment("FIFO", False);
	Data.Quantity = Quantity;
	AddBalance(Data.ItemBalances, 4, 10);
	AddBalance(Data.ItemBalances, 6, 40);

	YAxUnit.ExpectThat(ItemAdjustmentClientServer.GetFIFOCostAmount(Data)).Equal(ExpectedAmount);

EndProcedure

#EndRegion

#EndRegion

#Region Private

Function NewAdjustment(CostingMethodName, ValuationAdjustment)

	Balances = New ValueTable;
	Balances.Columns.Add("Product");
	Balances.Columns.Add("Quantity");
	Balances.Columns.Add("Amount");

	Result = New Structure;
	Result.Insert("Product",             "Item");
	Result.Insert("Location",            Undefined);
	Result.Insert("Layer",               Undefined);
	Result.Insert("CostingMethod",       Enums.InventoryCosting[CostingMethodName]);
	Result.Insert("ValuationAdjustment", ValuationAdjustment);
	Result.Insert("ItemBalances",        Balances);
	InsertValues(Result, "QuantityBefore,QuantityAfter,QuantityOriginal,QuantityRevaluated", 10);
	InsertValues(Result, "AmountBefore,AmountAfter,AmountOriginal,AmountRevaluated", 50);
	InsertValues(Result, "CostBefore,CostAfter,CostOriginal,CostRevaluated,CostUnitHistorical", 5);
	InsertValues(Result, "Quantity,Amount,CostUnit,CostAdjustment,CostAdj", 0);

	Return Result;

EndFunction

Procedure InsertValues(Data, Names, Value)

	For Each Name In StrSplit(Names, ",") Do
		Data.Insert(Name, Value);
	EndDo;

EndProcedure

Procedure AddBalance(Balances, Quantity, Amount)

	Row = Balances.Add();
	Row.Product  = "Item";
	Row.Quantity = Quantity;
	Row.Amount   = Amount;

EndProcedure

#EndRegion
