// Tests of CommonModule.PM

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests
		.Tag("Tenant and platform services")
		.AddTestSuite("Common module PM. FixTimeConsumingOperationMeasure()")
			.AddServerTest("FixTimeConsumingOperationMeasure", "FixTimeConsumingOperationMeasure(). Accumulates the weight of steps")
	;

EndProcedure

Procedure FixTimeConsumingOperationMeasure() Export

	Details = New Map;
	Details.Insert("LastMeasurementTime", CurrentUniversalDateInMilliseconds());
	Details.Insert("MeasurementWeight",   0);
	Details.Insert("NestedMeasurements",  New Map);

	PM.FixTimeConsumingOperationMeasure(Details, 5, "Step 1");
	PM.FixTimeConsumingOperationMeasure(Details, 3, "Step 1");
	PM.FixTimeConsumingOperationMeasure(Details, 0, "Step 2");

	YAxUnit.ExpectThat(Details["MeasurementWeight"]).Equal(9);
	YAxUnit.ExpectThat(Details["NestedMeasurements"]["Step 1"]["MeasurementWeight"]).Equal(8);
	YAxUnit.ExpectThat(Details["NestedMeasurements"]["Step 2"]["MeasurementWeight"]).Equal(1);

EndProcedure

#EndRegion
