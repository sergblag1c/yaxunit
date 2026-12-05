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

Function ServerContextAddress() Export
	
	Return YAxContextInternalServerCall.ServerContextAddress(False);
	
EndFunction

Function ModuleMethodExists(ModuleName, MethodName) Export
	
	Return YAxMethodsInternal.ModuleMethodExists(ModuleName, MethodName, False);
	
EndFunction

// Returns the session-shared random number generator. The module is session-cached, so both the
// client and the server keep one generator per session; the generator is a platform object without
// an XDTO mapping, therefore it must not be stored in the context transferred between client and server.
//
// Returns:
//  RandomNumberGenerator
Function RandomNumberGenerator() Export
	
#If WebClient Then
	Return Undefined;
#Else
	Return New RandomNumberGenerator();
#EndIf
	
EndFunction

Function ErrorTypeParameters() Export
	
	Return YAxFactoryInternal.ErrorTypeParameters(False);
	
EndFunction

Function AnyRefTypeDescription() Export
	
	Return YAxDataTypesInternal.AnyRefTypeDescription(False);
	
EndFunction

Function ConnectComponent(TemplateName, ComponentName) Export
	
	Return YAxComponents.ConnectComponent(TemplateName, ComponentName, False);
	
EndFunction

Function CreateComponent(ComponentDescription) Export
	
	Return YAxComponents.CreateComponent(ComponentDescription, False);
	
EndFunction

Function PrimitiveTypes() Export
	
	Types = New Array();
	Types.Add(Type("String"));
	Types.Add(Type("Number"));
	Types.Add(Type("Date"));
	Types.Add(Type("Boolean"));
	Types.Add(Type("UUID"));
	
	Return New FixedArray(Types);
	
EndFunction

Function IntervalMultipliers() Export
	
	SecondsInMinute = 60;
	SecondsInHour = SecondsInMinute * 60;
	SecondsInDay = SecondsInHour * 24;
	SecondsInWeek = SecondsInDay * 7;
	
	Multipliers = New Structure;
	Multipliers.Insert("second", 1);
	Multipliers.Insert("seconds", 1);
	Multipliers.Insert("minute", SecondsInMinute);
	Multipliers.Insert("minutes", SecondsInMinute);
	Multipliers.Insert("hour", SecondsInHour);
	Multipliers.Insert("hours", SecondsInHour);
	Multipliers.Insert("day", SecondsInDay);
	Multipliers.Insert("days", SecondsInDay);
	Multipliers.Insert("week", SecondsInWeek);
	Multipliers.Insert("weeks", SecondsInWeek);
	
	Return Multipliers;
	
EndFunction

Function PlatformVersion() Export
	
	SystemInfo = New SystemInfo();
	Return SystemInfo.AppVersion;
	
EndFunction

Function EventHandlers(Val Subsystem, Val ServerSide = True, Val ClientSide = True) Export
	
	Return YAxPluginsInternalServerCall.EventHandlers(Subsystem, ServerSide, ClientSide);
	
EndFunction

#EndRegion
