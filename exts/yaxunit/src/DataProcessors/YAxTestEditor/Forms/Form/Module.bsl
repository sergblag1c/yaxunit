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

#Region Variables

&AtClient
Var TestRunParameters;

&AtClient
Var PendingMessage;

#EndRegion

#Region FormEventHandlers

&AtServer
Procedure OnCreateAtServer(Cancel, StandardProcessing)
	
	If YAxCommon.SafeModeEnabled() Then
		Raise "Disable the safe mode. The editor cannot work.";
	EndIf;
	
EndProcedure

&AtClient
Procedure OnOpen(Cancel)
	
	Try
		// GetTempFileName: EDT reports this global method as undefined in a web client context
		// for both spellings; the platform documentation confirms it is available there.
		Directory = GetTempFileName();
		YAxCommonInternal.UnpackTemplate("CommonTemplate.YAxMonacoEditor", Directory);
		EditorURL = YAxFiles.CombinePaths(Directory, "index.html");
	Except
		Raise "Failed to initialize the editor: " + ErrorDescription();
	EndTry;
	
	If TestRunParameters = Undefined Then
		TestRunParameters = YAxLaunchParametersInternal.DefaultTestParameters();
	EndIf;
	
EndProcedure

#EndRegion

#Region FormHeaderItemsEventHandlers

&AtClient
Procedure EditorURLOnClick(Item, EventData, StandardProcessing)

	Handler = New NotifyDescription("ProcessMessage", ThisObject);
	YAxReactiveClient.ProcessMessage(ThisObject, Items.EditorURL, EventData, StandardProcessing, Handler);
	
EndProcedure

#EndRegion

#Region Private

&AtClient
Procedure ProcessMessage(Message, Context) Export
	
	PendingMessage = Message;
	AttachIdleHandler("ProcessMessageAsync", 0.1, True);
	
EndProcedure

&AtClient
Procedure ProcessMessageAsync()
	
	If PendingMessage = Undefined Then
		Return;
	EndIf;
	Message = PendingMessage;
	PendingMessage = Undefined;
	
	If StrCompare(Message.EventName, "runTest") = 0 Then
		RunTests(Message);
	EndIf;
	
EndProcedure

// Runs the tests.
//
// Parameters:
//  Message - Structure - test run parameters:
//               * Value - Structure:
//               	* method - String - name of the method to run
//               	* module - String - module text
&AtClient
Procedure RunTests(Message)
	
	ShowUserNotification("Test run", , "Test execution started", PictureLib.YAxSubsystem);
	ModuleDescription = YAxRunnerInternalClient.TemporaryModuleDescription();
	ModuleDescription.ModuleName = "TestRunFromEditor";
	ModuleDescription.Text = Message.Value.module;
	ModuleDescription.ManagedClient = True;
	ModuleDescription.OrdinaryClient = False;
	ModuleDescription.Server = False;
	
	Handler = New NotifyDescription("AfterTestsExecution", ThisObject, Message);
	
	MethodName = Message.Value.method;
	If ValueIsFilled(MethodName) And StrCompare(MethodName, "ExecutableScenarios") <> 0 Then
		MethodNames = YAxCollections.ValueToArray(ModuleDescription.ModuleName + "." + MethodName);
	Else
		MethodNames = Undefined;
	EndIf;
	
	YAxRunnerInternalClient.RunTemporaryModuleTests(TestRunParameters, ModuleDescription, MethodNames, Handler);
	
EndProcedure

&AtClient
Procedure AfterTestsExecution(Result, Message) Export
	
	ShowUserNotification("Test run", , "Test execution finished", PictureLib.YAxSubsystem);
	Response = YAxExternalTestRunInternalClient.BuildReport(Result);
	YAxReactiveClient.SendResponse(Items.EditorURL, Message, Response);
	
EndProcedure

#EndRegion