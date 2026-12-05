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

Function UseSmokeTests() Export

	SmokeTests = SmokeTestSettings();
	Return UseSetting(SmokeTests, False);

EndFunction

Function UseSmokeTestKind(SettingsKey) Export

	Settings = SmokeTestKindSettings(SettingsKey);
	Return Settings.Property("Use");

EndFunction

Function SmokeTestSettings() Export

	LaunchParameters = YAxContextInternal.LaunchParameters();
	Return YAxCollections.StructureValue(LaunchParameters, "SmokeTests");

EndFunction

Function SmokeTestKindSettings(Key) Export

	Setting = New Structure("Use", False);

	SmokeTests = SmokeTestSettings();
	Setting.Insert("Use", UseSetting(SmokeTests, False));

	If Not Setting.Property("Use") Or TypeOf(SmokeTests) = Type("Boolean") Then
		Return Setting;
	EndIf;

	TestSettings = YAxCollections.StructureValue(SmokeTests, Key);

	Use = UseSetting(TestSettings, False);
	If TypeOf(TestSettings) = Type("Structure") Then
		TestSettings.Insert("Use", Use);
		Return TestSettings;
	EndIf;

	Setting.Insert("Use", Use);
	Return Setting;

EndFunction

Function UseSetting(Setting, DefaultValue) Export

	If Not ValueIsFilled(Setting) Or Setting = False Then
		Use = DefaultValue;
	ElsIf Setting = True Then
		Use = True;
	Else
		Use = YAxCollections.StructureValue(Setting, "Use", DefaultValue);
	EndIf;

	Return Use;

EndFunction

Function ReadBasicSettingItem(Settings, Key, ItemValue, Path) Export

	If StrCompare(Key, "Use") = 0 Then
		Settings.Insert("Use", ItemValue);
	ElsIf StrCompare(Key, "Exceptions") = 0 Then
		ReadExceptions(Settings, ItemValue, Path);
	Else
		Return False;
	EndIf;

	Return True;

EndFunction

Procedure AddExceptionSet(ExceptionSets, SettingItem) Export

	If SettingItem <> Undefined And ValueIsFilled(SettingItem.Property("Exceptions")) Then
		ExceptionSets.Add(SettingItem.Property("Exceptions"));
	EndIf;

EndProcedure

Function MatchesExceptionSets(Key, ExceptionSets) Export

	For Each Set In ExceptionSets Do
		
		If MatchesExceptions(Key, Set) Then
			Return True;
		EndIf;
		
	EndDo;

	Return False;

EndFunction

Function MatchesExceptions(Key, ExceptionSet) Export

	If Not ValueIsFilled(ExceptionSet) Then
		Return False;
	EndIf;

	For Each ExceptionDescription In ExceptionSet Do
		
		If YAxStrings.MatchesPattern(Key, ExceptionDescription) Then
			Return True;
		EndIf;
		
	EndDo;

	Return False;

EndFunction

#EndRegion

#Region Private

Function NormalizedExceptionSetting(Exceptions) Export

	If TypeOf(Exceptions) = Type("String") Then
		Result = New Array;
		Result.Add(Exceptions);
	ElsIf TypeOf(Exceptions) = Type("Array") Then
		Result = Exceptions;
	ElsIf Exceptions <> Undefined Then
		Raise "Invalid type of the ""Exceptions"" setting item. Allowed: String or Array of String";
	EndIf;

	Return Result;

EndFunction

Procedure ReadExceptions(Settings, Exceptions, Path)

	If TypeOf(Exceptions) = Type("String") Then
		Settings.Property("Exceptions").Add(Exceptions);
	ElsIf TypeOf(Exceptions) = Type("Array") Then
		Settings.Insert("Exceptions", Exceptions);
	ElsIf Exceptions <> Undefined Then
		Raise StrTemplate("Invalid type of the ""%1.Exceptions"" setting item. Allowed: String or Array of String", Path);
	EndIf;

EndProcedure

#EndRegion
