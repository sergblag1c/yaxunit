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

Function IsSuitableExtension(ExtensionName) Export
	
	Context = YAxContextInternal.ReaderContext();
	
	NormalizedExtensionName = Lower(ExtensionName);
	
	Return Not Context.Filter.HasExtensionFilter Or Context.Filter.Extensions[NormalizedExtensionName] <> Undefined;
	
EndFunction

Function IsSuitableModule(ModuleMetadata) Export
	
	Context = YAxContextInternal.ReaderContext();
	
	Success = ValueIsFilled(ModuleMetadata.Extension)
		And (Not Context.Filter.HasModuleFilter Or Context.Filter.Modules.Property(ModuleMetadata.Name))
		And IsSuitableExtension(ModuleMetadata.Extension);
	
	If Success Then
		Cancel = False;
		YAxEventsInternal.TestFiltering_ModuleCheck(ModuleMetadata, Cancel);
		If Cancel Then
			Success = False;
		EndIf;
	EndIf;
	
	Return Success;
	
EndFunction

// Filter test suites.
//
// Parameters:
//  TestModuleDescription - see YAxFactoryInternal.TestModuleDescription
Procedure FilterTestSuites(TestModuleDescription) Export
	
	Filter = YAxContextInternal.ReaderContext().Filter;
	
	If Not Filter.HasTestFilter And Not Filter.HasContextFilter And Not Filter.HasTagFilter Then
		Return;
	EndIf;
	
	TestSuites = TestModuleDescription.TestSets;
	ModuleMetadata = TestModuleDescription.Metadata;
	
	Result = New Array();
	
	FilteringState = New Structure;
	AvailableTestMethods(Filter, ModuleMetadata, FilteringState);
	
	For Each Suite In TestSuites Do
		
		If Not IsSuitableSuite(Suite, Filter) Then
			Continue;
		EndIf;
		
		FilteredSuite = YAxCollections.CopyStructure(Suite, False);
		FilteredSuite.Tests = New Array;
		
		ProcessSuiteTags(TestModuleDescription, Suite, Filter, FilteringState);
		
		For Each Test In Suite.Tests Do
			
			TestMatchesFilter = FilterTests(Test, Filter, FilteringState)
				And FilterByContext(Test, Filter)
				And FilterByTags(Test, Filter, FilteringState);
			
			If TestMatchesFilter Then
				
				FilteredTest = YAxCollections.CopyStructure(Test, False);
				FilteredSuite.Tests.Add(FilteredTest);
				
			EndIf;
			
		EndDo;
		
		If FilteredSuite.Tests.Count() Then
			Result.Add(FilteredSuite);
		EndIf;
		
	EndDo;
	
	TestModuleDescription.TestSets = Result;
	
EndProcedure

// Test method search filter constructor
//
// Returns:
//  Structure - Filter:
// * Extensions - Map of String - Extension names
// * Modules - Structure - Module names
// * Sets - Map of String - Test suite names
// * Tags - Map of String
// * Contexts - Array of String - Test method call contexts
// * Tests - Array of see TestNameDescription - List of paths to test methods
Function Filter() Export
	
	Filter = New Structure("Extensions, Modules, Sets");
	Filter.Insert("Tags");
	Filter.Insert("Contexts");
	Filter.Insert("Tests");
	
	Filter.Extensions = New Map();
	Filter.Modules = New Structure();
	Filter.Tags = New Map();
	Filter.Contexts = New Array();
	Filter.Sets = New Map();
	Filter.Tests = New Array();
	
	//@skip-check constructor-function-return-section
	Return Filter;
	
EndFunction

Procedure SetContext(TestRunParameters) Export
	
	Extensions = YAxCollections.StructureValue(TestRunParameters.filter, "extensions", New Array);
	Modules = YAxCollections.StructureValue(TestRunParameters.filter, "modules", New Array);
	Contexts = YAxCollections.StructureValue(TestRunParameters.filter, "contexts");
	Tests = YAxCollections.StructureValue(TestRunParameters.filter, "tests", New Array);
	
	Tags = YAxCollections.StructureValue(TestRunParameters.filter, "tags", New Array);
	Suites = YAxCollections.StructureValue(TestRunParameters.filter, "suites", New Array);
	
	Filter = Filter();
	
	Filter.Extensions = ArrayToMap(Extensions);
	Filter.Modules = YAxCollections.ArrayToStructure(Modules);
	
	If Contexts = Undefined Then
		Filter.Contexts = YAxFactoryInternal.ApplicationContexts();
	Else
		Filter.Contexts = Contexts;
	EndIf;
	
	If ValueIsFilled(Tags) Then
		Filter.Tags = ArrayToMap(Tags);
	EndIf;
	
	If ValueIsFilled(Suites) Then
		Filter.Sets = ArrayToMap(Suites);
	EndIf;
	
	TestModules = New Structure();
	
	If ValueIsFilled(Tests) Then
		For Each FullTestName In Tests Do
			Description = TestNameDescription(FullTestName);
			Filter.Tests.Add(Description);
			TestModules.Insert(Description.ModuleName, True);
		EndDo;
	EndIf;
	
	If TestModules.Count() And Filter.Modules.Count() = 0 Then
		
		Filter.Modules = TestModules;
		
	ElsIf TestModules.Count() Then
		
		Modules = New Structure();
		
		For Each Item In Filter.Modules Do
			If TestModules.Property(Item.Key) Then
				Modules.Insert(Item.Key, True);
			EndIf;
		EndDo;
		
		Filter.Modules = Modules;
		
	EndIf;
	
	Filter.Insert("HasExtensionFilter", Filter.Extensions.Count() > 0);
	Filter.Insert("HasModuleFilter", TestModules.Count() Or Filter.Modules.Count());
	Filter.Insert("HasSetFilter", ValueIsFilled(Filter.Sets));
	Filter.Insert("HasTestFilter", Filter.Tests.Count() > 0);
	Filter.Insert("HasContextFilter", ValueIsFilled(Filter.Contexts));
	Filter.Insert("HasTagFilter", ValueIsFilled(Filter.Tags));
	
	YAxContextInternal.SetReaderContext(New Structure("Filter", Filter));
	
EndProcedure

#EndRegion

#Region Private

Function TestNameDescription(Path)
	
	Parts = StrSplit(Path, ".");
	
	If Parts.Count() <= 1 Or Parts.Count() > 3 Then
		Raise StrTemplate("Incorrect test path format `%1`, expected `ModuleName.MethodName{.Context}`", Path);
	EndIf;
	
	Description = New Structure("ModuleName, MethodName, Context");
	
	For Idx = 0 To Parts.UBound() Do
		Parts[Idx] = TrimAll(Parts[Idx]);
	EndDo;
	
	Description.ModuleName = Parts[0];
	Description.MethodName = Parts[1];
	If Parts.Count() > 2 Then
		Description.Context = Parts[2];
	EndIf;
	
	Return Description;
	
EndFunction

Procedure AvailableTestMethods(Filter, ModuleDescription, FilteringState)
	
	If Not Filter.HasTestFilter Then
		Return;
	EndIf;
	
	AvailableMethods = New Map();
	
	For Each TestNameInfo In Filter.Tests Do
		
		If StrCompare(TestNameInfo.ModuleName, ModuleDescription.Name) = 0 Then
			TestNameInfo.MethodName = Upper(TestNameInfo.MethodName);
			
			StoredNameDescription = AvailableMethods[TestNameInfo.MethodName];
			
			If StoredNameDescription = Undefined And TestNameInfo.Context = Undefined Then
				AvailableMethods.Insert(Upper(TestNameInfo.MethodName), TestNameInfo);
			ElsIf StoredNameDescription = Undefined Then
				TestNameInfo.Context = YAxCollections.ValueToArray(TestNameInfo.Context);
				AvailableMethods.Insert(Upper(TestNameInfo.MethodName), TestNameInfo);
			ElsIf TestNameInfo.Context = Undefined Then
				StoredNameDescription.Context = Undefined; // No test context filtering, take the contexts from the test itself
			ElsIf StoredNameDescription.Context <> Undefined Then
				StoredNameDescription.Context.Add(TestNameInfo.Context);
			Else
				// If there was a test name without a context, it will be called in all contexts
				Continue;
			EndIf;
		EndIf;
		
	EndDo;
	
	FilteringState.Insert("AvailableTestMethods", AvailableMethods);
	
EndProcedure

Procedure ProcessSuiteTags(ModuleDescription, Suite, Filter, FilteringState)
	
	If Not Filter.HasTagFilter Then
		Return;
	EndIf;
	
	TagsMatch = MatchesTagsFilter(Filter, ModuleDescription.Tags) Or MatchesTagsFilter(Filter, Suite.Tags);
	FilteringState.Insert("MatchesTagFilter", TagsMatch);
	
EndProcedure

Function MatchesTagsFilter(Filter, Tags)
	
	For Each Tag In Tags Do
		
		If Filter.Tags[Lower(Tag)] <> Undefined Then
			Return True;
		EndIf;
		
	EndDo;
	
	Return False;
	
EndFunction

Function IsSuitableSuite(Suite, Filter)
	
	Return Not Filter.HasSetFilter Or Filter.Sets[Lower(Suite.Name)] <> Undefined;
	
EndFunction

Function FilterTests(Test, Filter, FilteringState)
	
	If Not Filter.HasTestFilter Then
		Return True;
	EndIf;
	
	TestFilter = FilteringState.AvailableTestMethods[Upper(Test.Name)];
	
	If TestFilter = Undefined Then
		Return False;
	EndIf;
	
	If ValueIsFilled(TestFilter.Context) Then
		Test.CallContexts = YAxCollections.ArrayIntersection(Test.CallContexts, TestFilter.Context);
	EndIf;
	
	Return ValueIsFilled(Test.CallContexts);
	
EndFunction

Function FilterByContext(Test, Filter)
	
	If Not Filter.HasContextFilter Then
		Return True;
	EndIf;
	
	Test.CallContexts = YAxCollections.ArrayIntersection(Test.CallContexts, Filter.Contexts);
	
	Return ValueIsFilled(Test.CallContexts);
	
EndFunction

Function FilterByTags(Test, Filter, FilteringState)
	
	If Not Filter.HasTagFilter Or FilteringState.MatchesTagFilter Then
		Return True;
	EndIf;
	
	For Each Tag In Test.Tags Do
		
		If Filter.Tags[Lower(Tag)] <> Undefined Then
			Return True;
		EndIf;
		
	EndDo;
	
	Return False;
	
EndFunction

Function ArrayToMap(Values)
	
	Result = New Map();
	
	If Not ValueIsFilled(Values) Then
		Return Result;
	EndIf;
	
	For Each Item In Values Do
		Result.Insert(Lower(Item), True);
	EndDo;
	
	Return Result;
	
EndFunction

#EndRegion
