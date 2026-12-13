// Tests of CommonModule.TenantManager

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests
		.Tag("Tenant and platform services")
		.AddTestSuite("Common module TenantManager. Tenant numbers")
			.AddServerTest("TenantNumbers", "GetNewSandboxNumber() and GetNewConversionNumber(). Tenant, sandbox, conversion")
				.WithParameters(1234567, 51234567, 81234567)
				.WithParameters(1000, 51000, 81000)
			.AddServerTest("GetAmountDaysBeforeRefreshing", "GetAmountDaysBeforeRefreshing(). Days since the refresh, days left")
				.WithParameters(0, 30)
				.WithParameters(10, 20)
				.WithParameters(30, 0)
		.AddTestSuite("Common module TenantManager. Serialization")
			.AddServerTest("JSONConversion", "TO_JSON() and FROM_JSON(). Restore the value")
			.AddServerTest("FROM_XML", "FROM_XML(). Reads a serialized value")
	;

EndProcedure

#Region Tenantnumbers

Procedure TenantNumbers(MainTenant, ExpectedSandbox, ExpectedConversion) Export

	YAxUnit.ExpectThat(TenantManager.GetNewSandboxNumber(MainTenant)).Equal(ExpectedSandbox);
	YAxUnit.ExpectThat(TenantManager.GetNewConversionNumber(MainTenant)).Equal(ExpectedConversion);

EndProcedure

Procedure GetAmountDaysBeforeRefreshing(DaysAgo, ExpectedDays) Export

	YAxUnit.ExpectThat(TenantManager.GetAmountDaysBeforeRefreshing(BegOfDay(CurrentDate()) - DaysAgo * 86400)).Equal(ExpectedDays);

EndProcedure

#EndRegion

#Region Serialization

Procedure JSONConversion() Export

	Result = TenantManager.FROM_JSON(TenantManager.TO_JSON(New Structure("Date, Number", '20240115', 5)));

	YAxUnit.ExpectThat(Result).Property("Date").Equal('20240115').Property("Number").Equal(5);

EndProcedure

Procedure FROM_XML() Export

	Writer = New XMLWriter;
	Writer.SetString();
	WriteXML(Writer, "Test");

	YAxUnit.ExpectThat(TenantManager.FROM_XML(Writer.Close())).Equal("Test");

EndProcedure

#EndRegion

#EndRegion
