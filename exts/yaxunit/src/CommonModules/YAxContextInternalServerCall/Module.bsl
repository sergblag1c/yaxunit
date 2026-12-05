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

Procedure InitializeContext(Val LaunchParameters, Val EngineOptions) Export
	
	Context = YAxContextInternal.ContextDescription(LaunchParameters, EngineOptions);
	StorageAddress = PutToTempStorage(Context, New UUID());
	CommonSettingsStorage.Save(ContextSettingsKey(), "StorageAddress", StorageAddress);
	
	RefreshReusableValues();
	
EndProcedure

Function ContextData() Export
	
	Address = ServerContextAddress();
	
	If IsTempStorageURL(Address) Then
		
		Return GetFromTempStorage(ServerContextAddress());
		
	EndIf;
	
EndFunction

// SetContextValue
// Sets a value of a nested context or of a nested context property
// 
// Parameters:
//  PropertyName - String - The name of the property or of the nested context
//  Value - Arbitrary - The new value of the property or of the nested context
Procedure SetContextValue(Val PropertyName, Val Value) Export
	
	YAxContextInternal.SetContextValue(PropertyName, Value);
	
EndProcedure

// InsertContextValue
// Sets a value of a nested context or of a nested context property
// 
// Parameters:
//  PropertyName - String - The name of the property or of the nested context
//  Values - Structure - The new value of the property or of the nested context (a Map is accepted as well)
Procedure InsertContextValue(Val PropertyName, Val Values) Export
	
	YAxContextInternal.InsertContextValue(PropertyName, Values, False);
	
EndProcedure

Function ContextValue(Val PropertyName) Export
	
	Return YAxContextInternal.ContextValue(PropertyName);
	
EndFunction

Function ContextSettingsKey() Export
	
	Return StrTemplate("YAx%1.Context", InfoBaseSessionNumber());
	
EndFunction

Function ServerContextAddress(Cache = True) Export
	
	If Cache Then
		
		Return YAxInternalReusable.ServerContextAddress();
		
	Else
		
		Return CommonSettingsStorage.Load(ContextSettingsKey(), "StorageAddress");
		
	EndIf;
	
EndFunction

Procedure DeleteContext() Export
	
	Address = ServerContextAddress();
	
	If IsTempStorageURL(Address) Then
		DeleteFromTempStorage(Address);
		SetPrivilegedMode(True);
		CommonSettingsStorage.Delete(ContextSettingsKey(), "StorageAddress", Undefined);
		SetPrivilegedMode(False);
		RefreshReusableValues();
	EndIf;
	
EndProcedure

#EndRegion
