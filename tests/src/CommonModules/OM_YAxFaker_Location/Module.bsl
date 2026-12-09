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
		.AddTestSuite("Location")
			.AddTest("City")
			.AddTest("Street")
			.AddTest("Country")
			.AddTest("Region")
			.AddTest("PostalCode")
		.AddTestSuite("Localizations")
			.AddTest("CityWithLocalization")
			.AddTest("StreetWithLocalization")
			.AddTest("CountryWithLocalization")
			.AddTest("RegionWithLocalization")
			.AddTest("PostalCodeWithLocalization")
			.After("ResetLocalization");
	
EndProcedure

Procedure City() Export
	
	City = YAxFaker_Location.City();
	YAxUnit.ExpectThat(City)
		.HasType("String")
		.Filled();
	
	YAxUnit.ExpectThat(StrLen(City))
		.GreaterThan(1);
	
EndProcedure

Procedure Street() Export
	
	Street = YAxFaker_Location.Street();
	YAxUnit.ExpectThat(Street)
		.HasType("String")
		.Filled();
	
	YAxUnit.ExpectThat(StrLen(Street))
		.GreaterThan(1);
	
EndProcedure

Procedure Country() Export
	
	Country = YAxFaker_Location.Country();
	YAxUnit.ExpectThat(Country)
		.HasType("String")
		.Filled();
	
	YAxUnit.ExpectThat(StrLen(Country))
		.GreaterThan(1);
	
EndProcedure

Procedure Region() Export
	
	Region = YAxFaker_Location.Region();
	YAxUnit.ExpectThat(Region)
		.HasType("String")
		.Filled();
	
	YAxUnit.ExpectThat(StrLen(Region))
		.GreaterThan(1);
	
EndProcedure

Procedure PostalCode() Export
	
	PostalCode = YAxFaker_Location.PostalCode();
	YAxUnit.ExpectThat(PostalCode)
		.HasType("String")
		.Filled();
	
	YAxUnit.ExpectThat(StrLen(PostalCode))
		.Equal(5);
	
EndProcedure

Procedure CityWithLocalization() Export
	
	Faker = YAxUnit.TestData().Faker();
	Faker.SetLocale("en");
	
	City = YAxFaker_Location.City();
	YAxUnit.ExpectThat(City)
		.HasType("String")
		.Filled();
	
EndProcedure

Procedure StreetWithLocalization() Export
	
	Faker = YAxUnit.TestData().Faker();
	Faker.SetLocale("en");
	
	Street = YAxFaker_Location.Street();
	YAxUnit.ExpectThat(Street)
		.HasType("String")
		.Filled();
	
EndProcedure

Procedure CountryWithLocalization() Export
	
	Faker = YAxUnit.TestData().Faker();
	Faker.SetLocale("en");
	
	Country = YAxFaker_Location.Country();
	YAxUnit.ExpectThat(Country)
		.HasType("String")
		.Filled();
	
EndProcedure

Procedure RegionWithLocalization() Export
	
	Faker = YAxUnit.TestData().Faker();
	Faker.SetLocale("en");
	
	Region = YAxFaker_Location.Region();
	YAxUnit.ExpectThat(Region)
		.HasType("String")
		.Filled();
	
EndProcedure

Procedure PostalCodeWithLocalization() Export
	
	Faker = YAxUnit.TestData().Faker();
	Faker.SetLocale("en");
	
	PostalCode = YAxFaker_Location.PostalCode();
	YAxUnit.ExpectThat(PostalCode)
		.HasType("String")
		.Filled();
	
	YAxUnit.ExpectThat(StrLen(PostalCode))
		.Equal(5);
	
EndProcedure

#EndRegion

#Region Private
Procedure ResetLocalization() Export
	
	YAxUnit.TestData().Faker().SetLocale("");
	
EndProcedure

#EndRegion
