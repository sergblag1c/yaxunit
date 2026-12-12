// Tests of CommonModule.TaxLinesReusable

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests.InTransaction()
		.Tag("Accounting core")
		.AddTestSuite("Common module TaxLinesReusable. Years of tax lines")
			.AddServerTest("MinYearForTaxLines", "MinYearForTaxLines(). Returns 2015")
			.AddServerTest("GetLatestTaxlinesYear_FromConstant", "GetLatestTaxlinesYear(). Returns the constant")
			.AddServerTest("GetLatestTaxlinesYear_EmptyConstant", "GetLatestTaxlinesYear(). Fills an empty constant")
			.AddServerTest("GetListOfTaxLineYears", "GetListOfTaxLineYears(). Ends with the latest year, without gaps")
			.AddServerTest("GetTableOfTaxLineYears", "GetTableOfTaxLineYears(). Contains the same years as the list")
		.AddTestSuite("Common module TaxLinesReusable. GetListOfAvailableFormNames()")
			.AddServerTest("GetListOfAvailableFormNames", "GetListOfAvailableFormNames(). Tax year, first year, last year, form is available")
				.WithParameters(2091, 2090, 2092, True)
				.WithParameters(2091, 2091, 2091, True)
				.WithParameters(2091, 2090, 0, True)
				.WithParameters(2091, 2092, 0, False)
				.WithParameters(2091, 2080, 2090, False)
				.WithParameters(0, 2080, 2090, True)
	;

EndProcedure

Procedure MinYearForTaxLines() Export

	YAxUnit.ExpectThat(TaxLinesReusable.MinYearForTaxLines()).Equal(2015);

EndProcedure

Procedure GetLatestTaxlinesYear_FromConstant() Export

	CBK_TestData.SetConstant("CurrentTaxYearForTaxLines", 2020);

	YAxUnit.ExpectThat(TaxLinesReusable.GetLatestTaxlinesYear()).Equal(2020);

EndProcedure

Procedure GetLatestTaxlinesYear_EmptyConstant() Export

	CBK_TestData.SetConstant("CurrentTaxYearForTaxLines", 0);

	Result = TaxLinesReusable.GetLatestTaxlinesYear();

	ExpectedYear = ?(Month(CurrentDate()) > 6, Year(CurrentDate()), Year(CurrentDate()) - 1);
	YAxUnit.ExpectThat(Result).Equal(ExpectedYear);
	YAxUnit.ExpectThat(Constants.CurrentTaxYearForTaxLines.Get()).Equal(ExpectedYear);

EndProcedure

Procedure GetListOfTaxLineYears() Export

	CBK_TestData.SetConstant("CurrentTaxYearForTaxLines", 2020);

	Result = TaxLinesReusable.GetListOfTaxLineYears();

	YAxUnit.ExpectThat(Result[Result.Count() - 1].Value).Equal(2020);
	YAxUnit.ExpectThat(Result[Result.Count() - 1].Presentation).Equal("2020");
	YAxUnit.ExpectThat(Result.Count()).Equal(2020 - Result[0].Value + 1);

EndProcedure

Procedure GetTableOfTaxLineYears() Export

	CBK_TestData.SetConstant("CurrentTaxYearForTaxLines", 2020);

	Result = TaxLinesReusable.GetTableOfTaxLineYears();

	YAxUnit.ExpectThat(Result.UnloadColumn("TaxLineYear")).Equal(TaxLinesReusable.GetListOfTaxLineYears().UnloadValues());

EndProcedure

Procedure GetListOfAvailableFormNames(TaxYear, FirstYear, LastYear, IsAvailable) Export

	FormName = "Test form";
	TaxLine = Catalogs.TaxLines.CreateItem();
	TaxLine.Description = "Test tax line";
	TaxLine.FormName    = FormName;
	FillPropertyValues(TaxLine.YearsApplied.Add(), New Structure("FirstYear, LastYear", FirstYear, LastYear));
	TaxLine.DataExchange.Load = True;
	TaxLine.Write();

	Result = TaxLinesReusable.GetListOfAvailableFormNames(TaxYear);

	YAxUnit.ExpectThat(FormNameIsInList(Result, FormName)).Equal(IsAvailable);

EndProcedure

#EndRegion

#Region Private

Function FormNameIsInList(List, FormName)

	For Each Item In List Do
		If TrimAll(Item.Value) = FormName Then
			Return True;
		EndIf;
	EndDo;

	Return False;

EndFunction

#EndRegion
