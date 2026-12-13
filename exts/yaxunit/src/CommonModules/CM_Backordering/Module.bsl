// Tests of CommonModule.Backordering

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests
		.Tag("Sales")
		.AddTestSuite("Common module Backordering. Status colors")
			.AddServerTest("StatusColorByType", "StatusColorByType(). Status, color")
				.WithParameters("Open", "DarkRed")
				.WithParameters("InProcessing", "DarkGoldenRod")
				.WithParameters("Closed", "DarkGreen")
				.WithParameters("Cancelled", "DarkGray")
			.AddServerTest("DropshipStatusColorByType", "DropshipStatusColorByType(). Status, color")
				.WithParameters("New", "DarkGray")
				.WithParameters("Open", "DarkRed")
				.WithParameters("Complete", "DarkGreen")
				.WithParameters("PartiallyOrdered", "DarkGoldenRod")
			.AddServerTest("DropshipStatusColorByType_Undefined", "DropshipStatusColorByType(). Gray without a status")
		.AddTestSuite("Common module Backordering. Document kinds")
			.AddServerTest("DocumentKind", "IsOrder() and IsDelivery(). Document, is an order, is a delivery")
				.WithParameters("SalesOrder", True, False)
				.WithParameters("PurchaseOrder", True, False)
				.WithParameters("Shipment", False, True)
				.WithParameters("ItemReceipt", False, True)
				.WithParameters("DropshipDelivery", False, True)
				.WithParameters("SalesInvoice", False, False)
	;

EndProcedure

#Region Statuscolors

Procedure StatusColorByType(StatusName, ExpectedColor) Export

	Result = Backordering.StatusColorByType(Enums.BackorderingStatusTypes[StatusName]);

	YAxUnit.ExpectThat(Result = WebColors[ExpectedColor]).IsTrue();

EndProcedure

Procedure DropshipStatusColorByType(StatusName, ExpectedColor) Export

	Result = Backordering.DropshipStatusColorByType(Enums.DropshipStatuses[StatusName]);

	YAxUnit.ExpectThat(Result = WebColors[ExpectedColor]).IsTrue();

EndProcedure

Procedure DropshipStatusColorByType_Undefined() Export

	YAxUnit.ExpectThat(Backordering.DropshipStatusColorByType(Undefined) = WebColors.DarkGray).IsTrue();

EndProcedure

#EndRegion

#Region Documentkinds

Procedure DocumentKind(DocumentName, ExpectedIsOrder, ExpectedIsDelivery) Export

	Document = Documents[DocumentName].EmptyRef();

	YAxUnit.ExpectThat(Backordering.IsOrder(Document)).Equal(ExpectedIsOrder);
	YAxUnit.ExpectThat(Backordering.IsDelivery(Document)).Equal(ExpectedIsDelivery);

EndProcedure

#EndRegion

#EndRegion
