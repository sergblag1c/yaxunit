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

// NOTE ON DEFERRED CALL NAMES.
// The calls into YAxCommonInternalServerCall keep the Russian method names until that module is
// translated; they are renamed together with it, in the same step.

#Region Internal

// Computes a hash using the md5 algorithm.
//
// Parameters:
//  Data - String, BinaryData - The data to hash
//
// Returns:
//  String
//
Function MD5Hash(Data) Export
	
	Return YAxCommonInternalServerCall.MD5Hash(Data);
	
EndFunction

// Creates an array with the passed values.
// 
// Parameters:
//  DefaultValue - Arbitrary - The value substituted for the omitted parameters
//  Value1 - Arbitrary
//  Value2 - Arbitrary
//  Value3 - Arbitrary
//  Value4 - Arbitrary
//  Value5 - Arbitrary
//  Value6 - Arbitrary
//  Value7 - Arbitrary
//  Value8 - Arbitrary
//  Value9 - Arbitrary
//  Value10 - Arbitrary
// 
// Returns:
//  Array of Arbitrary - The array of the passed values
//
//@skip-check method-too-many-params
// BSLLS:NumberOfOptionalParams-off
// BSLLS:NumberOfParams-off
// BSLLS:DuplicateStringLiteral-off
Function ValueInArrayOrDefault(DefaultValue,
									Value1,
									Value2 = "_!%*",
									Value3 = "_!%*",
									Value4 = "_!%*",
									Value5 = "_!%*",
									Value6 = "_!%*",
									Value7 = "_!%*",
									Value8 = "_!%*",
									Value9 = "_!%*",
									Value10 = "_!%*") Export
	
	EmptyValueFlag = "_!%*";
	
	Values = New Array(10);
	Values[0] = Value1;
	Values[1] = Value2;
	Values[2] = Value3;
	Values[3] = Value4;
	Values[4] = Value5;
	Values[5] = Value6;
	Values[6] = Value7;
	Values[7] = Value8;
	Values[8] = Value9;
	Values[9] = Value10;
	
	Result = New Array;
	
	For Index = -9 To 0 Do
		If Values[-Index] <> EmptyValueFlag Then
			Result = New Array(1 - Index);
			Break;
		EndIf;
	EndDo;
	
	For Index = 0 To Result.UBound() Do
		If Values[Index] <> EmptyValueFlag Then
			Result[Index] = Values[Index];
		Else
			Result[Index] = DefaultValue;
		EndIf;
	EndDo;
	
	Return Result;
	
EndFunction
// BSLLS:DuplicateStringLiteral-on
// BSLLS:NumberOfParams-on
// BSLLS:NumberOfOptionalParams-on

Procedure UnpackTemplate(TemplateName, Folder) Export
	
#If WebClient Then
	Raise YAxExceptions.MethodNotAvailable("YAxCommonInternal.UnpackTemplate");
#Else
	Data = YAxCommon.Template(TemplateName);
	Stream = Data.OpenStreamForRead();
	Try
		Archive = New ZipFileReader(Stream);
		Archive.ExtractAll(Folder);
		Archive.Close();
		Stream.Close();
	Except
		Raise "Failed to unpack the template: " + ErrorDescription();
	EndTry;
#EndIf
	
EndProcedure

Function ObjectPresentation(Object, Val Level = 1, ObjectPresentationValue = Undefined) Export
	
	ObjectType = TypeOf(Object);
	Presentation = "";
	
	If ObjectType = Type("Structure") Or ObjectType = Type("Map") Then
		
		Presentation = Indent(Level) + StructurePresentation(Object, Level);
		
	ElsIf ObjectType = Type("Array") Then
		
		Presentation = "[" + ArrayPresentation(Object, Level) + "]";
		
	ElsIf ObjectType = Type("Number") Then
		
		Presentation = YAxCommon.NumberToString(Object);
		
	ElsIf ObjectType = Type("Date") Then
		
		Presentation = Format(Object, "DF=""dd.MM.yyyy HH:mm:ss""");
		
	ElsIf ObjectType = Type("Boolean") Then
		
		Presentation = String(Object);
		
	ElsIf ObjectType = Type("String") Then
		
		Presentation = Object;
		
	Else
		
		Presentation = StrTemplate("%1 (%2)", Object, YAxDataTypesInternal.TypePresentation(ObjectType)); // For references
		
	EndIf;
	
	If IsBlankString(Presentation) Then
		
		Presentation = "<Empty>";
		
	EndIf;
	
	Return Presentation;
	
EndFunction

#EndRegion

#Region Private

Function StructurePresentation(Value, Level)
	
	Lines = New Array();
	
	For Each Item In Value Do
		Lines.Add(StrTemplate("%1: %2", Item.Key, ObjectPresentation(Item.Value, Level + 1)));
	EndDo;
	
	Separator = Chars.LF + Indent(Level);
	Return Separator + "- " + StrConcat(Lines, Separator + "- ");
	
EndFunction

Function ArrayPresentation(Value, Level)
	
	Lines = New Array();
	
	For Each Item In Value Do
		Lines.Add(ObjectPresentation(Item, Level + 1));
	EndDo;
	
	Separator = Chars.LF + Indent(Level);
	Return Separator + StrConcat(Lines, Separator);
	
EndFunction

Function Indent(Level)
	
	SpaceCount = 4;
	Return YAxStrings.StringOfChars(" ", Level * SpaceCount);
	
EndFunction

#EndRegion
