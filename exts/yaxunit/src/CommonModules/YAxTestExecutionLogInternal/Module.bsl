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

#Region Internal

Procedure AddMessage(Text) Export
	
	AddEntry("[INF] " + Text);
	
EndProcedure

Procedure AddError(Text) Export
	
	AddEntry("[ERR] " + Text);
	
EndProcedure

Procedure AddWarning(Text) Export
	
	AddEntry("[WRN] " + Text);
	
EndProcedure

Function Entries() Export
	
	If YAxUnit.TestContext() = Undefined Then
		Return Undefined;
	EndIf;
	
	Log = YAxCollections.StructureValue(YAxUnit.TestContext(), "Log");
#If Server Then
	Return Log;
#Else
	ServerContext = YAxContextInternal.TestContext(True);
	ServerLog = YAxCollections.StructureValue(ServerContext, "Log");
	
	If Log = Undefined Then
		Log = ServerLog;
	ElsIf ServerLog <> Undefined Then
		YAxCollections.AppendArray(Log, ServerLog);
	EndIf;
#EndIf
	
	Return Log;
	
EndFunction

#EndRegion

#Region Private

Procedure AddEntry(Text)
	
	If YAxUnit.TestContext() = Undefined Then
		Return;
	EndIf;
	
	LogEntries = Undefined;
	
	If NOT YAxUnit.TestContext().Property("Log", LogEntries) Then
		LogEntries = New Array();
		YAxUnit.TestContext().Insert("Log", LogEntries);
	EndIf;
	
	LogEntries.Add(Text);
	
EndProcedure

#EndRegion
