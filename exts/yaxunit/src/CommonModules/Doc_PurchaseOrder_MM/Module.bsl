// Tests of the manager module of Document.PurchaseOrder

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests.InTransaction()
		.Tag("Purchasing")
		.AddTestSuite("Document PurchaseOrder. DocumentsForBackorderingStatuses()")
			.AddServerTest("DocumentsForBackorderingStatuses", "DocumentsForBackorderingStatuses(). The order itself, nothing for a new one")
	;

EndProcedure

Procedure DocumentsForBackorderingStatuses() Export

	Order = CBK_TestData.NotExistingDocument("PurchaseOrder");

	Result = Documents.PurchaseOrder.DocumentsForBackorderingStatuses(Order);
	YAxUnit.ExpectThat(Result.Count()).Equal(1);
	YAxUnit.ExpectThat(Result[0]).Equal(Order);

	Result = Documents.PurchaseOrder.DocumentsForBackorderingStatuses(Documents.PurchaseOrder.CreateDocument());
	YAxUnit.ExpectThat(Result.Count()).Equal(0);

EndProcedure

#EndRegion
