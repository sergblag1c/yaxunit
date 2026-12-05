#If Server Or ThickClientOrdinaryApplication Or ExternalConnection Then

#Region Public

// Converts markdown tables into a spreadsheet document
// keeping the tables grouped by areas.
//
// Parameters:
//  TextDocument - TextDocument
//
// Returns:
//  SpreadsheetDocument
//
Function ConvertToSpreadsheetDocument(TextDocument) Export
	
	Result = New SpreadsheetDocument();

	AreaList = TableCollectionFromText(TextDocument);

	SeparatorTemplate = TableSeparatorTemplate();

	For AreaNumber = 1 To AreaList.Count() Do
		
		If AreaNumber > 1 Then
			Result.Output(SeparatorTemplate);
		EndIf;
		
		AreaTemplate = AreaList[AreaNumber - 1].Value;  // SpreadsheetDocument
		AreaName = AreaList[AreaNumber - 1].Presentation;
		
		AdjustWidthToContent(AreaTemplate);
		
		OutputToSpreadsheetDocument(Result, AreaTemplate, AreaName);
		
	EndDo;

	Return Result;

EndFunction

// Converts the content of a spreadsheet document into markdown tables
// keeping the tables grouped by areas.
//
// Parameters:
//  SpreadsheetDocument - SpreadsheetDocument
//
// Returns:
//  String
//
Function ConvertToTextDocument(SpreadsheetDocument) Export

	If SpreadsheetDocument.Areas.Count() = 0 Then
		
		TextDocument = SpreadsheetAreaToText(SpreadsheetDocument);
		
	Else
		
		Result = New Array();
		
		For Each TemplateArea In SpreadsheetDocument.Areas Do
			
			Document = SpreadsheetDocument.GetArea(TemplateArea.Name);
			
			TableText = SpreadsheetAreaToText(Document, TemplateArea.Name);
			
			Result.Add(TableText);
			
		EndDo;
		
		TextDocument = StrConcat(Result, Chars.LF + Chars.LF);
		
	EndIf;

	Return TextDocument;

EndFunction

#EndRegion

#Region Private

#Region ConversionToSpreadsheetDocument

Function TableCollectionFromText(Text)

	AreaList = New ValueList();  // ValueList of SpreadsheetDocument

	AreaTemplate = Undefined;
	TemplateAreaName = "";

	For Each CurrentLine In StrSplit(Text, Chars.LF) Do
		
		If IsBlankString(CurrentLine) Then
			Continue;
		EndIf;
		
		CurrentLine = TrimAll(CurrentLine);
		
		If StrStartsWith(CurrentLine, "#Область ") Then
			
			If AreaTemplate = Undefined Then
				TemplateAreaName = Mid(CurrentLine, 10);
			EndIf;
			
		ElsIf CurrentLine = "#КонецОбласти" Then
			
			If AreaTemplate <> Undefined Then
				AreaList.Add(AreaTemplate, TemplateAreaName);
				
				AreaTemplate = Undefined;
				TemplateAreaName = "";
			EndIf;
			
		ElsIf AreaTemplate <> Undefined
			And AreaTemplate.Height = 1
			And StrSplit(CurrentLine, " -|", False).Count() = 0 Then
			
			// Skip the separator between the table header and the table content.
			Continue;
			
		Else
			
			If AreaTemplate = Undefined Then
				AreaTemplate = New SpreadsheetDocument();
			EndIf;
			
			If StrStartsWith(CurrentLine, "|") And StrEndsWith(CurrentLine, "|") Then
				CurrentLine = Mid(CurrentLine, 2, StrLen(CurrentLine) - 2);
			EndIf;
			
			RowNumber = AreaTemplate.Height + 1;
			CellValues = StrSplit(CurrentLine, "|", True);
			
			For Index = 0 To CellValues.UBound() Do
				
				ColumnNumber = Index + 1;
				Cell = AreaTemplate.Area(RowNumber, ColumnNumber);
				Cell.Text = TrimAll(CellValues[Index]);
				
			EndDo;
			
		EndIf;
		
	EndDo;

	If AreaTemplate <> Undefined Then
		AreaList.Add(AreaTemplate, TemplateAreaName);
	EndIf;

	Return AreaList;

EndFunction

Function TableSeparatorTemplate()

	Template = New SpreadsheetDocument();
	Template.Area(1, 1).Text = "";

	Return Template;

EndFunction

Procedure AdjustWidthToContent(Document)

	MinimumWidth = 5;
	MaximumWidth = 25;

	For ColumnNumber = 1 To Document.Width Do
		
		WidthInCharacters = MaxTextLengthInColumn(Document, ColumnNumber);
		WidthInPoints = Min(Max(MinimumWidth, WidthInCharacters), MaximumWidth);
		
		Column = Document.Area(, ColumnNumber, , ColumnNumber);
		Column.ColumnWidth = WidthInPoints;
		
	EndDo;

EndProcedure

Function MaxTextLengthInColumn(Document, ColumnNumber)

	Result = 0;

	For RowNumber = 1 To Document.Height Do
		
		CellText = Document.Area(RowNumber, ColumnNumber).Text;
		Result = Max(Result, StrLen(CellText));
		
	EndDo;

	Return Result;

EndFunction

Procedure OutputToSpreadsheetDocument(Document, AreaTemplate, AreaName = "")

	OutputStart = Document.Height + 1;

	Document.Output(AreaTemplate);

	OutputEnd = Document.Height;

	HeaderArea = Document.Area(OutputStart, , OutputStart);
	HeaderArea.Font = New Font(HeaderArea.Font, , , True);  //@skip-check new-font

	If Not IsBlankString(AreaName) Then
		
		TemplateArea = Document.Area(OutputStart, , OutputEnd);
		TemplateArea.Name = AreaName;
		TemplateArea.CreateLineFormat();
		
	EndIf;

	For ColumnNumber = 1 To AreaTemplate.Width Do
		
		SourceColumn = AreaTemplate.Area(, ColumnNumber, , ColumnNumber);
		TargetColumn = Document.Area(OutputStart, ColumnNumber, OutputEnd, ColumnNumber);
		TargetColumn.ColumnWidth = SourceColumn.ColumnWidth;
		
	EndDo;

EndProcedure

#EndRegion

#Region ConversionToTextDocument

Function SpreadsheetAreaToText(Document, Name = "")

	Result = New Array();

	If Not IsBlankString(Name) Then
		
		Result.Add("#Область " + Name);
		Result.Add("");
		
	EndIf;

	If Document.Height > 0 Then
		
		DataTable = SpreadsheetAreaToValueTable(Document);
		
		CalculateColumnWidths(DataTable);
		
		OutputColumnNamesToText(Result, DataTable);
		OutputHeaderSeparatorToText(Result, DataTable);
		
		For Each TableRow In DataTable Do
			OutputColumnValuesToText(Result, TableRow);
		EndDo;
		
	EndIf;

	If Not IsBlankString(Name) Then
		
		Result.Add("");
		Result.Add("#КонецОбласти");
		
	EndIf;

	Return StrConcat(Result, Chars.LF);

EndFunction

Function SpreadsheetAreaToValueTable(Document)

	DataTable = New ValueTable();

	For ColumnNumber = 1 To Document.Width Do
		
		ColumnName = "_" + Format(ColumnNumber, "ЧН=; ЧГ=;");
		ColumnTitle = Document.Area(1, ColumnNumber).Text;
		ColumnType = New TypeDescription("String");
		
		DataTable.Columns.Add(ColumnName, ColumnType, ColumnTitle);
		
	EndDo;

	For RowNumber = 2 To Document.Height Do
		
		NewRow = DataTable.Add();
		
		For ColumnNumber = 1 To Document.Width Do
			
			NewRow[ColumnNumber - 1] = Document.Area(RowNumber, ColumnNumber).Text;
			
		EndDo;
		
	EndDo;

	Return DataTable;

EndFunction

Procedure CalculateColumnWidths(DataTable)

	For Each Column In DataTable.Columns Do
		
		Column.Width = StrLen(Column.Title);
		
		For Each TableRow In DataTable Do
			Value = TableRow[Column.Name];
			Column.Width = Max(Column.Width, StrLen(Value));
		EndDo;
		
	EndDo;

EndProcedure

Procedure OutputColumnNamesToText(Result, DataTable)

	CurrentLine = "|";

	For Each Column In DataTable.Columns Do
		
		CurrentLine = CurrentLine
			+ " "
			+ PadString(Column.Title, Column.Width)
			+ " |";
		
	EndDo;

	Result.Add(CurrentLine);

EndProcedure

Procedure OutputHeaderSeparatorToText(Result, DataTable)

	CurrentLine = "|";

	For Each Column In DataTable.Columns Do
		
		CurrentLine = CurrentLine
			+ PadString("", Column.Width + 2, "-")
			+ "|";
		
	EndDo;

	Result.Add(CurrentLine);

EndProcedure

Procedure OutputColumnValuesToText(Result, TableRow)

	CurrentLine = "|";

	For Each Column In TableRow.Owner().Columns Do
		
		CurrentLine = CurrentLine
			+ " "
			+ PadString(TableRow[Column.Name], Column.Width)
			+ " |";
		
	EndDo;

	Result.Add(CurrentLine);

EndProcedure

Function PadString(SourceString, ExpectedLength, Character = " ")

	StringLength = StrLen(SourceString);
	PaddingString = "";

	For Counter = 1 To (ExpectedLength - StringLength) Do
		PaddingString = PaddingString + Character;
	EndDo;

	Return SourceString + PaddingString;

EndFunction

#EndRegion

#EndRegion

#EndIf