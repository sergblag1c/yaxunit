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
// Main module used to run the tests
/////////////////////////////////////////////////////////////////////////////////
#Region Public

// Returns the assertion building API used to check a test.
// 
// Parameters:
//  ActualValue - Arbitrary - Actual value under test
//  MessageText - String - Assertion description printed when an error occurs
// 
// Returns:
//  CommonModule.YAxAssertions - see YAxAssertions
Function ExpectThat(ActualValue, MessageText = "") Export
	
	Return YAxAssertions.What(ActualValue, MessageText);
	
EndFunction

// Returns the assertion building API used to check database data.
// 
// Parameters:
//  TableName - String - Database table name, for example, `Catalog.Users`, `Document.PKO`, `InformationRegister.ErrorInfo`
//  MessageText - String - Assertion description printed when an error occurs
// 
// Returns:
//  CommonModule.YAxAssertionsInfobase - Assertions used to check database data, see YAxAssertionsInfobase
Function ExpectThatDatabaseTable(TableName, MessageText = "") Export
	
	Return YAxAssertionsInfobase.ThatTable(TableName, MessageText);
	
EndFunction

// Returns the API used to work with test data.
// 
// Returns:
//  CommonModule.YAxTestData - see YAxTestData
Function TestData() Export
	
	Return YAxTestData;
	
EndFunction

// Returns the API used to build predicates/assertions that can be applied to collections.
// 
// Parameters:
//  Conditions - Structure - Set of conditions the predicate is initialized with
//                          Key - String - Attribute name
//                          Value - Arbitrary - Value the attribute must be equal to
//                        - Array of see YAxFactory.PredicateExpression - Existing set of predicates
//                        - CommonModule.YAxPredicates - Predicate setup module, see YAxPredicates
// 
// Returns:
//  CommonModule.YAxPredicates - see YAxPredicates
Function Predicate(Conditions = Undefined) Export
	
	Return YAxPredicates.Initialize(Conditions);
	
EndFunction

// Test run variant builder.
// 
// Used to build a set of different execution parameters.
// Parameters:
//  Attributes - String - Comma separated list of the variant attributes
// 
// Returns:
//  CommonModule.YAxVariantBuilder - see YAxVariantBuilder
Function Variants(Attributes) Export
	
	Return YAxVariantBuilder.Variants(Attributes);
	
EndFunction

// Smart context that can store and return intermediate data
// This context works with the test context, the test suite context and the module context (see the TestContext, TestSuiteContext and ModuleContext functions).
// When a value is read, all 3 contexts are searched one after another.
// When a value is set, it is stored in the current context, for example, in the test suite setup handler it goes to the test suite context
// 
// Returns:
//  CommonModule.YAxTestContext - Test context, see YAxTestContext
Function Context() Export
	
	Return YAxTestContext;
	
EndFunction

// Skip the test execution.
// 
// Used when the test runs under inappropriate conditions and does not need to be executed, but it still has to be reported.
// Parameters:
//  MessageText - String, Undefined - Message
Procedure Skip(MessageText = Undefined) Export
	
	YAxErrorRegistrationInternal.Skip(MessageText);
	
EndProcedure

// Forces the test to fail.
// 
// Used to explicitly state that the test must fail at a certain point of execution.
// Supports several modes:
//  - With actual and expected values - registers a comparison error
//  - With the actual value only - registers an assertion error
//  - Without values or with a message only - registers a plain assertion error
// 
// Parameters:
//  ErrorMessage - String, Undefined - Error description
//  ActualValue - Arbitrary, Undefined - Actual value to compare (optional)
//  ExpectedValue - Arbitrary, Undefined - Expected value to compare (optional)
// 
// Examples:
//  YAxUnit.Fail("The test must not reach this point");
//  YAxUnit.Fail("The value does not match the expected one", ActualValue, ExpectedValue);
//  YAxUnit.Fail("An invalid value was received", InvalidValue);
//  YAxUnit.Fail();
Procedure Fail(ErrorMessage = "The test failed explicitly", ActualValue = Undefined, ExpectedValue = Undefined) Export
	
	If ActualValue <> Undefined And ExpectedValue <> Undefined Then
		
		YAxErrorRegistrationInternal.SetComparisonErrorData(ActualValue, ExpectedValue);
		YAxErrorRegistrationInternal.RaiseCheckError(ErrorMessage);
		
	ElsIf ActualValue <> Undefined Then
		
		YAxErrorRegistrationInternal.SetAssertionErrorData(ActualValue);
		YAxErrorRegistrationInternal.RaiseCheckError(ErrorMessage);
		
	Else
		
		YAxErrorRegistrationInternal.RaiseCheckError(ErrorMessage);
		
	EndIf;
	
EndProcedure

// Returns a structure that can store data used in the test.
//  
//  The data lives within a single test but is available in the `BeforeEachTest` and `AfterEachTest` event handlers.
//  
//  For example, created data can be put into the context so that it is released/deleted in the `AfterEachTest` handler.
// Returns:
//  - Structure - Test context
//  - Undefined - If the method is called outside a test
Function TestContext() Export
	
	//@skip-check constructor-function-return-section
	Return YAxContextInternal.TestContext();
	
EndFunction

// Returns a structure that can store data used in the tests of a suite.
//  
//  The data lives within a single test suite (data is not synchronized between the client and the server).
//  Available in every test of the suite and in the event handlers:
//  	+ `BeforeTestSuite`
//  	+ `AfterTestSuite`
//  	+ `BeforeEachTest`
//  	+ `AfterEachTest`
//  
//  For example, created data can be put into the context so that it is released/deleted in the `AfterEachTest` handler.
// Returns:
//  - Structure - Test suite context
//  - Undefined - If the method is called outside a test suite
Function TestSuiteContext() Export
	
	//@skip-check constructor-function-return-section
	Return YAxContextInternal.SuiteContext();
	
EndFunction

// Returns a structure that can store data used in the tests of a module.
// 
//  The data lives within a single test module (data is not synchronized between the client and the server).
//  Available in every test of the module and in the event handlers.
//  
//  For example, created data can be put into the context so that it is released/deleted in the `AfterAllTests` handler.
// Returns:
//  - Structure - Test module context
//  - Undefined - If the method is called outside a test module
Function ModuleContext() Export
	
	//@skip-check constructor-function-return-section
	Return YAxContextInternal.ModuleContext();
	
EndFunction

// Suspends the execution flow for the specified number of seconds
// 
// Parameters:
//  Duration - Number - Pause duration in seconds, a fractional value is allowed
Procedure Sleep(Duration) Export
	
	YAxCommon.Sleep(Duration);
	
EndProcedure

// Outputs a message to the application console (stdout)
// 
// Parameters:
//  MessageText - String - Message to output
Procedure ConsoleOutput(MessageText) Export
	
	YAxCommon.ConsoleOutput(MessageText);
	
EndProcedure

// Adds a message to the test execution log.
// 
// Parameters:
//  MessageText - String - Message text
Procedure AddMessage(MessageText) Export
	
	YAxTestExecutionLogInternal.AddMessage(MessageText);
	
EndProcedure

// Adds a warning to the test execution log.
// 
// Parameters:
//  WarningText - String - Warning text
Procedure AddWarning(WarningText) Export
	
	YAxTestExecutionLogInternal.AddWarning(WarningText);
	
EndProcedure

// Returns the dependency data.
// The result depends on the dependency implementation.
// To specify a dependency, use the methods of the `YAxDependencies` module; the dependency must be the same one that was specified on registration.
// 
// Parameters:
//  DependencyDescription - see YAxFactory.NewDependencyDescription
// 
// Returns:
//  Arbitrary
// Example:
// FullFileName = YAxUnit.Dependency(YAxDependencies.ProjectFiles(".gitignore")).FullName;
Function Dependency(DependencyDescription) Export
	
	Return YAxDependenciesInternal.DependencyData(DependencyDescription);
	
EndFunction

// Returns information about the environment.
// 
// Returns:
//  see YAxEnvironment.EnvironmentDescription
Function Environment() Export
	
	Return YAxEnvironment.EnvironmentDescription();
	
EndFunction

// Returns the description of the current test
// 
// Returns:
//  - Undefined - The method is called outside a test context
//  - see YAxFactory.ExecutableTestDescription
Function CurrentTestDescription() Export
	
	Return YAxContextInternal.ExecutionContext().Test;
	
EndFunction

// Returns the description of the current test suite
// 
// Returns:
//  - Undefined - The method is called outside a test suite context
//  - see YAxFactory.ExecutableTestSetDescription
Function CurrentTestSuiteDescription() Export
	
	Return YAxContextInternal.ExecutionContext().Set;
	
EndFunction

// Returns the description of the current test module
// 
// Returns:
//  - Undefined - The method is called outside the testing stage
//  - see YAxFactory.ExecutableTestModuleDescription
Function CurrentTestModuleDescription() Export
	
	Return YAxContextInternal.ExecutionContext().Module;
	
EndFunction

#EndRegion
