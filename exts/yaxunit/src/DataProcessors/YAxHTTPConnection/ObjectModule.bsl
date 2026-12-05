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

// Contains the secure connection object used for an HTTPS connection.
Var SecureConnection Export;

// Contains the current value of the NTLM or Negotiate authentication usage on the server.
Var UseOSAuthentication Export;

// Password of the user the connection is established on behalf of.
Var Password Export;

// User the connection is established on behalf of.
Var User Export;

// Port of the server the connection is established with.
Var Port Export;

// Proxy used to establish the connection.
Var Proxy Export;

// Server the connection is established with.
Var Host Export;

// Defines the timeout of the connection being established and its operations, in seconds.
Var Timeout Export;

// Builder context
Var Context;

#EndRegion

#Region Public

#Region HTTPConnection

// Sends data to the specified address for processing using the specified HTTP method.
//
// Parameters:
//  HTTPMethod - String - string containing the HTTP method name for the request (for example, "GET", "POST").
//  HTTPRequest - HTTPRequest - system HTTP request object containing the address, headers and request body.
//  OutputFileName - String, Undefined - (optional) name of the file the response body is written to. Undefined means the response body is not written to a file.
//
// Returns:
//  DataProcessorObject.YAxHTTPResponse - mock object of the HTTP server response to the request.
//
// Example:
//  MockConnection = YAxUnit.TestData().HTTPConnection();
//  MockResponse = YAxUnit.TestData().HTTPResponse().SetStatusCode(200);
//  MockConnection.SetHTTPResponse(MockResponse);
//  
//  Request = New HTTPRequest("/api/data");
//  Response = MockConnection.CallHTTPMethod("GET", Request);
//  // Response.StatusCode = 200
//
Function CallHTTPMethod(HTTPMethod, HTTPRequest, OutputFileName = "") Export
	
	If Context.ThrowException Then
		Raise(Context.ExceptionText);
	EndIf;
	
	If ValueIsFilled(OutputFileName) Then
		BinaryData = Context.HTTPResponse.GetBodyAsBinaryData();
		BinaryData.Write(OutputFileName);
	EndIf;
	
	Return Context.HTTPResponse;
	
EndFunction

// Sends data to the HTTP server using a PUT request.
//
// Parameters:
//  HTTPRequest - HTTPRequest - system HTTP request object.
//
// Returns:
//  DataProcessorObject.YAxHTTPResponse - mock object of the HTTP server response to the request.
//
// Example:
//  MockConnection = YAxUnit.TestData().HTTPConnection();
//  MockResponse = YAxUnit.TestData().HTTPResponse().SetStatusCode(200);
//  MockConnection.SetHTTPResponse(MockResponse);
//  
//  Request = New HTTPRequest("/api/resource/123");
//  // Request.SetBodyFromString(...)
//  Response = MockConnection.Put(Request);
//  // Response.StatusCode = 200
//
Function Put(HTTPRequest) Export
	
	Return CallHTTPMethod("PUT", HTTPRequest);
	
EndFunction

// Modifies data on the server using a PATCH request.
//
// Parameters:
//  HTTPRequest - HTTPRequest - system HTTP request object.
//
// Returns:
//  DataProcessorObject.YAxHTTPResponse - mock object of the HTTP server response to the request.
//
// Example:
//  MockConnection = YAxUnit.TestData().HTTPConnection();
//  MockResponse = YAxUnit.TestData().HTTPResponse().SetStatusCode(200);
//  MockConnection.SetHTTPResponse(MockResponse);
//  
//  Request = New HTTPRequest("/api/resource/123");
//  // Request.SetBodyFromString("{ ""field"": ""new_value"" }")
//  Response = MockConnection.Patch(Request);
//  // Response.StatusCode = 200
//
Function Patch(HTTPRequest) Export
	
	Return CallHTTPMethod("PATCH", HTTPRequest);
	
EndFunction

// Sends data to the HTTP server using a POST request.
//
// Parameters:
//  HTTPRequest - HTTPRequest - system HTTP request object.
//  OutputFileName - String, Undefined - (optional) name of the file the response body is written to. Undefined means the response body is not written to a file.
//
// Returns:
//  DataProcessorObject.YAxHTTPResponse - mock object of the HTTP server response to the request.
//
// Example:
//  MockConnection = YAxUnit.TestData().HTTPConnection();
//  MockResponse = YAxUnit.TestData().HTTPResponse().SetStatusCode(201);
//  MockConnection.SetHTTPResponse(MockResponse);
//  
//  Request = New HTTPRequest("/api/new_resource");
//  // Request.SetBodyFromString(...)
//  Response = MockConnection.Post(Request);
//  // Response.StatusCode = 201
//
Function Post(HTTPRequest, OutputFileName = "") Export
	
	Return CallHTTPMethod("POST", HTTPRequest, OutputFileName);
	
EndFunction

// Gets data from the HTTP server using a GET request.
//
// Parameters:
//  HTTPRequest - HTTPRequest - system HTTP request object.
//  OutputFileName - String, Undefined - (optional) name of the file the response body is written to. Undefined means the response body is not written to a file.
//
// Returns:
//  DataProcessorObject.YAxHTTPResponse - mock object of the HTTP server response to the request.
//
// Example:
//  MockConnection = YAxUnit.TestData().HTTPConnection();
//  ResponseBodyString = "{ ""data"": ""example"" }";
//  MockResponse = YAxUnit.TestData().HTTPResponse()
//      .SetStatusCode(200)
//      .SetBody(ResponseBodyString);
//  MockConnection.SetHTTPResponse(MockResponse);
//  
//  Request = New HTTPRequest("/api/items");
//  Response = MockConnection.Get(Request);
//  // Response.GetBodyAsString() = ResponseBodyString
//
Function Get(HTTPRequest, OutputFileName = "") Export
	
	Return CallHTTPMethod("GET", HTTPRequest, OutputFileName);
	
EndFunction

// Gets information about the requested data contained in the headers using a HEAD request, without receiving the data itself.
//
// Parameters:
//  HTTPRequest - HTTPRequest - system HTTP request object.
//
// Returns:
//  DataProcessorObject.YAxHTTPResponse - mock object of the HTTP server response to the request.
//
// Example:
//  MockConnection = YAxUnit.TestData().HTTPConnection();
//  MockResponse = YAxUnit.TestData().HTTPResponse()
//      .SetStatusCode(200)
//      .AddHeader("Content-Length", "1024")
//      .AddHeader("Content-Type", "application/json");
//  MockConnection.SetHTTPResponse(MockResponse);
//  
//  Request = New HTTPRequest("/api/resource");
//  Response = MockConnection.Head(Request);
//  // Response.Headers["Content-Type"] = "application/json"
//
Function Head(HTTPRequest) Export
	
	Return CallHTTPMethod("HEAD", HTTPRequest);
	
EndFunction

// Deletes a resource on the server using an HTTP DELETE request.
//
// Parameters:
//  HTTPRequest - HTTPRequest - system HTTP request object.
//
// Returns:
//  DataProcessorObject.YAxHTTPResponse - mock object of the HTTP server response to the request.
//
// Example:
//  MockConnection = YAxUnit.TestData().HTTPConnection();
//  MockResponse = YAxUnit.TestData().HTTPResponse().SetStatusCode(204); // No Content
//  MockConnection.SetHTTPResponse(MockResponse);
//  
//  Request = New HTTPRequest("/api/resource/to_delete");
//  Response = MockConnection.Delete(Request);
//  // Response.StatusCode = 204
//
Function Delete(HTTPRequest) Export
	
	Return CallHTTPMethod("DELETE", HTTPRequest);
	
EndFunction

#EndRegion

#Region Builder

// Instructs the builder to raise an exception when an HTTP request is executed.
//
// Parameters:
//  ExceptionText - String - text of the exception to raise.
//
// Returns:
//  DataProcessorObject.YAxHTTPConnection - the current object for call chaining.
//
// Example:
//  MockConnection = YAxUnit.TestData().HTTPConnection()
//      .ThrowException("The server is unavailable (error 503)");
//  
//  Try
//      Request = New HTTPRequest("/api/status");
//      Response = MockConnection.Get(Request);
//  Except
//      // ErrorDescription() contains "The server is unavailable"
//  EndTry;
//
Function ThrowException(ExceptionText) Export
	
	Context.ThrowException = True;
	Context.ExceptionText = ExceptionText;
	Return ThisObject;
	
EndFunction

// Sets the HTTP response to return.
//
// Parameters:
//  HTTPResponse - DataProcessorObject.YAxHTTPResponse - mock HTTP response object returned when connection methods are called.
//
// Returns:
//  DataProcessorObject.YAxHTTPConnection - the current object for call chaining.
//
// Example:
//  MockResponse = YAxUnit.TestData().HTTPResponse().SetStatusCode(404).SetBody("The resource was not found");
//  MockConnection = YAxUnit.TestData().HTTPConnection().SetHTTPResponse(MockResponse);
//
Function SetHTTPResponse(HTTPResponse) Export
	
	Context.HTTPResponse = HTTPResponse;
	Return ThisObject;
	
EndFunction

// Sets the secure connection.
//
// Parameters:
//  Value - OpenSSLSecureConnection - secure connection object used for an HTTPS connection.
//
// Returns:
//  DataProcessorObject.YAxHTTPConnection - the current object for call chaining.
//
// Example:
//  SSLConnection = New OpenSSLSecureConnection(); // Configure SSLConnection when required
//  MockConnection = YAxUnit.TestData().HTTPConnection()
//      .SetSecureConnection(SSLConnection);
//
Function SetSecureConnection(Value) Export
	
	SecureConnection = Value;
	Return ThisObject;
	
EndFunction

// Sets the OS authentication usage.
//
// Parameters:
//  Value - Boolean - enables the NTLM or Negotiate authentication usage on the server.
//
// Returns:
//  DataProcessorObject.YAxHTTPConnection - the current object for call chaining.
//
// Example:
//  MockConnection = YAxUnit.TestData().HTTPConnection()
//      .SetOSAuthentication(True);
//
Function SetOSAuthentication(Value) Export
	
	UseOSAuthentication = Value;
	Return ThisObject;
	
EndFunction

// Sets the password used for authentication.
//
// Parameters:
//  Value - String - user password on the specified server.
//
// Returns:
//  DataProcessorObject.YAxHTTPConnection - the current object for call chaining.
//
// Example:
//  MockConnection = YAxUnit.TestData().HTTPConnection()
//      .SetUser("admin")
//      .SetPassword("secret_password");
//
Function SetPassword(Value) Export
	
	Password = Value;
	Return ThisObject;
	
EndFunction

// Sets the user used for authentication.
//
// Parameters:
//  Value - String - user name on the specified server.
//
// Returns:
//  DataProcessorObject.YAxHTTPConnection - the current object for call chaining.
//
// Example:
//  MockConnection = YAxUnit.TestData().HTTPConnection()
//      .SetUser("service_user");
//
Function SetUser(Value) Export
	
	User = Value;
	Return ThisObject;
	
EndFunction

// Sets the connection port.
//
// Parameters:
//  Value - Number - port of the server the connection is established with.
//
// Returns:
//  DataProcessorObject.YAxHTTPConnection - the current object for call chaining.
//
// Example:
//  MockConnection = YAxUnit.TestData().HTTPConnection()
//      .SetServer("my-test-server.com")
//      .SetPort(8080);
//
Function SetPort(Value) Export
	
	Port = Value;
	Return ThisObject;
	
EndFunction

// Sets the connection proxy.
//
// Parameters:
//  Value - InternetProxy - proxy used to connect to the server.
//
// Returns:
//  DataProcessorObject.YAxHTTPConnection - the current object for call chaining.
//
// Example:
//  ProxyServer = New InternetProxy;
//  ProxyServer.Set("http", "proxy.example.com", 8000);
//  MockConnection = YAxUnit.TestData().HTTPConnection()
//      .SetProxy(ProxyServer);
//
Function SetProxy(Value) Export
	
	Proxy = Value;
	Return ThisObject;
	
EndFunction

// Sets the server address.
//
// Parameters:
//  Value - String - server host the connection is established with (for example, "localhost", "api.example.com").
//
// Returns:
//  DataProcessorObject.YAxHTTPConnection - the current object for call chaining.
//
// Example:
//  MockConnection = YAxUnit.TestData().HTTPConnection()
//      .SetServer("my-api.internal");
//
Function SetServer(Value) Export
	
	Host = Value;
	Return ThisObject;
	
EndFunction

// Sets the connection timeout.
//
// Parameters:
//  Value - Number - timeout of the connection being established and its operations, in seconds.
//
// Returns:
//  DataProcessorObject.YAxHTTPConnection - the current object for call chaining.
//
// Example:
//  MockConnection = YAxUnit.TestData().HTTPConnection()
//      .SetTimeout(60); // 60 seconds timeout
//
Function SetTimeout(Value) Export
	
	Timeout = Value;
	Return ThisObject;
	
EndFunction

// Default constructor.
//
// Parameters:
//  ServerHost - String - server host the connection is established with.
//  ServerPort - Number - (optional) port of the server the connection is established with (80 or 443 for HTTPS by default).
//  UserName - String - (optional) user name on the specified server.
//  UserPassword - String - (optional) user password on the specified server.
//  ProxyServer - InternetProxy, Undefined - (optional) proxy used to connect to the server. Undefined means no proxy or the system proxy is used.
//  ConnectionTimeout - Number - (optional) timeout of the connection being established and its operations, in seconds (0 means infinite by default).
//  SecureConnectionObject - OpenSSLSecureConnection, Undefined - (optional) secure connection object used for an HTTPS connection. Undefined means an insecure connection or the system SSL settings are used.
//  OSAuthentication - Boolean - (optional) enables the NTLM or Negotiate authentication usage on the server (False by default).
//
// Returns:
//  DataProcessorObject.YAxHTTPConnection - the current object for call chaining.
//
// Example:
//  // Simple creation for the default server
//  MockConnection1 = YAxUnit.TestData().HTTPConnection().DefaultConstructor("test.api.com");
//  
//  // Creation with the port and timeout specified
//  MockConnection2 = YAxUnit.TestData().HTTPConnection()
//      .DefaultConstructor("secure.example.org", 443, , , , 30, New OpenSSLSecureConnection());
//
Function DefaultConstructor(ServerHost, ServerPort = 0, UserName = "", UserPassword = "",
			ProxyServer = Undefined, ConnectionTimeout = 0, SecureConnectionObject = Undefined,
			OSAuthentication = False) Export
	
	SetOSAuthentication(OSAuthentication);
	SetSecureConnection(SecureConnectionObject);
	SetPassword(UserPassword);
	SetUser(UserName);
	SetServer(ServerHost);
	SetTimeout(ConnectionTimeout);
	
	If ProxyServer = Undefined Then
		DefaultProxy = New InternetProxy;
		SetProxy(DefaultProxy);
	Else
		SetProxy(ProxyServer);
	EndIf;
	
	If ServerPort = 0 Then
		DefaultPort = ?(SecureConnection = Undefined, 80, 443);
		SetPort(DefaultPort);
	Else
		SetPort(ServerPort);
	EndIf;
	
	Return ThisObject;
	
EndFunction

#EndRegion

#EndRegion

#Region Private

// Initializes the initial variable values.
//
Procedure Initialize()
	
	Context = New Structure;
	Context.Insert("HTTPResponse");
	Context.Insert("ThrowException", False);
	Context.Insert("ExceptionText", "");
	
	DefaultConstructor("");
	
EndProcedure

#EndRegion

#Region Initialization

Initialize();

#EndRegion

#EndIf
