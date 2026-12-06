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
		.AddTest("TestTypes")
		.AddTest("TestTypes_FormTypes")
		.AddTest("TestTypes_Exceptions");
	
EndProcedure

Procedure AfterEachTest() Export
	
	ClientLaunchParameters = YAxContextInternal.LaunchParameters();
	YAxContextInternalServerCall.SetContextValue("ContextLaunchParameters", ClientLaunchParameters);
	
EndProcedure

Procedure TestTypes() Export
	
	LaunchParameters = LaunchParameters();
	SetSmokeTestParameters(LaunchParameters);
	
	TestTree = SmokeFormOpeningInternalServerCall.TestTypes();
	
	YAxUnit.ExpectThat(TestTree)
		.Filled()
		.Contains(YAxUnit.Predicate().Attribute("CollectionName").Equal("Catalogs"))
		.Contains(YAxUnit.Predicate().Attribute("CollectionName").Equal("Documents"))
		.Contains(YAxUnit.Predicate().Attribute("CollectionName").Equal("ChartsOfCharacteristicTypes"))
		.Contains(YAxUnit.Predicate().Attribute("CollectionName").Equal("ChartsOfAccounts"))
//		.Contains(YAxUnit.Predicate().Attribute("CollectionName").Equal("ChartsOfCalculationTypes"))
		.Contains(YAxUnit.Predicate().Attribute("CollectionName").Equal("ExchangePlans"))
//		.Contains(YAxUnit.Predicate().Attribute("CollectionName").Equal("BusinessProcesses"))
//		.Contains(YAxUnit.Predicate().Attribute("CollectionName").Equal("Tasks"))
		.Contains(YAxUnit.Predicate().Attribute("CollectionName").Equal("InformationRegisters"))
		.Contains(YAxUnit.Predicate().Attribute("CollectionName").Equal("AccumulationRegisters"))
		.Contains(YAxUnit.Predicate().Attribute("CollectionName").Equal("AccountingRegisters"))
//		.Contains(YAxUnit.Predicate().Attribute("CollectionName").Equal("CalculationRegisters"))
//		.Contains(YAxUnit.Predicate().Attribute("CollectionName").Equal("Enums"))
		.Contains(YAxUnit.Predicate().Attribute("CollectionName").Equal("Reports"))
		.Contains(YAxUnit.Predicate().Attribute("CollectionName").Equal("DataProcessors"))
//		.Contains(YAxUnit.Predicate().Attribute("CollectionName").Equal("DocumentJournals"))
		.Contains(YAxUnit.Predicate().Attribute("CollectionName").Equal("CommonForms"))
		.HasLength(11);
	
	CatalogTests = TestTree[0];
	
	YAxUnit.ExpectThat(CatalogTests.Objects, "Catalogs.")
		.Filled()
		.DoesNotContain(YAxUnit.Predicate().Attribute("Name").Equal("PriceTypes"));

	ObjectsByName = New Map;
	For Each CatalogItem In CatalogTests.Objects Do
		ObjectsByName.Insert(CatalogItem.Name, CatalogItem);
	EndDo;

	YAxUnit.ExpectThat(ObjectsByName.Get("Banks").TestTypes, "Banks test types")
		.Contains("New")
		.Contains("Existing");

	YAxUnit.ExpectThat(ObjectsByName.Get("Meetings").TestTypes, "Meetings test types")
		.Contains("List")
		.Contains("Choice", "List form is specified as choice form")
		.HasLength(4);

	YAxUnit.ExpectThat(ObjectsByName.Get("IncomingEmails").TestTypes, "IncomingEmails test types")
		.Contains("List")
		.DoesNotContain("Choice", "No choice form")
		.HasLength(3);

	YAxUnit.ExpectThat(ObjectsByName.Get("Counterparties").TestTypes, "Counterparties test types")
		.Contains("NewGroup")
		.Contains("ExistingGroup")
		.Contains("CopiedGroup")
		.DoesNotContain("GroupChoice")
		.HasLength(8);
#If ThickClientOrdinaryApplication Or ThickClientManagedApplication Then
	YAxUnit.ExpectThat(ObjectsByName.Get("Banks").TestTypes, "Ordinary forms are not included")
		.Contains("List")
		.Contains("Choice")
		.HasLength(4);
#Else
	YAxUnit.ExpectThat(ObjectsByName.Get("Banks").TestTypes, "Ordinary forms are not excluded in the thin client")
		.HasLength(2);
#EndIf
	DocumentTests = TestTree[1];
	YAxUnit.ExpectThat(DocumentTests.Objects, "Documents.")
		.Filled()
		.DoesNotContain(YAxUnit.Predicate().Attribute("Name").Equal("GoodsAccountingOperation"))
		.DoesNotContain(YAxUnit.Predicate().Attribute("Name").Equal("CashReceipt"))
		.DoesNotContain(YAxUnit.Predicate().Attribute("Name").Equal("GoodsIssue"));

	DocumentsByName = New Map;
	For Each DocumentItem In DocumentTests.Objects Do
		DocumentsByName.Insert(DocumentItem.Name, DocumentItem);
	EndDo;

	YAxUnit.ExpectThat(DocumentsByName.Get("Order").TestTypes, "Order test types")
		.Contains("Existing")
		.Contains("Copied")
		.Contains("List")
		.DoesNotContain("New")
		.HasLength(3);

	YAxUnit.ExpectThat(DocumentsByName.Get("Payment").TestTypes, "Payment test types")
		.Contains("List")
		.HasLength(1);

	YAxUnit.ExpectThat(DocumentsByName.Get("GoodsReceipt").TestTypes, "GoodsReceipt test types")
		.Contains("List")
		.HasLength(1);
EndProcedure

Procedure TestTypes_FormTypes() Export
	
	// Global
	BaseSetting = BaseSetting();
	BaseSetting.SmokeTests.OpenForms.Insert("ManagedForms", False);
	SetSmokeTestParameters(BaseSetting);
	
	TestTree = SmokeFormOpeningInternalServerCall.TestTypes();
	
	If Not YAxUnit.Environment().ThickClient Then
		YAxUnit.ExpectThat(TestTree, "Global setting (thin client)")
			.NotFilled();
	Else
		Assertion = YAxUnit.ExpectThat(TestTree, "Global setting (thick client)")
			.Filled()
			.HasLength(1)
			.Property("[0].CollectionName").Equal("Catalogs")
			.Property("[0].Objects").HasLength(1)
			.Property("[0].Objects[0].Name").Equal("Banks");
#If ThickClientOrdinaryApplication Then
	Assertion
		.Property("[0].Objects[0].TestTypes").HasLength(5);
#Else
	Assertion
		.Property("[0].Objects[0].TestTypes").HasLength(2);
#EndIf
	EndIf;
	// For metadata collection
	BaseSetting = BaseSetting();
	BaseSetting.SmokeTests.OpenForms.Insert("Documents", New Structure("ManagedForms", False));
	SetSmokeTestParameters(BaseSetting);
	
	TestTree = SmokeFormOpeningInternalServerCall.TestTypes();
	
	YAxUnit.ExpectThat(TestTree, "Setting for a metadata collection")
		.Filled()
		.Contains(YAxUnit.Predicate().Attribute("CollectionName").Equal("Catalogs"))
		.DoesNotContain(YAxUnit.Predicate().Attribute("CollectionName").Equal("Documents"));
	
	// For metadata object
	BaseSetting = BaseSetting();
	BaseSetting.SmokeTests.OpenForms.Insert("Catalogs", New Structure("Banks", New Structure("ManagedForms", False)));
	SetSmokeTestParameters(BaseSetting);
	
	TestTree = SmokeFormOpeningInternalServerCall.TestTypes();
	
	Assertion = YAxUnit.ExpectThat(TestTree, "Setting for a metadata object")
		.Filled()
		.Contains(YAxUnit.Predicate().Attribute("CollectionName").Equal("Catalogs"))
		.Property("[0].Objects");
	Assertion.Contains(YAxUnit.Predicate().Attribute("Name").Equal("Currencies"));
#If ThinClient Then
	Assertion.DoesNotContain(YAxUnit.Predicate().Attribute("Name").Equal("Banks"));
#EndIf
	// For setting override
	BaseSetting = BaseSetting();
	BaseSetting.SmokeTests.OpenForms.Insert("ManagedForms", False);
	BaseSetting.SmokeTests.OpenForms.Insert("Catalogs", New Structure("Banks", New Structure("ManagedForms", True)));
	SetSmokeTestParameters(BaseSetting);
	
	TestTree = SmokeFormOpeningInternalServerCall.TestTypes();
	
	YAxUnit.ExpectThat(TestTree, "Setting override")
		.Filled()
		.HasLength(1)
		.Contains(YAxUnit.Predicate().Attribute("CollectionName").Equal("Catalogs"))
		.Property("[0].Objects")
			.Contains(YAxUnit.Predicate().Attribute("Name").Equal("Banks"))
			.HasLength(1);
	
EndProcedure

Procedure TestTypes_Exceptions() Export
	
	// Global
	BaseSetting = BaseSetting();
	BaseSetting.SmokeTests.OpenForms.Insert("Exceptions", "Goods*");
	BaseSetting.SmokeTests.OpenForms.Insert("Catalogs", New Structure("Exceptions", YAxCollections.ValueToArray("*Emails", "*Emails")));
	SetSmokeTestParameters(BaseSetting);
	
	TestTree = SmokeFormOpeningInternalServerCall.TestTypes();
	
	YAxUnit.ExpectThat(TestTree, "Exception by pattern ""Goods*""")
		.Filled()
		.Property("[0].Objects", "Catalogs")
			.Contains(YAxUnit.Predicate().Attribute("Name").Equal("Products"))
			.DoesNotContain(YAxUnit.Predicate().Attribute("Name").Equal("OutgoingEmails"))
			.DoesNotContain(YAxUnit.Predicate().Attribute("Name").Equal("IncomingEmails"))
		.Property("[1].CollectionName").Equal("Documents")
		.Property("[1].Objects", "Documents")
			.Filled()
			.DoesNotContain(YAxUnit.Predicate().Attribute("Name").Equal("GoodsAccountingOperation"))
			.DoesNotContain(YAxUnit.Predicate().Attribute("Name").Equal("GoodsReceipt"))
			.DoesNotContain(YAxUnit.Predicate().Attribute("Name").Equal("GoodsIssue"))
		.Property("[5].CollectionName").Equal("InformationRegisters")
		.Property("[5].Objects", "Information registers")
			.Filled()
			.Contains(YAxUnit.Predicate().Attribute("Name").Equal("IncomingEmailsState"))
			.DoesNotContain(YAxUnit.Predicate().Attribute("Name").Equal("GoodsPrices"))
		.Property("[9].CollectionName").Equal("Reports")
		.Property("[9].Objects", "Reports")
			.Filled()
			.DoesNotContain(YAxUnit.Predicate().Attribute("Name").Equal("GoodsStockByWarehouse"))
			.Contains(YAxUnit.Predicate().Attribute("Name").Equal("SettlementsReport"));
EndProcedure

#EndRegion

#Region Private

Function BaseSetting()
	
	OpenForms = New Structure("Use", True);
	SmokeTests = New Structure("Use, OpenForms", True, OpenForms);
	Return New Structure("SmokeTests", SmokeTests);
	
EndFunction

Function LaunchParameters()
	
	Return YAxCommon.ValueFromJSON("{
	|  ""SmokeTests"": {
	|      ""Use"": true,
	|      ""OpenForms"": {
	|          ""Use"": true,
	|          ""Enums"": false,
	|          ""Exceptions"": ""GoodsIssue*"",
	|          ""Documents"": {
	|              ""Copied"": true,
	|              ""Order"": {
	|                  ""New"": false
	|              },
	|              ""GoodsAccountingOperation"": false,
	|              ""Payment"": {
	|                  ""DocumentForm"": false
	|              },
	|              ""CashReceipt"": {
	|                  ""ManagedForms"": false
	|              },
	|              ""GoodsReceipt"": {
	|                  ""ObjectForm"": false
	|              },
	|          },
	|          ""Catalogs"": {
	|              ""Counterparties"": {
	|                  ""Copied"": true
	|              }
	|          },
	|          ""Copied"": false
	|      }
	|  }
	|}");
	
EndFunction

Procedure SetSmokeTestParameters(LaunchParameters)
	
	YAxContextInternalServerCall.SetContextValue("ContextLaunchParameters", LaunchParameters);
	
EndProcedure
#EndRegion
