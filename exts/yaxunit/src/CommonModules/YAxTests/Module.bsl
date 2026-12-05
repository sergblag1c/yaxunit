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

/////////////////////////////////////////////////////////////////////////////////
// Contains methods for creating tests and test suites
/////////////////////////////////////////////////////////////////////////////////

#Region Public

// Creates and registers a test suite subsequent tests are added to
// Parameters:
//  Name - String -  Test suite name
//  TagsAsString - String - Tags related to the suite and its nested tests. This is a comma-separated string
//
// Returns:
//  CommonModule.YAxTests - Test registration module
//
// Example:
// YAxTests.AddTestSuite("DocumentTests")
//     .Tag("Documents")
//     .Tag("Registers")
//     .AddTest("DocumentPostingTest")
//     .AddTest("DocumentUndoPostingTest");
//
Function AddTestSuite(Name, TagsAsString = "") Export
	
	YAxTestsInternal.AddTestSet(Name, TagsAsString);
	
	Return YAxTests;
	
EndFunction

// Adds a tag to a test/suite/module
// 
// Parameters:
//  Tag - String
// 
// Returns:
//  CommonModule.YAxTests - Test registration module
//
// Example:
// YAxTests.AddTest("DataCheckTest")
//     .Tag("Critical")
//     .Tag("Documents")
//     .Tag("Registers");
//
Function Tag(Tag) Export
	
	YAxTestsInternal.AddTag(Tag);
	
	Return YAxTests;
	
EndFunction

// Registers a test executed in the contexts where the test module is available.
//  For example
//
//  * If the test module is client-server, the test is called both on the client and on the server.
//  * If it is client-side only, then only on the client.
//  * If it is a client ordinary application, then only when launched in the ordinary application mode.
//
// Parameters:
//  TestMethodName - String - Test method name
//  TestPresentation - String - Test presentation
//  TagsAsString - String - Tags as a string. This is a comma-separated string
//  Contexts - String - Contexts, a comma-separated string of call contexts.
//                      See YAxFactory.CallContexts for possible values
// Returns:
//  CommonModule.YAxTests - Test registration module
//
// Example:
// YAxTests.AddTest("DocumentCreationTest", "Document creation check")
//     .Tag("Documents")
//     .InTransaction()
//     .DeleteTestData()
//     .WithParameters("Document1", "Document2")
//     .ReportProperty("Importance", "High");
//
Function AddTest(TestMethodName, TestPresentation = "", TagsAsString = "", Contexts = Undefined) Export
	
	YAxTestsInternal.AddTest(TestMethodName, TestPresentation, TagsAsString, Contexts);
	
	Return YAxTests;
	
EndFunction

// Registers a test executed on the client.
//
// Parameters:
//  TestMethodName - String - Test method name
//  TestPresentation - String - Test presentation
//  Tags - String - Comma-separated tags string
//       - Array of String - Set of tags
//
// Returns:
//  CommonModule.YAxTests - Test registration module
//
// Example:
// YAxTests.AddClientTest("DocumentFormTest", "Document form operation check")
//     .Tag("Forms")
//     .InTransaction()
//     .WithParameters("Document1");
//
Function AddClientTest(TestMethodName, TestPresentation = "", Tags = "") Export
	
	YAxTestsInternal.AddTest(TestMethodName, TestPresentation, Tags, YAxTestsInternal.ClientCallContexts());
	
	Return YAxTests;
	
EndFunction

// Registers a test executed on the server.
//
// Parameters:
//  TestMethodName - String - Test method name
//  TestPresentation - String - Test presentation
//  TagsAsString - String - Tags as a string. This is a comma-separated string
//
// Returns:
//  CommonModule.YAxTests - Test registration module
//
// Example:
// YAxTests.AddServerTest("DocumentPostingTest", "Document posting check", "Documents, Posting")
//     .DeleteTestData()
//     .WithParameters("Document1", "Document2");
//
Function AddServerTest(TestMethodName, TestPresentation = "", TagsAsString = "") Export
	
	CallContexts = YAxFactory.CallContexts();
	YAxTestsInternal.AddTest(TestMethodName, TestPresentation, TagsAsString, CallContexts.Server);
	
	Return YAxTests;
	
EndFunction

// Sets the test method execution setting.
//
// Parameters:
//  ParameterName - String
//  Value - Arbitrary - Setting value
//
// Returns:
//  CommonModule.YAxTests - Test registration module
//
// Example:
// YAxTests.AddTest("TestWithSettings")
//     .ExecutionSetting("InTransaction", True);
//
Function ExecutionSetting(ParameterName, Value) Export
	
	YAxTestsInternal.SetExecutionSetting(ParameterName, Value);
	
	Return YAxTests;
	
EndFunction

// Sets the test method execution setting to run in a transaction.
//
// Parameters:
//  ExecuteInTransaction - Boolean
//
// Returns:
//  CommonModule.YAxTests - Test registration module
//
// Example:
// YAxTests.AddTest("TestInTransaction")
//     .InTransaction();
//
Function InTransaction(ExecuteInTransaction = True) Export
	
	YAxTestsInternal.SetExecutionSetting(YAxFactory.TestExecutionParameters().InTransaction, ExecuteInTransaction);
	
	Return YAxTests;
	
EndFunction

// Sets the setting for deleting the created test data
// Unlike using a transaction:
//
//  * Works with data created on the client
//  * Only deletes the created data and does not roll back object changes
//  * Works with data created through the test data API
//  * Deletes data created outside the test (in event handlers, for example, BeforeAllTests and BeforeTestSuite)
//
// Parameters:
//  DeleteCreatedData - Boolean
//
// Returns:
//  CommonModule.YAxTests - Test registration module
//
// Example:
// YAxTests.AddTest("TestWithDataDeletion")
//     .DeleteTestData()
//     .Tag("Data");
//
Function DeleteTestData(DeleteCreatedData = True) Export
	
	YAxTestsInternal.SetExecutionSetting(YAxFactory.TestExecutionParameters().TestDataDeletion, DeleteCreatedData);
	
	Return YAxTests;
	
EndFunction

// Sets the setting that overrides the Before... event handler
//
// Parameters:
//  ExecuteBefore - String - Name of the event handler executed instead of the main one
//
// Returns:
//  CommonModule.YAxTests - Test registration module
//
// Example:
// YAxTests.AddTest("TestWithHandler")
//     .Before("TestDataPreparation")
//     .Tag("Handlers");
//
Function Before(ExecuteBefore = "") Export
	
	YAxTestsInternal.SetExecutionSetting(YAxFactory.TestExecutionParameters().Before, ExecuteBefore);
	
	Return YAxTests;
	
EndFunction

// Sets the setting that overrides the After... event handler
//
// Parameters:
//  ExecuteAfter - String - Name of the event handler executed instead of the main one
//
// Returns:
//  CommonModule.YAxTests - Test registration module
//
// Example:
// YAxTests.AddTest("TestWithHandler")
//     .After("TestDataCleanup")
//     .Tag("Handlers");
//
Function After(ExecuteAfter = "") Export
	
	YAxTestsInternal.SetExecutionSetting(YAxFactory.TestExecutionParameters().After, ExecuteAfter);
	
	Return YAxTests;
	
EndFunction

// Sets the test call parameters.
//
// * If the method is called for the first time, it sets the test parameters.
// * If called the second time and further, it adds a new test with the parameters.
//
// Parameters:
//  Parameter1 - Arbitrary
//  Parameter2 - Arbitrary
//  Parameter3 - Arbitrary
//  Parameter4 - Arbitrary
//  Parameter5 - Arbitrary
//  Parameter6 - Arbitrary
//  Parameter7 - Arbitrary
//  Parameter8 - Arbitrary
//  Parameter9 - Arbitrary
//  Parameter10 - Arbitrary
//
// Returns:
//  CommonModule.YAxTests - Test registration module
//
// Example:
//
// YAxTests.AddTest("Test1").WithParameters(1, 2); // One test with the parameters 1, 2 is registered
// YAxTests.AddTest("Test1")
// 	.WithParameters(1)
// 	.WithParameters(2); // Two tests are registered: the first with the parameter 1, the second with the parameter 2
//
//@skip-check method-too-many-params
Function WithParameters(Parameter1 = "_!%*",
						Parameter2 = "_!%*",
						Parameter3 = "_!%*",
						Parameter4 = "_!%*",
						Parameter5 = "_!%*",
						Parameter6 = "_!%*",
						Parameter7 = "_!%*",
						Parameter8 = "_!%*",
						Parameter9 = "_!%*",
						Parameter10 = "_!%*") Export
	
	Parameters = YAxCollections.ValueToArray(Parameter1,
											Parameter2,
											Parameter3,
											Parameter4,
											Parameter5,
											Parameter6,
											Parameter7,
											Parameter8,
											Parameter9,
											Parameter10);
	
	YAxTestsInternal.WithParameters(Parameters, Undefined);
	
	Return YAxTests;
	
EndFunction

// Sets the test call parameters and a new execution context (client).
//
// * If the method is called for the first time, it sets the test parameters.
// * If called the second time and further, it adds a new test with the parameters.
//
// Parameters:
//  Parameter1 - Arbitrary
//  Parameter2 - Arbitrary
//  Parameter3 - Arbitrary
//  Parameter4 - Arbitrary
//  Parameter5 - Arbitrary
//  Parameter6 - Arbitrary
//  Parameter7 - Arbitrary
//  Parameter8 - Arbitrary
//  Parameter9 - Arbitrary
//  Parameter10 - Arbitrary
//
// Returns:
//  CommonModule.YAxTests - Test registration module
//
// Example:
// YAxTests.AddTest("TestWithClientParameters")
//     .WithClientParameters("Value1", "Value2")  // The test is executed on the client with the parameters
//     .Tag("Client");
//
//@skip-check method-too-many-params
Function WithClientParameters(Parameter1 = "_!%*",
							Parameter2 = "_!%*",
							Parameter3 = "_!%*",
							Parameter4 = "_!%*",
							Parameter5 = "_!%*",
							Parameter6 = "_!%*",
							Parameter7 = "_!%*",
							Parameter8 = "_!%*",
							Parameter9 = "_!%*",
							Parameter10 = "_!%*") Export
	
	Parameters = YAxCollections.ValueToArray(Parameter1,
											Parameter2,
											Parameter3,
											Parameter4,
											Parameter5,
											Parameter6,
											Parameter7,
											Parameter8,
											Parameter9,
											Parameter10);
	
	YAxTestsInternal.WithParameters(Parameters, YAxTestsInternal.ClientCallContexts());
	
	Return YAxTests;
	
EndFunction

// Sets the test call parameters and a new execution context (server).
// 
// * If the method is called for the first time, it sets the test parameters.
// * If called the second time and further, it adds a new test with the parameters.
//
// Parameters:
//  Parameter1 - Arbitrary
//  Parameter2 - Arbitrary
//  Parameter3 - Arbitrary
//  Parameter4 - Arbitrary
//  Parameter5 - Arbitrary
//  Parameter6 - Arbitrary
//  Parameter7 - Arbitrary
//  Parameter8 - Arbitrary
//  Parameter9 - Arbitrary
//  Parameter10 - Arbitrary
//
// Returns:
//  CommonModule.YAxTests - Test registration module
//
// Example:
// YAxTests.AddTest("TestWithServerParameters")
//     .WithServerParameters(Catalogs.Products.EmptyRef(), "TestDocument")  // The test is executed on the server with the parameters
//     .Tag("Server");
//
//@skip-check method-too-many-params
Function WithServerParameters(Parameter1 = "_!%*",
							Parameter2 = "_!%*",
							Parameter3 = "_!%*",
							Parameter4 = "_!%*",
							Parameter5 = "_!%*",
							Parameter6 = "_!%*",
							Parameter7 = "_!%*",
							Parameter8 = "_!%*",
							Parameter9 = "_!%*",
							Parameter10 = "_!%*") Export
	
	Parameters = YAxCollections.ValueToArray(Parameter1,
											Parameter2,
											Parameter3,
											Parameter4,
											Parameter5,
											Parameter6,
											Parameter7,
											Parameter8,
											Parameter9,
											Parameter10);
	
	CallContexts = YAxFactory.CallContexts();
	YAxTestsInternal.WithParameters(Parameters, CallContexts.Server);
	
	Return YAxTests;
	
EndFunction

// Sets the object presentation; can be used both for a test and for a suite.
// 
// Parameters:
//  PresentationText - String
//  UseName - Boolean - Whether the object name must be used when building the presentation.
//  					False - By default, the presentation is set from the parameter.
//  					True - New object presentation = `<ObjectName>. <Presentation Parameter>`
// 
// Returns:
//  CommonModule.YAxTests - Test registration module
//
// Example:
// YAxTests.AddTest("TestWithPresentation")
//     .Presentation("Document creation check", True) // Resulting presentation: "TestWithPresentation. Document creation check"
//     .Tag("Presentations");
//
Function Presentation(PresentationText, UseName = False) Export
	
	YAxTestsInternal.SetPresentation(PresentationText, UseName);
	
	Return YAxTests;
	
EndFunction

// Allows configuring the dependencies of a test, test suite or module.
// Returns the test dependency setup module.
// 
// Returns:
//  CommonModule.YAxDependencies - The same module
//
// Example:
// YAxTests.AddTest("TestWithDependencies")
//     .DependsOn().ProjectFiles("fixtures/data.json")  // Dependency on a project file
//     .DependsOn().XDTOFactory("fixtures/schemas");    // Dependency on an XDTO factory
//
Function DependsOn() Export
	
	Return YAxDependencies;
	
EndFunction

// Used to configure the currently registered object
// 
// Parameters:
//  _ - Arbitrary
// 
// Returns:
//  CommonModule.YAxTests - Test registration module
//
// Example:
// YAxTests.AddTest("TestWithCall")
//     .Configure(ConfigureTest())
//     .Tag("Calls");
//
//@skip-check bsl-variable-name-invalid
Function Configure(_) Export
	
	Return YAxTests;
	
EndFunction

// Sets a report property for the current test, test suite or module.
// The property is set for the object in whose context the method is called.
// 
// Parameters:
//  PropertyKey - String - Property key
//  PropertyValue - String - Property value
//
// Returns:
//  CommonModule.YAxTests - Test registration module
//
// Example:
// YAxTests.AddTest("DataCheckTest")
//     .ReportProperty("Author", "Ivanov")
//     .ReportProperty("Version", "1.0");
//
Function ReportProperty(PropertyKey, PropertyValue) Export
	
	YAxTestsInternal.ReportProperty(PropertyKey, PropertyValue);
	Return YAxTests;
	
EndFunction

// Sets a set of report properties for the current test, test suite or module.
// The properties are set for the object in whose context the method is called.
// 
// Parameters:
//  PropertiesStructure - Structure - Property structure where the key is the property name and the value is the property value
//
// Returns:
//  CommonModule.YAxTests - Test registration module
//
// Example:
// YAxTests.AddTest("TestWithProperties")
//     .ReportProperties(New Structure("Author,Version,Severity", "Ivanov,1.0,High"))
//     .Tag("Properties");
//
Function ReportProperties(PropertiesStructure) Export
	
	YAxTestsInternal.ReportProperties(PropertiesStructure);
	Return YAxTests;
	
EndFunction

#Region Deprecated

// Deprecated. Used to call an arbitrary function inside a fluent interface
// 
// Parameters:
//  _ - Arbitrary
// 
// Returns:
//  CommonModule.YAxTests - Test registration module
//
// Example:
// YAxTests.AddTest("TestWithCall")
//     .Call(ConfigureTest())
//     .Tag("Calls");
//
//@skip-check bsl-variable-name-invalid
Function Call(_) Export
	
	YAxMethodsInternal.DeprecatedMethodCall("YAxTests.Call", "YAxTests.Configure", "25.04");
	Return YAxTests;
	
EndFunction

#EndRegion

#EndRegion
