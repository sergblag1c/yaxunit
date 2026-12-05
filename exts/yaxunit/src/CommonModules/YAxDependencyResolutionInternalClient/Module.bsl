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

Procedure ProjectFiles(ProjectFilePath, Handler) Export
	
	ExecutionParams = YAxAsyncProcessingInternalClient.AsyncProcessingChain();
	ExecutionParams.Insert("FinalHandler", Handler);
	
	ProjectFolder = YAxExecutionSettings.ProjectFolder();
	
	If IsBlankString(ProjectFolder) Then
		MessageText = "The project folder is not specified, it must be set in the launch parameters";
		AbortProcessing(MessageText, ExecutionParams);
		Return;
	EndIf;
	
	FullPath = YAxFiles.CombinePaths(ProjectFolder, ProjectFilePath);
	
	ExecutionParams.Insert("FullPath", FullPath);
	ExecutionParams.Insert("ProjectFilePath", ProjectFilePath);
	
	AddChainHandler(ExecutionParams, "ExistenceCheckHandler");
	AddChainHandler(ExecutionParams, "FolderCheckHandler");
	AddChainHandler(ExecutionParams, "SearchResultHandler");
	AddChainHandler(ExecutionParams, "MoveFilesHandler");
	AddChainHandler(ExecutionParams, "TransferHandler");
	ExecutionParams.Chain.Add(Handler);
	
	YAxFiles.Exists(FullPath, YAxAsyncProcessingInternalClient.NextHandler(ExecutionParams));
	
EndProcedure

#EndRegion

#Region Private

#Region ProjectFiles

Procedure ExistenceCheckHandler(Exists, Params) Export
	
	If Not Exists Then
		MessageText = StrTemplate("Project file/folder `%1` does not exist. Full path: `%2`", Params.ProjectFilePath, Params.FullPath);
		AbortProcessing(MessageText, Params);
		Return;
	EndIf;
	
	YAxFiles.IsFolder(Params.FullPath, YAxAsyncProcessingInternalClient.NextHandler(Params));
	
EndProcedure

Procedure FolderCheckHandler(IsFolder, Params) Export
	
	Handler = YAxAsyncProcessingInternalClient.NextHandler(Params);
	If IsFolder Then
		BeginFindingFiles(Handler, Params.FullPath, "*.*", True);
	Else
		BeginFindingFiles(Handler, Params.FullPath);
	EndIf;
	
EndProcedure

Procedure SearchResultHandler(FoundFiles, Params) Export
	
	If Not ValueIsFilled(FoundFiles) Then
		MessageText = StrTemplate("Failed to find the project folder files at path `%1`", Params.ProjectFilePath);
		AbortProcessing(MessageText, Params);
		Return;
	EndIf;
	
	CheckParams = New Structure("Files, Index, Parameters", FoundFiles, FoundFiles.UBound(), Params);
	ExcludeFolders(Undefined, CheckParams);
	
EndProcedure

Procedure MoveFilesHandler(FoundFiles, Params) Export
	
	FilesToMove = New Array();
	
	For Each File In FoundFiles Do
		FilesToMove.Add(New TransferableFileDescription(File.FullName));
	EndDo;
	
	Handler = YAxAsyncProcessingInternalClient.NextHandler(Params);
	BeginPuttingFiles(Handler, FilesToMove, , False);
	
EndProcedure

Procedure ExcludeFolders(IsFolder, CheckParams) Export
	
	If IsFolder <> Undefined Then
		
		If IsFolder Then
			CheckParams.Files.Delete(CheckParams.Index);
		EndIf;
		CheckParams.Index = CheckParams.Index - 1;
		
	EndIf;
	
	If CheckParams.Index < 0 Then
		YAxAsyncProcessingInternalClient.CallNextHandler(CheckParams.Parameters, CheckParams.Files);
		Return;
	EndIf;
	
	File = CheckParams.Files[CheckParams.Index];
	Handler = New NotifyDescription("ExcludeFolders", ThisObject, CheckParams);
	YAxFiles.IsFolder(File.FullName, Handler);
	
EndProcedure

Procedure TransferHandler(TransferredFiles, Params) Export
	
	If Not ValueIsFilled(TransferredFiles) Then
		MessageText = StrTemplate("Failed to transfer the project files from folder `%1` to the server", Params.ProjectFilePath);
		AbortProcessing(MessageText, Params);
		Return;
	EndIf;
	
	FileDescriptions = New Array;
	
	For Each File In TransferredFiles Do
		FileDescription = New Structure("Name, Location, FullName");
		FillPropertyValues(FileDescription, File);
		FileDescriptions.Add(FileDescription);
	EndDo;
	
	FileTransferResult = YAxDependencyResolutionInternalServerCall.PutFilesToWorkFolder(FileDescriptions);
	
	Result = YAxFactoryInternal.DependencyResolutionResult();
	Result.Success = FileTransferResult <> Undefined;
	
	If Result.Success Then
		Result.SavedClientContext = New Structure("WorkingDirectory, FullName",
															  YAxExecutionSettings.ProjectFolder(),
															  Params.FullPath);
		
		Result.SavedServerContext = FileTransferResult;
		FullNameOnServer = YAxFiles.CombinePaths(Result.SavedServerContext.WorkingDirectory, Params.ProjectFilePath);
		Result.SavedServerContext.Insert("FullName", FullNameOnServer);
	EndIf;
	
	YAxAsyncProcessingInternalClient.CallNextHandler(Params, Result);
	
EndProcedure

Procedure AbortProcessing(ErrorValue, Params)
	
	Handler = Params.FinalHandler;
	Result = YAxFactoryInternal.DependencyResolutionResult();
	Result.Error = ErrorValue;
	
	YAxAsyncProcessingInternalClient.CallHandler(Handler, Result);
	
EndProcedure

#EndRegion

Procedure AddChainHandler(ExecutionParams, MethodName)
	
	Handler = New NotifyDescription(MethodName, ThisObject, ExecutionParams);
	ExecutionParams.Chain.Add(Handler);
	
EndProcedure

#EndRegion
