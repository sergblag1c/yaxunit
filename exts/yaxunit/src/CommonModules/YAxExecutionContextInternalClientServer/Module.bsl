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

// NOTE ON HANDLER NAMES.
// InitializeContext, BeforeAllTests, BeforeTestSuite, BeforeEachTest, AfterEachTest,
// AfterTestSuite and AfterAllTests are EVENT handlers: they are looked up by name through
// YAxEventsInternal (ModuleMethodExists(Module, EventName)), not called by a qualified reference. Their
// names are a string contract and are renamed together with the event names, not module by module.

Procedure SetExecutionContext(TestModule = Undefined, TestSet = Undefined, Test = Undefined) Export
	
	Levels = YAxFactory.ExecutionLevels();
	ExecutionContext = YAxContextInternal.ExecutionContext();
	
	ExecutionContext.Module = TestModule;
	ExecutionContext.Set = TestSet;
	ExecutionContext.Test = Test;
	
	If Test <> Undefined Then
		ExecutionContext.Level = Levels.Test;
	ElsIf TestSet <> Undefined Then
		ExecutionContext.Level = Levels.TestSet;
	ElsIf TestModule <> Undefined Then
		ExecutionContext.Level = Levels.Module;
	Else
		ExecutionContext.Level = Undefined;
	EndIf;
	
EndProcedure

// Handler of the "InitializeContext" event.
// 
// Parameters:
//  ContextData - Structure
Procedure InitializeContext(ContextData) Export
	
	ContextData.Insert(YAxContextInternal.ExecutionContextName(), YAxFactoryInternal.NewExecutionContext());
	
EndProcedure

Procedure BeforeAllTests(EventDescription) Export
	
	SetExecutionContext(EventDescription.Module);
	YAxContextInternal.SetModuleContext();
	
EndProcedure

Procedure BeforeTestSuite(EventDescription) Export
	
	SetExecutionContext(EventDescription.Module, EventDescription.Set);
	YAxContextInternal.SetTestSuiteContext();
	
EndProcedure

Procedure BeforeEachTest(EventDescription) Export
	
#If Server Or ThickClientOrdinaryApplication Or ThickClientManagedApplication Then
	GetUserMessages(True);
#EndIf
	
	SetExecutionContext(EventDescription.Module, EventDescription.Set, EventDescription.Test);
	YAxContextInternal.SetTestContext();
	
EndProcedure

Procedure AfterEachTest(EventDescription) Export
	
	SetExecutionContext(EventDescription.Module, EventDescription.Set);
	
EndProcedure

Procedure AfterTestSuite(EventDescription) Export
	
	SetExecutionContext(EventDescription.Module);
	
EndProcedure

Procedure AfterAllTests(EventDescription) Export
	
	SetExecutionContext();
	
EndProcedure

#EndRegion
