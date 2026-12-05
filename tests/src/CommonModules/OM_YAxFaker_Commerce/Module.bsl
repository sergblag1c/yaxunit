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

Procedure ExecutableScenarios() Export
	
	YAxTests
		.AddTestSuite("Commerce")
			.AddTest("Product")
			.AddTest("Category")
		.AddTestSuite("Localizations")
			.AddTest("ProductWithLocalization")
			.AddTest("CategoryWithLocalization")
			.After("ResetLocalization");
	
EndProcedure

Procedure Product() Export
	
	Product = YAxFaker_Commerce.Product();
	YAxUnit.ExpectThat(Product)
		.HasType("String")
		.Filled();
	
	YAxUnit.ExpectThat(StrLen(Product))
		.GreaterThan(1);
	
EndProcedure

Procedure Category() Export
	
	Category = YAxFaker_Commerce.Category();
	YAxUnit.ExpectThat(Category)
		.HasType("String")
		.Filled();
	
	YAxUnit.ExpectThat(StrLen(Category))
		.GreaterThan(1);
	
EndProcedure

Procedure ProductWithLocalization() Export
	
	Faker = YAxUnit.TestData().Faker();
	Faker.SetLocale("en");
	
	Product = YAxFaker_Commerce.Product();
	YAxUnit.ExpectThat(Product)
		.HasType("String")
		.Filled();
	
EndProcedure

Procedure CategoryWithLocalization() Export
	
	Faker = YAxUnit.TestData().Faker();
	Faker.SetLocale("en");
	
	Category = YAxFaker_Commerce.Category();
	YAxUnit.ExpectThat(Category)
		.HasType("String")
		.Filled();
	
EndProcedure

#EndRegion

#Region Private

Procedure ResetLocalization() Export
	
	YAxUnit.TestData().Faker().SetLocale("");
	
EndProcedure

#EndRegion
