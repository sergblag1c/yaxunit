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

#Region Public

#Region Enums
// CallContexts
//  Returns the enumeration of the possible call contexts
// Returns:
//  FixedStructure - The call contexts:
//  * OrdinaryApplicationClient - String
//  * ManagedApplicationClient - String
//  * Server - String
//  * ServerCall - String
Function CallContexts() Export
	
	Contexts = New Structure();
	
	Contexts.Insert("OrdinaryApplicationClient", "OrdinaryApplicationClient");
	Contexts.Insert("ManagedApplicationClient", "ManagedApplicationClient");
	Contexts.Insert("Server", "Server");
	Contexts.Insert("ServerCall", "ServerCall");
	
	// TODO Suspect the web client should be added
	
	Return New FixedStructure(Contexts);
	
EndFunction

// ExecutionContexts
// Returns the enumeration of the possible test execution contexts
//
// Returns:
//  FixedStructure - The execution contexts:
//	* Client - String
//	* Server - String
Function ExecutionContexts() Export
	
	Contexts = New Structure();
	
	Contexts.Insert("Client", "Client");
	Contexts.Insert("Server", "Server");
	
	Return New FixedStructure(Contexts);
	
EndFunction

// Returns the enumeration of the possible test execution statuses, the test lifecycle
//
// Returns:
//  FixedStructure - The test execution statuses:
//  * Pending- String - The test has not been run
//  * Running- String - The test is running at the moment
//  * Success- String - The test passed successfully
//  * Error- String - The test failed with an execution error
//  * Broken- String - The test failed on assertion checks
//  * Skipped- String - The test was skipped for some reason
//  * NotImplemented- String - The test is not implemented
Function TestExecutionStatuses() Export
	
	Statuses = New Structure();
	
	Statuses.Insert("Pending", "Pending");
	Statuses.Insert("Running", "Running");
	Statuses.Insert("Success", "Success");
	Statuses.Insert("Error", "Error");
	Statuses.Insert("Broken", "Broken");
	Statuses.Insert("Skipped", "Skipped");
	Statuses.Insert("NotImplemented", "NotImplemented");
	
	Return New FixedStructure(Statuses);
	
EndFunction

// Returns the enumeration of the possible test execution levels.
// 
// Returns:
//  FixedStructure - The execution levels:
// * Module - String
// * TestSet - String 
// * Test - String
Function ExecutionLevels() Export
	
	Levels = New Structure;
	Levels.Insert("Module", "Module");
	Levels.Insert("TestSet", "TestSet");
	Levels.Insert("Test", "Test");
	
	Return New FixedStructure(Levels);
	
EndFunction

// Returns the enumeration describing the test run lifecycle
// 
// Returns:
//  FixedStructure - The run stages:
// * Initialization - String
// * TestLoading - String
// * DependencyResolution - String
// * TestsExecution - String
// * ReportGeneration - String
Function RunStages() Export
	
	Stages = New Structure;
	Stages.Insert("Initialization", "Initialization");
	Stages.Insert("TestLoading", "TestLoading");
	Stages.Insert("DependencyResolution", "DependencyResolution");
	Stages.Insert("TestsExecution", "TestsExecution");
	Stages.Insert("ReportGeneration", "ReportGeneration");
	
	Return New FixedStructure(Stages);
	
EndFunction

#EndRegion

// LaunchParameters
//  The parameter set of the testing subsystem.
//  The parameters are in English so that several implementations of parameter reading and handling are not needed
//
// Returns:
//  Structure - The parameters:
// * RunUnitTests - Boolean - The flag that the tests must be executed
// * reportPath - String - The file or directory to save the testing report to
// * filter - see FilterParameters
// * settings - see ExecutionSettings
// * closeAfterTests - Boolean - The flag that the application must be closed when the run is over
// * reportFormat - String - The testing report format.
//                  The modules implementing various report formats are collected in the ReportGeneration subsystem
// * reports - Array of Structure - The settings of several reports. Each item: `{ format: String, path?: String }`
// * logging - see LoggingParameters
// * showReport - Boolean - The flag that the report must be shown in 1C when the testing is over
// * exitCode - String - The path to the file the exit codes are written to
// * projectPath - String - The path to the directory with the testing project files, to the repository
// * workspacePath - String - The base directory for resolving relative paths.
//                             Has priority over projectPath when resolving relative paths
// * ConnectExternalComponents - Boolean - Attach and connect the add-ins at startup.
//                                 If disabled and synchronous calls are prohibited,
//                                 the add-ins will not be available in the thin client.
//                                 If disabled and synchronous calls are allowed,
//                                 the add-ins can be installed manually and then they will be available on the client.
// * SmokeTests - Boolean - The smoke tests usage switch
//                - Structure - The smoke tests settings
// * rpc - Structure - The external test run parameters. The parameters for running tests from EDT without restarting the enterprise.
Function LaunchParameters() Export
	
	Parameters = New Structure;
	
	Parameters.Insert("RunUnitTests", False);
	
	Parameters.Insert("reportPath", "");
	Parameters.Insert("closeAfterTests", True);
	Parameters.Insert("filter", FilterParameters());
	Parameters.Insert("settings", ExecutionSettings());
	Parameters.Insert("reportFormat", "jUnit");
	Parameters.Insert("reports", New Array);
	Parameters.Insert("showReport", False);
	Parameters.Insert("logging", LoggingParameters());
	Parameters.Insert("exitCode", "");
	Parameters.Insert("projectPath", "");
	Parameters.Insert("workspacePath", "");
	Parameters.Insert("SmokeTests", False);
	Parameters.Insert("rpc", ExternalTestRunParameters());
	Parameters.Insert("ConnectExternalComponents", True);
	
	Return Parameters;
	
EndFunction

// Predicate expression.
//
// Parameters:
//  ComparisonType - String - For the possible values see YAxPredicates.Expressions
//  PropertyName - String - The property name
//  Value - Arbitrary - The value
//
// Returns:
//  Structure - The predicate expression:
// * AttributeName - Undefined, String - The name of the checked property
// * ComparisonType - String
// * Value - Arbitrary, Undefined - The expression operand
Function PredicateExpression(ComparisonType, PropertyName = Undefined, Value = Undefined) Export
	
	Expression = New Structure();
	YAxCommon.SetStructureType(Expression, "Predicate");
	
	Expression.Insert("AttributeName", PropertyName);
	Expression.Insert("ComparisonType", ComparisonType);
	Expression.Insert("Value", Value);
	
	Return Expression;
	
EndFunction

// The available test execution parameters (settings)
//
// Returns:
//  FixedStructure - The test execution parameters:
//  * InTransaction - String - The test must be executed in a transaction
//  * TestDataDeletion - String - The test must delete the created test data
//  * Before - String - The specified event handler must be executed before the test instead of the main one
//  * After - String - The specified event handler must be executed after the test instead of the main one
Function TestExecutionParameters() Export
	
	Parameters = New Structure();
	Parameters.Insert("InTransaction", "InTransaction");
	Parameters.Insert("TestDataDeletion", "TestDataDeletion");
	Parameters.Insert("Before", "Before");
	Parameters.Insert("After", "After");
	
	Return New FixedStructure(Parameters);
	
EndFunction

// Object creation parameters, used when loading templates.
// 
// Parameters:
//  WriteParameters - see YAxCommon.WriteParameters
//  StubRequiredFields - Boolean - Stub the required fields
// 
// Returns:
//  Structure - The object creation parameters:
// * RequiredFieldsStub - Boolean
// * RecordParameters - see YAxCommon.WriteParameters
Function ObjectCreationParameters(Val WriteParameters = Undefined, StubRequiredFields = False) Export
	
	If WriteParameters = Undefined Then
		WriteParameters = YAxCommon.WriteParameters();
	Else
		InputWriteParameters = WriteParameters;
		WriteParameters = YAxCommon.WriteParameters();
		FillPropertyValues(WriteParameters, InputWriteParameters);
	EndIf;
	
	Return New Structure("RequiredFieldsStub, RecordParameters", StubRequiredFields, WriteParameters);
	
EndFunction

// Creates a new test dependency description.
// 
// Returns:
//  Structure - The new dependency description:
// * Id - String - The dependency identifier
// * ImplementationMethod - String - The method called to resolve the dependency
// * Parameters - Array of Arbitrary - The dependency parameters, they are passed to the method
// * Key - Undefined - The unique dependency key, calculated by the engine
// * Asynchronous - Boolean - The flag that the dependency is asynchronous. Asynchrony is implemented by passing the notification description to the implementation method
// * ServerProcessing - Boolean - The flag that the dependency is processed on the server
// * ClientAvailability - Boolean - The flag that the dependency is available on the client
// * ServerAvailability - Boolean - The flag that the dependency is available on the server
Function NewDependencyDescription() Export
	
	Description = New Structure;
	Description.Insert("Id", "");
	Description.Insert("ImplementationMethod", "");
	Description.Insert("Parameters", New Array);
	Description.Insert("Key", Undefined);
	Description.Insert("Asynchronous", False);
	Description.Insert("ServerProcessing", False);
	Description.Insert("ClientAvailability", True);
	Description.Insert("ServerAvailability", True);
	
	Return Description;
	
EndFunction

// New environment description.
// 
// Returns:
//  Structure - The environment description:
// * Configuration - String -
// * ConfigurationVersion - String -
// * PlatformVersion - String -
// * Environment - String -
// * TestEngine - String -
// * TestEngineVersion - String -
// * ClientOperatingSystem - String - Possible values: Linux, Windows, MacOS
// * ClientArchitecture - String - Possible values: x86_64, i386
// * ServerOperatingSystem - String - Possible values: Linux, Windows, MacOS
// * ServerArchitecture - String - Possible values: x86_64, i386
// * EmbeddedLanguage - String - Possible values: en
// * FileInfobase - Boolean -
// * OrdinaryApplication - Boolean -
// * WebClient - Boolean -
// * ThickClient - Boolean -
// * LaunchTime - Date -
// * Extensions - Array of Structure - The extension descriptions
Function NewEnvironmentDescription() Export
	
	Environment = New Structure;
	Environment.Insert("Configuration", "");
	Environment.Insert("ConfigurationVersion", "");
	Environment.Insert("PlatformVersion", "");
	Environment.Insert("Environment", "DEV");
	Environment.Insert("TestEngine", "YAxUnit");
	Environment.Insert("TestEngineVersion", "");
	
	Environment.Insert("EmbeddedLanguage", "");
	
	Environment.Insert("ClientOperatingSystem", "");
	Environment.Insert("ClientArchitecture", "");
	
	Environment.Insert("ServerOperatingSystem", "");
	Environment.Insert("ServerArchitecture", "");
	
	Environment.Insert("FileInfobase", False);
	Environment.Insert("OrdinaryApplication", False);
	Environment.Insert("WebClient", False);
	Environment.Insert("ThickClient", False);
	Environment.Insert("LaunchTime", '00010101');
	
	Environment.Insert("Extensions", New Array);
	
	Return Environment;
	
EndFunction

#Region DataStructures

// Executable test module description.
//  Contains all the information required for a test run, as well as the result data
//
// Returns:
//  Structure - The test module description:
// * Metadata - see ModuleMetadataDescription
// * Tags - Array of String - The set tags collection
// * TestSets - Array of see ExecutableTestSetDescription
// * Errors - Array of see YAxFactoryInternal.OccurredErrorDescription
// * ExecutionSettings - Structure - The test execution settings
// * Dependencies - Array of see NewDependencyDescription - The test module dependencies
Function ExecutableTestModuleDescription() Export
	
	Description = BaseExecutableObjectDescription();
	
	Description.Insert("Metadata");
	Description.Insert("TestSets");
	
	//@skip-check constructor-function-return-section
	Return Description;
	
EndFunction

// ExecutableTestSetDescription
//  Returns the description of an executable test set.
//  Contains the data required to perform a test run
//
// Returns:
//  Structure - The executable test set description:
// * Name - String - The set name
// * Presentation - String - The set presentation
// * Tags - Array of String - The set tags
// * Errors - Array of see YAxFactoryInternal.OccurredErrorDescription - The test execution error descriptions
// * Mode - String - The set execution mode, see YAxFactory.CallContexts
// * Tests - Array of see ExecutableTestDescription - The set tests
// * Run - Boolean - The flag that the set run can be performed (there are no errors blocking the start)
// * StartDate - Number - The set start date
// * Duration - Number - The set execution duration
// * ExecutionSettings - Structure - The test execution settings
// * Dependencies - Array of see YAxFactory.NewDependencyDescription - The test set dependencies
Function ExecutableTestSetDescription() Export
	
	Description = BaseExecutableObjectDescription();
	
	Description.Insert("Name", "");
	Description.Insert("Presentation", "");
	Description.Insert("Mode", "");
	Description.Insert("Tests");
	Description.Insert("Run", False);
	Description.Insert("StartDate", 0);
	Description.Insert("Duration", 0);
	
	//@skip-check constructor-function-return-section
	Return Description;
	
EndFunction

// ExecutableTestDescription
//  Returns the description of an executable test
//  Contains the data required to perform a test run
//
// Returns:
//  Structure - The executable test description:
// * Name - String - The test name/presentation
// * Method - String - The test method name
// * FullMethodName - String - The full test method name, ModuleName.MethodName
// * Tags - Array of String - The test tags
// * Mode - String - The test execution mode, see YAxFactory.CallContexts
// * StartDate - Number - The test start date
// * Duration - Number - The test execution duration
// * Status - String - The test execution status, see YAxFactory.TestExecutionStatuses
// * Errors - Array of see YAxFactoryInternal.OccurredErrorDescription - The test execution error descriptions
// * ExecutionSettings - Structure - The test execution settings
// * Parameters - Undefined, Array of Arbitrary - The test parameters set
// * NumberInSet - Number - The test ordinal number in the set
// * Dependencies - Array of see YAxFactory.NewDependencyDescription - The test dependencies
Function ExecutableTestDescription() Export
	
	Description = BaseExecutableObjectDescription();
	Description.Insert("Name", "");
	Description.Insert("Method", "");
	Description.Insert("FullMethodName", "");
	Description.Insert("Mode", "");
	Description.Insert("StartDate", 0);
	Description.Insert("Duration", 0);
	Description.Insert("Status", "");
	Description.Insert("Parameters");
	Description.Insert("NumberInSet", 0);
	
	//@skip-check constructor-function-return-section
	Return Description;
	
EndFunction

// Returns the module metadata description structure
// Returns:
//  Structure - The module metadata:
// * Type - String - The module type, supported values: `CommonModule`, `ExternalDataProcessor`
// * Name - String - The module name
// * Extension - String - The name of the extension that owns the module
// * ManagedApplicationClient - Boolean - Context availability
// * OrdinaryApplicationClient - Boolean - Context availability
// * Server - Boolean - Context availability
// * ServerCall - Boolean - Context availability
// * Global - Boolean - Context availability
Function ModuleMetadataDescription() Export
	
	Description = New Structure;
	Description.Insert("Type", "");
	Description.Insert("Name", "");
	Description.Insert("Extension", "");
	Description.Insert("ManagedApplicationClient", False);
	Description.Insert("OrdinaryApplicationClient", False);
	Description.Insert("Server", False);
	Description.Insert("ServerCall", False);
	Description.Insert("Global", False);
	
	Return Description;
	
EndFunction

#EndRegion

// Engine options.
// 
// Returns:
//  Structure - The engine options:
// * DataExchangeLoadOnCreation - Boolean - By default, when test data is created, write it with `DataExchange.Load = True`
// * DeferredTestRun - Boolean - Run the tests after the enterprise is fully initialized.
Function EngineOptions() Export
	
	Options = New Structure;
	Options.Insert("DataExchangeLoadOnCreation", False);
	Options.Insert("DeferredTestRun", False);
	
	Return Options;
	
EndFunction

#EndRegion

#Region Private

// FilterParameters
// 	Returns the filters structure for searching tests
// Returns:
//  Structure - The filtering parameters:
// * extensions - Undefined - No filtering by extensions
//              - Array of String - The list of test extensions
// * modules - Undefined - No filtering by modules
//           - Array of String - The list of test modules
// * suites - Undefined - No filtering by test sets
//          - Array of String - The list of test sets
// * paths - Undefined - No filtering by paths
//         - Array of String - The list of paths to test methods, a path may be incomplete.
//                                  For example:
//                                  + tests - Search for tests in the tests extension
//                                  + tests.CommonUse - Search for tests in the CommonUse module of the tests extension
//                                  + tests.CommonUse.GetAttributeValue - a specific test
// * tags - Undefined - No filtering by tags
//        - Array of String - The list of tags
// * contexts - Undefined - No filtering by contexts
//            - Array of String - The list of the tested contexts
// * tests - Undefined - No filtering by tests
//         - Array of String - The list of full test method names. ModuleName.MethodName{.Context}
Function FilterParameters() Export
	
	Parameters = New Structure;
	Parameters.Insert("extensions", Undefined);
	Parameters.Insert("modules", Undefined);
	Parameters.Insert("suites", Undefined);
	Parameters.Insert("tags", Undefined);
	Parameters.Insert("contexts", Undefined);
	Parameters.Insert("paths", Undefined);
	Parameters.Insert("tests", Undefined);
	
	Return Parameters;
	
EndFunction

Function ExecutionSettings() Export
	
	Settings = New Structure();
	
	ExecutionParameters = TestExecutionParameters();
	Settings.Insert(ExecutionParameters.InTransaction, False);
	
	Return Settings;
	
EndFunction

Function LoggingParameters() Export
	
	Parameters = New Structure();
	Parameters.Insert("file", "");
	Parameters.Insert("console", False);
	Parameters.Insert("enable", Undefined);
	Parameters.Insert("level", YAxLogging.LogLevels().Debug);
	
	Return Parameters;
	
EndFunction

// The structure of the connection parameters to the external control server
// 
// Returns:
//  Structure - The external test run parameters:
// * port - Number - The server port
// * enable - Boolean - Use external control
// * key - String - The client key, for the greeting
// * transport - String - The transport protocol used
Function ExternalTestRunParameters() Export
	
	Parameters = New Structure();
	Parameters.Insert("port", 0);
	Parameters.Insert("enable", False);
	Parameters.Insert("key", "");
	Parameters.Insert("transport", "ws");
	
	Return Parameters;
	
EndFunction

Function BaseExecutableObjectDescription()
	
	Description = New Structure;
	Description.Insert("Tags");
	Description.Insert("ExecutionSettings");
	Description.Insert("Dependencies");
	Description.Insert("Errors");
	
	Return Description;
	
EndFunction

#EndRegion
