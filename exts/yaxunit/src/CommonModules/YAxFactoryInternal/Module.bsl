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

#Region Enums

// Error types.
//
// Returns:
//  FixedStructure - The types of possible errors:
//  * NotImplemented - String
//  * ComparisonError - String
//  * EventHandlingError - String
//  * AssertionError - String
//  * ExecutionError - String
//  * TestLoadingError - String
//  * TooFewParameters - String
//  * TooManyParameters - String
//  * InvalidExecutionContext - String
//  * Skipped - String
Function ErrorTypes() Export
	
	Types = New Structure;
	
	For Each ErrorTypeItem In ErrorTypeParameters() Do
		Types.Insert(ErrorTypeItem.Key, ErrorTypeItem.Key);
	EndDo;
	
	//@skip-check constructor-function-return-section
	Return New FixedStructure(Types);
	
EndFunction

Function ErrorTypeParameters(Cache = True) Export
	
	If Cache Then
		YAxInternalReusable.ErrorTypeParameters();
	EndIf;
	
	Statuses = YAxFactory.TestExecutionStatuses();
	Fields = "Key, Presentation, Status";
	
	ErrorTypeList = New Array();
	ErrorTypeList.Add(New Structure(Fields, "NotImplemented", "Not implemented", Statuses.NotImplemented));
	ErrorTypeList.Add(New Structure(Fields, "ComparisonError", "Comparison error", Statuses.Error));
	ErrorTypeList.Add(New Structure(Fields, "EventHandlingError", "Event handling error", Statuses.Broken));
	ErrorTypeList.Add(New Structure(Fields, "AssertionError", "Assertion error", Statuses.Error));
	ErrorTypeList.Add(New Structure(Fields, "ExecutionError", "Execution error", Statuses.Broken));
	ErrorTypeList.Add(New Structure(Fields, "TestLoadingError", "Test loading error", Statuses.Broken));
	ErrorTypeList.Add(New Structure(Fields, "TooFewParameters", "Too few actual parameters", Statuses.Broken));
	ErrorTypeList.Add(New Structure(Fields, "TooManyParameters", "Too many actual parameters", Statuses.Broken));
	ErrorTypeList.Add(New Structure(Fields, "InvalidExecutionContext", "Incorrect execution context", Statuses.Skipped));
	ErrorTypeList.Add(New Structure(Fields, "Skipped", "Skipped", Statuses.Skipped));
	
	Return YAxCollections.ToStructure(ErrorTypeList, "Key");
	
EndFunction

#EndRegion

#Region DataStructures

// Test module description.
//
// Parameters:
//  ModuleMetadata - see ModuleMetadataDescription
//  TestSets - Array of see YAxFactoryInternal.TestSetDescription
//
// Returns:
//  Structure - The test module description:
// * Metadata - see ModuleMetadataDescription
// * Tags - Array of String - The set tags collection
// * TestSets - Array of see YAxFactoryInternal.TestSetDescription
// * Errors - Array of see YAxFactoryInternal.OccurredErrorDescription
// * ExecutionSettings - Structure - The test execution settings
// * Dependencies - Array of see YAxFactory.NewDependencyDescription - The test module dependencies
Function TestModuleDescription(ModuleMetadata, TestSets) Export
	
	Description = BaseRegisteredObjectDescription();
	
	Description.Insert("Metadata", ModuleMetadata);
	Description.Insert("TestSets", TestSets);
	
	Return Description;
	
EndFunction

// TestSetDescription
//  Returns the description of a registered test set.
//  This structure is used at the stage of building descriptions of the existing tests
// Parameters:
//  Name - String - The set name
//  TagsString - String - The set tags
//
// Returns:
//  Structure - The test set description:
// * Name - String - The set name
// * Presentation - String - The presentation, a short description
// * Tags - Array of String - The set tags collection
// * Tests - Array of see TestDescription - The set tests collection, see TestDescription
// * Errors - Array of see YAxFactoryInternal.OccurredErrorDescription - The test registration error descriptions
// * ExecutionSettings - Structure - The test execution settings
// * Dependencies - Array of see YAxFactory.NewDependencyDescription - The test set dependencies
Function TestSetDescription(Name, TagsString = "") Export
	
	Description = BaseRegisteredObjectDescription();
	
	Description.Insert("Name", String(Name));
	Description.Insert("Presentation", String(Name));
	Description.Insert("Tests", New Array);
	
	If ValueIsFilled(TagsString) Then
		Description.Tags = YAxStrings.SplitString(TagsString, ",");
	EndIf;
	
	Return Description;
	
EndFunction

// TestDescription
//  Returns the description of a registered test.
//  This structure is used at the stage of building descriptions of the existing tests
// Parameters:
//  Name - String - The test method name
//  Presentation - String - The presentation, a short test description
//  CallContexts - Array of String - The test execution contexts, see YAxFactory.CallContexts
//  Tags - String - A comma-separated tags string
//       - Array of String - A tags set
//
// Returns:
//  Structure - The test description:
// * Name - String - The test (test method) name
// * Presentation - String - The test presentation
// * Tags - Array of String - The test tags
// * CallContexts - Array of String - The test execution contexts, see YAxFactory.CallContexts
// * ExecutionSettings - Structure - The test execution settings
// * Parameters - Undefined, Array of Arbitrary - The test parameters
// * NumberInSet - Number - The test ordinal number in the set
// * Dependencies - Array of see YAxFactory.NewDependencyDescription - The test dependencies
// * Errors - Array of see YAxFactoryInternal.OccurredErrorDescription - The test registration error descriptions
Function TestDescription(Name, Presentation, CallContexts, Val Tags = "") Export
	
	Description = BaseRegisteredObjectDescription();
	Description.Insert("Name", String(Name));
	Description.Insert("Presentation", String(Presentation));
	Description.Insert("CallContexts", CallContexts);
	Description.Insert("Parameters", Undefined);
	Description.Insert("NumberInSet", 0);
	
	If TypeOf(Tags) = Type("String") Then
		Description.Tags = YAxStrings.SplitString(Tags, ",");
	ElsIf ValueIsFilled(Tags) Then
		Description.Tags = Tags;
	EndIf;
	
	Return Description;
	
EndFunction

// Creates the description of an executable test module.
//  Contains all the information required for a test run, as well as the result data
// Parameters:
//  TestModule - see TestModuleDescription
//
// Returns:
//  see YAxFactory.ExecutableTestModuleDescription
Function NewExecutableTestModuleDescription(TestModule) Export
	
	Description = YAxFactory.ExecutableTestModuleDescription();
	FillBaseExecutableObjectDescription(Description, TestModule);
	
	Description.Metadata = TestModule.Metadata;
	Description.TestSets = New Array;
	
	Return Description;
	
EndFunction

// Creates the description of an executable test set
//  Returns the description of an executable test set.
//  Contains the data required to perform a test run
// Parameters:
//  TestSet - see TestSetDescription
//
// Returns:
//  see YAxFactory.ExecutableTestSetDescription
Function NewExecutableTestSetDescription(TestSet) Export
	
	Description = YAxFactory.ExecutableTestSetDescription();
	FillBaseExecutableObjectDescription(Description, TestSet);
	
	Description.Name = TestSet.Name;
	Description.Presentation = TestSet.Presentation;
	Description.Mode = "";
	Description.Tests = New Array;
	Description.Run = Description.Errors.Count() = 0;
	Description.StartDate = 0;
	Description.Duration = 0;
	
	Return Description;
	
EndFunction

// ExecutableTestDescription
//  Returns the description of an executable test
//  Contains the data required to perform a test run
//
// Parameters:
//  Test - see TestDescription
//  Mode - see YAxFactory.CallContexts
//  TestModule - see TestModuleDescription
//
// Returns:
//  see YAxFactory.ExecutableTestDescription
Function NewExecutableTestDescription(Test, Mode, TestModule) Export
	
	FullMethodName = StrTemplate("%1.%2", TestModule.Metadata.Name, Test.Name);
	Presentation = TestPresentation(Test);
	
	Description = YAxFactory.ExecutableTestDescription();
	FillBaseExecutableObjectDescription(Description, Test);
	
	Description.Name = Presentation;
	Description.Method = Test.Name;
	Description.FullMethodName = FullMethodName;
	Description.Mode = Mode;
	Description.StartDate = 0;
	Description.Duration = 0;
	Description.Status = YAxFactory.TestExecutionStatuses().Pending;
	Description.Parameters = Test.Parameters;
	Description.NumberInSet = Test.NumberInSet;
	
	//@skip-check constructor-function-return-section
	Return Description;
	
EndFunction

// OccurredErrorDescription
//  Returns the base error structure
//
// Parameters:
//  MessageText - String - The error description
//
// Returns:
//  Structure - The occurred error description:
// * Message - String - The occurred error description
// * Stack - String - The occurred error stack
// * ErrorType - String - The occurred error type. For the available values see YAxFactoryInternal.ErrorTypes
// * Log - Array of String
Function OccurredErrorDescription(MessageText) Export
	
	Description = New Structure("Stack, ErrorType", "", "");
	Description.Insert("Message", MessageText);
	Description.Insert("Log", New Array);
	
	Return Description;
	
EndFunction

// Returns the base structure of the fact and expectation check error
//
// Parameters:
//  MessageText - String
//
// Returns:
//  Structure - The occurred error description:
// * Message - String - The occurred error description
// * Stack - String - The occurred error stack
// * ErrorType - String - The occurred error type. For the available values see YAxFactoryInternal.ErrorTypes
// * Log - Array of String
// * CheckedValue - Arbitrary - The checked, actual value
// * ExpectedValue - Arbitrary - The expected value
Function ComparisonOccurredErrorDescription(MessageText) Export
	
	Description = OccurredErrorDescription(MessageText);
	Description.ErrorType = ErrorTypes().AssertionError;
	Description.Insert("CheckedValue");
	Description.Insert("ExpectedValue");
	
	//@skip-check constructor-function-return-section
	Return Description;
	
EndFunction

// Returns the base structure of the test skip error
//
// Parameters:
//  MessageText - String
//
// Returns:
//  see OccurredErrorDescription
Function SkipOccurredErrorDescription(MessageText) Export
	
	Description = OccurredErrorDescription(MessageText);
	Description.ErrorType = ErrorTypes().Skipped;
	
	Return Description;
	
EndFunction

// Test execution event description.
//
// Parameters:
//  Module - see YAxFactory.ExecutableTestModuleDescription
//  Set 	- see YAxFactory.ExecutableTestSetDescription
//  Test 	- see YAxFactory.ExecutableTestDescription
//
// Returns:
//  Structure - The test execution event description:
// * Module - see YAxFactory.ExecutableTestModuleDescription
// * Set 	- see YAxFactory.ExecutableTestSetDescription
// * Test 	- see YAxFactory.ExecutableTestDescription
Function TestExecutionEventDescription(Module, Set = Undefined, Test = Undefined) Export
	
	Description = New Structure();
	Description.Insert("Module", Module);
	Description.Insert("Set", Set);
	Description.Insert("Test", Test);
	
	//@skip-check constructor-function-return-section
	Return Description;
	
EndFunction

// Builds the description of the checked value.
// Used in assertions to build a friendly error message.
//
// Parameters:
//  CheckedValue - Arbitrary - The checked value
//
// Returns:
//  Structure - The checked value description:
// * Value - Arbitrary
// * Presentation - String - The object presentation
//                 - Undefined - If not set, the platform presentation is used (`String(Value)`)
// * PropertyName - String, Number, Undefined - The name of the checked property or index
Function CheckedValueDescription(CheckedValue) Export
	
	Description = New Structure();
	Description.Insert("Value", CheckedValue);
	Description.Insert("Presentation", Undefined);
	Description.Insert("PropertyName", Undefined);
	
	Return Description;
	
EndFunction

// Check description.
//
// Parameters:
//  CheckedValue - Arbitrary
//
// Returns:
//  Structure - The check description:
// * CheckedObject - see CheckedValueDescription
// * ErrorPrefix - String, Undefined -
// * CheckDescription - String, Undefined -
Function CheckDescription(CheckedValue) Export
	
	Description = New Structure();
	Description.Insert("CheckedObject", CheckedValueDescription(CheckedValue));
	Description.Insert("ErrorPrefix", Undefined);
	Description.Insert("CheckDescription", Undefined);
	
	Return Description;
	
EndFunction

#Region Dependencies

Function DependencyResolutionResult() Export
	
	Result = New Structure();
	Result.Insert("Success", False);
	Result.Insert("Error", Undefined);
	Result.Insert("SavedContext", Undefined);
	Result.Insert("SavedClientContext", Undefined);
	Result.Insert("SavedServerContext", Undefined);
	Result.Insert("ClientAvailability", True);
	Result.Insert("ServerAvailability", True);
	
	Return Result;
	
EndFunction

#EndRegion

#EndRegion

#Region ContextConstructors

// Execution context data.
//
// Returns:
//  Structure - The execution context data:
// * Level - String - For the possible values see YAxFactory.ExecutionLevels
//  * Module  - Undefined - There is no executable module
//            - see YAxFactory.ExecutableTestModuleDescription
//  * Set   - Undefined - There is no executable test set
//            - see YAxFactory.ExecutableTestSetDescription
//  * Test    - Undefined - There is no executable test
//            - see YAxFactory.ExecutableTestDescription
Function NewExecutionContext() Export
	
	Context = New Structure();
	Context.Insert("Level", "");
	Context.Insert("Module", Undefined);
	Context.Insert("Set", Undefined);
	Context.Insert("Test", Undefined);
	
	Return Context;
	
EndFunction

// Check result description.
//
// Parameters:
//  Success - Boolean - Successful
//
// Returns:
//  Structure - The check result description:
// * Messages - Array of Arbitrary
// * Success - Boolean
Function CheckResultDescription(Success = True) Export
	
	Description = New Structure();
	Description.Insert("Messages", New Array);
	Description.Insert("Success", Success);
	
	Return Description;
	
EndFunction

#EndRegion

// ModuleContexts
//  Returns the collection of the module execution contexts available
// Parameters:
//  Module - see ModuleMetadataDescription
//
// Returns:
//  Array of String - The module contexts, for the possible values see YAxFactory.CallContexts
Function ModuleContexts(Module) Export
	
	Contexts = YAxFactory.CallContexts();
	
	ResultContexts = New Array();
	
	If Module.Server Then
		ResultContexts.Add(Contexts.Server);
	EndIf;
	
	If Module.ManagedApplicationClient Then
		ResultContexts.Add(Contexts.ManagedApplicationClient);
	EndIf;
	
	If Module.OrdinaryApplicationClient Then
		ResultContexts.Add(Contexts.OrdinaryApplicationClient);
	EndIf;
	
	Return ResultContexts;
	
EndFunction

// ApplicationContexts
//  Returns the collection of the application contexts available
// Returns:
//  Array of String - The application contexts, for the possible values see YAxFactory.CallContexts
Function ApplicationContexts() Export
	
	Environment = YAxEnvironment.EnvironmentDescription();
	Contexts = YAxFactory.CallContexts();
	AppContexts = New Array();
	
	AppContexts.Add(Contexts.Server);
	AppContexts.Add(Contexts.ServerCall);
	
	If Environment.OrdinaryApplication Then
		AppContexts.Add(Contexts.OrdinaryApplicationClient);
	Else
		AppContexts.Add(Contexts.ManagedApplicationClient);
	EndIf;
	
	Return AppContexts;
	
EndFunction

// ExecutionContext
//  Returns the execution context by the call context
// Parameters:
//  CallContext - String - The call context, see YAxFactory.CallContexts
//
// Returns:
//  Undefined, String - The execution context
Function ExecutionContext(CallContext) Export
	
	CallContexts = YAxFactory.CallContexts();
	
	If CallContext = CallContexts.Server Then
		
		Return YAxFactory.ExecutionContexts().Server;
		
	ElsIf CallContext = CallContexts.ManagedApplicationClient
		OR CallContext = CallContexts.OrdinaryApplicationClient
		OR CallContext = CallContexts.ServerCall Then
		
		Return YAxFactory.ExecutionContexts().Client;
		
	Else
		
		Return Undefined;
		
	EndIf;
	
EndFunction

// Builds the test presentation
//
// Parameters:
//  Test - see TestDescription
//
// Returns:
//  String - The test presentation
Function TestPresentation(Test) Export
	
	If ValueIsFilled(Test.Presentation) Then
		Presentation = Test.Presentation;
	ElsIf ValueIsFilled(Test.Parameters) Then
		ParametersPresentation = StrConcat(Test.Parameters, ", ");
		Presentation = StrTemplate("%1(%2)", Test.Name, ParametersPresentation);
	Else
		Presentation = Test.Name;
	EndIf;
	
	Return Presentation;
	
EndFunction

Function ValueTableFillParameters(Val ObjectCreationParameters = Undefined) Export
	
	If ObjectCreationParameters = Undefined Then
		ObjectCreationParameters = YAxFactory.ObjectCreationParameters();
	Else
		InputObjectCreationParameters = ObjectCreationParameters;
		ObjectCreationParameters = YAxFactory.ObjectCreationParameters();
		FillPropertyValues(ObjectCreationParameters, InputObjectCreationParameters);
	EndIf;
	
	Return New FixedStructure("MetadataObjectCreationParameters", ObjectCreationParameters);
	
EndFunction

// Report generator parameters.
// Describes the report formats provided by the module
//
// Returns:
//  Structure - The report generator parameters:
// * Formats - Structure - The report formats provided by the module
Function ReportGeneratorParameters() Export
	
	Parameters = New Structure();
	Parameters.Insert("Formats", New Structure);
	
	Return Parameters;
	
EndFunction

// Report format description.
//
// Parameters:
//  FormatID - String - The unique report format identifier
//  Presentation - String - The user report presentation, shown in the testing settings form
//
// Returns:
//  Structure - The report format description:
// * Id - String - The unique report format identifier
// * Presentation - String - The user report presentation, shown in the testing settings form
// * WriteToDirectory - Boolean - The report is written to a directory; in this case the `StandaloneReportRecording` flag must be set
// * FileSelectionFilter - String - The selection filter, used in the testing settings form
// * DefaultFileName - String - For reports written to a file, the file name when a directory is specified in the parameters
// * StandaloneReportRecording - Boolean - The way the report is written to files.
//											True - The report generation module writes the report itself
//											False - The report generation module produces data that the engine writes
Function ReportFormatDescription(FormatID, Presentation) Export
	
	Description = New Structure();
	Description.Insert("Id", FormatID);
	Description.Insert("Presentation", Presentation);
	Description.Insert("WriteToDirectory", False);
	Description.Insert("FileSelectionFilter", "");
	Description.Insert("DefaultFileName", "");
	Description.Insert("StandaloneReportRecording", False);
	
	Return Description;
	
EndFunction

// Available Allure properties
// 
// Returns:
//  Structure - The properties:
// * Id - String
// * Description - String
// * DescriptionHtml - String
// * Severity - String
// * Owner - String
// * Epic - String
// * Feature - String
// * Story - String
// * ParentSet - String
// * Set - String
// * SubordinateSet - String
// * Package - String
Function AllureProperties() Export
	
	Properties = New Structure;
	
	Properties.Insert("Id", "testCaseId");
	Properties.Insert("Description", "description");
	Properties.Insert("DescriptionHtml", "descriptionHtml");
	Properties.Insert("Severity", "severity");
	Properties.Insert("Owner", "owner");
	Properties.Insert("Epic", "epic");
	Properties.Insert("Feature", "feature");
	Properties.Insert("Story", "story");
	Properties.Insert("ParentSet", "parentSuite");
	Properties.Insert("Set", "suite");
	Properties.Insert("SubordinateSet", "subSuite");
	Properties.Insert("Package", "package");
	
	Return Properties;
	
EndFunction

#EndRegion

#Region Private

Function BaseRegisteredObjectDescription()
	
	Description = New Structure();
	
	Description.Insert("Tags", New Array);
	
	Description.Insert("ExecutionSettings", New Structure());
	Description.Insert("Dependencies", New Array());
	
	Description.Insert("Errors", New Array);
	
	Return Description;
	
EndFunction

Procedure FillBaseExecutableObjectDescription(ExecutableObject, RegisteredObject)
	
	ExecutableObject.Tags = YAxCollections.CopyArray(RegisteredObject.Tags);
	
	ExecutableObject.ExecutionSettings = YAxCollections.CopyStructure(RegisteredObject.ExecutionSettings);
	ExecutableObject.Dependencies = YAxCollections.CopyArray(RegisteredObject.Dependencies);
	
	ExecutableObject.Errors = YAxCollections.CopyArray(RegisteredObject.Errors);
	
	If RegisteredObject.Property("ReportProperties") Then
		ExecutableObject.Insert("ReportProperties", YAxCollections.CopyMap(RegisteredObject.ReportProperties));
	EndIf;
	If RegisteredObject.Property("AllureProperties") Then
		ExecutableObject.Insert("AllureProperties", YAxCollections.CopyMap(RegisteredObject.AllureProperties));
	EndIf;
	
EndProcedure

#EndRegion
