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

#If Server Or ThickClientOrdinaryApplication Then

#Region Internal

// Generates the code that writes the document movements.
//
// Parameters:
//  Document             - DocumentRef - document the movements are generated for
//  Registers            - Array of String - register names
//  GenerationParameters - Structure - see DataProcessors.YAxCodeGenerator.GenerateCodeByObjectRefs
//
// Returns:
//   String - generated code.
//
Function GenerateMovementsCode(Document, Registers, GenerationParameters) Export
	
	CodeFormats = CodeFormats();
	If GenerationParameters.CodeType = CodeFormats.MainCode Then
		Raise "Generating movements for the ""Main code"" format is not supported";
	EndIf;
	
	MovementsData = New Map();
	For Each RegisterName In Registers Do
		//@skip-check query-in-loop
		RegisterData = DocumentMovements(Document, RegisterName);
		If ValueIsFilled(RegisterData) Then
			MovementsData.Insert(RegisterName, RegisterData);
		EndIf;
	EndDo;
	
	If GenerationParameters.CodeType = CodeFormats.YAxUnitMarkdownTable Then
		
		Return GenerateMovementsCodeInMarkdownFormat(Document, MovementsData);
		
	ElsIf GenerationParameters.CodeType = CodeFormats.YAxUnitObjectBuilder Then
		
		Return GenerateMovementsCodeInBuilderFormat(Document, MovementsData);
		
	Else
		Raise "Unsupported format";
	EndIf;
	
EndFunction

#EndRegion

#Region Private

Function CodeFormats()
	
	Return New Structure("MainCode, YAxUnitObjectBuilder, YAxUnitMarkdownTable",
							"MainCode",
							"YAxUnitObjectBuilder",
							"YAxUnitMarkdownTable");
	
EndFunction

Function GenerateMovementsCodeInMarkdownFormat(Document, MovementsData)
	
	Lines = New Array();
	Lines.Add("LoadParameters = YAxUnit.TestData().TemplateLoadParameters();");
	Lines.Add(DocumentCreationLine(Document, "DocumentRef"));
	For Each Record In MovementsData Do
		
		Lines.Add();
		Lines.Add("// Movements for the register " + Record.Key);
		
		SerializeTableToMarkdown(Lines, Record.Value, "TableData");
		
		Lines.Add(StrTemplate("YAxUnit.TestData().LoadMovementsFromTemplate(DocumentRef, ""%1"", TableData, ,LoadParameters);",
								Record.Key));
		
	EndDo;
	
	Return StrConcat(Lines, Chars.LF);
	
EndFunction

Function GenerateMovementsCodeInBuilderFormat(Document, MovementsData)
	
	Lines = New Array();
	Lines.Add(DocumentCreationLine(Document, "DocumentRef"));
	
	For Each Record In MovementsData Do
		Lines.Add();
		Lines.Add("// Movements for the register " + Record.Key);
		Lines.Add(StrTemplate("YAxUnit.TestData().MovementsBuilder(DocumentRef, ""%1"")", Record.Key));
		
		For Each MovementRow In Record.Value Do
			Lines.Add("	.AddRow()");
			
			For Each Column In Record.Value.Columns Do
				Value = MovementRow[Column.Name];
				If ValueIsFilled(Value) Then
					Lines.Add(StrTemplate("		.Set(""%1"", %2)",
						Column.Name,
						ValueToString(Value)));
				EndIf;
			EndDo;
			
		EndDo;
		
		Lines.Add("	.Write();");
	EndDo;
	
	Return StrConcat(Lines, Chars.LF);
	
EndFunction

Function DocumentCreationLine(Document, VariableName)
	
	Description = YAxMetadata.MetadataObjectDescription(Document);
	Return StrTemplate("%1 = YAxUnit.TestData().CreateDocument(""%2.%3"");", VariableName, Description.TypeDescription.NameCollections, Description.Name);
	
EndFunction

#Region MarkdownSerialization

Procedure SerializeTableToMarkdown(Lines, Data, VariableName)
	
	SerializedData = New ValueTable();
	For Each Column In Data.Columns Do
		SerializedData.Columns.Add(Column.Name, New TypeDescription("String"), , StrLen(Column.Name));
	EndDo;
	
	For Each DataRow In Data Do
		
		NewRow = SerializedData.Add();
		For Index = 0 To Data.Columns.Count() - 1 Do
			NewRow[Index] = ValueToStringMarkdown(DataRow[Index]);
			SerializedData.Columns[Index].Width = Max(SerializedData.Columns[Index].Width, StrLen(NewRow[Index]));
		EndDo;
		
	EndDo;
	
	Lines.Add(VariableName + " = ");
	MarkdownTableHeader(Lines, SerializedData.Columns, Chars.Tab);
	
	For Each DataRow In SerializedData Do
		MarkdownTableRow(Lines, DataRow, SerializedData.Columns, Chars.Tab);
	EndDo;
	
	Lines[Lines.UBound()] = Lines[Lines.UBound()] + """;";
	
EndProcedure

Procedure MarkdownTableHeader(Lines, Columns, Prefix)
	
	LineData = New Array;
	LineData.Add(Prefix + """|");
	
	For Each Column In Columns Do
		Cell = StrTemplate(" %1 |", PadString(Column.Name, Column.Width));
		LineData.Add(Cell);
	EndDo;
	
	Lines.Add(StrConcat(LineData));
	
	// Separator
	LineData = New Array;
	LineData.Add(Prefix + "||");
	
	For Each Column In Columns Do
		Cell = StrTemplate(" %1 |", YAxStrings.StringOfChars("-", Column.Width));
		LineData.Add(Cell);
	EndDo;
	
	Lines.Add(StrConcat(LineData));
	
EndProcedure

Procedure MarkdownTableRow(Lines, DataRow, Columns, Prefix)
	
	LineData = New Array;
	LineData.Add(Prefix + "||");
	
	For Index = 0 To Columns.Count() - 1 Do
		Cell = StrTemplate(" %1 |", PadString(DataRow[Index], Columns[Index].Width));
		LineData.Add(Cell);
	EndDo;
	
	Lines.Add(StrConcat(LineData));
	
EndProcedure

Function ValueToStringMarkdown(Value) Export
	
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
		
		TypeMetadata = Metadata.FindByType(CurrentType);
		EnumName = TypeMetadata.Name;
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
			Result = StrReplace(Value.Description, """", """"""); // Replace one quote with two
		EndIf;
		
	Else
		
		Result = StrTemplate("!Type (%1) is not supported!", CurrentType);
		
	EndIf;
	
	Return Result;
	
EndFunction

#EndRegion

#Region Serialization

Function ValueToString(Value, AdditionalComment = Undefined) Export
	
	Result = "Undefined";
	If Not ValueIsFilled(Value) Then
		Return Result;
	EndIf;
	
	CurrentType = TypeOf(Value);
	
	If CurrentType = Type("Boolean") Then
		
		Result = Format(Value, "BF=False; BT=True");
		
	ElsIf CurrentType = Type("String") Then
		
		EscapedDescription = EscapeString(Value);
		
		Result = "NStr(""en = '" + EscapedDescription + "'"")";
		
	ElsIf CurrentType = Type("Number") Then
		
		Result = Format(Value, "NG=;NDS='.'");
		
	ElsIf CurrentType = Type("Date") Then
		
		Result = "'" + Format(Value, "DF='yyyy.MM.dd HH:mm:ss';") + "'";
		
	ElsIf Enums.AllRefsType().ContainsType(CurrentType) Then
		TypeMetadata = Metadata.FindByType(CurrentType);
		EnumName = TypeMetadata.Name;
		Index = Enums[EnumName].IndexOf(Value);
		EnumValueName = Metadata.Enums[EnumName].EnumValues[Index].Name;
		Result = "Enums." + EnumName + "." + EnumValueName;
		
		AdditionalComment = " // Other options: " + EnumOptionsToString(Metadata.Enums[EnumName].EnumValues,
			", ", EnumValueName);
		
	ElsIf Documents.AllRefsType().ContainsType(CurrentType) Then
		Description = YAxMetadata.MetadataObjectDescription(CurrentType);
		Result = StrTemplate("Documents.%1.FindByNumber(""%2"", '%3')",
							  Description.Name,
							  TrimAll(Value.Number),
							  Format(Value.Date, "DF='yyyy.MM.dd HH:mm:ss';"));
		
	ElsIf YAxDataTypesInternal.IsRefType(CurrentType) Then
		Description = YAxMetadata.MetadataObjectDescription(CurrentType);
		MetadataObjectPath = StrTemplate("%1.%2", Description.TypeDescription.NameCollections, Description.Name);
		
		If YAxMetadata.IsCatalog(Description) And Value.Predefined Then
			Result = StrTemplate("%1.%2", MetadataObjectPath, Value.PredefinedDataName);
			
			TypeMetadata = Metadata.FindByType(CurrentType);
			PredefinedOptionsString = PredefinedOptionsToString(TypeMetadata.GetPredefinedNames(),
				", ",
				Value.PredefinedDataName);
			AdditionalComment = ?(PredefinedOptionsString = "", "", " // Other predefined options: " + PredefinedOptionsString);
		ElsIf YAxMetadata.IsChartOfAccounts(Description) And Description.Attributes.Property("Code") Then
			Result = StrTemplate("%1.FindByCode(""%2"")", MetadataObjectPath, Value.Code);
			AdditionalComment = " // " + Value.Description;
		Else
			EscapedDescription = StrReplace(Value.Description, """", """"""); // Replace one quote with two
			Result = StrTemplate("%1.FindByDescription(""%2"", True)", MetadataObjectPath, EscapedDescription);
		EndIf;
		
	ElsIf CurrentType = Type("TypeDescription") Then
		
		If Value = New TypeDescription("Boolean") Then
		
			Result = "New TypeDescription(""Boolean"")";
			
		ElsIf Value = New TypeDescription("Number") Then
			
			Result = "New TypeDescription(""Number"")";
			
		ElsIf Value = New TypeDescription("String") Then
			
			Result = "New TypeDescription(""String"")";
			
		Else
			
			Result = StrTemplate("!Type (%1) is not supported!", Value);
			
		EndIf;
		
	Else
		
		Result = StrTemplate("!Type (%1) is not supported!", CurrentType);
		
	EndIf;
	
	Return Result;
	
EndFunction

Function PredefinedOptionsToString(PredefinedArray, Separator = ", ", ExcludedValue = "")
	
	ResultString = "";
	For Each CurrentValue In PredefinedArray Do
	
		If CurrentValue = ExcludedValue Then
			Continue;
		EndIf;
		If ValueIsFilled(ResultString) Then
			ResultString = ResultString + ", ";
		EndIf;
		
		ResultString = ResultString + CurrentValue;
	
	EndDo;
	
	Return ResultString;
	
EndFunction

Function EnumOptionsToString(EnumValues, Separator = ", ", ExcludedValue = "")
	
	EnumsString = "";
	For Each CurrentValue In EnumValues Do
		
		If CurrentValue.Name = ExcludedValue Then
			Continue;
		EndIf;
		If ValueIsFilled(EnumsString) Then
			EnumsString = EnumsString + ", ";
		EndIf;
		
		EnumsString = EnumsString + CurrentValue.Name;
	
	EndDo;
	
	Return EnumsString;
	
EndFunction

#EndRegion

// Returns the movements of the document by the register.
//
// Parameters:
//  Document     - DocumentRef - document the movements are read for
//  RegisterName - String - register name
//
// Returns:
//   ValueTable - register records, the registrar, the line number and the activity columns are removed.
//
Function DocumentMovements(Document, RegisterName)
	
	QueryText = StrTemplate("SELECT * FROM %1 WHERE Recorder = &Registrar", RegisterName);
	Query = New Query(QueryText);
	Query.SetParameter("Registrar", Document);
	
	Result = Query.Execute().Unload();
	Result.Columns.Delete("Recorder");
	Result.Columns.Delete("LineNumber");
	Result.Columns.Delete("Active");
	
	Return Result;
	
EndFunction

Function PadString(SourceString, ExpectedLength, Character = " ")
	
	StringLength = StrLen(SourceString);
	PaddingString = YAxStrings.StringOfChars(Character, ExpectedLength - StringLength);
	Return "" + SourceString + PaddingString;
	
EndFunction

Function EscapeString(Value)
	
	EscapedDescription = String(Value);
	EscapedDescription = StrReplace(EscapedDescription, Chars.LF, Chars.LF + "|");
	EscapedDescription = StrReplace(EscapedDescription, "'", "''");
	EscapedDescription = StrReplace(EscapedDescription, """", """"""); // Replace one quote with two
	
	Return EscapedDescription;
	
EndFunction

#EndRegion

#EndIf