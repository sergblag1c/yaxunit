// Tests of CommonModule.AccountingSuiteClientServer

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests.InTransaction()
		.Tag("Common utilities")
		.AddTestSuite("Common module AccountingSuiteClientServer. Numbers and collections")
			.AddServerTest("FloorRounding", "FloorRounding(). Value, precision, result")
				.WithParameters(1.239, 2, 1.23)
				.WithParameters(1.2, 2, 1.2)
				.WithParameters(15.9, 0, 15)
				.WithParameters(-1.239, 2, -1.23)
			.AddServerTest("NormalizeArray", "NormalizeArray(). Deletes empty and repeated values")
			.AddServerTest("ConvertTableIntoArrayOfStructures", "ConvertTableIntoArrayOfStructures(). Keeps only the listed columns")
		.AddTestSuite("Common module AccountingSuiteClientServer. Dates")
			.AddServerTest("GetDateFromStringWithDefinedFormat", "GetDateFromStringWithDefinedFormat(). Text, format, date")
				.WithParameters("01/15/2024", "MMDDYYYY_Slashed", '20240115')
				.WithParameters("15-01-2024", "DDMMYYYY_Dashed", '20240115')
				.WithParameters("2024.01.15", "YYYYMMDD_Dotted", '20240115')
				.WithParameters("01/15/24", "MMDDYY_Slashed", '20240115')
				.WithParameters("1/5/24", "MDY_Slashed_Flexible", '20240105')
				.WithParameters("1/5/2024", "MDY_Slashed_Flexible", '20240105')
				.WithParameters("13/45/2024", "MMDDYYYY_Slashed", '00010101')
				.WithParameters("", "MMDDYYYY_Slashed", '00010101')
			.AddServerTest("GetFiscalYearTitle", "GetFiscalYearTitle(). Adds the name of the first month")
		.AddTestSuite("Common module AccountingSuiteClientServer. Presentations and required fields")
			.AddServerTest("GetDocumentPresentationPostfix", "GetDocumentPresentationPostfix(). New, existing and not numbered documents")
			.AddServerTest("CashSalePresentation", "CashSalePresentation(). Consignment sale, beginning of the text")
				.WithParameters(True, "Consignment sale ")
				.WithParameters(False, "Cash sale ")
			.AddServerTest("FederalTaxIDMask", "FederalTaxIDMask(). Type, mask")
				.WithParameters("EIN", "99-9999999")
				.WithParameters("SSN", "999-99-9999")
			.AddServerTest("RequiredUnits", "WeigthUoMRequired() and ThreeDimensionsUoMRequired(). Weight, width, required units")
				.WithParameters(0, 0, False, False)
				.WithParameters(5, 0, True, False)
				.WithParameters(0, 5, False, True)
			.AddServerTest("GetIncomeStatementAccountingTypes", "GetIncomeStatementAccountingTypes(). Six types without balance sheet types")
	;

EndProcedure

#Region Numbersandcollections

Procedure FloorRounding(Value, Precision, ExpectedValue) Export

	YAxUnit.ExpectThat(AccountingSuiteClientServer.FloorRounding(Value, Precision)).Equal(ExpectedValue);

EndProcedure

Procedure NormalizeArray() Export

	Array = New Array;
	Array.Add("A");
	Array.Add("");
	Array.Add(Undefined);
	Array.Add("B");
	Array.Add("A");

	AccountingSuiteClientServer.NormalizeArray(Array);

	YAxUnit.ExpectThat(StrConcat(Array, ",")).Equal("A,B");

EndProcedure

Procedure ConvertTableIntoArrayOfStructures() Export

	Table = New ValueTable;
	Table.Columns.Add("Code");
	Table.Columns.Add("Quantity");
	Row = Table.Add();
	Row.Code     = "A";
	Row.Quantity = 5;

	Result = AccountingSuiteClientServer.ConvertTableIntoArrayOfStructures(Table, "Code");

	YAxUnit.ExpectThat(Result.Count()).Equal(1);
	YAxUnit.ExpectThat(Result[0].Count()).Equal(1);
	YAxUnit.ExpectThat(Result[0].Code).Equal("A");

EndProcedure

#EndRegion

#Region Dates

Procedure GetDateFromStringWithDefinedFormat(Text, FormatName, ExpectedDate) Export

	Result = AccountingSuiteClientServer.GetDateFromStringWithDefinedFormat(Text, Enums.DefinedDateFormats[FormatName]);

	YAxUnit.ExpectThat(Result).Equal(ExpectedDate);

EndProcedure

Procedure GetFiscalYearTitle() Export

	YAxUnit.ExpectThat(AccountingSuiteClientServer.GetFiscalYearTitle(False, 4)).Equal("Fiscal year");
	YAxUnit.ExpectThat(AccountingSuiteClientServer.GetFiscalYearTitle(True, 4)).Equal("Fiscal year starts in " + Format('20240401', "DF=MMMM"));

EndProcedure

#EndRegion

#Region Presentationsandrequiredfields

Procedure GetDocumentPresentationPostfix() Export

	Date     = Format('20240115', "DLF=D");
	Existing = CBK_TestData.NotExistingDocument("Deposit");

	YAxUnit.ExpectThat(AccountingSuiteClientServer.GetDocumentPresentationPostfix(Existing, "15", '20240115')).Equal("#: 15 " + Date);
	YAxUnit.ExpectThat(AccountingSuiteClientServer.GetDocumentPresentationPostfix(Undefined, "15", '20240115')).Equal("#: 15 " + Date + " (New)");
	YAxUnit.ExpectThat(AccountingSuiteClientServer.GetDocumentPresentationPostfix(Existing, "", '20240115')).Equal("#: [auto-generated] " + Date);

EndProcedure

Procedure CashSalePresentation(IsConsignmentSale, ExpectedText) Export

	Data = New Structure("Ref, Number, Date, IsConsignmentSale",
		CBK_TestData.NotExistingDocument("CashSale"), "15", '20240115', IsConsignmentSale);

	YAxUnit.ExpectThat(StrStartsWith(AccountingSuiteClientServer.CashSalePresentation(Data), ExpectedText)).IsTrue();

EndProcedure

Procedure FederalTaxIDMask(TypeName, ExpectedMask) Export

	YAxUnit.ExpectThat(AccountingSuiteClientServer.FederalTaxIDMask(Enums.FederalIDType[TypeName])).Equal(ExpectedMask);

EndProcedure

Procedure RequiredUnits(Weight, Width, ExpectedWeightUnit, ExpectedDimensionUnit) Export

	Object = New Structure("Weight, Length, Width, Height", Weight, 0, Width, 0);

	YAxUnit.ExpectThat(AccountingSuiteClientServer.WeigthUoMRequired(Object)).Equal(ExpectedWeightUnit);
	YAxUnit.ExpectThat(AccountingSuiteClientServer.ThreeDimensionsUoMRequired(Object)).Equal(ExpectedDimensionUnit);

EndProcedure

Procedure GetIncomeStatementAccountingTypes() Export

	Result = AccountingSuiteClientServer.GetIncomeStatementAccountingTypes();

	YAxUnit.ExpectThat(Result.Count()).Equal(6);
	YAxUnit.ExpectThat(Result.Find(Enums.AccountTypes.Income)).IsNotUndefined();
	YAxUnit.ExpectThat(Result.Find(Enums.AccountTypes.Bank)).IsUndefined();

EndProcedure

#EndRegion

#EndRegion
