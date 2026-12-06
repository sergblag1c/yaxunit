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

///////////////////////////////////////////////////////////////////
// Contains file handling methods
///////////////////////////////////////////////////////////////////
#Region Public

// Checks that a file exists
// 
// Parameters:
//  FilePath - String
//  Handler - NotifyDescription - Handler of the asynchronous file property retrieval. If the handler is specified,
//                                the check is performed asynchronously.
//          - Undefined - The check is performed synchronously.
// 
// Returns:
//  Boolean - Exists
Function Exists(FilePath, Handler = Undefined) Export
	
	FileObject = New File(FilePath);
	
#If Client Then
	If Handler = Undefined Then
		Return FileObject.Exists();
	Else
		FileObject.BeginCheckingExistence(Handler);
	EndIf;
#Else
	Return FileObject.Exists();
#EndIf
	
EndFunction

// Checks that the specified path is a folder
// 
// Parameters:
//  FilePath - String
//  Handler - NotifyDescription - Handler of the asynchronous file property retrieval. If the handler is specified,
//                                the check is performed asynchronously.
//          - Undefined - The check is performed synchronously.
// 
// Returns:
//  Boolean - It is a folder
Function IsFolder(FilePath, Handler = Undefined) Export
	
	FileObject = New File(FilePath);
	
#If Client Then
	If Handler <> Undefined Then
		AttributeHandler = AttributeRetrievalHandler(FileObject, "IsFolder", Handler, False);
		FileObject.BeginCheckingExistence(AttributeHandler);
		
		Return Undefined;
	EndIf;
#EndIf
	
	Return FileObject.Exists() And FileObject.IsDirectory();
	
EndFunction

// Returns the path to a nested item
// 
// Parameters:
//  Path1 - String - base folder path
//  Path2 - String - relative path to the nested item
//  Path3 - String - relative path to the nested item
//  Path4 - String - relative path to the nested item
//  Path5 - String - relative path to the nested item
// 
// Returns:
//  String - Combined path
Function CombinePaths(Path1, Path2, Path3 = Undefined, Path4 = Undefined, Path5 = Undefined) Export
	
	Delimiter = GetPathSeparator();
	
	Result = AppendPath(Path1, Path2, Delimiter);
	
	If Path3 <> Undefined Then
		Result = AppendPath(Result, Path3, Delimiter);
	EndIf;
	
	If Path4 <> Undefined Then
		Result = AppendPath(Result, Path4, Delimiter);
	EndIf;
	
	If Path5 <> Undefined Then
		Result = AppendPath(Result, Path5, Delimiter);
	EndIf;
	
	Return Result;
	
EndFunction

// Deletes files
// 
// Parameters:
//  Files - Array of File
//        - Array of String
Procedure DeleteTempFiles(Files) Export
	
	If Not ValueIsFilled(Files) Then
		Return;
	EndIf;
	
	Errors = New Array();
	
	For Each FileToDelete In Files Do
		
		If TypeOf(FileToDelete) = Type("String") Then
			FileToDelete = New File(FileToDelete);
		EndIf;
		
		Try
			If FileToDelete.Exists() Then
				
				If FileToDelete.GetReadOnly() Then
					FileToDelete.SetReadOnly(False);
				EndIf;
				
				DeleteFiles(FileToDelete.FullName); // BSLLS:UsingSynchronousCalls-off
				
			EndIf;
		Except
			
			Errors.Add(YAxErrorRegistrationInternal.ErrorPresentation("Deleting file " + FileToDelete, ErrorInfo()));
			
		EndTry;
		
	EndDo;
	
	If ValueIsFilled(Errors) Then
		Raise StrConcat(Errors, Chars.LF);
	EndIf;
	
EndProcedure

// Performs a recursive folder copy
// 
// Parameters:
//  SourceFolder - String - Source folder
//  TargetFolder - Undefined, String - Target folder
Procedure CopyFolder(SourceFolder, TargetFolder) Export
	
	If Not Exists(TargetFolder) Then
		CreateDirectory(TargetFolder); // BSLLS:UsingSynchronousCalls-off
	EndIf;
	
	For Each Entry In FindFiles(SourceFolder, "*") Do // BSLLS:UsingSynchronousCalls-off
		
		If StrCompare(Entry.FullName, SourceFolder) = 0 Then
			Continue;
		ElsIf Entry.IsDirectory() Then
			CopyFolder(Entry.FullName, CombinePaths(TargetFolder, Entry.Name));
		Else
#If Not WebClient Then
			FileData = New BinaryData(Entry.FullName);
			FileData.Write(CombinePaths(TargetFolder, Entry.Name)); // BSLLS:UsingSynchronousCalls-off
#Else
			Raise "Copying files is not supported in the web client";
#EndIf
		EndIf;
		
	EndDo;
	
EndProcedure

// Creates a folder recursively, creating all missing parent folders
// 
// Parameters:
//  Path - String - Folder path
Procedure CreateFolderRecursively(Path) Export
	
	Folder = New File(Path);
	
	If Folder.Exists() Then
		Return;
	EndIf;
	
	CreateFolderRecursively(Folder.Path);
	
	CreateDirectory(Folder.FullName); // BSLLS:UsingSynchronousCalls-off
	
EndProcedure

// Creates the parent folder of the specified path
// 
// Parameters:
//  Path - String - Path whose parent folder is created
Procedure CreateParentFolder(Path) Export
	
	Folder = New File(Path);
	
	If Folder.Exists() Then
		Return;
	EndIf;
	
	CreateFolderRecursively(Folder.Path);
	
EndProcedure

// Returns the content of a text file
// 
// Parameters:
//  FileName - String - File name
// 
// Returns:
//  String, Undefined - Text file data
Function TextFileData(FileName) Export
	
#If Not WebClient Then
	Reader = New TextReader;
	Reader.Open(FileName, "UTF-8");
	Text = Reader.Read();
	Reader.Close();
	
	Return Text;
#Else
	Raise "Reading text file data is not supported in the web client";
#EndIf
	
EndFunction

// Saves data to a text file
// 
// Parameters:
//  FileName - String - File name
//  Data - String - Data
Procedure WriteTextToFile(FileName, Data) Export
	
#If Not WebClient Then
	Writer = New TextWriter(FileName, "UTF-8");
	Writer.Write(Data);
	Writer.Close();
	
#Else
	Raise "Writing text file data is not supported in the web client";
#EndIf
	
EndProcedure

#EndRegion

#Region Private

#If Client Then
Function AttributeRetrievalHandler(FileObject, AttributeName, Handler, DefaultValue = Undefined)
	
	Parameters = New Structure("File, AttributeName, Handler", FileObject, AttributeName, Handler);
	Parameters.Insert("DefaultValue", DefaultValue);
	
	Return New NotifyDescription("GetFileAttribute", ThisObject, Parameters);
	
EndFunction

Procedure GetFileAttribute(Result, Parameters) Export
	
	If Not Result Then
		YAxAsyncProcessingInternalClient.CallHandler(Parameters.Handler, Parameters.DefaultValue);
		Return;
	EndIf;
	
	If Parameters.AttributeName = "IsFolder" Then
		Parameters.File.BeginCheckingIsDirectory(Parameters.Handler);
	EndIf;
	
EndProcedure
#EndIf

Function AppendPath(Path1, Path2, Delimiter)
	
	Result = Undefined;
	
	If ValueIsFilled(Path1) And ValueIsFilled(Path2) Then
		
		If Not StrEndsWith(Path1, Delimiter) And Not StrStartsWith(Delimiter, Path2) Then
			Result = StrTemplate("%1%2%3", Path1, Delimiter, Path2);
		Else
			Result = Path1 + Path2;
		EndIf;
		
	ElsIf ValueIsFilled(Path1) Then
		Result = Path1;
	Else
		Result = Path2;
	EndIf;
	
	Return Result;
	
EndFunction

#EndRegion
