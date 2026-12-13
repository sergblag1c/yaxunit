// Tests of CommonModule.AvaTaxServer

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests
		.Tag("Sales tax")
		.AddTestSuite("Common module AvaTaxServer. All methods")
			.AddServerTest("ReadStructureValuesSafely", "ReadStructureValuesSafely(). Fills only the keys that exist in the source")
			.AddServerTest("GetErrorMessage", "GetErrorMessage(). Joins the parts of the error")
			.AddServerTest("GetErrorMessage_NoMessages", "GetErrorMessage(). Standard text when there is no list of errors")
			.AddServerTest("AddressValidationForCountryEnabled", "AddressValidationForCountryEnabled(). Country, result")
				.WithParameters("US", True)
				.WithParameters("CA", True)
				.WithParameters("DE", False)
			.AddServerTest("AddressValidationForCountryEnabled_NoCountry", "AddressValidationForCountryEnabled(). True without a country")
	;

EndProcedure

Procedure ReadStructureValuesSafely() Export

	Destination = New Structure("First, Second", 0, 5);

	AvaTaxServer.ReadStructureValuesSafely(New Structure("First, Third", 1, 3), Destination);

	YAxUnit.ExpectThat(Destination.Count()).Equal(2);
	YAxUnit.ExpectThat(Destination)
		.Property("First").Equal(1)
		.Property("Second").Equal(5);

EndProcedure

Procedure GetErrorMessage() Export

	Messages = New Array;
	Messages.Add(New Structure("Source, Summary, RefersTo", "Avalara", "Wrong address.", "Line1"));

	Result = AvaTaxServer.GetErrorMessage(Messages, "Address validation", Undefined);

	YAxUnit.ExpectThat(StrStartsWith(Result, "During the address validation an error(s) occured.")).IsTrue();
	YAxUnit.ExpectThat(StrFind(Result, "Avalara: Wrong address. Refers to: Line1.") > 0).IsTrue();

EndProcedure

Procedure GetErrorMessage_NoMessages() Export

	YAxUnit.ExpectThat(AvaTaxServer.GetErrorMessage(Undefined, "Address validation", Undefined)).Equal("An unknown error occured");

EndProcedure

Procedure AddressValidationForCountryEnabled(CountryCode, ExpectedResult) Export

	YAxUnit.ExpectThat(AvaTaxServer.AddressValidationForCountryEnabled(New Structure("Code", CountryCode))).Equal(ExpectedResult);

EndProcedure

Procedure AddressValidationForCountryEnabled_NoCountry() Export

	YAxUnit.ExpectThat(AvaTaxServer.AddressValidationForCountryEnabled(Catalogs.Countries.EmptyRef())).IsTrue();

EndProcedure

#EndRegion
