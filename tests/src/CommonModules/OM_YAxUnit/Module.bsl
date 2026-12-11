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
		.AddTestSuite("MainSuite")
			.AddTest("Skip")
			.AddTest("FailedWithMessage")
			.AddTest("FailedWithoutParameters")
			.AddTest("FailedWithActualAndExpectedValues")
			.AddTest("FailedWithActualValueOnly")
			.AddTest("ContextCheck")
			.AddServerTest("DefaultTransactionIsActive")
			.AddTest("CurrentTestDescription")
			.AddTest("CurrentTestSuiteDescription")
			.AddTest("CurrentTestModuleDescription")
		.AddTestSuite("OverriddenSuite").Before("Before_OverriddenSuite")
			.AddTest("OverriddenContextCheck").Before("Before_OverriddenContextCheck")
		.AddTestSuite("RepeatedContextCheck")
			.AddTest("ContextCheck")
			.AddTest("Environment");
	
EndProcedure

Procedure BeforeAllTests() Export
	
	YAxUnit.Context().SetValue("Global", 1);
	YAxUnit.Context().SetValue("Overridden", 5);
	YAxUnit.Context().SetValue("Collection", New Array());
	YAxUnit.Context().Value("Collection").Add("BeforeAllTests");
	
EndProcedure

Procedure BeforeTestSuite() Export
	
	YAxUnit.Context().SetValue("Set", 2);
	YAxUnit.Context().Value("Collection").Add("BeforeTestSuite");
	
EndProcedure

Procedure BeforeEachTest() Export
	
	YAxUnit.Context().SetValue("Test", 3);
	YAxUnit.Context().SetValue("Overridden", 3);
	YAxUnit.Context().Value("Collection").Add("BeforeEachTest");
	
EndProcedure

Procedure AfterEachTest() Export
	
	YAxUnit.Context().Value("Collection").Add("AfterEachTest");
	
EndProcedure

Procedure AfterTestSuite() Export
	
	YAxUnit.Context().Value("Collection").Add("AfterTestSuite");
	
EndProcedure

Procedure AfterAllTests() Export
	
	YAxUnit.Context().Value("Collection").Add("AfterAllTests");
	
	// It is impossible to determine exactly how many tests there will be for the thick client in the file mode
	YAxUnit.ExpectThat(YAxUnit.Context().Value("Collection").Count())
		.InList(YAxCollections.ValueToArray(24, 26));
	
EndProcedure

Procedure Skip() Export
	
	YAxUnit.Skip("The test is skipped");
	Raise "The test skip did not work";
	
EndProcedure

Procedure FailedWithMessage() Export
	
	Error = FailureError("The test must fail with a message");
	
	YAxUnit.ExpectThat(Error)
		.Filled()
		.Property("ErrorType").Equal(YAxFactoryInternal.ErrorTypes().AssertionError)
		.Property("Message")
			.Filled()
			.Equal("The test must fail with a message");
	
EndProcedure

Procedure FailedWithoutParameters() Export
	
	Error = FailureError();
	
	YAxUnit.ExpectThat(Error)
		.Filled()
		.Property("ErrorType").Equal(YAxFactoryInternal.ErrorTypes().AssertionError);
	
EndProcedure

Procedure FailedWithActualAndExpectedValues() Export
	
	Actual = 10;
	Expected = 20;
	
	Error = FailureError("The value does not match the expected one", Actual, Expected);
	
	YAxUnit.ExpectThat(Error)
		.Filled()
		.Property("ErrorType").Equal(YAxFactoryInternal.ErrorTypes().AssertionError)
		.Property("Message")
			.Filled()
			.Equal("The value does not match the expected one")
		.Property("CheckedValue")
			.Filled()
			.Contains("10")
		.Property("ExpectedValue")
			.Filled()
			.Contains("20");
	
EndProcedure

Procedure FailedWithActualValueOnly() Export
	
	Actual = "Invalid value";
	
	Error = FailureError("An invalid value was received", Actual);
	
	YAxUnit.ExpectThat(Error)
		.Filled()
		.Property("ErrorType").Equal(YAxFactoryInternal.ErrorTypes().AssertionError)
		.Property("Message")
			.Filled()
			.Equal("An invalid value was received")
		.Property("CheckedValue")
			.Filled()
			.Contains(Actual)
		.Property("ExpectedValue").IsUndefined();
	
EndProcedure

Procedure ContextCheck() Export
	
	YAxUnit.ExpectThat(YAxUnit.Context().Value("Global"), "Global context value").Equal(1);
	YAxUnit.ExpectThat(YAxUnit.Context().Value("Set"), "Suite context value").Equal(2);
	YAxUnit.ExpectThat(YAxUnit.Context().Value("Test"), "Test context value").Equal(3);
	YAxUnit.ExpectThat(YAxUnit.Context().Value("Overridden"), "Overridden context value").Equal(3);
	YAxUnit.ExpectThat(YAxUnit.Context().Value("Collection"))
		.HasLengthGreaterThan(2)
		.Contains("BeforeAllTests")
		.Contains("BeforeTestSuite")
		.Contains("BeforeEachTest");
	YAxUnit.ExpectThat(YAxUnit.Context().Value("OverriddenSuiteCollection")).Equal(Undefined);
	
EndProcedure

Procedure Before_OverriddenSuite() Export
	
	YAxUnit.Context().SetValue("Set", -2);
	YAxUnit.Context().Value("Collection").Add("Before_OverriddenSuite");
	YAxUnit.Context().SetValue("OverriddenSuiteCollection", New Array());
	YAxUnit.Context().Value("OverriddenSuiteCollection").Add("Before_OverriddenSuite");
	
EndProcedure

Procedure Before_OverriddenContextCheck() Export
	
	YAxUnit.Context().SetValue("Test", -3);
	YAxUnit.Context().SetValue("Overridden", -3);
	YAxUnit.Context().Value("Collection").Add("Before_OverriddenContextCheck");
	YAxUnit.Context().Value("OverriddenSuiteCollection").Add("Before_OverriddenContextCheck");
	
EndProcedure

Procedure OverriddenContextCheck() Export
	
	YAxUnit.ExpectThat(YAxUnit.Context().Value("Global"), "Global context value").Equal(1);
	YAxUnit.ExpectThat(YAxUnit.Context().Value("Set"), "Suite context value").Equal(-2);
	YAxUnit.ExpectThat(YAxUnit.Context().Value("Test"), "Test context value").Equal(-3);
	YAxUnit.ExpectThat(YAxUnit.Context().Value("Overridden"), "Overridden context value").Equal(-3);
	YAxUnit.ExpectThat(YAxUnit.Context().Value("Collection"))
		.HasLengthGreaterThan(4)
		.Contains("BeforeAllTests")
		.Contains("BeforeTestSuite")
		.Contains("Before_OverriddenSuite")
		.Contains("BeforeEachTest")
		.Contains("Before_OverriddenContextCheck");
	YAxUnit.ExpectThat(YAxUnit.Context().Value("OverriddenSuiteCollection"))
		.HasLengthGreaterThan(1)
		.Contains("Before_OverriddenSuite")
		.Contains("Before_OverriddenContextCheck");
	
EndProcedure

#If Server Or ThickClientOrdinaryApplication Or ThickClientManagedApplication Then
Procedure DefaultTransactionIsActive() Export

	YAxUnit.ExpectThat(TransactionActive(), "The transaction from the default settings is not active")
		.IsTrue();

EndProcedure
#EndIf

Procedure Environment() Export
	
	Environment = YAxUnit.Environment();
	
	Assertion = YAxUnit.ExpectThat(Environment)
		.Filled()
		.HasType("Structure")
		.Property("EmbeddedLanguage").Equal("en")
		.Property("WebClient").Equal(False)
		.Property("PlatformVersion")
		.Property("FileInfobase")
		.Property("ClientOperatingSystem")
		.Property("ClientArchitecture")
		.Property("ServerOperatingSystem")
		.Property("ServerArchitecture")
		.Property("Environment");
#If ThickClientOrdinaryApplication Then
	Assertion.Property("OrdinaryApplication").Equal(True)
		.Property("ThickClient").Equal(True);
#ElsIf ThickClientManagedApplication Then
	Assertion.Property("OrdinaryApplication").Equal(False)
		.Property("ThickClient").Equal(True);
#ElsIf Client Then
	Assertion.Property("OrdinaryApplication").Equal(False)
		.Property("ThickClient").Equal(False);
#EndIf
	
EndProcedure

Procedure CurrentTestDescription() Export
	
	Description = YAxUnit.CurrentTestDescription();
	
	YAxUnit.ExpectThat(Description)
		.Property("Name").Equal("CurrentTestDescription")
		.Property("Method").Equal("CurrentTestDescription")
		.Property("FullMethodName").Equal("OM_YAxUnit.CurrentTestDescription")
		.Property("Mode").Filled()
		.Property("StartDate").Filled()
		.Property("Duration").Equal(0)
		.Property("Status").Equal("Running")
		.Property("Parameters").IsUndefined()
		.Property("NumberInSet").Filled()
		.Property("Tags")
		.Property("ExecutionSettings")
		.Property("Dependencies")
		.Property("Errors");
	
EndProcedure

Procedure CurrentTestSuiteDescription() Export
	
	Description = YAxUnit.CurrentTestSuiteDescription();
	
	YAxUnit.ExpectThat(Description)
		.Property("Name").Equal("MainSuite")
		.Property("Presentation").Equal("MainSuite")
		.Property("Mode").Filled()
		.Property("Tests").Contains(YAxUnit.Predicate().Attribute("Name").Equal("CurrentTestSuiteDescription"))
		.Property("StartDate").Filled()
		.Property("Duration").Equal(0)
		.Property("Run").IsTrue()
		.Property("Tags")
		.Property("ExecutionSettings")
		.Property("Dependencies")
		.Property("Errors");
	
EndProcedure

Procedure CurrentTestModuleDescription() Export
	
	Description = YAxUnit.CurrentTestModuleDescription();
	
	YAxUnit.ExpectThat(Description)
		.Property("Metadata.Name").Equal("OM_YAxUnit")
		.Property("TestSets").NotFilled()
		.Property("Tags")
		.Property("ExecutionSettings")
		.Property("Dependencies")
		.Property("Errors");
	
EndProcedure

#EndRegion

#Region Private

Function FailureError(Message = Undefined, ActualValue = Undefined, ExpectedValue = Undefined)
	
	Try
		YAxUnit.Fail(Message, ActualValue, ExpectedValue);
	Except
		Error = ErrorInfo();
	EndTry;
	
	Test = New Structure("Errors, FullMethodName", New Array(), "Test");
	YAxErrorRegistrationInternal.RegisterTestExecutionError(Test, Error);
	Return Test.Errors[0];
	
EndFunction

#EndRegion
