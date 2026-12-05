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

Function CreateRecord(Val Manager, Val Data, Val WriteParameters, Val ReturnObject) Export
	
	Return YAxTestDataInternalServer.CreateRecord(Manager, Data, WriteParameters, ReturnObject);
	
EndFunction

Procedure WriteRegistrarMovements(Val Registrar, Val Data, Val Manager, Val WriteParameters) Export
	
	YAxTestDataInternalServer.WriteRegistrarMovements(Registrar, Data, Manager, WriteParameters);
	
EndProcedure

Function NewObject(Val Manager, Val Data, Val AdditionalProperties, Val RefUUID) Export
	
	Return YAxTestDataInternalServer.NewObject(Manager, Data, AdditionalProperties, RefUUID);
	
EndFunction

Procedure Delete(Val Refs, Val Privileged) Export
	
	YAxTestDataInternalServer.Delete(Refs, Privileged);
	
EndProcedure

Function FakeInfobaseValue(Val ValueType, Val FillAttributes) Export
	
	Return YAxTestDataInternalServer.FakeInfobaseValue(ValueType, FillAttributes);
	
EndFunction

Function LoadFromTemplate(Val Template,
						Val TypeDescriptions,
						ValueCache,
						Val ReplacementValues,
						Val FillParameters,
						Val ValueTable) Export
	
	Return YAxTestDataInternalServer.LoadFromTemplate(Template,
														TypeDescriptions,
														ValueCache,
														ReplacementValues,
														FillParameters,
														ValueTable);
	
EndFunction

Procedure LoadMovementsFromTemplate(Val Document,
									Val RegisterName,
									Val Template,
									Val CommonAttributes,
									TemplateLoadParameters) Export
	
	YAxTestDataInternalServer.LoadMovementsFromTemplate(Document,
														RegisterName,
														Template,
														CommonAttributes,
														TemplateLoadParameters);
	
EndProcedure

Procedure LoadFromTemplateIntoTable(Val TableName,
									Val Template,
									Val CommonAttributes,
									TemplateLoadParameters) Export
	
	YAxTestDataInternalServer.LoadFromTemplateIntoTable(TableName,
														Template,
														CommonAttributes,
														TemplateLoadParameters);
	
EndProcedure

Function RandomEnumValue(Val Enum) Export
	
	Return YAxTestDataInternalServer.RandomEnumValue(Enum);
	
EndFunction

Function RandomPredefinedValue(Val Manager, Val Filter) Export
	
	Return YAxTestDataInternalServer.RandomPredefinedValue(Manager, Filter);
	
EndFunction

Procedure SetAttributeValues(Val RefValue, Val AttributeValues, Val WriteParameters) Export
	
	YAxTestDataInternalServer.SetAttributeValues(RefValue, AttributeValues, WriteParameters);
	
EndProcedure

Procedure SetBackgroundLock(Val Lock, Val Duration) Export
	
	YAxTestDataInternalServer.SetBackgroundLock(Lock, Duration);
	
EndProcedure

Function FakeValues(Val Attributes, Val FillAttributes) Export
	
	Return YAxTestDataInternal.FakeValues(Attributes, FillAttributes);
	
EndFunction

// see YAxTestData.RefByAttribute
//
// Parameters:
//  ObjectMetadata - Arbitrary - Metadata object to search the reference for
//  AttributeName - String - Name of the attribute to search by
//  AttributeValue - Arbitrary - Value of the attribute to search by
//
// Returns:
//  Arbitrary - Found reference
Function RefByAttribute(Val ObjectMetadata, Val AttributeName, Val AttributeValue) Export
	Return YAxTestDataInternalServer.RefByAttribute(ObjectMetadata, AttributeName, AttributeValue);
EndFunction

// see YAxTestData.Ref
//
// Parameters:
//  ObjectMetadata - Arbitrary - Metadata object to get the reference for
//  Value - Arbitrary - Reference value or key
//  Filters - Structure - Additional selection filters
//
// Returns:
//  Arbitrary - Found reference
Function Ref(Val ObjectMetadata, Val Value, Val Filters = Undefined) Export
	Return YAxTestDataInternalServer.Ref(ObjectMetadata, Value, Filters);
EndFunction

#EndRegion
