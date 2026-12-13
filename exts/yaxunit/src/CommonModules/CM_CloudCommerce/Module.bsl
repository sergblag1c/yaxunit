// Tests of CommonModule.CloudCommerce

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests
		.Tag("Third-party integrations")
		.AddTestSuite("Common module CloudCommerce. All methods")
			.AddServerTest("BeautifyOrderStatus", "BeautifyOrderStatus(). Replaces underscores")
			.AddServerTest("ObjectHasField", "ObjectHasField(). Finds an existing field, also an empty one")
			.AddServerTest("GetAddressFields", "GetAddressFields(). Attributes of the Addresses catalog")
	;

EndProcedure

Procedure BeautifyOrderStatus() Export

	YAxUnit.ExpectThat(CloudCommerce.BeautifyOrderStatus("awaiting_payment_now")).Equal("awaiting payment now");

EndProcedure

Procedure ObjectHasField() Export

	Object = New Structure("First", Undefined);

	YAxUnit.ExpectThat(CloudCommerce.ObjectHasField(Object, "First")).IsTrue();
	YAxUnit.ExpectThat(CloudCommerce.ObjectHasField(Object, "Second")).IsFalse();

EndProcedure

Procedure GetAddressFields() Export

	For Each Field In CloudCommerce.GetAddressFields() Do
		YAxUnit.ExpectThat(Metadata.Catalogs.Addresses.Attributes.Find(Field), Field).IsNotUndefined();
	EndDo;

EndProcedure

#EndRegion
