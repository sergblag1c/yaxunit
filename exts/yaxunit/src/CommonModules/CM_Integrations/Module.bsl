// Tests of CommonModule.Integrations

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests
		.Tag("Third-party integrations")
		.AddTestSuite("Common module Integrations. All methods")
			.AddServerTest("RefreshingModuleName", "RefreshingModuleName(). Service, existing common module")
				.WithParameters("ShipStation", "ShipStationComIntegration")
				.WithParameters("Square", "SquareIntegration")
				.WithParameters("DataConnectIO", "DataConnectIO")
				.WithParameters("Shopify", "ShopifyIntegration")
				.WithParameters("CloudCommerceStaging", "CloudCommerceStaging")
			.AddServerTest("ConvertSingleRecordToArray", "ConvertSingleRecordToArray(). Array, or a structure with the table name")
			.AddServerTest("GetNewJobSchedule", "GetNewJobSchedule(). Duration, seconds")
				.WithParameters("Mins15", 900)
				.WithParameters("Mins30", 1800)
				.WithParameters("Hrs1", 3600)
				.WithParameters("Hrs2", 7200)
				.WithParameters("Hrs3", 10800)
				.WithParameters("Hrs6", 21600)
				.WithParameters("Hrs12", 43200)
				.WithParameters("Hrs24", 0)
	;

EndProcedure

Procedure RefreshingModuleName(ServiceName, ExpectedName) Export

	Result = Integrations.RefreshingModuleName(Enums.CloudCommerceServices[ServiceName]);

	YAxUnit.ExpectThat(Result).Equal(ExpectedName);
	YAxUnit.ExpectThat(Metadata.CommonModules.Find(Result)).IsNotUndefined();

EndProcedure

Procedure ConvertSingleRecordToArray() Export

	Record = New Structure("customer", "John");

	Result = Integrations.ConvertSingleRecordToArray(Record);
	YAxUnit.ExpectThat(Result[0].customer).Equal("John");

	Result = Integrations.ConvertSingleRecordToArray(Record, "customers", Enums.CloudCommerceServices.Shopify);
	YAxUnit.ExpectThat(Result.customers[0].customer).Equal("John");

	Result = Integrations.ConvertSingleRecordToArray(Record, "customers", Enums.CloudCommerceServices.Square);
	YAxUnit.ExpectThat(Result.customers[0]).Equal("John");

EndProcedure

Procedure GetNewJobSchedule(DurationName, ExpectedSeconds) Export

	Result = Integrations.GetNewJobSchedule(Enums.ItemBaseSyncDuration[DurationName]);

	YAxUnit.ExpectThat(Result.RepeatPeriodInDay).Equal(ExpectedSeconds);
	YAxUnit.ExpectThat(Result.DaysRepeatPeriod).Equal(1);
	YAxUnit.ExpectThat(Result.WeekDays.Count()).Equal(7);
	YAxUnit.ExpectThat(Result.Months.Count()).Equal(12);

EndProcedure

#EndRegion
