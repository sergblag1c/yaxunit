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
		.AddTest("IsSuitableExtension")
		.AddTest("IsSuitableModule")
		.AddTest("FilterTestSuites")
		.AddTest("Filter_FullTestName")
		.AddTest("Filter_Contexts")
		.AddTest("Filter_ModuleTags")
		.AddTest("Filter_SuiteTags")
		.AddTest("Filter_TestTags")
		.AddTest("Filter_Suites")
		.AddTest("Filter_ModuleFilteringEvent");

EndProcedure

Procedure IsSuitableExtension() Export
	
	Variants = YAxUnit.Variants("ExtensionName, Parameters, Result, Description");
	
	Parameters = YAxFactory.LaunchParameters();
	Parameters.filter.extensions = YAxCollections.ValueToArray("test", "tests");
	Variants.Add("test", Parameters, True, "Simple case");
	Variants.Add("TeST", Parameters, True, "Different case");
	Variants.Add("tests", Parameters, True, "Second extension");
	Variants.Add("_test", Parameters, False, "Missing extension");

	Parameters = YAxFactory.LaunchParameters();
	Variants.Add("test", Parameters, True, "No extension filter 1");
	Variants.Add("_test", Parameters, True, "No extension filter 2");

	Parameters = YAxFactory.LaunchParameters();
	Parameters.filter.tests = YAxCollections.ValueToArray("test.method");
	Variants.Add("test", Parameters, True, "Filter by path");
	Variants.Add("_test", Parameters, True, "Filter by path, missing extension");

	For Each Variant In Variants.GetVariants() Do
		
		SetFilter(Variant.Parameters);
		Result = YAxFilteringInternal.IsSuitableExtension(Variant.ExtensionName);
		
		YAxUnit.ExpectThat(Result, Variant.Description).Equal(Variant.Result);
		
	EndDo;

EndProcedure

Procedure IsSuitableModule() Export
	
	Variants = YAxUnit.Variants("ModuleName, Parameters, Result, Description");
	DefaultExtension = "__tests___";

	Parameters = YAxFactory.LaunchParameters();
	Parameters.filter.modules = YAxCollections.ValueToArray("test", "tests");

	Variants.Add("test", Parameters, True, "Simple case");
	Variants.Add("TeST", Parameters, True, "Different case");
	Variants.Add("tests", Parameters, True, "Second module");
	Variants.Add("_test", Parameters, False, "Missing module");

	Parameters = YAxFactory.LaunchParameters();

	Variants.Add("module", Parameters, True, "No filter by `module`");
	Variants.Add("_module", Parameters, True, "No filter by `_module`");

	Parameters = YAxFactory.LaunchParameters();
	Parameters.filter.modules = YAxCollections.ValueToArray("module");
	Parameters.filter.extensions = YAxCollections.ValueToArray(DefaultExtension);

	Variants.Add("module", Parameters, True, "Filter by module and by extension, intersecting");

	Parameters = YAxFactory.LaunchParameters();
	Parameters.filter.modules = YAxCollections.ValueToArray("module");
	Parameters.filter.extensions = YAxCollections.ValueToArray("tests");
	Variants.Add("module", Parameters, False, "Filter by module and by extension, not intersecting");

	// Filtering by test method names
	Parameters = YAxFactory.LaunchParameters();
	Parameters.filter.tests = YAxCollections.ValueToArray("module.method");
	Variants.Add("module", Parameters, True, "Filter by test name");
	Variants.Add("_test", Parameters, False, "Filter by test name, missing module");

	Parameters = YAxFactory.LaunchParameters();
	Parameters.filter.tests = YAxCollections.ValueToArray("module.method");
	Parameters.filter.extensions = YAxCollections.ValueToArray(DefaultExtension);
	Variants.Add("module", Parameters, True, "Filter by test name and by extension, intersecting");

	Parameters = YAxFactory.LaunchParameters();
	Parameters.filter.tests = YAxCollections.ValueToArray("module.method");
	Parameters.filter.extensions = YAxCollections.ValueToArray("test");
	Variants.Add("module", Parameters, False, "Filter by test name and by extension, not intersecting");

	Parameters = YAxFactory.LaunchParameters();
	Parameters.filter.tests = YAxCollections.ValueToArray("module.method");
	Parameters.filter.modules = YAxCollections.ValueToArray("module");
	Variants.Add("module", Parameters, True, "Filter by test name and by module, intersecting");

	Parameters = YAxFactory.LaunchParameters();
	Parameters.filter.tests = YAxCollections.ValueToArray("module.method");
	Parameters.filter.modules = YAxCollections.ValueToArray("test");
	Variants.Add("module", Parameters, False, "Filter by test name and by module, not intersecting");

	For Each Variant In Variants.GetVariants() Do
		
		SetFilter(Variant.Parameters);
		ModuleMetadataDescription = NewModuleMetadata(Variant.ModuleName, DefaultExtension);
		
		Result = YAxFilteringInternal.IsSuitableModule(ModuleMetadataDescription);
		
		YAxUnit.ExpectThat(Result, Variant.Description + ". Module name: " + Variant.ModuleName).Equal(Variant.Result);
		
	EndDo;

EndProcedure

Procedure FilterTestSuites() Export
	
	// 1
	Contexts = YAxFactory.CallContexts();

	Suite = NewTestSetDescription("Tests");
	Test = NewTestDescription("Test1");
	Suite.Tests.Add(Test);

	ModuleDescription = NewModuleDescription();
	ModuleDescription.Metadata.Server = True;
	ModuleDescription.Metadata.ManagedApplicationClient = True;
	ModuleDescription.Metadata.OrdinaryApplicationClient = True;

	AddSuiteCopy(ModuleDescription, Suite);

	SetNewFilter(, "TestModule.Test1");

	YAxFilteringInternal.FilterTestSuites(ModuleDescription);
	YAxUnit.ExpectThat(ModuleDescription.TestSets, "Filtering result")
		.Filled()
		.Property("[0].Tests").Filled()
		.What(ModuleDescription.TestSets[0].Tests[0], "Result test")
			.Property("Name").Equal("Test1")
			.Property("CallContexts").HasLength(2);

	// 2
	ModuleDescription.TestSets.Clear();
	AddSuiteCopy(ModuleDescription, Suite);
	SetNewFilter(, "TestModule.Test1.Server");

	YAxFilteringInternal.FilterTestSuites(ModuleDescription);
	YAxUnit.ExpectThat(ModuleDescription.TestSets[0].Tests[0], "Test with the context specified")
		.Property("Name").Equal(Test.Name)
		.Property("CallContexts").HasLength(1);

	// 3
	ModuleDescription.TestSets.Clear();
	AddSuiteCopy(ModuleDescription, Suite);
	SetNewFilter(, "TestModule.Test1.ServerCall");

	YAxFilteringInternal.FilterTestSuites(ModuleDescription);
	YAxUnit.ExpectThat(ModuleDescription.TestSets, "Test with an unavailable context specified")
		.HasLength(0);

	// 4
	ModuleDescription.TestSets.Clear();
	AddSuiteCopy(ModuleDescription, Suite);
	SetNewFilter(, "TestModule.Test1.Server", "ManagedApplicationClient");

	YAxFilteringInternal.FilterTestSuites(ModuleDescription);
	YAxUnit.ExpectThat(ModuleDescription.TestSets, "Test with the context and the context filter specified")
		.HasLength(0);

EndProcedure

Procedure Filter_FullTestName() Export
	
	ModuleName = "TestModule";
	TestName = "TestTest";
	ClientType = ?(YAxUnit.Environment().OrdinaryApplication, "OrdinaryApplicationClient", "ManagedApplicationClient");

	ModuleDescription = NewModuleDescription(ModuleName);
	TestSuite = NewTestSetDescription();
	TestSuite.Tests.Add(NewTestDescription(TestName));
	TestSuite.Tests.Add(NewTestDescription(TestName, "Server"));
	TestSuite.Tests.Add(NewTestDescription(TestName + "_"));
	TestSuite.Tests.Add(NewTestDescription(TestName, "NotServer"));
	TestSuite.Tests.Add(NewTestDescription());
	AddSuiteCopy(ModuleDescription, TestSuite);

	SetNewFilter(, StrTemplate("%1.%2", ModuleName, TestName));
	YAxFilteringInternal.FilterTestSuites(ModuleDescription);

	YAxUnit.ExpectThat(ModuleDescription.TestSets)
		.HasLength(1)
		.Property("[0].Tests").HasLength(2);

	SetNewFilter(, StrTemplate("%1.%2.%3", ModuleName, TestName, ClientType));
	YAxFilteringInternal.FilterTestSuites(ModuleDescription);

	YAxUnit.ExpectThat(ModuleDescription.TestSets)
		.HasLength(1)
		.Property("[0].Tests").HasLength(1);

EndProcedure

Procedure Filter_Contexts() Export
	
	ModuleDescription = NewModuleDescription();
	TestSuite = NewTestSetDescription();
	TestSuite.Tests.Add(NewTestDescription());                   // +
	TestSuite.Tests.Add(NewTestDescription(, "Server"));         // +
	TestSuite.Tests.Add(NewTestDescription(, "Server, Server")); // +
	TestSuite.Tests.Add(NewTestDescription(, "Client"));
	ModuleDescription.TestSets.Add(TestSuite);

	SetNewFilter(, , "Server");
	YAxFilteringInternal.FilterTestSuites(ModuleDescription);

	YAxUnit.ExpectThat(ModuleDescription.TestSets)
		.HasLength(1)
		.Property("[0].Tests").HasLength(3);

EndProcedure

Procedure Filter_TestTags() Export
	
	ModuleDescription = NewModuleDescriptionForFilteringTests();

	SetNewFilter(, , , "Test tag1, TagTest2, T, _, Tag111");
	YAxFilteringInternal.FilterTestSuites(ModuleDescription);

	YAxUnit.ExpectThat(ModuleDescription.TestSets)
		.HasLength(2)
		.Property("[0].Tests").HasLength(3)
		.Property("[1].Tests").HasLength(1);

EndProcedure

Procedure Filter_SuiteTags() Export
	
	ModuleDescription = NewModuleDescriptionForFilteringTests();

	SetNewFilter(, , , "Suite tag");
	YAxFilteringInternal.FilterTestSuites(ModuleDescription);

	YAxUnit.ExpectThat(ModuleDescription.TestSets)
		.HasLength(1)
		.Property("[0].Tests").HasLength(5);

	ModuleDescription = NewModuleDescriptionForFilteringTests();

	SetNewFilter(, , , "Suite tag, TagTest");
	YAxFilteringInternal.FilterTestSuites(ModuleDescription);

	YAxUnit.ExpectThat(ModuleDescription.TestSets)
		.HasLength(2)
		.Property("[0].Tests").HasLength(5)
		.Property("[1].Tests").HasLength(1);

EndProcedure

Procedure Filter_ModuleTags() Export
	
	ModuleDescription = NewModuleDescriptionForFilteringTests();
	SetNewFilter(, , , "Module tag");
	YAxFilteringInternal.FilterTestSuites(ModuleDescription);

	YAxUnit.ExpectThat(ModuleDescription.TestSets)
		.HasLength(0);

	ModuleDescription = NewModuleDescriptionForFilteringTests();
	ModuleDescription.Tags.Add("Module tag");

	SetNewFilter(, , , "Module tag");
	YAxFilteringInternal.FilterTestSuites(ModuleDescription);

	YAxUnit.ExpectThat(ModuleDescription.TestSets)
		.HasLength(2)
		.Property("[0].Tests").HasLength(5)
		.Property("[1].Tests").HasLength(2);

EndProcedure

Procedure Filter_Suites() Export
	
	ModuleDescription = NewModuleDescriptionForFilteringTests();
	ModuleDescription.TestSets[1].Name = "TestSuite2";
	SetNewFilter(, , , , "TestSuite");
	YAxFilteringInternal.FilterTestSuites(ModuleDescription);

	YAxUnit.ExpectThat(ModuleDescription.TestSets)
		.HasLength(1)
		.Property("[0].Tests").HasLength(5)

EndProcedure

Procedure Filter_ModuleFilteringEvent() Export
	
	ModuleName = "OM_YAxFilteringInternal";
	ModuleDescription = NewModuleMetadata(ModuleName, "test");

	SetNewFilter(ModuleName);

	Result = YAxFilteringInternal.IsSuitableModule(ModuleDescription);
	YAxUnit.ExpectThat(Result, "Without filtering").Equal(True);

	YAxUnit.Context().SetValue(ModuleName, True);
	Result = YAxFilteringInternal.IsSuitableModule(ModuleDescription);
	YAxUnit.ExpectThat(Result, "With filtering").Equal(False);

EndProcedure

#EndRegion

#Region Private

Procedure SetNewFilter(Modules = Undefined,
						Tests = Undefined,
						Contexts = Undefined,
						Tags = Undefined,
						Suites = Undefined)
	
	Parameters = YAxFactory.LaunchParameters();
	
	If Suites <> Undefined Then
		Parameters.filter.suites = YAxStrings.SplitString(Suites, ",");
	EndIf;
	
	If Tests <> Undefined Then
		Parameters.filter.tests = YAxStrings.SplitString(Tests, ",");
	EndIf;
	
	If Modules <> Undefined Then
		Parameters.filter.modules = YAxStrings.SplitString(Modules, ",");
	EndIf;
	
	If Tags <> Undefined Then
		Parameters.filter.tags = YAxStrings.SplitString(Tags, ",");
	EndIf;
	
	If Contexts <> Undefined Then
		Parameters.filter.contexts = YAxStrings.SplitString(Contexts, ",");
	EndIf;
	
	SetFilter(Parameters);
	
EndProcedure

Procedure SetFilter(Parameters)
	
	YAxFilteringInternal.SetContext(Parameters);
	
EndProcedure

Function NewModuleMetadata(ModuleName = "TestModule", Extension = "TestExtension")
	
	ModuleMetadata = YAxFactory.ModuleMetadataDescription();
	ModuleMetadata.Name = ModuleName;
	ModuleMetadata.Extension = Extension;
	
	Return ModuleMetadata;
	
EndFunction

Function NewModuleDescription(ModuleName = "TestModule")
	
	Return YAxFactoryInternal.TestModuleDescription(NewModuleMetadata(ModuleName), New Array());
	
EndFunction

Function NewTestSetDescription(Name = "TestSuite", Tags = "")
	
	Return YAxFactoryInternal.TestSetDescription(Name, Tags);
	
EndFunction

Function NewTestDescription(TestName = Undefined, CallContexts = "Server, ManagedApplicationClient, OrdinaryApplicationClient", Tags = "")
	
	If TestName = Undefined Then
		TestName = YAxUnit.TestData().RandomString();
	EndIf;
	
	Return YAxFactoryInternal.TestDescription(TestName,
											 YAxUnit.TestData().RandomString(),
											 YAxStrings.SplitString(CallContexts, ","),
											 Tags);
	
EndFunction

Procedure AddSuiteCopy(ModuleDescription, Suite)
	
	ModuleDescription.TestSets.Add(YAxCollections.CopyRecursive(Suite));
	
EndProcedure

Function NewModuleDescriptionForFilteringTests()
	
	Suite1 = NewTestSetDescription();
	Suite1.Tags = YAxCollections.ValueToArray("Suite tag");
	Suite1.Tests.Add(NewTestDescription());
	Suite1.Tests.Add(NewTestDescription(, , "Test tag1"));
	Suite1.Tests.Add(NewTestDescription(, , "Test tag1, TagTest2"));
	Suite1.Tests.Add(NewTestDescription(, , "TagTest"));
	Suite1.Tests.Add(NewTestDescription(, , "TEST TAG1"));

	Suite2 = NewTestSetDescription();
	Suite2.Tests.Add(NewTestDescription(, , "TagTest2"));
	Suite2.Tests.Add(NewTestDescription(, , "TagTest"));

	ModuleDescription = NewModuleDescription();
	ModuleDescription.TestSets.Add(Suite1);
	ModuleDescription.TestSets.Add(Suite2);

	Return ModuleDescription;

EndFunction

#EndRegion
