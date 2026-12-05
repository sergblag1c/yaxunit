//©///////////////////////////////////////////////////////////////////////////©//
//
//  Copyright 2021-2025 BIA-Technologies Limited Liability Company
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

#Region Public

// Initializes a new variant builder
// 
// Parameters:
//  AttributeNames - String - Comma-separated variant attribute names.
// 
// Returns:
//  CommonModule.YAxVariantBuilder - see YAxVariantBuilder.
Function Variants(AttributeNames) Export
	
	Try
		//@skip-check module-unused-local-variable
		Check = New Structure(AttributeNames);
	Except
		Raise "Invalid variant attribute names: " + AttributeNames;
	EndTry;
	
	VariantData = New Structure("AttributeNamesString, Variants, AttributeCount", AttributeNames, New Array());
	VariantData.Insert("Attributes", StrSplit(AttributeNames, ", ", False));
	
	VariantData.AttributeCount = VariantData.Attributes.Count();
	
	YAxContextInternal.SetContextValue(ContextKey(), VariantData);
	
	Return YAxVariantBuilder;
	
EndFunction

// Adds a new variant
// 
// Parameters:
//  Parameter1 - Arbitrary
//  Parameter2 - Arbitrary
//  Parameter3 - Arbitrary
//  Parameter4 - Arbitrary
//  Parameter5 - Arbitrary
//  Parameter6 - Arbitrary
//  Parameter7 - Arbitrary
// 
// Returns:
//  CommonModule.YAxVariantBuilder - see YAxVariantBuilder.
//@skip-check method-too-many-params
Function Add(Parameter1, // BSLLS:NumberOfOptionalParams-off
			 Parameter2 = Undefined,
			 Parameter3 = Undefined,
			 Parameter4 = Undefined,
			 Parameter5 = Undefined,
			 Parameter6 = Undefined,
			 Parameter7 = Undefined) Export
// BSLLS:MagicNumber-off	
// BSLLS:NumberOfValuesInStructureConstructor-off
	VariantData = YAxContextInternal.ContextValue(ContextKey());
	
	If VariantData.AttributeCount = 1 Then
		Variant = New Structure(VariantData.AttributeNamesString, Parameter1);
	ElsIf VariantData.AttributeCount = 2 Then
		Variant = New Structure(VariantData.AttributeNamesString, Parameter1, Parameter2);
	ElsIf VariantData.AttributeCount = 3 Then
		Variant = New Structure(VariantData.AttributeNamesString, Parameter1, Parameter2, Parameter3);
	ElsIf VariantData.AttributeCount = 4 Then
		Variant = New Structure(VariantData.AttributeNamesString, Parameter1, Parameter2, Parameter3, Parameter4);
	ElsIf VariantData.AttributeCount = 5 Then
		Variant = New Structure(VariantData.AttributeNamesString, Parameter1, Parameter2, Parameter3, Parameter4, Parameter5);
	ElsIf VariantData.AttributeCount = 6 Then
		Variant = New Structure(VariantData.AttributeNamesString, Parameter1, Parameter2, Parameter3, Parameter4, Parameter5, Parameter6);
	ElsIf VariantData.AttributeCount = 7 Then
		Variant = New Structure(VariantData.AttributeNamesString, Parameter1, Parameter2, Parameter3, Parameter4, Parameter5, Parameter6, Parameter7);
	EndIf;
// BSLLS:NumberOfValuesInStructureConstructor-on
// BSLLS:MagicNumber-on	
	VariantData.Variants.Add(Variant);
	
	Return YAxVariantBuilder;
	
EndFunction

// Adds variants for every possible value passed in the parameters.
// 
// Parameters:
//  Parameter1Values - Array of Arbitrary - Available values for the first parameter
//  Parameter2Values - Array of Arbitrary - Available values for the second parameter
//  Parameter3Values - Array of Arbitrary - Available values for the third parameter
//  Parameter4Values - Array of Arbitrary - Available values for the fourth parameter
//  Parameter5Values - Array of Arbitrary - Available values for the fifth parameter
//  Parameter6Values - Array of Arbitrary - Available values for the sixth parameter
//  Parameter7Values - Array of Arbitrary - Available values for the seventh parameter
// 
// Returns:
//  CommonModule.YAxVariantBuilder - see YAxVariantBuilder.
// Examples:
//   Attribute1Values = YAxCollections.ValueToArray(1, 2, 3);
//   Attribute2Values = YAxCollections.ValueToArray(11, 12, 13);
//   Variants = YAxVariantBuilder.Variants("P1, P2")
//       .AddCombinations(Attribute1Values, Attribute2Values)
//       .GetVariants();
//   // The resulting array of variants:
//   [{ "P1: 1, P2": 11 },
//    { "P1: 1, P2": 12 },
//    { "P1: 1, P2": 13 },
//    { "P1: 2, P2": 11 },
//    { "P1: 2, P2": 12 },
//    { "P1: 2, P2": 13 },
//    { "P1: 3, P2": 11 },
//    { "P1: 3, P2": 12 },
//    { "P1: 3, P2": 13 }]
//@skip-check method-too-many-params
Function AddCombinations(Parameter1Values, // BSLLS:NumberOfOptionalParams-off
						 Parameter2Values = Undefined,
						 Parameter3Values = Undefined,
						 Parameter4Values = Undefined,
						 Parameter5Values = Undefined,
						 Parameter6Values = Undefined,
						 Parameter7Values = Undefined) Export
	
	ParametersCount = 7;
	
	AllParameters = New Array(ParametersCount);
	AllParameters[0] = Parameter1Values;
	AllParameters[1] = Parameter2Values;
	AllParameters[2] = Parameter3Values;
	AllParameters[3] = Parameter4Values;
	AllParameters[4] = Parameter5Values;
	AllParameters[5] = Parameter6Values;
	AllParameters[6] = Parameter7Values;
	
	VariantParameters = YAxContextInternal.ContextValue(ContextKey());
	ParameterValues = New Array(VariantParameters.AttributeCount);
	
	For Index = 0 To VariantParameters.AttributeCount - 1 Do
		YAxChecksInternal.CheckParameterType(AllParameters[Index], Type("Array"), "AddCombinations", "Parameter" + (Index + 1) + "Values");
		ParameterValues[Index] = AllParameters[Index];
	EndDo;
	
	AddVariants(VariantParameters.Variants,
				ParameterValues,
				VariantParameters.Attributes,
				0,
				New Structure(VariantParameters.AttributeNamesString));
	
	Return YAxVariantBuilder;
	
EndFunction

// Variant list.
// 
// Returns:
//  Array of Structure
Function GetVariants() Export
	
	Return YAxContextInternal.ContextValue(ContextKey()).Variants;
	
EndFunction

#EndRegion

#Region Private

Function ContextKey()
	
	Return "TestVariants";
	
EndFunction

Procedure AddVariants(VariantList, ParameterValues, Keys, Index, BaseStructure)
	
	IsLastIteration = Index = Keys.UBound();
	AttributeName = Keys[Index];
	
	For Each Value In ParameterValues[Index] Do
		
		BaseStructure[AttributeName] = Value;
		
		If IsLastIteration Then
			Variant = YAxCollections.CopyStructure(BaseStructure);
			VariantList.Add(Variant);
		Else
			AddVariants(VariantList, ParameterValues, Keys, Index + 1, BaseStructure);
		EndIf;
		
	EndDo;
	
EndProcedure

#EndRegion
