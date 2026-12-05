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

// Returns the value of an object property by path.
//
// Parameters:
//  Object - Arbitrary - The object whose property is to be obtained.
//  PropertyName - String - The property path. Examples: "PropertyName.NestedPropertyName", "[2].PropertyName", "PropertyName[2].NestedPropertyName".
//              - Number - The element index. Selecting an element from the end is possible by specifying a negative index,
//                        for example: '-1' - the last element, '-2' - the one before last.
//
// Returns:
//  Arbitrary - The property value.
//
// Example:
//  Structure = New Structure("Key", "Value");
//  Result = YAxCommon.PropertyValue(Structure, "Key"); // The result will be "Value"
//  Array = New Array;
//  Array.Add("Element1");
//  Array.Add("Element2");
//  Result = YAxCommon.PropertyValue(Array, 1); // The result will be "Element2" (0-based indexing)
//  Result = YAxCommon.PropertyValue(Array, "[0]"); // The result will be "Element1"
//  Result = YAxCommon.PropertyValue(Array, -1); // The result will be "Element2" (indexing from the end)
Function PropertyValue(Object, PropertyName) Export
	
	Path = PathParts(PropertyName);
	
	Value = Object;
	For Each Part In Path Do
		
		ValueType = TypeOf(Value);
		FieldType = TypeOf(Part);
		FromMap = YAxDataTypesInternal.IsMap(ValueType);
		
		If ValueType = Type("ValueStorage") Then
#If WebClient Or ThinClient Then
			Value = YAxCommonInternalServerCall.ValueFromStorage(Value);
#Else
			Value = Value.Get();
#EndIf
		EndIf;
		
		If FieldType = Type("Number") And Part < 0 And Not FromMap Then
			Part = Value.Count() + Part;
		EndIf;
		
		If FieldType = Type("String") And Not FromMap Then
			Proxy = New Structure(Part);
			FillPropertyValues(Proxy, Value);
			Value = Proxy[Part];
		Else
			Value = Value[Part];
		EndIf;
		
	EndDo;
	
	Return Value;
	
EndFunction

#Region DateTime

// Adds the specified time interval value to the date.
//
// Parameters:
//  Date - Date - The source date.
//  Interval - Number - The value to add.
//  IntervalType - String - The interval type (year, quarter, month, day, hour, minute, second).
//
// Returns:
//  Date - The resulting date.
//
// Example:
//  SourceDate = Date(2023, 1, 15, 10, 0, 0);
//  Result = YAxCommon.AddToDate(SourceDate, 5, "day"); // The result will be 20.01.2023 10:00:00
//  Result = YAxCommon.AddToDate(SourceDate, -2, "month"); // The result will be 15.11.2022 10:00:00
//  Result = YAxCommon.AddToDate(SourceDate, 3, "hour"); // The result will be 15.01.2023 13:00:00
Function AddToDate(Date, Interval, IntervalType) Export
	
	If IsMonth(IntervalType) Then
		Result = AddMonth(Date, Interval);
	ElsIf IsQuarter(IntervalType) Then
		Result = AddMonth(Date, Interval * 3);
	ElsIf IsYear(IntervalType) Then
		Result = AddMonth(Date, Interval * 12);
	Else
		Multiplier = PeriodMultiplier(IntervalType);
		Result = Date + Multiplier * Interval;
	EndIf;
	
	Return Result;
	
EndFunction

// Returns the default object write parameters.
//
// Returns:
//  Structure - Write parameters:
//    * DataExchangeLoading - Boolean - The value of the engine option YAxContext.EngineOptions().DataExchangeLoadOnCreation.
//    * AdditionalProperties - Structure - An empty structure for additional properties.
//    * WriteMode - Undefined - The document write mode (not set by default).
//    * RefUUID - Undefined - The unique identifier for a new reference (not set by default).
Function WriteParameters() Export
	
	WriteParameters = New Structure();
	WriteParameters.Insert("DataExchangeLoading", YAxContext.EngineOptions().DataExchangeLoadOnCreation);
	WriteParameters.Insert("AdditionalProperties", New Structure);
	WriteParameters.Insert("RefUUID", Undefined);
	WriteParameters.Insert("WriteMode", Undefined);
	
	Return WriteParameters;
	
EndFunction

#EndRegion

#EndRegion

#Region Internal

#Region Numbers

// Increments the value.
//
// Parameters:
//  Value - Number - The source value.
//  Step - Number - The increment step. 1 by default.
//
// Returns:
//  Number - The increment result.
//
// Example:
//  Number = 5;
//  Result = YAxCommon.Increment(Number); // The result will be 6
//  Result = YAxCommon.Increment(Number, 2); // The result will be 8 (Number became 6 at the previous step)
//  Variable = 10;
//  YAxCommon.Increment(Variable); // Variable will become 11 (because the value is passed by reference)
Function Increment(Value, Val Step = 1) Export
	
	Value = Value + Step;
	Return Value;
	
EndFunction

// Converts a number to a string without digit group separators.
//
// Parameters:
//  Value - Number - The number to convert.
//
// Returns:
//  String - The string representation of the number.
//
// Example:
//  Number = 12345.67;
//  Result = YAxCommon.NumberToString(Number); // The result will be "12345.67"
Function NumberToString(Value) Export
	
	Return Format(Value, "NZ = 0; NG=");
	
EndFunction

#EndRegion

#Region DateTime

// Builds a human-readable presentation of a duration.
//
// Parameters:
//  Duration - Number - The duration in milliseconds.
//
// Returns:
//  String - The duration presentation in the "X.XXX sec" format.
//
// Example:
//  Ms = 12345;
//  Result = YAxCommon.DurationPresentation(Ms); // The result will be "12.345 sec"
Function DurationPresentation(Val Duration) Export
	
	Presentation = NumberToString(Int(Duration / 1000));
	Presentation = YAxStrings.AppendString(Presentation, Format(Duration % 1000, "ND=3; NLZ=;"), ".");
	
	Increment(Presentation, " sec");
	
	Return Presentation;
	
EndFunction

// Converts a universal date in milliseconds to a string representation.
//
// Parameters:
//  UniversalDateInMilliseconds - Number - The universal date in milliseconds.
//  TimeOnly - Boolean - The flag to output the time only.
//
// Returns:
//  String - The string representation of the date and time.
//
// Example:
//  DateMs = YAxCommon.CurrentUniversalDateInMilliseconds(); // Getting the current date in ms
//  ResultDateTime = YAxCommon.UniversalDatePresentation(DateMs); // "DD.MM.YYYY HH:mm:ss.ms"
//  ResultTime = YAxCommon.UniversalDatePresentation(DateMs, True); // "HH:mm:ss.ms"
Function UniversalDatePresentation(Val UniversalDateInMilliseconds = Undefined, TimeOnly = False) Export
	
	If UniversalDateInMilliseconds = Undefined Then
		UniversalDateInMilliseconds = CurrentUniversalDateInMilliseconds();
	EndIf;
	
	Multiplier = 1000;
	
	Date = '00010101' + UniversalDateInMilliseconds / Multiplier;
	Date = ToLocalTime(Date);
	
	DateFormat = ?(TimeOnly, "DF='HH:mm:ss';", "DF='dd.MM.yyyy HH:mm:ss';");
	MillisecondsFormat = "ND=3; NZ=000; NLZ=; NG=0;";
	Return StrTemplate("%1.%2", Format(Date, DateFormat), Format(UniversalDateInMilliseconds % Multiplier, MillisecondsFormat));
	
EndFunction

#EndRegion

#Region DataReading

// Reads data from a text file
//
// Parameters:
//  FileName - String - The file path
//
// Returns:
//  String - The file content
Function TextFileData(FileName) Export
	
	YAxMethodsInternal.DeprecatedMethodCall("YAxCommon.TextFileData", "YAxFiles.TextFileData", "24.12");
	Return YAxFiles.TextFileData(FileName);
	
EndFunction

// Converts a JSON string to a value
//
// Parameters:
//  JSONString - String - The JSON string.
//
// Returns:
//  Arbitrary - The value obtained from JSON.
//
// Example:
//  JSONString = "{""Key"": ""Value""}";
//  Result = YAxCommon.ValueFromJSON(JSONString); // The result will be a Structure with the property Key = "Value"
Function ValueFromJSON(JSONString) Export
	
#If Not WebClient Then
	Reader = New JSONReader;
	Reader.SetString(JSONString);
	Value = ReadJSON(Reader);
	Reader.Close();
	Return Value;
#Else
	Raise "Parsing a JSON string in the web client is not supported";
#EndIf
	
EndFunction

#EndRegion

// Checks whether a value of any data type has the property.
// If UNDEFINED is passed, the function always returns False.
//
// Parameters:
//  Variable - Arbitrary - A variable of any type whose property presence is to be checked.
//  PropertyName - String - The name of the required property.
//
// Returns:
//  Boolean - The flag of the property presence in the value.
//
// Example:
//  Structure = New Structure("Key", "Value");
//  Result = YAxCommon.VariableContainsProperty(Structure, "Key"); // The result will be True
//  Result = YAxCommon.VariableContainsProperty(Structure, "NonExistentKey"); // The result will be False
//  Result = YAxCommon.VariableContainsProperty(Undefined, "Key"); // The result will be False
Function VariableContainsProperty(Variable, PropertyName) Export
	
	If Variable = Undefined Then
		Return False;
	EndIf;
	
	// Initializing the test structure with the key (the value of the "PropertyName" variable) and an arbitrary GUID value
	CheckGUID = New UUID;
	CheckStructure = New Structure;
	CheckStructure.Insert(PropertyName, CheckGUID);
	// Filling the created structure from the passed variable value
	FillPropertyValues(CheckStructure, Variable);
	// If the structure property value is still CheckGUID, the required property was not found, and vice versa.
	Return CheckStructure[PropertyName] <> CheckGUID;
	
EndFunction

// Returns the value of a variable property of any data type.
//
// Parameters:
//  Variable - Arbitrary - A variable of any type whose property value is to be obtained.
//  PropertyName - String - The property name.
//  DefaultValue - Arbitrary - The value returned if the property is missing.
// 
// Returns:
//  Arbitrary - The property value or the default value.
//
// Example:
//  Structure = New Structure("Key", "Value");
//  Result = YAxCommon.VariableProperty(Structure, "Key"); // The result will be "Value"
//  Result = YAxCommon.VariableProperty(Structure, "NonExistentKey", "ByDefault"); // The result will be "ByDefault"
Function VariableProperty(Variable, PropertyName, DefaultValue = Undefined) Export
	
	If Variable = Undefined Then
		Return DefaultValue;
	EndIf;
	
	Structure = New Structure(PropertyName, DefaultValue);
	FillPropertyValues(Structure, Variable);
	
	Return Structure[PropertyName];
	
EndFunction

// MessageToUser
//  Builds and outputs a message
//
// Parameters:
//  MessageText - String - The message text.
//
// Example:
//  YAxCommon.MessageToUser("This is an important message!");
Procedure MessageToUser(MessageText) Export
	
	Message = New UserMessage;
	Message.Text = TrimAll(MessageText);
	Message.Message();
	
EndProcedure

// Converts a value to a JSON string.
//
// Parameters:
//  Value - Arbitrary - The value to convert.
//  UseSerializer - Boolean - The flag of using the XDTO serializer. True by default.
//  SingleLine - Boolean - The flag of building a single-line JSON. False by default.
//
// Returns:
//  String - The JSON string.
//
// Example:
//  Structure = New Structure("Key", "Value");
//  Result = YAxCommon.JSONString(Structure); // The result will be "{\n""Key"": ""Value""\n}"
//  SingleLineResult = YAxCommon.JSONString(Structure,,,, True); // The result will be "{""Key"": ""Value""}"
Function JSONString(Value, UseSerializer = True, SingleLine = False) Export
	
#If WebClient Then
	Raise YAxExceptions.MethodNotAvailable("YAxCommon.JSONString");
#Else
	JSONWriter = New JSONWriter();
	
	WriteSettings = Undefined;
	
	If SingleLine Then
		WriteSettings = New JSONWriterSettings(JSONLineBreak.None);
	EndIf;
	
	JSONWriter.SetString(WriteSettings);
	If UseSerializer Then
		XDTOSerializer.WriteJSON(JSONWriter, Value);
	Else
		WriteJSON(JSONWriter, Value);
	EndIf;
	
	Return JSONWriter.Close();
#EndIf
	
EndFunction // JSONString

// Returns a string representation of a value.
// All types except ValueTable are converted to JSON; if that fails, the standard string conversion is used.
// A value table is converted to a MarkDown formatted string.
//
// Parameters:
//  Value - Arbitrary - The value to convert.
//
// Returns:
//  String - The string representation of the value.
//
// Example:
//  Structure = New Structure("Key", "Value");
//  Result = YAxCommon.ValuePresentation(Structure); // The result will be a JSON string
//  
//  Date = CurrentDate();
//  Result = YAxCommon.ValuePresentation(Date); // The result will be the string representation of the date
//	
//	ValueTable = New ValueTable;
//	ValueTable.Columns.Add("Number", New TypeDescription("Number"));
//	ValueTable.Columns.Add("Boolean", New TypeDescription("Boolean"));
//	ValueTable.Columns.Add("Date", New TypeDescription("Date"));
//	ValueTable.Add();
//	Result = YAxCommon.ValuePresentation(ValueTable); // The result will be the string:
//																// | Number | Boolean |        Date        |
//																// |--------|---------|--------------------|
//																// |   0    |   No    | 0001.01.01 0:00:00 |
Function ValuePresentation(Value) Export
	
	#If Server Then
	If TypeOf(Value) = Type("ValueTable") Then
		Return YAxCollections.TablePresentation(Value);
	EndIf;
	#EndIf
	
	Try
		Return JSONString(Value);
	Except
		Return String(Value);
	EndTry;
	
EndFunction

// Checks whether the safe mode is enabled
//
// Returns:
//  Boolean - The flag of the enabled safe mode
Function SafeModeEnabled() Export
	
	Return YAxCommonInternalServerCall.SafeModeEnabled();
	
EndFunction

// Converts a timestamp to local time
//
// Parameters:
//  Timestamp - Number - The timestamp in milliseconds
//
// Returns:
//  Date - The local time
Function LocalTimeByTimestamp(Timestamp) Export
	
	If ValueIsFilled(Timestamp) Then
		Return ToLocalTime('00010101' + Timestamp / 1000);
	Else
		Return Undefined;
	EndIf;
	
EndFunction

// Converts a duration from milliseconds to seconds.
//
// Parameters:
//  Duration - Number - The duration in milliseconds.
//
// Returns:
//  Number - The duration in seconds.
//
// Example:
//  Ms = 1500;
//  Result = YAxCommon.DurationInSeconds(Ms); // The result will be 1.5
Function DurationInSeconds(Duration) Export
	
	Return Duration / 1000;
	
EndFunction

// Returns a module by its name.
// Performs a safe evaluation of the module name.
//
// Parameters:
//  ModuleName - String - The module name (for example, "CommonUse", "MyCommonModuleClientServer").
//
// Returns:
//  Arbitrary - The module object, or Undefined if the module was not found or an error occurred while obtaining it.
//
// Example:
//  StringFunctionsModule = YAxCommon.Module("StringFunctionsClientServer");
//  If StringFunctionsModule <> Undefined Then
//    StringLength = StringFunctionsModule.StrLength("Test");
//  EndIf;
Function Module(ModuleName) Export
	
	Return YAxMethodsInternal.EvaluateSafely(ModuleName);
	
EndFunction

// Returns the metadata object manager.
//
// Parameters:
//  Manager - String - The metadata object name (for example, "Catalog.Products", "Document.SalesOrder").
//
// Returns:
//  Arbitrary - The metadata object manager. Raises an exception if the object is not found or the method is unavailable on the client.
//
// Example:
//  #If Server Or ThickClientOrdinaryApplication Or ThickClientManagedApplication Then
//    ProductsManager = YAxCommon.Manager("Catalog.Products");
//    NewRef = ProductsManager.GetNewRef();
//  #EndIf
Function Manager(Val Manager) Export
	
#If Server Or ThickClientOrdinaryApplication Or ThickClientManagedApplication Then
	Description = YAxMetadata.MetadataObjectDescription(Manager);
	
	If Description = Undefined Then
		Raise "Non-existent metadata object, or "
			+ YAxExceptions.UnsupportedMethodParameter("YAxCommon.Manager", Manager);
	EndIf;
	
	Type = YAxDataTypesInternal.NewManagerType(Description);
	Return New(Type);
#Else
	Raise YAxExceptions.MethodNotAvailable("YAxCommon.Manager", "client");
#EndIf
	
EndFunction

// Returns the structure type from the special `__type__` attribute.
//
// Parameters:
//  Structure - Structure - The source structure that must have the `__type__` key.
//
// Returns:
//  String - The `__type__` attribute value, or an empty string if the attribute is missing.
//
// Example:
//  MyStructure = New Structure;
//  YAxCommon.SetStructureType(MyStructure, "MyObjectType");
//  Type = YAxCommon.StructureType(MyStructure); // The type will be "MyObjectType"
Function StructureType(Structure) Export
	
	Return YAxCollections.StructureValue(Structure, "__type__");
	
EndFunction

// Checks whether the structure has the specified type by comparing the `__type__` attribute value.
//
// Parameters:
//  Structure - Structure - The structure to check.
//  TypeName - String - The type name to compare with.
//
// Returns:
//  Boolean - True if the `__type__` attribute of the structure equals TypeName, otherwise False.
//
// Example:
//  MyStructure = New Structure;
//  YAxCommon.SetStructureType(MyStructure, "MyObjectType");
//  IsMyType = YAxCommon.ThisStructureHasType(MyStructure, "MyObjectType"); // IsMyType will be True
//  IsOtherType = YAxCommon.ThisStructureHasType(MyStructure, "OtherObjectType"); // IsOtherType will be False
Function ThisStructureHasType(Structure, TypeName) Export
	
	Return StructureType(Structure) = TypeName;
	
EndFunction

// Sets the structure type by writing it to the special `__type__` attribute.
//
// Parameters:
//  Structure - Structure - The structure the type is set for.
//  TypeName - String - The type name to assign to the `__type__` attribute.
//
// Example:
//  MyStructure = New Structure;
//  YAxCommon.SetStructureType(MyStructure, "MyObjectType");
//  // Now MyStructure.__type__ = "MyObjectType"
Procedure SetStructureType(Structure, TypeName) Export
	
	Structure.Insert("__type__", TypeName);
	
EndProcedure

// Suspends the execution flow for the specified number of seconds
//
// Parameters:
//  Time - Number - The pause duration in seconds, a fractional value is allowed
Procedure Sleep(Time) Export
	
	Delay = Int(1000 * Time);
	Component = YAxComponents.Sleep();
#If Server Then
	Component.Ожидать(Delay);
#Else
	If YAxMetadata.SynchronousCallsAllowed() Then
		Component.Ожидать(Delay);
	Else
		Raise "Sleep does not work on the client when synchronous calls are disabled";
	EndIf;
#EndIf
	
EndProcedure

// Outputs a message to the application console (stdout)
//
// Parameters:
//  Message - String - The message to output
Procedure ConsoleOutput(Val Message) Export
	
	Message = String(Message);
	
	Component = YAxComponents.Console();
#If Server Then
	Component.Напечатать(Message);
#Else
	If YAxMetadata.SynchronousCallsAllowed() Then
		Component.Напечатать(Message);
	Else
		Component.НачатьВызовНапечатать(YAxAsyncProcessingInternalClient.NewEmptyHandler(3), Message);
	EndIf;
#EndIf
	
EndProcedure

// Returns a template or its area.
//
// Parameters:
//  TemplateName - String - The full name of the template or template area. Possible values
//                       * A common template, for example, "CommonTemplate.YAxMetadata".
//                       * A metadata object template, for example, "Catalog.Products.PrintForm".
//                       * A template area, for example, "Catalog.Products.PrintForm.Header", "CommonTemplate.YAxMetadata.Title".
//
// Returns:
//  SpreadsheetDocument, TextDocument, BinaryData - The template or its area. The type depends on the template kind.
//                                                          Raises an exception if the template is not found.
//
// Example:
//    Spreadsheet = YAxCommon.Template("CommonTemplate.MyBeautifulReport");
//    If Spreadsheet <> Undefined Then
//      HeaderArea = YAxCommon.Template("CommonTemplate.MyBeautifulReport.Header");
//      // ... working with the template and the area ...
//    EndIf;
Function Template(TemplateName) Export
	
	Return YAxCommonInternalServerCall.Template(TemplateName);
	
EndFunction

#Region Deprecated

// Deprecated. The method has been moved to YAxStrings.AppendString
//  Concatenates strings separating them with a delimiter
//
// Parameters:
//  SourceString		 - String	 - The source string
//  AdditionalString - String	 - The string to add
//  Delimiter			 - String	 - The delimiter string, any set of characters - the delimiter between substrings
//
// Returns:
//  String - The string concatenation result
Function AppendString(SourceString, AdditionalString, Delimiter = ";") Export
	
	YAxMethodsInternal.DeprecatedMethodCall("YAxCommon.AppendString", "YAxStrings.AppendString", "24.03");
	Return YAxStrings.AppendString(SourceString, AdditionalString, Delimiter);
	
EndFunction

// Deprecated. The method has been moved to YAxStrings.SplitString
// Returns an array based on a string
//
// Parameters:
//  Value - String - The string to convert
//  Delimiter - String - The delimiter string
//
// Returns:
//  Array of String - An array of strings
//
Function SplitStringToArray(Value, Delimiter = ";") Export
	
	YAxMethodsInternal.DeprecatedMethodCall("YAxCommon.SplitStringToArray", "YAxStrings.SplitString", "24.03");
	Return YAxStrings.SplitString(Value, Delimiter);
	
EndFunction

// Deprecated. The method has been moved to YAxStrings.StringOfChars
//  Builds a string from the specified number of repeated characters
// Parameters:
//  Character - String - The repeated character
//  Count - Number - The number of repetitions
//
// Returns:
//  String - The string of repeated characters
Function BuildCharString(Character, Count) Export
	
	YAxMethodsInternal.DeprecatedMethodCall("YAxCommon.BuildCharString", "YAxStrings.StringOfChars", "24.03");
	Return YAxStrings.StringOfChars(Character, Count);
	
EndFunction

// Deprecated. The method has been moved to YAxCollections.StructureValue
// Returns the required structure field. If the field is missing, returns the default value
//
// Parameters:
//  SourceStructure - Structure - The source structure
//  FieldName - String - The structure field name
//  DefaultValue - Arbitrary - The value returned if the structure has no such field
//
// Returns:
//  Arbitrary - The value of the required structure field
Function StructureValue(SourceStructure, FieldName, DefaultValue = Undefined) Export
	
	YAxMethodsInternal.DeprecatedMethodCall("YAxCommon.StructureValue", "YAxCollections.StructureValue", "24.03");
	Return YAxCollections.StructureValue(SourceStructure, FieldName, DefaultValue);
	
EndFunction

// Deprecated. The method has been moved to YAxCollections.AppendStructure
//  A function merging two collections (with the Structure or Map types) into one structure, if possible
//
// Parameters:
//  Collection1 - Map of Arbitrary
//             - Structure
//  Collection2 - Map of Arbitrary
//             - Structure
//
// Returns:
//  Structure - The result of merging the two collections
//
Function MergeToStructure(Val Collection1, Collection2) Export
	
	YAxMethodsInternal.DeprecatedMethodCall("YAxCommon.MergeToStructure", "YAxCollections.AppendStructure", "24.03");
	If TypeOf(Collection1) <> Type("Structure") Then
		Collection1 = YAxCollections.CopyStructure(Collection1);
	EndIf;
	
	YAxCollections.AppendStructure(Collection1, Collection2);
	
	//@skip-check constructor-function-return-section
	Return Collection1;
	
EndFunction

// Deprecated. The method has been moved to YAxCollections.CopyRecursive
//  Creates a copy of the specified object instance.
//  Note:
//  The function cannot be used for object types (CatalogObject, DocumentObject, etc.).
//
// Parameters:
//  Source - Arbitrary - the object to copy.
//
// Returns:
//  Arbitrary - a copy of the object passed in the Source parameter.
//
Function CopyRecursive(Source) Export
	
	YAxMethodsInternal.DeprecatedMethodCall("YAxCommon.CopyRecursive", "YAxCollections.CopyRecursive", "24.03");
	Return YAxCollections.CopyRecursive(Source);
	
EndFunction

// Deprecated. The method has been moved to YAxCollections.CopyStructure
//  Creates a copy of a value of the Structure type
//
// Parameters:
//  Source - Structure - the structure to copy
//
// Returns:
//  Structure - a copy of the source structure.
//
Function CopyStructure(Source) Export
	
	YAxMethodsInternal.DeprecatedMethodCall("YAxCommon.CopyStructure", "YAxCollections.CopyStructure", "24.03");
	Return YAxCollections.CopyStructure(Source);
	
EndFunction

// Deprecated. The method has been moved to YAxCollections.CopyMap
//  Creates a copy of a value of the Map type.
//
// Parameters:
//  Source - Map of Arbitrary - the map to copy.
//
// Returns:
//  Map of Arbitrary - a copy of the source map.
//
Function CopyMap(Source) Export
	
	YAxMethodsInternal.DeprecatedMethodCall("YAxCommon.CopyMap", "YAxCollections.CopyMap", "24.03");
	Return YAxCollections.CopyMap(Source);
	
EndFunction

// Deprecated. The method has been moved to YAxCollections.CopyArray
//  Creates a copy of a value of the Array type.
//
// Parameters:
//  Source - Array of Arbitrary - the array to copy
//
// Returns:
//  Array of Arbitrary - a copy of the source array.
//
Function CopyArray(Source) Export
	
	YAxMethodsInternal.DeprecatedMethodCall("YAxCommon.CopyArray", "YAxCollections.CopyArray", "24.03");
	Return YAxCollections.CopyArray(Source);
	
EndFunction

// Deprecated. The method has been moved to YAxCollections.CopyValueList
//  Creates a copy of a value of the ValueList type.
//
// Parameters:
//  Source - ValueList of Arbitrary - the value list to copy
//
// Returns:
//  ValueList of Arbitrary - a copy of the source value list
//
Function CopyValueList(Source) Export
	
	YAxMethodsInternal.DeprecatedMethodCall("YAxCommon.CopyValueList", "YAxCollections.CopyValueList", "24.03");
	Return YAxCollections.CopyValueList(Source);
	
EndFunction

// Deprecated. The method has been moved to YAxCollections.UnloadValues
//
// Parameters:
//  Collection - Arbitrary
//  AttributeName - String
//
// Returns:
//  Array of Arbitrary - Unloaded values
Function UnloadValues(Collection, AttributeName) Export
	
	YAxMethodsInternal.DeprecatedMethodCall("YAxCommon.UnloadValues", "YAxCollections.UnloadValues", "24.03");
	Return YAxCollections.UnloadValues(Collection, AttributeName);
	
EndFunction

// Deprecated. The method has been moved to YAxCollections.ArrayIntersection.
//
// Parameters:
//  Collection1 - Array of Arbitrary
//  Collection2 - Array of Arbitrary
//
// Returns:
//  Array of Arbitrary - The array intersection
Function ArrayIntersection(Collection1, Collection2) Export
	
	YAxMethodsInternal.DeprecatedMethodCall("YAxCommon.ArrayIntersection", "YAxCollections.ArrayIntersection", "24.03");
	Return YAxCollections.ArrayIntersection(Collection1, Collection2);
	
EndFunction

// Deprecated. The method has been moved to YAxCollections.ValueToArray.
// Creates an array with the passed values.
//
// Parameters:
//  Value - Arbitrary - The first value to add to the array.
//  Value2 - Arbitrary - The second value to add to the array (optional).
//  Value3 - Arbitrary - The third value to add to the array (optional).
//  Value4 - Arbitrary - The fourth value to add to the array (optional).
//  Value5 - Arbitrary - The fifth value to add to the array (optional).
//  Value6 - Arbitrary - The sixth value to add to the array (optional).
//  Value7 - Arbitrary - The seventh value to add to the array (optional).
//  Value8 - Arbitrary - The eighth value to add to the array (optional).
//  Value9 - Arbitrary - The ninth value to add to the array (optional).
//  Value10 - Arbitrary - The tenth value to add to the array (optional).
//
// Returns:
//  Array of Arbitrary - An array containing the passed values.
//
// Example:
//  NumbersArray = YAxCommon.ValueToArray(1, 20, 300);
//  // NumbersArray will contain [1, 20, 300]
//  StringsArray = YAxCommon.ValueToArray("One");
//  // StringsArray will contain ["One"]
//@skip-check method-too-many-params
Function ValueToArray(Value,
		Value2 = "_!%*",
		Value3 = "_!%*",
		Value4 = "_!%*",
		Value5 = "_!%*",
		Value6 = "_!%*",
		Value7 = "_!%*",
		Value8 = "_!%*",
		Value9 = "_!%*",
		Value10 = "_!%*") Export
	
	YAxMethodsInternal.DeprecatedMethodCall("YAxCommon.ValueToArray", "YAxCollections.ValueToArray", "24.03");
	Return YAxCollections.ValueToArray(Value, Value2, Value3, Value4, Value5, Value6, Value7, Value8, Value9, Value10);
	
EndFunction

// Deprecated. The method has been moved to YAxCollections.AppendArray
// Appends one array with the elements of another array.
//
// Parameters:
//  Receiver - Array of Arbitrary - The array the elements will be added to. This array is modified.
//  Source - Array of Arbitrary - The array whose elements will be added to the receiver array.
//
// Example:
//  ReceiverArray = YAxCollections.ValueToArray(1, 2);
//  SourceArray = YAxCollections.ValueToArray(3, 4);
//  YAxCommon.AppendArray(ReceiverArray, SourceArray);
//  // Now ReceiverArray contains [1, 2, 3, 4]
Procedure AppendArray(Receiver, Source) Export
	
	YAxMethodsInternal.DeprecatedMethodCall("YAxCommon.AppendArray", "YAxCollections.AppendArray", "24.03");
	YAxCollections.AppendArray(Receiver, Source);
	
EndProcedure

// Deprecated. The method has been moved to YAxCollections.ToMap
// 	Returns a map of the passed collection elements, the values of the specified collection element field act as keys.
//
// Parameters:
// 	Collection - Arbitrary - a value for which an iterator is defined and whose element fields can be accessed using square brackets.
// 	KeyFieldName - String - the name of the collection element field that will be the map key.
// 	ValueFieldName - String - if specified, the result values will be the values of the corresponding collection element fields rather than the elements themselves.
// Returns:
// 	Map of Arbitrary - the resulting map.
Function ToMap(Collection, KeyFieldName, ValueFieldName = Undefined) Export
	
	YAxMethodsInternal.DeprecatedMethodCall("YAxCommon.ToMap", "YAxCollections.ToMap", "24.03");
	Return YAxCollections.ToMap(Collection, KeyFieldName, ValueFieldName);
	
EndFunction

// Deprecated. The method has been moved to YAxCollections.ToStructure.
// Returns a structure of the passed collection elements,
// the values of the specified collection element field act as keys.
//
// Parameters:
//  Collection - Arbitrary - The collection (for example, Array, ValueTable) whose elements allow obtaining a value by field name.
//                           The collection iterator must be available.
//  KeyFieldName - String - The name of the collection element field whose value will be used as a key in the resulting Structure.
//  ValueFieldName - String - The name of the collection element field whose value will be used as a value in the resulting Structure.
//                             If the parameter is not specified, the collection element itself is used as the value.
//
// Returns:
//  Structure of Arbitrary - A new structure where the keys are the values of the `KeyFieldName` field,
//                               and the values are either the collection elements themselves or the values of the `ValueFieldName` field.
Function ToStructure(Collection, KeyFieldName, ValueFieldName = Undefined) Export
	
	YAxMethodsInternal.DeprecatedMethodCall("YAxCommon.ToStructure", "YAxCollections.ToStructure", "24.03");
	Return YAxCollections.ToStructure(Collection, KeyFieldName, ValueFieldName);
	
EndFunction

// Deprecated. ModuleMethodExists
// Checks whether a public (export) method exists in a module
//
// Parameters:
//  ModuleName - String - The module name whose method is to be searched for
//  MethodName - String - The name of the method to search for
//  ParametersCount - Number - The number of method parameters, alas it does not affect the check in any way
//  Cache - Boolean - The flag of caching the check result
//
// Returns:
//  Boolean - The method was found
Function ModuleMethodExists(ModuleName, MethodName, ParametersCount = 0, Cache = True) Export
	
	YAxMethodsInternal.DeprecatedMethodCall("YAxCommon.ModuleMethodExists", Undefined, "24.03");
	Return YAxMethodsInternal.ModuleMethodExists(ModuleName, MethodName, Cache);
	
EndFunction

// Deprecated. Use YAxMethodsInternal.ObjectMethodExists instead.
// Checks whether a public (export) method exists in an object.
//
// Parameters:
//  Object - Arbitrary - The object whose method presence is to be checked.
//  MethodName - String - The name of the required method.
//
// Returns:
//  Boolean - True if an export method with the specified name exists in the object, otherwise False.
//
// Example:
//  Array = New Array;
//  If YAxCommon.ObjectMethodExists(Array, "Add") Then
//    MessageToUser("The Add method exists in the array.");
//  EndIf;
Function ObjectMethodExists(Object, MethodName) Export
	
	YAxMethodsInternal.DeprecatedMethodCall("YAxCommon.ObjectMethodExists", Undefined, "24.03");
	Return YAxMethodsInternal.ObjectMethodExists(Object, MethodName);
	
EndFunction

// Deprecated. Use YAxMethodsInternal.ExecuteObjectMethodWithErrorHandling or a configuration method call instead.
// Executes a method by its full name
//
// Parameters:
//  FullMethodName - String - The full method name
//  Parameters - Array of Arbitrary - The method parameters
//  Object - Arbitrary - The object whose method is executed; if not specified, a configuration method is executed
//
// Returns:
//  Arbitrary - The method execution result
Function ExecuteMethod(FullMethodName, Parameters = Undefined, Object = Undefined) Export
	
	YAxMethodsInternal.DeprecatedMethodCall("YAxCommon.ExecuteMethod", Undefined, "24.03");
	If Object <> Undefined Then
		Return YAxMethodsInternal.ExecuteObjectMethodWithErrorHandling(Object, FullMethodName, Parameters);
	Else
		Return YAxMethodsInternal.ExecuteConfigurationMethodWithErrorHandling(FullMethodName, , Parameters);
	EndIf;
	
EndFunction

// Deprecated. Use YAxMethodsInternal.EvaluateSafely instead.
// Evaluates an expression suppressing exceptions
//
// Parameters:
//  Expression - String - The expression to evaluate
//
// Returns:
//  Arbitrary - The evaluation result, or Undefined if the evaluation failed
Function EvaluateSafely(Expression) Export
	
	YAxMethodsInternal.DeprecatedMethodCall("YAxCommon.EvaluateSafely", Undefined, "24.03");
	Return YAxMethodsInternal.EvaluateSafely(Expression);
	
EndFunction

// Deprecated. Use YAxDataTypesInternal.TypePresentation instead.
// Returns the string representation of a value type.
//
// Parameters:
//  Type - Type - The type whose string representation is to be obtained.
//
// Returns:
//  String - The string representation of the type (for example, "Number", "String", "DocumentRef.SalesOrder").
//
// Example:
//  NumberPresentation = YAxCommon.TypePresentation(Type("Number")); // The result will be "Number"
//  DatePresentation = YAxCommon.TypePresentation(TypeOf(CurrentDate())); // The result will be "Date"
Function TypePresentation(Type) Export
	
	YAxMethodsInternal.DeprecatedMethodCall("YAxCommon.TypePresentation", Undefined, "24.03");
	Return YAxDataTypesInternal.TypePresentation(Type);
	
EndFunction

// Deprecated. Any reference type description.
//
// Returns:
//  TypeDescription - The any reference type description
Function AnyRefTypeDescription() Export
	
	YAxMethodsInternal.DeprecatedMethodCall("YAxCommon.AnyRefTypeDescription", Undefined, "24.03");
	Return YAxDataTypesInternal.AnyRefTypeDescription();
	
EndFunction

#EndRegion

#EndRegion

#Region Private

// Splits a property path string into an array of parts.
// Supports element access by index (including negative indexes for arrays) and access to nested object properties.
//
// Parameters:
//  Chain - String, Number - A string representing the property path (for example, "PropertyName.NestedProperty[0].AnotherProperty")
//                           or a numeric index for direct access to an array element.
//
// Returns:
//  Array of Arbitrary - An array containing the path parts. String parts represent property names,
//                            numeric parts - element access indexes.
//
// Example:
//  Path1 = YAxCommon.PathParts("Counterparty.MainContract.Name");
//  // Path1 will contain ["Counterparty", "MainContract", "Name"]
//
//  Path2 = YAxCommon.PathParts("Products[0].Price");
//  // Path2 will contain ["Products", 0, "Price"]
//
//  Path3 = YAxCommon.PathParts(1);
//  // Path3 will contain [1]
Function PathParts(Chain) Export
	
	PropertyPath = New Array();
	
	PathType = TypeOf(Chain);
	
	If PathType = Type("String") Then
		
		Parts = StrSplit(Chain, ".");
		
		For Each Part In Parts Do
			
			If ContainsIndex(Part) Then
				
				ExtractIndex(Part, PropertyPath);
				
			Else
				
				PropertyPath.Add(Part);
				
			EndIf;
			
		EndDo;
		
	Else
		
		PropertyPath.Add(Chain);
		
	EndIf; // BSLLS:IfElseIfEndsWithElse-off
	
	Return PropertyPath;
	
EndFunction

// Checks whether the property name contains an index
//
// Parameters:
//  PropertyName - String - The property name
//
// Returns:
//  Boolean - The flag of the index presence
Function ContainsIndex(PropertyName)
	
	Return StrFind(PropertyName, "[") > 0 And StrEndsWith(PropertyName, "]");
	
EndFunction

// Extracts indexes from the property name
//
// Parameters:
//  PropertyName - String - The property name
//  PathBlocks - Array of String - The array to store path blocks in
Procedure ExtractIndex(PropertyName, PathBlocks)
	
	IndexPosition = StrFind(PropertyName, "[");
	
	If IndexPosition > 1 Then
		PathBlocks.Add(Left(PropertyName, IndexPosition - 1));
	EndIf;
	
	While IndexPosition > 0 Do
		
		ClosingPosition = StrFind(PropertyName, "]", , IndexPosition);
		IndexString = Mid(PropertyName, IndexPosition + 1, ClosingPosition - IndexPosition - 1);
		Index = Number(IndexString);
		PathBlocks.Add(Index);
		
		IndexPosition = StrFind(PropertyName, "[", , ClosingPosition);
		
	EndDo;
	
EndProcedure

Function PeriodMultiplier(IntervalType)
	
	Multipliers = YAxInternalReusable.IntervalMultipliers();
	Return Multipliers[IntervalType];
	
EndFunction

// Checks whether the interval is a month
//
// Parameters:
//  IntervalType - String - The interval type
//
// Returns:
//  Boolean - The flag that the interval is a month
Function IsMonth(IntervalType)
	
	Return StrCompare(IntervalType, "month") = 0
		Or StrCompare(IntervalType, "months") = 0;
	
EndFunction

// Checks whether the interval is a quarter
//
// Parameters:
//  IntervalType - String - The interval type
//
// Returns:
//  Boolean - The flag that the interval is a quarter
Function IsQuarter(IntervalType)
	
	Return StrCompare(IntervalType, "quarter") = 0
		Or StrCompare(IntervalType, "quarters") = 0;
	
EndFunction

// Checks whether the interval is a year
//
// Parameters:
//  IntervalType - String - The interval type
//
// Returns:
//  Boolean - The flag that the interval is a year
Function IsYear(IntervalType)
	
	Return StrCompare(IntervalType, "year") = 0
		Or StrCompare(IntervalType, "years") = 0;
	
EndFunction

#EndRegion
