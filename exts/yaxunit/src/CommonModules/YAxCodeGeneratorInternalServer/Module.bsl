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

// Generates the code that creates document movements by registers in the YAxUnit movements builder format.
//
// Parameters:
//  Document - DocumentRef - reference to the document whose movements must be generated.
//  MovementData - Map of String, ValueTable - movement data by registers:
//    * Key - String - register name.
//    * Value - ValueTable - movement table for the register.
//
// Returns:
//  String - 1C code that creates the document movements using the YAxUnit object builder.
//
// Example:
//  Code = YAxCodeGeneratorInternalServer.MovementCodeInBuilderFormat(DocumentRef, MovementData);
//
Function MovementCodeInBuilderFormat(Document, MovementData) Export
	
	Builder = YAxTextUtils.TextBuilder();
	StepCreateDocument(Builder, Document, "DocumentRef");
	StepDocumentMovementsByRegister(Builder, MovementData, "DocumentRef");
	
	Return Builder.Text();
	
EndFunction

// Generates the code that creates document movements by registers in the YAxUnit Markdown table format.
//
// Parameters:
//  Document - DocumentRef - reference to the document whose movements must be generated.
//  MovementData - Map of String, ValueTable - movement data by registers:
//    * Key - String - register name.
//    * Value - ValueTable - movement table for the register.
//
// Returns:
//  String - 1C code that creates the document movements using the Markdown templates.
//
// Example:
//  Code = YAxCodeGeneratorInternalServer.MovementCodeInMarkdownFormat(DocumentRef, MovementData);
//
Function MovementCodeInMarkdownFormat(Document, MovementData) Export
	
	Builder = YAxTextUtils.TextBuilder();
	Builder.NewLine("TemplateLoadParameters = YAxUnit.TestData().TemplateLoadParameters();");
	StepCreateDocument(Builder, Document, "DocumentRef");
	
	For Each Record In MovementData Do
		
		Builder.LineBreak()
			.NewLine("// Movements by register " + Record.Key);
		
		SerializeTableToMarkdown(Builder, Record.Value, "TableData");
		
		Builder.NewLineByTemplate(
			"YAxUnit.TestData().LoadMovementsFromTemplate(DocumentRef, ""%1"", TableData, ,TemplateLoadParameters);",
			Record.Key);
		
	EndDo;
	
	Return Builder.Text();
	
EndFunction

// Generates the code that creates objects from an array of references.
//
// Parameters:
//  ObjectReferences - Array of any reference - array of references to the objects to generate code for.
//  GenerationSettings - see YAxCodeGenerator.CodeGenerationParameters
//
// Returns:
//  String - 1C code that creates the objects using the YAxUnit object builder.
//
// Example:
//  Code = YAxCodeGeneratorInternalServer.CodeByObjectReferences(ReferenceArray, GenerationSettings);
//
Function CodeByObjectReferences(ObjectReferences, Val GenerationSettings) Export
	
	GenerationSettings = PreparedGenerationSettings(GenerationSettings);
	PreparedData = PrepareDataByReferences(ObjectReferences, GenerationSettings);
	
	Builder = YAxTextUtils.TextBuilder();
	Context = GenerationContext(Builder, GenerationSettings, PreparedData);
	
	GenerateVariables(Context);
	
	// Generate the object creation code in a specific order
	For Each Reference In PreparedData.OrderedRefs Do
		
		Object = PreparedData.Objects[Reference];
		ObjectDescription = YAxMetadata.MetadataObjectDescription(Reference);
		
		VariableName = VariableName(Reference, GenerationSettings.VariableNamingFormat);
		VariableName = NonConflictingVariableName(VariableName, PreparedData.VariableNames);
		
		GenerateCodeByReference(Context, Object, VariableName, ObjectDescription);
		PreparedData.VariableNames.Insert(VariableName, Reference);
		PreparedData.ReferenceExpressions.Insert(Reference, VariableName);
		
	EndDo;
	
	Return Builder.Text();
	
EndFunction

// Converts a value to its string representation for use in generated code.
//
// Parameters:
//  Value - Arbitrary - value to convert.
//  CodeGenerationParameters - see YAxCodeGenerator.CodeGenerationParameters
//
// Returns:
//  String - string representation of the value ready for use in 1C code.
//
// Example:
//  ValueString = YAxCodeGeneratorInternalServer.ValueToString(True);
//
Function ValueToString(Value, Val CodeGenerationParameters = Undefined) Export
	
	Result = Undefined;
	
	If Value = Undefined Then
		Return "Undefined";
	EndIf;
	
	CurrentType = TypeOf(Value);
	
	Result = PrimitiveValueExpression(Value, CurrentType);
	
	If Result <> Undefined Then
		Return Result;
	ElsIf YAxDataTypesInternal.IsRefType(CurrentType) Then
		If CodeGenerationParameters = Undefined Then
			CodeGenerationParameters = YAxCodeGenerator.CodeGenerationParameters();
		EndIf;
		Result = ReferenceValueToString(Value, CodeGenerationParameters);
	Else
		Result = StrTemplate("!Type (%1) is not supported!", CurrentType);
	EndIf;
	
	Return Result;
	
EndFunction

#EndRegion

#Region Private

Function PreparedGenerationSettings(IncomingGenerationSettings)
	
	GenerationSettings = YAxCodeGenerator.CodeGenerationParameters();
	FillPropertyValues(GenerationSettings, IncomingGenerationSettings);
	
	If GenerationSettings.UseConstantDataSetting Then
		GenerationSettings.Insert("ConstantData", ConstantData());
	EndIf;
	
	If Not GenerationSettings.IgnoreInitializationCodeByTypes Then
		GenerationSettings.Insert("InitializationCodeByTypes", InitializationCodeByTypes());
	EndIf;
	
	GenerationSettings.Insert("IgnoreInitializationCodeByTypes", Not ValueIsFilled(GenerationSettings.InitializationCodeByTypes));
	GenerationSettings.Insert("UseConstantDataSetting", ValueIsFilled(GenerationSettings.ConstantData));
	
	Return GenerationSettings;
	
EndFunction

// Creates the code generation context structure with the required data.
//
// Parameters:
//  Builder - see YAxTextUtils.TextBuilder
//  GenerationParams - see YAxCodeGenerator.CodeGenerationParameters
//  PreparedData - see PrepareDataByReferences
//
// Returns:
//  Structure - generation context with the following fields:
//    * Constructor - see YAxTextUtils.TextBuilder
//    * GenerationSettings - see YAxCodeGenerator.CodeGenerationParameters
//    * PreparedData - see PrepareDataByReferences
Function GenerationContext(Builder, GenerationParams, PreparedData)
	
	Context = New Structure;
	Context.Insert("Constructor", Builder);
	Context.Insert("GenerationSettings", GenerationParams);
	Context.Insert("PreparedData", PreparedData);
	
	Return Context;
	
EndFunction

// Generates the code that creates an object by reference and appends it to the text builder.
// Generates the object builder creation code, attribute assignment, tabular section filling
// and the call to the post or write method depending on the object type.
//
// Parameters:
//  Context - see GenerationContext
//  Object - Arbitrary - metadata object (document, catalog and so on) to generate code for.
//  VariableName - String - name of the variable that receives the object.
//  ObjectDescription - see YAxMetadata.MetadataObjectDescription
//
Procedure GenerateCodeByReference(Context, Object, VariableName, ObjectDescription)
	
	Builder = Context.Constructor;
	
	IsDocument = YAxMetadata.IsDocument(ObjectDescription);
	
	StepObjectComment(Builder, Object, ObjectDescription);
	StepObjectBuilder(Builder, ObjectDescription, VariableName);
	
	Builder.IncreaseIndent();
	StepSetAttributes(Context, Object, ObjectDescription.Attributes);
	
	// Set the date for documents
	If IsDocument Then
		Builder.NewLine(".Set(""Date"", CurrentSessionDate())");
	EndIf;
	
	// Set the deletion mark, if any
	If Object.DeletionMark Then
		Builder.NewLine(".Set(""DeletionMark"", True)");
	EndIf;
	
	// Required fields fiction
	Builder.NewLine(".FakeRequiredFields() // Automatically fill in the required fields");
	
	// Tabular sections
	For Each Item In ObjectDescription.TabularSections Do
		StepFillTabularSection(Context, Item.Key, Object[Item.Key], Item.Value);
	EndDo;
	
	// Post or write
	If IsDocument And Object.Posted Then
		Builder.NewLine(".Post()");
	Else
		Builder.NewLine(".Write()");
	EndIf;
	
	Builder.DecreaseIndent()
		.NewLine(";").LineBreak();
	
EndProcedure

// Prepares data for generating code by object references.
// Collects the objects, determines the generation order based on dependencies,
// and forms variable names for repeated references.
//
// Parameters:
//  ObjectReferences - Array of any reference - array of references to the objects to generate.
//  CodeGenerationParameters - see YAxCodeGenerator.CodeGenerationParameters
//
// Returns:
//  Structure - prepared data for generation:
//    * Objects - Map - references to objects.
//    * OrderedRefs - Array - ordered array of references in generation order.
//    * VariableNames - Map - variable names for repeated references.
//    * ReferenceExpressions - Map - expressions for references.
//
Function PrepareDataByReferences(ObjectReferences, CodeGenerationParameters)
	
	Result = New Structure;
	Result.Insert("Objects", New Map);
	Result.Insert("OrderedRefs", New Array);
	Result.Insert("VariableNames", New Map);
	Result.Insert("ReferenceExpressions", New Map);
	
	Duplicates = New Array;
	
	For Each Reference In ObjectReferences Do
		If Result.Objects[Reference] = Undefined Then
			Result.Objects.Insert(Reference, Reference.GetObject());
		Else
			Duplicates.Add(Reference);
		EndIf;
	EndDo;
	
	// Collect all reference values from the objects
	ReferenceValuesByObjects = CollectReferenceValuesByObjects(YAxCollections.UnloadValues(Result.Objects, "Value"));
	
	For Each Reference In Duplicates Do
		References = ReferenceValuesByObjects[Reference];
		For Each Item In References Do
			References[Item.Key] = Item.Value + 1;
		EndDo;
	EndDo;
	
	// Determine the object generation order based on dependencies
	Result.Insert("OrderedRefs", DetermineGenerationOrder(ObjectReferences, ReferenceValuesByObjects));
	
	ReferenceCounts = CountReferences(ReferenceValuesByObjects);
	
	For Each Reference In ObjectReferences Do
		ReferenceCounts.Delete(Reference);
	EndDo;
	
	Result.Insert("ReferenceExpressions", ExpressionsByReferences(ReferenceCounts, CodeGenerationParameters));
	// Form variable names for repeated references
	Result.Insert("VariableNames", FormVariableNamesForReferences(ReferenceCounts, CodeGenerationParameters.VariableNamingFormat));
	
	Return Result;
	
EndFunction

#Region CodeGenerationSteps

// Appends the YAxUnit object builder creation code to the text builder.
//
// Parameters:
//  Builder - see YAxTextUtils.TextBuilder
//  ObjectDescription - see YAxMetadata.MetadataObjectDescription
//  VariableName - String - variable name for the object builder.
//
Procedure StepObjectBuilder(Builder, ObjectDescription, VariableName)
	
	Builder.NewLineByTemplate("%1 = YAxUnit.TestData().ObjectBuilder(""%2.%3"")",
								 VariableName,
								 ObjectDescription.TypeDescription.Name,
								 ObjectDescription.Name);
	
EndProcedure

// Appends the document creation code through YAxUnit to the text builder.
//
// Parameters:
//  Builder - see YAxTextUtils.TextBuilder - text builder.
//  Document - DocumentRef - reference to the document to create.
//  VariableName - String - variable name for the document reference.
//
Procedure StepCreateDocument(Builder, Document, VariableName)
	
	Description = YAxMetadata.MetadataObjectDescription(Document);
	Expression = ReferenceCreationExpression(Document, Description);
	Builder.NewLineByTemplate("%1 = %2;", VariableName, Expression);
	
EndProcedure

// Appends the code that creates document movements by registers to the text builder.
//
// Parameters:
//  Builder - see YAxTextUtils.TextBuilder
//  MovementData - Map of String, ValueTable - movement data by registers:
//    * Key - String - register name.
//    * Value - ValueTable - movement table for the register.
//  VariableName - String - document variable name.
//
Procedure StepDocumentMovementsByRegister(Builder, MovementData, VariableName)
	
	For Each Record In MovementData Do
		Builder.LineBreak()
			.NewLine("// Movements by register " + Record.Key)
			.NewLineByTemplate("YAxUnit.TestData().MovementsBuilder(%1, ""%2"")", VariableName, Record.Key);
		
		Builder.NewLine(".Write();");
	EndDo;
	
EndProcedure

// Appends the code that fills the object tabular section to the text builder.
//
// Parameters:
//  Context - Structure - code generation context.
//  TabularSectionName - String - tabular section name.
//  Table - ValueTable - tabular section data.
//  TabularSectionAttributes - Structure - tabular section attribute description.
//
Procedure StepFillTabularSection(Context, TabularSectionName, Table, TabularSectionAttributes)
	
	If ValueIsFilled(Table) Then
		Context.Constructor
			.NewLineByTemplate(".TabularSection(""%1"")", TabularSectionName)
			.IncreaseIndent();
		StepFillTable(Context, Table, YAxCollections.UnloadValues(TabularSectionAttributes, "Value"));
		Context.Constructor.DecreaseIndent();
	EndIf;
	
EndProcedure

// Appends the code that fills a table with values to the text builder.
//
// Parameters:
//  Context - Structure - code generation context.
//  Table - ValueTable - table to fill.
//  Columns - ValueTableColumns, Undefined - table columns to process.
//            If Undefined, all table columns are used.
//
Procedure StepFillTable(Context, Table, Val Columns = Undefined)
	
	Builder = Context.Constructor;
	
	If Columns = Undefined Then
		Columns = Table.Columns;
	EndIf;
	
	For Each MovementRow In Table Do
		
		Builder.NewLine(".AddRow()")
			.IncreaseIndent();
		
		For Each Column In Columns Do
			ColumnName = Column.Name;
			Value = MovementRow[ColumnName];
			StepSetAttribute(Context, ColumnName, Value);
		EndDo;
		
		Builder.DecreaseIndent();
		
	EndDo;
	
EndProcedure

// Appends a comment about the object creation to the text builder.
//
// Parameters:
//  Builder - see YAxTextUtils.TextBuilder
//  Object - Arbitrary - metadata object.
//  ObjectDescription - see YAxMetadata.MetadataObjectDescription
//
Procedure StepObjectComment(Builder, Object, ObjectDescription)
	
	Builder.NewLineByTemplate("// Create the object %1.%2 based on %3",
								 ObjectDescription.TypeDescription.Name,
								 ObjectDescription.Name,
								 Object);
	
EndProcedure

// Appends the object attribute assignment code to the text builder.
//
// Parameters:
//  Context - Structure - code generation context.
//  Object - Arbitrary - metadata object.
//  Attributes - Structure - object attribute description.
//
Procedure StepSetAttributes(Context, Object, Attributes)
	
	For Each Item In Attributes Do
		
		If Not Item.Value.Standard Or Item.Key = "Description" Then
			Value = Object[Item.Key];
			StepSetAttribute(Context, Item.Key, Value);
		EndIf;
	EndDo;
	
EndProcedure

// Appends the code that assigns an object attribute value to the text builder.
//
// Parameters:
//  Context - Structure - code generation context.
//  AttributeName - String - attribute name.
//  Value - Arbitrary - attribute value.
//
Procedure StepSetAttribute(Context, AttributeName, Value)
	
	Builder = Context.Constructor;
	GenerationSettings = Context.GenerationSettings;
	
	If Not GenerationSettings.SkipEmptyValues Or ValueIsFilled(Value) Then
		Expression = Context.PreparedData.ReferenceExpressions[Value];
		If Expression <> Undefined Then
			Builder
				.NewLineByTemplate(".Set(""%1"", %2)", AttributeName, Expression);
		ElsIf YAxDataTypesInternal.IsRefType(TypeOf(Value)) And Not Context.GenerationSettings.UseSearch Then
			Builder
				.NewLineByTemplate(".Fake(""%1"")", AttributeName);
		Else
			Builder
				.NewLineByTemplate(".Set(""%1"", %2)", AttributeName, ValueToString(Value, Context.GenerationSettings));
		EndIf;
	EndIf;
	
EndProcedure

#EndRegion

#Region DataTypes

// Converts a type description to its string representation for use in code.
// Uses the simple form for types without qualifiers and the full form for types with qualifiers.
//
// Parameters:
//  TypeDescription - TypeDescription - type description to convert.
//
// Returns:
//  String - string representation of the TypeDescription constructor.
//
Function TypeDescriptionToConstructorString(TypeDescription)
	
	// Get the simple type string without qualifiers
	TypeArray = New Array;
	For Each CurrentType In TypeDescription.Types() Do
		TypeString = TypePresentationWithoutQualifiers(CurrentType);
		TypeArray.Add(TypeString);
	EndDo;
	TypesString = StrConcat(TypeArray, ", ");
	
	// Check whether the full form with qualifiers is required
	// The full form is used when there are qualifiers other than the default ones
	HasQualifiers = HasQualifiersInTypeDescription(TypeDescription);
	
	If HasQualifiers Then
		
		If HasNumberQualifiers(TypeDescription) Then
			// Enum values (AllowedSign, AllowedLength, DateFractions) are converted through XMLString,
			// because the implicit String() depends on the platform locale and may return names with invalid
			// characters (for example, "Variable-length" in the English locale), so the generated code does not compile.
			NumberQualifiers = StrTemplate("New NumberQualifiers(%1, %2, AllowedSign.%3)",
				TypeDescription.NumberQualifiers.Digits,
				TypeDescription.NumberQualifiers.FractionDigits,
				XMLString(TypeDescription.NumberQualifiers.AllowedSign));
		Else
			NumberQualifiers = "";
		EndIf;
		
		// For strings the qualifiers are always generated when they are set or differ from the default values
		If HasStringQualifiers(TypeDescription) Then
			// Both parameters are always specified for explicitly set qualifiers
			StringQualifiers = StrTemplate("New StringQualifiers(%1, AllowedLength.%2)",
				TypeDescription.StringQualifiers.Length,
				XMLString(TypeDescription.StringQualifiers.AllowedLength));
		Else
			StringQualifiers = "";
		EndIf;
		
		If HasDateQualifiers(TypeDescription) Then
			DateQualifiers = StrTemplate("New DateQualifiers(DateParts.%1)", XMLString(TypeDescription.DateQualifiers.DateFractions));
		Else
			DateQualifiers = "";
		EndIf;
		
		// Generate the full form with qualifier constructors
		Parameters = New Array;
		Parameters.Add("""" + TypesString + """");
		Parameters.Add(NumberQualifiers);
		Parameters.Add(StringQualifiers);
		Parameters.Add(DateQualifiers);
		
		// Remove empty parameters from the end
		While Parameters.Count() > 1 And Parameters[Parameters.UBound()] = "" Do
			Parameters.Delete(Parameters.UBound());
		EndDo;
		
		// Form the parameter string (empty parameters are represented by an empty string between commas)
		Result = "New TypeDescription(" + StrConcat(Parameters, ", ") + ")";
		
	Else
		
		// Simple form without qualifiers
		Result = "New TypeDescription(""" + TypesString + """)";
		
	EndIf;
	
	Return Result;
	
EndFunction

// Converts a value type to its string representation without qualifiers.
//
// Parameters:
//  ValueType - Type - value type to convert.
//
// Returns:
//  String - string representation of the type without qualifiers.
//
Function TypePresentationWithoutQualifiers(ValueType)
	
	TypeString = "";
	
	If YAxDataTypesInternal.IsRefType(ValueType) Then
		MetadataObjectDescription = YAxMetadata.MetadataObjectDescription(ValueType);
		TypeKind = "Ref";
		TypeString = StrTemplate("%1%2.%3", MetadataObjectDescription.TypeDescription.Name, TypeKind, MetadataObjectDescription.Name);
	Else
		TypeString = String(ValueType);
	EndIf;
	
	Return TypeString;
	
EndFunction

// Checks whether the full form of the TypeDescription constructor must be used.
// The full form is used when there are qualifiers other than the default ones.
//
// Parameters:
//  TypeDescription - TypeDescription - type description to check.
//
// Returns:
//  Boolean - True if the full constructor form must be used.
//
Function HasQualifiersInTypeDescription(TypeDescription)
	
	Return HasNumberQualifiers(TypeDescription) Or HasStringQualifiers(TypeDescription) Or HasDateQualifiers(TypeDescription);
	
EndFunction

Function HasNumberQualifiers(TypeDescription)
	
	Return TypeDescription.NumberQualifiers <> Undefined
		And (TypeDescription.NumberQualifiers.Digits > 0
			Or TypeDescription.NumberQualifiers.FractionDigits > 0
			Or TypeDescription.NumberQualifiers.AllowedSign <> AllowedSign.Any);
	
EndFunction

Function HasStringQualifiers(TypeDescription)
	
	Return TypeDescription.StringQualifiers <> Undefined
		And (TypeDescription.StringQualifiers.Length > 0 Or TypeDescription.StringQualifiers.AllowedLength <> AllowedLength.Variable);
	
EndFunction

Function HasDateQualifiers(TypeDescription)
	
	Return TypeDescription.DateQualifiers <> Undefined
		And (TypeDescription.DateQualifiers.DateFractions <> DateFractions.DateTime);
	
EndFunction

#EndRegion

#Region ReferenceValueAnalysis

// Collects all reference values from the objects and counts their usages.
//
// Parameters:
//  Objects - Array - array of object references to analyze.
//
// Returns:
//  Map of Map - a map that stores the reference values of each object:
//    * Key - any reference - reference to an object from the input array.
//    * Value - Map of Number - reference values of this object:
//      * Key - any reference - reference value.
//      * Value - Number - number of usages in this object.
Function CollectReferenceValuesByObjects(Objects)
	
	ReferenceValuesByObjects = New Map;
	
	For Each Object In Objects Do
		
		ObjectDescription = YAxMetadata.MetadataObjectDescription(Object.Ref);
		
		If ObjectDescription = Undefined Then
			Continue;
		EndIf;
		
		ObjectReferenceValues = New Map;
		
		// Analyze the object attributes
		ExtractReferencesFromAttributes(ObjectReferenceValues, Object, ObjectDescription.Attributes);
		
		// Analyze the object tabular sections
		For Each TabularSectionItem In ObjectDescription.TabularSections Do
			Table = Object[TabularSectionItem.Key];
			If ValueIsFilled(Table) Then
				ExtractReferencesFromTabularSection(ObjectReferenceValues, Table, YAxCollections.UnloadValues(TabularSectionItem.Value, "Value"));
			EndIf;
		EndDo;
		
		ReferenceValuesByObjects.Insert(Object.Ref, ObjectReferenceValues);
		
	EndDo;
	
	Return ReferenceValuesByObjects;
	
EndFunction

// Extracts reference values from the object attributes.
//
// Parameters:
//  ReferenceValues - Map of Number - resulting map of reference values for the object.
//  Object - Arbitrary - object whose attributes are analyzed.
//  Attributes - Structure - object attribute description.
//
Procedure ExtractReferencesFromAttributes(ReferenceValues, Object, Attributes)
	
	For Each Item In Attributes Do
		
		If Not Item.Value.Standard Then
			
			Value = Object[Item.Key];
			
			If ValueIsFilled(Value) And YAxDataTypesInternal.IsRefType(TypeOf(Value)) Then
				
				If ReferenceValues.Get(Value) = Undefined Then
					ReferenceValues.Insert(Value, 1);
				Else
					ReferenceValues[Value] = ReferenceValues[Value] + 1;
				EndIf;
				
			EndIf;
			
		EndIf;
		
	EndDo;
	
EndProcedure

// Extracts reference values from the object tabular section.
//
// Parameters:
//  ReferenceValues - Map of Number - resulting map of reference values for the object.
//  Table - ValueTable - object tabular section.
//  Columns - ValueTableColumns, Undefined - columns to process.
//
Procedure ExtractReferencesFromTabularSection(ReferenceValues, Table, Columns = Undefined)
	
	If Columns = Undefined Then
		Columns = Table.Columns;
	EndIf;
	
	For Each TableRow In Table Do
		
		For Each Column In Columns Do
			
			Value = TableRow[Column.Name];
			
			If ValueIsFilled(Value) And YAxDataTypesInternal.IsRefType(TypeOf(Value)) Then
				
				If ReferenceValues.Get(Value) = Undefined Then
					ReferenceValues.Insert(Value, 1);
				Else
					ReferenceValues[Value] = ReferenceValues[Value] + 1;
				EndIf;
				
			EndIf;
			
		EndDo;
		
	EndDo;
	
EndProcedure

// Determines the object generation order based on dependencies.
//
// Parameters:
//  ObjectReferences - Array - array of object references to generate.
//  ReferenceValuesByObjects - Map - collected reference values grouped by objects
//    (the result of the CollectReferenceValuesByObjects function).
//
// Returns:
//  Array - ordered array of object references in their generation order.
//
Function DetermineGenerationOrder(ObjectReferences, ReferenceValuesByObjects)
	
	Result = New Array;

	ObjectSet = New Map;
	For Each ObjectReference In ObjectReferences Do
		ObjectSet.Insert(ObjectReference, True);
	EndDo;

	ToProcess = YAxCollections.CopyArray(ObjectReferences);
	
	While ValueIsFilled(ToProcess) Do
		
		ObjectReference = FindObjectWithoutUnprocessedDependencies(ToProcess, ReferenceValuesByObjects, ObjectSet);
		
		If ObjectReference = Undefined Then
			YAxCollections.AppendArray(Result, ToProcess);
			Break;
		EndIf;
		
		Result.Add(ObjectReference);
		ObjectSet.Delete(ObjectReference);
		ToProcess.Delete(ToProcess.Find(ObjectReference));
		
	EndDo;
	
	Return Result;
	
EndFunction

// Finds an object without unprocessed dependencies.
//
// Parameters:
//  ToProcess - Array - array of objects to process.
//  ReferenceValuesByObjects - Map - reference values by objects.
//  ObjectSet - Map - set of objects that are not processed yet.
//
// Returns:
//  Any reference - reference to the found object, or Undefined if no such object was found.
//
Function FindObjectWithoutUnprocessedDependencies(ToProcess, ReferenceValuesByObjects, ObjectSet)
	
	For Each ObjectReference In ToProcess Do
		
		ObjectReferenceValues = ReferenceValuesByObjects.Get(ObjectReference);
		
		If AllDependenciesProcessed(ObjectReferenceValues, ObjectSet) Then
			Return ObjectReference;
		EndIf;
		
	EndDo;
	
	Return Undefined;
	
EndFunction

// Checks whether all dependencies of the object are already processed.
//
// Parameters:
//  ObjectReferenceValues - Map - reference values of the object.
//  ObjectSet - Map - set of objects that are not processed yet.
//
// Returns:
//  Boolean - True if all dependencies are processed, otherwise False.
//
Function AllDependenciesProcessed(ObjectReferenceValues, ObjectSet)
	
	If ObjectReferenceValues = Undefined Then
		Return True;
	EndIf;
	
	For Each ReferenceValue In ObjectReferenceValues Do
		If ObjectSet.Get(ReferenceValue.Key) <> Undefined Then
			Return False;
		EndIf;
	EndDo;
	
	Return True;
	
EndFunction

// Counts the total number of usages of each reference across all objects.
//
// Parameters:
//  ReferenceValuesByObjects - Map of Map - reference values grouped by objects:
//    * Key - any reference - object reference.
//    * Value - Map of Number - reference values of the object:
//      * Key - any reference - reference value.
//      * Value - Number - number of usages in this object.
//
// Returns:
//  Map of Number - total number of usages of each reference:
//    * Key - any reference - reference value.
//    * Value - Number - total number of usages.
//
Function CountReferences(ReferenceValuesByObjects)
	
	ReferenceCounts = New Map;
	For Each ObjectItem In ReferenceValuesByObjects Do
		
		For Each ReferenceValue In ObjectItem.Value Do
			Count = ReferenceCounts[ReferenceValue.Key];
			If Count <> Undefined Then
				ReferenceCounts[ReferenceValue.Key] = Count + ReferenceValue.Value;
			Else
				ReferenceCounts[ReferenceValue.Key] = ReferenceValue.Value;
			EndIf;
		EndDo;
		
	EndDo;
	
	Return ReferenceCounts;
	
EndFunction

// Converts all reference values to their string representation.
//
// Parameters:
//  ReferenceCounts - Map of Number - collected reference values.
//  CodeGenerationParameters - see YAxCodeGenerator.CodeGenerationParameters
//
// Returns:
//  Map of String - expressions by references.
//
Function ExpressionsByReferences(ReferenceCounts, CodeGenerationParameters)
	
	Expressions = New Map;
	
	UseSearch = CodeGenerationParameters.UseSearch;
	ConstantData = CodeGenerationParameters.ConstantData;
	InitializationCodeByTypes = CodeGenerationParameters.InitializationCodeByTypes;
	UseConstantDataSettings = CodeGenerationParameters.UseConstantDataSetting;
	UseInitializationCodeByTypes = Not CodeGenerationParameters.IgnoreInitializationCodeByTypes;
	
	For Each ObjectItem In ReferenceCounts Do
		
		Value = ObjectItem.Key;
		ValueType = TypeOf(Value);
		
		If UseInitializationCodeByTypes Then
			Expression = ValueRetrievalExpression(Value, ValueType);
			If ValueIsFilled(Expression) Then
				Expressions[Value] = Expression;
				Continue;
			EndIf;
			
		EndIf;
		
		If UseInitializationCodeByTypes And InitializationCodeByTypes[ValueType] <> Undefined Then
			Expressions[Value] = StrTemplate(InitializationCodeByTypes[ValueType], String(Value));
		ElsIf UseConstantDataSettings And ConstantData[ValueType] <> Undefined Then
			Description = YAxMetadata.MetadataObjectDescription(ValueType);
			Expressions[Value] = ReferenceLookupExpression(Value, Description, ConstantData[ValueType]);
		ElsIf ObjectItem.Value > 1 Or UseSearch Then
			Expressions[Value] = ReferenceValueToString(Value, CodeGenerationParameters);
		Else
			// Otherwise the value fiction is used
			Continue;
		EndIf;
		
	EndDo;
	
	Return Expressions;
	
EndFunction

#EndRegion

#Region Variables

// Forms variable names for references that are used more than once.
//
// Parameters:
//  ReferenceCounts - Map of Number - collected reference values.
//  VariableNamingFormat - String - see YAxCodeGenerator.VariableNamingFormats
//
// Returns:
//  Map - variable names for references:
//    * Key - String - variable name.
//    * Value - any reference - reference.
//
Function FormVariableNamesForReferences(ReferenceCounts, VariableNamingFormat)
	
	VariableNames = New Map;
	
	// Collect all references and count the total number of usages
	AllReferencesWithCount = New Map;
	
	For Each ReferenceItem In ReferenceCounts Do
		
		If ReferenceItem.Value > 1 Then
			AllReferencesWithCount.Insert(ReferenceItem.Key, True);
		EndIf;
		
	EndDo;
	
	VariableNamingFormats = YAxCodeGenerator.VariableNamingFormats();
	
	For Each ReferenceItem In AllReferencesWithCount Do
		
		Reference = ReferenceItem.Key;
		
		BaseName = VariableName(Reference, VariableNamingFormat, VariableNamingFormats);
		VariableName = NonConflictingVariableName(BaseName, VariableNames);
		
		VariableNames.Insert(VariableName, Reference);
		
	EndDo;
	
	Return VariableNames;
	
EndFunction

Function VariableName(Reference, VariableNamingFormat, VariableNamingFormats = Undefined)
	
	If VariableNamingFormats = Undefined Then
		VariableNamingFormats = YAxCodeGenerator.VariableNamingFormats();
	EndIf;
	
	If VariableNamingFormat = VariableNamingFormats.ByType Then
		VariableName = YAxMetadata.MetadataObjectDescription(Reference).Name;
	ElsIf VariableNamingFormat = VariableNamingFormats.ByPresentation Then
		VariableName = NormalizeVariableName(String(Reference));
		If IsBlankString(VariableName) Then
			VariableName = "Ref";
		EndIf;
	ElsIf VariableNamingFormat = VariableNamingFormats.ByTypeAndPresentation Then
		VariableName = YAxMetadata.MetadataObjectDescription(Reference).Name + NormalizeVariableName(String(Reference));
	Else
		Raise "Unsupported variable naming format: " + VariableNamingFormat;
	EndIf;
	
	Return VariableName;
	
EndFunction

// Forms a non-conflicting variable name by adding a numeric suffix when required.
//
// Parameters:
//  BaseName - String - base variable name.
//  VariableNames - Map - map of variable names already in use.
//
// Returns:
//  String - non-conflicting variable name.
//
Function NonConflictingVariableName(BaseName, VariableNames)
	
	Suffix = 1;
	VariableName = BaseName;
	
	While VariableNames[VariableName] <> Undefined Do
		Suffix = Suffix + 1;
		VariableName = BaseName + YAxCommon.NumberToString(Suffix);
	EndDo;
	
	Return VariableName;
	
EndFunction

// Generates the code that creates variables for repeated references at the beginning of the generated code.
//
// Parameters:
//  Context - Structure - code generation context.
//
Procedure GenerateVariables(Context)
	
	Builder = Context.Constructor;
	PreparedData = Context.PreparedData;
	
	If Not ValueIsFilled(PreparedData.VariableNames) Then
		Return;
	EndIf;
	
	OrderedVariables = OrderVariables(PreparedData);
	
	// Generate the code that creates variables for repeated references
	For Each VariableName In OrderedVariables Do
		
		Value = PreparedData.VariableNames[VariableName];
		Expression = PreparedData.ReferenceExpressions[Value];
		
		If Expression <> Undefined Then
			
			Builder.NewLineByTemplate("%1 = %2;", VariableName, Expression);
			PreparedData.ReferenceExpressions[Value] = VariableName;
			
		EndIf;
		
	EndDo;
	
	Builder.NewLine();
	
EndProcedure

// Normalizes the object presentation string for use in a variable name.
// Removes invalid characters, replaces spaces with underscores,
// and prefixes names that start with a digit.
//
// Parameters:
//  Presentation - String - object presentation.
//
// Returns:
//  String - normalized variable name that is valid for use in 1C code.
//
Function NormalizeVariableName(Presentation)
	
	Result = TrimAll(Presentation);
	
	If IsBlankString(Result) Then
		Return "";
	EndIf;
	
	// Replace spaces with underscores
	Result = StrReplace(Result, " ", "_");
	
	// Remove invalid characters, keep only letters, digits and underscores
	TempString = "";
	For Index = 1 To StrLen(Result) Do
		
		Symbol = Mid(Result, Index, 1);
		SymbolCode = CharCode(Symbol);
		
		// Letters (Russian, including Yo/yo, and Latin) and underscore
		IsSuitableSymbol = (SymbolCode >= 1040 And SymbolCode <= 1103) // Cyrillic letters U+0410-U+044F
			Or SymbolCode = 1025 Or SymbolCode = 1105 // Yo (U+0401, U+0451)
			Or (SymbolCode >= 65 And SymbolCode <= 90) // A-Z
			Or (SymbolCode >= 97 And SymbolCode <= 122) // a-z
			Or SymbolCode = 95 // Underscore
			Or (SymbolCode >= 48 And SymbolCode <= 57); // Digits
		
		If IsSuitableSymbol Then
			TempString = TempString + Symbol;
		EndIf;
		
	EndDo;
	
	Result = TempString;
	
	// If the first character is a digit, prepend an underscore
	If StrLen(Result) > 0 And CharCode(Mid(Result, 1, 1)) >= 48 And CharCode(Mid(Result, 1, 1)) <= 57 Then
		Result = "_" + Result;
	EndIf;
	
	// If the string is empty, use the default name
	If IsBlankString(Result) Then
		Result = "";
	EndIf;
	
	// Validate through YAxStrings
	If Not YAxStrings.IsValidVariableName(Result) Then
		// If the name is invalid, use the default name
		Result = "";
	EndIf;
	
	Return Result;
	
EndFunction

Function OrderVariables(PreparedData)
	
	VariableSortOrder = VariableSortOrder();
	
	Variables = New ValueTable;
	Variables.Columns.Add("VariableName");
	Variables.Columns.Add("VariableType");
	Variables.Columns.Add("Order");
	Variables.Columns.Add("RowNumber");
	
	For Each VariableItem In PreparedData.VariableNames Do
		
		Value = VariableItem.Value;
		VariableType = TypeOf(Value);
		
		VariableRow = Variables.Add();
		VariableRow.VariableName = VariableItem.Key;
		VariableRow.VariableType = VariableType;
		VariableRow.Order = YAxCollections.MapValue(VariableSortOrder, VariableType, 99);
		VariableRow.RowNumber = Variables.Count();
		
	EndDo;
	
	Variables.Sort("Order DESC, VariableType, VariableName");
	
	Return Variables.UnloadColumn("VariableName");
	
EndFunction

#EndRegion

#Region MarkdownSerialization

// Serializes a value table to the Markdown format and appends the code to the text builder.
//
// Parameters:
//  Builder - see YAxTextUtils.TextBuilder - text builder.
//  Data - ValueTable - table to serialize.
//  VariableName - String - variable name for the table in the generated code.
//
Procedure SerializeTableToMarkdown(Builder, Data, VariableName)
	
	SerializedData = New ValueTable;
	For Each Column In Data.Columns Do
		SerializedData.Columns.Add(Column.Name, New TypeDescription("String"), , StrLen(Column.Name));
	EndDo;
	
	For Each Row In Data Do
		
		NewRow = SerializedData.Add();
		For Index = 0 To Data.Columns.Count() - 1 Do
			NewRow[Index] = ValueToMarkdownString(Row[Index]);
			SerializedData.Columns[Index].Width = Max(SerializedData.Columns[Index].Width, StrLen(NewRow[Index]));
		EndDo;
		
	EndDo;
	
	Builder.NewLine(VariableName + " = ");
	MarkdownTableHeader(Builder, SerializedData.Columns, Chars.Tab);
	
	For Each Row In SerializedData Do
		MarkdownTableRow(Builder, Row, SerializedData.Columns, Chars.Tab);
	EndDo;
	
	Builder.AppendToLineEnd(""";");
	
EndProcedure

// Appends the Markdown table header to the text builder.
//
// Parameters:
//  Builder - see YAxTextUtils.TextBuilder - text builder.
//  Columns - ValueTableColumns - table columns.
//  Prefix - String - prefix for each line (for example, a tabulation).
//
Procedure MarkdownTableHeader(Builder, Columns, Prefix)
	
	RowData = New Array;
	RowData.Add(Prefix + """|");
	
	For Each Column In Columns Do
		Cell = StrTemplate(" %1 |", YAxStrings.PadRight(Column.Name, Column.Width));
		RowData.Add(Cell);
	EndDo;
	
	Builder.NewLine(StrConcat(RowData));
	
	// Separator
	RowData = New Array;
	RowData.Add(Prefix + "||");
	
	For Each Column In Columns Do
		Cell = StrTemplate(" %1 |", YAxStrings.StringOfChars("-", Column.Width));
		RowData.Add(Cell);
	EndDo;
	
	Builder.NewLine(StrConcat(RowData));
	
EndProcedure

// Appends a Markdown table row to the text builder.
//
// Parameters:
//  Builder - see YAxTextUtils.TextBuilder - text builder.
//  DataRow - ValueTableRow - table row to append.
//  Columns - ValueTableColumns - table columns.
//  Prefix - String - prefix for the line (for example, a tabulation).
//
Procedure MarkdownTableRow(Builder, DataRow, Columns, Prefix)
	
	RowData = New Array;
	RowData.Add(Prefix + "||");
	
	For Index = 0 To Columns.Count() - 1 Do
		Cell = StrTemplate(" %1 |", YAxStrings.PadRight(DataRow[Index], Columns[Index].Width));
		RowData.Add(Cell);
	EndDo;
	
	Builder.NewLine(StrConcat(RowData));
	
EndProcedure

// Converts a value to its string representation for use in a Markdown table.
//
// Parameters:
//  Value - Arbitrary - value to convert.
//
// Returns:
//  String - string representation of the value for a Markdown table.
//
Function ValueToMarkdownString(Value)
	
	Result = "";
	
	If Not ValueIsFilled(Value) Then
		Return Result;
	EndIf;
	
	CurrentType = TypeOf(Value);
	
	If CurrentType = Type("Boolean") Then
		
		Result = Format(Value, "BF=False; BT=True");
		
	ElsIf CurrentType = Type("String") Then
		
		Result = EscapeString(Value);
		
	ElsIf CurrentType = Type("Number") Then
		
		Result = Format(Value, "NG=;NDS='.'");
		
	ElsIf CurrentType = Type("Date") Then
		
		Result = Format(Value, "DF='yyyy.MM.dd HH:mm:ss';");
		
	ElsIf YAxDataTypesInternal.IsSystemEnum(CurrentType) Then
		
		Result = String(Value);
		
	ElsIf Enums.AllRefsType().ContainsType(CurrentType) Then
		
		MetadataType = Metadata.FindByType(CurrentType);
		EnumName = MetadataType.Name;
		Index = Enums[EnumName].IndexOf(Value);
		Result = Metadata.Enums[EnumName].EnumValues[Index].Name;
		
	ElsIf YAxDataTypesInternal.IsRefType(CurrentType) Then
		
		MetadataObjectDescription = YAxMetadata.MetadataObjectDescription(CurrentType);
		
		If MetadataObjectDescription = Undefined Then
			Result = StrTemplate("!Type (%1) is not supported!", CurrentType);
		ElsIf MetadataObjectDescription.TypeDescription.PredefinedItems And Value.Predefined Then
			Result = Value.PredefinedDataName;
		ElsIf YAxMetadata.IsDocument(MetadataObjectDescription) Then
			Result = TrimAll(Value.Number);
		ElsIf YAxMetadata.IsChartOfAccounts(MetadataObjectDescription) And MetadataObjectDescription.Attributes.Property("Code") Then
			Result = TrimAll(Value.Code);
		Else
			Result = EscapeString(Value.Description); // Replace one quote with two
		EndIf;
		
	Else
		
		Result = StrTemplate("!Type (%1) is not supported!", CurrentType);
		
	EndIf;
	
	Return Result;
	
EndFunction

#EndRegion

#Region Serialization

Function PrimitiveValueExpression(Value, ValueType)
	
	Result = Undefined;
	
	If ValueType = Type("Boolean") Then
		
		Result = Format(Value, "BF=False; BT=True");
		
	ElsIf ValueType = Type("String") Then
		
		EscapedDescription = EscapeString(Value);
		Result = StrTemplate("""%1""", EscapedDescription);
		
	ElsIf ValueType = Type("Number") Then
		
		Result = Format(Value, "NDS=.; NZ=0; NG=;");
		
	ElsIf ValueType = Type("Date") Then
		
		Result = "'" + Format(Value, "DF='yyyy.MM.dd HH:mm:ss';") + "'";
		
	ElsIf ValueType = Type("TypeDescription") Then
		
		Result = TypeDescriptionToConstructorString(Value);
		
	EndIf;
	
	Return Result;
	
EndFunction

Function PredefinedReferenceValueExpression(Value, ObjectDescription)
	
	Result = Undefined;
	
	If Not ValueIsFilled(Value) Then
		Result = StrTemplate("%1.%2.EmptyRef()", ObjectDescription.TypeDescription.NameCollections, ObjectDescription.Name);
	ElsIf YAxMetadata.IsEnum(ObjectDescription) Then
		
		Index = Enums[ObjectDescription.Name].IndexOf(Value);
		EnumValueName = Metadata.Enums[ObjectDescription.Name].EnumValues[Index].Name;
		Result = StrTemplate("Enums.%1.%2", ObjectDescription.Name, EnumValueName);
		
	ElsIf ObjectDescription.TypeDescription.PredefinedItems And Value.Predefined Then
		
		Result = StrTemplate("%1.%2.%3", ObjectDescription.TypeDescription.NameCollections, ObjectDescription.Name, Value.PredefinedDataName);
		
	EndIf;
	
	Return Result;
	
EndFunction

Function ReferenceLookupExpression(Value, ObjectDescription, Val LookupAttribute = Undefined)
	
	If YAxMetadata.IsDocument(ObjectDescription) Then
		Result = StrTemplate("Documents.%1.FindByNumber(""%2"", '%3')",
							  ObjectDescription.Name,
							  TrimAll(Value.Number),
							  Format(Value.Date, "DF='yyyy.MM.dd HH:mm:ss';"));
		
	Else
		MetadataObjectPath = StrTemplate("%1.%2", ObjectDescription.TypeDescription.NameCollections, ObjectDescription.Name);
		
		If LookupAttribute = Undefined Then
			LookupAttribute = ?(ObjectDescription.Attributes.Property("Code"), "Code", "Description");
		EndIf;
		
		If LookupAttribute = "Code" Then
			Result = StrTemplate("%1.FindByCode(""%2"")", MetadataObjectPath, Value.Code);
		ElsIf LookupAttribute = "Description" Then
			EscapedDescription = EscapeString(Value.Description);
			Result = StrTemplate("%1.FindByDescription(""%2"", True)", MetadataObjectPath, EscapedDescription);
		Else
			Raise StrTemplate("Unsupported lookup attribute %1 for %2", LookupAttribute, MetadataObjectPath);
		EndIf;
		
	EndIf;
	
	Return Result;
	
EndFunction

Function ReferenceCreationExpression(Value, ObjectDescription)
	
	ManagerName = StrTemplate("%1.%2", ObjectDescription.TypeDescription.NameCollections, ObjectDescription.Name);
		
	If YAxMetadata.IsDocument(ObjectDescription) Then
		Result = StrTemplate("YAxUnit.TestData().CreateDocument(""%1"")", ManagerName);
	ElsIf ObjectDescription.TypeDescription.Groups And Value.IsFolder Then
		Result = StrTemplate("YAxUnit.TestData().CreateFolder(""%1"", ""%2"")", ManagerName, String(Value));
	Else
		Result = StrTemplate("YAxUnit.TestData().CreateItem(""%1"", ""%2"")", ManagerName, String(Value));
	EndIf;
	
	Return Result;
	
EndFunction

// Converts a reference value to its string representation for use in 1C code.
// Uses different ways of obtaining the reference depending on the object type.
//
// Parameters:
//  Value - any reference - reference value to convert.
//  CodeGenerationParameters - see YAxCodeGenerator.CodeGenerationParameters
//
// Returns:
//  String - string representation of the reference in the 1C code format.
//
Function ReferenceValueToString(Value, CodeGenerationParameters)
	
	Description = YAxMetadata.MetadataObjectDescription(Value);
	
	If Description = Undefined Then
		Return Undefined;
	EndIf;
	
	Result = PredefinedReferenceValueExpression(Value, Description);
	
	If Result <> Undefined Then
		Return Result;
	EndIf;
	
	If CodeGenerationParameters.UseSearch Then
		Result = ReferenceLookupExpression(Value, Description);
	Else
		Result = ReferenceCreationExpression(Value, Description);
	EndIf;
	
	Return Result;
	
EndFunction

// Escapes special characters in a string for use in 1C code and Markdown tables.
//
// Parameters:
//  Value - String - string to escape.
//
// Returns:
//  String - escaped string.
//
Function EscapeString(Value)
	
	EscapedDescription = String(Value);
	EscapedDescription = StrReplace(EscapedDescription, Chars.LF, Chars.LF + "|");
	EscapedDescription = StrReplace(EscapedDescription, "'", "''");
	EscapedDescription = StrReplace(EscapedDescription, """", """"""); // Replace one quote with two
	
	Return EscapedDescription;
	
EndFunction

#EndRegion

#Region PluggedSettings

Function SettingsModules()
	
	Return YAxPluginsInternal.CodeGenerationSetupModules();
	
EndFunction

Function InitializationCodeByTypes()
	
	Result = New Map;
	
	For Each SettingsModule In SettingsModules() Do
		//@skip-check empty-except-statement
		Try
			YAxCollections.AppendStructure(Result, SettingsModule.InitializationCodeByTypes());
		Except
			// Ignore the error
		EndTry;
	EndDo;
	
	Return Result;
	
EndFunction

Function ConstantData()
	
	Result = New Map;
	
	For Each SettingsModule In SettingsModules() Do
		//@skip-check empty-except-statement
		Try
			YAxCollections.AppendStructure(Result, SettingsModule.ConstantData());
		Except
			// Ignore the error
		EndTry;
	EndDo;
	
	Return Result;
	
EndFunction

Function VariableSortOrder()
	
	Result = New Map;
	
	For Each SettingsModule In SettingsModules() Do
		//@skip-check empty-except-statement
		Try
			YAxCollections.AppendStructure(Result, SettingsModule.VariableSortOrder());
		Except
			// Ignore the error
		EndTry;
	EndDo;
	
	Return Result;
	
EndFunction

Function ValueRetrievalExpression(Value, ValueType)
	
	For Each SettingsModule In SettingsModules() Do
		//@skip-check empty-except-statement
		Try
			Result = SettingsModule.ValueRetrievalExpression(Value, ValueType);
			If Result <> Undefined Then
				Return Result;
			EndIf;
		Except
			// Ignore the error
		EndTry;
	EndDo;
	
	Return Undefined;
	
EndFunction

#EndRegion

#EndRegion
