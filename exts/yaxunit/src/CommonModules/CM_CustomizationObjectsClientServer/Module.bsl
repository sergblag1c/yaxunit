// Tests of CommonModule.CustomizationObjectsClientServer

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests
		.Tag("Customizations and extensions")
		.AddTestSuite("Common module CustomizationObjectsClientServer. SerializedValueTypeOf()")
			.AddServerTest("SerializedValueTypeOf", "SerializedValueTypeOf(). Names of collection types")
	;

EndProcedure

Procedure SerializedValueTypeOf() Export

	YAxUnit.ExpectThat(CustomizationObjectsClientServer.SerializedValueTypeOf(New Array))
		.Equal(CustomizationObjectsClientServer.SerializedValueTypeArray());
	YAxUnit.ExpectThat(CustomizationObjectsClientServer.SerializedValueTypeOf(New Map))
		.Equal(CustomizationObjectsClientServer.SerializedValueTypeMap());
	YAxUnit.ExpectThat(CustomizationObjectsClientServer.SerializedValueTypeOf(New Structure))
		.Equal(CustomizationObjectsClientServer.SerializedValueTypeStructure());
	YAxUnit.ExpectThat(CustomizationObjectsClientServer.SerializedValueTypeOf(New ValueList))
		.Equal(CustomizationObjectsClientServer.SerializedValueTypeValueList());
	YAxUnit.ExpectThat(CustomizationObjectsClientServer.SerializedValueTypeOf(New ValueTable))
		.Equal(CustomizationObjectsClientServer.SerializedValueTypeValueTable());
	YAxUnit.ExpectThat(CustomizationObjectsClientServer.SerializedValueTypeOf("A")).IsUndefined();

EndProcedure

#EndRegion
