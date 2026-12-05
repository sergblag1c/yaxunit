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

Function DependencyData(DependencyDescription) Export
	
	DependencyKey = DependencyKey(DependencyDescription);
	
	ContextValues = YAxContextInternal.ContextValue(DependenciesDataContextName());
	DependencyData = ContextValues[DependencyKey];
	
	If DependencyData <> Undefined Then
		Return DependencyData;
	EndIf;
	
	ResolutionResult = DependencyResolutionResult(DependencyKey);
	DependencyPresentation = DependencyPresentation(DependencyDescription);
	
	If ResolutionResult = Undefined Or Not ResolutionResult.Success Then
		Raise StrTemplate("Dependency `%1` is not specified or cannot be resolved", DependencyPresentation);
	EndIf;
	
#If Server Then
	If Not ResolutionResult.ServerAvailability Then
		Raise StrTemplate("Dependency `%1` is not available on the server", DependencyPresentation);
	EndIf;
#Else
	If Not ResolutionResult.ClientAvailability Then
		Raise StrTemplate("Dependency `%1` is not available on the client", DependencyPresentation);
	EndIf;
#EndIf
	
	Return DependencyData;
	
EndFunction

Function AddDependencyOnRegistration(DependencyDescription) Export
	
	If YAxContextInternal.CurrentRunStage() <> YAxFactory.RunStages().TestLoading Then
		Return DependencyDescription;
	Else
		YAxTestsInternal.AddDependency(DependencyDescription);
		Return YAxTests;
	EndIf;
	
EndFunction

#EndRegion

#Region Private

Function DependencyKey(DependencyDescription) Export
	
	Identifier = Upper(DependencyDescription.Id);
	
	If ValueIsFilled(DependencyDescription.Parameters) Then
		KeyData = New Structure("Id, Parameters", Identifier, DependencyDescription.Parameters);
		Return YAxCommon.JSONString(KeyData, , True);
	Else
		Return Identifier;
	EndIf;
	
EndFunction

Function DependencyPresentation(DependencyDescription) Export
	
	If ValueIsFilled(DependencyDescription.Parameters) Then
		Return DependencyDescription.Id + YAxCollections.ArrayPresentation(DependencyDescription.Parameters);
	Else
		Return DependencyDescription.Id;
	EndIf;
	
EndFunction

Function UniqueDependency(Dependencies, DependencyDescription) Export
	
	DependencyKey = DependencyKey(DependencyDescription);
	
	UniqueDependency = Dependencies[DependencyKey];
	
	If UniqueDependency <> Undefined Then
		Return UniqueDependency;
	EndIf;
	
	Copy = YAxCollections.CopyStructure(DependencyDescription);
	Copy.Parameters = New FixedArray(DependencyDescription.Parameters);
	Copy.Key = DependencyKey;
	
	UniqueDependency = New FixedStructure(Copy);
	
	Dependencies.Insert(DependencyKey, UniqueDependency);
	
	Return UniqueDependency;
	
EndFunction

Function DependencyResolutionResult(DependencyKey)
	
	ContextData = ResolvedDependenciesContext();
	Return ContextData[DependencyKey];
	
EndFunction

#Region Contexts

// Event handler "InitializeContext". The name is part of the event contract, so it stays Russian
// until the coordinated event rename.
//
// Parameters:
//  ContextData - Structure
Procedure InitializeContext(ContextData) Export
	
	ContextData.Insert(DependenciesDataContextName(), New Map());
	ContextData.Insert(ResolvedDependenciesContextName(), New Map());
	
EndProcedure

Function ResolvedDependenciesContext() Export
	
	Return YAxContextInternal.ContextValue(ResolvedDependenciesContextName());
	
EndFunction

// Returns the context name registered by the initialization handler. The value stays Russian together
// with the other context and structure keys until the final key pass.
//
// Returns:
//  String - context name
Function ResolvedDependenciesContextName() Export
	
	Return "ContextResolvedDependencies";
	
EndFunction

// Returns the context name of the dependency data.
//
// Returns:
//  String - context name
Function DependenciesDataContextName() Export
	
	Return "DependenciesDataContext";
	
EndFunction

#EndRegion

#EndRegion
