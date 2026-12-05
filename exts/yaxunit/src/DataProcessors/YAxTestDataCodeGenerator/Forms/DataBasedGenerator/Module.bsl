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

#Region FormEventHandlers

&AtServer
Procedure OnCreateAtServer(Cancel, StandardProcessing)
	
	SetupSettingsPage();
	
EndProcedure

&AtClient
Procedure OnOpen(Cancel)
	
	UpdateAttributeAssignmentModeDescription();
	UpdateVariableNamingFormatDescription();
	
EndProcedure

#EndRegion

#Region FormHeaderItemsEventHandlers

&AtClient
Procedure SettingsAttributeAssignmentModeOnChange(Item)
	
	UpdateAttributeAssignmentModeDescription();
	
EndProcedure

&AtClient
Procedure SettingsVariableNamingFormatOnChange(Item)
	
	UpdateVariableNamingFormatDescription();
	
EndProcedure

#EndRegion

#Region FormCommandsEventHandlers

&AtClient
Procedure GenerateText(Command)
	
	GenerateTextAtServer();
	
EndProcedure

#EndRegion

#Region Private

&AtServer
Procedure SetupSettingsPage()
	
	HasCodeGenerationSettings = YAxCodeGenerator.HasCodeGenerationSettings();
	
	AttributeModes = YAxCodeGenerator.AttributeAssignmentModes();
	VariableFormats = YAxCodeGenerator.VariableNamingFormats();
	
	SettingsAttributeAssignmentMode = AttributeModes.Automatic;
	SettingsVariableNamingFormat = VariableFormats.ByType;

	If Not HasCodeGenerationSettings Then
		SettingsAttributeAssignmentMode = AttributeModes.Creation;
		AttributeModes.Delete("Automatic");
	EndIf;
	
	For Each ModeItem In AttributeModes Do
		Items.SettingsAttributeAssignmentModeField.ChoiceList.Add(ModeItem.Value, ModeItem.Value);
	EndDo;
	
	For Each FormatItem In VariableFormats Do
		Items.SettingsVariableNamingFormatField.ChoiceList.Add(FormatItem.Value, FormatItem.Value);
	EndDo;
	
	If Not HasCodeGenerationSettings Then
		Items.SettingsIgnoreInitializationCodeByTypesField.Visible = False;
		SettingsIgnoreInitializationCodeByTypes = False;
	EndIf;
	
EndProcedure

&AtServer
Function MarkedObjects()
	
	MarkedReferences = New Array;
	
	For Each DataItem In Data Do
		If DataItem.Check Then
			MarkedReferences.Add(DataItem.Value);
		EndIf;
	EndDo;
	
	Return MarkedReferences;
	
EndFunction

&AtServer
Procedure GenerateTextAtServer()
	
	HasCodeGenerationSettings = YAxCodeGenerator.HasCodeGenerationSettings();
	
	MarkedReferences = MarkedObjects();
	Modes = YAxCodeGenerator.AttributeAssignmentModes();
	
	CodeGenerationParameters = YAxCodeGenerator.CodeGenerationParameters();
	CodeGenerationParameters.SkipEmptyValues = SettingsSkipEmptyValues;
	CodeGenerationParameters.UseSearch = SettingsAttributeAssignmentMode = Modes.Lookup;
	CodeGenerationParameters.UseConstantDataSetting = HasCodeGenerationSettings And SettingsAttributeAssignmentMode = Modes.Automatic;
	CodeGenerationParameters.VariableNamingFormat = SettingsVariableNamingFormat;
	CodeGenerationParameters.IgnoreInitializationCodeByTypes = Not HasCodeGenerationSettings Or SettingsIgnoreInitializationCodeByTypes;
	
	Result = YAxCodeGeneratorInternalServer.CodeByObjectReferences(MarkedReferences, CodeGenerationParameters);
	
EndProcedure

&AtClient
Procedure UpdateAttributeAssignmentModeDescription()
	
	Modes = YAxCodeGenerator.AttributeAssignmentModes();
	
	If SettingsAttributeAssignmentMode = Modes.Automatic Then
		Description = "Automatic mode. A lookup is performed for the types listed in CodeGenerationSettings.ConstantData, the rest are created";
	ElsIf SettingsAttributeAssignmentMode = Modes.Lookup Then
		Description = "Existing database data is used. The lookup is performed by number, code or description";
	ElsIf SettingsAttributeAssignmentMode = Modes.Creation Then
		Description = "Programmatically created data is used";
	Else
		Description = "Unknown mode";
	EndIf;
	
	Items.SettingsAttributeAssignmentModeField.ToolTip = Description;
	
EndProcedure

&AtClient
Procedure UpdateVariableNamingFormatDescription()
	
	Formats = YAxCodeGenerator.VariableNamingFormats();
	SuffixDescription = "Additionally, if a variable with the same name already exists, a numeric suffix is added: 'Products', 'Products2', 'Products3'";
	If SettingsVariableNamingFormat = Formats.ByType Then
		Description = "The variable name is formed from the value type.
		|For example, for the value 'Catalog.Products.Universal teleport' the variable name will be 'Products'.
		|
		|" + SuffixDescription;
	ElsIf SettingsVariableNamingFormat = Formats.ByPresentation Then
		Description = "The variable name is formed from the value presentation.
		|If the presentation starts with a digit, the '_' character is added.
		|For example, for the value 'Catalog.Products.Universal teleport' the variable name will be 'UniversalTeleport'.
		|
		|" + SuffixDescription;
	ElsIf SettingsVariableNamingFormat = Formats.ByTypeAndPresentation Then
		Description = "The variable name is formed from the value type and presentation.
		|For example, for the value 'Catalog.Products.Universal teleport' the variable name will be 'ProductsUniversalTeleport'.
		|
		|" + SuffixDescription;
	Else
		Description = "Unknown format";
	EndIf;
	
	Items.SettingsVariableNamingFormatField.ToolTip = Description;
	
EndProcedure

#EndRegion