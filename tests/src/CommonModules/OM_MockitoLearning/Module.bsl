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

#Region Internal

Procedure ExecutableScenarios() Export
	
	YAxTests.Tag("Mocking")
		.AddTest("ThrowException")
		.AddServerTest("InterceptedObjectTypesFormation");
	
EndProcedure

Procedure ThrowException() Export
	
	Address = "service.com";
	
	Mockito.Train(Integration)
		.When("ExecuteRequest")
		.ThenThrow("Invalid call parameters")
		.When(Integration.ExecuteRequest(Address, Mockito.AnyParameter(), Mockito.AnyParameter()))
		.ThenReturn(1)
		.Run();
		
	YAxUnit.ExpectThat(Integration)
		.Method("ExecuteRequest", Mockito.ParameterArray(Address, 1))
		.DoesNotThrowException()
		.Method("ExecuteRequest", Mockito.ParameterArray(1, 1))
		.ThrowsException("Invalid call parameters");
	
EndProcedure

#If Server Then
Procedure InterceptedObjectTypesFormation() Export
	
	Mockito.Train(DataProcessors.AdministrativeService);
	
	YAxUnit.ExpectThat(MockitoInternal.Settings(), "Data processor manager") // Check of the built settings
		.Property("Interception").HasProperty(DataProcessors.AdministrativeService)
		.Property("InterceptedObjectTypes")
			.HasLength(2)
			.HasProperty(Type("DataProcessorManager.AdministrativeService"))
			.HasProperty(Type("DataProcessorObject.AdministrativeService"));
	
	Mockito.Reset();
	Mockito.Train(Catalogs.Banks.EmptyRef());
	
	YAxUnit.ExpectThat(MockitoInternal.Settings(), "Reference") // Check of the built settings
		.Property("Interception").HasProperty(Catalogs.Banks.EmptyRef())
		.Property("InterceptedObjectTypes")
			.HasLength(2)
			.HasProperty(Type("CatalogRef.Banks"))
			.HasProperty(Type("CatalogObject.Banks"));
	
	Mockito.Reset();
	Mockito.Train(AccumulationRegisters.Settlements);
	
	YAxUnit.ExpectThat(MockitoInternal.Settings(), "Register") // Check of the built settings
		.Property("Interception").HasProperty(AccumulationRegisters.Settlements)
		.Property("InterceptedObjectTypes")
			.HasLength(2)
			.HasProperty(Type("AccumulationRegisterRecordSet.Settlements"))
			.HasProperty(Type("AccumulationRegisterManager.Settlements"));
	
EndProcedure
#EndIf

#EndRegion
