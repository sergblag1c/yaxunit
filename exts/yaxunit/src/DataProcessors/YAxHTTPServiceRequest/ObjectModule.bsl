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
Var QueryOptions Export;

Var Body;

#EndRegion

#Region Public

// Returns the HTTP request body as binary data.
// Converts the request body when it was set as a string.
// If the body is not set, empty binary data is returned.
//
// Returns:
//  BinaryData - request body as binary data.
//
// Example:
//  Request = YAxUnit.TestData().HTTPServiceRequest();
//  Request.SetBodyAsString("Test data");
//  DataAsBytes = Request.GetBodyAsBinaryData();
//  // DataAsBytes now contains the binary data of the "Test data" string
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

// Returns the HTTP request body as a read stream.
// Convenient for working with large amounts of data.
//
// Returns:
//  Stream - request body represented as a stream.
//
// Example:
//  Request = YAxUnit.TestData().HTTPServiceRequest();
//  Request.SetBodyAsBinaryData(MyBinaryData);
//  BodyStream = Request.GetBodyAsStream();
//  While BodyStream.Read(...) > 0 Do
//    // reading data from the stream
//  EndDo;
//  BodyStream.Close();
//
Function GetBodyAsStream() Export
	
	Return GetBodyAsBinaryData().OpenStreamForRead();
	
EndFunction

// Returns the HTTP request body as a string.
// Allows specifying an encoding for correct conversion of binary data to a string.
// If the body was initially a string, it is returned unchanged.
// If the body is not set, an empty string is returned.
//
// Parameters:
//  Encoding - TextEncoding, String, Undefined - encoding used to convert the body to a string.
//             A TextEncoding object can be specified (for example, TextEncoding.UTF8)
//             or an encoding name as a string (for example, "UTF-8").
//             If Undefined, the default encoding is used (UTF-8).
//
// Returns:
//  String - request body as a string.
//
// Example:
//  Request = YAxUnit.TestData().HTTPServiceRequest();
//  BinaryDataFromFile = GetBinaryDataFromString("Data in windows-1251", TextEncoding.ANSI);
//  Request.SetBodyAsBinaryData(BinaryDataFromFile);
//  TextRepresentation = Request.GetBodyAsString("windows-1251");
//  // TextRepresentation contains "Data in windows-1251"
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
// If the request body was previously set in another format (for example, a string), it is replaced.
//
// Parameters:
//  Data - BinaryData - binary data to set as the request body.
//
// Returns:
//  DataProcessorObject.YAxHTTPServiceRequest - the current request object to support call chaining.
//
// Example:
//  Request = YAxUnit.TestData().HTTPServiceRequest();
//  DataFile = New File("C:\payload.bin");
//  Request.SetBodyAsBinaryData(DataFile.GetBinaryData());
//
Function SetBodyAsBinaryData(Data) Export
	
	Body = Data;
	Return ThisObject;
	
EndFunction

// Sets the HTTP request body from a string.
// If the request body was previously set in another format (for example, binary data), it is replaced.
//
// Parameters:
//  BodyString - String - string representation of the request body.
//
// Returns:
//  DataProcessorObject.YAxHTTPServiceRequest - the current request object to support call chaining.
//
// Example:
//  Request = YAxUnit.TestData().HTTPServiceRequest();
//  Request.SetBodyAsString("<soap:Envelope>...</soap:Envelope>");
//
Function SetBodyAsString(BodyString) Export
	
	Body = BodyString;
	Return ThisObject;
	
EndFunction

// Sets the HTTP request body as a JSON string by serializing the passed data.
// Serializes the provided data (for example, Structure, Array, Map) to the JSON format
// and sets the result as the request body. If the body was set earlier, it is replaced.
// It is recommended to also set the "Content-Type" header to "application/json".
//
// Parameters:
//  Data - Arbitrary - data to serialize to JSON (for example, Structure, Array, Map).
//
// Returns:
//  DataProcessorObject.YAxHTTPServiceRequest - the current request object to support call chaining.
//
// Example:
//  Request = YAxUnit.TestData().HTTPServiceRequest();
//  JSONStructure = New Structure("key, value", "test", 123);
//  Request.SetBodyAsJSONString(JSONStructure)
//    .AddHeader("Content-Type", "application/json");
//
Function SetBodyAsJSONString(Data) Export
	
	JSONWriter = New JSONWriter();
	JSONWriter.SetString();
	WriteJSON(JSONWriter, Data);
	
	Body = JSONWriter.Close();
	
	Return ThisObject;
	
EndFunction

// Adds an HTTP header to the request.
// If a header with the given name already exists, its value is overwritten with the new one.
//
// Parameters:
//  HeaderName - String - HTTP header name (for example, "Content-Type", "Authorization", "Accept").
//  Value - String - HTTP header value.
//
// Returns:
//  DataProcessorObject.YAxHTTPServiceRequest - the current request object to support call chaining.
//
// Example:
//  Request = YAxUnit.TestData().HTTPServiceRequest();
//  Request.AddHeader("Accept", "application/xml")
//         .AddHeader("X-Custom-Header", "MyValue");
//
Function AddHeader(HeaderName, Value) Export
	
	Headers.Insert(HeaderName, Value);
	Return ThisObject;
	
EndFunction

// Adds a query string parameter.
// Query parameters are added to the URL after the "?" character and separated by the "&" character.
// For example, for the URL "http://example.com/api/items" adding the "filter" parameter with the "active" value
// produces the URL "http://example.com/api/items?filter=active".
//
// Parameters:
//  ParameterName - String - query string parameter name (for example, "filter", "limit", "page").
//  Value - String - query string parameter value.
//
// Returns:
//  DataProcessorObject.YAxHTTPServiceRequest - the current request object to support call chaining.
//
// Example:
//  Request = YAxUnit.TestData().HTTPServiceRequest();
//  Request.BaseURL("http://example.com/api/items")
//         .AddQueryParameter("filter", "active")
//         .AddQueryParameter("limit", "10");
//  // The resulting URL is approximately: http://example.com/api/items?filter=active&limit=10
//
Function AddQueryParameter(ParameterName, Value) Export
	
	QueryOptions.Insert(ParameterName, Value);
	Return ThisObject;
	
EndFunction

// Adds a parameter to substitute into the URL path (path parameter).
// Used to build URLs with dynamic path segments.
// Parameter names must match the placeholders specified in RelativeURL
// (for example, if RelativeURL = "/users/{userId}/posts/{postId}", the parameter names
// must be "userId" and "postId" without curly braces).
//
// Parameters:
//  ParameterName - String - path parameter name (must match the placeholder in RelativeURL, without curly braces).
//  Value - String - path parameter value to substitute into the URL.
//
// Returns:
//  DataProcessorObject.YAxHTTPServiceRequest - the current request object to support call chaining.
//
// Example:
//  Request = YAxUnit.TestData().HTTPServiceRequest();
//  Request.BaseURL("http://api.example.com")
//         .RelativeURL("/orders/{orderId}/items/{itemId}")
//         .AddURLParameter("orderId", "12345")
//         .AddURLParameter("itemId", "ABC");
//  // The resulting URL is: http://api.example.com/orders/12345/items/ABC
//
Function AddURLParameter(ParameterName, Value) Export
	
	URLParameters.Insert(ParameterName, Value);
	Return ThisObject;
	
EndFunction

// Sets the HTTP method of the request.
// Defines the type of the executed request (for example, GET to retrieve data, POST to create, PUT to update).
//
// Parameters:
//  Value - String - HTTP method name (for example, "GET", "POST", "PUT", "DELETE", "PATCH", "HEAD", "OPTIONS").
//
// Returns:
//  DataProcessorObject.YAxHTTPServiceRequest - the current request object to support call chaining.
//
// Example:
//  Request = YAxUnit.TestData().HTTPServiceRequest();
//  Request.Method("POST");
//
Function Method(Value) Export
	
	HTTPMethod = Value;
	Return ThisObject;
	
EndFunction

// Sets the base URL of the HTTP request.
// The base URL is the main part of the address (scheme, host, port, initial path)
// to which the relative URL (set through RelativeURL())
// and the query parameters (set through AddQueryParameter()) are appended.
//
// Parameters:
//  Value - String - base URL (for example, "http://localhost:8080/api", "https://services.example.com/v1").
//                  Must not end with "/".
//
// Returns:
//  DataProcessorObject.YAxHTTPServiceRequest - the current request object to support call chaining.
//
// Example:
//  Request = YAxUnit.TestData().HTTPServiceRequest();
//  Request.BaseURL("https://api.example.com/production");
//
Function BaseURL(Value) Export
	
	BaseURL = Value;
	Return ThisObject;
	
EndFunction

// Sets the relative URL (path) of the HTTP request.
// This path is appended to the base URL set through BaseURL().
// The relative URL may contain placeholders for path parameters (for example, "/resource/{id}"),
// whose values are set through AddURLParameter().
//
// Parameters:
//  Value - String - relative URL (for example, "/users", "/items/{itemId}/details").
//                  Must start with "/".
//
// Returns:
//  DataProcessorObject.YAxHTTPServiceRequest - the current request object to support call chaining.
//
// Example:
//  Request = YAxUnit.TestData().HTTPServiceRequest();
//  Request.BaseURL("http://server.com/api").RelativeURL("/data/export");
//  // The full URL is: http://server.com/api/data/export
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
	QueryOptions = New Map();
	
EndProcedure

#EndRegion

#Region Initialization

Initialize();

#EndRegion

#EndIf
