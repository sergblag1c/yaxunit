// Tests of CommonModule.CustomizationObjectsInternal

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests
		.Tag("Customizations and extensions")
		.AddTestSuite("Common module CustomizationObjectsInternal. Index of an array")
			.AddServerTest("FindRows", "FindRowsInArrayIndex() and FindRowsInArray(). Type, name, found row")
				.WithParameters("A", "One", 1)
				.WithParameters("A", "Two", 2)
				.WithParameters("B", "One", 3)
				.WithParameters("B", "Two", Undefined)
				.WithParameters("C", "One", Undefined)
			.AddServerTest("FindRowsInArrayIndex_SeveralRows", "FindRowsInArrayIndex(). CURRENT BEHAVIOR: returns only the first of the rows with the same key")
			.AddServerTest("FindRowsInArray_MissingProperty", "FindRowsInArray(). Nothing for a property that rows do not have")
			.AddServerTest("IndexElements", "AddIndexElement() and GetIndexElement(). Keep an element by several keys")
		.AddTestSuite("Common module CustomizationObjectsInternal. Other methods")
			.AddServerTest("IsCustomizationObject", "IsCustomizationObject(). Accepts a value and a type")
			.AddServerTest("CustomAttribute_ItemName", "CustomAttribute_ItemName(). Tabular section, item name")
				.WithParameters("", "cstm_Color")
				.WithParameters("LineItems", "LineItems_cstm_Color")
			.AddServerTest("AddCustomizationClassRowByJSON", "AddCustomizationClassRowByJSON(). Reads the description from a JSON string")
			.AddServerTest("JSON", "EncodeJSON() and JSONFromString(). Restore the value, Undefined for wrong JSON")
	;

EndProcedure

#Region Indexofanarray

Procedure FindRows(Type, Name, ExpectedID) Export

	Rows   = NewRows();
	Index  = CustomizationObjectsInternal.New_ArrayIndex(Rows, "Type, Name");
	Filter = New Structure("Type, Name", Type, Name);

	YAxUnit.ExpectThat(Index.ColumnsString).Equal("Type,Name");
	YAxUnit.ExpectThat(FoundID(CustomizationObjectsInternal.FindRowsInArrayIndex(Index, Filter))).Equal(ExpectedID);
	YAxUnit.ExpectThat(FoundID(CustomizationObjectsInternal.FindRowsInArray(Rows, Filter))).Equal(ExpectedID);

EndProcedure

// A row is added to the index only when its key is new, so the result differs from FindRowsInArray().
Procedure FindRowsInArrayIndex_SeveralRows() Export

	Rows   = NewRows();
	Index  = CustomizationObjectsInternal.New_ArrayIndex(Rows, "Type");
	Filter = New Structure("Type", "A");

	YAxUnit.ExpectThat(CustomizationObjectsInternal.FindRowsInArray(Rows, Filter).Count()).Equal(2);
	YAxUnit.ExpectThat(CustomizationObjectsInternal.FindRowsInArrayIndex(Index, Filter).Count()).Equal(1);

EndProcedure

Procedure FindRowsInArray_MissingProperty() Export

	YAxUnit.ExpectThat(CustomizationObjectsInternal.FindRowsInArray(NewRows(), New Structure("Missing", 1)).Count()).Equal(0);

EndProcedure

Procedure IndexElements() Export

	Index = New Map;

	CustomizationObjectsInternal.AddIndexElement(Index, "Element 1", "A", "B", "C");
	CustomizationObjectsInternal.AddIndexElement(Index, "Element 2", "D");

	YAxUnit.ExpectThat(CustomizationObjectsInternal.GetIndexElement(Index, "A", "B", "C")).Equal("Element 1");
	YAxUnit.ExpectThat(CustomizationObjectsInternal.GetIndexElement(Index, "D")).Equal("Element 2");
	YAxUnit.ExpectThat(CustomizationObjectsInternal.GetIndexElement(Index, "A", "Z")).IsUndefined();

EndProcedure

#EndRegion

#Region Othermethods

Procedure IsCustomizationObject() Export

	YAxUnit.ExpectThat(CustomizationObjectsInternal.IsCustomizationObject(Type("CatalogRef.CustomCatalog"))).IsTrue();
	YAxUnit.ExpectThat(CustomizationObjectsInternal.IsCustomizationObject(Documents.CustomDocument.EmptyRef())).IsTrue();
	YAxUnit.ExpectThat(CustomizationObjectsInternal.IsCustomizationObject(Catalogs.Companies.EmptyRef())).IsFalse();

EndProcedure

Procedure CustomAttribute_ItemName(TabularSection, ExpectedName) Export

	YAxUnit.ExpectThat(CustomizationObjectsInternal.CustomAttribute_ItemName("Color", TabularSection, "cstm_")).Equal(ExpectedName);

EndProcedure

Procedure AddCustomizationClassRowByJSON() Export

	Table = CustomizationObjectsInternal.New_CustomizationClassesTable();

	Result = CustomizationObjectsInternal.AddCustomizationClassRowByJSON(Table, "{""Name"":""Color"",""Extension"":""Test"",""Other"":1}");

	YAxUnit.ExpectThat(Table.Count()).Equal(1);
	YAxUnit.ExpectThat(Result.Name).Equal("Color");
	YAxUnit.ExpectThat(Result.Extension).Equal("Test");
	YAxUnit.ExpectThat(Result.JSON_Description.Other).Equal(1);

EndProcedure

Procedure JSON() Export

	YAxUnit.ExpectThat(CustomizationObjectsInternal.EncodeJSON(New Structure("a", 1))).Equal("{""a"":1}");
	YAxUnit.ExpectThat(CustomizationObjectsInternal.JSONFromString("{""a"":1}").a).Equal(1);
	YAxUnit.ExpectThat(CustomizationObjectsInternal.JSONFromString("{a")).IsUndefined();

EndProcedure

#EndRegion

#EndRegion

#Region Private

Function NewRows()

	Result = New Array;
	Result.Add(New Structure("Type, Name, ID", "A", "One", 1));
	Result.Add(New Structure("Type, Name, ID", "A", "Two", 2));
	Result.Add(New Structure("Type, Name, ID", "B", "One", 3));

	Return Result;

EndFunction

Function FoundID(Rows)

	Return ?(Rows.Count() = 0, Undefined, Rows[0].ID);

EndFunction

#EndRegion
