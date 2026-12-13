// Tests of posting of Document.CustomDocument

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests.InTransaction()
		.Tag("Customizations and extensions")
		.AddTestSuite("Document CustomDocument posting. All tests")
			.Before("TurnOptionsOff").After("RestoreFunctionalOptions")
			.AddServerTest("RecordsOfCustomization", "Posting. Writes the records passed by a customization with the attribute mapping of its class")
			.AddServerTest("NoRecords", "Posting. Writes nothing when a customization passes no records")
			.AddServerTest("Unposting", "Clearing the posting. Removes the records")
	;

EndProcedure

#Region SuiteHandlers

Procedure TurnOptionsOff() Export

	CBK_TestPosting.SetFunctionalOptions();

EndProcedure

Procedure RestoreFunctionalOptions() Export

	CBK_TestData.RestoreFunctionalOptionConstants();

EndProcedure

#EndRegion

#Region AllTests

Procedure RecordsOfCustomization() Export

	Data = CBK_TestPosting.NewAccountingData();

	Document = NewDocument(Data);
	CBK_TestPosting.Post(Document);

	YAxUnit.ExpectThat(CBK_TestPosting.Records(Document.Ref, "CustomAccumulationRegister", "CustomizationClass, SetName, RefDimension1", "Resource1", Data))
		.Equal("CustomizationClass TestSet Customer 5");

EndProcedure

Procedure NoRecords() Export

	Data = CBK_TestPosting.NewAccountingData();

	Document = NewDocument(Data);
	Document.AdditionalProperties.Delete("CustomRegisterRecords");
	CBK_TestPosting.Post(Document);

	YAxUnit.ExpectThat(CBK_TestPosting.AllRecords(Document.Ref, Data)).Equal("");

EndProcedure

Procedure Unposting() Export

	Data = CBK_TestPosting.NewAccountingData();

	Document = NewDocument(Data);
	CBK_TestPosting.Post(Document);
	CBK_TestPosting.Unpost(Document.Ref);

	YAxUnit.ExpectThat(CBK_TestPosting.AllRecords(Document.Ref, Data)).Equal("");

EndProcedure

#EndRegion

#EndRegion

#Region Private

// A document of a class with two attributes that are stored in the fields of the custom register.
Function NewDocument(Data)

	RegisterName = "AccumulationRegister.CustomAccumulationRegister";

	Class = CBK_TestData.NewCatalogItem("CustomizationsClasses", "TestClass", New Structure("API_Version, Name", 2, "TestClass"));
	Data.Insert("CustomizationClass", Class);

	ClassObject = Class.GetObject();
	For Each Attribute In New Structure("Total, Company", "Resource1", "RefDimension1") Do
		FillPropertyValues(ClassObject.Attributes.Add(), New Structure("Name, SourceAttribute, SourceFullName, SourceSetName",
			Attribute.Key, Attribute.Value, RegisterName, "TestSet"));
	EndDo;
	ClassObject.DataExchange.Load = True;
	ClassObject.Write();

	Rows = New Array;
	Rows.Add(New Structure("SetName, Company, Total", "TestSet", Data.Customer, 5));
	RecordSets = New Array;
	RecordSets.Add(New Structure("CustomRegisterName, CustomizationClass, CustomTabularSection, Rows", RegisterName, Class, "", Rows));
	CustomRecords = New Map;
	CustomRecords.Insert(RegisterName, RecordSets);

	Document = CBK_TestPosting.NewDocumentObject("CustomDocument", '20240110', Data, New Structure("CustomizationClass", Class));
	Document.AdditionalProperties.Insert("CustomRegisterRecords", CustomRecords);

	Return Document;

EndFunction

#EndRegion
