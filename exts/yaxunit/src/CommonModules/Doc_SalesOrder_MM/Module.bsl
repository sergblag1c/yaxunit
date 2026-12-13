// Tests of the manager module of Document.SalesOrder

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests.InTransaction()
		.Tag("Sales")
		.AddTestSuite("Document SalesOrder. DocumentsForBackorderingStatuses()")
			.AddServerTest("DocumentsForBackorderingStatuses", "DocumentsForBackorderingStatuses(). The order itself, nothing for a new one")
	;

EndProcedure

Procedure DocumentsForBackorderingStatuses() Export

	Order = CBK_TestData.NotExistingDocument("SalesOrder");

	Result = Documents.SalesOrder.DocumentsForBackorderingStatuses(Order);
	YAxUnit.ExpectThat(Result.Count()).Equal(1);
	YAxUnit.ExpectThat(Result[0]).Equal(Order);

	Result = Documents.SalesOrder.DocumentsForBackorderingStatuses(Documents.SalesOrder.CreateDocument());
	YAxUnit.ExpectThat(Result.Count()).Equal(0);

EndProcedure

#EndRegion
