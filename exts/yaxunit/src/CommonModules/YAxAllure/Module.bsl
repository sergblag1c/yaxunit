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

// Allure severity levels
// 
// @skip-check constructor-function-return-section
// 
// Returns:
//  Structure - Severity levels:
// * Trivial - String
// * Minor - String
// * Normal - String
// * Critical - String
// * Blocker - String
Function SeverityLevels() Export
	
	Levels = New Structure;
	Levels.Insert("Trivial", "trivial");
	Levels.Insert("Minor", "minor");
	Levels.Insert("Normal", "normal");
	Levels.Insert("Critical", "critical");
	Levels.Insert("Blocker", "blocker");
	
	Return Levels;
	
EndFunction

// Sets the test case identifier
// 
// Parameters:
//  Value - String - Test case identifier
// 
// Returns:
//  CommonModule.YAxAllure - Allure parameter setting module
Function TestCaseId(Value) Export
	
	SetProperty(YAxFactoryInternal.AllureProperties().Id, Value);
	Return YAxAllure;
	
EndFunction

// Sets the test text description
// 
// Parameters:
//  Value - String - Test text description
// 
// Returns:
//  CommonModule.YAxAllure - Allure parameter setting module
Function Description(Value) Export
	
	SetProperty(YAxFactoryInternal.AllureProperties().Description, Value);
	Return YAxAllure;
	
EndFunction

// Sets the test HTML description
// 
// Parameters:
//  Value - String - Test HTML description
// 
// Returns:
//  CommonModule.YAxAllure - Allure parameter setting module
Function DescriptionHtml(Value) Export
	
	SetProperty(YAxFactoryInternal.AllureProperties().DescriptionHtml, Value);
	Return YAxAllure;
	
EndFunction

// Sets the test severity level
// 
// Parameters:
//  Value - String - Test severity level (see SeverityLevels)
// 
// Returns:
//  CommonModule.YAxAllure - Allure parameter setting module
Function Severity(Value) Export
	
	SetProperty(YAxFactoryInternal.AllureProperties().Severity, Value);
	Return YAxAllure;
	
EndFunction

// Sets the test owner
// 
// Parameters:
//  Value - String - Test owner name
// 
// Returns:
//  CommonModule.YAxAllure - Allure parameter setting module
Function Owner(Value) Export
	
	SetProperty(YAxFactoryInternal.AllureProperties().Owner, Value);
	Return YAxAllure;
	
EndFunction

// Sets the test epic
// 
// Parameters:
//  Value - String - Epic name
// 
// Returns:
//  CommonModule.YAxAllure - Allure parameter setting module
Function Epic(Value) Export
	
	SetProperty(YAxFactoryInternal.AllureProperties().Epic, Value);
	Return YAxAllure;
	
EndFunction

// Sets the test feature
// 
// Parameters:
//  Value - String - Feature name
// 
// Returns:
//  CommonModule.YAxAllure - Allure parameter setting module
Function Feature(Value) Export
	
	SetProperty(YAxFactoryInternal.AllureProperties().Feature, Value);
	Return YAxAllure;
	
EndFunction

// Sets the test story
// 
// Parameters:
//  Value - String - Story name
// 
// Returns:
//  CommonModule.YAxAllure - Allure parameter setting module
Function Story(Value) Export
	
	SetProperty(YAxFactoryInternal.AllureProperties().Story, Value);
	Return YAxAllure;
	
EndFunction

// Sets the parent test suite
// 
// Parameters:
//  Value - String - Parent suite name
// 
// Returns:
//  CommonModule.YAxAllure - Allure parameter setting module
Function ParentSuite(Value) Export
	
	SetProperty(YAxFactoryInternal.AllureProperties().ParentSet, Value);
	Return YAxAllure;
	
EndFunction

// Sets the test suite
// 
// Parameters:
//  Value - String - Suite name
// 
// Returns:
//  CommonModule.YAxAllure - Allure parameter setting module
Function Suite(Value) Export
	
	SetProperty(YAxFactoryInternal.AllureProperties().Set, Value);
	Return YAxAllure;
	
EndFunction

// Sets the sub test suite
// 
// Parameters:
//  Value - String - Sub suite name
// 
// Returns:
//  CommonModule.YAxAllure - Allure parameter setting module
Function SubSuite(Value) Export
	
	SetProperty(YAxFactoryInternal.AllureProperties().SubordinateSet, Value);
	Return YAxAllure;
	
EndFunction

// Sets an arbitrary label
// 
// Parameters:
//  LabelName - String - Property name
//  Value - String - Property value
// 
// Returns:
//  CommonModule.YAxAllure - Allure parameter setting module
Function Label(LabelName, Value) Export
	
	SetProperty(LabelName, Value);
	Return YAxAllure;
	
EndFunction

// Sets the test package
// 
// Parameters:
//  Value - String - Package name
// 
// Returns:
//  CommonModule.YAxAllure - Allure parameter setting module
Function Package(Value) Export
	
	SetProperty(YAxFactoryInternal.AllureProperties().Package, Value);
	Return YAxAllure;
	
EndFunction

#EndRegion

#Region Private

Procedure SetProperty(LabelName, Value)
	
	If YAxContextInternal.IsTestRegistrationStage() Then
		CurrentItem = YAxTestsInternal.CurrentItem();
	ElsIf YAxContextInternal.IsTestRunStage() Then
		CurrentItem = YAxContextInternal.CurrentLevelExecutionContext();
	Else
		Raise "Configuring Allure parameters is only available during test registration or execution";
	EndIf;
	
	If Not CurrentItem.Property("AllureProperties") Then
		CurrentItem.Insert("AllureProperties", New Map());
	EndIf;
	
	CurrentItem.AllureProperties.Insert(LabelName, Value);
	
EndProcedure

#EndRegion
