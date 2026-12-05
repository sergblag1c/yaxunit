//©///////////////////////////////////////////////////////////////////////////©//
//
//  Copyright 2021-2024 BIA-Technologies Limited Liability Company
//
//  Licensed under the Apache License, Version 2.0 (the "License");
//  you may not use this file except in compliance with the License.
//  You may obtain a copy of the License at
//
//      http://www.apache.org/licenses/LICENSE-2.0
//
//  Unless required by applicable law or agreed to in writing, software
//  distributed under the License is distributed on an "AS IS" BASIS,
//  WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
//  See the License for the specific language governing permissions and
//  limitations under the License.
//
//©///////////////////////////////////////////////////////////////////////////©//

#Region Internal

Procedure ExecutableScenarios() Export
	
	YAxTests
		.AddTest("Variants")
		.AddTest("AddCombinations_2x3").Presentation("Combination of two attributes with 3 values")
		.AddTest("AddCombinations_3x2").Presentation("Combination of three attributes with 2 values")
		.AddTest("AddCombinations_1x1").Presentation("Combination of a single attribute")
		.AddTest("AddCombinations_DifferentDimension").Presentation("Combination of three attributes with a different number of values")
		.AddTest("AddCombinations_ParameterTypeCheck")
		.AddTest("Add")
		.AddTest("GetVariants");
	
EndProcedure

Procedure Variants() Export
	
	YAxVariantBuilder.Variants("P1, P2, P3");
	
	VariantContext = YAxContextInternal.ContextValue("TestVariants");
	YAxUnit.ExpectThat(VariantContext)
		.Filled()
		.HasType("Structure")
		.Property("AttributeNamesString")
			.Equal("P1, P2, P3")
		.Property("Attributes")
			.Equal(YAxCollections.ValueToArray("P1", "P2", "P3"))
		.Property("Variants")
			.HasType("Array")
			.NotFilled()
		.Property("AttributeCount")
			.Equal(3);
	
EndProcedure

Procedure AddCombinations_2x3() Export
	
	AttributeValues1 = YAxCollections.ValueToArray(1, 2, 3);
	AttributeValues2 = YAxCollections.ValueToArray(11, 12, 13);
	
	ExpectedResult = New Array(9);
	ExpectedResult[0] = New Structure("P1, P2", 1, 11);
	ExpectedResult[1] = New Structure("P1, P2", 1, 12);
	ExpectedResult[2] = New Structure("P1, P2", 1, 13);
	ExpectedResult[3] = New Structure("P1, P2", 2, 11);
	ExpectedResult[4] = New Structure("P1, P2", 2, 12);
	ExpectedResult[5] = New Structure("P1, P2", 2, 13);
	ExpectedResult[6] = New Structure("P1, P2", 3, 11);
	ExpectedResult[7] = New Structure("P1, P2", 3, 12);
	ExpectedResult[8] = New Structure("P1, P2", 3, 13);
	
	Variants = YAxVariantBuilder.Variants("P1, P2")
		.AddCombinations(AttributeValues1, AttributeValues2)
		.GetVariants();
	
	YAxUnit.ExpectThat(Variants)
		.HasType("Array")
		.HasLength(9)
		.Equal(ExpectedResult);
	
EndProcedure

Procedure AddCombinations_3x2() Export
	
	AttributeValues1 = YAxCollections.ValueToArray(1, 2);
	AttributeValues2 = YAxCollections.ValueToArray(11, 12);
	AttributeValues3 = YAxCollections.ValueToArray(21, 22);
	
	ExpectedResult = New Array(8);
	ExpectedResult[0] = New Structure("P1, P2, P3", 1, 11, 21);
	ExpectedResult[1] = New Structure("P1, P2, P3", 1, 11, 22);
	ExpectedResult[2] = New Structure("P1, P2, P3", 1, 12, 21);
	ExpectedResult[3] = New Structure("P1, P2, P3", 1, 12, 22);
	ExpectedResult[4] = New Structure("P1, P2, P3", 2, 11, 21);
	ExpectedResult[5] = New Structure("P1, P2, P3", 2, 11, 22);
	ExpectedResult[6] = New Structure("P1, P2, P3", 2, 12, 21);
	ExpectedResult[7] = New Structure("P1, P2, P3", 2, 12, 22);
	
	Variants = YAxVariantBuilder.Variants("P1, P2, P3")
		.AddCombinations(AttributeValues1, AttributeValues2, AttributeValues3)
		.GetVariants();
	
	YAxUnit.ExpectThat(Variants)
		.HasType("Array")
		.HasLength(8)
		.Equal(ExpectedResult);
	
EndProcedure

Procedure AddCombinations_1x1() Export
	
	AttributeValues1 = YAxCollections.ValueToArray(1);
	
	ExpectedResult = New Array(1);
	ExpectedResult[0] = New Structure("P1", 1);
	
	Variants = YAxVariantBuilder.Variants("P1")
		.AddCombinations(AttributeValues1)
		.GetVariants();
	
	YAxUnit.ExpectThat(Variants)
		.HasType("Array")
		.HasLength(1)
		.Equal(ExpectedResult);
	
EndProcedure

Procedure AddCombinations_DifferentDimension() Export
	
	AttributeValues1 = YAxCollections.ValueToArray(1);
	AttributeValues2 = YAxCollections.ValueToArray(11, 12);
	AttributeValues3 = YAxCollections.ValueToArray(21, 22, 23);
	
	ExpectedResult = New Array(6);
	ExpectedResult[0] = New Structure("P1, P2, P3", 1, 11, 21);
	ExpectedResult[1] = New Structure("P1, P2, P3", 1, 11, 22);
	ExpectedResult[2] = New Structure("P1, P2, P3", 1, 11, 23);
	ExpectedResult[3] = New Structure("P1, P2, P3", 1, 12, 21);
	ExpectedResult[4] = New Structure("P1, P2, P3", 1, 12, 22);
	ExpectedResult[5] = New Structure("P1, P2, P3", 1, 12, 23);
	
	Variants = YAxVariantBuilder.Variants("P1, P2, P3")
		.AddCombinations(AttributeValues1, AttributeValues2, AttributeValues3)
		.GetVariants();
	
	YAxUnit.ExpectThat(Variants)
		.HasType("Array")
		.HasLength(6)
		.Equal(ExpectedResult);
	
EndProcedure

Procedure Add() Export
	
	Variants = YAxVariantBuilder.Variants("P1, P2, P3")
		.Add(1, , 3, 4)
		.GetVariants();
	
	YAxUnit.ExpectThat(Variants)
		.HasType("Array")
		.HasLength(1)
		.Equal(YAxCollections.ValueToArray(New Structure("P1, P2, P3", 1, Undefined, 3)));
	
EndProcedure

Procedure GetVariants() Export
	
	Variants = YAxVariantBuilder.Variants("P1, P2, P3")
		.GetVariants();
	
	YAxUnit.ExpectThat(Variants)
		.HasType("Array")
		.HasLength(0);
	
EndProcedure

Procedure AddCombinations_ParameterTypeCheck() Export
	
	Variants = YAxVariantBuilder.Variants("P1, P2, P3");
	
	ErrorText = StrTemplate("Invalid type of parameter `Parameter2Values` of method `AddCombinations`. The method expects `%1`, got `%2` (%3)",
							Type("Array"),
							Type("Number"),
							2);
	YAxUnit.ExpectThat(Variants)
		.Method("AddCombinations", YAxCollections.ValueToArray(New Array, 2, 3))
		.ThrowsException(ErrorText);
	
EndProcedure

#EndRegion
