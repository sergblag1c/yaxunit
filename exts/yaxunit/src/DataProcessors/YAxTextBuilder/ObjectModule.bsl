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

#Region VariableDescription

Var Context;

#EndRegion

#Region Public

// Appends a new line to the end of the line collection, taking the current indent into account.
//
// Parameters:
//   Text - String - main line content.
//   LineStart - String - prefix added before the text (empty string by default).
//   LineEnd - String - suffix added after the text (empty string by default).
//
// Returns:
//   DataProcessorObject.YAxTextBuilder - the current object to support call chaining.
//
// Example:
//   Result = YAxTextUtils.TextBuilder()
//       .NewLine("Hello", "[", "]")
//       .Text();
//   // Result: "[Hello]" taking the current indent into account
//
Function NewLine(Text = "", LineStart = "", LineEnd = "") Export
	
	PreparedText = LineStart + Text + LineEnd;
	
	Context.Lines.Add(Context.CurrentIndent + PreparedText);
	
	Return ThisObject;
	
EndFunction

// Forms a line by template with parameter substitution and appends it to the collection.
// Quotes in the parameters are escaped automatically.
//
// Parameters:
//   Template - String - string with placeholders (%1, %2, ..., %9) for parameter substitution.
//   P1 - Arbitrary - first parameter to substitute (empty string by default).
//   P2 - Arbitrary - second parameter to substitute (empty string by default).
//   P3 - Arbitrary - third parameter to substitute (empty string by default).
//   P4 - Arbitrary - fourth parameter to substitute (empty string by default).
//   P5 - Arbitrary - fifth parameter to substitute (empty string by default).
//   P6 - Arbitrary - sixth parameter to substitute (empty string by default).
//   P7 - Arbitrary - seventh parameter to substitute (empty string by default).
//   P8 - Arbitrary - eighth parameter to substitute (empty string by default).
//   P9 - Arbitrary - ninth parameter to substitute (empty string by default).
//
// Returns:
//   DataProcessorObject.YAxTextBuilder - the current object to support call chaining.
//
// Example:
//   Result = YAxTextUtils.TextBuilder()
//       .NewLineByTemplate("Message: %1, code: %2", "Error", 404)
//       .Text();
//   // Result: "Message: ""Error"", code: ""404""" taking the current indent into account
//
Function NewLineByTemplate(Template, P1 = "", P2 = "", P3 = "", P4 = "", P5 = "", P6 = "", P7 = "", P8 = "", P9 = "") Export
	
	PreparedText = StrTemplate(Template +  "%10", P1, P2, P3, P4, P5, P6,  P7, P8, P9, "");
	NewLine(PreparedText);
	
	Return ThisObject;
	
EndFunction

// Appends text, splitting it into lines by the separator and applying the indent to each line.
//
// Parameters:
//   Text - String - text to append, which is split into lines.
//   ShiftSize - Number - number of indent characters for each line (0 by default).
//   LineSeparator - String, Undefined - separator used to split the text into lines.
//                   If Undefined, the line feed character is used (Chars.LF).
//
// Returns:
//   DataProcessorObject.YAxTextBuilder - the current object to support call chaining.
//
// Example:
//   Result = YAxTextUtils.TextBuilder()
//       .NewLine("// First line")
//       .AddText("Line1|Line2", 1, "|")
//       .Text();
//   // Result: "// First line" + Chars.LF + Chars.Tab + "Line1" + Chars.LF + Chars.Tab + "Line2"
//
Function AddText(Text, ShiftSize = 0, LineSeparator = Undefined) Export
	
	LinesToAppend = StrSplit(Text, ?(LineSeparator = Undefined, Chars.LF, LineSeparator));
	
	For Each Line In LinesToAppend Do
		NewLine(Line).Tabulation(ShiftSize);
	EndDo;
	
	Return ThisObject;
	
EndFunction
	
// Inserts a line at the specified position of the collection without applying the current indent.
//
// Parameters:
//   Position - Number - index of the insertion position (starting from 0).
//   Text - String - main line content.
//   LineStart - String - prefix added before the text (empty string by default).
//   LineEnd - String - suffix added after the text (empty string by default).
//
// Returns:
//   DataProcessorObject.YAxTextBuilder - the current object to support call chaining.
//
// Example:
//   Result = YAxTextUtils.TextBuilder()
//       .NewLine("Line1")
//       .NewLine("Line2")
//       .InsertLine(1, "Line", "0", "3")
//       .Text();
//   // Result: "Line1" + Chars.LF + "0Line3" + Chars.LF + "Line2"
//
Function InsertLine(Position, Text, LineStart = "", LineEnd = "") Export
	
	PreparedText = LineStart + Text + LineEnd;
	
	Context.Lines.Insert(Position, PreparedText);
	
	Return ThisObject;
	
EndFunction

// Inserts a line at the beginning of the collection (position 0) without applying the current indent.
//
// Parameters:
//   Text - String - main line content.
//   LineStart - String - prefix added before the text (empty string by default).
//   LineEnd - String - suffix added after the text (empty string by default).
//
// Returns:
//   DataProcessorObject.YAxTextBuilder - the current object to support call chaining.
//
// Example:
//   Result = YAxTextUtils.TextBuilder()
//       .NewLine("Line1")
//       .NewLine("Line2")
//       .InsertFirstLine("Line", "0", "3")
//       .Text();
//   // Result: "0Line3" + Chars.LF + "Line1" + Chars.LF + "Line2"
//
Function InsertFirstLine(Text, LineStart = "", LineEnd = "") Export

	Return InsertLine(0, Text, LineStart, LineEnd);
	
EndFunction
	
// Appends a line feed character (Chars.LF) to the end of the last line of the collection.
//
// Returns:
//   DataProcessorObject.YAxTextBuilder - the current object to support call chaining.
//
// Example:
//   Result = YAxTextUtils.TextBuilder()
//       .NewLine("Line1")
//       .LineBreak()
//       .Text();
//   // Result: "Line1" + line feed character
//
Function LineBreak() Export

	Return AppendToLineEnd(Chars.LF);
	
EndFunction

#Region Indent

// Increases the current indent size by one.
// All subsequent lines appended through NewLine have the increased indent.
//
// Returns:
//   DataProcessorObject.YAxTextBuilder - the current object to support call chaining.
//
// Example:
//   Result = YAxTextUtils.TextBuilder()
//       .NewLine("Line1")
//       .IncreaseIndent()
//       .NewLine("Line2")
//       .Text();
//   // Result: "Line2" has one more indent character than "Line1"
//
Function IncreaseIndent() Export
	
	Context.IndentSize = Context.IndentSize + 1;
	Context.CurrentIndent = YAxStrings.StringOfChars(Context.IndentChar, Context.IndentSize);
	
	Return ThisObject;
	
EndFunction

// Decreases the current indent size by one.
// All subsequent lines appended through NewLine have the decreased indent.
//
// Returns:
//   DataProcessorObject.YAxTextBuilder - the current object to support call chaining.
//
// Example:
//   Result = YAxTextUtils.TextBuilder()
//       .IncreaseIndent()
//       .NewLine("Line1")
//       .DecreaseIndent()
//       .NewLine("Line2")
//       .Text();
//   // Result: "Line2" has one less indent character than "Line1"
//
Function DecreaseIndent() Export
	
	Context.IndentSize = Context.IndentSize - 1;
	Context.CurrentIndent = YAxStrings.StringOfChars(Context.IndentChar, Context.IndentSize);
	
	Return ThisObject;
	
EndFunction

// Prepends tabulation characters to the beginning of the last line of the collection.
//
// Parameters:
//   Count - Number - number of tabulation characters to append (1 by default).
//           If the value is less than or equal to 0, no tabulation is appended.
//
// Returns:
//   DataProcessorObject.YAxTextBuilder - the current object to support call chaining.
//
// Example:
//   Result = YAxTextUtils.TextBuilder()
//       .NewLine("Text")
//       .Tabulation(2)
//       .Text();
//   // Result: two tabulation characters + "Text"
//
Function Tabulation(Count = 1) Export
	
	If Count > 0 Then
		Tabs = YAxStrings.StringOfChars(Context.IndentChar, Count);
		
		LastItem = Context.Lines.Count() - 1;
		Context.Lines[LastItem] = Tabs + Context.Lines[LastItem];
	EndIf;
	
	Return ThisObject;
	
EndFunction

#EndRegion

// Appends a suffix to the end of the last line of the collection.
//
// Parameters:
//   Suffix - String - text appended to the end of the last line.
//
// Returns:
//   DataProcessorObject.YAxTextBuilder - the current object to support call chaining.
//
// Example:
//   Result = YAxTextUtils.TextBuilder()
//       .NewLine("Text")
//       .AppendToLineEnd(";")
//       .Text();
//   // Result: "Text;"
//
Function AppendToLineEnd(Suffix) Export
	
	LastItem = Context.Lines.Count() - 1;
	Context.Lines[LastItem] = Context.Lines[LastItem] + Suffix;
	
	Return ThisObject;
EndFunction

// Sets the separator used to join lines when the resulting text is obtained.
// The line feed character (Chars.LF) is used by default.
//
// Parameters:
//   Separator - String - separator used when the lines are joined by the Text() method.
//
// Returns:
//   DataProcessorObject.YAxTextBuilder - the current object to support call chaining.
//
// Example:
//   Result = YAxTextUtils.TextBuilder()
//       .NewLine("Line1")
//       .NewLine("Line2")
//       .Separator(", ")
//       .Text();
//   // Result: "Line1, Line2"
//
Function Separator(Separator) Export
	
	Context.Separator = Separator;
	
	Return ThisObject;
	
EndFunction

// Returns the joined text of all lines of the collection using the set separator.
//
// Returns:
//   String - joined text of all lines of the collection.
//
// Example:
//   Result = YAxTextUtils.TextBuilder()
//       .NewLine("Line1")
//       .NewLine("Line2")
//       .Text();
//   // Result: "Line1" + Chars.LF + "Line2"
//
Function Text() Export
	
	Return StrConcat(Context.Lines, Context.Separator);
	
EndFunction

// Returns the number of lines in the collection.
//
// Returns:
//   Number - number of lines in the collection.
//
// Example:
//   Count = YAxTextUtils.TextBuilder()
//       .NewLine("Line1")
//       .NewLine("Line2")
//       .LineCount();
//   // Result: 2
//
Function LineCount() Export
	
	Return Context.Lines.Count();
	
EndFunction

// Replaces the current lines of the collection with the lines obtained from the passed text.
// The text is split into lines using the current separator.
//
// Parameters:
//   Text - String - text to split into lines and set into the collection.
//
// Returns:
//   DataProcessorObject.YAxTextBuilder - the current object to support call chaining.
//
// Example:
//   Result = YAxTextUtils.TextBuilder()
//       .SetText("Line1" + Chars.LF + "Line2")
//       .Text();
//   // Result: the collection contains two lines "Line1" and "Line2"
//
Function SetText(Text) Export
	
	TextLines = StrSplit(Text, Context.Separator);
	
	For Each Line In TextLines Do
		NewLine(Line);
	EndDo;
	
	Return ThisObject;
		
EndFunction

#EndRegion

#Region Internal

// Initializes the text builder context.
// Must be called before any other method is used.
// Creates an empty line collection and sets the default separator (Chars.LF)
// and the indent character (Chars.Tab).
//
// Example:
//   Builder = YAxTextUtils.TextBuilder();
//   Builder.Initialize();
//
Procedure Initialize() Export
	
	Context = New Structure;
	Context.Insert("Lines", New Array);
	Context.Insert("Separator", Chars.LF);
	Context.Insert("IndentChar", Chars.Tab);
	Context.Insert("IndentSize", 0);
	Context.Insert("CurrentIndent", "");
	
EndProcedure

#EndRegion

#EndIf
