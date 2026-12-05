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
		.AddTest("CallModuleMethod_WithoutParameters")
		.AddTest("CallModuleMethod_WithParameters")
		.AddTest("CallObjectMethod_WithoutParameters")
		.AddTest("CallObjectMethod_WithParameters")
		.AddTest("ParameterArray_DifferentCount")
		.AddTest("ParameterArray_WithGaps")
		.AddTest("DefaultParameter_ValueCheck")
		.AddTest("CallConfigurationFunction_WithoutParameters")
		.AddTest("CallConfigurationFunction_WithParameters");
	
EndProcedure

#Region ModuleSimulationHelperMethods

Procedure Simulation_TestProcedureWithoutParameters() Export
	YAxUnit.Context().SetValue("OM_YAxMethods_ModuleSimulation_WasCalled", True);
EndProcedure

Procedure Simulation_TestProcedureWithParameters(Param1, Param2) Export
	YAxUnit.Context().SetValue("OM_YAxMethods_ModuleSimulation_WasCalled", True);
	CallParameters = YAxCollections.ValueToArray(Param1, Param2);
	YAxUnit.Context().SetValue("OM_YAxMethods_ModuleSimulation_LastParameters", CallParameters);
EndProcedure

Function Simulation_TestFunctionWithoutParameters() Export
	YAxUnit.Context().SetValue("OM_YAxMethods_ModuleSimulation_WasCalled", True);
	Return YAxUnit.Context().Value("OM_YAxMethods_ModuleSimulation_ReturnValue");
EndFunction

Function Simulation_TestFunctionWithParameters(Param1, Param2) Export
	YAxUnit.Context().SetValue("OM_YAxMethods_ModuleSimulation_WasCalled", True);
	CallParameters = YAxCollections.ValueToArray(Param1, Param2);
	YAxUnit.Context().SetValue("OM_YAxMethods_ModuleSimulation_LastParameters", CallParameters);
	Return YAxUnit.Context().Value("OM_YAxMethods_ModuleSimulation_ReturnValue");
EndFunction

#EndRegion

#Region CallModuleMethodTests

Procedure CallModuleMethod_WithoutParameters() Export
	YAxUnit.Context().SetValue("OM_YAxMethods_ModuleSimulation_WasCalled", False);
	
	YAxMethods.CallModuleMethod("OM_YAxMethods", "Simulation_TestProcedureWithoutParameters");
	
	YAxUnit.ExpectThat(YAxUnit.Context().Value("OM_YAxMethods_ModuleSimulation_WasCalled"))
		.IsTrue("The module method without parameters was not called.");
EndProcedure

Procedure CallModuleMethod_WithParameters() Export
	YAxUnit.Context().SetValue("OM_YAxMethods_ModuleSimulation_WasCalled", False);
	YAxUnit.Context().SetValue("OM_YAxMethods_ModuleSimulation_LastParameters", Undefined);
	
	CallParameters = YAxCollections.ValueToArray("String1", 123);
	YAxMethods.CallModuleMethod("OM_YAxMethods", "Simulation_TestProcedureWithParameters", CallParameters);
	
	YAxUnit.ExpectThat(YAxUnit.Context().Value("OM_YAxMethods_ModuleSimulation_WasCalled"))
		.IsTrue("The module method with parameters was not called.");
	
	LastParameters = YAxUnit.Context().Value("OM_YAxMethods_ModuleSimulation_LastParameters");
	YAxUnit.ExpectThat(LastParameters)
		.HasLength(2)
		.Property("[0]").Equal("String1")
		.Property("[1]").Equal(123);
EndProcedure

#EndRegion

#Region CallObjectMethodTests

Procedure CallObjectMethod_WithoutParameters() Export
	YAxUnit.Context().SetValue("OM_YAxMethods_ModuleSimulation_WasCalled", False);
	
	YAxMethods.CallObjectMethod(OM_YAxMethods, "Simulation_TestProcedureWithoutParameters");
	
	YAxUnit.ExpectThat(YAxUnit.Context().Value("OM_YAxMethods_ModuleSimulation_WasCalled"))
		.IsTrue("The object method without parameters was not called.");
EndProcedure

Procedure CallObjectMethod_WithParameters() Export
	YAxUnit.Context().SetValue("OM_YAxMethods_ModuleSimulation_WasCalled", False);
	YAxUnit.Context().SetValue("OM_YAxMethods_ModuleSimulation_LastParameters", Undefined);
	
	CallParameters = YAxCollections.ValueToArray(Date(2023, 1, 1), True);
	YAxMethods.CallObjectMethod(OM_YAxMethods, "Simulation_TestProcedureWithParameters", CallParameters);
	
	YAxUnit.ExpectThat(YAxUnit.Context().Value("OM_YAxMethods_ModuleSimulation_WasCalled"))
		.IsTrue("The object method with parameters was not called.");
	
	LastParameters = YAxUnit.Context().Value("OM_YAxMethods_ModuleSimulation_LastParameters");
	YAxUnit.ExpectThat(LastParameters)
		.HasLength(2)
		.Property("[0]").Equal(Date(2023, 1, 1))
		.Property("[1]").Equal(True);
EndProcedure

#EndRegion

#Region ParameterArrayTests

Procedure ParameterArray_DifferentCount() Export
	Array0 = YAxMethods.ParameterArray();
	YAxUnit.ExpectThat(Array0).HasLength(0, "An empty call of ParameterArray must return an empty array");
	
	Array1 = YAxMethods.ParameterArray("Param1");
	YAxUnit.ExpectThat(Array1)
		.HasLength(1)
		.Property("[0]").Equal("Param1");
	
	Array3 = YAxMethods.ParameterArray("Param1", 123, False);
	YAxUnit.ExpectThat(Array3)
		.HasLength(3)
		.Property("[0]").Equal("Param1")
		.Property("[1]").Equal(123)
		.Property("[2]").Equal(False);
	
	Array10 = YAxMethods.ParameterArray(1, 2, 3, 4, 5, 6, 7, 8, 9, 10);
	YAxUnit.ExpectThat(Array10).HasLength(10);
	YAxUnit.ExpectThat(Array10[9]).Equal(10);
EndProcedure

Procedure ParameterArray_WithGaps() Export
	DefaultValue = YAxMethods.DefaultParameter();
	
	Array = YAxMethods.ParameterArray("Param1", , "Param3", , "Param5");
	YAxUnit.ExpectThat(Array)
		.HasLength(5)
		.Property("[0]").Equal("Param1")
		.Property("[1]").Equal(DefaultValue)
		.Property("[2]").Equal("Param3")
		.Property("[3]").Equal(DefaultValue)
		.Property("[4]").Equal("Param5");
EndProcedure

#EndRegion

#Region DefaultParameterTests

Procedure DefaultParameter_ValueCheck() Export
	ExpectedValue = "<[DefaultInputParameterValue]>";
	ActualValue = YAxMethods.DefaultParameter();
	YAxUnit.ExpectThat(ActualValue).Equal(ExpectedValue);
EndProcedure

#EndRegion

#Region CallConfigurationFunctionTests

Procedure CallConfigurationFunction_WithoutParameters() Export
	ExpectedResult = "ResultOfFunctionWithoutParameters";
	YAxUnit.Context().SetValue("OM_YAxMethods_ModuleSimulation_ReturnValue", ExpectedResult);
	YAxUnit.Context().SetValue("OM_YAxMethods_ModuleSimulation_WasCalled", False);
	
	Result = YAxMethods.CallConfigurationFunction("OM_YAxMethods", "Simulation_TestFunctionWithoutParameters");
	
	YAxUnit.ExpectThat(YAxUnit.Context().Value("OM_YAxMethods_ModuleSimulation_WasCalled"))
		.IsTrue("The module function without parameters was not called.");
	YAxUnit.ExpectThat(Result).Equal(ExpectedResult);
EndProcedure

Procedure CallConfigurationFunction_WithParameters() Export
	ExpectedResult = "ResultWithParameters";
	YAxUnit.Context().SetValue("OM_YAxMethods_ModuleSimulation_ReturnValue", ExpectedResult);
	YAxUnit.Context().SetValue("OM_YAxMethods_ModuleSimulation_WasCalled", False);
	YAxUnit.Context().SetValue("OM_YAxMethods_ModuleSimulation_LastParameters", Undefined);
	
	CallParameters = YAxCollections.ValueToArray("FunctionParam", 99);
	Result = YAxMethods.CallConfigurationFunction("OM_YAxMethods", "Simulation_TestFunctionWithParameters", CallParameters);
	
	YAxUnit.ExpectThat(YAxUnit.Context().Value("OM_YAxMethods_ModuleSimulation_WasCalled"))
		.IsTrue("The module function with parameters was not called.");
	YAxUnit.ExpectThat(Result).Equal(ExpectedResult);
	
	LastParameters = YAxUnit.Context().Value("OM_YAxMethods_ModuleSimulation_LastParameters");
	YAxUnit.ExpectThat(LastParameters)
		.HasLength(2)
		.Property("[0]").Equal("FunctionParam")
		.Property("[1]").Equal(99);
EndProcedure

#EndRegion

#EndRegion
