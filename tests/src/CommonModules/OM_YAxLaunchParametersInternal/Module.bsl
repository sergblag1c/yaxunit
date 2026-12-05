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

// Registration of test scenarios for execution
Procedure ExecutableScenarios() Export
	
	YAxTests
		// Tests of the launch key retrieval methods
		.AddTest("LaunchKey")
		.AddTest("LaunchKeyLower")
		
		// Tests of default parameters retrieval
		.AddTest("DefaultTestParameters")
		
		// Tests of enterprise launch parameters parsing
		.AddTest("EnterpriseLaunchParameters")
			.WithParameters("RunUnitTests=true", "true")
			.WithParameters("RunUnitTests=/path/to/config.json", "/path/to/config.json")
			.WithParameters("RunUnitTests;OtherParam=value", True)
			.WithParameters("", Undefined)
		
		// Tests of passed test parameters detection
		.AddTest("PassedTestParameters")
			.WithParameters(True, True)
			.WithParameters(False, False)
			.WithParameters("true", True)
			.WithParameters("false", False)
		
		// Tests of additional parameters parsing
		.AddTest("ParseAdditionalParameters_WithoutAdditionalParameters")
		.AddTest("ParseAdditionalParameters_WithAdditionalParameters")
		
		// Tests of parameters merging
		.AddTest("MergeParameters")
		
		// Tests of value conversion
		.AddTest("ConvertParameterValue")
			.WithParameters("true", True)
			.WithParameters("false", False)
			.WithParameters("yes", "yes")
			.WithParameters(True, True)
			.WithParameters(False, False)
			.WithParameters(123, 123)
			.WithParameters(123.45, 123.45)
			.WithParameters("string", "string");

	// Tests of path resolution
	If YAxEnvironment.IsWindows() Then
		YAxTests
			.AddTest("ResolveRelativePath")
			.WithParameters("", "/workspace", "", "")
			.WithParameters("C:\reports\test.xml", "/workspace", "", "C:\reports\test.xml")
			.WithParameters("reports/test.xml", "/workspace", "/home/project",
				YAxFiles.CombinePaths("/workspace", "reports/test.xml"))
			.WithParameters("reports/test.xml", "", "/home/project",
				YAxFiles.CombinePaths("/home/project", "reports/test.xml"));
	Else
		YAxTests
			.AddTest("ResolveRelativePath")
			.WithParameters("", "/workspace", "", "")
			.WithParameters("/var/reports/test.xml", "/workspace", "", "/var/reports/test.xml")
			.WithParameters("reports/test.xml", "/workspace", "/home/project",
				YAxFiles.CombinePaths("/workspace", "reports/test.xml"))
			.WithParameters("reports/test.xml", "", "/home/project",
				YAxFiles.CombinePaths("/home/project", "reports/test.xml"));
	EndIf;

EndProcedure

#EndRegion

#Region Public

// Test of the launch key retrieval
//
Procedure LaunchKey() Export
	
	// Execution
	Result = YAxLaunchParametersInternal.LaunchKey();

	// Checks
	YAxUnit.ExpectThat(Result, "LaunchKey must return a string")
		.HasType("String")
		.NotEqual("");

EndProcedure

// Test of the launch key retrieval in lower case
//
Procedure LaunchKeyLower() Export
	
	// Execution
	Result = YAxLaunchParametersInternal.LaunchKeyLower();
	LaunchKeyValue = YAxLaunchParametersInternal.LaunchKey();

	// Checks
	YAxUnit.ExpectThat(Result, "LaunchKeyLower")
		.HasType("String")
		.Equal(Lower(LaunchKeyValue));

EndProcedure

// Test of the default test parameters retrieval
//
Procedure DefaultTestParameters() Export
	
	// Execution
	Result = YAxLaunchParametersInternal.DefaultTestParameters();

	// Checks
	YAxUnit.ExpectThat(Result, "DefaultTestParameters must return a structure")
		.HasType("Structure");

EndProcedure

#EndRegion

#Region EnterpriseLaunchParametersTests

// Test of the enterprise launch parameters parsing (value of the "rununittests" key)
//
Procedure EnterpriseLaunchParameters(ParametersString, ExpectedValue) Export
	
	// Execution
	Result = YAxLaunchParametersInternal.EnterpriseLaunchParameters(ParametersString);

	// Checks
	YAxUnit.ExpectThat(Result.Get("rununittests"), "Value of the rununittests parameter")
		.Equal(ExpectedValue);

EndProcedure

#EndRegion

#Region PassedParametersTests

// Test of the passed parameters detection (RunUnitTests)
//
Procedure PassedTestParameters(ParameterValue, ExpectedValue) Export
	
	// Data preparation
	LaunchParameters = New Map;
	LaunchParameters.Insert("rununittests", ParameterValue);

	// Execution
	Result = YAxLaunchParametersInternal.PassedTestParameters(LaunchParameters);

	// Checks
	YAxUnit.ExpectThat(Result.RunUnitTests, "Value of RunUnitTests")
		.Equal(ExpectedValue);

EndProcedure

#EndRegion

#Region AdditionalParametersParsingTests

// Test of the additional parameters parsing - without additional parameters
//
Procedure ParseAdditionalParameters_WithoutAdditionalParameters() Export
	
	// Data preparation
	LaunchParameters = New Map;
	LaunchParameters.Insert("rununittests", True);

	// Execution
	Result = YAxLaunchParametersInternal.ParseAdditionalParameters(LaunchParameters);

	// Checks
	YAxUnit.ExpectThat(Result, "The result must be a structure")
		.HasType("Structure");

EndProcedure

// Test of the additional parameters parsing - with additional parameters
//
Procedure ParseAdditionalParameters_WithAdditionalParameters() Export
	
	// Data preparation
	LaunchParameters = New Map;
	LaunchParameters.Insert("rununittests", True);
	LaunchParameters.Insert("additionalParam", "value");

	// Execution
	Result = YAxLaunchParametersInternal.ParseAdditionalParameters(LaunchParameters);

	// Checks
	YAxUnit.ExpectThat(Result, "The result must be a structure")
		.HasType("Structure");
		
	YAxUnit.ExpectThat(Result.Property("additionalParam"), "Must contain the additional parameter")
		.Equal(True);

EndProcedure

#EndRegion

#Region ParametersMergingTests

// Test of parameters merging
//
Procedure MergeParameters() Export
	
	// Data preparation
	BaseParameters = New Structure;
	BaseParameters.Insert("BaseParameter", "BaseValue");
	BaseParameters.Insert("CommonParameter", "BaseValue");

	AdditionalParameters = New Structure;
	AdditionalParameters.Insert("AdditionalParameter", "AdditionalValue");
	AdditionalParameters.Insert("CommonParameter", "AdditionalValue");

	// Execution
	YAxLaunchParametersInternal.MergeParameters(BaseParameters, AdditionalParameters);

	// Checks
	YAxUnit.ExpectThat(BaseParameters.Property("BaseParameter"), "Must contain the base parameter")
		.Equal(True);
		
	YAxUnit.ExpectThat(BaseParameters.Property("AdditionalParameter"), "Must contain the additional parameter")
		.Equal(True);
		
	YAxUnit.ExpectThat(BaseParameters.CommonParameter, "The common parameter must be overwritten")
		.Equal("AdditionalValue");

EndProcedure

#EndRegion

#Region ValueConversionTests

// Test of the parameter value conversion
//
Procedure ConvertParameterValue(InputValue, ExpectedValue) Export
	
	// Execution
	Result = YAxLaunchParametersInternal.ConvertParameterValue(InputValue);

	// Checks
	YAxUnit.ExpectThat(Result, "Parameter value conversion")
		.Equal(ExpectedValue);

EndProcedure

#EndRegion

#Region PathResolutionTests

// Test of path resolution considering the base directories (data-driven)
//
Procedure ResolveRelativePath(Path, WorkspacePath, ProjectPath, ExpectedPath) Export
	
	Result = YAxLaunchParametersInternal.ResolveRelativePath(Path, WorkspacePath, ProjectPath);

	YAxUnit.ExpectThat(Result, "Path resolution result")
		.Equal(ExpectedPath);

EndProcedure

#EndRegion
