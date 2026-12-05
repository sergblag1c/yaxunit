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

#Region Internal

Procedure ExecutableScenarios() Export
	
	YAxTests.Tag("Mocking")
		.AddTest("ThrowException")
		.AddTest("SetHTTPResponse")
		.AddTest("SetSecureConnection")
		.AddTest("SetOSAuthentication")
		.AddTest("SetPassword")
		.AddTest("SetUser")
		.AddTest("SetPort")
		.AddTest("SetProxy")
		.AddTest("SetServer")
		.AddTest("SetTimeout")
		.AddTest("DefaultConstructor");
	
EndProcedure

#Region Tests

Procedure ThrowException() Export
	
	ExceptionText = YAxUnit.TestData().RandomString();
	HTTPRequest = New HTTPRequest();
	Parameters = YAxCollections.ValueToArray(HTTPRequest);
	ParametersWithMethod = YAxCollections.ValueToArray("GET", HTTPRequest);
	HTTPConnection = HTTPConnection().ThrowException(ExceptionText);
	YAxUnit.ExpectThat(HTTPConnection)
		.Method("CallHTTPMethod", ParametersWithMethod).ThrowsException(ExceptionText)
		.Method("Put", Parameters).ThrowsException(ExceptionText)
		.Method("Patch", Parameters).ThrowsException(ExceptionText)
		.Method("Post", Parameters).ThrowsException(ExceptionText)
		.Method("Get", Parameters).ThrowsException(ExceptionText)
		.Method("Head", Parameters).ThrowsException(ExceptionText)
		.Method("Delete", Parameters).ThrowsException(ExceptionText);
	
EndProcedure

Procedure SetHTTPResponse() Export
	
	HTTPResponse = YAxUnit.TestData().HTTPResponse();
	HTTPRequest = New HTTPRequest();
	HTTPConnection = HTTPConnection().SetHTTPResponse(HTTPResponse);
	YAxUnit.ExpectThat(HTTPConnection)
		.HasType("DataProcessorObject.YAxHTTPConnection")
		.What(HTTPConnection.CallHTTPMethod("GET", HTTPRequest)).Equal(HTTPResponse)
		.What(HTTPConnection.Put(HTTPRequest)).Equal(HTTPResponse)
		.What(HTTPConnection.Patch(HTTPRequest)).Equal(HTTPResponse)
		.What(HTTPConnection.Post(HTTPRequest)).Equal(HTTPResponse)
		.What(HTTPConnection.Get(HTTPRequest)).Equal(HTTPResponse)
		.What(HTTPConnection.Head(HTTPRequest)).Equal(HTTPResponse)
		.What(HTTPConnection.Delete(HTTPRequest)).Equal(HTTPResponse);
	
EndProcedure

Procedure SetSecureConnection() Export
	
	SecureConnection = New OpenSSLSecureConnection();
	HTTPConnection = HTTPConnection().SetSecureConnection(SecureConnection);
	YAxUnit.ExpectThat(HTTPConnection)
		.HasType("DataProcessorObject.YAxHTTPConnection")
		.Property("SecureConnection").Equal(SecureConnection);
	
EndProcedure

Procedure SetOSAuthentication() Export
	
	UseOSAuthentication = YAxUnit.TestData().RandomBoolean();
	HTTPConnection = HTTPConnection().SetOSAuthentication(UseOSAuthentication);
	YAxUnit.ExpectThat(HTTPConnection)
		.HasType("DataProcessorObject.YAxHTTPConnection")
		.Property("UseOSAuthentication").Equal(UseOSAuthentication);
	
EndProcedure

Procedure SetPassword() Export
	
	Password = YAxUnit.TestData().RandomString();
	HTTPConnection = HTTPConnection().SetPassword(Password);
	YAxUnit.ExpectThat(HTTPConnection)
		.HasType("DataProcessorObject.YAxHTTPConnection")
		.Property("Password").Equal(Password);
	
EndProcedure

Procedure SetUser() Export
	
	User = YAxUnit.TestData().RandomString();
	HTTPConnection = HTTPConnection().SetUser(User);
	YAxUnit.ExpectThat(HTTPConnection)
		.HasType("DataProcessorObject.YAxHTTPConnection")
		.Property("User").Equal(User);
	
EndProcedure

Procedure SetPort() Export
	
	Port = YAxUnit.TestData().RandomNumber();
	HTTPConnection = HTTPConnection().SetPort(Port);
	YAxUnit.ExpectThat(HTTPConnection)
		.HasType("DataProcessorObject.YAxHTTPConnection")
		.Property("Port").Equal(Port);
	
EndProcedure

Procedure SetProxy() Export
	
	InternetProxy = New InternetProxy();
	HTTPConnection = HTTPConnection().SetProxy(InternetProxy);
	YAxUnit.ExpectThat(HTTPConnection)
		.HasType("DataProcessorObject.YAxHTTPConnection")
		.Property("Proxy").Equal(InternetProxy);
	
EndProcedure

Procedure SetServer() Export
	
	Server = YAxUnit.TestData().RandomString();
	HTTPConnection = HTTPConnection().SetServer(Server);
	YAxUnit.ExpectThat(HTTPConnection)
		.HasType("DataProcessorObject.YAxHTTPConnection")
		.Property("Host").Equal(Server);
	
EndProcedure

Procedure SetTimeout() Export
	
	Timeout = YAxUnit.TestData().RandomNumber();
	HTTPConnection = HTTPConnection().SetTimeout(Timeout);
	YAxUnit.ExpectThat(HTTPConnection)
		.HasType("DataProcessorObject.YAxHTTPConnection")
		.Property("Timeout").Equal(Timeout);
	
EndProcedure

Procedure DefaultConstructor() Export
	
	SecureConnection = New OpenSSLSecureConnection();
	UseOSAuthentication = YAxUnit.TestData().RandomBoolean();
	Password = YAxUnit.TestData().RandomString();
	User = YAxUnit.TestData().RandomString();
	Port = YAxUnit.TestData().RandomNumber();
	Proxy = New InternetProxy();
	Server = YAxUnit.TestData().RandomString();
	Timeout = YAxUnit.TestData().RandomNumber();
	
	HTTPConnection = HTTPConnection().DefaultConstructor(Server);
	YAxUnit.ExpectThat(HTTPConnection, "Default constructor without parameters")
		.HasType("DataProcessorObject.YAxHTTPConnection")
		.Property("SecureConnection").IsUndefined()
		.Property("UseOSAuthentication").IsFalse()
		.Property("Password").Equal("")
		.Property("User").Equal("")
		.Property("Port").Equal(80)
		.Property("Proxy").HasType("InternetProxy")
		.Property("Host").Equal(Server)
		.Property("Timeout").Equal(0);
	
	HTTPConnection = HTTPConnection().DefaultConstructor(Server, , , , Proxy, , SecureConnection);
	YAxUnit.ExpectThat(HTTPConnection, "Default constructor using a proxy and a secure connection")
		.HasType("DataProcessorObject.YAxHTTPConnection")
		.Property("SecureConnection").Equal(SecureConnection)
		.Property("UseOSAuthentication").IsFalse()
		.Property("Password").Equal("")
		.Property("User").Equal("")
		.Property("Port").Equal(443)
		.Property("Proxy").Equal(Proxy)
		.Property("Host").Equal(Server)
		.Property("Timeout").Equal(0);
	
	HTTPConnection = HTTPConnection().DefaultConstructor(
			Server, Port, User, Password, Proxy, Timeout, SecureConnection, UseOSAuthentication);
	YAxUnit.ExpectThat(HTTPConnection, "Default constructor with all the parameters filled")
		.HasType("DataProcessorObject.YAxHTTPConnection")
		.Property("SecureConnection").Equal(SecureConnection)
		.Property("UseOSAuthentication").Equal(UseOSAuthentication)
		.Property("Password").Equal(Password)
		.Property("User").Equal(User)
		.Property("Port").Equal(Port)
		.Property("Proxy").Equal(Proxy)
		.Property("Host").Equal(Server)
		.Property("Timeout").Equal(Timeout);
	
EndProcedure

#EndRegion

#EndRegion

#Region Private

Function HTTPConnection()
	
	Return YAxUnit.TestData().HTTPConnection();
	
EndFunction

#EndRegion
