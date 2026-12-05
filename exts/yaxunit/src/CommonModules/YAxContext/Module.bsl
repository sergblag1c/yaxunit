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

// ContextValue
//  Returns a value of a nested context or of a nested context property
// Parameters:
//  PropertyName - String - The name of the property or of the nested context
// Returns:
//  - Structure - The value of the property or of the nested context
// 	- Undefined
Function ContextValue(PropertyName) Export
	
	Return YAxContextInternal.ContextValue(PropertyName);
	
EndFunction

// SetContextValue
// Sets a value of a nested context or of a nested context property
// 
// Parameters:
//  PropertyName - String - The name of the property or of the nested context
//  Value - Arbitrary - The new value of the property or of the nested context
Procedure SetContextValue(PropertyName, Value) Export
	
	YAxContextInternal.SetContextValue(PropertyName, Value);
	
EndProcedure

// Engine parameters.
// 
// Returns:
//  see YAxFactory.EngineOptions
Function EngineOptions() Export
	
	Return YAxContextInternal.EngineOptions();
	
EndFunction

#EndRegion
