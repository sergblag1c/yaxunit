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

// Adds an explanation of the occurred error, which will be added to the report.
// Used before raising an exception to add useful information about the error without breaking the stack.
// 
// Parameters:
//  Explanation - String - Explanation
Procedure AddErrorExplanation(Explanation) Export
	
	YAxErrorRegistrationInternal.AddErrorExplanation(Explanation);
	
EndProcedure

// Forms an error message.
// 
// Parameters:
//  Description - String - Error text prefix
//  Error - String, ErrorInfo - Error
// 
// Returns:
//  String
Function ErrorPresentation(Description, Error = Undefined) Export
	
	Return YAxErrorRegistrationInternal.ErrorPresentation(Description, Error);
	
EndFunction

#EndRegion
