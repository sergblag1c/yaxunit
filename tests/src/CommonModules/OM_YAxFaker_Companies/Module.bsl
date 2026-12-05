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

Procedure ExecutableScenarios() Export

	YAxTests
		.AddTestSuite("Companies")
			.AddTest("Name")
			.AddTest("INN")
			.AddTest("KPP");

EndProcedure

Procedure Name() Export
	
	Name = YAxUnit.TestData().Faker().Companies().CompanyName();
	YAxUnit.ExpectThat(Name)
		.HasType("String")
		.Filled();
	
	YAxUnit.ExpectThat(StrLen(Name))
		.GreaterThan(1);
EndProcedure

Procedure INN() Export
	
	INN = YAxUnit.TestData().Faker().Companies().INN("77");
	YAxUnit.ExpectThat(INN)
		.HasType("String")
		.Filled()
		.HasLength(10)
		.StartsWith("77");
	YAxLogging.Debug("INN: " + INN);
	
EndProcedure

Procedure KPP() Export
	
	INN = YAxUnit.TestData().Faker().Companies().KPP("7701");
	YAxUnit.ExpectThat(INN)
		.HasType("String")
		.Filled()
		.HasLength(9)
		.StartsWith("7701");
	
EndProcedure

#EndRegion
