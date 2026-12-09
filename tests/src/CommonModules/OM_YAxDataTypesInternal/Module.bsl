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
		.AddTest("IsSystemEnum")
			.WithParameters(Type("AccountingRecordType"), True)
			.WithParameters(Type("Date"), False)
			.WithParameters(Type("EnumRef.PushNotifications"), False)
		.AddTest("SystemEnumTypes")
		.AddTest("SystemEnumName")
			.WithParameters(Type("AccountingRecordType"), "AccountingRecordType")
		.AddTest("IsPrimitiveType")
			.WithParameters(Type("EnumRef.PushNotifications"), False)
			.WithParameters(Type("String"), True)
			.WithParameters(Type("Number"), True)
			.WithParameters(Type("Undefined"), False)
			.WithParameters(New TypeDescription("UUID"), True)
			.WithParameters(New TypeDescription("Number, Date"), True)
			.WithParameters(New TypeDescription("Number, EnumRef.PushNotifications, Date"), False)
		.AddTest("IsPrimitiveTypesCollection")
			.WithParameters(YAxCollections.ValueToArray(Type("String"), Type("Date")), True)
			.WithParameters(YAxCollections.ValueToArray(Type("String"), Type("Date"), Type("EnumRef.PushNotifications")), False)
		.AddTest("TypeId")
			.WithParameters("Date")
			.WithParameters("String")
			.WithParameters("Number")
			.WithParameters("Boolean")
			.WithParameters("Undefined")
			.WithParameters("Null")
			.WithParameters("UUID")
			.WithParameters("AccountingRecordType")
			.WithParameters("HTTPRequest")
			.WithParameters("SpreadsheetDocument")
			.WithParameters("ValueStorage")
			.WithParameters("EnumRef.PushNotifications")
		.AddServerTest("TypeId")
			.WithParameters("CatalogManager.Banks")
			.WithParameters("DataCompositionSchema")
			.WithParameters("HTTPServiceRequest")
			.WithParameters("XDTODataObject")
			.WithParameters("MetadataObject")
		.AddTest("AnyRefTypeDescription");
	
EndProcedure

Procedure IsSystemEnum(ValueType, ExpectedResult) Export
	
	YAxUnit.ExpectThat(YAxDataTypesInternal.IsSystemEnum(ValueType))
		.Equal(ExpectedResult);
EndProcedure

Procedure SystemEnumTypes() Export
	
	YAxUnit.ExpectThat(YAxDataTypesInternal.SystemEnumTypes())
		.HasType("TypeDescription")
		.What(YAxDataTypesInternal.SystemEnumTypes().Types())
		.Contains(Type("AccountingRecordType"))
		.Contains(Type("AccumulationRegisterAggregateUse"));
	
EndProcedure

Procedure SystemEnumName(ValueType, ExpectedResult) Export
	
	YAxUnit.ExpectThat(YAxDataTypesInternal.SystemEnumName(ValueType))
		.Equal(ExpectedResult);
	
EndProcedure

Procedure IsPrimitiveType(ValueType, ExpectedResult) Export
	
	YAxUnit.ExpectThat(YAxDataTypesInternal.IsPrimitiveType(ValueType))
		.Equal(ExpectedResult);
	
EndProcedure

Procedure IsPrimitiveTypesCollection(ValueType, ExpectedResult) Export
	
	YAxUnit.ExpectThat(YAxDataTypesInternal.IsPrimitiveTypesCollection(ValueType))
		.Equal(ExpectedResult);
	
EndProcedure

Procedure TypeId(TypeName) Export
	
	ValueType = Type(TypeName);
	Result = YAxDataTypesInternal.TypeId(Type(TypeName));
	YAxUnit.ExpectThat(Result)
		.Filled();
	
	YAxUnit.ExpectThat(Type(Result))
		.Equal(ValueType);
	
EndProcedure

Procedure AnyRefTypeDescription() Export
	
	AnyRef = YAxDataTypesInternal.AnyRefTypeDescription();
	
	YAxUnit.ExpectThat(AnyRef)
		.HasType("TypeDescription")
		.What(AnyRef.ContainsType(Type("CatalogRef.Banks")), "Contains a type from the configuration");
	
EndProcedure

#EndRegion
