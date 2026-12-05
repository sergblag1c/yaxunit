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
// Test registration
YAxTests
	.AddTest("SetAndGetValue")
	.AddTest("CurrentContextReturnsStructure");
EndProcedure

Procedure SetAndGetValue() Export
// Check that a value can be set in and retrieved from the test context
ContextKey = "TestKey";
ContextValue = "TestValue";
YAxTestContext.SetValue(ContextKey, ContextValue);
Received = YAxTestContext.Value(ContextKey);
YAxUnit.ExpectThat(Received, "The value must be set and retrieved").Equal(ContextValue);
EndProcedure

Procedure CurrentContextReturnsStructure() Export
// Check that the CurrentContext function returns a structure or Undefined
Context = YAxTestContext.CurrentContext();
YAxUnit.ExpectThat(Context, "CurrentContext must return a structure or Undefined")
	.NotEqual(Undefined)
	.HasType("Structure");
EndProcedure

#EndRegion
