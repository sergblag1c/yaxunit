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

// Returns a structure with code generation parameters for creating test data.
// The parameters configure the process of generating code in the 1C language.
//
// Returns:
//  Arbitrary - code generation parameters. The structure contains the following keys:
//              SkipEmptyValues (Boolean) - skip attributes with empty values during code generation;
//              UseSearch (Boolean) - look up existing database objects instead of creating new ones;
//              UseConstantDataSetting (Boolean) - use constant data settings from the CodeGenerationSettings module;
//              ConstantData (Map of String, Arbitrary or Undefined) - data types and their lookup methods for the constant data of the system;
//              VariableNamingFormat (String) - variable naming format (see VariableNamingFormats());
//              IgnoreInitializationCodeByTypes (Boolean) - ignore the initialization code by types settings from the CodeGenerationSettings module;
//              InitializationCodeByTypes (Map of String, Arbitrary or Undefined) - data types and the code that initializes them.
Function CodeGenerationParameters() Export

	Parameters = New Structure;
	Parameters.Insert("SkipEmptyValues", True);
	Parameters.Insert("UseSearch", True);
	Parameters.Insert("UseConstantDataSetting", True);
	Parameters.Insert("ConstantData", Undefined);
	Parameters.Insert("VariableNamingFormat", VariableNamingFormats().Property("ByType"));
	Parameters.Insert("IgnoreInitializationCodeByTypes", False);
	Parameters.Insert("InitializationCodeByTypes", Undefined);

	Return Parameters;

EndFunction

// Returns a structure with attribute assignment modes used during code generation.
// The modes define how reference values in object attributes are processed.
//
// Returns:
//  Structure - attribute assignment modes:
//  * Automatic - String - automatic mode: a lookup is performed for types from ConstantData, the rest are created
//  * Lookup - String - lookup mode: existing database data is used by number, code or description
//  * Creation - String - creation mode: all reference values are created programmatically via constructors
Function AttributeAssignmentModes() Export

	Modes = New Structure;
	Modes.Insert("Automatic", "Automatic");
	Modes.Insert("Lookup", "Lookup");
	Modes.Insert("Creation", "Creation");

	Return Modes;

EndFunction

// Returns a structure with variable naming formats used during code generation.
// The formats define how variable names are formed for objects that are used more than once.
//
// Returns:
//  Structure - variable naming formats:
//  * ByType - String - the name is formed from the object type (for example, "Products" for Catalog.Products)
//  * ByPresentation - String - the name is formed from the object presentation (for example, "UniversalTeleport")
//  * ByTypeAndPresentation - String - the name is formed as a combination of the type and the presentation (for example, "ProductsUniversalTeleport")
Function VariableNamingFormats() Export

	Formats = New Structure;
	Formats.Insert("ByType", "Based on type");
	Formats.Insert("ByPresentation", "Based on presentation");
	Formats.Insert("ByTypeAndPresentation", "Based on type and presentation");

	Return Formats;

EndFunction

// Checks whether the code generation settings module exists in the configuration.
// The CodeGenerationSettings module allows extending the code generator functionality
// by configuring constant data, initialization code by types and other parameters.
//
// Returns:
//  Boolean - True if the CodeGenerationSettings module is found in the CodeGeneration subsystem, otherwise False
Function HasCodeGenerationSettings() Export

	Return ValueIsFilled(YAxPluginsInternal.CodeGenerationSetupModuleNames());

EndFunction

#EndRegion
