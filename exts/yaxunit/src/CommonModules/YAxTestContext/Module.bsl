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

// Returns the context value
// 
// Parameters:
//  ValueName - String
// 
// Returns:
//  Arbitrary - Value stored in the context
Function Value(ValueName) Export
	
	Level = YAxContextInternal.ExecutionContext().Level;
	Levels = YAxFactory.ExecutionLevels();
	
	TestContext = YAxContextInternal.TestContext();
	If Level = Levels.Test And TestContext <> Undefined And TestContext.Property(ValueName) Then
		
		Return TestContext[ValueName];
		
	EndIf;
	
	SuiteContext = YAxContextInternal.SuiteContext();
	If (Level = Levels.TestSet Or Level = Levels.Test)
		And SuiteContext <> Undefined And SuiteContext.Property(ValueName) Then
			
		Return SuiteContext[ValueName];
		
	EndIf;
	
	ModuleContext = YAxContextInternal.ModuleContext();
	If (Level = Levels.Module Or Level = Levels.Test Or Level = Levels.TestSet)
		And ModuleContext <> Undefined And ModuleContext.Property(ValueName) Then
			
		Return ModuleContext[ValueName];
		
	Else
		
		Return Undefined;
		
	EndIf;
	
EndFunction

// Sets the value.
//  Stores the value in the test context.
//  The target context is chosen according to the execution level
// Parameters:
//  ValueName - String
//  Value - Arbitrary
Procedure SetValue(ValueName, Value) Export
	
	Level = YAxContextInternal.ExecutionContext().Level;
	Levels = YAxFactory.ExecutionLevels();
	
	Context = CurrentContext();
	
	If Context = Undefined Then
		
		If Level = Levels.Test Then
			YAxContextInternal.SetTestContext();
		ElsIf Level = Levels.TestSet Then
			YAxContextInternal.SetTestSuiteContext();
		ElsIf Level = Levels.Module Then
			YAxContextInternal.SetModuleContext();
		Else
			Raise StrTemplate("Unknown execution level `%1`", Level);
		EndIf;
		
		Context = CurrentContext();
		
	EndIf;
	
	Context.Insert(ValueName, Value);
	
EndProcedure

// Current test execution context
// 
// Returns:
//  Undefined, Structure, Arbitrary - Current context
Function CurrentContext() Export
	
	Level = YAxContextInternal.ExecutionContext().Level;
	Levels = YAxFactory.ExecutionLevels();
	
	If Level = Levels.Test Then
		
		Context = YAxContextInternal.TestContext();
		
	ElsIf Level = Levels.TestSet Then
		
		Context = YAxContextInternal.SuiteContext();
		
	ElsIf Level = Levels.Module Then
		
		Context = YAxContextInternal.ModuleContext();
		
	Else
		
		Context = Undefined;
		
	EndIf;
	
	Return Context;
	
EndFunction

#EndRegion
