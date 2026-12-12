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

// Developed by @zeegin (https://github.com/zeegin) aka Ingvar

#Region Public

// Message constructor for messages received from a reactive application.
//
// Returns:
//  Structure - New message:
//  * EventName - String - Event name, for branching by event
//  * Id - String - Message identifier
//  * Value - String - Event parameters; any value is assigned by the caller
Function NewMessage() Export
	
	Result = New Structure;
	Result.Insert("EventName", "");
	Result.Insert("Id", "");
	Result.Insert("Value", "");
	
	Return Result;
	
EndFunction

// Intercepts a message from the Click event of an HTML field of a document and builds a notification handler.
// 
// Parameters:
//  Form - ClientApplicationForm - Form to interact with
//  HtmlField - FormField - FormField of type HTMLDocument that hosts the reactive application
//  EventData - FixedStructure - See the Click description in the syntax assistant
//  StandardProcessing - Boolean - Returned. Set to False when the event comes from the reactive application
//  Handler - NotifyDescription - Receives the object described in NewMessage as the result
//
Procedure ProcessMessage(Form, HtmlField, EventData, StandardProcessing, Handler) Export
	
	HtmlElement = EventData["Element"];
	
	If HtmlElement["id"] = "V8WebAppEventRequestForwarder" Then
		StandardProcessing = False;
		
		EventMessage = NewMessage();
		EventMessage.EventName = HtmlElement.getAttribute("v8eventname");
		EventMessage.Id = HtmlElement.getAttribute("v8uuid");
		
		ValueType = HtmlElement.getAttribute("v8type");
		If ValueType = "json" Or ValueType = "string" Then
			EventMessage.Value = YAxCommon.ValueFromJSON(HtmlElement["value"]);
		EndIf;
		
		ExecuteNotifyProcessing(Handler, EventMessage);
	EndIf;
	
EndProcedure

// Response to a message from the reactive application.
// Every message must get its own response, even an empty one.
//
// Parameters:
//  HtmlField - FormField - FormField of type HTMLDocument that hosts the reactive application
//  MessageData - Structure - Message the response is prepared for, see NewMessage
//  Response - Arbitrary - Response to send
//
Procedure SendResponse(HtmlField, MessageData, Response = Undefined) Export
	
	Proxy = GlobalProperty(HtmlField, "V8Proxy");
	
	Packet = "";
	If ValueIsFilled(Response) Then
		If TypeOf(Response) = Type("Structure")
			Or TypeOf(Response) = Type("FixedStructure")
			Or TypeOf(Response) = Type("Map")
			Or TypeOf(Response) = Type("FixedMap")
			Or TypeOf(Response) = Type("Array")
			Or TypeOf(Response) = Type("FixedArray") Then
			
			Packet = YAxCommon.JSONString(Response, False);
		ElsIf TypeOf(Response) = Type("BinaryData") Then
			Packet = Base64String(Response);
		EndIf;
	EndIf;
	
	Proxy.sendResponse(MessageData.Id, Packet);
	
	YAxLogging.Debug(StrTemplate("Response sent %1(%2): %3", MessageData.EventName, MessageData.Id, Response));
	
EndProcedure

// Reads a global property of the page that hosts the reactive application.
//
// Parameters:
//  HtmlField - FormField - FormField of type HTMLDocument that hosts the reactive application
//  PropertyName - String - Name of the global property
//
// Returns:
//  Arbitrary - Property value
//
Function GlobalProperty(HtmlField, PropertyName) Export
	
	HtmlElement = HtmlField.Document["defaultView"];
	Return HtmlElement[PropertyName];
	
EndFunction

#EndRegion
