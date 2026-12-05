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

// Check the parameter type.
// 
// Parameters:
//  Value - Arbitrary
//  ExpectedType - Type, TypeDescription - Expected type or type description
//               - String - Type names separated by commas
//  MethodName - String
//  ParameterName - String
//  IfSet - Boolean - Perform the check only if the value is not Undefined
Procedure CheckParameterType(Value, ExpectedType, MethodName, ParameterName, IfSet = False) Export
	
	If IfSet And Value = Undefined Then
		Return;
	EndIf;
	
	Matches = ValueTypeMatches(Value, ExpectedType);
	
	If Not Matches Then
		ErrorText = StrTemplate("Invalid type of parameter `%1` of method `%2`. The method expects `%3`, got `%4` (%5)",
								ParameterName,
								MethodName,
								ExpectedType,
								TypeOf(Value),
								Value);
		Raise ErrorText;
	EndIf;
	
EndProcedure

Function ValueTypeMatches(Value, ExpectedType) Export
	
	ExpectedTypeKind = TypeOf(ExpectedType);
	
	If ExpectedTypeKind = Type("String") Then
		If StrFind(ExpectedType, ",") Then
			ExpectedType = New TypeDescription(ExpectedType);
			ExpectedTypeKind = Type("TypeDescription");
		Else
			ExpectedType = Type(ExpectedType);
			ExpectedTypeKind = Type("Type");
		EndIf;
	EndIf;
	
	ValueType = TypeOf(Value);
	
	If ExpectedTypeKind = Type("TypeDescription") Then
		// ContainsType is not suitable: it always returns true when Type("Undefined") is checked
		Matches = ExpectedType.Types().Find(ValueType) <> Undefined
			And ExpectedType.AdjustValue(Value) = Value;
	Else
		Matches = ValueType = ExpectedType;
	EndIf;
	
	Return Matches;
	
EndFunction

#EndRegion
