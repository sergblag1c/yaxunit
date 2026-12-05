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

#If Server Then

#Region VariableDescription

// BSLLS:ExportVariables-off
//@skip-check object-module-export-variable
Var SendDate Export;
//@skip-check object-module-export-variable
Var ExpirationDate Export;
//@skip-check object-module-export-variable
Var MessageId Export;
//@skip-check object-module-export-variable
Var RequestMessageId Export;
//@skip-check object-module-export-variable
Var SenderCode Export;
//@skip-check object-module-export-variable
Var ReceiverCode Export;
//@skip-check object-module-export-variable
Var Parameters Export;
//@skip-check object-module-export-variable
Var BodySize Export;
// BSLLS:ExportVariables-on

Var Body; // variable that stores the body while the object exists

#EndRegion

#Region Public

// Returns the body as a stream.
//
// Returns:
//  Stream - message body as a data stream.
//
// Example:
//  Message = YAxUnit.TestData().IntegrationServiceMessage();
//  Message.SetBodyAsString("Test data");
//  DataStream = Message.GetBodyAsStream();
//  // Reading data from the stream...
//
Function GetBodyAsStream() Export
	
	Return GetBodyAsBinaryData().OpenStreamForRead();
	
EndFunction

// Sets the body as binary data.
// When the body is requested in another format, a conversion is performed.
//
// Parameters:
//  Data - BinaryData - binary data to set as the message body.
//
// Returns:
//  DataProcessorObject.YAxIntegrationServiceMessage - current object for call chaining.
//
// Example:
//  Message = YAxUnit.TestData().IntegrationServiceMessage();
//  BinaryData = GetBinaryDataFromString("These are binary data");
//  Message.SetBodyAsBinaryData(BinaryData);
//
Function SetBodyAsBinaryData(Data) Export
	
	Body = Data;
	Return ThisObject;
	
EndFunction

// Sets the body as a string.
// When the body is requested in another format, a conversion is performed.
//
// Parameters:
//  StringValue - String - string data to set as the message body.
//
// Returns:
//  DataProcessorObject.YAxIntegrationServiceMessage - current object for call chaining.
//
// Example:
//  Message = YAxUnit.TestData().IntegrationServiceMessage();
//  Message.SetBodyAsString("This is a test string");
//
Function SetBodyAsString(StringValue) Export
	
	Body = StringValue;
	Return ThisObject;
	
EndFunction

// Sets the body as a JSON string.
// Serializes the passed object into a JSON string and stores it in the body.
// When the body is requested in another format, a conversion is performed.
//
// Parameters:
//  Data - Arbitrary - data to serialize into JSON and set as the message body.
//
// Returns:
//  DataProcessorObject.YAxIntegrationServiceMessage - current object for call chaining.
//
// Example:
//  Message = YAxUnit.TestData().IntegrationServiceMessage();
//  DataStructure = New Structure("Key, Value", "Test1", 123);
//  Message.SetBodyAsJSONString(DataStructure);
//
Function SetBodyAsJSONString(Data) Export
	
	JSONWriter = New JSONWriter();
	JSONWriter.SetString();
	WriteJSON(JSONWriter, Data);
	
	Body = JSONWriter.Close();
	
	Return ThisObject;
	
EndFunction

// Adds a parameter.
//
// Parameters:
//  ParameterName - String - name of the parameter to add.
//  Value - String - value of the parameter to add.
//
// Returns:
//  DataProcessorObject.YAxIntegrationServiceMessage - current object for call chaining.
//
// Example:
//  Message = YAxUnit.TestData().IntegrationServiceMessage();
//  Message.AddParameter("HeaderName", "HeaderValue");
//
Function AddParameter(ParameterName, Value) Export
	
	Parameters.Insert(ParameterName, Value);
	Return ThisObject;
	
EndFunction

// Sets the send date.
//
// Parameters:
//  Value - Date - send date to set for the message.
//
// Returns:
//  DataProcessorObject.YAxIntegrationServiceMessage - current object for call chaining.
//
// Example:
//  Message = YAxUnit.TestData().IntegrationServiceMessage();
//  Message.SendDate(CurrentDate());
//
Function SendDate(Value) Export
	
	SendDate = Value;
	Return ThisObject;
	
EndFunction

// Sets the expiration date.
//
// Parameters:
//  Value - Date - expiration date to set for the message.
//
// Returns:
//  DataProcessorObject.YAxIntegrationServiceMessage - current object for call chaining.
//
// Example:
//  Message = YAxUnit.TestData().IntegrationServiceMessage();
//  Message.ExpirationDate(CurrentDate() + 3600); // Expires in an hour
//
Function ExpirationDate(Value) Export
	
	ExpirationDate = Value;
	Return ThisObject;
	
EndFunction

// Sets the message identifier.
//
// Parameters:
//  Value - UUID - message identifier to set.
//
// Returns:
//  DataProcessorObject.YAxIntegrationServiceMessage - current object for call chaining.
//
// Example:
//  Message = YAxUnit.TestData().IntegrationServiceMessage();
//  NewId = New UUID();
//  Message.MessageId(NewId);
//
Function MessageId(Value) Export
	
	MessageId = Value;
	Return ThisObject;
	
EndFunction

// Sets the request message identifier.
// Used to link the response message with the original request.
//
// Parameters:
//  Value - UUID - request message identifier to set.
//
// Returns:
//  DataProcessorObject.YAxIntegrationServiceMessage - current object for call chaining.
//
// Example:
//  Message = YAxUnit.TestData().IntegrationServiceMessage();
//  RequestId = GetPreviousMessageId();
//  Message.RequestMessageId(RequestId);
//
Function RequestMessageId(Value) Export
	
	RequestMessageId = Value;
	Return ThisObject;
	
EndFunction

// Sets the sender code.
//
// Parameters:
//  Value - String - sender code to set for the message.
//
// Returns:
//  DataProcessorObject.YAxIntegrationServiceMessage - current object for call chaining.
//
// Example:
//  Message = YAxUnit.TestData().IntegrationServiceMessage();
//  Message.SenderCode("SourceSystem");
//
Function SenderCode(Value) Export
	
	SenderCode = Value;
	Return ThisObject;
	
EndFunction

// Sets the receiver code.
//
// Parameters:
//  Value - String - receiver code to set for the message.
//
// Returns:
//  DataProcessorObject.YAxIntegrationServiceMessage - current object for call chaining.
//
// Example:
//  Message = YAxUnit.TestData().IntegrationServiceMessage();
//  Message.ReceiverCode("TargetSystem");
//
Function ReceiverCode(Value) Export
	
	ReceiverCode = Value;
	Return ThisObject;
	
EndFunction

// Sets the body size.
//
// Parameters:
//  Value - Number - body size to set for the message in bytes.
//
// Returns:
//  DataProcessorObject.YAxIntegrationServiceMessage - current object for call chaining.
//
// Example:
//  Message = YAxUnit.TestData().IntegrationServiceMessage();
//  Message.SetBodyAsString("Sample body");
//  Size = StrLen("Sample body"); // In a real case the bytes should be taken
//  Message.BodySize(Size);
//
Function BodySize(Value) Export
	
	BodySize = Value;
	Return ThisObject;
	
EndFunction

#EndRegion

#Region Private

Function GetBodyAsBinaryData()
	
	BodyType = TypeOf(Body);
	
	If Body = Undefined Then
		Return GetBinaryDataFromBase64String("");
	ElsIf BodyType = Type("BinaryData") Then
		Return Body;
	ElsIf BodyType = Type("String") Then
		Return GetBinaryDataFromString(Body);
	Else
		Raise StrTemplate("The body type %1 is not supported.", BodyType);
	EndIf;
	
EndFunction

Procedure Initialize()
	
	SendDate = Date(1, 1, 1);
	ExpirationDate = Date(1, 1, 1);
	MessageId = New UUID("00000000-0000-0000-0000-000000000000");
	RequestMessageId = New UUID("00000000-0000-0000-0000-000000000000");
	SenderCode = "";
	ReceiverCode = "";
	BodySize = 0;
	Parameters = New Map();
	
EndProcedure

#EndRegion

#Region Initialization

Initialize();

#EndRegion

#EndIf