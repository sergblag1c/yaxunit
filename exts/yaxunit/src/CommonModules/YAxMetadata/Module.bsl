//©///////////////////////////////////////////////////////////////////////////©//
//
//  Copyright 2021-2026 BIA-Technologies Limited Liability Company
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

// Metadata object description.
// 
// Limitations:
// - On the server the metadata object is converted to its full name
// - If a type is passed, its identifier is used for caching
// 
// Parameters:
//  Value - MetadataObject - Metadata object
//        - Type - Infobase object type
//        - String - Full name of the metadata object
//        - see MetadataObjectDescriptionStructure
//        - Arbitrary - Infobase object
//  RaiseException - Boolean - Raise an exception if the object is not found
//
// Returns:
//  see MetadataObjectDescriptionStructure
//
// Example:
// // Getting the description by a metadata object
// Description = YAxMetadata.MetadataObjectDescription(Metadata.Catalogs.Products);
//
// // Getting the description by a type
// Description = YAxMetadata.MetadataObjectDescription(Type("CatalogRef.Products"));
//
// // Getting the description by a name
// Description = YAxMetadata.MetadataObjectDescription("Catalog.Products");
Function MetadataObjectDescription(Val Value, RaiseException = False) Export
	
	If YAxMetadataInternalClientServer.IsMetadataObjectDescription(Value) Then
		//@skip-check constructor-function-return-section
		Return Value;
	EndIf;
	
	ParameterType = TypeOf(Value);
	ValueType = ParameterType;
	
	TypeType = Type("Type");
#If Server Then
	If ValueType = Type("MetadataObject") Then
		Value = Value.FullName();
		ValueType = Type("String");
	EndIf;
#EndIf
	
	If ValueType <> TypeType And ValueType <> Type("String") Then
		Value = TypeOf(Value);
		ValueType = TypeType;
	EndIf;
	
	If ValueType = TypeType Then
		TypeId = YAxDataTypesInternal.TypeId(Value); // For caching
		Description = YAxMetadataInternalCached.MetadataObjectDescriptionByTypeId(TypeId);
	Else
		Description = YAxMetadataInternalCached.MetadataObjectDescription(Value);
	EndIf;
	
	If RaiseException And Description = Undefined Then
		Raise StrTemplate("Failed to determine the metadata object type for '%1' (%2)", Value, ParameterType);
	EndIf;
	
	//@skip-check constructor-function-return-section
	Return Description;
	
EndFunction

// Returns the list of attributes and their types
// 
// Limitations:
// - For tabular sections the name must be in the "CollectionName.ObjectType.TabularSection" format
// - If the tabular section name is not specified, the attributes of the main object are returned
// 
// Parameters:
//  InfobaseTable - MetadataObject - Metadata object
//                - Type - Infobase object type
//                - String - Full name of the metadata object, may include the tabular section name
//                - see MetadataObjectDescriptionStructure
//                - Arbitrary - Infobase object
//  AsMap - Boolean - Return as a map, otherwise as a structure
// 
// Returns:
//  Map of TypeDescription, Structure - Attribute types. Key - attribute name, value - its type (TypeDescription)
//
// Example:
// // Getting the catalog attribute types
// AttributeTypes = YAxMetadata.AttributeTypes("Catalog.Products");
//
// // Getting the tabular section attribute types
// AttributeTypes = YAxMetadata.AttributeTypes("Document.GoodsSales.Products");
//
// // Getting the attribute types as a map
// AttributeTypes = YAxMetadata.AttributeTypes("Catalog.Products", True);
Function AttributeTypes(InfobaseTable, AsMap = False) Export
	Var TabularSectionName;
	
	If TypeOf(InfobaseTable) = Type("String") Then
		Parts = StrSplit(InfobaseTable, ".");
		If Parts.Count() = 3 Then
			ObjectName = StrTemplate("%1.%2", Parts[0], Parts[1]);
			TabularSectionName = Parts[2];
		ElsIf Parts.Count() = 2 Then
			ObjectName = InfobaseTable;
		Else
			Raise "Incorrect table (metadata object) name - " + InfobaseTable;
		EndIf;
	Else
		ObjectName = InfobaseTable;
	EndIf;
	
	ObjectDescription = MetadataObjectDescription(ObjectName);
	If TabularSectionName <> Undefined Then
		Attributes = ObjectDescription.TabularSections[TabularSectionName];
	Else
		Attributes = ObjectDescription.Attributes;
	EndIf;
	
	AttributeTypes = ?(AsMap, New Map(), New Structure());
	
	For Each Element In Attributes Do
		AttributeTypes.Insert(Element.Key, Element.Value.Type);
	EndDo;
	
	Return AttributeTypes;
	
EndFunction

// Returns the normalized table name, the one that can be used in queries
// 
// Limitations:
// - The name is built as "TypeName.ObjectName"
// - For metadata objects on the server their full name is used
// 
// Parameters:
//  Value - MetadataObject - Metadata object
//        - Type - Infobase object type
//        - String - Full name of the metadata object
//        - see MetadataObjectDescriptionStructure
//        - Arbitrary - Infobase object
// 
// Returns:
//  String - Normalized table name
//
// Example:
// // Getting the catalog table name
// TableName = YAxMetadata.NormalizedTableName("Catalog.Products"); // Result: "Catalog.Products"
//
// // Getting the document table name
// TableName = YAxMetadata.NormalizedTableName("Catalogs.Products"); // Result: "Catalog.Products"
//
// // Getting the table name by a type
// TableName = YAxMetadata.NormalizedTableName(Type("CatalogRef.Products")); // Result: "Catalog.Products"
Function NormalizedTableName(Value) Export
	
	Description = MetadataObjectDescription(Value);
	
	Return StrTemplate("%1.%2", Description.TypeDescription.Name, Description.Name);
	
EndFunction

// Checks that the passed value belongs to catalogs.
// 
// Limitations:
// - On the server the metadata object is converted to its full name
// - If a type is passed, its identifier is used for caching
// 
// Parameters:
//  Value - MetadataObject - Metadata object
//        - Type - Infobase object type
//        - String - Full name of the metadata object
//        - see MetadataObjectDescriptionStructure
//        - Arbitrary - Infobase object
// 
// Returns:
//  Boolean - True if the object is a catalog
//
// Example:
// // Checking by a metadata object
// Result = IsCatalog(Metadata.Catalogs.Products); // Result: True
//
// // Checking by a type
// Result = IsCatalog(Type("CatalogRef.Products")); // Result: True
//
// // Checking by a name
// Result = IsCatalog("Catalog.Products"); // Result: True
Function IsCatalog(Value) Export
	
	Return IsMetadataObjectOfExpectedType(Value, "Catalog");
	
EndFunction

// Checks that the passed value belongs to documents.
// 
// Limitations:
// - On the server the metadata object is converted to its full name
// - If a type is passed, its identifier is used for caching
// 
// Parameters:
//  Value - MetadataObject - Metadata object
//        - Type - Infobase object type
//        - String - Full name of the metadata object
//        - see MetadataObjectDescriptionStructure
//        - Arbitrary - Infobase object
// 
// Returns:
//  Boolean - True if the object is a document
//
// Example:
// // Checking by a metadata object
// Result = IsDocument(Metadata.Documents.GoodsSales); // Result: True
//
// // Checking by a type
// Result = IsDocument(Type("DocumentRef.GoodsSales")); // Result: True
//
// // Checking by a name
// Result = IsDocument("Document.GoodsSales"); // Result: True
Function IsDocument(Value) Export
	
	Return IsMetadataObjectOfExpectedType(Value, "Document");
	
EndFunction

// Checks that the passed value belongs to charts of characteristic types.
// 
// Limitations:
// - On the server the metadata object is converted to its full name
// - If a type is passed, its identifier is used for caching
// 
// Parameters:
//  Value - MetadataObject - Metadata object
//        - Type - Infobase object type
//        - String - Full name of the metadata object
//        - see MetadataObjectDescriptionStructure
//        - Arbitrary - Infobase object
// 
// Returns:
//  Boolean - True if the object is a chart of characteristic types
//
// Example:
// // Checking by a metadata object
// Result = IsChartOfCharacteristicTypes(Metadata.ChartsOfCharacteristicTypes.ProductCharacteristics); // Result: True
//
// // Checking by a type
// Result = IsChartOfCharacteristicTypes(Type("ChartOfCharacteristicTypesRef.ProductCharacteristics")); // Result: True
//
// // Checking by a name
// Result = IsChartOfCharacteristicTypes("ChartOfCharacteristicTypes.ProductCharacteristics"); // Result: True
Function IsChartOfCharacteristicTypes(Value) Export
	
	Return IsMetadataObjectOfExpectedType(Value, "ChartOfCharacteristicTypes");
	
EndFunction

// Checks that the passed value belongs to charts of accounts.
// 
// Limitations:
// - On the server the metadata object is converted to its full name
// - If a type is passed, its identifier is used for caching
// 
// Parameters:
//  Value - MetadataObject - Metadata object
//        - Type - Infobase object type
//        - String - Full name of the metadata object
//        - see MetadataObjectDescriptionStructure
//        - Arbitrary - Infobase object
// 
// Returns:
//  Boolean - True if the object is a chart of accounts
//
// Example:
// // Checking by a metadata object
// Result = IsChartOfAccounts(Metadata.ChartsOfAccounts.Main); // Result: True
//
// // Checking by a type
// Result = IsChartOfAccounts(Type("ChartOfAccountsRef.Main")); // Result: True
//
// // Checking by a name
// Result = IsChartOfAccounts("ChartOfAccounts.Main"); // Result: True
Function IsChartOfAccounts(Value) Export
	
	Return IsMetadataObjectOfExpectedType(Value, "ChartOfAccounts");
	
EndFunction

// Checks that the passed value belongs to charts of calculation types.
// 
// Limitations:
// - On the server the metadata object is converted to its full name
// - If a type is passed, its identifier is used for caching
// 
// Parameters:
//  Value - MetadataObject - Metadata object
//        - Type - Infobase object type
//        - String - Full name of the metadata object
//        - see MetadataObjectDescriptionStructure
//        - Arbitrary - Infobase object
// 
// Returns:
//  Boolean - True if the object is a chart of calculation types
//
// Example:
// // Checking by a metadata object
// Result = IsChartOfCalculationTypes(Metadata.ChartsOfCalculationTypes.MainAccruals); // Result: True
//
// // Checking by a type
// Result = IsChartOfCalculationTypes(Type("ChartOfCalculationTypesRef.MainAccruals")); // Result: True
//
// // Checking by a name
// Result = IsChartOfCalculationTypes("ChartOfCalculationTypes.MainAccruals"); // Result: True
Function IsChartOfCalculationTypes(Value) Export
	
	Return IsMetadataObjectOfExpectedType(Value, "ChartOfCalculationTypes");
	
EndFunction

// Checks that the passed value belongs to exchange plans.
// 
// Limitations:
// - On the server the metadata object is converted to its full name
// - If a type is passed, its identifier is used for caching
// 
// Parameters:
//  Value - MetadataObject - Metadata object
//        - Type - Infobase object type
//        - String - Full name of the metadata object
//        - see MetadataObjectDescriptionStructure
//        - Arbitrary - Infobase object
// 
// Returns:
//  Boolean - True if the object is an exchange plan
//
// Example:
// // Checking by a metadata object
// Result = IsExchangePlan(Metadata.ExchangePlans.DataExchange); // Result: True
//
// // Checking by a type
// Result = IsExchangePlan(Type("ExchangePlanRef.DataExchange")); // Result: True
//
// // Checking by a name
// Result = IsExchangePlan("ExchangePlan.DataExchange"); // Result: True
Function IsExchangePlan(Value) Export
	
	Return IsMetadataObjectOfExpectedType(Value, "ExchangePlan");
	
EndFunction

// Checks that the passed value belongs to business processes.
// 
// Limitations:
// - On the server the metadata object is converted to its full name
// - If a type is passed, its identifier is used for caching
// 
// Parameters:
//  Value - MetadataObject - Metadata object
//        - Type - Infobase object type
//        - String - Full name of the metadata object
//        - see MetadataObjectDescriptionStructure
//        - Arbitrary - Infobase object
// 
// Returns:
//  Boolean - True if the object is a business process
//
// Example:
// // Checking by a metadata object
// Result = IsBusinessProcess(Metadata.BusinessProcesses.OrderProcessing); // Result: True
//
// // Checking by a type
// Result = IsBusinessProcess(Type("BusinessProcessRef.OrderProcessing")); // Result: True
//
// // Checking by a name
// Result = IsBusinessProcess("BusinessProcess.OrderProcessing"); // Result: True
Function IsBusinessProcess(Value) Export
	
	Return IsMetadataObjectOfExpectedType(Value, "BusinessProcess");
	
EndFunction

// Checks that the passed value belongs to tasks.
// 
// Limitations:
// - On the server the metadata object is converted to its full name
// - If a type is passed, its identifier is used for caching
// 
// Parameters:
//  Value - MetadataObject - Metadata object
//        - Type - Infobase object type
//        - String - Full name of the metadata object
//        - see MetadataObjectDescriptionStructure
//        - Arbitrary - Infobase object
// 
// Returns:
//  Boolean - True if the object is a task
//
// Example:
// // Checking by a metadata object
// Result = IsTask(Metadata.Tasks.Task); // Result: True
//
// // Checking by a type
// Result = IsTask(Type("TaskRef.Task")); // Result: True
//
// // Checking by a name
// Result = IsTask("Task.Task"); // Result: True
Function IsTask(Value) Export
	
	Return IsMetadataObjectOfExpectedType(Value, "Task");
	
EndFunction

// Checks that the passed value belongs to constants.
// 
// Limitations:
// - On the server the metadata object is converted to its full name
// 
// Parameters:
//  Value - MetadataObject - Metadata object
//        - String - Full name of the metadata object
//        - see MetadataObjectDescriptionStructure
// 
// Returns:
//  Boolean - True if the object is a constant
//
// Example:
// // Checking by a metadata object
// Result = IsConstant(Metadata.Constants.MainOrganization); // Result: True
//
// // Checking by a name
// Result = IsConstant("Constant.MainOrganization"); // Result: True
Function IsConstant(Value) Export
	
	Return IsMetadataObjectOfExpectedType(Value, "Constant");
	
EndFunction

// Checks that the passed value belongs to enumerations.
// 
// Limitations:
// - On the server the metadata object is converted to its full name
// - If a type is passed, its identifier is used for caching
// 
// Parameters:
//  Value - MetadataObject - Metadata object
//        - Type - Infobase object type
//        - String - Full name of the metadata object
//        - see MetadataObjectDescriptionStructure
//        - Arbitrary - Infobase object
// 
// Returns:
//  Boolean - True if the object is an enumeration
//
// Example:
// // Checking by a metadata object
// Result = IsEnum(Metadata.Enums.OrderStatus); // Result: True
//
// // Checking by a type
// Result = IsEnum(Type("EnumRef.OrderStatus")); // Result: True
//
// // Checking by a name
// Result = IsEnum("Enum.OrderStatus"); // Result: True
Function IsEnum(Value) Export
	
	Return IsMetadataObjectOfExpectedType(Value, "Enum");
	
EndFunction

// Checks that the passed value belongs to information registers.
// 
// Limitations:
// - On the server the metadata object is converted to its full name
// - If a type is passed, its identifier is used for caching
// 
// Parameters:
//  Value - MetadataObject - Metadata object
//        - Type - Infobase object type
//        - String - Full name of the metadata object
//        - see MetadataObjectDescriptionStructure
//        - Arbitrary - Infobase object
// 
// Returns:
//  Boolean - True if the object is an information register
//
// Example:
// // Checking by a metadata object
// Result = IsInformationRegister(Metadata.InformationRegisters.ProductBalances); // Result: True
//
// // Checking by a type
// Result = IsInformationRegister(Type("InformationRegisterRef.ProductBalances")); // Result: True
//
// // Checking by a name
// Result = IsInformationRegister("InformationRegister.ProductBalances"); // Result: True
Function IsInformationRegister(Value) Export
	
	Return IsMetadataObjectOfExpectedType(Value, "InformationRegister");
	
EndFunction

// Checks that the passed value belongs to accounting registers.
// 
// Parameters:
//  Value - MetadataObject
//        - Type - Infobase object type
//        - String - Full name of the metadata object
//        - see MetadataObjectDescriptionStructure
//        - Arbitrary - Infobase object
// 
// Returns:
//  Boolean - It is an accounting register
Function IsAccountingRegister(Value) Export
	
	Return IsMetadataObjectOfExpectedType(Value, "AccountingRegister");
	
EndFunction

// Checks that the passed value belongs to registers.
// 
// Limitations:
// - On the server the metadata object is converted to its full name
// - If a type is passed, its identifier is used for caching
// 
// Parameters:
//  Value - MetadataObject - Metadata object
//        - Type - Infobase object type
//        - String - Full name of the metadata object
//        - see MetadataObjectDescriptionStructure
//        - Arbitrary - Infobase object
// 
// Returns:
//  Boolean - True if the object is a register
//
// Example:
// // Checking by a metadata object
// Result = IsRegister(Metadata.AccumulationRegisters.GoodsInWarehouses); // Result: True
//
// // Checking by a type
// Result = IsRegister(Type("AccumulationRegisterRef.GoodsInWarehouses")); // Result: True
//
// // Checking by a name
// Result = IsRegister("AccumulationRegister.GoodsInWarehouses"); // Result: True
Function IsRegister(Value) Export
	
	Description = MetadataObjectDescription(Value);
	Return Description <> Undefined And Description.TypeDescription.Register;
	
EndFunction

// Whether synchronous calls are allowed in the configuration parameters.
// 
// Returns:
//  Boolean - Synchronous calls are allowed
Function SynchronousCallsAllowed() Export
	
	Return YAxMetadataInternalCached.SynchronousCallsAllowed();
	
EndFunction

// Returns the set of movement registers of a document
// 
// Parameters:
//  Document - MetadataObject
//           - Type - Infobase object type
//           - String - Full name of the metadata object
//           - see MetadataObjectDescriptionStructure
//           - DocumentRef, DocumentObject - Infobase object
//           - DocumentManager - Document type manager
// 
// Returns:
//  Structure - Document movement registers. Keys - register name, values - register full name
//
// Example:
// // Getting the document movement registers
// Registers = YAxMetadata.DocumentMovementRegisters("Document.GoodsSales");
//
// // Getting the movement registers by a type
// Registers = YAxMetadata.DocumentMovementRegisters(Type("DocumentRef.GoodsSales"));
//
// // Getting the movement registers by an object
// Registers = YAxMetadata.DocumentMovementRegisters(Documents.GoodsSales);
Function DocumentMovementRegisters(Document) Export
	
	ObjectDescription = MetadataObjectDescription(Document);
	
	FullName = StrTemplate("%1.%2", ObjectDescription.TypeDescription.NameCollections, ObjectDescription.Name);
	
	Return YAxMetadataInternalCached.DocumentMovementRegisters(FullName);
	
EndFunction

// Returns the description of a document movement register.
//
// Parameters:
//  Document    - DocumentRef, DocumentObject, DocumentManager - Document or manager
//              - MetadataObject, Type - Document metadata or type
//              - String - Full name of the metadata object 
//  RegisterName - String - Movement register name.
//
// Returns:
//  Structure - Description of the document movement register, or Undefined if the document
//              does not make movements for the specified register
//
// Example:
// // Getting the movement register description
// Description = YAxMetadata.DocumentMovementRegisterDescription("Document.GoodsSales", "GoodsInWarehouses");
//
// // Getting the description by a type
// Description = YAxMetadata.DocumentMovementRegisterDescription(Type("DocumentRef.GoodsSales"), "GoodsInWarehouses");
//
// // Getting the description by an object
// Description = YAxMetadata.DocumentMovementRegisterDescription(Documents.GoodsSales, "GoodsInWarehouses");
Function DocumentMovementRegisterDescription(Document, RegisterName) Export
	
	FullRegisterName = Undefined;
	
	If Not DocumentMovementRegisters(Document).Property(RegisterName, FullRegisterName) Then
		//@skip-check constructor-function-return-section
		Return Undefined;
	EndIf;
	
	//@skip-check constructor-function-return-section
	Return MetadataObjectDescription(FullRegisterName);
	
EndFunction

// Returns the current version of the test engine (YAxUnit)
// 
// Returns:
//  String - Engine version
Function EngineVersion() Export
	
	Return YAxMetadataInternalCached.EngineVersion();
	
EndFunction

// Metadata object type description.
// 
// Returns:
//  Structure - Metadata type description:
//  * Name - String
//  * NameCollections - String
//  * Constructor - String
//  * Groups - Boolean
//  * IsRef - Boolean
//  * Register - Boolean
//  * DataProcessorReport - Boolean
//  * AttributeSets - Array of String
//  * TabularSections - Boolean
//  * ExtDimensionTypes - Boolean
//  * SetNewCode - Boolean - Automatic code assignment is available
//  * PredefinedItems - Boolean
Function MetadataTypeDescription() Export
	
	Description = New Structure();
	Description.Insert("Name", "");
	Description.Insert("NameCollections", "");
	Description.Insert("Constructor", "");
	Description.Insert("Groups", False);
	Description.Insert("IsRef", False);
	Description.Insert("AttributeSets", New Array);
	Description.Insert("TabularSections", False);
	Description.Insert("ExtDimensionTypes", False);
	Description.Insert("Register", False);
	Description.Insert("DataProcessorReport", False);
	Description.Insert("SetNewCode", False);
	Description.Insert("PredefinedItems", False);
	
	Return Description;
	
EndFunction

// Metadata object description.
// 
// Returns:
//  Structure - Metadata object description:
// * Name - String
// * TypeDescription - see MetadataTypeDescription 
// * Attributes - Structure of see YAxMetadata.AttributeDescription
// * TabularSections - Structure
Function MetadataObjectDescriptionStructure() Export
	
	Description = New Structure;
	Description.Insert("Name", "");
	Description.Insert("Presentation", "");
	Description.Insert("TypeDescription", Undefined);
	Description.Insert("Attributes", New Structure());
	Description.Insert("TabularSections", New Structure());
	
	//@skip-check constructor-function-return-section
	Return Description;
	
EndFunction

// Metadata object attribute description
//
// Returns:
//  Structure - Attribute description:
// * Name - String
// * Type - TypeDescription
// * Required - Boolean
// * IsKey - Boolean
// * Standard - Boolean
Function AttributeDescription() Export
	
	Description = New Structure();
	Description.Insert("Name", "");
	Description.Insert("Type", New TypeDescription("Undefined"));
	Description.Insert("Required", False);
	Description.Insert("IsKey", False);
	Description.Insert("Standard", False);
	
	Return Description;
	
EndFunction

// Metadata types.
// 
// Returns:
//  Structure - Metadata types. Keys are type names, values are see YAxMetadata.MetadataTypeDescription
Function MetadataTypes() Export
	
	Return YAxMetadataInternalCached.MetadataTypes();
	
EndFunction

#EndRegion

#Region Private

// Checks the metadata object kind.
// The kind name is the metadata type name produced by YAxMetadata.MetadataTypes().
// 
// Parameters:
//  Value - see MetadataObjectDescription
//  ExpectedType - String - Metadata kind name, for example, `Catalog`
// 
// Returns:
//  Boolean - The metadata object belongs to the expected kind
Function IsMetadataObjectOfExpectedType(Value, ExpectedType)
	
	Description = MetadataObjectDescription(Value);
	
	If Description = Undefined Then
		Return False;
	EndIf;
	
	TypeName = Description.TypeDescription.Name;
	Return TypeName = ExpectedType;
	
EndFunction

#EndRegion
