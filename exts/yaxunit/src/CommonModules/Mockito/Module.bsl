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

// BSLLS:CommentedCode-off

///////////////////////////////////////////////////////////////////
// Extends testing capabilities and lets you easily change the system behavior:
// 
// * substitute function results;
// * disable algorithms and checks;
// * raise exceptions when needed;
// * collect statistics on method calls.
// 
// For Mockito to work, the handled methods must be added to the extension as follows:
// 
// ```bsl
// &Around("ExecuteQuery")
// Function YAxExecuteQuery(ConnectionParameters, Resource, HTTPMethod, Parameters, BodyDescription, Headers) Export
// 	
// 	MethodParameters = Mockito.ParameterArray(ConnectionParameters, Resource, HTTPMethod, Parameters, BodyDescription, Headers);
// 	
// 	CancelExecution = False;
// 	Result = MockitoInterception.CallAnalysis(HTTPService, "ExecuteRequest", MethodParameters, CancelExecution);
// 	
// 	If Not CancelExecution Then
// 		Return ContinueCall(ConnectionParameters, Resource, HTTPMethod, Parameters, BodyDescription, Headers);
// 	Else
// 		Return Result;
// 	EndIf;
// 	
// EndFunction
// ```
///////////////////////////////////////////////////////////////////

// BSLLS:CommentedCode-on

#Region Public

// Starts Mockito training (setup).
// After this method call, a set of rules for substituting the system behavior follows.
// 
// Parameters:
//  MockedObject - Arbitrary - Object whose methods we want to substitute.
//  ResetOldSettings - Boolean - Whether to delete old settings for the object.
//        + `True` - all previous mocking settings of the object will be forgotten.
//        + `False` - the object will be additionally trained.
//
// Returns:
//  CommonModule.MockitoLearning - see MockitoLearning
Function Train(MockedObject, ResetOldSettings = True) Export
	
	Modes = MockitoInternal.OperatingModes();
	MockitoInternal.SetMode(Modes.Learning);
	
	Return MockitoLearning.Train(MockedObject, ResetOldSettings);
	
EndFunction

// Switches Mockito to the test run mode.
// 
// Important! Calling this method is mandatory before running a test method.
// 
// Parameters:
//  ResetStatistics - Boolean - Reset the statistics of previous runs
Procedure Run(ResetStatistics = True) Export
	
	Modes = MockitoInternal.OperatingModes();
	MockitoInternal.SetMode(Modes.Testing);
	
	If ResetStatistics Then
		MockitoInternal.ClearStatistics();
	EndIf;
	
EndProcedure

// Switches Mockito to the mode of verifying the call statistics collected during the run.
// 
// Parameters:
//  MockedObject - Arbitrary - Sets the object under test whose method calls will be verified.
//  Description  - String - Verification description that will be output when an error occurs
// Returns:
//  CommonModule.MockitoVerifications - see MockitoVerifications
Function Verify(MockedObject, Description = Undefined) Export
	
	Modes = MockitoInternal.OperatingModes();
	MockitoInternal.SetMode(Modes.Verification);
	
	Return MockitoVerifications.Verify(MockedObject, Description);
	
EndFunction

// Resets the settings and reinitializes Mockito.
Procedure Reset() Export
	
	MockitoInternal.ResetParameters();
	
EndProcedure

#Region ParameterConstructors

// Returns a parameter mask. Used during training and verifications to filter the method input parameters.
// 
// Indicates that any parameter can be passed to the method.
// Returns:
//  see MockitoInternal.ParameterMaskDescription
Function AnyParameter() Export
	
	ParameterMask = MockitoInternal.ParameterMaskDescription(MockitoInternal.ParameterConditionTypes().Any, 0);
	Return ParameterMask;
	
EndFunction

// Returns a parameter mask. Used during training and verifications to filter the method input parameters.
// 
// Indicates that a numeric parameter can be passed to the method.
// Returns:
//  see Mockito.TypedParameter
Function NumericParameter() Export
	
	Return TypedParameter(Type("Number"));
	
EndFunction

// Returns a parameter mask. Used during training and verifications to filter the method input parameters.
// 
// Indicates that a string parameter can be passed to the method
// Returns:
//  see Mockito.TypedParameter
Function StringParameter() Export
	
	Return TypedParameter(Type("String"));
	
EndFunction

// Returns a parameter mask. Used during training and verifications to filter the method input parameters.
// 
// Indicates that a parameter of the specified type can be passed to the method.
// 
// Parameters:
//  ParameterType - Type - Parameter type restriction.
// 
// Returns:
//  Structure - Parameter mask description:
// * Mode - String - Mask type  (value: `Type`)
// * Priority - Number - Mask priority, used when the value matches several masks  (value: `10`)
// * Type - Type - Type the parameter must match
Function TypedParameter(ParameterType) Export
	
	ParameterMask = MockitoInternal.ParameterMaskDescription(MockitoInternal.ParameterConditionTypes().Type, 10);
	ParameterMask.Insert("Type", ParameterType);
	
	Return ParameterMask;
	
EndFunction

// Builds an array of parameters. Used when training (setting up) Mockito.
// If a parameter is omitted, the mask AnyParameter is used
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
	
	Return YAxCommonInternal.ValueInArrayOrDefault(AnyParameter(),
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
// 		2); // One test will be registered with parameters <default value>, 2
//
Function DefaultParameter() Export
	
	Return YAxMethods.DefaultParameter();
	
EndFunction

#EndRegion

#EndRegion

#Region Internal

#Region Deprecated

// Deprecated. Call analysis.
// 
// Parameters:
//  MockedObject - Arbitrary
//  MethodName - Arbitrary
//  MethodParameters - Arbitrary
//  CancelExecution - Arbitrary
// 
// Returns:
//  Arbitrary - Substitute result of the method
Function CallAnalysis(MockedObject, MethodName, MethodParameters, CancelExecution) Export
	
	YAxMethodsInternal.DeprecatedMethodCall("Mockito.CallAnalysis", "MockitoInterception.CallAnalysis", "24.03");
	
	Return MockitoInternal.CallAnalysis(MockedObject, MethodName, MethodParameters, CancelExecution);
	
EndFunction

#EndRegion

#EndRegion
