//©///////////////////////////////////////////////////////////////////////////©//
//
//  Copyright 2021-2023 BIA-Technologies Limited Liability Company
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

Procedure ExecutableScenarios() Export
	
	YAxTests.Before("OM_YAxUnit.BeforeAllTests")
		.AddTest("ContextCheck");
	
EndProcedure

Procedure BeforeTestSuite() Export
	
	YAxUnit.Context().SetValue("Set", 2);
	YAxUnit.Context().Value("Collection").Add("BeforeTestSuite");
	
EndProcedure

Procedure BeforeEachTest() Export
	
	YAxUnit.Context().SetValue("Test", 3);
	YAxUnit.Context().SetValue("Overridden", 3);
	YAxUnit.Context().Value("Collection").Add("BeforeEachTest");
	
EndProcedure

Procedure AfterEachTest() Export
	
	YAxUnit.Context().Value("Collection").Add("AfterEachTest");
	
EndProcedure

Procedure AfterTestSuite() Export
	
	YAxUnit.Context().Value("Collection").Add("AfterTestSuite");
	
EndProcedure

Procedure AfterAllTests() Export
	
	YAxUnit.Context().Value("Collection").Add("AfterAllTests");
	YAxUnit.ExpectThat(YAxUnit.Context().Value("Collection")).HasLength(6);
	
EndProcedure

Procedure ContextCheck() Export
	
	YAxUnit.ExpectThat(YAxUnit.Context().Value("Global"), "Global context value").Equal(1);
	YAxUnit.ExpectThat(YAxUnit.Context().Value("Set"), "Suite context value").Equal(2);
	YAxUnit.ExpectThat(YAxUnit.Context().Value("Test"), "Test context value").Equal(3);
	YAxUnit.ExpectThat(YAxUnit.Context().Value("Overridden"), "Overridden context value").Equal(3);
	YAxUnit.ExpectThat(YAxUnit.Context().Value("Collection"))
		.HasLengthGreaterThan(2)
		.Contains("BeforeAllTests")
		.Contains("BeforeTestSuite")
		.Contains("BeforeEachTest");
	
EndProcedure

#EndRegion
