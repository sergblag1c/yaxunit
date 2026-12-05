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

Function ComponentFile(Val TemplateName, Val OperatingSystem, Val Architecture) Export
	
	Data = YAxCommonInternalServerCall.Template(TemplateName);
	ArchiveReader = New ZipFileReader();
	ArchiveReader.Open(Data.OpenStreamForRead());
	
	FileName = ComponentFileName(ArchiveReader, OperatingSystem, Architecture);
	
	If FileName = Undefined Then
		Raise "The component does not support the client environment";
	EndIf;
	
	Data = ElementBinaryData(ArchiveReader, FileName);
	
	Return New FixedStructure("FileName, Data", FileName, Data);
	
EndFunction

#EndRegion

#Region Private

Function ComponentFileName(ArchiveReader, OperatingSystem, Architecture)
	
	Data = ElementBinaryData(ArchiveReader, "MANIFEST.XML");
	
	If Data = Undefined Then
		Raise "The component archive does not contain a manifest";
	EndIf;
	
	XMLReader = New XMLReader();
	XMLReader.OpenStream(Data.OpenStreamForRead());
	
	FileName = Undefined;
	
	While XMLReader.Read() Do
		
		If IsMatchingNode(XMLReader, OperatingSystem, Architecture) Then
			FileName = XMLReader.GetAttribute("path");
			Break;
		EndIf;
		
	EndDo;
	
	XMLReader.Close();
	
	Return FileName;
	
EndFunction

Function IsMatchingNode(XMLReader, OperatingSystem, Architecture)
	
	If XMLReader.NodeType <> XMLNodeType.StartElement Or StrCompare(XMLReader.Name, "component") <> 0 Then
		Return False;
	EndIf;
	
	NodeOperatingSystem = XMLReader.GetAttribute("os");
	NodeArchitecture = XMLReader.GetAttribute("arch");
	
	Return OperatingSystem = NodeOperatingSystem And Architecture = NodeArchitecture;
	
EndFunction

Function ElementBinaryData(ArchiveReader, Val FileName)
	
	FileName = Lower(FileName);
	FileElement = Undefined;
	For Each Item In ArchiveReader.Items Do
		If Lower(Item.FullName) = FileName Then
			FileElement = Item;
			Break;
		EndIf;
	EndDo;
	
	If FileElement = Undefined Then
		Return Undefined;
	EndIf;
	
	TempFileName = GetTempFileName();
	ArchiveReader.Extract(FileElement, TempFileName, ZIPRestoreFilePathsMode.DontRestore);
	
	Data = New BinaryData(YAxFiles.CombinePaths(TempFileName, FileElement.Name));
	DeleteFiles(TempFileName);
	
	Return Data;
	
EndFunction

#EndRegion
