// Tests of CommonModule.GustoIntegration
//
// Only methods that do not connect to Gusto are tested here.

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests
		.Tag("Payroll")
		.AddTestSuite("Common module GustoIntegration. Dates")
			.AddServerTest("GustoDate", "GustoDate(). Text, date")
				.WithParameters("2024-01-15", '20240115')
				.WithParameters("2024-01-15T10:30:45Z", '20240115103045')
				.WithParameters("", Undefined)
			.AddServerTest("GustoFormatDate", "GustoFormatDate(). Date, text")
				.WithParameters('20240115103045', "2024-01-15")
				.WithParameters('20240115', "2024-01-15")
			.AddServerTest("GustoFormatDate_Empty", "GustoFormatDate(). CURRENT BEHAVIOR: formats an empty date as 0001-01-01")
			.AddServerTest("GustoDateTime", "GustoDateTime(). Reads an ISO date, Undefined for an empty string")
		.AddTestSuite("Common module GustoIntegration. Enumerations")
			.AddServerTest("GetPaymentConfigValueBySynonym", "GetPaymentConfigValueBySynonym(). Synonym, enumeration value")
				.WithParameters("4-day", "Four_day")
				.WithParameters("2-day", "Two_day")
			.AddServerTest("FLSAStatusStringToEnum", "FLSAStatusStringToEnum(). Gusto status, enumeration value")
				.WithParameters("Exempt", "Exempt")
				.WithParameters("Salaried Nonexempt", "SalariedNonexempt")
				.WithParameters("Commission Only Exempt", "CommissionOnlyExempt")
			.AddServerTest("UnknownValues", "GetPaymentConfigValueBySynonym() and FLSAStatusStringToEnum(). Undefined for an unknown value")
		.AddTestSuite("Common module GustoIntegration. Request data")
			.AddServerTest("DeprtmentEmployeesInfo", "DeprtmentEmployeesInfo(). JSON with employees and the version")
			.AddServerTest("PrintingParametersInfo", "PrintingParametersInfo(). Format, has the starting number")
				.WithParameters("bottom", True)
				.WithParameters("top", False)
			.AddServerTest("TableToDecryptCollection", "TableToDecryptCollection(). Adds only filled values with the key table_row_column")
		.AddTestSuite("Common module GustoIntegration. Other methods")
			.AddServerTest("IdleHandlerParameters", "InitIdleHandlerParameters() and UpdateIdleHandlerParameters(). The interval grows up to the maximum")
			.AddServerTest("GustoErrorRecommendation", "GustoErrorRecommendation(). Error code, link text, number of actions")
				.WithParameters(400, "Reconnect", 1)
				.WithParameters(401, "Reconnect", 1)
				.WithParameters(404, "Reconnect", 1)
				.WithParameters(101, "Gusto Payroll", 1)
				.WithParameters(999, "", 0)
	;

EndProcedure

#Region Dates

Procedure GustoDate(JSONDate, ExpectedDate) Export

	YAxUnit.ExpectThat(GustoIntegration.GustoDate(JSONDate)).Equal(ExpectedDate);

EndProcedure

Procedure GustoFormatDate(Date, ExpectedText) Export

	YAxUnit.ExpectThat(GustoIntegration.GustoFormatDate(Date)).Equal(ExpectedText);

EndProcedure

// The format has an empty presentation for an empty date (DE=), but the platform does not use it.
Procedure GustoFormatDate_Empty() Export

	YAxUnit.ExpectThat(GustoIntegration.GustoFormatDate('00010101')).Equal("0001-01-01");

EndProcedure

Procedure GustoDateTime() Export

	YAxUnit.ExpectThat(GustoIntegration.GustoDateTime("2024-01-15T10:30:45")).Equal('20240115103045');
	YAxUnit.ExpectThat(GustoIntegration.GustoDateTime("")).IsUndefined();

EndProcedure

#EndRegion

#Region Enumerations

Procedure GetPaymentConfigValueBySynonym(Synonym, ExpectedName) Export

	YAxUnit.ExpectThat(GustoIntegration.GetPaymentConfigValueBySynonym(Synonym)).Equal(Enums.PaymentSpeedValues[ExpectedName]);

EndProcedure

Procedure FLSAStatusStringToEnum(Status, ExpectedName) Export

	YAxUnit.ExpectThat(GustoIntegration.FLSAStatusStringToEnum(Status)).Equal(Enums.FLSAStatuses[ExpectedName]);

EndProcedure

Procedure UnknownValues() Export

	YAxUnit.ExpectThat(GustoIntegration.GetPaymentConfigValueBySynonym("3-day")).IsUndefined();
	YAxUnit.ExpectThat(GustoIntegration.FLSAStatusStringToEnum("Unknown")).IsUndefined();

EndProcedure

#EndRegion

#Region Requestdata

Procedure DeprtmentEmployeesInfo() Export

	Result = GustoIntegration.DecodeJSON(GustoIntegration.DeprtmentEmployeesInfo(StrSplit("id1,id2", ","), "v1"));

	YAxUnit.ExpectThat(Result.version).Equal("v1");
	YAxUnit.ExpectThat(Result.employees.Count()).Equal(2);
	YAxUnit.ExpectThat(Result.employees[1].uuid).Equal("id2");

EndProcedure

Procedure PrintingParametersInfo(PrintingFormat, ExpectedHasNumber) Export

	Parameters = New Structure("PrintingFormat, StartingCheckNumber", PrintingFormat, 15);

	Result = GustoIntegration.DecodeJSON(GustoIntegration.PrintingParametersInfo(Parameters));

	YAxUnit.ExpectThat(Result.printing_format).Equal(PrintingFormat);
	YAxUnit.ExpectThat(Result.Property("starting_check_number")).Equal(ExpectedHasNumber);

EndProcedure

Procedure TableToDecryptCollection() Export

	Rows = New Array;
	Rows.Add(New Structure("rate, name", "A", ""));
	Rows.Add(New Structure("rate, name", "B", "C"));
	Collection = New Map;

	GustoIntegration.TableToDecryptCollection(Collection, Rows, "jobs", "rate,name");

	YAxUnit.ExpectThat(Collection.Count()).Equal(3);
	YAxUnit.ExpectThat(Collection[GustoIntegration.EncryptTableRowKey("jobs", 0, "rate")]).Equal("A");
	YAxUnit.ExpectThat(Collection[GustoIntegration.EncryptTableRowKey("jobs", 1, "rate")]).Equal("B");
	YAxUnit.ExpectThat(Collection["jobs_1_name"]).Equal("C");

EndProcedure

#EndRegion

#Region Othermethods

Procedure IdleHandlerParameters() Export

	Parameters = GustoIntegration.InitIdleHandlerParameters();

	GustoIntegration.UpdateIdleHandlerParameters(Parameters);
	YAxUnit.ExpectThat(Parameters.CurrentInterval).Equal(1.4);

	Parameters.CurrentInterval = 14;
	GustoIntegration.UpdateIdleHandlerParameters(Parameters);
	YAxUnit.ExpectThat(Parameters.CurrentInterval).Equal(Parameters.MaxInterval);

EndProcedure

Procedure GustoErrorRecommendation(ErrorCode, ExpectedText, ExpectedActions) Export

	Result = GustoIntegration.GustoErrorRecommendation(ErrorCode);

	YAxUnit.ExpectThat(Result.HyperlinkActions.Count()).Equal(ExpectedActions);
	YAxUnit.ExpectThat(IsBlankString(Result.HTMLString)).Equal(ExpectedActions = 0);
	YAxUnit.ExpectThat(StrFind(Result.HTMLString, ExpectedText) > 0 Or ExpectedActions = 0).IsTrue();

EndProcedure

#EndRegion

#EndRegion
