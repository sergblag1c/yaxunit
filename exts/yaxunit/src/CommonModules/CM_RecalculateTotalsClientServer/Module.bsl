// Tests of CommonModule.RecalculateTotalsClientServer

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests.InTransaction()
		.Tag("Document engine")
		.AddTestSuite("Common module RecalculateTotalsClientServer. UpdateNonRefundableAmount()")
			.AddServerTest("UpdateNonRefundableAmount_NotRefund", "UpdateNonRefundableAmount(). Clears the amount when the document is not a refund")
				.WithParameters("Return")
				.WithParameters("CreditMemo")
			.AddServerTest("UpdateNonRefundableAmount_Standalone", "UpdateNonRefundableAmount(). Total less refund and discount for a refund without a parent document")
			.AddServerTest("UpdateNonRefundableAmount_CashSale", "UpdateNonRefundableAmount(). Does not depend on the available amount for a cash sale")
			.AddServerTest("UpdateNonRefundableAmount_Invoice", "UpdateNonRefundableAmount(). Invoice: available to refund, non-refundable amount")
				.WithParameters(95, 35)
				.WithParameters(94, 0)
		.AddTestSuite("Common module RecalculateTotalsClientServer. Document totals")
			.AddServerTest("PurchaseOrder_RecalculateTotals", "PurchaseOrder_RecalculateTotals(). Sums the lines and converts the total")
			.AddServerTest("PurchaseReturn_RecalculateTotals", "PurchaseReturn_RecalculateTotals(). Adds items and expenses")
			.AddServerTest("PurchaseInvoice_RecalculateTotals", "PurchaseInvoice_RecalculateTotals(). Adds items, expenses and landed cost")
			.AddServerTest("ItemReceipt_RecalculateTotals", "ItemReceipt_RecalculateTotals(). Adds items and landed cost")
	;

EndProcedure

#Region UpdateNonRefundableAmount

Procedure UpdateNonRefundableAmount_NotRefund(ReturnTypeName) Export

	Object = NewReturnData(ReturnTypeName, Undefined);
	Object.NonRefundableAmount   = 10;
	Object.NonRefundableAmountRC = 20;

	RecalculateTotalsClientServer.UpdateNonRefundableAmount(Object, 100);

	YAxUnit.ExpectThat(Object.NonRefundableAmount).Equal(0);
	YAxUnit.ExpectThat(Object.NonRefundableAmountRC).Equal(0);

EndProcedure

Procedure UpdateNonRefundableAmount_Standalone() Export

	Object = NewReturnData("Refund", Undefined);

	RecalculateTotalsClientServer.UpdateNonRefundableAmount(Object, 0);

	YAxUnit.ExpectThat(Object.NonRefundableAmount).Equal(35);
	YAxUnit.ExpectThat(Object.NonRefundableAmountRC).Equal(70);

EndProcedure

Procedure UpdateNonRefundableAmount_CashSale() Export

	Object = NewReturnData("Refund", CBK_TestData.NotExistingDocument("CashSale"));

	RecalculateTotalsClientServer.UpdateNonRefundableAmount(Object, 0);

	YAxUnit.ExpectThat(Object.NonRefundableAmount).Equal(35);

EndProcedure

Procedure UpdateNonRefundableAmount_Invoice(AvailableToRefund, ExpectedAmount) Export

	Object = NewReturnData("Refund", CBK_TestData.NotExistingDocument("SalesInvoice"));

	RecalculateTotalsClientServer.UpdateNonRefundableAmount(Object, AvailableToRefund);

	YAxUnit.ExpectThat(Object.NonRefundableAmount).Equal(ExpectedAmount);

EndProcedure

#EndRegion

#Region Documenttotals

Procedure PurchaseOrder_RecalculateTotals() Export

	Document = Documents.PurchaseOrder.CreateDocument();
	Document.ExchangeRate = 1.5;
	Document.LineItems.Add().LineTotal = 10.01;
	Document.LineItems.Add().LineTotal = 20;

	RecalculateTotalsClientServer.PurchaseOrder_RecalculateTotals(Document);

	YAxUnit.ExpectThat(Document.DocumentTotal).Equal(30.01);
	YAxUnit.ExpectThat(Document.DocumentTotalRC).Equal(45.02);

EndProcedure

Procedure PurchaseReturn_RecalculateTotals() Export

	Document = Documents.PurchaseReturn.CreateDocument();
	Document.ExchangeRate = 2;
	Document.LineItems.Add().LineTotal = 10;
	Document.Accounts.Add().Amount     = 5;

	RecalculateTotalsClientServer.PurchaseReturn_RecalculateTotals(Document);

	YAxUnit.ExpectThat(Document.LineSubtotal).Equal(10);
	YAxUnit.ExpectThat(Document.ExpensesTotal).Equal(5);
	YAxUnit.ExpectThat(Document.DocumentTotal).Equal(15);
	YAxUnit.ExpectThat(Document.DocumentTotalRC).Equal(30);

EndProcedure

Procedure PurchaseInvoice_RecalculateTotals() Export

	Document = Documents.PurchaseInvoice.CreateDocument();
	Document.ExchangeRate = 2;
	Document.LineItems.Add().LineTotal    = 10;
	Document.Accounts.Add().Amount        = 5;
	Document.LandedCostItems.Add().Amount = 3;

	RecalculateTotalsClientServer.PurchaseInvoice_RecalculateTotals(Document);

	YAxUnit.ExpectThat(Document.DocumentTotal).Equal(15);
	YAxUnit.ExpectThat(Document.LandedCost).Equal(3);
	YAxUnit.ExpectThat(Document.AcquisitionCost).Equal(18);
	YAxUnit.ExpectThat(Document.AcquisitionCostRC).Equal(36);

EndProcedure

Procedure ItemReceipt_RecalculateTotals() Export

	Document = Documents.ItemReceipt.CreateDocument();
	Document.ExchangeRate = 2;
	Document.LineItems.Add().LineTotal    = 10;
	Document.LandedCostItems.Add().Amount = 3;

	RecalculateTotalsClientServer.ItemReceipt_RecalculateTotals(Document);

	YAxUnit.ExpectThat(Document.DocumentTotal).Equal(10);
	YAxUnit.ExpectThat(Document.AcquisitionCost).Equal(13);
	YAxUnit.ExpectThat(Document.AcquisitionCostRC).Equal(26);

EndProcedure

#EndRegion

#EndRegion

#Region Private

Function NewReturnData(ReturnTypeName, ParentDocument)

	Result = New Structure;
	Result.Insert("Ref",                   Documents.SalesReturn.EmptyRef());
	Result.Insert("ReturnType",            Enums.ReturnTypes[ReturnTypeName]);
	Result.Insert("ParentDocument",        ParentDocument);
	Result.Insert("PrepaymentRefund",      False);
	Result.Insert("DocumentTotal",         100);
	Result.Insert("RefundAmount",          60);
	Result.Insert("PaymentDiscount",       5);
	Result.Insert("ExchangeRate",          2);
	Result.Insert("NonRefundableAmount",   0);
	Result.Insert("NonRefundableAmountRC", 0);

	Return Result;

EndFunction

#EndRegion
