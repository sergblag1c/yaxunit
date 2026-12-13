// Tests of CommonModule.PrintFormFunctions

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests
		.Tag("Print forms and email")
		.AddTestSuite("Common module PrintFormFunctions. All methods")
			.AddServerTest("CorrectNameStr", "CorrectNameStr(). Parts of the name, result")
				.WithParameters("Mr.", "John", "Smith", "Mr. John Smith")
				.WithParameters("", "John", "Smith", "John Smith")
				.WithParameters("", "", "Smith", "Smith")
			.AddServerTest("GetDescriptionContactPerson", "GetDescriptionContactPerson(). Address, contact person")
				.WithParameters("Bill", "Mr. John Smith")
				.WithParameters("Ship", "Mary Brown")
				.WithParameters("Other", "")
			.AddServerTest("SetPageSize", "SetPageSize(). Portrait Letter with equal margins")
			.AddServerTest("PutFooterOnSpreadsheet_NoFooter", "PutFooterOnSpreadsheet(). Empty spreadsheet when the footer is turned off")
	;

EndProcedure

Procedure CorrectNameStr(Salutation, FirstName, LastName, ExpectedName) Export

	YAxUnit.ExpectThat(PrintFormFunctions.CorrectNameStr(Salutation, FirstName, LastName)).Equal(ExpectedName);

EndProcedure

Procedure GetDescriptionContactPerson(AddressType, ExpectedName) Export

	Data = New Structure;
	Data.Insert("ThemBillSalutation", "Mr.");
	Data.Insert("ThemBillFirstName",  "John");
	Data.Insert("ThemBillLastName",   "Smith");
	Data.Insert("ThemShipSalutation", "");
	Data.Insert("ThemShipFirstName",  "Mary");
	Data.Insert("ThemShipLastName",   "Brown");

	YAxUnit.ExpectThat(PrintFormFunctions.GetDescriptionContactPerson(Data, AddressType)).Equal(ExpectedName);

EndProcedure

Procedure SetPageSize() Export

	Spreadsheet = New SpreadsheetDocument;

	PrintFormFunctions.SetPageSize(Spreadsheet);

	YAxUnit.ExpectThat(Spreadsheet.PageSize).Equal("Letter");
	YAxUnit.ExpectThat(Spreadsheet.PageOrientation = PageOrientation.Portrait).IsTrue();
	YAxUnit.ExpectThat(Spreadsheet.FitToPage).IsTrue();
	YAxUnit.ExpectThat(Spreadsheet.LeftMargin).Equal(10);
	YAxUnit.ExpectThat(Spreadsheet.RightMargin).Equal(10);

EndProcedure

Procedure PutFooterOnSpreadsheet_NoFooter() Export

	Result = PrintFormFunctions.PutFooterOnSpreadsheet(Undefined, New Structure("ShowFooter", False));

	YAxUnit.ExpectThat(Result.TableHeight).Equal(0);

EndProcedure

#EndRegion
