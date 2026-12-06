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

YAxTests
	.AddServerTest("CompileExternalDataProcessor_Server")
	.AddClientTest("CompileExternalDataProcessor_Client");

EndProcedure

#If Server Then
Procedure CompileExternalDataProcessor_Server() Export

Value = YAxUnit.TestData().RandomString();
Algorithm = StrTemplate("Var Requisite Export;
						|Requisite = ""%1"";", Value);
Data = YAxExternalDataProcessorsInternalServer.CompileExternalDataProcessor(Algorithm);

YAxUnit.ExpectThat(Data)
	.Filled();
	
Processor = CreateDataProcessor(Data);

YAxUnit.ExpectThat(Processor)
	.Property("Requisite")
		.Equal(Value);

EndProcedure
#EndIf

#If Client Then
Procedure CompileExternalDataProcessor_Client() Export

Value = YAxUnit.TestData().RandomString();
Algorithm = StrTemplate("&AtClient Var Requisite Export;
						|Requisite = ""%1"";", Value);
ProcessorName = YAxExternalDataProcessorsInternalServer.CompileAndAttachExternalDataProcessor(, Algorithm, Algorithm);

YAxUnit.ExpectThat(ProcessorName)
	.Filled();
	
Form = GetForm(StrTemplate("ExternalDataProcessor.%1.Form", ProcessorName));

YAxUnit.ExpectThat(Form)
	.Property("Requisite")
		.Equal(Value);

EndProcedure
#EndIf

#EndRegion

#Region Private

#If Server Then
Function CreateDataProcessor(Data)

ProcessorName = ExternalDataProcessors.Connect(PutToTempStorage(Data));

Return ExternalDataProcessors.Create(ProcessorName);

EndFunction
#EndIf

#EndRegion
