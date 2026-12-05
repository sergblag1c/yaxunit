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

#Region Internal

Procedure DeprecatedMethodCall(DeprecatedMethod, RecommendedMethod, Version) Export
	
	MessageText = StrTemplate("The deprecated method '%1' is used. It will be removed in future releases", DeprecatedMethod);
	
	If ValueIsFilled(RecommendedMethod) Then
		MessageText = StrTemplate("%1. It is recommended to use '%2'", MessageText, RecommendedMethod);
	EndIf;
	
	YAxLogging.Warning(MessageText);
	
	If YAxStrings.CompareVersions(Version, DeprecatedUsageProhibitionVersion()) <= 0 Then
		Raise MessageText;
	Else
		YAxCommon.MessageToUser(MessageText);
	EndIf;
	
EndProcedure

#Region MethodChecks

// ModuleMethodExists
// Checks whether the module has a public (export) method
//
// Parameters:
//  ModuleName - String - The name of the module to search the method in
//  MethodName - String - The name of the method to search for
//  Cache - Boolean - Whether to cache the check result
//
// Returns:
//  Boolean - The method was found
Function ModuleMethodExists(ModuleName, MethodName, Cache = True) Export
	
	YAxChecksInternal.CheckParameterType(ModuleName, Type("String"), "YAxCommon.ModuleMethodExists", "ModuleName");
	YAxChecksInternal.CheckParameterType(MethodName, Type("String"), "YAxCommon.ModuleMethodExists", "MethodName");
	
	If Cache Then
		Return YAxInternalReusable.ModuleMethodExists(ModuleName, MethodName);
	EndIf;
	
	FullMethodName = StrTemplate("%1.%2", ModuleName, MethodName);
	Algorithm = FullMethodName + "(,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,)";
	
	Error = ExecuteExpressionWithErrorHandling(Algorithm);
	
	ErrorType = YAxErrorRegistrationInternal.ErrorType(Error, FullMethodName);
	Return ErrorType = YAxFactoryInternal.ErrorTypes().TooManyParameters;
	
EndFunction

// Checks whether the object has a public (export) method
//
// Parameters:
//  Object - Arbitrary - The object to search the method in
//  MethodName - String - The name of the method to search for
//
// Returns:
//  Boolean - The method was found
Function ObjectMethodExists(Object, MethodName) Export
	
#If WebClient Then
	Raise YAxExceptions.MethodNotAvailable("YAxCommon.ObjectMethodExists");
#Else
	YAxChecksInternal.CheckParameterType(MethodName, Type("String"), "YAxCommon.ModuleMethodExists", "MethodName");
	
	FullMethodName = StrTemplate("Object.%1", MethodName);
	Algorithm = FullMethodName + "(,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,)";
	
	Error = ExecuteExpressionWithErrorHandling(Algorithm, , Object);
	
	ErrorType = YAxErrorRegistrationInternal.ErrorType(Error, FullMethodName);
	Return ErrorType = YAxFactoryInternal.ErrorTypes().TooManyParameters;
#EndIf
	
EndFunction

#EndRegion

#Region MethodCalls

Procedure ExecuteObjectMethod(Object, MethodName, Parameters = Undefined) Export
	
	Expression = "Object." + MethodCallString(MethodName, Parameters, "Parameters");
	ExecuteExpression(Expression, Parameters, Object, False);
	
EndProcedure

Function ExecuteObjectMethodWithErrorHandling(Object, MethodName, Parameters = Undefined) Export
	
	Expression = "Object." + MethodCallString(MethodName, Parameters, "Parameters");
	Return ExecuteExpressionWithErrorHandling(Expression, Parameters, Object, False);
	
EndFunction

Procedure ExecuteConfigurationMethod(ModuleName, MethodName, Parameters = Undefined) Export
	
	FullMethodName = YAxStrings.AppendString(ModuleName, MethodName, ".");
	Expression = MethodCallString(FullMethodName, Parameters, "Parameters");
	
	ExecuteExpression(Expression, Parameters, , False);
	
EndProcedure

Function ExecuteConfigurationMethodWithErrorHandling(ModuleName, MethodName, Parameters = Undefined) Export
	
	FullMethodName = YAxStrings.AppendString(ModuleName, MethodName, ".");
	Expression = MethodCallString(FullMethodName, Parameters, "Parameters");
	
	Return ExecuteExpressionWithErrorHandling(Expression, Parameters, , False);
	
EndFunction

Function EvaluateSafely(Expression, Parameters = Undefined) Export
	
	Return EvaluateExpression(Expression, Parameters, True);
	
EndFunction

Function CallConfigurationFunctionOnServer(ModuleName, MethodName, Parameters = Undefined) Export
	
	If Not YAxStrings.IsValidVariableName(ModuleName) Then
		Raise "An invalid common module name was passed to `YAxMethodsInternal.CallConfigurationFunctionOnServer`";
	EndIf;
	
	If Not YAxStrings.IsValidVariableName(MethodName) Then
		Raise "An invalid method name was passed to `YAxMethodsInternal.CallConfigurationFunctionOnServer`";
	EndIf;
	
	Return YAxMethodsInternalServerCall.CallConfigurationFunctionOnServer(ModuleName, MethodName, Parameters);
	
EndFunction

Function CallObjectFunction(Object, MethodName, Parameters = Undefined) Export
	
	Expression = "Object." + MethodCallString(MethodName, Parameters);
	Return EvaluateExpression(Expression, Parameters);
	
EndFunction

Function CallConfigurationFunction(ModuleName, MethodName, Parameters, Safe = True) Export
	
	FullMethodName = YAxStrings.AppendString(ModuleName, MethodName, ".");
	Expression = MethodCallString(FullMethodName, Parameters);
	
	Return EvaluateExpression(Expression, Parameters, Safe);
	
EndFunction

#EndRegion

#EndRegion

#Region Private

Function MethodCallString(FullMethodName, Parameters, ParameterArrayName = "Parameters")
	
	If StrEndsWith(FullMethodName, ")") Then
		Expression = FullMethodName;
	ElsIf Not ValueIsFilled(Parameters) Then
		Expression = FullMethodName + "()";
	ElsIf TypeOf(Parameters) = Type("Array") Then
		Expression = StrTemplate("%1(%2)", FullMethodName, MethodParametersString(Parameters, ParameterArrayName));
	Else
		Raise StrTemplate("Invalid parameters type `%1` for the method call (%2), an array is expected", TypeOf(Parameters), FullMethodName);
	EndIf;
	
	Return Expression;
	
EndFunction

Procedure ExecuteExpression(Expression, Parameters = Undefined, Object = Undefined, Safe = True) Export
	
	// BSLLS:ExecuteExternalCodeInCommonModule-off
#If WebClient Then
	Raise YAxExceptions.MethodNotAvailable("YAxMethodsInternal.ExecuteExpression");
#EndIf
	
#If ThinClient Then
	Execute(Expression);
#ElsIf Not WebClient Then
	If Safe Then
		SetSafeMode(True);
		Execute(Expression);
	Else
		//@skip-check server-execution-safe-mode
		Execute(Expression);
	EndIf;
#EndIf
	// BSLLS:ExecuteExternalCodeInCommonModule-on
	
EndProcedure

Function ExecuteExpressionWithErrorHandling(Expression, Parameters = Undefined, Object = Undefined, Safe = True)
	
	// BSLLS:ExecuteExternalCodeInCommonModule-off
#If WebClient Then
	Raise YAxExceptions.MethodNotAvailable("YAxMethodsInternal.ExecuteExpression");
#EndIf
	
	Try
#If ThinClient Then
		Execute(Expression);
#ElsIf Not WebClient Then
		If Safe Then
			SetSafeMode(True);
			Execute(Expression);
		Else
			//@skip-check server-execution-safe-mode
			Execute(Expression);
		EndIf;
#EndIf
	Except
		Return ErrorInfo();
	EndTry;
	
	Return Undefined;
	// BSLLS:ExecuteExternalCodeInCommonModule-on
	
EndFunction

Function EvaluateExpression(Expression, Parameters = Undefined, Safe = True)
	
	// BSLLS:ExecuteExternalCodeInCommonModule-off
	If Not Safe Then
		//@skip-check server-execution-safe-mode
		Return Eval(Expression);
	EndIf;
	
#If Not WebClient And Not ThinClient Then
	SetSafeMode(True);
	Try
		Value = Eval(Expression);
	Except
		SetSafeMode(False);
		Raise;
	EndTry;
	
	SetSafeMode(False);
#Else
	Value = Eval(Expression);
#EndIf
	
	Return Value;
	// BSLLS:ExecuteExternalCodeInCommonModule-on
	
EndFunction

Function DeprecatedUsageProhibitionVersion()
	
	Return "24.05";
	
EndFunction

Function MethodParametersString(Parameters, ParameterVariableName)
	
	ParameterList = New Array();
	
	For Ind = 0 To Parameters.UBound() Do
		
		If Parameters[Ind] = Mockito.DefaultParameter() Then
			ParameterList.Add("");
		Else
			ParameterList.Add(StrTemplate("%1[%2]", ParameterVariableName, Ind));
		EndIf;
		
	EndDo;
	
	Return StrConcat(ParameterList, ", ");
	
EndFunction

#EndRegion
