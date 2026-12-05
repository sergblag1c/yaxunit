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
	
	Context = YAxContextInternal.ContextData();
	If YAxCollections.StructureValue(Context, CheckAttributeName(), False) Then
		Raise "Check of the test composition reading";
	EndIf;
	
	YAxTests
		.AddTest("ModuleExecutableScenarios")
		.AddTestSuite("IsTestModule", "Parameterized, 1,2")
			.AddTest("IsTestModule")
				.WithParameters("OM_YAxReaderInternal", True)
				.WithParameters("OM_YAxAssertions", True)
				.WithParameters("OM_Mockito", True)
				.WithParameters("YAxReaderInternal", False)
		.AddTestSuite("TestLoading")
			.AddClientTest("LoadTests")
		.AddTestSuite("ModuleExecutableScenariosWithReadingError")
			.AddTest("ModuleExecutableScenariosWithReadingError");
	
EndProcedure

Procedure LoadTests() Export
	
	LaunchParameters = YAxFactory.LaunchParameters();
	LaunchParameters.filter.extensions = Undefined;
	LaunchParameters.filter.modules = YAxCollections.ValueToArray("OM_YAxReaderInternal");
	
	Suites = YAxReaderInternalClient.LoadTests(LaunchParameters);
	YAxUnit.ExpectThat(Suites, "Read suites")
		.HasType("Array")
		.HasLength(1);
	
	ModuleSuite = Suites[0];
	
	YAxUnit.ExpectThat(ModuleSuite, "Test suite of OM_YAxReaderInternal")
		.HasType("Structure")
		.Property("Metadata").HasType("Structure")
		.Property("TestSets").HasType("Array");
	
	TestSuites = ModuleSuite.TestSets;
	
	YAxUnit.ExpectThat(TestSuites, "Test suites of the module")
		.HasType("Array")
		.HasLength(4);
	
	YAxUnit.ExpectThat(TestSuites[0], "Default test suite")
		.HasType("Structure")
		.Property("Name").Equal("OM_YAxReaderInternal")
		.Property("Presentation").Equal("OM_YAxReaderInternal")
		.Property("Errors").HasType("Array").NotFilled()
		.Property("Tags").HasType("Array").NotFilled()
		.Property("Tests").HasType("Array").HasLength(1);
	
	Tests = TestSuites[0].Tests;
	
	YAxUnit.ExpectThat(Tests.Count(), "Number of module tests")
		.GreaterOrEqual(1);
	
	ClientType = ?(YAxUnit.Environment().OrdinaryApplication, "OrdinaryApplicationClient", "ManagedApplicationClient");
	YAxUnit.ExpectThat(Tests[0], "First test")
		.Property("Name").Equal("ModuleExecutableScenarios")
		.Property("Presentation").NotFilled()
		.Property("Tags").Equal(New Array())
		.Property("CallContexts").Equal(YAxCollections.ValueToArray(ClientType));
	
	LaunchParameters = YAxFactory.LaunchParameters();
	LaunchParameters.filter.extensions = YAxCollections.ValueToArray("tests");
	
	Suites = YAxReaderInternalClient.LoadTests(LaunchParameters);
	YAxUnit.ExpectThat(Suites, "Read suites of the tests extension")
		.HasLength(62);
	
EndProcedure

Procedure ModuleExecutableScenarios() Export
	
	ModuleMetadata = New Structure;
	ModuleMetadata.Insert("Name", "OM_YAxReaderInternal");
	ModuleMetadata.Insert("ManagedApplicationClient", True);
	ModuleMetadata.Insert("OrdinaryApplicationClient", True);
	ModuleMetadata.Insert("Client", False);
	ModuleMetadata.Insert("Server", True);
	ModuleMetadata.Insert("ServerCall", False);
	ClientType = ?(YAxUnit.Environment().OrdinaryApplication, "OrdinaryApplicationClient", "ManagedApplicationClient");
	
	YAxFilteringInternal.SetContext(New Structure("filter", New Structure));
	ModuleDescription = YAxReaderInternal.ModuleExecutableScenarios(ModuleMetadata);
	
	YAxUnit.ExpectThat(ModuleDescription, "ModuleDescription")
		.HasType("Structure")
		.Property("TestSets")
		.HasLength(4)
		.Item("TestSets[0]").HasType("Structure")
		.Item("TestSets[1]").HasType("Structure")
		.Item("TestSets[2]").HasType("Structure");
	Scenarios = ModuleDescription.TestSets;
	
	DefaultSuite = Scenarios[0];
	IsTestModuleSuite = Scenarios[1];
	TestLoadingSuite = Scenarios[2];
	
	YAxUnit.ExpectThat(DefaultSuite, "Default suite")
		.Property("Name").Equal("OM_YAxReaderInternal")
		.Property("Presentation").Equal("OM_YAxReaderInternal")
		.Property("Tags").HasLength(0)
		.Property("Tests").HasLength(1)
		.Property("Tests[0].Name").Equal("ModuleExecutableScenarios")
		.Property("Tests[0].Presentation").NotFilled()
		.Property("Tests[0].Tags").HasLength(0)
		.Property("Tests[0].CallContexts").Equal(YAxCollections.ValueToArray("Server", ClientType));
	
	YAxUnit.ExpectThat(TestLoadingSuite, "Suite 'TestLoading'")
		.Property("Name").Equal("TestLoading")
		.Property("Tests").HasLength(1)
		.Property("Tests[0].Name").Equal("LoadTests")
		.Property("Tests[0].CallContexts").Equal(YAxCollections.ValueToArray(ClientType));
	
	YAxUnit.ExpectThat(IsTestModuleSuite, "Suite 'IsTestModule'")
		.Property("Name").Equal("IsTestModule")
		.Property("Tests").HasLength(4)
		.Property("Tags").HasLength(3);
	
EndProcedure

Procedure ModuleExecutableScenariosWithReadingError() Export
	ModuleDescription = YAxFactory.ModuleMetadataDescription();
	ModuleDescription.Name = "OM_YAxReader";
	ModuleDescription.Extension = "tests";
#If Client Then
	ModuleDescription.ManagedApplicationClient = True;
	ModuleDescription.OrdinaryApplicationClient = True;
#Else
	ModuleDescription.Server = True;
#EndIf
	
	YAxContextInternal.SetContextValue(CheckAttributeName(), True);
	
	Result = YAxReaderInternal.ModuleExecutableScenarios(ModuleDescription);
	YAxUnit.ExpectThat(Result)
		.HasType("Structure")
		.Property("TestSets").HasLength(1)
		.Property("TestSets[0].Errors").HasLength(1)
		.Property("TestSets[0].Errors[0].ErrorType").Equal(YAxFactoryInternal.ErrorTypes().TestLoadingError);
EndProcedure

Procedure IsTestModule(ModuleName, IsTest) Export
	
	ModuleDescription = YAxMetadataInternalServerCall.ModuleMetadata(ModuleName);
	YAxUnit.ExpectThat(YAxReaderInternal.IsTestModule(ModuleDescription), "Check of the module " + ModuleName)
		.Equal(IsTest);
	
EndProcedure

#EndRegion

#Region Private

Function CheckAttributeName()
	Return "CheckTestCompositionReading";
EndFunction

#EndRegion
