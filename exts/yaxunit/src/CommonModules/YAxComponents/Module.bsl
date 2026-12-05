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

#Region Public

// Returns the add-in that implements a pause
// Provides the `Sleep` method
// 
// Returns:
//  ExternalObject
Function Sleep() Export
	
	Return CreateComponent(ServiceComponentDescription(), True);
	
EndFunction

// Returns the add-in that implements console output
// Provides the `Print` method
// 
// Returns:
//  ExternalObject
Function Console() Export
	
	Return CreateComponent(ServiceComponentDescription(), True);
	
EndFunction

// Returns the add-in that implements regular expression functionality
// The documentation is available here: https://github.com/alexkmbk/RegEx1CAddin
//
// Returns:
//  ExternalObject
Function RegularExpressions() Export
	
#If Not Server Then
	If Not YAxMetadata.SynchronousCallsAllowed() Then
		Raise "The regular expression add-in is not available on the client when synchronous calls are disabled";
	EndIf;
#EndIf
	
	AddIn = CreateComponent(RegularExpressionComponentDescription());
	AddIn.ВызыватьИсключения = True;
	Return AddIn;
	
EndFunction

#EndRegion

#Region Internal

// Creates an add-in from its description
// 
// Parameters:
//  ComponentDescription - see ComponentDescription
//  Cache - Boolean - Whether to cache the created add-in
// 
// Returns:
//  ExternalObject
Function CreateComponent(ComponentDescription, Cache = False) Export
	
	If Cache Then
		Return YAxInternalReusable.CreateComponent(ComponentDescription);
	EndIf;
	
#If Server Then
	Attached = ConnectComponent(ComponentDescription.TemplateName, ComponentDescription.ComponentName, True);
#Else
	If YAxMetadata.SynchronousCallsAllowed() Then
		Attached = ConnectComponent(ComponentDescription.TemplateName, ComponentDescription.ComponentName, True);
	Else
		Attached = True; // Attached at system startup
	EndIf;
#EndIf
	
	If Attached Then
		Return New (ComponentDescription.ClassName);
	Else
		Raise "Failed to attach the add-in " + ComponentDescription.ClassName;
	EndIf;
	
EndFunction

// Attaches the add-in stored in a template
// 
// Parameters:
//  TemplateName - String - The name of the template that holds the add-in
//  ComponentName - String - The add-in name
//  Cache - Boolean - Whether to cache the add-in creation
// 
// Returns:
//  Boolean - Whether the attachment succeeded
Function ConnectComponent(TemplateName, ComponentName, Cache) Export
	
	If Cache Then
		Return YAxInternalReusable.ConnectComponent(TemplateName, ComponentName);
	EndIf;
	
	If YAxEnvironment.PlatformVersionGreaterOrEqual("8.3.21") Then
		//@skip-check module-unused-local-variable
		ConnectionType = YAxMethodsInternal.EvaluateSafely("AddInConnectionType.NotIsolated");
		//@skip-check server-execution-safe-mode
		Return Eval("AttachAddIn(TemplateName, ComponentName, AddInType.Native, ConnectionType)");
	Else
		Return AttachAddIn(TemplateName, ComponentName, AddInType.Native);
	EndIf;
	
EndFunction

// Description of the add-in that implements the pause, the console and so on
// 
// Returns:
//  see ComponentDescription
Function ServiceComponentDescription() Export
	
	Return ComponentDescription("CommonTemplate.YAxYaxUnitAddIn", "YaxUnitAddin", "Common");
	
EndFunction

// Description of the add-in that implements regular expression functionality.
//
// Returns:
//  see ComponentDescription
Function RegularExpressionComponentDescription() Export

	Return ComponentDescription("CommonTemplate.YAxRegEx1CAddin", "RegEx1CAddin", "RegEx");

EndFunction

// Description of the add-in that implements WebSocket functionality.
//
// Returns:
//  see ComponentDescription
Function WebSocketComponentDescription() Export

	Return ComponentDescription("CommonTemplate.YAxWebSocketAddIn", "WebSocket1C", "WebSocket1CAddIn");

EndFunction

// Description of an add-in.
// 
// Parameters:
//  TemplateName - String - The name of the template that holds the add-in
//  ComponentName - String - The add-in name
//  ClassName - String - The class name used to create the add-in
// 
// Returns:
//  Structure - The add-in description:
// * TemplateName - String - The name of the template that holds the add-in
// * ComponentName - String - The add-in name
// * ClassName - String - The class name
Function ComponentDescription(TemplateName, ComponentName, ClassName) Export
	
	Description = New Structure;
	Description.Insert("TemplateName", TemplateName);
	Description.Insert("ComponentName", ComponentName);
	Description.Insert("ClassName", StrTemplate("AddIn.%1.%2", ComponentName, ClassName));
	
	Return Description;
	
EndFunction

#EndRegion
