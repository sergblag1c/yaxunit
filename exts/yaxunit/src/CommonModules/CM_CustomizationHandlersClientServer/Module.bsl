// Tests of CommonModule.CustomizationHandlersClientServer

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests
		.Tag("Customizations and extensions")
		.AddTestSuite("Common module CustomizationHandlersClientServer. ExtractedObjectPropertyValues()")
			.AddServerTest("ExtractedObjectPropertyValues", "ExtractedObjectPropertyValues(). Names as a string, an array and a structure")
			.AddServerTest("ExtractedObjectPropertyValues_Empty", "ExtractedObjectPropertyValues(). Empty structure without names, exception for a wrong type")
			.AddServerTest("ExtractedObjectPropertyValue", "ExtractedObjectPropertyValue(). Value of one property")
	;

EndProcedure

Procedure ExtractedObjectPropertyValues() Export

	Source = New Structure("First, Second", 1, 2);

	For Each Names In NamesOfDifferentTypes() Do
		Result = CustomizationHandlersClientServer.ExtractedObjectPropertyValues(Source, Names);
		YAxUnit.ExpectThat(Result.Count()).Equal(2);
		YAxUnit.ExpectThat(Result.First).Equal(1);
		YAxUnit.ExpectThat(Result.Missing).IsUndefined();
	EndDo;

EndProcedure

Procedure ExtractedObjectPropertyValues_Empty() Export

	YAxUnit.ExpectThat(CustomizationHandlersClientServer.ExtractedObjectPropertyValues(New Structure, "").Count()).Equal(0);
	YAxUnit.ExpectThat(CustomizationHandlersClientServer)
		.Method("ExtractedObjectPropertyValues").Parameter(New Structure).Parameter(5)
		.ThrowsException("Invalid Attributes parameter type");

EndProcedure

Procedure ExtractedObjectPropertyValue() Export

	YAxUnit.ExpectThat(CustomizationHandlersClientServer.ExtractedObjectPropertyValue(New Structure("First", 1), " First ")).Equal(1);

EndProcedure

#EndRegion

#Region Private

Function NamesOfDifferentTypes()

	Result = New Array;
	Result.Add("First, Missing");
	Result.Add(StrSplit("First,Missing", ","));
	Result.Add(New Structure("First, Missing"));

	Return Result;

EndFunction

#EndRegion
