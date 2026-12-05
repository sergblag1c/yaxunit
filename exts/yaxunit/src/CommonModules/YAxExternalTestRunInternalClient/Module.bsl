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

// NOTE ON STRING-DISPATCHED NAMES.
// Four procedures are subscribed to the platform web socket client by name
// (YAxCollections.ValueToArray("ServerConnectionOpenHandler", "ServerConnectionMessageHandler",
// "ServerConnectionErrorHandler", "ServerConnectionCloseHandler")), and three more are targets of
// NotifyDescription ("WebSocketConnectionProcessing", "MessageReceivingProcessing", "MessageSendingProcessing").
// No static check validates those pairs, so the procedure names and the string literals must be changed together.

#Region Internal

Procedure ConnectToServer(ConnectionParams) Export
	
	Port = YAxCollections.StructureValue(ConnectionParams, "port", 0);
	ClientKey = YAxCollections.StructureValue(ConnectionParams, "key", Undefined);
	Transport = YAxCollections.StructureValue(ConnectionParams, "transport", 0);
	
	If StrCompare(Transport, "ws") <> 0 Then
		Raise "Unknown interaction transport (`rpc.transport`) with 1C:EDT. Only `ws` is supported";
	EndIf;
	
	If NOT ValueIsFilled(Port) Then
		Raise "Port (`rpc.port`) for connecting to 1C:EDT is not specified";
	EndIf;
	
	If NOT ValueIsFilled(ClientKey) Then
		Raise "Client key (`rpc.key`) for connecting to 1C:EDT is not specified";
	EndIf;
	
	ServerAddress = StrTemplate("ws://localhost:%1", YAxCommon.NumberToString(Port));
	YAxExternalServiceConnectionParams = New Structure("ClientKey, ServerAddress, Connection", ClientKey, ServerAddress);
	YAxExternalServiceConnectionParams.Insert("ErrorCounter", 0);
	
	If UsesPlatformWebSocketClient() Then
		ConnectPlatformWebSocketClient(ServerAddress);
	Else
		ConnectVKWebSocketClient(ServerAddress);
	EndIf;
	
EndProcedure

Procedure NotifyReportSaved(FileName) Export
	
	Connection = CurrentConnection();
	
	If Connection = Undefined Then
		Return;
	EndIf;
	
	SendProtocolMessage(Connection, "reportFile", New Structure("reportFile", FileName));
	
EndProcedure

Procedure WebSocketConnectionProcessing(CallResult, CallParams, Connection) Export
	
	StoreConnection(Connection);
	
	ServerConnectionOpenHandler(Connection);
	DeferredProcessingDelay = 0.2;
	YAxAsyncProcessingInternalClient.DeferredCall("YAxWebSocketPolling", DeferredProcessingDelay);
	
EndProcedure

// Polls the messages of the VK web socket client.
// Dispatched by name from YAxRunnerInternalGlobal through DeferredCall("YAxWebSocketPolling").
Procedure PollVKWebSocketMessages() Export
	
	Connection = CurrentConnection();
	
	If Connection = Undefined Then
		Return;
	EndIf;
	
	Try
		Handler = New NotifyDescription("MessageReceivingProcessing", YAxExternalTestRunInternalClient, Connection);
		MessageReadTimeout = 100;
		Connection.НачатьВызовПолучитьСообщение(Handler, MessageReadTimeout);
	Except
		HandleConnectionError(ErrorInfo());
	EndTry;
	
EndProcedure

Procedure MessageReceivingProcessing(CallResult, CallParams, Connection) Export
	
	If ValueIsFilled(CallResult) Then
		ServerConnectionMessageHandler(Connection, CallResult);
	EndIf;
	
	YAxAsyncProcessingInternalClient.DeferredCall("YAxWebSocketPolling", 1);
	
EndProcedure

Procedure MessageSendingProcessing(CallResult, CallParams, Connection) Export
	
	If NOT CallResult Then
		HandleConnectionError(ErrorInfo(), True);
	EndIf;
	
EndProcedure

Procedure ServerConnectionOpenHandler(Connection) Export
	
	ShowNotification("Connected");
	
	SendProtocolMessage(Connection, "hello", New Structure("protocolVersion, key", "1.0.0", YAxExternalServiceConnectionParams.ClientKey));
	
EndProcedure

Procedure ServerConnectionMessageHandler(Connection, MessageText) Export
	
	ShowNotification("Message received: " + MessageText);
	
	ParsedMessage = YAxCommon.ValueFromJSON(MessageText);
	
	IncomingType = ParsedMessage.type;
	
	If StrCompare(IncomingType, "runTest") = 0 Then
		RunTest(ParsedMessage, Connection);
	EndIf;
	
EndProcedure

Procedure ServerConnectionErrorHandler(Connection, ErrorCode, Description) Export
	
	ShowNotification(StrTemplate("Error with code %1. %2", ErrorCode, Description));
	
EndProcedure

Procedure ServerConnectionCloseHandler(Connection, CloseCode) Export
	
	ShowNotification("Connection closed");
	
EndProcedure

// Completion handler of a temporary module test run.
// Its name matches the "AfterTestsExecution" event, so it stays Russian until the event-name pass.
//
// Parameters:
//  Result - Structure - Test run result
//  AdditionalParams - Structure - Additional parameters: the connection and the message identifier
//
Procedure AfterTestsExecution(Result, AdditionalParams) Export
	
	SendProtocolMessage(CurrentConnection(), "report", BuildReport(Result), AdditionalParams.id);
	
EndProcedure

Function BuildReport(Result) Export
	
	ResultList = New Array;
	
	SetNumber = 1;
	For Each TestSet In Result[0].TestSets Do
		
		ResultList.Add(YAxReportJUnitInternalClient.DescribeSuite(Undefined, TestSet, SetNumber));
		SetNumber = SetNumber + 1;
		
	EndDo;
	
	Return ResultList;
	
EndFunction

#EndRegion

#Region Private

Procedure ConnectVKWebSocketClient(ServerAddress)
	
	// The component https://github.com/dlyubanevich/websocket1c is used to connect
	// Author - Dmitry Lyubanevich
	Connection = YAxComponents.CreateComponent(YAxComponents.WebSocketComponentDescription());
	
	Handler = New NotifyDescription("WebSocketConnectionProcessing", YAxExternalTestRunInternalClient, Connection);
	Try
		Connection.НачатьВызовПодключиться(Handler, ServerAddress);
	Except
		HandleConnectionError(ErrorInfo());
	EndTry;
	
EndProcedure

Procedure SendVKWebSocketMessage(Connection, MessageText)
	
	Handler = New NotifyDescription("MessageSendingProcessing", YAxExternalTestRunInternalClient, Connection);
	Connection.НачатьВызовОтправитьСообщение(Handler, MessageText);
	
EndProcedure

Procedure ConnectPlatformWebSocketClient(ServerAddress)
	
	//@skip-check bsl-legacy-check-string-literal
	Handlers = New (Type("WebSocketClientConnectionHandlers"), YAxCollections.ValueToArray("ServerConnectionOpenHandler",
		"ServerConnectionMessageHandler",
		"ServerConnectionErrorHandler",
		"ServerConnectionCloseHandler",
		ThisObject));
	
	ConnectionManager = YAxMethodsInternal.EvaluateSafely("WebSocketClientConnection");
	Connection = ConnectionManager.OpenConnection("yaxunit-rpc", ServerAddress, Handlers);
	
	StoreConnection(Connection);
	
EndProcedure

Procedure SendProtocolMessage(Connection, MessageType, Data, Identifier = 0)
	
	MessagePayload = NewProtocolMessage(MessageType, Data, Identifier);
	MessageText = YAxCommon.JSONString(MessagePayload, False, True);
	
	Try
		If UsesPlatformWebSocketClient() Then
			Connection.SendMessage(MessageText);
		Else
			SendVKWebSocketMessage(Connection, MessageText);
		EndIf;
	Except
		HandleConnectionError(ErrorInfo());
	EndTry;
	
EndProcedure

Function NewProtocolMessage(MessageType, Data, Identifier = 0)
	
	Return New Structure("type, data, id", MessageType, Data, Identifier);
	
EndFunction

Procedure RunTest(MessageData, Connection)
	
	TestData = MessageData.data;
	ModuleDescription = YAxRunnerInternalClient.TemporaryModuleDescription();
	ModuleDescription.Text = TestData.module;
	ModuleDescription.ModuleName = TestData.moduleName;
	ModuleDescription.ManagedClient = TestData.client;
	ModuleDescription.OrdinaryClient = TestData.ordinaryClient;
	ModuleDescription.Server = TestData.server;
	
	CompletionHandler = New NotifyDescription("AfterTestsExecution", ThisObject, New Structure("Connection, id", Connection, MessageData.id));
	YAxRunnerInternalClient.RunTemporaryModuleTests(YAxLaunchParametersInternal.DefaultTestParameters(),
																ModuleDescription,
																TestData.methods,
																CompletionHandler);
	
EndProcedure

Procedure ShowNotification(MessageText)
	
	ShowUserNotification("WebSocket connection", , MessageText);
	YAxLogging.Info("WebSocket connection: " + MessageText);
	
EndProcedure

Procedure StoreConnection(Connection)
	
	YAxExternalServiceConnectionParams.Connection = Connection;
	
EndProcedure

Function CurrentConnection()
	
	If YAxExternalServiceConnectionParams <> Undefined Then
		Return YAxCollections.StructureValue(YAxExternalServiceConnectionParams, "Connection");
	Else
		Return Undefined;
	EndIf;
	
EndFunction

Procedure HandleConnectionError(Error = Undefined, IsCritical = False)
	
	If YAxExternalServiceConnectionParams = Undefined Then
		Return;
	EndIf;
	
	YAxExternalServiceConnectionParams.ErrorCounter = YAxExternalServiceConnectionParams.ErrorCounter + 1;
	
	If IsCritical Or YAxExternalServiceConnectionParams.ErrorCounter > 5 Then
		ShowNotification("Web socket error: " + BriefErrorDescription(Error));
		YAxExternalServiceConnectionParams.Connection = Undefined;
	EndIf;
	
EndProcedure

Function UsesPlatformWebSocketClient()
	
	Return YAxEnvironment.PlatformVersionGreaterOrEqual("8.3.27");
	
EndFunction

#EndRegion
