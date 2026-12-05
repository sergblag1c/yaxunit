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

#Region Public

// Builds the exception text about incorrect method call parameters
// 
// Parameters:
//  MethodName - String
//  Explanation - String
// 
// Returns:
//  String - Exception text
Function IncorrectMethodParameters(MethodName, Explanation = Undefined) Export
	
	Message = StrTemplate("Incorrect parameters of method `%1`", MethodName);
	Return YAxStrings.AppendString(Message, Explanation, ", ");
	
EndFunction

// Builds the exception text about an unsupported method call parameter value
// 
// Parameters:
//  MethodName - String
//  ParameterValue - Arbitrary
// 
// Returns:
//  String - Exception text
Function UnsupportedMethodParameter(MethodName, ParameterValue) Export
	
	Return StrTemplate("Unsupported parameter of method `%1` `%2`(%3)", MethodName, ParameterValue, TypeOf(ParameterValue));
	
EndFunction

// Builds the exception text about the method being unavailable in the given context
// 
// Parameters:
//  MethodName - String
//  ContextName - String
// 
// Returns:
//  String - Exception text
Function MethodNotAvailable(MethodName, ContextName = "web client") Export
	
	Return StrTemplate("Method `%1` is not available in/on %2", MethodName, ContextName);
	
EndFunction

#EndRegion
