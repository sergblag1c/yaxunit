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

// Collects information about the environment, both server and client.
// 
// Returns:
//  Structure - Environment description
Function EnvironmentDescription() Export
	
	SystemInfo = New SystemInfo();
	ServerEnvironmentDescription = YAxMethodsInternal.CallConfigurationFunctionOnServer("YAxEnvironmentInternalClientServer",
																						"ServerEnvironmentDescription");
	
	PlatformInfo = Platform(SystemInfo);
	
	Environment = YAxFactory.NewEnvironmentDescription();
	
	Environment.Configuration = ServerEnvironmentDescription.Configuration;
	Environment.ConfigurationVersion = ServerEnvironmentDescription.ConfigurationVersion;
	Environment.PlatformVersion = SystemInfo.AppVersion;
	Environment.Environment = "DEV";
	Environment.TestEngine = ServerEnvironmentDescription.TestEngine;
	Environment.TestEngineVersion = ServerEnvironmentDescription.TestEngineVersion;
	
	Environment.EmbeddedLanguage = ServerEnvironmentDescription.EmbeddedLanguage;
	
	Environment.ClientOperatingSystem = PlatformInfo.OperatingSystem;
	Environment.ClientArchitecture = PlatformInfo.Architecture;
	
	Environment.ServerOperatingSystem = ServerEnvironmentDescription.OperatingSystem;
	Environment.ServerArchitecture = ServerEnvironmentDescription.Architecture;
	
	Environment.FileInfobase = IsFileInfobase();
	
	Environment.Extensions = ServerEnvironmentDescription.Extensions;
#If WebClient Then
	Environment.WebClient = True;
#ElsIf ThickClientOrdinaryApplication Then
	Environment.OrdinaryApplication = True;
	Environment.ThickClient = True;
#ElsIf ThickClientManagedApplication Then
	Environment.ThickClient = True;
#EndIf
	
	//@skip-check use-non-recommended-method
	Environment.LaunchTime = CurrentDate(); // BSLLS:DeprecatedCurrentDate-off
	
	//@skip-check constructor-function-return-section
	Return Environment;
	
EndFunction

Procedure Initialize(LaunchParams) Export
	
	Environment = EnvironmentDescription();
	YAxContextInternal.SetContextValue("Environment", Environment, True);
	
EndProcedure

Function Platform(SystemInfo) Export
	
	OSName = Undefined;
	Architecture = Undefined;
	
	Linux = "Linux";
	Windows = "Windows";
	MacOS = "MacOS";
	
	//@skip-check bsl-variable-name-invalid
	x86 = "i386";
	//@skip-check bsl-variable-name-invalid
	x64 = "x86_64";
	
	ClientPlatformType = SystemInfo.PlatformType;
	
	If ClientPlatformType = PlatformType.Linux_x86 Then
		OSName = Linux;
		Architecture = x86;
	ElsIf ClientPlatformType = PlatformType.Linux_x86_64 Then
		OSName = Linux;
		Architecture = x64;
	ElsIf ClientPlatformType = PlatformType.Windows_x86 Then
		OSName = Windows;
		Architecture = x86;
	ElsIf ClientPlatformType = PlatformType.Windows_x86_64 Then
		OSName = Windows;
		Architecture = x64;
	ElsIf ClientPlatformType = PlatformType.MacOS_x86 Then
		OSName = MacOS;
		Architecture = x86;
	ElsIf ClientPlatformType = PlatformType.MacOS_x86_64 Then
		OSName = MacOS;
		Architecture = x64;
	Else
		Raise "Unsupported platform type";
	EndIf;
	
	Return New Structure("OperatingSystem, Architecture", OSName, Architecture);
	
EndFunction

#If Server Then
Function ServerEnvironmentDescription() Export
	
	SystemInfo = New SystemInfo();
	PlatformInfo = Platform(SystemInfo);
	
	Environment = New Structure;
	Environment.Insert("OperatingSystem", PlatformInfo.OperatingSystem);
	Environment.Insert("Architecture", PlatformInfo.Architecture);
	Environment.Insert("EmbeddedLanguage", "en");
	
	Extension = Metadata.CommonModules.YAxEnvironmentInternalClientServer.ConfigurationExtension();
	Environment.Insert("TestEngine", Extension.Name);
	Environment.Insert("TestEngineVersion", Extension.Version);
	Environment.Insert("Configuration", Metadata.Presentation());
	Environment.Insert("ConfigurationVersion", Metadata.Version);
	
	Environment.Insert("Extensions", New Array);
	
	SetPrivilegedMode(True);
	
	For Each Extension In ConfigurationExtensions.Get() Do
		ExtensionDescription = New Structure;
		ExtensionDescription.Insert("Name", Extension.Name);
		ExtensionDescription.Insert("Version", Extension.Version);
		ExtensionDescription.Insert("SafeMode", Extension.SafeMode);
		ExtensionDescription.Insert("DangerousActionsProtection", String(Extension.UnsafeActionProtection.UnsafeOperationWarnings));
		Environment.Extensions.Add(ExtensionDescription);
	EndDo;
	
	Return Environment;
	
EndFunction
#EndIf

#EndRegion

#Region Private

Function IsFileInfobase()
	
	Return StrFind(Upper(InfobaseConnectionString()), "FILE=") = 1;
	
EndFunction

#EndRegion
