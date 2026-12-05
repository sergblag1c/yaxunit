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

// Headers
Var Headers Export;

// Status code
Var StatusCode Export;

// Builder context
Var Context;

#EndRegion

#Region Public

#Region HTTPResponse

// Gets the file name the body was written to.
//
// Returns:
//  String, Undefined - file name, or Undefined when the body was not written to a file.
//
// Example:
//  FileName = HTTPResponse.GetBodyFileName();
//  If FileName <> Undefined Then
//    // working with the file
//  EndIf;
//
Function GetBodyFileName() Export
	
	If Not Context.FromFile Then
		Return Undefined;
	EndIf;
	
	Return Context.FileName;
	
EndFunction

// Gets the body as binary data.
//
// Returns:
//  BinaryData, Undefined - body as binary data, or Undefined when the body was written to a file.
//
// Example:
//  Data = HTTPResponse.GetBodyAsBinaryData();
//  If Data <> Undefined Then
//    // processing the data
//  EndIf;
//
Function GetBodyAsBinaryData() Export
	
	If Context.FromFile Then
		Return Undefined;
	EndIf;
	
	BodyType = TypeOf(Context.Body);
	
	If BodyType = Type("BinaryData") Then
		BinaryData = Context.Body;
	ElsIf BodyType = Type("String") Then
		BinaryData = GetBinaryDataFromString(Context.Body);
	Else
		BinaryData = GetBinaryDataFromString("");
	EndIf;
	
	Return BinaryData;
	
EndFunction

// Gets a stream for reading the body.
//
// Returns:
//  Stream, FileStream - stream when the body was not written to a file, otherwise a file stream.
//
// Example:
//  DataStream = HTTPResponse.GetBodyAsStream();
//  // reading from the stream
//  DataStream.Close();
//
Function GetBodyAsStream() Export
	
	If Context.FromFile Then
		Stream = New FileStream(Context.FileName, FileOpenMode.Open);
	Else
		Stream = GetBodyAsBinaryData().OpenStreamForRead();
	EndIf;
	
	Return Stream;
	
EndFunction

// Gets the body as a string.
//
// Parameters:
//  Encoding - TextEncoding, String - encoding the body must be interpreted in.
//
// Returns:
//  String, Undefined - body as a string, or Undefined when the body was written to a file.
//
// Example:
//  ResponseText = HTTPResponse.GetBodyAsString(TextEncoding.UTF8);
//  If ResponseText <> Undefined Then
//    // processing the text
//  EndIf;
//
Function GetBodyAsString(Encoding = Undefined) Export
	
	If Context.FromFile Then
		Return Undefined;
	EndIf;
	
	BodyType = TypeOf(Context.Body);
	
	If BodyType = Type("BinaryData") Then
		Body = GetStringFromBinaryData(Context.Body, Encoding);
	ElsIf BodyType = Type("String") Then
		Body = Context.Body;
	Else
		Body = "";
	EndIf;
	
	Return Body;
	
EndFunction

#EndRegion

#Region Builder

// Writes the body to a file and sets the body and the file name used to read the body.
//
// Parameters:
//  Body - String, BinaryData, Undefined - body as a string or binary data. Undefined means the body set through the SetBody() method is used.
//  FileName - String, Undefined - file name. Undefined means the name set through the SetBodyFileName() method is used,
//             or a temporary file name is generated.
//
// Returns:
//  DataProcessorObject.YAxHTTPResponse - the builder.
//
// Example:
//  HTTPResponse = YAxUnit.TestData().HTTPResponse();
//  HTTPResponse.WriteBodyToFile("This is a test string", "C:/temp/body.txt");
//
Function WriteBodyToFile(Body = Undefined, FileName = Undefined) Export
	
	If Body = Undefined And ValueIsFilled(Context.Body) Then
		Body = Context.Body;
	EndIf;
	
	If FileName = Undefined Then
		If ValueIsFilled(Context.FileName) Then
			FileName = Context.FileName;
		Else
			FileName = GetTempFileName();
		EndIf;
	EndIf;
	
	SetBody(Body);
	SetBodyFileName(FileName);
	BinaryData = GetBodyAsBinaryData();
	BinaryData.Write(FileName);
	Return ThisObject;
	
EndFunction

// Adds headers.
//
// Parameters:
//  Values - Map of String, String - header collection: the key is the header name, the value is the header value.
//
// Returns:
//  DataProcessorObject.YAxHTTPResponse - the builder.
//
// Example:
//  HTTPResponse = YAxUnit.TestData().HTTPResponse();
//  Headers = New Map();
//  Headers.Insert("Content-Type", "application/json");
//  Headers.Insert("X-Custom-Header", "Value");
//  HTTPResponse.AddHeaders(Headers);
//
Function AddHeaders(Values) Export
	
	For Each CollectionItem In Values Do
		AddHeader(CollectionItem.Key, CollectionItem.Value);
	EndDo;
	
	Return ThisObject;
	
EndFunction

// Adds a header.
//
// Parameters:
//  Key - String - header name.
//  Value - String - header value.
//
// Returns:
//  DataProcessorObject.YAxHTTPResponse - the builder.
//
// Example:
//  HTTPResponse = YAxUnit.TestData().HTTPResponse();
//  HTTPResponse.AddHeader("Content-Type", "text/plain");
//
Function AddHeader(Key, Value) Export
	
	Headers.Insert(Key, Value);
	Return ThisObject;
	
EndFunction

// Sets the file name used to read the body.
//
// Parameters:
//  FileName - String - file name.
//
// Returns:
//  DataProcessorObject.YAxHTTPResponse - the builder.
//
// Example:
//  HTTPResponse = YAxUnit.TestData().HTTPResponse();
//  HTTPResponse.SetBodyFileName("C:/temp/response_body.dat");
//
Function SetBodyFileName(FileName) Export
	
	Context.FromFile = True;
	Context.FileName = FileName;
	Return ThisObject;
	
EndFunction

// Sets the status code.
//
// Parameters:
//  Value - Number - status code.
//
// Returns:
//  DataProcessorObject.YAxHTTPResponse - the builder.
//
// Example:
//  HTTPResponse = YAxUnit.TestData().HTTPResponse();
//  HTTPResponse.SetStatusCode(200);
//
Function SetStatusCode(Value) Export
	
	StatusCode = Value;
	Return ThisObject;
	
EndFunction

// Sets the body.
//
// Parameters:
//  Body - String, BinaryData - body as a string or binary data.
//
// Returns:
//  DataProcessorObject.YAxHTTPResponse - the builder.
//
// Example:
//  HTTPResponse = YAxUnit.TestData().HTTPResponse();
//  HTTPResponse.SetBody("Test response body");
//
//  ResponseBinaryData = GetBinaryDataFromString("Binary data");
//  HTTPResponse.SetBody(ResponseBinaryData);
//
Function SetBody(Body) Export
	
	Context.Body = Body;
	Return ThisObject;
	
EndFunction

#EndRegion

#EndRegion

#Region Private

// Initializes the initial variable values.
//
Procedure Initialize()
	
	Headers = New Map();
	
	StatusCode = 0;
	
	Context = New Structure;
	Context.Insert("FromFile", False);
	Context.Insert("FileName", "");
	Context.Insert("Body", Undefined);
	
EndProcedure

#EndRegion

#Region Initialization

Initialize();

#EndRegion

#EndIf
