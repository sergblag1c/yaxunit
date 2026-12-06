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

Function TypePresentation(Type) Export
	
#If WebClient Then
	Raise YAxExceptions.MethodNotAvailable("YAxDataTypesInternal.TypePresentation");
#Else
	Return TypeId(Type);
#EndIf
	
EndFunction

Function TypeId(Type) Export
	
#If WebClient Then
	Raise YAxExceptions.MethodNotAvailable("YAxDataTypesInternal.TypePresentation");
#Else
	YAxChecksInternal.CheckParameterType(Type, Type("Type"), "YAxDataTypesInternal.TypeId", "Type");
	
	If Type = Type("Date") Then
		TypeId = "date";
	ElsIf Type = Type("Number") Then
		TypeId = "number";
	Else
		//@skip-check Undefined variable
		TypeNameWithNamespace = XDTOSerializer.WriteXDTO(Type).LexicalValue;
		TypeId = StrSplit(TypeNameWithNamespace, "}")[1];
	EndIf;
	
	Return TypeId;
#EndIf
	
EndFunction

Function TypeById(TypeId) Export
	
#If WebClient Then
	Raise YAxExceptions.MethodNotAvailable("YAxDataTypesInternal.TypePresentation");
#Else
	Return Type(TypeId);
#EndIf
	
EndFunction

Function IsRefType(Type) Export
	
	Return Type <> Undefined And AnyRefTypeDescription().ContainsType(Type);
	
EndFunction

Function ContainsRefType(TypeDescription) Export
	
	For Each Type In TypeDescription.Types() Do
		If AnyRefTypeDescription().ContainsType(Type) Then
			Return True;
		EndIf;
	EndDo;
	
	Return False;
	
EndFunction

Function IsManager(ValueType) Export
	
	TypePresentation = TypePresentation(ValueType);
	Return StrFind(TypePresentation, "Manager.") > 0;
	
EndFunction

Function IsRecordManager(ValueType) Export
	
	TypePresentation = TypePresentation(ValueType);
	Return StrFind(TypePresentation, "RecordManager.") > 0;
	
EndFunction

Function IsObjectType(ValueType) Export
	
	TypePresentation = TypePresentation(ValueType);
	Return StrFind(TypePresentation, "Object.") > 0;
	
EndFunction

Function IsRecordSetType(ValueType) Export
	
	TypePresentation = TypePresentation(ValueType);
	Return StrFind(TypePresentation, "RecordSet.") > 0;
	
EndFunction

Function IsDataProcessorOrReportObjectType(ValueType) Export
	
	TypePresentation = TypePresentation(ValueType);
	Return StrStartsWith(TypePresentation, "DataProcessorObject.") Or StrStartsWith(TypePresentation, "ReportObject.");
	
EndFunction

Function IsManagerType(ValueType) Export
	
	TypePresentation = TypePresentation(ValueType);
	Return StrFind(TypePresentation, "Manager.") > 0;
	
EndFunction

Function RefObjectType(RefType) Export
	
#If WebClient Then
	Raise YAxExceptions.MethodNotAvailable("YAxDataTypesInternal.RefObjectType");
#Else
	XMLType = XDTOSerializer.XMLType(RefType);
	TypeName = StrReplace(XMLType.TypeName, "Ref.", "Object.");
	
	Return XDTOSerializer.FromXMLType(TypeName, XMLType.NamespaceURI);
#EndIf
	
EndFunction

Function IsEnumType(ValueType) Export
	
	TypePresentation = TypePresentation(ValueType);
	Return StrStartsWith(TypePresentation, "EnumRef.");
	
EndFunction

Function AnyRefTypeDescription(Cache = True) Export
	
	If Cache Then
		Return YAxInternalReusable.AnyRefTypeDescription();
	EndIf;
	
#If WebClient Or ThinClient Then
	Parameters = New Array(1);
	Parameters[0] = False;
	Return YAxMethodsInternal.CallConfigurationFunctionOnServer("YAxDataTypesInternal", "AnyRefTypeDescription", Parameters);
#Else
	
	If YAxEnvironment.PlatformVersionLess("8.3.11") Or YAxEnvironment.PlatformVersionGreaterOrEqual("8.3.20.1549") Then
		// Before 8.3.11 there was no way to add custom reference objects
		// Since 8.3.20.1549 AnyRef includes types from extensions
		Result = AnyRef();
		// An alternative for platform versions after 8.3.13 - extending AnyRef with types from configuration extensions
		// (see YAxMetadataInternalServerCall.ExtensionReferenceTypes) - rejected:
		// two orders of magnitude slower, 4.485 sec versus 0.040 sec on the project configuration (100 iterations, on one machine).
	Else
		Result = YAxMetadataInternalServerCall.AnyReferenceTypeDescriptionByMetadata();
	EndIf;
	
	Return Result;
#EndIf
	
EndFunction

#Region SystemEnums

Function IsSystemEnum(Type) Export
	
	Return SystemEnumTypes().ContainsType(Type);
	
EndFunction

Function SystemEnumTypes() Export
	
	Names = New Array;
	Names.Add("AccountingRecordType");
	Names.Add("AccumulationRecordType");
	Names.Add("CalculationRegisterPeriodType");
	Names.Add("AccountType");
	Names.Add("BusinessProcessRoutePointType");
	Names.Add("FoldersAndItemsUse");
	Names.Add("SliceUse");
	Names.Add("PostingModeUse");
	Names.Add("AutoTimeMode");
	Names.Add("DocumentWriteMode");
	Names.Add("DocumentPostingMode");
	Names.Add("AccumulationRegisterAggregatePeriodicity");
	Names.Add("AccumulationRegisterAggregateUse");
	
	Return New TypeDescription(StrConcat(Names, ","));
	
EndFunction

Function SystemEnumName(Type) Export
	
	Return String(Type);
	
EndFunction

Function IsPrimitiveTypesCollection(Types) Export
	
	For Each Type In Types Do
		
		If Not IsPrimitiveType(Type) Then
			Return False;
		EndIf;
		
	EndDo;
	
	Return True;
	
EndFunction

Function IsPrimitiveType(Type) Export
	
	PrimitiveTypes = YAxInternalReusable.PrimitiveTypes();
	
	ParameterType = TypeOf(Type);
	
	If ParameterType = Type("Type") Then
		Return PrimitiveTypes.Find(Type) <> Undefined;
	EndIf;
	
	For Each Type In Type.Types() Do
		
		If PrimitiveTypes.Find(Type) = Undefined Then
			Return False;
		EndIf;
		
	EndDo;
	
	Return True;
	
EndFunction

#EndRegion

Function IsStructure(ValueType) Export
	
	Return ValueType = Type("Structure")
		Or ValueType = Type("FixedStructure");
	
EndFunction

Function IsArray(ValueType) Export
	
	Return ValueType = Type("Array")
		Or ValueType = Type("FixedArray");
	
EndFunction

Function IsMap(ValueType) Export
	
	Return ValueType = Type("Map")
		Or ValueType = Type("FixedMap");
	
EndFunction

Function IsKeyValue(ValueType) Export
	
	Return ValueType = Type("Structure")
		Or ValueType = Type("FixedStructure")
		Or ValueType = Type("Map")
		Or ValueType = Type("FixedMap");
	
EndFunction

Function NewRefType(ObjectMetadata) Export
	
	TypeKind = "Ref";
	Return NewType(ObjectMetadata, TypeKind);
	
EndFunction

Function NewManagerType(ObjectMetadata) Export
	
	TypeKind = "Manager";
	Return NewType(ObjectMetadata, TypeKind);
	
EndFunction

Function NewObjectType(ObjectMetadata) Export
	
	TypeKind = "Object";
	Return NewType(ObjectMetadata, TypeKind);
	
EndFunction

Function NewRecordSetType(ObjectMetadata) Export
	
	TypeKind = "RecordSet";
	Return NewType(ObjectMetadata, TypeKind);
	
EndFunction

Function NewType(ObjectMetadata, TypeKind = "Ref") Export
	
	If YAxMetadataInternalClientServer.IsMetadataObjectDescription(ObjectMetadata) Then
		TypeName = StrTemplate("%1%2.%3", ObjectMetadata.TypeDescription.Name, TypeKind, ObjectMetadata.Name);
	Else
		TypeName = StrReplace(ObjectMetadata.FullName(), ".", TypeKind + ".");
	EndIf;
	
	Return Type(TypeName);
	
EndFunction

#If Not WebClient Then
Function AnyRef() Export
	
	XMLReader = New XMLReader;
	XMLReader.SetString(
	"<TypeDescription xmlns=""http://v8.1c.ru/8.1/data/core"">
	|      <TypeSet xmlns:cc=""http://v8.1c.ru/8.1/data/enterprise/current-config"">cc:AnyRef</TypeSet>
	|</TypeDescription>");
	Return XDTOSerializer.ReadXML(XMLReader);
	
EndFunction
#EndIf

#EndRegion
