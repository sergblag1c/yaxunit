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

#Region Public

// Outputs a debug message
//
// Parameters:
//  MessageText - String - Message
Procedure Debug(MessageText) Export
	
	YAxLoggingInternal.Write("DBG", MessageText, 0);
	
EndProcedure

// Outputs an informational message
//
// Parameters:
//  MessageText - String - Message
Procedure Info(MessageText) Export
	
	YAxLoggingInternal.Write("INF", MessageText, 10);
	
EndProcedure

// Outputs a warning
//
// Parameters:
//  MessageText - String - Message
Procedure Warning(MessageText) Export
	
	YAxLoggingInternal.Write("WRN", MessageText, 20);
	
EndProcedure

// Outputs an error message
//
// Parameters:
//  MessageText - String - Message
//  ErrorDetails - ErrorInfo
Procedure Error(Val MessageText, ErrorDetails = Undefined) Export
	
	MessageText = YAxErrorRegistration.ErrorPresentation(MessageText, ErrorDetails);
	YAxLoggingInternal.Write("ERR", MessageText, 99);
	
EndProcedure

// Returns whether logging is enabled.
// 
// Returns:
//  Boolean - Enabled
Function Enabled() Export
	
	Return YAxLoggingInternal.LoggingEnabled();
	
EndFunction

#EndRegion

#Region Internal

Function LogLevels() Export
	
	Return New FixedStructure("Debug, Info, Warning, Error", "debug", "info", "warning", "error");
	
EndFunction

#EndRegion
