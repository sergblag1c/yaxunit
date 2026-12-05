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

///////////////////////////////////////////////////////////////////
// Contains methods for training (setting up) Mockito.
// You can configure which methods are substituted and how, and which are merely observed
///////////////////////////////////////////////////////////////////

#Region Public

// Starts Mockito training to register method call substitution rules.
// 
// Parameters:
//  MockedObject - Arbitrary - Trained object whose methods we want to work with.
//  ResetOldSettings - Boolean - Whether to delete old settings for the object.
//        + `True` - all previous mocking settings of the object will be forgotten.
//        + `False` - the object will be additionally trained.
// 
// Returns:
//  CommonModule.MockitoLearning - see MockitoLearning
Function Train(MockedObject, ResetOldSettings = True) Export
	
	SetTrainingParameters(MockedObject);
	MockitoInternal.AddObjectCallInterceptionSetting(MockedObject, ResetOldSettings);
	
	Return MockitoLearning;
	
EndFunction

// Enables observation of method calls; if needed, a filter by call parameters can be set.
// 
// Parameters:
//  MethodName - String - Name of the method of the trained object, see Train.
//             - Arbitrary - Call of the method of the trained object.
//  CallParameters - Array of Arbitrary - Parameters of the method call of the trained object.
// Call options:
//  Mockito.Train(Arbitrary).When(String, Array); // Call by specifying the method name and parameters
//  Mockito.Train(Arbitrary).When(Arbitrary); // Call by explicitly executing the observed method
// 
// Returns:
//  CommonModule.MockitoLearning - see MockitoLearning
// Examples:
//  Mockito.Train(CommonUse).Observe("IsValidVariableName", Mockito.ParameterArray(""));
//  Mockito.Train(CommonUse).Observe(CommonUse.IsValidVariableName(""));
Function Observe(MethodName, CallParameters = Undefined) Export
	
	RegisterExpressionInterception(MethodName, CallParameters);
	
	Return MockitoLearning;
	
EndFunction

// Sets the condition for "substituting" the method behavior.
// 
// Parameters:
//  MethodName - String - Name of the method of the trained object.
//             - Arbitrary - Call of the method of the trained object.
//  CallParameters - Array of Arbitrary - Parameters of the method call of the trained object.
// Call options:
//  Mockito.Train(Arbitrary).When(String, Array); // Call by specifying the method name and parameters
//  Mockito.Train(Arbitrary).When(Arbitrary); // Call by explicitly executing the observed method
// 
// Returns:
//  CommonModule.MockitoLearning - see MockitoLearning.
// Examples:
//  Mockito.Train(CommonUse).When("IsValidVariableName", Mockito.ParameterArray(""));
//  Mockito.Train(CommonUse).When(CommonUse.IsValidVariableName(""));
Function When(MethodName, CallParameters = Undefined) Export
	
	Return Observe(MethodName, CallParameters);
	
EndFunction

// Indicates that, when the conditions are met (see When), the method must return the specified result.
// 
// The method itself is not executed.
// 
// Parameters:
//  Result - Arbitrary - Result the method must return.
// 
// Returns:
//  CommonModule.MockitoLearning - see MockitoLearning
Function ThenReturn(Result) Export
	
	RegisterReaction(New Structure("ActionType, Result", MockitoInternal.ReactionActionTypes().ReturnResult, Result));
	
	Return MockitoLearning;
	
EndFunction

//  Indicates that, when the conditions are met (see When), the method must raise an exception.
//  
//  The method itself is not executed.
// 
// Parameters:
//  ExceptionText - String
// 
// Returns:
//  CommonModule.MockitoLearning - see MockitoLearning
Function ThenThrow(ExceptionText) Export
	
	RegisterReaction(New Structure("ActionType, Error", MockitoInternal.ReactionActionTypes().ThrowException, ExceptionText));
	
	Return MockitoLearning;
	
EndFunction

// Indicates that, when the conditions are met (see When), the method must not be executed and its call is skipped.
// 
// If it is a function, `Undefined` is returned.
// 
// Returns:
//  CommonModule.MockitoLearning - see MockitoLearning
Function Skip() Export
	
	RegisterReaction(New Structure("ActionType", MockitoInternal.ReactionActionTypes().Skip));
	
	Return MockitoLearning;
	
EndFunction

// Indicates that, when the conditions are met (see When), the method must be executed.
// Used when exceptions must be set for another rule on this method.
// 
// Example:
//  Mockito.Train(Documents.CashReceipt)
//  // By default the method throws an exception
//  .When("GenerateEntries").ThenThrow("Failed")
//  // When called for a specific document, no exception is thrown and the configuration method is executed
//  .When("GenerateEntries", Mockito.ParameterArray(Ref)).CallOriginalMethod()
// 
// Returns:
//  CommonModule.MockitoLearning - see MockitoLearning
Function CallOriginalMethod() Export
	
	RegisterReaction(New Structure("ActionType", MockitoInternal.ReactionActionTypes().CallOriginalMethod));
	
	Return MockitoLearning;
	
EndFunction

//  Switches Mockito to the test run mode.
//  
//  Calling this method is mandatory before running a test method. 
Procedure Run() Export
	
	Mockito.Run();
	
EndProcedure

#EndRegion

#Region Private

Procedure RegisterExpressionInterception(MethodName, CallParameters)
	
	MethodCallStructurePassed = MockitoInternal.IsMethodCallStructure(MethodName);
	
	If MethodCallStructurePassed Then
		MockedObject = MethodName.Object;
	Else
		MockedObject = TrainedObject();
	EndIf;
	
	InterceptionData = MockitoInternal.ObjectInterceptionSettings(MockedObject);
	
	If InterceptionData = Undefined Then
		MessageText = StrTemplate("Interception settings not found for %1. The Mockito.Train(Object) method must be called first", MockedObject);
		Raise MessageText;
	EndIf;
	
	If MethodCallStructurePassed Then
		MethodCallStructure = MethodName;
	Else
		MethodCallStructure = MockitoInternal.MethodCallStructure(MockedObject, MethodName, CallParameters);
	EndIf;
	
	Methods = InterceptionData.Methods;
	
	If Not Methods.Property(MethodCallStructure.MethodName) Then
		Methods.Insert(MethodCallStructure.MethodName, MethodInterceptionParametersDescription());
	EndIf;
	
	Reaction = NewConditionalReactionDescription(MethodCallStructure);
	
	MethodReactions = Methods[MethodCallStructure.MethodName].Reactions;
	MethodReactions.Add(Reaction);
	
	TrainingSettings = TrainingParameters();
	TrainingSettings.CurrentExpressionReaction = Reaction;
	TrainingSettings.Reactions = MethodReactions;
	
EndProcedure

Function MethodInterceptionParametersDescription()
	
	Return New Structure("Reactions", New Array);
	
EndFunction

#Region Reactions

Function ConditionalReactionDescription()
	
	Return New Structure("ReactionCondition, Action");
	
EndFunction

Function NewConditionalReactionDescription(MethodCallStructure)
	
	Conditions = MockitoInternal.ConditionsFromParameters(MethodCallStructure.Parameters);
	ReactionDescription = ConditionalReactionDescription();
	ReactionDescription.ReactionCondition = Conditions;
	Return ReactionDescription;
	
EndFunction

#EndRegion

#Region Parameters

Function TrainedObject()
	
	Return TrainingParameters().TrainableObject;
	
EndFunction

Function TrainingParameters()
	
	Return MockitoInternal.Settings().LearningParameters;
	
EndFunction

Procedure SetTrainingParameters(MockedObject)
	
	TrainingSettings = New Structure("TrainableObject, CurrentExpressionReaction, Reactions", MockedObject, Undefined);
	MockitoInternal.Settings().LearningParameters = TrainingSettings;
	
EndProcedure

Procedure RegisterReaction(Action)
	
	Parameters = TrainingParameters();
	
	Action.Insert("Processed", False);
	
	If Parameters.CurrentExpressionReaction.Action = Undefined Then
		Parameters.CurrentExpressionReaction.Action = Action;
	Else
		NewReaction = ConditionalReactionDescription();
		FillPropertyValues(NewReaction, Parameters.CurrentExpressionReaction);
		NewReaction.Action = Action;
		Parameters.CurrentExpressionReaction = NewReaction;
		Parameters.Reactions.Add(NewReaction);
	EndIf;
	
EndProcedure

#EndRegion

#EndRegion
