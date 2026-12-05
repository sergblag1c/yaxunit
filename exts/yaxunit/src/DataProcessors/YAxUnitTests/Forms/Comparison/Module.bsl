//©///////////////////////////////////////////////////////////////////////////©//
//
//  Copyright 2021-2023 BIA-Technologies Limited Liability Company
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

#Region FormEventHandlers

&AtServer
Procedure OnCreateAtServer(Cancel, StandardProcessing)
	
	PageText = DataProcessors.YAxUnitTests.GetTemplate("ComparisonOld").GetText();
	
	PageText = StrReplace(PageText, "ExpectedText", Parameters.ExpectedValue);
	PageText = StrReplace(PageText, "ActualText", Parameters.ActualValue);
	
	PageAddress = PutToTempStorage(GetBinaryDataFromString(PageText), UUID);
	Script = StrTemplate("%1/%2", GetInfoBaseURL(), PageAddress);
	
EndProcedure

#EndRegion