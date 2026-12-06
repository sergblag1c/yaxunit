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

&Around("SaveChanges")
Function Around_SaveChanges(ProcessedItems) Export

	MethodParameters = YAxCollections.ValueToArray(ProcessedItems);

	CancelExecution = False;
	Result = MockitoInterception.CallAnalysis(Catalogs.Meetings, "SaveChanges", MethodParameters, CancelExecution);

	If Not CancelExecution Then
		Return ProceedWithCall(ProcessedItems);
	Else
		Return Result;
	EndIf;

EndFunction

&Around("FillObject")
Procedure Around_FillObject(Object, ProcessedItem) Export

	MethodParameters = YAxCollections.ValueToArray(Object, ProcessedItem);

	CancelExecution = False;
	MockitoInterception.CallAnalysis(Catalogs.Meetings, "FillObject", MethodParameters, CancelExecution);

	If Not CancelExecution Then
		ProceedWithCall(Object, ProcessedItem);
	EndIf;

EndProcedure
