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

#Region Internal

Function PutFilesToWorkFolder(Val TransferredFiles) Export
	
	Context = New Structure();
	Context.Insert("WorkingDirectory", ProjectFilesWorkFolder());
	
	YAxFiles.CreateFolderRecursively(Context.WorkingDirectory);
	
	ProjectFolder = YAxExecutionSettings.ProjectFolder();
	
	For Each File In TransferredFiles Do
		
		FileName = ?(ValueIsFilled(File.FullName), File.FullName, File.Name);
		NameInFolder = StrReplace(FileName, ProjectFolder, "");
		FullName = YAxFiles.CombinePaths(Context.WorkingDirectory, NameInFolder);
		
		YAxFiles.CreateParentFolder(FullName);
		GetFromTempStorage(File.Location).Write(FullName);
		
	EndDo;
	
	Return Context;
	
EndFunction

Function XDTOFactory(Val SchemaFolder) Export
	
	Folder = YAxUnit.Dependency(YAxDependencies.ProjectFiles(SchemaFolder)).FullName;
	
	SchemaBuilder = New XMLSchemaBuilder();
	DomBuilder = New DOMBuilder();
	SchemaSet = New XMLSchemaSet();
	
	SchemaFiles = FindFiles(Folder, "*.xsd", True);
	
	For Each File In SchemaFiles Do
		
		XMLReader = New XMLReader();
		XMLReader.OpenFile(File.FullName);
		Schema = SchemaBuilder.CreateXMLSchema(DomBuilder.Read(XMLReader).DocumentElement);
		XMLReader.Close();
		If Schema <> Undefined Then
			SchemaSet.Add(Schema);
		EndIf;
		
	EndDo;
	
	Factory = New XDTOFactory(SchemaSet);
	
	Result = YAxFactoryInternal.DependencyResolutionResult();
	Result.Success = Factory <> Undefined;
	
	If Result.Success Then
		Result.SavedContext = New Structure("Factory", Factory);
	EndIf;
	
	Return Result;
	
EndFunction

#EndRegion

#Region Private

Function ProjectFilesWorkFolder()
	
	BaseKey = YAxCommonInternal.MD5Hash(InfoBaseConnectionString());
	
	Return YAxFiles.CombinePaths(TempFilesDir(), BaseKey, "ProjectFolder");
	
EndFunction

#EndRegion
