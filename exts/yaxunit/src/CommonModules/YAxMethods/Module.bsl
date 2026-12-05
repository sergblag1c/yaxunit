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

// Calls a configuration module method
// 
// Limitations:
// - The method is not available in the web client
// - The module must exist in the configuration
// - The method must be exported
// 
// Parameters:
//  ModuleName - String - Module name
//  MethodName - String - Method name
//  Parameters - Undefined - Call the method without parameters
//             - Array of Arbitrary - Method call parameters
//                 The ParameterArray function can be used as a parameter constructor, see ParameterArray
//
// Example:
// // Calling a method without parameters
// YAxMethods.CallModuleMethod("CommonModule", "MethodWithoutParameters");
//
// // Calling a method with parameters
// Parameters = YAxMethods.ParameterArray("Value1", 123);
// YAxMethods.CallModuleMethod("CommonModule", "MethodWithParameters", Parameters);
//
Procedure CallModuleMethod(ModuleName, MethodName, Parameters = Undefined) Export
	
#If WebClient Then
	Raise YAxExceptions.MethodNotAvailable("YAxMethods.CallModuleMethod");
#EndIf
	
	YAxMethodsInternal.ExecuteConfigurationMethod(ModuleName, MethodName, Parameters);
	
EndProcedure

// Calls a method of the specified object
// 
// Limitations:
// - The method is not available in the web client
// - The object must exist
// - The method must be exported
// 
// Parameters:
//  TargetObject - Arbitrary - Object whose method must be called
//  MethodName - String - Method name
//  Parameters - Undefined - Call the method without parameters
//             - Array of Arbitrary - Method call parameters
//                 The ParameterArray function can be used as a parameter constructor, see ParameterArray
//
// Example:
// // Calling an object method without parameters
// Catalog = Catalogs.Products.CreateItem();
// YAxMethods.CallObjectMethod(Catalog, "GetStructure");
//
// // Calling an object method with parameters
// Parameters = YAxMethods.ParameterArray("123");
// YAxMethods.CallObjectMethod(Catalogs.Products, "FindByCode", Parameters);
//
Procedure CallObjectMethod(TargetObject, MethodName, Parameters = Undefined) Export
	
#If WebClient Then
	Raise YAxExceptions.MethodNotAvailable("YAxMethods.CallObjectMethod");
#EndIf
	
	YAxMethodsInternal.ExecuteObjectMethod(TargetObject, MethodName, Parameters);
	
EndProcedure

// Builds an array of parameters. Used for teaching (setting up) Mockito.
// If a parameter is omitted, the default parameter value is used.
// 
// Limitations:
// - Maximum number of parameters is 10
// - Omitted parameters are replaced with the default value
// 
// Parameters:
//  Parameter1 - Arbitrary
//  Parameter2 - Arbitrary
//  Parameter3 - Arbitrary
//  Parameter4 - Arbitrary
//  Parameter5 - Arbitrary
//  Parameter6 - Arbitrary
//  Parameter7 - Arbitrary
//  Parameter8 - Arbitrary
//  Parameter9 - Arbitrary
//  Parameter10 - Arbitrary
// 
// Returns:
//  Array of Arbitrary - Array of parameters
//
// Example:
// // Building an array with two parameters
// Parameters = YAxMethods.ParameterArray("String", 123);
// // Result: ["String", 123]
//
// // Building an array with omitted parameters
// Parameters = YAxMethods.ParameterArray("First", , "Third");
// // Result: ["First", <default value>, "Third"]
//
//@skip-check method-too-many-params
// BSLLS:NumberOfOptionalParams-off
// BSLLS:NumberOfParams-off
// BSLLS:DuplicateStringLiteral-off
Function ParameterArray(Parameter1 = "_!%*",
						Parameter2 = "_!%*",
						Parameter3 = "_!%*",
						Parameter4 = "_!%*",
						Parameter5 = "_!%*",
						Parameter6 = "_!%*",
						Parameter7 = "_!%*",
						Parameter8 = "_!%*",
						Parameter9 = "_!%*",
						Parameter10 = "_!%*") Export
	
	Return YAxCommonInternal.ValueInArrayOrDefault(DefaultParameter(),
														Parameter1,
														Parameter2,
														Parameter3,
														Parameter4,
														Parameter5,
														Parameter6,
														Parameter7,
														Parameter8,
														Parameter9,
														Parameter10);
	
EndFunction
// BSLLS:DuplicateStringLiteral-on
// BSLLS:NumberOfParams-on
// BSLLS:NumberOfOptionalParams-on

// Returns the identifier of the default input parameter value.
//
// Returns:
//  String
//
// Examples:
//
// YAxTests.AddTest("Test1")
// 	.WithParameters(
// 		Mockito.DefaultParameter(),
// 		2); // One test will be registered with the parameters <default value>, 2
//
Function DefaultParameter() Export
	
	Return "<[DefaultInputParameterValue]>";
	
EndFunction

// Calls a configuration module function
// and returns the result of the method
// 
// Limitations:
// - The module must exist in the configuration
// - The function must be exported
// 
// Parameters:
//  ModuleName - String - Module name
//  MethodName - String - Method name
//  Parameters - Array of Arbitrary - Method parameters
// 
// Returns:
//  Arbitrary - Function result
//
// Example:
// // Calling a function without parameters
// Result = YAxMethods.CallConfigurationFunction("CommonModule", "GetValue");
//
// // Calling a function with parameters
// Parameters = YAxMethods.ParameterArray("Parameter1", 123);
// Result = YAxMethods.CallConfigurationFunction("CommonModule", "CalculateValue", Parameters);
//
Function CallConfigurationFunction(ModuleName, MethodName, Parameters = Undefined) Export
	
	Return YAxMethodsInternal.CallConfigurationFunction(ModuleName, MethodName, Parameters);
	
EndFunction

#EndRegion
