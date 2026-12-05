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
		.ReportProperty("Module property", "1")
		.AddTest("WithParameters")
		.AddTest("Presentation")
		.AddTest("WithClientParameters")
		.AddTest("WithServerParameters")
		.AddTest("ReportProperty_Test")
		.AddTest("ReportProperty_ConfiguredProperties")
			.ReportProperty("Test property", "2")
		.AddTest("AllureProperty_Test");
	
EndProcedure

Procedure BeforeEachTest() Export
	
	ModuleDescription = YAxFactory.ModuleMetadataDescription();
	ModuleDescription.ManagedApplicationClient = True;
	ModuleDescription.OrdinaryApplicationClient = True;
	ModuleDescription.Server = True;
	
	YAxTestsInternal.BeforeModuleScenariosReading(ModuleDescription);
	
EndProcedure

Procedure WithParameters() Export
	YAxTests
		.AddTest("Test1")
		.AddTest("Test2").WithParameters(1, 2, 3)
		.AddTest("Test3")
			.WithParameters(1)
			.WithParameters(2)
			.WithParameters(3);
	
	YAxUnit.ExpectThat(CurrentSuiteTests())
		.HasLength(5)
		.Property("[0].Parameters").IsUndefined()
		.Property("[1].Parameters").HasLength(3)
			.Property("[1].Parameters[0]").Equal(1)
			.Property("[1].Parameters[1]").Equal(2)
			.Property("[1].Parameters[2]").Equal(3)
		.Property("[2].Parameters").HasLength(1)
		.Property("[3].Parameters[0]").Equal(2)
		.Property("[4].Parameters[0]").Equal(3);
	
EndProcedure

Procedure Presentation() Export
	
	YAxTests
		.AddTestSuite("Suite1").Presentation("Suite presentation")
		.AddTest("Test1").Presentation("Test presentation")
			.AddTest("Test2")
				.WithParameters(1).Presentation("Test presentation 2", True)
				.WithParameters(2).Presentation("Test presentation 3");
	
	YAxUnit.ExpectThat(CurrentSuite())
		.Property("Presentation").Equal("Suite presentation")
		.Property("Tests[0].Presentation").Equal("Test presentation")
		.Property("Tests[1].Presentation").Equal("Test2. Test presentation 2")
		.Property("Tests[2].Presentation").Equal("Test presentation 3");
	
EndProcedure

Procedure WithClientParameters() Export
	
	CallContexts = YAxFactory.CallContexts();
	YAxTests
		.AddClientTest("Test1")
			.WithClientParameters(1)
		.AddTest("Test2")
			.WithClientParameters(1, 2, 3)
			.WithParameters(2);
	
	YAxUnit.ExpectThat(CurrentSuiteTests())
		.HasLength(3)
		.Property("[0].Parameters").HasLength(1)
		.Property("[0].CallContexts").Equal(YAxCollections.ValueToArray(CallContexts.ManagedApplicationClient, CallContexts.OrdinaryApplicationClient))
		.Property("[1].Parameters").HasLength(3)
		.Property("[1].CallContexts").Equal(YAxCollections.ValueToArray(CallContexts.ManagedApplicationClient, CallContexts.OrdinaryApplicationClient))
		.Property("[2].CallContexts").HasLength(3);
	
	YAxUnit.ExpectThat(YAxTests.AddServerTest("Test3"))
		.Method("WithClientParameters").Parameter(1)
		.ThrowsException("The contexts of the base test [Server] and the ones being set [ManagedApplicationClient, OrdinaryApplicationClient] do not intersect");
	
EndProcedure

Procedure WithServerParameters() Export
	
	CallContexts = YAxFactory.CallContexts();
	YAxTests
		.AddServerTest("Test1")
			.WithServerParameters(1)
		.AddTest("Test2")
			.WithServerParameters(1, 2, 3)
			.WithParameters(2);
	
	YAxUnit.ExpectThat(CurrentSuiteTests())
		.HasLength(3)
		.Property("[0].Parameters").HasLength(1)
		.Property("[0].CallContexts").Equal(YAxCollections.ValueToArray(CallContexts.Server))
		.Property("[1].Parameters").HasLength(3)
		.Property("[1].CallContexts").Equal(YAxCollections.ValueToArray(CallContexts.Server))
		.Property("[2].CallContexts").HasLength(3);
	
	YAxUnit.ExpectThat(YAxTests.AddClientTest("Test3"))
		.Method("WithServerParameters").Parameter(1)
		.ThrowsException("The contexts of the base test [ManagedApplicationClient, OrdinaryApplicationClient] and the ones being set [Server] do not intersect");
	
EndProcedure

Procedure ReportProperty_Test() Export
	
	ReportProperties = YAxFactoryInternal.AllureProperties();
	CustomProperty = "Custom property";
	
	YAxTests
		.AddTest("Test1")
			.ReportProperty(ReportProperties.Severity, "critical")
			.ReportProperty(ReportProperties.Description, "My first test")
			.ReportProperty(CustomProperty, CustomProperty);
	
	YAxUnit.ExpectThat(CurrentSuiteTests())
		.HasLength(1)
		.Property("[0].ReportProperties")
			.HasLength(3)
		.HasProperty("severity")
		.HasProperty("description")
		.HasProperty(CustomProperty);
	
EndProcedure

Procedure ReportProperty_ConfiguredProperties() Export
	
	YAxUnit.ExpectThat(YAxUnit.CurrentTestModuleDescription(), "Module")
		.Property("ReportProperties")
			.HasProperty("Module property");
	
	YAxUnit.ExpectThat(YAxUnit.CurrentTestDescription(), "Test")
		.Property("ReportProperties")
			.HasProperty("Test property");
EndProcedure

Procedure AllureProperty_Test() Export
	YAxAllure
		.Severity("critical")
		.Description("Check of setting the allure properties")
		.Label("Custom property", "Custom property");
	
	YAxUnit.ExpectThat(YAxUnit.CurrentTestDescription())
		.Property("AllureProperties")
			.HasLength(3)
			.HasProperty("severity")
			.HasProperty("description")
			.HasProperty("Custom property");
EndProcedure

#EndRegion

#Region Private

Function CurrentSuite()
	
	Return YAxTestsInternal.RegistrationContext().CurrentSet;
	
EndFunction

Function CurrentSuiteTests()
	
	Return CurrentSuite().Tests;
	
EndFunction

#EndRegion
