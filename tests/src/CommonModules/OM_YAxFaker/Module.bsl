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

// Common module with tests
Procedure ExecutableScenarios() Export
	YAxTests
		.AddTest("Locale")
		.AddTest("SetLocale").After("ResetLocale")
		.AddTest("People")
		.AddTest("Companies")
		.AddTest("Banks");
EndProcedure

Procedure ResetLocale() Export
	// "AfterEachTest" event handler
	YAxFaker.SetLocale("");
EndProcedure

// Test of the Locale method
Procedure Locale() Export
	// Execution
	CurrentLocale = YAxFaker.Locale();
	
	// Check
	YAxUnit.ExpectThat(CurrentLocale, "Current locale")
		.Filled()
		.HasType("String");
EndProcedure

// Test of the SetLocale method
Procedure SetLocale() Export
	// Preparation
	NewLocale = "en";
	
	// Execution
	YAxFaker.SetLocale(NewLocale);
	
	// Check
	YAxUnit.ExpectThat(YAxFaker.Locale(), "Configured locale")
		.Equal(NewLocale);
EndProcedure

// Test of the People method
Procedure People() Export
	// Execution
	PeopleGenerator = YAxFaker.People();
	
	// Check
	YAxUnit.ExpectThat(PeopleGenerator, "People data generator")
		.HasType("CommonModule");
EndProcedure

// Test of the Companies method
Procedure Companies() Export
	// Execution
	CompaniesGenerator = YAxFaker.Companies();
	
	// Check
	YAxUnit.ExpectThat(CompaniesGenerator, "Companies data generator")
		.HasType("CommonModule");
EndProcedure

// Test of the Banks method
Procedure Banks() Export
	// Execution
	BanksGenerator = YAxFaker.Banks();
	
	// Check
	YAxUnit.ExpectThat(BanksGenerator, "Banks data generator")
		.HasType("CommonModule");
EndProcedure

#EndRegion
