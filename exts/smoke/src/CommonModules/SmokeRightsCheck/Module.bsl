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

Procedure ExecutableScenarios() Export
	
	// The basic Allure tags for smoke tests are set here and must come first
	YAxTests.Configure(YAxAllure
		.Epic("Smoke tests")
		.ParentSuite("Smoke tests")
		.Feature("Rights check"));
	
	Settings = YAxSmokeTests.SmokeTestTypeParameters(SettingKey());
	
	If NOT Settings.Use Then
		Return;
	EndIf;
	
	RightsChecks = SmokeRightsCheckInternalServerCall.RightsChecks();
	
	RegisterCheckSet("Rights check. Interactive deletion",
					RightsChecks.InteractiveDeletion, "CheckRolesMissingRight");
	
	RegisterCheckSet("Rights check. Interactive deletion of marked objects",
					RightsChecks.InteractiveDeletionOfMarkedObjects, "CheckRolesMissingRight");
	
	RegisterCheckSet("Rights check. Read by non-administrators",
					RightsChecks.NonAdminRead, "CheckNonAdminRead");
	
EndProcedure

#EndRegion

#Region Tests

Procedure CheckRolesMissingRight(CheckDescription) Export
	
	RolesWithRight = SmokeRightsCheckInternalServerCall.RolesWithRight(CheckDescription.FullName,
																	  CheckDescription.Right, CheckDescription.RoleExceptions);
	
	YAxUnit.ExpectThat(RolesWithRight, RightShouldNotBeGrantedErrorText(CheckDescription, RolesWithRight)).HasLength(0);
	
EndProcedure

Procedure CheckNonAdminRead(CheckDescription) Export
	
	RolesWithRight = SmokeRightsCheckInternalServerCall.RolesWithRight(CheckDescription.FullName,
																	  "Read", CheckDescription.RoleExceptions);
	
	YAxUnit.ExpectThat(RolesWithRight, NoNonAdminReadErrorText(CheckDescription)).HasLengthGreaterThan(0);
	
EndProcedure

#EndRegion

#Region Context

Function Settings() Export
	
	Return YAxContextInternal.ContextValue(SettingsContextName());
	
EndFunction

Function SettingsContextName()
	
	Return "SmokeTests_RightsCheck";
	
EndFunction

#EndRegion

#Region SettingsLoading

Function LoadSettings(LoadedSetting)
	
	TestSettings = DefaultSettings();
	Path = "SmokeTests.RightsCheck";
	
	For Each Item In LoadedSetting Do
		
		IsBaseSetting = YAxSmokeTestsInternalClientServer.ReadBasicSettingItem(TestSettings,
																			 Item.Key,
																			 Item.Value,
																			 Path);
		
		If IsBaseSetting Then
			Continue;
		ElsIf IsRightsCheckKindSetting(Item.Key) Then
			TestSettings.Insert(Item.Key, RightsCheckKindSetting(Item.Value, Path + "." + Item.Key));
		EndIf;
		
	EndDo;
	
	Return TestSettings;
	
EndFunction

Function RightsCheckKindSetting(SettingValue, Path)
	
	Setting = BaseRightsCheckKindDescription();
	LoadedSetting = NormalizedSettingValue(SettingValue);
	
	RoleExceptionKey = "RoleExceptions";
	
	For Each Item In LoadedSetting Do
		
		IsBaseSetting = YAxSmokeTestsInternalClientServer.ReadBasicSettingItem(Setting,
																			 Item.Key,
																			 Item.Value,
																			 Path);
		
		If IsBaseSetting Then
			Continue;
		ElsIf Item.Key = RoleExceptionKey Then
			Setting.Insert(RoleExceptionKey,
				YAxSmokeTestsInternalClientServer.NormalizedExceptionSetting(Item.Value));
		EndIf;
		
	EndDo;
	
	Return Setting;
	
EndFunction

Function NormalizedSettingValue(Setting)
	
	If TypeOf(Setting) = Type("Boolean") Then
		Return New Structure("Use", Setting);
	Else
		Return Setting;
	EndIf;
	
EndFunction

Function DefaultSettings()
	
	Settings = YAxSmokeTests.BaseSettingItemDescription();
	Settings.Insert("InteractiveDeletion", BaseRightsCheckKindDescription());
	Settings.Insert("InteractiveDeletionOfMarkedObjects", BaseRightsCheckKindDescription());
	Settings.Insert("NonAdminRead", BaseRightsCheckKindDescription());
	Settings.Use = True;
	
	Return Settings;
	
EndFunction

Function BaseRightsCheckKindDescription()
	
	Setting = YAxSmokeTests.BaseSettingItemDescription();
	Setting.Insert("RoleExceptions", New Array);
	
	Return Setting;
	
EndFunction

#EndRegion

#Region Private

Function SettingKey()
	
	Return "RightsCheck";
	
EndFunction

Procedure RegisterCheckSet(SetPresentation, Checks, MethodName)
	
	If NOT ValueIsFilled(Checks) Then
		Return;
	EndIf;
	
	YAxTests.AddTestSuite(SetPresentation)
		.Configure(YAxAllure
			.Suite("Rights check")
			.SubSuite(SetPresentation));
	
	For Each CheckDescription In Checks Do
		RegisterTest(CheckDescription, MethodName);
	EndDo;
	
EndProcedure

Procedure RegisterTest(CheckDescription, MethodName)
	
	TestPresentation = StrTemplate("%1.%2", CheckDescription.FullName, CheckDescription.Presentation);
	
	YAxTests.AddServerTest(MethodName, TestPresentation, CheckDescription.Tag)
		.Configure(YAxAllure
			.Story(CheckDescription.FullName)
			.SubSuite(CheckDescription.Presentation)
			.Package("Smoke.RightsCheck." + CheckDescription.CheckKey + "." + CheckDescription.FullName))
		.WithParameters(CheckDescription);
	
EndProcedure

Function IsRightsCheckKindSetting(Key)
	
	Return Key = "InteractiveDeletion"
		Or Key = "InteractiveDeletionOfMarkedObjects"
		Or Key = "NonAdminRead";
	
EndFunction

Function RightShouldNotBeGrantedErrorText(CheckDescription, RolesWithRight)
	
	Return StrTemplate("Object `%1` has the right `%2` granted to roles:%3%4",
				CheckDescription.FullName, CheckDescription.Right, Chars.LF, StrConcat(RolesWithRight, Chars.LF));
	
EndFunction

Function NoNonAdminReadErrorText(CheckDescription)
	
	Return StrTemplate("Object `%1` has no role with the `Read` right, apart from the configuration main roles and the exceptions",
				CheckDescription.FullName);
	
EndFunction

#EndRegion