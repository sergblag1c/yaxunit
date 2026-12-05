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

Function TestResult() Export
	
	Result = New Array();
	Module = TestModuleDescription();
	Suite = TestSetDescription(Module);
	Test = TestDescription(Module, Suite);
	Suite.Tests.Add(Test);
	Module.TestSets.Add(Suite);
	Result.Add(Module);
	
	Return Result;
	
EndFunction

Function TestModuleDescription(ModuleName = Undefined) Export
	
	Description = New Structure();
	Description.Insert("Metadata", YAxFactory.ModuleMetadataDescription());
	Description.Insert("TestSets", New Array);
	Description.Insert("Errors", New Array);
	Description.Insert("ExecutionSettings", New Structure);
	Description.Insert("Tags", New Array());
	Description.Insert("ReportProperties", New Map);
	Description.Insert("AllureProperties", New Map);
	
	Description.Metadata.Name = RandomStringIfUndefined(ModuleName);
	
	Return Description;
	
EndFunction

Function TestSetDescription(TestModule, SetName = Undefined, SetPresentation = Undefined) Export
	
	Description = New Structure();
	Description.Insert("Name", RandomStringIfUndefined(SetName));
	Description.Insert("Presentation", RandomStringIfUndefined(SetPresentation));
	Description.Insert("Tags", New Array());
	Description.Insert("Errors", New Array());
	Description.Insert("Mode", "");
	Description.Insert("Tests", New Array);
	Description.Insert("Run", True);
	Description.Insert("StartDate", 0);
	Description.Insert("Duration", 0);
	Description.Insert("ExecutionSettings", New Structure);
	Description.Insert("ReportProperties", New Map);
	Description.Insert("AllureProperties", New Map);
	
	Return Description;
	
EndFunction

Function TestDescription(Module, Suite) Export
	
	MethodName = YAxTestData.RandomString();
	FullMethodName = StrTemplate("%1.%2", Module.Metadata.Name, MethodName);
	
	TestDescriptionData = New Structure;
	TestDescriptionData.Insert("Name", MethodName);
	TestDescriptionData.Insert("Method", MethodName);
	TestDescriptionData.Insert("FullMethodName", FullMethodName);
	TestDescriptionData.Insert("Tags", New Array);
	TestDescriptionData.Insert("Mode", Suite.Mode);
	TestDescriptionData.Insert("StartDate", 0);
	TestDescriptionData.Insert("Duration", 0);
	TestDescriptionData.Insert("Status", "Pending");
	TestDescriptionData.Insert("Errors", New Array);
	TestDescriptionData.Insert("NumberInSet", 1);
	TestDescriptionData.Insert("Parameters", Undefined);
	TestDescriptionData.Insert("ReportProperties", New Map);
	TestDescriptionData.Insert("AllureProperties", New Map);
	
	Return TestDescriptionData;
	
EndFunction
#EndRegion

#Region Private

Function RandomStringIfUndefined(Value)
	
	If Value = Undefined Then
		Return YAxTestData.RandomString();
	EndIf;
	
	Return Value;
	
EndFunction

Function CounterpartyAccount(AccountName, Counterparty) Export
	
	Return YAxUnit.TestData().ObjectBuilder("Catalog.BankAccounts")
		.Set("Description", AccountName)
		.Set("Owner", Counterparty)
		.Write();
	
EndFunction

Function TestOrganization() Export
	
	Return YAxUnit.TestData().CreateItem("Catalogs.Organizations");
	
EndFunction

#EndRegion
