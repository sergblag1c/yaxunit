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

// NOTE ON STRING-DISPATCHED NAMES.
// SetEnvironmentParams, InstallExternalComponentsSilently and ConnectExternalComponents are targets
// of AddChainHandler string literals; each literal is renamed together with its procedure. No static
// check validates those pairs.
//
// NOTE ON THE CHAIN KEY.
// The `Chain` key of the execution parameters is owned by YAxAsyncProcessingInternalClient and is
// shared with the dependency-resolution modules, so it moves together with that contract.

#Region Internal

Procedure InstallComponentsSilently(CompletionHandler) Export
	
	InstallationParams = SilentInstallationParams();
	InstallationParams.Components.Add(YAxComponents.ServiceComponentDescription());
	InstallationParams.Components.Add(YAxComponents.RegularExpressionComponentDescription());
	InstallationParams.Components.Add(YAxComponents.WebSocketComponentDescription());
	
	YAxAsyncProcessingInternalClient.AddChainHandler(InstallationParams,
																	ThisObject,
																	"SetEnvironmentParams");
	YAxAsyncProcessingInternalClient.AddChainHandler(InstallationParams,
																	ThisObject,
																	"InstallExternalComponentsSilently");
	
	If NOT YAxMetadata.SynchronousCallsAllowed() Then
		YAxAsyncProcessingInternalClient.AddChainHandler(InstallationParams,
																		ThisObject,
																		"ConnectExternalComponents");
	EndIf;
	
	InstallationParams.Chain.Add(CompletionHandler);
	
	Handler = YAxAsyncProcessingInternalClient.NextHandler(InstallationParams);
	BeginGettingUserDataWorkDir(Handler);
	
EndProcedure

#EndRegion

#Region Private

Function SilentInstallationParams()
	
	InstallationParams = YAxAsyncProcessingInternalClient.AsyncProcessingChain();
	InstallationParams.Insert("Components", New Array());
	InstallationParams.Insert("WorkingDirectory", "");
	InstallationParams.Insert("OperatingSystem", "");
	InstallationParams.Insert("Architecture", "");
	InstallationParams.Insert("RegistryData", "");
	InstallationParams.Insert("RegistryChanged", False);
	InstallationParams.Insert("ConnectedComponents", New Array());
	
	Return InstallationParams;
	
EndFunction

Procedure SetEnvironmentParams(Result, InstallationParams) Export
	
	RootFolder = YAxFiles.CombinePaths(Result, "..", "..", "..");
	ComponentsFolder = YAxFiles.CombinePaths(RootFolder, "ExtCompT");
	InstallationParams.WorkingDirectory = ComponentsFolder;
	
	PlatformDescription = YAxEnvironmentInternalClientServer.Platform(New SystemInfo());
	InstallationParams.OperatingSystem = PlatformDescription.OperatingSystem;
	InstallationParams.Architecture = PlatformDescription.Architecture;
	
	YAxAsyncProcessingInternalClient.CallNextHandler(InstallationParams);
	
EndProcedure

Procedure ReadRegistryFile(InstallationParams) Export
	
#If WebClient Then
	YAxRunnerInternalClient.HandleError(YAxExceptions.MethodNotAvailable("YAxComponentsInternalClient.ReadRegistryFile"));
	Return;
#Else
	RegistryFile = YAxFiles.CombinePaths(InstallationParams.WorkingDirectory, "registry.xml");
	Reader = New TextReader(RegistryFile);
	Data = Reader.Read();
	Reader.Close();
	InstallationParams.RegistryData = Data;
	
#EndIf
	
EndProcedure

Procedure WriteRegistryFile(InstallationParams) Export
	
#If WebClient Then
	YAxRunnerInternalClient.HandleError(YAxExceptions.MethodNotAvailable("YAxComponentsInternalClient.WriteRegistryFile"));
	Return;
#Else
	If InstallationParams.RegistryChanged Then
		YAxLogging.Debug("Updating the registry.xml file");
		RegistryFile = YAxFiles.CombinePaths(InstallationParams.WorkingDirectory, "registry.xml");
		Writer = New TextWriter(RegistryFile);
		Writer.Write(InstallationParams.RegistryData);
		Writer.Close();
		YAxLogging.Debug("The file has been updated");
	EndIf;
#EndIf
	
EndProcedure

Procedure InstallExternalComponentsSilently(Result, InstallationParams) Export
	
	YAxLogging.Debug("Silent installation of the components");
	ReadRegistryFile(InstallationParams);
	
	For Each Component In InstallationParams.Components Do
		InstallExternalComponentSilently(Component, InstallationParams);
	EndDo;
	
	WriteRegistryFile(InstallationParams);
	YAxLogging.Debug("Silent installation of the components completed");
	
	YAxAsyncProcessingInternalClient.CallNextHandler(InstallationParams);
	
EndProcedure

Procedure ConnectExternalComponents(Result, InstallationParams) Export
	
	If Result <> Undefined Then
		YAxLogging.Debug("Component attached: " + Result);
	EndIf;
		
	ComponentToConnect = Undefined;
	
	For Each Component In InstallationParams.Components Do
		If InstallationParams.ConnectedComponents.Find(Component) = Undefined Then
			ComponentToConnect = Component;
			Break;
		EndIf;
	EndDo;
	
	If ComponentToConnect = Undefined Then
		YAxAsyncProcessingInternalClient.CallNextHandler(InstallationParams);
		Return;
	EndIf;
	
	InstallationParams.ConnectedComponents.Add(ComponentToConnect);
	Handler = YAxAsyncProcessingInternalClient.CurrentHandler(InstallationParams);
	YAxLogging.Debug("Attaching the component: " + ComponentToConnect.ClassName);
	BeginAttachingAddIn(Handler,
									   ComponentToConnect.TemplateName,
									   ComponentToConnect.ComponentName,
									   AddInType.Native);
	
EndProcedure

Procedure InstallExternalComponentSilently(Component, Params)
	
	YAxLogging.Debug(StrTemplate("Installing the component: %1", Component.ClassName));
	Try
		FileData = YAxComponentsInternalServerCall.ComponentFile(Component.TemplateName, Params.OperatingSystem, Params.Architecture);
		
		If AddToRegistry(Params.RegistryData, FileData.FileName) Then
			Params.RegistryChanged = True;
		EndIf;
		
		ComponentFilePath = YAxFiles.CombinePaths(Params.WorkingDirectory, FileData.FileName);
		FileData.Data.Write(ComponentFilePath);
		Component.Insert("Installed", True);
	Except
		YAxLogging.Error("Failed to install the component", ErrorInfo());
	EndTry;
	
EndProcedure

Function AddToRegistry(RegistryData, FileName)
	
	If StrFind(RegistryData, "<component") = 0 Then // The file is empty
		RegistryData = StrTemplate("<?xml version=""1.0"" encoding=""UTF-8""?>
						  |<registry xmlns=""http://v8.1c.ru/8.2/addin/registry"">
						  |	<component path=""%1"" type=""native""/>
						  |</registry>", FileName);
	ElsIf StrFind(RegistryData, StrTemplate("path=""%1""", FileName)) <> 0 Then // The component is already registered
		Return False;
	Else // Adding the component
		Entry = StrTemplate("	<component path=""%1"" type=""native""/>", FileName);
		RegistryData = StrReplace(RegistryData, "</registry>", Entry + Chars.LF + "</registry>");
	EndIf;
	
	Return True;
	
EndFunction

#EndRegion
