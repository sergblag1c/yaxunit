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
		.AddTestSuite("PeopleNames")
			.AddTest("Name")
			.AddTest("LastName")
			.AddTest("MiddleName")
			.AddTest("FullName")
			.AddTest("INN")
			.AddTest("SNILS")
		.AddTestSuite("Localizations")
			.AddTest("SetLocale")
			.AddTest("NonExistentDictionaryForLocale")
			.After("ResetLocalization")
		.AddTestSuite("IncorrectParameters")
			.AddTest("UnimplementedPersonSex");
	
EndProcedure

Procedure Name() Export
	Name = YAxUnit.TestData().Faker().People().Name();
	YAxUnit.ExpectThat(Name)
		.HasType("String")
		.Filled();
	
	YAxUnit.ExpectThat(StrLen(Name))
		.GreaterThan(1);
EndProcedure

Procedure LastName() Export
	LastName = YAxUnit.TestData().Faker().People().LastName();
	YAxUnit.ExpectThat(LastName)
		.HasType("String")
		.Filled();
	
	YAxUnit.ExpectThat(StrLen(LastName))
		.GreaterThan(1);
EndProcedure

Procedure MiddleName() Export
	MiddleName = YAxUnit.TestData().Faker().People().MiddleName();
	YAxUnit.ExpectThat(MiddleName)
		.HasType("String")
		.Filled();
	
	YAxUnit.ExpectThat(StrLen(MiddleName))
		.GreaterThan(1);
EndProcedure

Procedure FullName() Export
	FullName = YAxUnit.TestData().Faker().People().FullName();
	YAxUnit.ExpectThat(FullName)
		.HasType("String")
		.Filled();
	
	YAxUnit.ExpectThat(StrSplit(FullName, " "))
		.HasLength(3);
EndProcedure

Procedure INN() Export
	INN = YAxUnit.TestData().Faker().People().INN();
	YAxUnit.ExpectThat(INN)
		.HasType("String")
		.Filled()
		.HasLength(12);
EndProcedure

Procedure SNILS() Export
	SNILS = YAxUnit.TestData().Faker().People().SNILS();
	YAxUnit.ExpectThat(SNILS)
		.HasType("String")
		.Filled()
		.HasLength(14);
EndProcedure

Procedure SetLocale() Export
	
	Faker = YAxUnit.TestData().Faker();
	YAxUnit.ExpectThat(Faker.Locale())
		.Equal("ru");
	Faker.SetLocale("en");
	
	YAxUnit.ExpectThat(Faker.Locale())
		.Equal("en");
	
EndProcedure

Procedure NonExistentDictionaryForLocale() Export
	Faker = YAxUnit.TestData().Faker();
	Faker.SetLocale("en");
	YAxUnit.ExpectThat(YAxFaker_People)
		.Method("Name")
		.ThrowsException("not found");
EndProcedure

Procedure UnimplementedPersonSex() Export
	Faker = YAxUnit.TestData().Faker();
	YAxUnit.ExpectThat(YAxFaker_People)
		.Method("Name", YAxCollections.ValueToArray("TransgenderGirlDeer"))
		.ThrowsException("No dictionary implementation");
EndProcedure

Procedure ResetLocalization() Export
	
	YAxUnit.TestData().Faker().SetLocale("");
	
EndProcedure

#EndRegion

#Region Private

#EndRegion
