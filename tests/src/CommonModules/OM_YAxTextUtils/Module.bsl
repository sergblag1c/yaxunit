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

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests
		.AddTestSuite("Text builder")
			.AddTest("AddNewLine", "Text builder. Adding a new line")
			.AddTest("AddNewLineByTemplate", "Text builder. Adding a new line by template")
				.WithParameters("Amount", "XMLValue(Type(""Number""), ""1000"")").Presentation("Text builder. Adding a new line by template. P1 = Amount, P2 = 1000")
				.WithParameters("Date", "XMLValue(Type(""Date""), ""2025-05-30T09:00:00"")").Presentation("Text builder. Adding a new line by template. P1 = Date, P2 = XMLValue(Type(""Date""), ""2025-05-30T09:00:00"")")
			.AddTest("AddText", "Text builder. Add text")
			.AddTest("InsertFirstLine", "Text builder. Insert the first line")
			.AddTest("InsertLine", "Text builder. Insert a line")
			.AddTest("LineBreak", "Text builder. Line break")
			.AddTest("Tabulation", "Text builder. Line tabulation")
			.AddTest("Text", "Text builder. Get the resulting text")
			.AddTest("Separator", "Text builder. Replace the default line separator")
			.AddTest("LineCount", "Text builder. Number of added lines")
			.AddTest("SetText_SourceTextMatches", "Text builder. Set text - the source text matches the result")
			.AddTest("SetText_SourceTextParsedCorrectly", "Text builder. Set text - the line count matches the source text")
			.AddTest("IncreaseIndent", "Text builder. Increase indent")
			.AddTest("DecreaseIndent", "Text builder. Decrease indent")
			.AddTest("NewLineWithIndent", "Text builder. New line with indent")
			.AddTest("NewLineWithSeveralIndents", "Text builder. New line with several indent levels")
			.AddTest("NewLineByTemplateWithIndent", "Text builder. New line by template with indent");

EndProcedure

#EndRegion

#Region Tests

Procedure AddNewLine() Export
	
	ExpectedResult = "1String2";
	
	Result = YAxTextUtils.TextBuilder()
		.NewLine("String", "1", 2)
		.Text();
	
	YAxUnit.ExpectThat(Result)
		.Equal(ExpectedResult);
	
EndProcedure

Procedure AddNewLineByTemplate(TemplateParameter1, TemplateParameter2) Export
	
	Template = ".Set(""%1"", %2)";
	ExpectedResult = StrTemplate(Template, TemplateParameter1, TemplateParameter2);
	
	Result = YAxTextUtils.TextBuilder()
		.NewLineByTemplate(Template, TemplateParameter1, TemplateParameter2)
		.Text();
	
	YAxUnit.ExpectThat(Result)
		.Equal(ExpectedResult);
	
EndProcedure

Procedure AddText() Export
	
	SourceText = "Template = ""|Column1|Column2|X||1  |     2|"";";
	ExpectedResult =
		"// First line
		|	Template = ""|Column1|Column2|
		|	||1  |     2|"";";
	
	Result = YAxTextUtils
		.TextBuilder()
		.NewLine("// First line")
		.AddText(SourceText, 1, "X")
		.Text();
	
	YAxUnit.ExpectThat(Result)
		.Equal(ExpectedResult);
	
EndProcedure

Procedure InsertFirstLine() Export

	ExpectedResult =
		"0String3
		|String1
		|String2";
	
	Result = YAxTextUtils.TextBuilder()
		.NewLine("String1")
		.NewLine("String2")
		.InsertFirstLine("String", "0", 3)
		.Text();
	
	YAxUnit.ExpectThat(Result)
		.Equal(ExpectedResult);
	
EndProcedure

Procedure InsertLine() Export

	ExpectedResult =
		"String1
		|0String3
		|String2";
	
	Result = YAxTextUtils.TextBuilder()
		.NewLine("String1")
		.NewLine("String2")
		.InsertLine(1, "String", "0", 3)
		.Text();
	
	YAxUnit.ExpectThat(Result)
			.Equal(ExpectedResult);
	
EndProcedure

Procedure LineBreak() Export
	
	ExpectedResult = "String1
						|
						|String2";
	
	Result = YAxTextUtils.TextBuilder()
		.NewLine("String1")
		.LineBreak()
		.NewLine("String2")
		.Text();
	
	YAxUnit.ExpectThat(Result)
			.Equal(ExpectedResult);
	
EndProcedure
		
Procedure Tabulation() Export
	
	ExpectedResult =
		"		String1
		|String2";
	
	Result = YAxTextUtils.TextBuilder()
		.NewLine("String1").Tabulation(2)
		.NewLine("String2")
		.Text();
	
	YAxUnit.ExpectThat(Result)
			.Equal(ExpectedResult);
	
EndProcedure
		
Procedure Text() Export
	
	ExpectedResult =
		"		String1
		|String2
		|  String3
		|String4";
	
	Result = YAxTextUtils.TextBuilder()
		.NewLine(ExpectedResult)
		.Text();
	
	YAxUnit.ExpectThat(Result)
		.Equal(ExpectedResult);
	
EndProcedure

Procedure Separator() Export
	
	ExpectedResult =
		"String1
		|
		|String2";
	
	Result = YAxTextUtils.TextBuilder()
		.NewLine("String1")
		.NewLine("String2")
		.Separator(Chars.LF + Chars.LF)
		.Text();
	
	YAxUnit.ExpectThat(Result)
		.Equal(ExpectedResult);
	
EndProcedure
		
Procedure LineCount() Export

	ExpectedResult = 4;
	
	Result = YAxTextUtils.TextBuilder()
		.NewLine("		String1")
		.NewLine("String2")
		.NewLine("  String3")
		.NewLine("String3 ")
		.LineCount();
	
	YAxUnit.ExpectThat(Result)
			.Equal(ExpectedResult);
	
EndProcedure

Procedure SetText_SourceTextMatches() Export
	
	ExpectedResult = "String1
						|String2
						|String3
						|String4";
	
	Result = YAxTextUtils.TextBuilder()
		.SetText(ExpectedResult)
		.Text();
	
	YAxUnit.ExpectThat(Result)
			.Equal(ExpectedResult);
	
EndProcedure

Procedure SetText_SourceTextParsedCorrectly() Export
	
	SourceText = "String1
			|
			|String2
			|String3
			|String4";
	
	ExpectedResult = 5;
	
	Result = YAxTextUtils.TextBuilder()
		.SetText(SourceText)
		.LineCount();
	
	YAxUnit.ExpectThat(Result)
			.Equal(ExpectedResult);
	
EndProcedure

Procedure IncreaseIndent() Export
	
	ExpectedResult =
		"	String1
		|	String2";
	
	Result = YAxTextUtils.TextBuilder()
		.IncreaseIndent()
		.NewLine("String1")
		.NewLine("String2")
		.Text();
	
	YAxUnit.ExpectThat(Result)
			.Equal(ExpectedResult);
	
EndProcedure

Procedure DecreaseIndent() Export
	
	ExpectedResult =
		"	String1
		|String2";
	
	Result = YAxTextUtils.TextBuilder()
		.IncreaseIndent()
		.NewLine("String1")
		.DecreaseIndent()
		.NewLine("String2")
		.Text();
	
	YAxUnit.ExpectThat(Result)
		.Equal(ExpectedResult);
	
EndProcedure

Procedure NewLineWithIndent() Export
	
	ExpectedResult =
		"String1
		|	String2
		|String3";
	
	Result = YAxTextUtils.TextBuilder()
		.NewLine("String1")
		.IncreaseIndent()
		.NewLine("String2")
		.DecreaseIndent()
		.NewLine("String3")
		.Text();
	
	YAxUnit.ExpectThat(Result)
		.Equal(ExpectedResult);
	
EndProcedure

Procedure NewLineWithSeveralIndents() Export
	
	ExpectedResult =
		"String1
		|	String2
		|		String3
		|	String4
		|String5";
	
	Result = YAxTextUtils.TextBuilder()
		.NewLine("String1")
		.IncreaseIndent()
		.NewLine("String2")
		.IncreaseIndent()
		.NewLine("String3")
		.DecreaseIndent()
		.NewLine("String4")
		.DecreaseIndent()
		.NewLine("String5")
		.Text();
	
	YAxUnit.ExpectThat(Result)
		.Equal(ExpectedResult);
	
EndProcedure

Procedure NewLineByTemplateWithIndent() Export
	
	Template = ".Set(""%1"", %2)";
	Parameter1 = "Amount";
	Parameter2 = "1000";
	
	ExpectedResult = Chars.Tab + StrTemplate(Template, Parameter1, Parameter2);
	
	Result = YAxTextUtils.TextBuilder()
		.IncreaseIndent()
		.NewLineByTemplate(Template, Parameter1, Parameter2)
		.Text();
	
	YAxUnit.ExpectThat(Result)
		.Equal(ExpectedResult);
	
EndProcedure

#EndRegion
