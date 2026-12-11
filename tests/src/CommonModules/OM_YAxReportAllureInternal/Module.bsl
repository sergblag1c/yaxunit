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
		.Configure(YAxAllure
			.Epic("Unit tests")
			.Suite("Allure report generation check")
			.Feature("Allure report generation check")
			.Package("ReportGeneration.Allure")
			.Owner("alkoleft")
			.Label("Tested object", "YAxReportAllureInternalClient"))
		.AddTest("ReportGenerationParameters")
		.AddTest("WriteReport")
		.AddTest("DescribeTest")
		.AddTest("DescribeTest_Presentation")
		.AddTest("DescribeTest_Tags")
		.AddTest("DescribeTest_AllureProperties")
		.AddTest("AllureTagsFixTest")
		.AddTest("DescribeTest_SmokeTests")
		.AddTest("TestHierarchy_ModuleNameParsing");
	
EndProcedure

Procedure ReportGenerationParameters() Export
	
	YAxAllure.Description("Check of the Allure report generation parameters")
		.Severity(YAxAllure.SeverityLevels().Critical);
	
	Parameters = YAxReportAllureInternalClient.ReportGenerationParameters();
	
	YAxUnit.ExpectThat(Parameters)
		.Property("Formats")
			.HasLength(1)
			.HasProperty("allure");
	
EndProcedure

Procedure WriteReport() Export
	
	YAxAllure.Description("Check of writing the Allure report to a file")
		.Severity(YAxAllure.SeverityLevels().Critical);
	
	TestResult = TestData.TestResult();
	TestResult[0].Tags = YAxCollections.ValueToArray("Test module");
	
	Folder = YAxUnit.TestData().NewTempFileName();
	CreateDirectory(Folder);
	Format = YAxReportAllureInternalClient.ReportGenerationParameters().Formats.allure;
	YAxReportAllureInternalClient.WriteReport(TestResult, Folder, Format, Undefined);
	
EndProcedure

Procedure DescribeTest() Export
	
	YAxAllure.Description("Check of building the test description in the Allure format")
		.Severity(YAxAllure.SeverityLevels().Critical);
	
	Module = TestData.TestModuleDescription();
	Suite = TestData.TestSetDescription(Module);
	Test = TestData.TestDescription(Module, Suite);
	
	TestDescription = YAxReportAllureInternalClient.DescribeTest(Test, Suite, Module);
	YAxUnit.ExpectThat(TestDescription)
		.HasType("Structure")
		.Filled();
	
	TestSuiteName = Module.Metadata.Name;
	NestedSuiteName = StrTemplate("%1 [%2]", Suite.Presentation, Test.Mode);
	ContainsLabel(TestDescription, "suite", TestSuiteName);
	ContainsLabel(TestDescription, "subSuite", NestedSuiteName);
	
	Suite.Presentation = Module.Metadata.Name;
	TestDescription = YAxReportAllureInternalClient.DescribeTest(Test, Suite, Module);
	ContainsLabel(TestDescription, "suite", TestSuiteName);
	YAxUnit.ExpectThat(TestDescription)
		.Property("labels")
		.DoesNotContain(YAxUnit.Predicate()
			.Attribute("name").Equal("subSuite"));
	
EndProcedure

Procedure DescribeTest_Presentation() Export
	
	YAxAllure.Description("Check of building the test presentation")
		.Severity(YAxAllure.SeverityLevels().Minor);
	
	Module = TestData.TestModuleDescription();
	Suite = TestData.TestSetDescription(Module);
	Test = TestData.TestDescription(Module, Suite);
	Test.Name = "Required presentation";
	
	TestDescription = YAxReportAllureInternalClient.DescribeTest(Test, Suite, Module);
	YAxUnit.ExpectThat(TestDescription)
		.HasType("Structure")
		.Property("name").Equal(Test.Name)
		.Filled();
	
EndProcedure

Procedure DescribeTest_Tags() Export
	
	YAxAllure.Description("Check of setting the tags")
		.Severity(YAxAllure.SeverityLevels().Minor);
	
	Module = TestData.TestModuleDescription();
	Suite = TestData.TestSetDescription(Module);
	Test = TestData.TestDescription(Module, Suite);
	
	Module.Tags = YAxStrings.SplitString("Module, Tag1, Tag 2", ",");
	Suite.Tags = YAxStrings.SplitString("Suite, TAG 2, Tag3", ",");
	Test.Tags = StrSplit("Test, tag3, tag4", ", ", False);
	TestDescription = YAxReportAllureInternalClient.DescribeTest(Test, Suite, Module);
	
	For Each Label In YAxStrings.SplitString("Module, Suite, Test, Tag 2, Tag3, tag4", ",") Do
		ContainsLabel(TestDescription, "tag", Label);
	EndDo;
	
EndProcedure

Procedure DescribeTest_AllureProperties() Export
	
	YAxAllure.Description("Check of filling the configured Allure properties")
		.Severity(YAxAllure.SeverityLevels().Minor);
	
	CustomProperty = "Custom property";
	CustomProperty2 = "Custom property";
	
	Module = TestData.TestModuleDescription();
	Suite = TestData.TestSetDescription(Module);
	Test = TestData.TestDescription(Module, Suite);
	
	Module.AllureProperties.Insert("epic", "Epic value");
	Module.AllureProperties.Insert("severity", "blocker");
	Suite.AllureProperties.Insert("feature", "Functional");
	Test.AllureProperties.Insert("story", "Story value");
	Test.AllureProperties.Insert(CustomProperty, CustomProperty);
	Test.ReportProperties.Insert(CustomProperty2, CustomProperty2);
	Test.AllureProperties.Insert("description", "Description");
	
	TestDescription = YAxReportAllureInternalClient.DescribeTest(Test, Suite, Module);
	
	YAxUnit.ExpectThat(TestDescription)
		.Property("description").Equal("Description")
		.Property("labels")
			.Contains(YAxUnit.Predicate()
				.Attribute("name").Equal("severity")
				.Attribute("value").Equal("blocker"))
			.Contains(YAxUnit.Predicate()
				.Attribute("name").Equal("epic")
				.Attribute("value").Equal("Epic value"))
			.Contains(YAxUnit.Predicate()
				.Attribute("name").Equal("feature")
				.Attribute("value").Equal("Functional"))
			.Contains(YAxUnit.Predicate()
				.Attribute("name").Equal("story")
				.Attribute("value").Equal("Story value"))
			.Contains(YAxUnit.Predicate()
				.Attribute("name").Equal(CustomProperty)
				.Attribute("value").Equal(CustomProperty))
			.Contains(YAxUnit.Predicate()
				.Attribute("name").Equal(CustomProperty2)
				.Attribute("value").Equal(CustomProperty2));
EndProcedure

Procedure DescribeTest_SmokeTests() Export
	
	// Prepare the test data for the smoke test
	Module = TestData.TestModuleDescription();
	Suite = TestData.TestSetDescription(Module);
	TestResult = TestData.TestDescription(Module, Suite);
	
	// Set a module name starting with "Smoke" to imitate a smoke test
	Module.Metadata.Name = "SmokeTestModule";
	
	// Call the function under test
	Description = YAxReportAllureInternalClient.DescribeTest(TestResult, Suite, Module);
	
	// Check that the Name field is used for smoke tests
	YAxUnit.ExpectThat(Description.name)
		.Equal(TestResult.Name)
		.Filled();
		
	YAxUnit.ExpectThat(Description.fullName)
		.Equal(TestResult.Name)
		.Filled();
	
EndProcedure

// The test checks the correctness of building the test hierarchy for the Allure report
Procedure TestHierarchyTest_BasicTags() Export
	
	// Preparation
	TestResult = New Structure("NumberInSet, Name, Mode, StartDate, Duration, Status, Parameters, Errors");
	TestResult.NumberInSet = 1;
	TestResult.Name = "TestMethod";
	TestResult.Mode = "Client";
	TestResult.StartDate = CurrentDate();
	TestResult.Duration = 1000;
	TestResult.Status = "Success";
	TestResult.Parameters = New Array();
	TestResult.Errors = New Array();
	
	Suite = New Structure("Presentation");
	Suite.Presentation = "TestSuite";
	
	Module = New Structure("Metadata, TestSets");
	Module.Metadata = New Structure("Name");
	Module.Metadata.Name = "TestModule";
	Module.TestSets = New Array();
	Module.TestSets.Add(Suite);
	
	ReportProperties = New Map();
	
	// Action
	Hierarchy = YAxReportAllureInternalClient.TestHierarchy(TestResult, Suite, Module, ReportProperties);
	
	// Check
	Keys = YAxFactoryInternal.AllureProperties();
	
	YAxUnit.ExpectThat(Hierarchy[Keys.ParentSet])
		.Equal("Unit tests", "parentSuite must default to 'Unit tests'");
	
	YAxUnit.ExpectThat(Hierarchy[Keys.Set])
		.Equal("TestModule", "suite must be the module name");
	
	YAxUnit.ExpectThat(Hierarchy[Keys.Epic])
		.Equal("TestModule", "epic must default to the module name");
	
EndProcedure

// The test checks that the module-level Allure settings override the global ones
Procedure TestHierarchyTest_TagOverride() Export
	
	// Preparation
	TestResult = New Structure("NumberInSet, Name, Mode, StartDate, Duration, Status, Parameters, Errors");
	TestResult.NumberInSet = 1;
	TestResult.Name = "TestMethod";
	TestResult.Mode = "Client";
	TestResult.StartDate = CurrentDate();
	TestResult.Duration = 1000;
	TestResult.Status = "Success";
	TestResult.Parameters = New Array();
	TestResult.Errors = New Array();
	
	Suite = New Structure("Presentation");
	Suite.Presentation = "TestSuite";
	
	Module = New Structure("Metadata, TestSets");
	Module.Metadata = New Structure("Name");
	Module.Metadata.Name = "TestModule";
	Module.TestSets = New Array();
	Module.TestSets.Add(Suite);
	
	// Configure the Allure tags at the module level
	ReportProperties = New Map();
	Keys = YAxFactoryInternal.AllureProperties();
	ReportProperties.Insert(Keys.ParentSet, "Smoke tests");
	ReportProperties.Insert(Keys.Epic, "Smoke tests");
	ReportProperties.Insert(Keys.Set, "Smoke suite");
	
	// Action
	Hierarchy = YAxReportAllureInternalClient.TestHierarchy(TestResult, Suite, Module, ReportProperties);
	
	// Check - the module settings must override the global ones
	YAxUnit.ExpectThat(Hierarchy[Keys.ParentSet])
		.Equal("Smoke tests", "parentSuite must be overridden by the module settings");
	
	YAxUnit.ExpectThat(Hierarchy[Keys.Epic])
		.Equal("Smoke tests", "epic must be overridden by the module settings");
	
	YAxUnit.ExpectThat(Hierarchy[Keys.Set])
		.Equal("Smoke suite", "suite must be overridden by the module settings");
	
EndProcedure

// The test checks the correctness of building the module name by the MainDataCompositionSchema
Procedure ModuleNameBySchemaTest_DifferentFormats() Export
	
	// Preparation and action
	Description1 = YAxReportAllureInternalClient.ModuleNameBySchema("OM_GeneralModule");
	Description2 = YAxReportAllureInternalClient.ModuleNameBySchema("Cat_Counterparties_OM");
	Description3 = YAxReportAllureInternalClient.ModuleNameBySchema("SimpleName");
	
	// Check
	YAxUnit.ExpectThat(Description1.epic)
		.Equal("Common module", "epic for OM_ must be 'Common module'");
	
	YAxUnit.ExpectThat(Description1.feature)
		.Equal("GeneralModule", "feature must be the second part of the name");
	
	YAxUnit.ExpectThat(Description2.epic)
		.Equal("Catalog", "epic for Cat_ must be 'Catalog'");
	
	YAxUnit.ExpectThat(Description2.feature)
		.Equal("Counterparties", "feature must be the second part of the name");
	
	YAxUnit.ExpectThat(Description2.story)
		.Equal("Object module", "story for _OM must be 'Object module'");
	
	YAxUnit.ExpectThat(Description3.epic)
		.Equal("SimpleName", "epic for a simple name must be the name itself");
	
EndProcedure

Procedure TestHierarchy_ModuleNameParsing() Export

	YAxAllure.Description("Check of parsing the module name into the epic/feature/story hierarchy")
		.Severity(YAxAllure.SeverityLevels().Critical);

	Keys = YAxFactoryInternal.AllureProperties();

	// A simple name without a MainDataCompositionSchema prefix - epic equals the name itself
	SimpleHierarchy = HierarchyByModuleName("SimpleName");
	YAxUnit.ExpectThat(SimpleHierarchy[Keys.Epic])
		.Equal("SimpleName", "epic for a simple name must be the name itself");

	// A two-part name: prefix + object name
	CommonModuleHierarchy = HierarchyByModuleName("OM_GeneralModule");
	YAxUnit.ExpectThat(CommonModuleHierarchy[Keys.Epic])
		.Equal("Common module", "epic for OM_ must be 'Common module'");
	YAxUnit.ExpectThat(CommonModuleHierarchy[Keys.Feature])
		.Equal("GeneralModule", "feature must be the object name");

	// A three-part name: prefix + object name + module type suffix
	CatalogHierarchy = HierarchyByModuleName("Cat_Counterparties_OM");
	YAxUnit.ExpectThat(CatalogHierarchy[Keys.Epic])
		.Equal("Catalog", "epic for Cat_ must be 'Catalog'");
	YAxUnit.ExpectThat(CatalogHierarchy[Keys.Feature])
		.Equal("Counterparties", "feature must be the object name");
	YAxUnit.ExpectThat(CatalogHierarchy[Keys.Story])
		.Equal("Object module", "story for _OM must be 'Object module'");

	// issue #684: the object name contains an underscore + module type suffix
	DocumentHierarchy = HierarchyByModuleName("Doc_Subsystem_Object_OM");
	YAxUnit.ExpectThat(DocumentHierarchy[Keys.Epic])
		.Equal("Document", "epic for Doc_ must be 'Document'");
	YAxUnit.ExpectThat(DocumentHierarchy[Keys.Feature])
		.Equal("Subsystem_Object", "feature must join the object name parts with '_'");
	YAxUnit.ExpectThat(DocumentHierarchy[Keys.Story])
		.Equal("Object module", "story for _OM must be 'Object module'");

	// issue #684: the object name contains an underscore without a module type suffix
	CommonModuleSubsystemHierarchy = HierarchyByModuleName("OM_Subsystem_Service");
	YAxUnit.ExpectThat(CommonModuleSubsystemHierarchy[Keys.Epic])
		.Equal("Common module", "epic for OM_ must be 'Common module'");
	YAxUnit.ExpectThat(CommonModuleSubsystemHierarchy[Keys.Feature])
		.Equal("Subsystem_Service", "feature must join the object name parts with '_'");
	YAxUnit.ExpectThat(CommonModuleSubsystemHierarchy[Keys.Story])
		.Equal(Undefined, "story must be Undefined when the module type suffix is absent");

	// issue #684: an object name of several underscore-separated parts + module type suffix
	MultiPartHierarchy = HierarchyByModuleName("Cat_Subsystem_Group_Object_OM");
	YAxUnit.ExpectThat(MultiPartHierarchy[Keys.Epic])
		.Equal("Catalog", "epic for Cat_ must be 'Catalog'");
	YAxUnit.ExpectThat(MultiPartHierarchy[Keys.Feature])
		.Equal("Subsystem_Group_Object", "feature must join all the middle parts of the object name with '_'");
	YAxUnit.ExpectThat(MultiPartHierarchy[Keys.Story])
		.Equal("Object module", "story for _OM must be 'Object module'");

EndProcedure

// The test checks the correctness of building the test description
Procedure DescribeTestTest_BasicProperties() Export
	
	// Preparation
	TestResult = New Structure("NumberInSet, Name, Mode, StartDate, Duration, Status, Parameters, Errors");
	TestResult.NumberInSet = 1;
	TestResult.Name = "TestMethod";
	TestResult.Mode = "Client";
	TestResult.StartDate = CurrentDate();
	TestResult.Duration = 1000;
	
	TestResult.Status = "Success";
	TestResult.Parameters = New Array();
	TestResult.Errors = New Array();
	
	Suite = New Structure("Presentation");
	Suite.Presentation = "TestSuite";
	
	Module = New Structure("Metadata, TestSets");
	Module.Metadata = New Structure("Name");
	Module.Metadata.Name = "TestModule";
	Module.TestSets = New Array();
	Module.TestSets.Add(Suite);
	
	// Action
	Description = YAxReportAllureInternalClient.DescribeTest(TestResult, Suite, Module);
	
	// Check the base properties
	YAxUnit.ExpectThat(Description.name)
		.Equal("TestMethod", "name must be the test name");
	
	YAxUnit.ExpectThat(Description.status)
		.Equal("passed", "status must be 'passed' for a successful test");
	
	YAxUnit.ExpectThat(Description.fullName)
		.Contains("TestModule.TestMethod", "fullName must contain the module and method names");
	
	YAxUnit.ExpectThat(Description.fullName)
		.Contains("[Client]", "fullName must contain the test mode");
	
EndProcedure

// A simple test checking the fix of the Allure tags
Procedure AllureTagsFixTest() Export
	
	YAxAllure.Description("Check of the Allure tags fix for smoke tests")
		.Severity(YAxAllure.SeverityLevels().Critical);
	
	// Prepare the test data
	TestResult = New Structure("NumberInSet, Name, Mode, StartDate, Duration, Status, Parameters, Errors");
	TestResult.NumberInSet = 1;
	TestResult.Name = "TestMethod";
	TestResult.Mode = "Client";
	TestResult.StartDate = CurrentDate();
	TestResult.Duration = 1000;
	TestResult.Status = "Success";
	TestResult.Parameters = New Array();
	TestResult.Errors = New Array();
	
	Suite = New Structure("Presentation");
	Suite.Presentation = "TestSuite";
	
	Module = New Structure("Metadata, TestSets");
	Module.Metadata = New Structure("Name");
	Module.Metadata.Name = "TestModule";
	Module.TestSets = New Array();
	Module.TestSets.Add(Suite);
	
	// Test 1: check the base behavior (parentSuite = "Unit tests")
	ReportProperties = New Map();
	Hierarchy = YAxReportAllureInternalClient.TestHierarchy(TestResult, Suite, Module, ReportProperties);
	
	Keys = YAxFactoryInternal.AllureProperties();
	
	YAxUnit.ExpectThat(Hierarchy[Keys.ParentSet])
		.Equal("Unit tests", "parentSuite must default to 'Unit tests'");
	
	// Test 2: check the override through the settings
	ReportProperties.Insert(Keys.ParentSet, "Smoke tests");
	ReportProperties.Insert(Keys.Epic, "Smoke tests");
	ReportProperties.Insert(Keys.Set, "Smoke suite");
	
	Hierarchy = YAxReportAllureInternalClient.TestHierarchy(TestResult, Suite, Module, ReportProperties);
	
	YAxUnit.ExpectThat(Hierarchy[Keys.ParentSet])
		.Equal("Smoke tests", "parentSuite must be overridden by the module settings");
	
	YAxUnit.ExpectThat(Hierarchy[Keys.Epic])
		.Equal("Smoke tests", "epic must be overridden by the module settings");
	
	YAxUnit.ExpectThat(Hierarchy[Keys.Set])
		.Equal("Smoke suite", "suite must be overridden by the module settings");
	
EndProcedure

#EndRegion

#Region Private

// Builds the Allure hierarchy for a module with the given name.
// The suite name matches the module name so that no subordinate suite is built.
Function HierarchyByModuleName(ModuleName)

	TestResult = New Structure("NumberInSet, Name, Mode, StartDate, Duration, Status, Parameters, Errors");
	TestResult.Mode = "Client";

	Suite = New Structure("Presentation");
	Suite.Presentation = ModuleName;

	Module = New Structure("Metadata, TestSets");
	Module.Metadata = New Structure("Name");
	Module.Metadata.Name = ModuleName;
	Module.TestSets = New Array();
	Module.TestSets.Add(Suite);

	Return YAxReportAllureInternalClient.TestHierarchy(TestResult, Suite, Module, New Map());

EndFunction

Procedure ContainsLabel(TestDescription, LabelName, LabelValue)
	
	YAxUnit.ExpectThat(TestDescription)
		.Property("labels")
		.Contains(YAxUnit.Predicate()
			.Attribute("name").Equal(LabelName)
			.Attribute("value").Equal(LabelValue));
EndProcedure

#EndRegion
