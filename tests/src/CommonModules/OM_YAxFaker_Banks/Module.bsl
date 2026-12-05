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
		.AddTestSuite("Banks")
			.AddTest("BIC")
			.AddTest("AccountNumber");

EndProcedure

Procedure BIC() Export
	BIC = YAxUnit.TestData().Faker().Banks().BIC();
	YAxUnit.ExpectThat(BIC)
		.HasType("String")
		.Filled()
		.HasLength(9);
EndProcedure

Procedure AccountNumber() Export
	
	BIC = YAxUnit.TestData().Faker().Banks().BIC();
	CurrencyCode = "978";
	AccountNumber = YAxUnit.TestData().Faker().Banks().AccountNumber(BIC, CurrencyCode);
	
	YAxUnit.ExpectThat(AccountNumber)
		.HasType("String")
		.Filled()
		.HasLength(20);
	
	CurrencyCodeFromAccount = Mid(AccountNumber, 6, 3);
	YAxUnit.ExpectThat(CurrencyCodeFromAccount)
		.Equal(CurrencyCode);
	
EndProcedure

#EndRegion
