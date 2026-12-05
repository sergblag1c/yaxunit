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

#Region Public

// Returns information about the environment
// 
// Returns:
//  see YAxFactory.NewEnvironmentDescription
Function EnvironmentDescription() Export
	
	//@skip-check constructor-function-return-section
	ContextValue = YAxContextInternal.ContextValue("Environment");
	If ContextValue = Undefined Then // TODO Implement caching when used outside tests
		// Getting the environment explicitly.
		ContextValue = YAxEnvironmentInternalClientServer.EnvironmentDescription();
	EndIf;
	
	Return ContextValue;
	
EndFunction

// Platform version.
// 
// Returns:
//  String - Platform version
Function PlatformVersion() Export
	
	Return YAxInternalReusable.PlatformVersion();
	
EndFunction

// Checks the platform version (compatibility mode is not taken into account)
// 
// Parameters:
//  VersionToCheck - String - Version the platform version is compared with
// 
// Returns:
//  Boolean - The platform version is greater than or equal to the specified one
Function PlatformVersionGreaterOrEqual(VersionToCheck) Export
	
	Return YAxStrings.CompareVersions(YAxInternalReusable.PlatformVersion(), VersionToCheck) >= 0;
	
EndFunction

// Checks the platform version (compatibility mode is not taken into account)
// 
// Parameters:
//  VersionToCheck - String - Version the platform version is compared with
// 
// Returns:
//  Boolean - The platform version is less than the specified one
Function PlatformVersionLess(VersionToCheck) Export
	
	Return YAxStrings.CompareVersions(YAxInternalReusable.PlatformVersion(), VersionToCheck) < 0;
	
EndFunction

// The English script variant is used.
// 
// Returns:
//  Boolean - The English script variant is used
Function UsesEnglishScriptVariant() Export
	
	Return StrCompare(EnvironmentDescription().EmbeddedLanguage, "en") = 0;
	
EndFunction

// Checks the type of the current operating system
// 
// Returns:
//  Boolean
Function IsWindows() Export
	
	Info = New SystemInfo();
	Return Info.PlatformType = PlatformType.Windows_x86 Or Info.PlatformType = PlatformType.Windows_x86_64;
	
EndFunction

// Checks the type of the current operating system
// 
// Returns:
//  Boolean
Function IsLinux() Export
	
	Info = New SystemInfo();
	Return Info.PlatformType = PlatformType.Linux_x86 Or Info.PlatformType = PlatformType.Linux_x86_64;
	
EndFunction

// Checks the type of the current operating system
// 
// Returns:
//  Boolean
Function IsMac() Export
	
	Info = New SystemInfo();
	Return Info.PlatformType = PlatformType.MacOS_x86 Or Info.PlatformType = PlatformType.MacOS_x86_64;
	
EndFunction

// Returns the interface language code.
// 
// Returns:
//  String - Interface locale
Function InterfaceLocale() Export
	
#If ThinClient Or WebClient Then
	Return CurrentLanguage();
#Else
	Return CurrentLanguage().LanguageCode;
#EndIf
	
EndFunction

// Returns the platform language code.
// 
// Returns:
//  String - Platform locale
Function PlatformLocale() Export
	
	Return CurrentSystemLanguage();
	
EndFunction

// The English platform locale is used.
// 
// Returns:
//  Boolean - The English platform locale is used
Function UsesEnglishPlatformLocale() Export
	
	Return PlatformLocale() = "en";
	
EndFunction

// A file infobase is used.
// 
// Returns:
//  Boolean - This is a file infobase
Function IsFileInfobase() Export
	
	Return EnvironmentDescription().FileInfobase;
	
EndFunction

#EndRegion
