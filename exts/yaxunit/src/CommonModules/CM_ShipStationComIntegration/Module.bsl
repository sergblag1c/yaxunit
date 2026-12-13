// Tests of CommonModule.ShipStationComIntegration

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests
		.Tag("Third-party integrations")
		.AddTestSuite("Common module ShipStationComIntegration. Carriers")
			.AddServerTest("Carriers", "CarrierIsAcceptMultiplePackages(), IsFedex() and FillConfirmationOptionList(). Carrier, several packages, FedEx, options")
				.WithParameters("ups", True, False, 4)
				.WithParameters("fedex", True, True, 5)
				.WithParameters("dhl_express", True, False, 4)
				.WithParameters("stamps_com", False, False, 4)
			.AddServerTest("AdjustCarrierDescriptionByException", "AdjustCarrierDescriptionByException(). Carrier, description")
				.WithParameters("stamps_com", "USPS (Stamps)")
				.WithParameters("ups", "Stamps")
	;

EndProcedure

Procedure Carriers(CarrierCode, ExpectedMultiple, ExpectedFedex, ExpectedOptions) Export

	YAxUnit.ExpectThat(ShipStationComIntegration.CarrierIsAcceptMultiplePackages(CarrierCode)).Equal(ExpectedMultiple);
	YAxUnit.ExpectThat(ShipStationComIntegration.IsFedex(CarrierCode)).Equal(ExpectedFedex);
	YAxUnit.ExpectThat(ShipStationComIntegration.FillConfirmationOptionList(CarrierCode).Count()).Equal(ExpectedOptions);

EndProcedure

Procedure AdjustCarrierDescriptionByException(CarrierCode, ExpectedText) Export

	YAxUnit.ExpectThat(ShipStationComIntegration.AdjustCarrierDescriptionByException(CarrierCode, "Stamps")).Equal(ExpectedText);

EndProcedure

#EndRegion
