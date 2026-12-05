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

Procedure AddTestSet(Name, TagsString) Export
	
	If IsBlankString(Name) Then
		Raise "The test set name cannot be empty";
	EndIf;
	
	Context = RegistrationContext();
	
	If Context = Undefined Or Not Context.Property("ModuleDescription") Then
		Raise "The test registration context is not initialized";
	EndIf;
	
	TestSet = YAxFactoryInternal.TestSetDescription(Name, TagsString);
	
	Context.ModuleDescription.TestSets.Add(TestSet);
	Context.CurrentSet = TestSet;
	Context.CurrentItem = TestSet;
	
EndProcedure

Procedure AddTest(TestMethodName, TestPresentation, Tags, Contexts) Export
	
	If IsBlankString(TestMethodName) Then
		Raise "The test method name cannot be empty";
	EndIf;
	
	Context = RegistrationContext();
	SetItem = Context.CurrentSet;
	
	If SetItem = Undefined Or Not SetItem.Property("Tests") Then
		Raise "The test set is not set. Most likely there is a problem in the engine";
	EndIf;
	
	TestItem = TestDescription(TestMethodName, TestPresentation, Tags, Contexts);
	AddTestToSet(Context, TestItem, False);
	
EndProcedure

Procedure AddClientTest(TestMethodName, TestPresentation, TagsString) Export
	
	AddTest(TestMethodName, TestPresentation, TagsString, ClientCallContexts());
	
EndProcedure

Procedure AddServerTest(TestMethodName, TestPresentation, TagsString) Export
	
	CallContexts = YAxFactory.CallContexts();
	
	AddTest(TestMethodName, TestPresentation, TagsString, CallContexts.Server);
	
EndProcedure

Procedure SetExecutionSetting(ParameterName, Value) Export
	
	Context = RegistrationContext();
	
	If Context.CurrentItem = Undefined Then
		Raise "The test registration settings are not initialized";
	EndIf;
	
	Context.CurrentItem.ExecutionSettings.Insert(ParameterName, Value);
	
EndProcedure

Procedure AddDependency(DependencyDescription) Export
	
	Context = RegistrationContext();
	
	If Context.CurrentItem = Undefined Then
		Raise "The test registration settings are not initialized";
	EndIf;
	
	Context.CurrentItem.Dependencies.Add(DependencyDescription);
	
EndProcedure

Procedure WithParameters(Parameters, Val NewContexts) Export
	
	Context = RegistrationContext();
	
	If Context.CurrentItem = Undefined Then
		Raise "The test registration settings are not initialized";
	ElsIf Not IsTestDescription(Context.CurrentItem) Then
		Raise "Parameters can only be set for a test";
	EndIf;
	
	IsFirstCallWithParameters = Context.CurrentItem.Parameters = Undefined;
	SetNewContext = ValueIsFilled(NewContexts);
	
	If IsFirstCallWithParameters Then
		Context.BaseTest = YAxCollections.CopyStructure(Context.CurrentItem);
	EndIf;
	
	If SetNewContext Then
		NormalizedList = NormalizedContexts(NewContexts);
		NewContexts = YAxCollections.ArrayIntersection(Context.BaseTest.CallContexts, NormalizedList);
		
		If Not ValueIsFilled(NewContexts) Then
			Raise StrTemplate("The contexts of the base test %1 and the ones being set %2 do not intersect",
							  YAxCollections.ArrayPresentation(Context.BaseTest.CallContexts),
							  YAxCollections.ArrayPresentation(NormalizedList));
		EndIf;
	EndIf;
	
	If Not IsFirstCallWithParameters Then
		NewSetting = YAxCollections.CopyStructure(Context.BaseTest);
		AddTestToSet(Context, NewSetting, True);
	EndIf;
	
	Context.CurrentItem.Parameters = Parameters;
	
	If SetNewContext Then
		Context.CurrentItem.CallContexts = NewContexts;
	EndIf;
	
EndProcedure

Procedure SetPresentation(Presentation, UseName) Export
	
	Item = CurrentItem();
	If UseName Then
		Item.Presentation = StrTemplate("%1. %2", Item.Name, Presentation);
	Else
		Item.Presentation = Presentation;
	EndIf;
	
EndProcedure

Procedure AddTag(TagName) Export
	
	Item = CurrentItem();
	Item.Tags.Add(TagName);
	
EndProcedure

Function ClientCallContexts() Export
	
	CallContexts = YAxFactory.CallContexts();
	Return YAxCollections.ValueToArray(CallContexts.ManagedApplicationClient, CallContexts.OrdinaryApplicationClient);
	
EndFunction

// Test module scenario description.
//
// Returns:
//  Structure - Test module description
Function ModuleDescription() Export
	
	Return RegistrationContext().ModuleDescription;
	
EndFunction

// Context.
// 
// Returns:
//  Structure - Context:
//  * ModuleDescription - Structure - Test module description
Function RegistrationContext() Export
	
	//@skip-check constructor-function-return-section
	Return YAxContextInternal.ContextValue(ContextName());
	
EndFunction

// Context.
// 
// Returns:
//  Structure - Context:
//  * ModuleDescription - Structure - Test module description
Function CurrentItem() Export
	
	//@skip-check constructor-function-return-section
	Return YAxContextInternal.ContextValue(ContextName()).CurrentItem;
	
EndFunction

Procedure ReportProperty(PropertyKey, PropertyValue) Export
	
	Item = CurrentItem();
	If Not Item.Property("ReportProperties") Then
		Item.Insert("ReportProperties", New Map());
	EndIf;
	
	Item.ReportProperties.Insert(PropertyKey, PropertyValue);
	
EndProcedure

Procedure ReportProperties(PropertiesStructure) Export
	
	Item = CurrentItem();
	If Not Item.Property("ReportProperties") Then
		Item.Insert("ReportProperties", New Map());
	EndIf;
	
	YAxCollections.AppendStructure(Item.ReportProperties, PropertiesStructure);
	
EndProcedure

#Region EventHandlers

Procedure BeforeModuleScenariosReading(ModuleMetadata) Export
	
	InitializeContext(ModuleMetadata);
	
EndProcedure

Procedure AfterModuleScenariosReading(TestModuleDescription) Export
	
	YAxContextInternal.SetContextValue(ContextName(), Undefined);
	
EndProcedure

#EndRegion

#EndRegion

#Region Private

// New test module description.
// 
// Parameters:
//  ModuleMetadata - see YAxFactory.ModuleMetadataDescription
// 
// Returns:
//  see YAxFactoryInternal.TestModuleDescription
Function NewTestModuleDescription(ModuleMetadata)
	
	ModuleDesc = YAxFactoryInternal.TestModuleDescription(ModuleMetadata, New Array);
	
	DefaultSet = YAxFactoryInternal.TestSetDescription(ModuleMetadata.Name);
	ModuleDesc.TestSets.Add(DefaultSet);
	
	Return ModuleDesc;
	
EndFunction

Function DefaultCallContexts()
	
	Return YAxFactoryInternal.ModuleContexts(RegistrationContext().ModuleDescription.Metadata);
	
EndFunction

Function TestDescription(Name, Val Presentation, Tags, Val Contexts)
	
	NormalizedList = NormalizedContexts(Contexts);
	
	Return YAxFactoryInternal.TestDescription(Name, Presentation, NormalizedList, Tags);
	
EndFunction

Function IsTestDescription(Description)
	
	Return TypeOf(Description) = Type("Structure")
		And TypeOf(YAxCollections.StructureValue(Description, "CallContexts")) = Type("Array");
	
EndFunction

Procedure AddTestToSet(Context, TestItem, IsCopy)
	
	If Not IsCopy Then
		Context.BaseTest = Undefined;
	EndIf;
	
	Context.CurrentSet.Tests.Add(TestItem);
	Context.CurrentItem = TestItem;
	TestItem.NumberInSet = Context.CurrentSet.Tests.Count();
	
EndProcedure

Procedure InitializeContext(ModuleMetadata)
	
	ModuleDesc = NewTestModuleDescription(ModuleMetadata);
	DefaultSet = ModuleDesc.TestSets[0];
	
	Context = New Structure();
	
	Context.Insert("ModuleDescription", ModuleDesc);
	Context.Insert("CurrentSet", DefaultSet);
	Context.Insert("CurrentItem", ModuleDesc);
	Context.Insert("BaseTest", Undefined);
	
	YAxContextInternal.SetContextValue(ContextName(), Context);
	
EndProcedure

Function NormalizedContexts(ContextsParameter)
	
	If Not ValueIsFilled(ContextsParameter) Then
		ContextList = DefaultCallContexts();
	ElsIf TypeOf(ContextsParameter) = Type("String") Then
		ContextList = StrSplit(ContextsParameter, ", ", False);
	Else
		ContextList = ContextsParameter;
	EndIf;
	
	Return ContextList;
	
EndFunction

Function ContextName()
	
	Return "TestsRegistrationContext";
	
EndFunction

#EndRegion
