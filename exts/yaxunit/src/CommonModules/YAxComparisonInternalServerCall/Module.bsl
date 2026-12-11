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

Function SpreadsheetDocumentsEqual(Val ActualSpreadsheetDocument, Val ExpectedSpreadsheetDocument, Val ComparisonParameters) Export
	
	Return YAxComparisonInternalServer.SpreadsheetDocumentsEqual(ActualSpreadsheetDocument, ExpectedSpreadsheetDocument, ComparisonParameters);
	
EndFunction

Function SpreadsheetDocumentDifferences(Val ActualSpreadsheetDocument, Val ExpectedSpreadsheetDocument, Val ComparisonParameters) Export
	
	Return YAxComparisonInternalServer.SpreadsheetDocumentDifferences(ActualSpreadsheetDocument, ExpectedSpreadsheetDocument, ComparisonParameters);
	
EndFunction

// Checks whether the string contains a substring matching the regular expression
// 
// Parameters:
//  CheckedString - Arbitrary - The checked value, it is cast to String
//  RegularExpression - String - The regular expression
// 
// Returns:
//  Boolean - True if a substring matching the pattern is found
Function MatchesPattern(Val CheckedString, Val RegularExpression) Export
	
	Return YAxComparisonInternalServer.MatchesPattern(CheckedString, RegularExpression);
	
EndFunction

#EndRegion
