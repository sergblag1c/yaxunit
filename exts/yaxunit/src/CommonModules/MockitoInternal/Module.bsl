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

Function Enabled() Export
	
	ContextData = YAxContextInternal.ContextData();
	MockitoSettings = Undefined;
	Return ContextData <> Undefined And ContextData.Property(SettingsKey(), MockitoSettings) And MockitoSettings <> Undefined;
	
EndFunction

Procedure SetMode(Mode) Export
	
	MockitoSettings = Settings();
	MockitoSettings.Mode = Mode;
	ClearInternalParameters();
	
EndProcedure

// Settings.
// 
// Returns:
//  see NewSettings
Function Settings() Export
	
	MockitoSettings = YAxContextInternal.ContextValue(SettingsKey());
	
	If MockitoSettings = Undefined Then
		Raise "Something went wrong, Mockito settings are not initialized";
	EndIf;
	
	//@skip-check constructor-function-return-section
	Return MockitoSettings;
	
EndFunction

Procedure ResetParameters() Export
	
	InitializeSettings();
	
EndProcedure

#Region DataStructures

Function OperatingModes() Export
	
	Modes = New Structure();
	Modes.Insert("Learning", "Learning");
	Modes.Insert("Testing", "Testing");
	Modes.Insert("Verification", "Verification");
	
	Return New FixedStructure(Modes);
	
EndFunction

Function ReactionActionTypes() Export
	
	ReactionTypes = New Structure();
	ReactionTypes.Insert("ReturnResult", "ReturnResult");
	ReactionTypes.Insert("ThrowException", "ThrowException");
	ReactionTypes.Insert("Skip", "Skip");
	ReactionTypes.Insert("CallOriginalMethod", "CallOriginalMethod");
	
	Return New FixedStructure(ReactionTypes);
	
EndFunction

#EndRegion

Function CallAnalysis(MockedObject, MethodName, MethodParameters, CancelExecution) Export
	
	CancelExecution = False;
	
	If Not Enabled() Then
		Return Undefined;
	EndIf;
	
	MockitoSettings = Settings();
	
	If Not ValueIsFilled(MockitoSettings.Interception) Or MockitoSettings.InterceptedObjectTypes[TypeOf(MockedObject)] = Undefined Then
		Return Undefined;
	EndIf;
	
	InterceptionEntry = InterceptionData(MockedObject, MockitoSettings);
	
	If InterceptionEntry = Undefined Then
		Return Undefined;
	EndIf;
	
	Modes = OperatingModes();
	
	CallStructure = MethodCallStructure(MockedObject, MethodName, MethodParameters);
	
	If MockitoSettings.Mode = Modes.Learning Or MockitoSettings.Mode = Modes.Verification Then
		
		CancelExecution = True;
		Return CallStructure;
		
	ElsIf MockitoSettings.Mode = Modes.Testing Then
		
		RegisterMethodCall(MockitoSettings, InterceptionEntry, CallStructure);
		Return InterceptMethodCall(InterceptionEntry, CallStructure, CancelExecution);
		
	EndIf;
	
	Return Undefined;
	
EndFunction

// Method call structure.
// 
// Parameters:
//  MockedObject    - Arbitrary - Object the method belongs to
//                  - Structure - see MethodCallStructure
//  MethodName - String - Name of the called method
//  MethodParameters - Array of Arbitrary - Set of parameters the method was called with
// 
// Returns:
//  Structure - Method call information:
//   * Object - Arbitrary - Object the method belongs to
//   * MethodName - String - Name of the called method
//   * Parameters - Array of Arbitrary - Set of parameters the method was called with
//   * Context - String - Method call context
Function MethodCallStructure(MockedObject, MethodName, MethodParameters) Export
	
	If IsMethodCallStructure(MockedObject) Then
		Return MockedObject;
	EndIf;
	
	CallStructure = New Structure("Object, MethodName, Parameters", MockedObject, MethodName, MethodParameters);
	CallStructure.Insert("Context");
	
	//@skip-check constructor-function-return-section
	Return CallStructure;
	
EndFunction

Function IsMethodCallStructure(MockedObject) Export
	
	Return TypeOf(MockedObject) = Type("Structure");
	
EndFunction

#Region Predicates

Function ParameterConditionTypes() Export
	
	Types = New Structure;
	Types.Insert("Any", "Any");
	Types.Insert("Value", "Value");
	Types.Insert("Type", "Type");
	Types.Insert("TypeDescription", "TypeDescription");
	Types.Insert("Predicate", "Predicate");
	
	Return New FixedStructure(Types);
	
EndFunction

// Parameter mask description.
// 
// Parameters:
//  ConditionType - String - see MockitoInternal.ParameterConditionTypes
//  Priority - Number - Mask priority
// 
// Returns:
//  Structure - Parameter mask description:
// * Mode - String - Condition type
// * Priority - Number - Mask priority, used when the value matches several masks; the higher the priority, the better
Function ParameterMaskDescription(ConditionType, Priority) Export
	
	ParameterMask = New Structure;
	YAxCommon.SetStructureType(ParameterMask, "ParameterMask");
	
	ParameterMask.Insert("Mode", ConditionType);
	ParameterMask.Insert("Priority", Priority);
	
	Return ParameterMask;
	
EndFunction

Function IsParameterMask(Parameter) Export
	
	Return TypeOf(Parameter) = Type("Structure") And YAxCommon.StructureType(Parameter) = "ParameterMask";
	
EndFunction

Function CheckParameter(Parameter, Condition) Export
	
	ConditionTypes = ParameterConditionTypes();
	Matches = False;
	
	If Condition.Mode = ConditionTypes.Any Then
		
		Matches = True;
		
	ElsIf Condition.Mode = ConditionTypes.Value Then
		
		Matches = YAxComparisonInternalClientServer.ValuesEqual(Condition.Value, Parameter);
		
	ElsIf Condition.Mode = ConditionTypes.Type Then
		
		Matches = Condition.Type = TypeOf(Parameter);
		
	ElsIf Condition.Mode = ConditionTypes.TypeDescription Then
		
		Matches = Condition.Type.ContainsType(TypeOf(Parameter));
		
	ElsIf Condition.Mode = ConditionTypes.Predicate Then
		
		Result = YAxPredicatesInternalClientServer.CheckPredicates(Parameter, Condition.Predicate);
		Matches = Result.Success;
		
	EndIf;
	
	Return Matches;
	
EndFunction

Function ConditionsFromParameters(Parameters) Export
	
	If Parameters = Undefined Then
		Return Undefined;
	EndIf;
	
	Conditions = New Array;
	
	ConditionTypes = ParameterConditionTypes();
	
	For Each Parameter In Parameters Do
		
		If IsParameterMask(Parameter) Then
			
			Conditions.Add(Parameter);
			
		ElsIf YAxPredicatesInternalClientServer.IsPredicate(Parameter) Then
			
			Mask = ParameterMaskDescription(ConditionTypes.Predicate, 90);
			Mask.Insert("Predicate", YAxPredicatesInternalClientServer.PredicateSet(Parameter));
			Conditions.Add(Mask);
			
		Else
			
			Mask = ParameterMaskDescription(ConditionTypes.Value, 100);
			Mask.Insert("Value", Parameter);
			Conditions.Add(Mask);
			
		EndIf;
		
	EndDo;
	
	Return Conditions;
	
EndFunction

#EndRegion

#Region Interception

Function InterceptionParameters() Export
	
	Return Settings().Interception;
	
EndFunction

Function ObjectInterceptionSettings(MockedObject) Export
	
	InterceptionMap = InterceptionParameters();
	Return InterceptionMap[MockedObject];
	
EndFunction

// Interception data.
// 
// Parameters:
//  MockedObject - Arbitrary
//  MockitoSettings - see NewSettings
// 
// Returns:
//  Arbitrary - see ObjectInterceptionParametersDescription, or Undefined
Function InterceptionData(MockedObject, MockitoSettings = Undefined) Export
	
	If MockitoSettings = Undefined Then
		InterceptionMap = InterceptionParameters();
	Else
		InterceptionMap = MockitoSettings.Interception;
	EndIf;
	
	If Not ValueIsFilled(InterceptionMap) Then
		Return Undefined;
	EndIf;
	
	If TypeOf(MockedObject) = Type("Structure") Then
		ObjectKey = MockedObject.Object;
	Else
		ObjectKey = MockedObject;
	EndIf;
	
	InterceptionEntry = InterceptionMap[ObjectKey];
	ValueType = TypeOf(ObjectKey);
	
	If InterceptionEntry = Undefined Then
		
		If YAxDataTypesInternal.IsDataProcessorOrReportObjectType(ValueType) Or YAxDataTypesInternal.IsRecordSetType(ValueType) Then
			
			Manager = YAxCommon.Manager(ValueType);
			InterceptionEntry = InterceptionMap[Manager];
			
		ElsIf YAxDataTypesInternal.IsObjectType(ValueType) Then
			
			InterceptionEntry = InterceptionMap[ObjectKey.Ref];
			
			If InterceptionEntry = Undefined Then
				
				Manager = YAxCommon.Manager(ValueType);
				InterceptionEntry = InterceptionMap[Manager];
				
			EndIf;
			
		EndIf;
		
	EndIf;
	
	//@skip-check constructor-function-return-section
	Return InterceptionEntry;
	
EndFunction

Procedure AddObjectCallInterceptionSetting(Val MockedObject, ResetOldSettings = True) Export
	
	MockitoSettings = Settings();
	
	If ResetOldSettings Or MockitoSettings.Interception[MockedObject] = Undefined Then
		MockitoSettings.Interception.Insert(MockedObject, ObjectInterceptionParametersDescription(MockedObject));
	EndIf;
	
	ObjectType = TypeOf(MockedObject);
	
	MockitoSettings.InterceptedObjectTypes.Insert(ObjectType, True);
	
	If YAxDataTypesInternal.IsRefType(ObjectType) Then
		ObjectType = YAxDataTypesInternal.RefObjectType(ObjectType);
		MockitoSettings.InterceptedObjectTypes.Insert(ObjectType, True);
	ElsIf YAxDataTypesInternal.IsManagerType(ObjectType) Then
#If Server Or ThickClientOrdinaryApplication Or ThickClientManagedApplication Then
		Description = YAxMetadata.MetadataObjectDescription(ObjectType);
		
		If Description <> Undefined Then
			
			If Description.TypeDescription.IsRef Or Description.TypeDescription.DataProcessorReport Then
				ObjectType = YAxDataTypesInternal.NewObjectType(Description);
			ElsIf Description.TypeDescription.Register Then
				ObjectType = YAxDataTypesInternal.NewRecordSetType(Description);
			EndIf;
			
			MockitoSettings.InterceptedObjectTypes.Insert(ObjectType, True);
			
		EndIf;
#EndIf
	EndIf;
	
EndProcedure

// Object interception parameters description.
// 
// Parameters:
//  MockedObject - Arbitrary - Object
// 
// Returns:
//  Structure - Object interception parameters description:
// * Object - Arbitrary
// * Methods - Structure
Function ObjectInterceptionParametersDescription(MockedObject) Export
	
	Return New Structure("Object, Methods", MockedObject, New Structure);
	
EndFunction

#EndRegion

#Region Statistics

Function CallStatistics(Val MockedObject, MethodName) Export
	
	Calls = Settings().Statistics.Calls;
	
	MethodCallStatistics = New Array();
	Statistics = Calls[MockedObject];
	ObjectType = TypeOf(MockedObject);
	
	If Statistics <> Undefined And Statistics.Property(MethodName) Then
		MethodCallStatistics = Statistics[MethodName];
	ElsIf Statistics = Undefined And YAxDataTypesInternal.IsRefType(ObjectType) Then
		MethodCallStatistics = CallStatisticsByRef(Calls, MockedObject, MethodName);
	ElsIf YAxDataTypesInternal.IsManagerType(ObjectType) Then
#If Server Or ThickClientOrdinaryApplication Or ThickClientManagedApplication Then
		MethodCallStatistics = CallStatisticsByManager(Calls, MockedObject, MethodName);
#EndIf
	EndIf;
	
	Return MethodCallStatistics;
	
EndFunction

Procedure ClearStatistics() Export
	
	MockitoSettings = Settings();
	MockitoSettings.Statistics.Calls.Clear();
	
EndProcedure

#EndRegion

#Region EventHandlers

Procedure BeforeEachTest(EventDescription) Export
	
	InitializeSettings();
	
EndProcedure

Procedure AfterEachTest(EventDescription) Export
	
	ClearSettings();
	
EndProcedure

#EndRegion

#EndRegion

#Region Private

#Region CallHandling

Function InterceptMethodCall(ObjectInterceptionData, CallStructure, CancelExecution)
	
	If Not ObjectInterceptionData.Methods.Property(CallStructure.MethodName) Then
		Return Undefined;
	EndIf;
	
	MethodInterceptionParameters = ObjectInterceptionData.Methods[CallStructure.MethodName];
	
	Reaction = FindReaction(MethodInterceptionParameters, CallStructure);
	
	If Reaction = Undefined Or Reaction.Action = Undefined Then
		Return Undefined;
	EndIf;
	
	CancelExecution = True;
	
	ActionTypes = ReactionActionTypes();
	
	If Reaction.Action.ActionType = ActionTypes.ReturnResult Then
		
		Reaction.Action.Processed = True;
		Return Reaction.Action.Result;
		
	ElsIf Reaction.Action.ActionType = ActionTypes.ThrowException Then
		
		Reaction.Action.Processed = True;
		Raise Reaction.Action.Error;
		
	ElsIf Reaction.Action.ActionType = ActionTypes.Skip Then
		
		Reaction.Action.Processed = True;
		Return Undefined;
		
	ElsIf Reaction.Action.ActionType = ActionTypes.CallOriginalMethod Then
		
		Reaction.Action.Processed = True;
		CancelExecution = False;
		
	Else
		
		Raise "Unknown reaction action type";
		
	EndIf;
	
	Return Undefined;
EndFunction

#EndRegion

Function FindReaction(MethodInterceptionParameters, CallStructure)
	
	CallParameters = CallStructure.Parameters;
	
	ReactionPriorities = New Array();
	BestPriority = 0;
	
	For Each Reaction In MethodInterceptionParameters.Reactions Do
		
		ReactionPriority = CheckReaction(Reaction, CallParameters);
		
		If ReactionPriority < 0 Then
			Continue;
		EndIf;
		
		ReactionPriorities.Add(New Structure("Priority, Reaction", ReactionPriority, Reaction));
		
		If BestPriority < ReactionPriority Then
			BestPriority = ReactionPriority;
		EndIf;
		
	EndDo;
	
	If BestPriority <= 0 Then
		Return Undefined;
	EndIf;
	
	Reaction = Undefined;
	
	For Each ReactionPriority In ReactionPriorities Do
		
		If ReactionPriority.Priority = BestPriority Then
			Reaction = ReactionPriority.Reaction;
		Else
			Continue;
		EndIf;
		
		If Reaction.Action <> Undefined And Not Reaction.Action.Processed Then
			Break;
		EndIf;
		
	EndDo;
	
	Return Reaction;
	
EndFunction

Function CheckReaction(Reaction, MethodParameters)
	
	Priority = 1;
	
	If Reaction.ReactionCondition = Undefined Then
		Return Priority;
	EndIf;
	
	For Index = 0 To Reaction.ReactionCondition.UBound() Do
		
		If Not CheckParameter(MethodParameters[Index], Reaction.ReactionCondition[Index]) Then
			
			Return -1;
			
		EndIf;
		
		Priority = Priority + Reaction.ReactionCondition[Index].Priority;
		
	EndDo;
		
	Return Priority;
	
EndFunction

#Region Settings

Procedure InitializeSettings()
	
	YAxContextInternal.SetContextValue(SettingsKey(), NewSettings(), True);
	
EndProcedure

// New settings.
// 
// Returns:
//  Structure - Settings:
//  * Method - String
//  * Reaction - String
//  * Interception - Map of Arbitrary
//  * InterceptedObjectTypes - Map of Type
//  * Mode - String - see OperatingModes
//  * Statistics - Structure - Call statistics:
//  	* Calls - Map of Structure
//  * LearningParameters - Structure
//  * VerificationParameters - Structure
Function NewSettings()
	
	MockitoSettings = New Structure;
	MockitoSettings.Insert("Method");
	MockitoSettings.Insert("Reaction");
	MockitoSettings.Insert("Interception", New Map);
	MockitoSettings.Insert("InterceptedObjectTypes", New Map);
	MockitoSettings.Insert("Mode", "NotSet");
	MockitoSettings.Insert("Statistics", New Structure("Calls", New Map));
	
	MockitoSettings.Insert("LearningParameters", Undefined);
	MockitoSettings.Insert("VerificationParameters", Undefined);
	
	//@skip-check constructor-function-return-section
	Return MockitoSettings;
	
EndFunction

Procedure ClearSettings()
	
	YAxContextInternal.SetContextValue(SettingsKey(), Undefined);
	
EndProcedure

Function SettingsKey()
	
	Return "Mockito";
	
EndFunction

Procedure ClearInternalParameters()
	
	MockitoSettings = Settings();
	
	MockitoSettings.LearningParameters = Undefined;
	MockitoSettings.VerificationParameters = Undefined;
	
EndProcedure

#EndRegion

#Region Statistics

// Register a method call.
// 
// Parameters:
//  MockitoSettings - see InitializeSettings
//  InterceptionEntry - see InterceptionData
//  CallStructure - see MethodCallStructure
Procedure RegisterMethodCall(MockitoSettings, InterceptionEntry, CallStructure)
	
	MockedObject = CallStructure.Object;
	MethodName = CallStructure.MethodName;
	Statistics = MockitoSettings.Statistics.Calls[MockedObject];
	
	If Statistics = Undefined Then
		
		Statistics = New Structure;
		MockitoSettings.Statistics.Calls.Insert(MockedObject, Statistics);
		
	EndIf;
	
	If Not Statistics.Property(MethodName) Then
		
		Statistics.Insert(MethodName, New Array);
		
	EndIf;
	
	Statistics[MethodName].Add(CallStructure);
	
EndProcedure

Function CallStatisticsByRef(Calls, Ref, MethodName)
	
	MethodCallStatistics = New Array();
	ObjectType = YAxDataTypesInternal.RefObjectType(TypeOf(Ref));
	
	For Each Element In Calls Do
		MatchingElement = TypeOf(Element.Key) = ObjectType
							And Element.Key.Ref = Ref
							And Element.Value.Property(MethodName);
		If MatchingElement Then
			YAxCollections.AppendArray(MethodCallStatistics, Element.Value[MethodName]);
		EndIf;
	EndDo;
	
	Return MethodCallStatistics;
	
EndFunction

#If Server Or ThickClientOrdinaryApplication Or ThickClientManagedApplication Then
Function CallStatisticsByManager(Calls, Manager, MethodName)
	
	MethodCallStatistics = New Array();
	Description = YAxMetadata.MetadataObjectDescription(Manager);
	
	If Description = Undefined Then
		Return MethodCallStatistics;
	EndIf;
	
	If Description.TypeDescription.IsRef Or Description.TypeDescription.DataProcessorReport Then
		ObjectType = YAxDataTypesInternal.NewObjectType(Description);
	ElsIf Description.TypeDescription.Register Then
		ObjectType = YAxDataTypesInternal.NewRecordSetType(Description);
	EndIf;
	
	For Each Element In Calls Do
		MatchingElement = TypeOf(Element.Key) = ObjectType
							And Element.Value.Property(MethodName);
		If MatchingElement Then
			YAxCollections.AppendArray(MethodCallStatistics, Element.Value[MethodName]);
		EndIf;
	EndDo;
	
	Return MethodCallStatistics;
	
EndFunction
#EndIf

#EndRegion

#EndRegion
