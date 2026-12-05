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

//@skip-check object-module-export-variable
Var HTTPMethod Export;
//@skip-check object-module-export-variable
Var BaseURL Export;
//@skip-check object-module-export-variable
Var Headers Export;
//@skip-check object-module-export-variable
Var RelativeURL Export;
//@skip-check object-module-export-variable
Var URLParameters Export;
//@skip-check object-module-export-variable
Var QueryParameters Export;

Var Body;

#EndRegion

#Region Public

// Gets the HTTP request body as binary data.
// If the body is not set, empty binary data is returned.
// If the body is set as a string, it is converted to binary data.
//
// Returns:
//   BinaryData - HTTP request body.
//
// Example:
//   // Creating a mock HTTP request object
//   Request = YAxUnit.TestData().HTTPServiceRequest();
//   // The body is assumed to be already set, for example:
//   // Request.SetBodyAsString("Example body");
//   BodyBinaryData = Request.GetBodyAsBinaryData();
//
Function GetBodyAsBinaryData() Export
	
	BodyType = TypeOf(Body);
	
	If Body = Undefined Then
		Return GetBinaryDataFromBase64String("");
	ElsIf BodyType = Type("BinaryData") Then
		Return Body;
	ElsIf BodyType = Type("String") Then
		Return GetBinaryDataFromString(Body);
	EndIf;
	
EndFunction

// Gets the HTTP request body as a stream.
// Wraps the GetBodyAsBinaryData().OpenStreamForRead() method.
//
// Returns:
//   Stream - stream for reading the HTTP request body.
//
// Example:
//   // Creating a mock HTTP request object
//   Request = YAxUnit.TestData().HTTPServiceRequest();
//   // The body is assumed to be already set, for example:
//   // Request.SetBodyAsBinaryData(GetBinaryDataFromString("Test"));
//   BodyStream = Request.GetBodyAsStream();
//
Function GetBodyAsStream() Export
	
	Return GetBodyAsBinaryData().OpenStreamForRead();
	
EndFunction

// Gets the HTTP request body as a string.
// If the body is not set, an empty string is returned.
// If the body is set as binary data, it is converted to a string with the given or the system encoding.
//
// Parameters:
//   Encoding - TextEncoding, String - encoding used to convert binary data to a string.
//                                  Optional. The system encoding is used by default.
//
// Returns:
//   String - HTTP request body.
//
// Example:
//   // Creating a mock HTTP request object
//   Request = YAxUnit.TestData().HTTPServiceRequest();
//   // The body is assumed to be already set, for example:
//   // Request.SetBodyAsBinaryData(GetBinaryDataFromString("Test"));
//   BodyString = Request.GetBodyAsString(TextEncoding.UTF8);
//
Function GetBodyAsString(Encoding = Undefined) Export
	
	BodyType = TypeOf(Body);
	
	If Body = Undefined Then
		Return "";
	ElsIf BodyType = Type("BinaryData") Then
		Return GetStringFromBinaryData(Body, Encoding);
	ElsIf BodyType = Type("String") Then
		Return Body;
	EndIf;
	
EndFunction

// Sets the HTTP request body from binary data.
//
// Parameters:
//   Data - BinaryData - binary data to set as the request body.
//
// Returns:
//   DataProcessorObject.YAxHTTPRequest - the current request object to support call chaining.
//
// Example:
//   Request = YAxUnit.TestData().HTTPServiceRequest();
//   FileBinaryData = GetBinaryDataFromString("Test data", TextEncoding.UTF8);
//   Request.SetBodyAsBinaryData(FileBinaryData);
//
Function SetBodyAsBinaryData(Data) Export
	
	Body = Data;
	Return ThisObject;
	
EndFunction

// Sets the HTTP request body from a string.
//
// Parameters:
//   BodyString - String - string value to set as the request body.
//
// Returns:
//   DataProcessorObject.YAxHTTPRequest - the current request object to support call chaining.
//
// Example:
//   Request = YAxUnit.TestData().HTTPServiceRequest();
//   Request.SetBodyAsString("This is the request body");
//
Function SetBodyAsString(BodyString) Export
	
	Body = BodyString;
	Return ThisObject;
	
EndFunction

// Sets the HTTP request body as a JSON string.
// Serializes the passed data to a JSON string and sets it as the request body.
//
// Parameters:
//   Data - Arbitrary - data to serialize to JSON.
//
// Returns:
//   DataProcessorObject.YAxHTTPRequest - the current request object to support call chaining.
//
// Example:
//   Request = YAxUnit.TestData().HTTPServiceRequest();
//   DataStructure = New Structure("Field1, Field2", "Value1", 123);
//   Request.SetBodyAsJSONString(DataStructure);
//
Function SetBodyAsJSONString(Data) Export
	
	JSONWriter = New JSONWriter();
	JSONWriter.SetString();
	WriteJSON(JSONWriter, Data);
	
	Body = JSONWriter.Close();
	
	Return ThisObject;
	
EndFunction

// Adds an HTTP request header.
// If a header with the same name already exists, its value is overwritten.
//
// Parameters:
//   HeaderName - String - HTTP header name.
//   Value - String - HTTP header value.
//
// Returns:
//   DataProcessorObject.YAxHTTPRequest - the current request object to support call chaining.
//
// Example:
//   Request = YAxUnit.TestData().HTTPServiceRequest();
//   Request.AddHeader("Content-Type", "application/json");
//
Function AddHeader(HeaderName, Value) Export
	
	Headers.Insert(HeaderName, Value);
	Return ThisObject;
	
EndFunction

// Adds a query parameter.
// Query parameters are usually used in the URL after the question mark (?).
// If a parameter with the same name already exists, its value is overwritten.
//
// Parameters:
//   ParameterName - String - query parameter name.
//   Value - String - query parameter value.
//
// Returns:
//   DataProcessorObject.YAxHTTPRequest - the current request object to support call chaining.
//
// Example:
//   Request = YAxUnit.TestData().HTTPServiceRequest();
//   Request.AddQueryParameter("id", "123");
//
Function AddQueryParameter(ParameterName, Value) Export
	
	QueryParameters.Insert(ParameterName, Value);
	Return ThisObject;
	
EndFunction

// Adds a URL parameter.
// URL parameters are used to build dynamic URLs and are usually part of the path.
// If a parameter with the same name already exists, its value is overwritten.
//
// Parameters:
//   ParameterName - String - URL parameter name.
//   Value - String - URL parameter value.
//
// Returns:
//   DataProcessorObject.YAxHTTPRequest - the current request object to support call chaining.
//
// Example:
//   Request = YAxUnit.TestData().HTTPServiceRequest();
//   Request.AddURLParameter("userId", "456");
//
Function AddURLParameter(ParameterName, Value) Export
	
	URLParameters.Insert(ParameterName, Value);
	Return ThisObject;
	
EndFunction

// Sets the HTTP method of the request.
// For example, "GET", "POST", "PUT", "DELETE".
//
// Parameters:
//   Value - String - HTTP method name.
//
// Returns:
//   DataProcessorObject.YAxHTTPRequest - the current request object to support call chaining.
//
// Example:
//   Request = YAxUnit.TestData().HTTPServiceRequest();
//   Request.Method("POST");
//
Function Method(Value) Export
	
	HTTPMethod = Value;
	Return ThisObject;
	
EndFunction

// Sets the base URL of the request.
// For example, "http://localhost:8080".
//
// Parameters:
//   Value - String - base URL.
//
// Returns:
//   DataProcessorObject.YAxHTTPRequest - the current request object to support call chaining.
//
// Example:
//   Request = YAxUnit.TestData().HTTPServiceRequest();
//   Request.BaseURL("https://api.example.com");
//
Function BaseURL(Value) Export
	
	BaseURL = Value;
	Return ThisObject;
	
EndFunction

// Sets the relative URL of the request.
// For example, "/api/users".
//
// Parameters:
//   Value - String - relative URL.
//
// Returns:
//   DataProcessorObject.YAxHTTPRequest - the current request object to support call chaining.
//
// Example:
//   Request = YAxUnit.TestData().HTTPServiceRequest();
//   Request.RelativeURL("/v1/orders");
//
Function RelativeURL(Value) Export
	
	RelativeURL = Value;
	Return ThisObject;
	
EndFunction

#EndRegion

#Region Private

Procedure Initialize()
	
	HTTPMethod = "GET";
	BaseURL = "";
	Headers = New Map();
	RelativeURL = "";
	URLParameters = New Map();
	QueryParameters = New Map();
	
EndProcedure

#EndRegion

#Region Initialization

Initialize();

#EndRegion

#EndIf
