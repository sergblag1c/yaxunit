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

Function EventHandlers(Val HandlerGroup, Val ServerSide = True, Val ClientSide = True) Export
	
	Modules = New Array();
	
	For Each EventHandlersSubsystem In PluggedModulesSubsystems("EventHandlers") Do
		
		YAxCollections.AppendArray(Modules, YAxMetadataInternalServerCall.SubsystemModules(EventHandlersSubsystem, ServerSide, ClientSide));
		
		HandlerGroupSubsystem = EventHandlersSubsystem.Subsystems.Find(HandlerGroup);
		
		If HandlerGroupSubsystem <> Undefined Then
			YAxCollections.AppendArray(Modules, YAxMetadataInternalServerCall.SubsystemModules(HandlerGroupSubsystem, ServerSide, ClientSide));
		EndIf;
		
	EndDo;
	
	// The subsystem composition was the original idea, but it does not allow a strict element order.
	PrioritizeEventHandlers(HandlerGroup, Modules);
	
	Return Modules;
	
EndFunction

Function SubsystemPluggedModules(Val SubsystemName, Val ServerSide = True, Val ClientSide = True) Export
	
	Modules = New Array();
	
	For Each Subsystem In PluggedModulesSubsystems(SubsystemName) Do
		
		YAxCollections.AppendArray(Modules, YAxMetadataInternalServerCall.SubsystemModules(Subsystem, ServerSide, ClientSide));
		
	EndDo;
	
	Return Modules;
	
EndFunction

#EndRegion

#Region Private

Function PluggedModulesSubsystems(SubsystemName)
	
	SubsystemNames = YAxMetadataInternalCached.PluggedModulesSubsystems();
	
	Subsystems = New Array();
	
	For Each PluggedModulesSubsystemName In SubsystemNames Do
		
		PluggedModulesSubsystem = Metadata.Subsystems[PluggedModulesSubsystemName];
		
		NestedSubsystem = PluggedModulesSubsystem.Subsystems.Find(SubsystemName);
		
		If NestedSubsystem <> Undefined Then
			Subsystems.Add(NestedSubsystem);
		EndIf;
		
	EndDo;
	
	Return Subsystems;
	
EndFunction

Procedure PrioritizeEventHandlers(HandlerGroup, Modules)
	
	If HandlerGroup = "TestExecution" Then
		PriorityOrder = "YAxLoggingInternal, YAxRunnerInternalClient, YAxExecutionContextInternalClientServer";
	Else
		Return;
	EndIf;
	
	OrderItems = YAxCollections.ReverseOrder(YAxStrings.SplitString(PriorityOrder, ","));
	
	For Each Element In OrderItems Do
		Index = Modules.Find(Element);
		If Index <> Undefined Then
			Modules.Delete(Index);
			Modules.Insert(0, Element);
		EndIf;
	EndDo;
	
EndProcedure

#EndRegion
