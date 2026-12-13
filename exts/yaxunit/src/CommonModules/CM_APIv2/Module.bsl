// Tests of CommonModule.APIv2

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests
		.Tag("API, webhooks and data mart")
		.AddTestSuite("Common module APIv2. Descriptions of fields")
			.AddServerTest("GetEnumMap", "GetEnumMap(). Finds every value by its synonym")
			.AddServerTest("CompositeFields", "CompositeTypeMapping() and CharachteristicValueMapping(). Differ in the characteristic flag")
	;

EndProcedure

Procedure GetEnumMap() Export

	EnumMetadata = Metadata.Enums.InvoiceStatuses;

	Result = APIv2.GetEnumMap(EnumMetadata);

	YAxUnit.ExpectThat(Result.Count()).Equal(EnumMetadata.EnumValues.Count());
	For Each Value In EnumMetadata.EnumValues Do
		YAxUnit.ExpectThat(Result[Value.Synonym]).Equal(Enums.InvoiceStatuses[Value.Name]);
	EndDo;

EndProcedure

Procedure CompositeFields() Export

	Composite      = APIv2.CompositeTypeMapping("Field", "FieldType");
	Characteristic = APIv2.CharachteristicValueMapping("Field", "FieldType", "Characteristic", Undefined, True);

	YAxUnit.ExpectThat(Composite)
		.Property("Composite").IsTrue()
		.Property("Characteristic").IsFalse()
		.Property("Required").IsFalse();
	YAxUnit.ExpectThat(Characteristic)
		.Property("Composite").IsTrue()
		.Property("Characteristic").IsTrue()
		.Property("CharacteristicFieldName").Equal("Characteristic")
		.Property("Required").IsTrue();

EndProcedure

#EndRegion
