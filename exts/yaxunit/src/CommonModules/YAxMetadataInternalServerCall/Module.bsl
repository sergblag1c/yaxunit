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

#Region Extensions

// Reads the metadata of the common modules that may contain tests.
//
// Returns:
//  Array of Arbitrary - module descriptions, see YAxFactory.ModuleMetadataDescription
Function ExtensionModules() Export
	
	SetPrivilegedMode(True);
	
	ModuleMetadataList = New Array;
	
	For Each Module In Metadata.CommonModules Do
		
		If Module.ConfigurationExtension() <> Undefined Then
			
			ModuleMetadata = ModuleMetadata(Module);
			ModuleMetadataList.Add(ModuleMetadata);
			
		EndIf;
		
	EndDo;
	
	Return ModuleMetadataList;
	
EndFunction

Function SessionExtensions() Export
	
	SetPrivilegedMode(True);
	
	Return ConfigurationExtensions.Get(, ConfigurationExtensionsSource.SessionActive);
	
EndFunction

Function ExtensionReferenceTypes() Export
	
	TypeNames = New Array;
	
	ReferenceCollections = ReferenceCollections();
	OwnObject = Metadata.ObjectProperties.ObjectBelonging.Native;
	
	For Each Extension In SessionExtensions() Do
		
		If Not Extension.ChangesDataStructure() Then
			Continue;
		EndIf;
		
		SetSafeMode(True);
		// Creating through the type does not work: the constructor is not found.
		ExtensionMetadata = Eval("New ConfigurationMetadataObject(Extension.GetData())");
		
		For Each CollectionName In ReferenceCollections Do
			
			Collection = ExtensionMetadata[CollectionName];
			ElementName = YAxMetadataInternalCached.MetadataTypes()[CollectionName].Name;
			
			For Each MetadataObject In Collection Do
				
				If MetadataObject.ObjectBelonging = OwnObject Then
					TypeNames.Add(StrTemplate("%1Ref.%2", ElementName, MetadataObject.Name));
				EndIf;
				
			EndDo;
			
		EndDo;
		
	EndDo;
	
	TypeDescription = New TypeDescription(TypeNames);
	Return TypeDescription.Types();
	
EndFunction

#EndRegion

Function EngineModuleNames() Export
	
	SetPrivilegedMode(True);
	
	Subsystem = Metadata.Subsystems.YAxEngine;
	
	Modules = New Array;
	FillSubsystemModulesAndNested(Subsystem, Modules);
	
	Return Modules;
	
EndFunction

Function SubsystemModules(Val Subsystem, Val IncludeServer, Val IncludeClient) Export
	
	Modules = New Array();
	
	For Each Target In Subsystem.Content Do
		
		If Metadata.CommonModules.Contains(Target) Then
			
			ShouldAdd = (IncludeServer And IncludeClient)
				Or (IncludeServer And (Target.Server))
				Or (IncludeClient And (Target.ClientManagedApplication Or Target.ServerCall));
				// ClientOrdinaryApplication is deliberately not analysed, it must go together with another setting.
			
			If ShouldAdd Then
				Modules.Add(Target.Name);
			EndIf;
			
		EndIf;
		
	EndDo;
	
	Return Modules;
	
EndFunction

Function ModuleMetadata(Val Module) Export
	
	If TypeOf(Module) = Type("String") Then
		ModuleName = Module;
		Module = Metadata.CommonModules.Find(ModuleName);
		
		If Module = Undefined Then
			Raise "No module found with the name " + ModuleName;
		EndIf;
	EndIf;
	
	Description = YAxFactory.ModuleMetadataDescription();
	Description.Type = "CommonModule";
	Description.Name = Module.Name;
	Description.ManagedApplicationClient = Module.ClientManagedApplication;
	Description.OrdinaryApplicationClient = Module.ClientOrdinaryApplication;
	Description.Global = Module.Global;
	Description.Server = Module.Server;
	Description.ServerCall = Module.ServerCall;
	Description.Extension = Module.ConfigurationExtension().Name;
	
	Return Description;
	
EndFunction

Function MetadataObjectDescription(Val Value, FillAttributes = True) Export
	
	MetadataObject = MetadataObject(Value);
	TypeDescription = MetadataTypeDescription(MetadataObject);
	
	ObjectDescription = YAxMetadata.MetadataObjectDescriptionStructure();
	ObjectDescription.Name = MetadataObject.Name;
	ObjectDescription.Presentation = MetadataObject.Presentation();
	ObjectDescription.TypeDescription = TypeDescription;
	YAxCommon.SetStructureType(ObjectDescription, "MetadataObjectDescription");
	
	If Not FillAttributes Then
		Return ObjectDescription;
	EndIf;
	
	For Each AttributeSet In TypeDescription.AttributeSets Do
		AreStandardAttributes = StrCompare(AttributeSet, "StandardAttributes") = 0;
		
		If AreStandardAttributes Then
			KeyFlag = "Ref, Period";
		ElsIf StrCompare(AttributeSet, "Dimensions") = 0 Then
			KeyFlag = True;
		Else
			KeyFlag = False;
		EndIf;
		
		AddAttributeDescriptions(MetadataObject[AttributeSet], ObjectDescription.Attributes, KeyFlag, AreStandardAttributes);
	EndDo;
	
	AddCommonAttributes(MetadataObject, ObjectDescription.Attributes);
	
	If TypeDescription.TabularSections Then
		
		For Each TabularSection In MetadataObject.TabularSections Do
			TabularSectionAttributes = New Structure();
			AddAttributeDescriptions(TabularSection.Attributes, TabularSectionAttributes, False, False);
			
			ObjectDescription.TabularSections.Insert(TabularSection.Name, TabularSectionAttributes);
		EndDo;
		
	EndIf;
	
	If TypeDescription.ExtDimensionTypes Then
		
		TabularSectionAttributes = New Structure();
		
		AttributeDescription = AttributeDescription("ExtDimensionType", YAxDataTypesInternal.NewRefType(MetadataObject.ExtDimensionTypes), True);
		TabularSectionAttributes.Insert(AttributeDescription.Name, AttributeDescription);
		
		AttributeDescription = AttributeDescription("Predefined", New TypeDescription("Boolean"));
		TabularSectionAttributes.Insert(AttributeDescription.Name, AttributeDescription);
		
		AttributeDescription = AttributeDescription("TotalsOnly", New TypeDescription("Boolean"));
		TabularSectionAttributes.Insert(AttributeDescription.Name, AttributeDescription);
		
		AddAttributeDescriptions(MetadataObject.ExtDimensionAccountingFlags, TabularSectionAttributes, False, False);
		
		ObjectDescription.TabularSections.Insert("ExtDimensionTypes", TabularSectionAttributes);
		
	EndIf;
	
	If (TypeDescription.NameCollections = "AccountingRegisters" Or TypeDescription.NameCollections = "AccountingRegisters")
		And MetadataObject.Correspondence Then
		AccountPlanType = YAxDataTypesInternal.NewRefType(MetadataObject.AccountsPlan);
		AccountPlanTypeDescription = New TypeDescription(YAxCollections.ValueToArray(AccountPlanType));
		AddStandardDrCrAttributesForAccountCorrespondence(AccountPlanTypeDescription, ObjectDescription.Attributes);
	EndIf;
	
	Return New FixedStructure(ObjectDescription);
	
EndFunction

// Returns the metadata type description.
//
// Parameters:
//  MetadataObject - Arbitrary - metadata object or its type
//
// Returns:
//  Structure - see YAxMetadata.MetadataTypeDescription
Function MetadataTypeDescription(Val MetadataObject) Export
	
	If TypeOf(MetadataObject) = Type("Type") Then
		MetadataObject = Metadata.FindByType(MetadataObject);
	EndIf;
	
	FullName = MetadataObject.FullName();
	NameParts = StrSplit(FullName, ".");
	MetadataTypes = YAxMetadataInternalCached.MetadataTypes();
	
	If Not MetadataTypes.Property(NameParts[0]) Then
		MessageText = StrTemplate("Getting a description for '%1' is not supported or not implemented", NameParts[0]);
		Raise MessageText;
	EndIf;
	
	Description = YAxMetadata.MetadataTypeDescription();
	FillPropertyValues(Description, MetadataTypes[NameParts[0]]);
	//@skip-check constructor-function-return-section
	Return New FixedStructure(Description);
	
EndFunction

Function MetadataTypes() Export
	
	Template = GetCommonTemplate("YAxMetadataDescription").GetText();
	DescriptionCollection = YAxTestData.MarkdownTable(Template);
	
	MetadataTypes = New Structure();
	
	//@skip-check structure-consructor-too-many-keys
	DataProcessorReportNames = New Structure("DataProcessor, Report, Report, DataProcessor");
	
	For Each Record In DescriptionCollection Do
		
		Description = YAxMetadata.MetadataTypeDescription();
		Description.Name = Record.Name;
		Description.NameCollections = Record.NameCollections;
		Description.Constructor = Record.Constructor;
		Description.AttributeSets = YAxStrings.SplitString(Record.Attributes, ",");
		Description.Groups = Record.Groups = "+";
		Description.IsRef = Record.IsRef = "+";
		Description.TabularSections = Record.TabularSections = "+";
		Description.ExtDimensionTypes = Record.ExtDimensionTypes = "+";
		Description.SetNewCode = Record.SetNewCode = "+";
		Description.DataProcessorReport = DataProcessorReportNames.Property(Record.Name);
		Description.Register = StrStartsWith(Record.Name, "Register") Or StrEndsWith(Record.Name, "Register");
		Description.PredefinedItems = Record.PredefinedItems = "+";
		
		MetadataTypes.Insert(Description.Name, Description);
		MetadataTypes.Insert(Description.NameCollections, Description);
		
	EndDo;
	
	Return MetadataTypes;
	
EndFunction

Function SynchronousCallsAllowed() Export
	
	Mode = Metadata.ObjectProperties.SynchronousPlatformExtensionAndAddInCallUseMode;
	Return Metadata.SynchronousPlatformExtensionAndAddInCallUseMode = Mode.Use;
	
EndFunction

Function DocumentMovementRegisters(FullName) Export
	
	MetadataObject = MetadataObject(FullName);
	
	If Not Metadata.Documents.Contains(MetadataObject) Then
		Raise "Register records are available for documents only. Getting register records for " + FullName + " is not supported";
	EndIf;
	
	Registers = New Structure;
	
	For Each Register In MetadataObject.RegisterRecords Do
		
		Registers.Insert(Register.Name, Register.FullName());
		
	EndDo;
	
	Return Registers;
	
EndFunction

Function AnyReferenceTypeDescriptionByMetadata() Export
	
	TypeNames = New Array;
	
	ReferenceCollections = ReferenceCollections();
	
	For Each CollectionName In ReferenceCollections Do
		
		Collection = Metadata[CollectionName];
		ElementName = YAxMetadataInternalCached.MetadataTypes()[CollectionName].Name;
		
		For Each MetadataObject In Collection Do
			
			TypeNames.Add(StrTemplate("%1Ref.%2", ElementName, MetadataObject.Name));
			
		EndDo;
		
	EndDo;
	
	Return New TypeDescription(StrConcat(TypeNames, ","));
	
EndFunction

// Returns the field of the main presentation of a catalog.
//
// Parameters:
//  Target - Arbitrary - catalog metadata object
//
// Returns:
//  String - field name, or an empty string when the presentation has no such field
Function CatalogMainPresentationField(Target) Export
	
	If Target.MainPresentation = Metadata.ObjectProperties.CatalogMainPresentation.AsDescription
		And Target.DescriptionLength > 0 Then
		Return "Description";
	ElsIf Target.MainPresentation = Metadata.ObjectProperties.CatalogMainPresentation.AsCode
		And Target.CodeLength > 0 Then
		Return "Code";
	Else
		Return "";
	EndIf;
	
EndFunction

#EndRegion

#Region Private

Function MetadataObject(Value)
	
	ValueType = TypeOf(Value);
	
	If ValueType = Type("Type") Then
		
		MetadataObject = Metadata.FindByType(Value);
		
	ElsIf ValueType = Type("MetadataObject") Then
		
		MetadataObject = Value;
		
	ElsIf ValueType = Type("String") Then
		
		MetadataObject = MetadataObjectFromString(Value);
		
	ElsIf YAxDataTypesInternal.IsStructure(ValueType) And Value.Property("TypeDescription") And Value.Property("Name") Then
		
		MetadataObject = Metadata[Value.TypeDescription.NameCollections][Value.Name];
		
	Else
		
		MetadataObject = Undefined;
		
	EndIf;
	
	If MetadataObject = Undefined Then
		MessageText = YAxExceptions.UnsupportedMethodParameter("YAxMetadataInternalServerCall.MetadataObject", Value);
		Raise MessageText;
	EndIf;
	
	Return MetadataObject;
	
EndFunction

Function MetadataObjectFromString(Value)
	
	StringParts = StrSplit(Value, ".");
	
	If StringParts.Count() = 2 Then
		
		MetadataTypes = YAxMetadataInternalCached.MetadataTypes();
		TypeDescription = MetadataTypes[StringParts[0]];
		If TypeDescription <> Undefined Then
			MetadataObject = Metadata[TypeDescription.NameCollections].Find(StringParts[1]);
			
			If MetadataObject = Undefined Then
				Raise "Metadata object not found: " + Value;
			EndIf;
			
		EndIf;
		
	EndIf;
	
	Return MetadataObject;
	
EndFunction

Procedure AddAttributeDescriptions(AttributeCollection, DescriptionCollection, Val IsKey, AreStandardAttributes)
	
	If TypeOf(IsKey) = Type("String") Then
		KeyFieldNames = StrSplit(IsKey, ", ");
	EndIf;
	
	For Each Attribute In AttributeCollection Do
		
		If KeyFieldNames <> Undefined Then
			IsKey = KeyFieldNames.Find(Attribute.Name) <> Undefined;
		EndIf;
		
		DescriptionCollection.Insert(Attribute.Name, NewAttributeDescription(Attribute, IsKey, AreStandardAttributes));
		
	EndDo;
	
EndProcedure

Procedure AddCommonAttributes(MetadataObject, DescriptionCollection)
	
	Use = Metadata.ObjectProperties.CommonAttributeUse.Use;
	Auto = Metadata.ObjectProperties.CommonAttributeUse.Auto;
	AutoUse = Metadata.ObjectProperties.CommonAttributeAutoUse.Use;
	
	For Each Attribute In Metadata.CommonAttributes Do
		
		CompositionItem = Attribute.Composition.Find(MetadataObject);
		
		If CompositionItem = Undefined Then
			Continue;
		ElsIf CommonAttributeDisabledByConditionalSeparation(Attribute) Then
			Continue;
		ElsIf CompositionItem.Use = Use Or Attribute.AutoUse = AutoUse And CompositionItem.Use = Auto Then
			DescriptionCollection.Insert(Attribute.Name, NewAttributeDescription(Attribute, False, False));
		EndIf;
		
	EndDo;
	
EndProcedure

Function NewAttributeDescription(Attribute, IsKey, IsStandard)
	
	Description = YAxMetadata.AttributeDescription();
	Description.Name = Attribute.Name;
	Description.Type = Attribute.Type;
	Description.Required = Attribute.FillChecking = FillChecking.ShowError;
	Description.IsKey = IsKey;
	Description.Standard = IsStandard;
	
	Return Description;
	
EndFunction

Function EngineVersion() Export
	
	Return Metadata.CommonModules.YAxMetadataInternalServerCall.ConfigurationExtension().Version;
	
EndFunction

Function PluggedModulesSubsystems() Export
	
	SubsystemName = "YAxPlugins";
	Result = New Array();
	Result.Add(SubsystemName);
	
	For Each Subsystem In Metadata.Subsystems Do
		
		If Subsystem.IncludeInCommandInterface Then
			Continue;
		EndIf;
		
		If StrEndsWith(Subsystem.Name, "_" + SubsystemName) Then
			Result.Add(Subsystem.Name);
		EndIf;
		
	EndDo;
	
	Return Result;
	
EndFunction

Function AttributeDescription(Name, Type, Required = False)
	
	AttributeDescription = YAxMetadata.AttributeDescription();
	AttributeDescription.Name = Name;
	AttributeDescription.Required = Required;
	AttributeDescription.Type = Type;
	
	Return AttributeDescription;
	
EndFunction

Procedure FillSubsystemModulesAndNested(Subsystem, Modules)
	
	SubsystemModules = SubsystemModules(Subsystem, True, True);
	YAxCollections.AppendArray(Modules, SubsystemModules);
	
	For Each NestedSubsystem In Subsystem.Subsystems Do
		
		FillSubsystemModulesAndNested(NestedSubsystem, Modules);
		
	EndDo;
	
EndProcedure

Function ReferenceCollections()
	
	Return YAxCollections.ValueToArray("Catalogs",
										 "Documents",
										 "BusinessProcesses",
										 "Tasks",
										 "ChartsOfAccounts",
										 "ExchangePlans",
										 "ChartsOfCharacteristicTypes",
										 "ChartsOfCalculationTypes");
	
EndFunction

Procedure AddStandardDrCrAttributesForAccountCorrespondence(AccountPlanTypeDescription, ObjectAttributes)
	
	AccountAttributeName = "Account";
	ExtDimensionTypeAttributeName = "ExtDimensionType";
	ExtDimensionAttributeName = "ExtDimension";
	DrSuffix = "Dr";
	CrSuffix = "Cr";
	
	DrCrSuffixes = New Array();
	DrCrSuffixes.Add(DrSuffix);
	DrCrSuffixes.Add(CrSuffix);
	
	// Adding AccountDr and AccountCr.
	For Each Suffix In DrCrSuffixes Do
		Attribute = YAxMetadata.AttributeDescription();
		Attribute.Name = AccountAttributeName + Suffix;
		Attribute.Type = AccountPlanTypeDescription;
		Attribute.Required = False;
		Attribute.IsKey = False;
		Attribute.Standard = True;
		ObjectAttributes.Insert(Attribute.Name, Attribute);
	EndDo;
		
	// Adding ExtDimensionTypeDr/ExtDimensionTypeCr and removing ExtDimensionType.
	// Adding ExtDimensionDr/ExtDimensionCr and removing ExtDimension.
	AddedDescriptions = New Structure();
	RemovedDescriptions = New Array();
	MarkerList = New Array();
	MarkerList.Add(ExtDimensionTypeAttributeName);
	MarkerList.Add(ExtDimensionAttributeName);
	For Each KeyValue In ObjectAttributes Do
		AttributeDescription = KeyValue.Value;
		For Each Marker In MarkerList Do
			If Not StrStartsWith(AttributeDescription.Name, Marker) Then
				Continue;
			EndIf;
			
			For Each Suffix In DrCrSuffixes Do
				Attribute = YAxMetadata.AttributeDescription();
				Attribute.Name = StrReplace(AttributeDescription.Name, Marker, Marker + Suffix);
				Attribute.Type = AttributeDescription.Type;
				Attribute.Required = AttributeDescription.Required;
				Attribute.IsKey = AttributeDescription.IsKey;
				Attribute.Standard = AttributeDescription.Standard;
				AddedDescriptions.Insert(Attribute.Name, Attribute);
			EndDo;
			
			RemovedDescriptions.Add(KeyValue.Key);
		EndDo;
	EndDo;
	
	For Each Element In AddedDescriptions Do
		ObjectAttributes.Insert(Element.Key, Element.Value);
	EndDo;
	For Each Element In RemovedDescriptions Do
		ObjectAttributes.Delete(Element);
	EndDo;
	
EndProcedure

Function CommonAttributeDisabledByConditionalSeparation(Attribute)
	
	Return Attribute.DataSeparation = Metadata.ObjectProperties.CommonAttributeDataSeparation.Separate
		And Attribute.ConditionalSeparation <> Undefined
			And Not SeparatorConstantValue(Attribute.ConditionalSeparation.Name);
			
EndFunction

Function SeparatorConstantValue(ConstantName)
	
	SetPrivilegedMode(True);
	
	Return Constants[ConstantName].Get();
	
EndFunction

#EndRegion
