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

// Formatted assertion error text.
// 
// Parameters:
//  CheckDescription - see YAxFactoryInternal.CheckDescription
//  ExpectationText - String - The expectation description
//  CheckObject - String - The check object
// 
// Returns:
//  String - The formatted assertion error text
Function FormattedAssertionErrorText(Val CheckDescription, ExpectationText, CheckObject) Export
	
	If TypeOf(CheckDescription.CheckedObject.PropertyName) = Type("Number") Then
		
		PropertyIndexInsert = StrTemplate(" contains the value at index `%1`, which", CheckDescription.CheckedObject.PropertyName);

	ElsIf ValueIsFilled(CheckDescription.CheckedObject.PropertyName) Then

		PropertyIndexInsert = StrTemplate(" contains the property `%1`, which", CheckDescription.CheckedObject.PropertyName);

	Else
		PropertyIndexInsert = "";
	EndIf;
	
	If ValueIsFilled(CheckDescription.CheckedObject.Presentation) Then
		ValueText = CheckDescription.CheckedObject.Presentation;
	Else
		ValueText = ValuePresentation(CheckDescription.CheckedObject.Value);
	EndIf;
	
	// Message header
	MessageText = "";
	
	// Message body
	MessageText = StrTemplate("expected that %1 %2%3 %4, but it is not so.",
	                           CheckObject,
	                           ValueText,
	                           PropertyIndexInsert,
	                           ExpectationText);
	
	Return MessageText;
	
EndFunction

// Event error message.
// 
// Parameters:
//  EventName - String
//  Error - String - The error text
//        - ErrorInfo - the execution error
// 
// Returns:
//  String -  The event error message
Function EventErrorMessage(EventName, Error) Export
	
	ErrorType = YAxFactoryInternal.ErrorTypes().EventHandlingError;
	Return StrTemplate("%1 '%2': %3", ErrorType, EventName, BriefErrorMessage(Error));
	
EndFunction

Function BriefErrorMessage(Error) Export
	
	If IsErrorInfo(Error) Then
		Return BriefErrorDescription(Error);
	Else
		Return Error;
	EndIf;
	
EndFunction

// Builds the string presentation of a value. For values converted to empty strings, adds the type description.
// 
// Parameters:
//  Value - Arbitrary -  The value
// 
// Returns:
//  String -  The value presentation
Function ValuePresentation(Value) Export
	
	ValueText = String(Value);
	ValueType = TypeOf(Value);
	
	If IsBlankString(ValueText) Then
		TypeName = String(ValueType);
		Return StrTemplate("`<Empty value, Type: %1>`", TypeName);
	Else
		Return StrTemplate("`%1`", ValueText);
	EndIf;
	
EndFunction

// Substitutes the passed value for the parameter in the passed template. 
// 
// Parameters:
//  StringTemplate - String - The string template the parameter must be substituted into.
//  ParameterValue - Arbitrary - The parameter value substituted into the template.
// 
// Returns:
//	String - If the template text contains the `%1` parameter, it is replaced with the passed value,
//		otherwise the template text is returned unchanged. 
//  
Function SubstituteValuePresentationInTemplate(StringTemplate, ParameterValue) Export
	
	Return StrReplace(StringTemplate, "%1", ValuePresentation(ParameterValue));
	
EndFunction

#EndRegion

#Region Private

Function IsErrorInfo(Error) Export
	
	Return TypeOf(Error) = Type("ErrorInfo");
	
EndFunction

#EndRegion
