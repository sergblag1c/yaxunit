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
		.AddTest("GenerateMovementsCode_Markdown")
		.AddTest("GenerateMovementsCode_Builder");
	
EndProcedure

Procedure GenerateMovementsCode_Markdown() Export
	
	Document = YAxUnit.TestData().ObjectBuilder(Documents.PriceSetting)
		.TabularSection("Prices")
			.AddRow()
			.Set("Price", 1)
			.Set("PriceType", Catalogs.PriceTypes.Purchase)
			.FakeAttributes("Product")
		.Post();
	Parameters = New Structure("CodeType", "YAxUnitMarkdownTable");
	
	Text = DataProcessors.YAxCodeGenerator.GenerateMovementsCode(Document, YAxCollections.ValueToArray("InformationRegister.GoodsPrices"), Parameters);
	
	YAxUnit.ExpectThat(Text)
		.HasType("String")
		.Filled();
	
EndProcedure

Procedure GenerateMovementsCode_Builder() Export
	
	Document = YAxUnit.TestData().ObjectBuilder(Documents.PriceSetting)
		.TabularSection("Prices")
			.AddRow()
			.Set("Price", 1)
			.Set("PriceType", Catalogs.PriceTypes.Purchase)
			.FakeAttributes("Product")
		.Post();
	Parameters = New Structure("CodeType", "YAxUnitObjectBuilder");
	
	Text = DataProcessors.YAxCodeGenerator.GenerateMovementsCode(Document, YAxCollections.ValueToArray("InformationRegister.GoodsPrices"), Parameters);
	
	YAxUnit.ExpectThat(Text)
		.HasType("String")
		.Filled();
	
EndProcedure

#EndRegion

#Region Private

#EndRegion
