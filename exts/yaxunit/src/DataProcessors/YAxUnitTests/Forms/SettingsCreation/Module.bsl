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

#Region Variables

// List of supported report formats
&AtClient
Var SupportedReportFormats;

// Flag that the question before closing the form is not needed
&AtClient
Var SkipCloseQuestion;

#EndRegion

#Region FormEventHandlers

&AtServer
Procedure OnCreateAtServer(Cancel, StandardProcessing)
	
	For Each LogLevelItem In YAxLogging.LogLevels() Do
		Items.LogLevelField.ChoiceList.Add(LogLevelItem.Value, LogLevelItem.Key);
	EndDo;
	
EndProcedure

&AtClient
Procedure OnOpen(Cancel)
	
	SetDefaultParameters();

	SupportedReportFormats = YAxReportInternal.SupportedReportFormats();
	For Each FormatItem In SupportedReportFormats Do
		Items.ReportFormatField.ChoiceList.Add(FormatItem.Key, FormatItem.Value.Presentation);
	EndDo;

	SkipCloseQuestion = False;

	AttachIdleHandler("LoadRegisteredTests", 0.1, True);

EndProcedure

&AtClient
Procedure BeforeClose(Cancel, Exit, WarningText, StandardProcessing)
	
	If Exit Or SkipCloseQuestion Then
		Return;
	EndIf;
	
	Cancel = True;
	Handler = New NotifyDescription("CloseConfirmationProcessing", ThisObject);
	ShowQueryBox(Handler, "Close the test window?", QuestionDialogMode.YesNo);
	
EndProcedure

#EndRegion

#Region FormHeaderItemsEventHandlers

&AtClient
Procedure ConfigurationFileFieldStartChoice(Item, ChoiceData, StandardProcessing)

	Handler = New NotifyDescription("SetConfigurationFile", ThisObject);
	YAxUserInterfaceInternalClient.ChooseFileToSave(
		YAxUserInterfaceInternalClient.SettingsFileFilter(),
		ConfigurationFile, Handler);
	
EndProcedure

&AtClient
Procedure ProjectDirectoryFieldStartChoice(Item, ChoiceData, StandardProcessing)

	Handler = New NotifyDescription("SaveFileNameToAttribute", ThisObject, "ProjectDirectoryField");
	YAxUserInterfaceInternalClient.ChooseFolder(ProjectDirectory, Handler);
	
EndProcedure

&AtClient
Procedure LaunchFromEnterpriseOnChange(Item)
	
	UpdateLaunchString();
	
EndProcedure

&AtClient
Procedure ConfigurationFileOnChange(Item)
	
	UpdateLaunchString();
	
EndProcedure

&AtClient
Procedure LogOutputFieldStartChoice(Item, ChoiceData, StandardProcessing)

	Handler = New NotifyDescription("SaveFileNameToAttribute", ThisObject, "LogFileName");
	YAxUserInterfaceInternalClient.ChooseFileToSave("*.log|*.log|*.txt|*.txt|All files(*.*)|*.*", LogFileName, Handler);
	
EndProcedure

&AtClient
Procedure ReturnCodeFileNameFieldStartChoice(Item, ChoiceData, StandardProcessing)

	Handler = New NotifyDescription("SaveFileNameToAttribute", ThisObject, "ReturnCodeFileNameField");
	YAxUserInterfaceInternalClient.ChooseFileToSave("All files(*.*)|*.*", ReturnCodeFileName, Handler);
	
EndProcedure

&AtClient
Procedure ReportFileNameFieldStartChoice(Item, ChoiceData, StandardProcessing)
	
	FormatDescription = Undefined;
	If Not SupportedReportFormats.Property(ReportFormat, FormatDescription) Then
		ShowMessageBox(, "Specify the report format first");
		Return;
	EndIf;
	
	Handler = New NotifyDescription("SaveFileNameToAttribute", ThisObject, "ReportFileNameField");
	If FormatDescription.WriteToDirectory Then
		YAxUserInterfaceInternalClient.ChooseFolder(ReportFileName, Handler);
	Else
		YAxUserInterfaceInternalClient.ChooseFileToSave(FormatDescription.FileSelectionFilter, ReportFileName, Handler);
	EndIf;
	
EndProcedure

#EndRegion

#Region FormTableItemsEventHandlersTestTreeTable

&AtClient
Procedure TestTreeMarkOnChange(Item)
	
	Data = Items.TestTreeTable.CurrentData;
	
	If Data.Set = 2 Then
		Data.Set = 0;
	EndIf;
	
	SetValueRecursively(Data.GetItems(), Data.Set);
	UpdateParentMarks(Data);
	
EndProcedure

#EndRegion

#Region FormCommandsEventHandlers

&AtClient
Procedure UncheckAll(Command)
	
	SetValueRecursively(TestTree.GetItems(), 0);
	
EndProcedure

&AtClient
Procedure CheckAll(Command)
	
	SetValueRecursively(TestTree.GetItems(), 1);
	
EndProcedure

&AtClient
Procedure SaveParameters(Command)
	
	If Not HasMarkedTests() Then
		ShowMessageBox(, "Mark the tests to be executed");
		Return;
	EndIf;
	
	If IsBlankString(ConfigurationFile) Then
		Handler = New NotifyDescription("SaveParametersAfterFileSelection", ThisObject);
		YAxUserInterfaceInternalClient.ChooseFileToSave(
			YAxUserInterfaceInternalClient.SettingsFileFilter(),
			ConfigurationFile, Handler);
	Else
		SaveParametersAfterFileSelection(ConfigurationFile);
	EndIf;
	
EndProcedure

#EndRegion

#Region Private

&AtClient
Procedure DisplayTestTree(TestModules, AdditionalParameters) Export
	
	ExtensionRows = New Map();

	For Each ModuleDescriptionItem In TestModules Do
		
		ExtensionName = ModuleDescriptionItem.Metadata.Extension;
		
		ExtensionRow = NewExtensionRow(TestTree, ExtensionRows, ExtensionName);
		ModuleRow = AddModuleRow(ExtensionRow, ModuleDescriptionItem.Metadata);
		
		If ModuleDescriptionItem.TestSets.Count() = 1 Then
			
			For Each TestItem In ModuleDescriptionItem.TestSets[0].Tests Do
				
				AddTestRow(ModuleRow, TestItem);
				
			EndDo;
			
		Else
			
			For Each SetItem In ModuleDescriptionItem.TestSets Do
				
				SetRow = AddSetRow(ModuleRow, SetItem);
				
				For Each TestItem In SetItem.Tests Do
					
					AddTestRow(SetRow, TestItem);
					
				EndDo;
				
			EndDo;
			
		EndIf;
		
	EndDo;

EndProcedure

&AtClient
Function NewExtensionRow(TestsTree, ExtensionRows, ExtensionName)
	
	ExtensionRow = ExtensionRows[ExtensionName];
	If ExtensionRow = Undefined Then
		ExtensionRow = TestsTree.GetItems().Add();
		ExtensionRow.Id = ExtensionName;
		ExtensionRow.Presentation = ExtensionName;
		ExtensionRow.ObjectType = 0;
		
		ExtensionRows.Insert(ExtensionName, ExtensionRow);
	EndIf;
	
	Return ExtensionRow;
		
EndFunction

&AtClient
Function AddModuleRow(Owner, ModuleMetadata)
	
	Row = Owner.GetItems().Add();
	Row.Id = ModuleMetadata.Name;
	Row.Presentation = ModuleMetadata.Name;
	Row.ObjectType = 1;
	
	Return Row;
	
EndFunction

&AtClient
Function AddSetRow(Owner, TestSet)
	
	Row = Owner.GetItems().Add();
	Row.Id = TestSet.Name;
	Row.Presentation = TestSet.Presentation;
	Row.ObjectType = 2;
	
	Return Row;
	
EndFunction

&AtClient
Function AddTestRow(Owner, Test)
	
	Presentation = YAxFactoryInternal.TestPresentation(Test);

	If Owner.ObjectType = 1 Then
		ModuleRow = Owner;
	Else
		ModuleRow = Owner.GetParent();
	EndIf;

	Row = Owner.GetItems().Add();
	Row.Id = StrTemplate("%1.%2", ModuleRow.Id, Test.Name);
	Row.Presentation = StrTemplate("%1, %2", Presentation, StrConcat(Test.CallContexts, ", "));
	Row.ObjectType = 3;
	
	Return Row;
	
EndFunction

&AtClient
Procedure SetValueRecursively(ItemsCollection, Value, Column = "Set")
	
	For Each TreeItem In ItemsCollection Do
		
		TreeItem[Column] = Value;
		
		If ValueIsFilled(TreeItem.GetItems()) Then
			SetValueRecursively(TreeItem.GetItems(), Value, Column);
		EndIf;
		
	EndDo;
	
EndProcedure

&AtClient
Procedure UpdateParentMarks(TreeItem)
	
	Parent = TreeItem.GetParent();
	
	If Parent = Undefined Then
		Return;
	EndIf;
	
	HasMarked = False;
	HasUnmarked = False;
	
	For Each SiblingItem In Parent.GetItems() Do
		
		If SiblingItem.Set = 0 Then
			HasUnmarked = True;
		ElsIf SiblingItem.Set = 1 Then
			HasMarked = True;
		ElsIf SiblingItem.Set = 2 Then
			HasUnmarked = True;
			HasMarked = True;
		EndIf;
		
		If HasUnmarked And HasMarked Then
			Break;
		EndIf;
		
	EndDo;
	
	If HasMarked And HasUnmarked Then
		NewMark = 2;
	ElsIf HasMarked Then
		NewMark = 1;
	Else
		NewMark = 0;
	EndIf;
	
	If Parent.Set = NewMark Then
		Return;
	EndIf;
	
	Parent.Set = NewMark;
	UpdateParentMarks(Parent);
	
EndProcedure

&AtClient
Procedure UpdateLaunchString()
	
	UnitTestLaunchParameters = StrTemplate("%1=%2", YAxLaunchParametersInternal.LaunchKey(), ConfigurationFile);
	
	If LaunchFromConfigurator Then
		
		LaunchParameters = UnitTestLaunchParameters;
		
	Else
		
#If WebClient Then
		Raise "Generating the launch string for the web client is not supported";
#Else
		SystemInfo = New SystemInfo;
#If ThinClient Then
		File = "1cv8c";
#Else
		File = "1cv8";
#EndIf
		LaunchClientPath = YAxFiles.CombinePaths(BinDir(), File);
		Arguments = New Array;
		
		If SystemInfo.PlatformType = PlatformType.Windows_x86 Or SystemInfo.PlatformType = PlatformType.Windows_x86_64 Then
			LaunchClientPath = LaunchClientPath + ".exe";
		EndIf;
		
#If ThickClientOrdinaryApplication Then
		Arguments.Add("ENTERPRISE /RunModeOrdinaryApplication");
#ElsIf ThickClientManagedApplication Then
		Arguments.Add("ENTERPRISE /RunModeManagedApplication");
#EndIf
		
		Arguments.Add(StrTemplate("/IBConnectionString ""%1""", StrReplace(InfoBaseConnectionString(), """", """""")));
		Arguments.Add(StrTemplate("/C ""%1""", UnitTestLaunchParameters));
		
		If ValueIsFilled(UserName()) Then
			Arguments.Add(StrTemplate("/N""%1""", UserName()));
		EndIf;
		
		LaunchParameters = StrTemplate("""%1"" %2", LaunchClientPath, StrConcat(Arguments, " "));
#EndIf
	
	EndIf;
	
EndProcedure

&AtClient
Procedure SaveParametersAfterFileSelection(SelectedFile, AdditionalParameters = Undefined) Export
	
	ConfigurationFile = SelectedFile;
	UpdateLaunchString();
	SaveLaunchConfiguration();
	
EndProcedure

&AtClient
Procedure SetConfigurationFile(SelectedFile, AdditionalParameters) Export
	
	If SelectedFile <> Undefined Then
		ConfigurationFile = SelectedFile;
		UpdateLaunchString();
	EndIf;
	
EndProcedure

&AtClient
Procedure SaveFileNameToAttribute(SelectedFile, AttributeName) Export
	
	If SelectedFile <> Undefined Then
		ThisObject[AttributeName] = SelectedFile;
	EndIf;
	
EndProcedure

&AtClient
Procedure SaveLaunchConfiguration()
	
#If WebClient Then
	Raise "Saving the configuration from the web client is not supported";
#Else
	Configuration = YAxLaunchParametersInternal.DefaultTestParameters();
	Configuration.Delete("RunUnitTests");
	
	Configuration.showReport = ShowReport;
	Configuration.closeAfterTests = CloseAfterTesting;
	Configuration.reportFormat = ReportFormat;
	Configuration.reportPath = ReportFileName;
	Configuration.projectPath = ProjectDirectory;
	
	Configuration.logging.level = LogLevel;
	Configuration.logging.file = LogFileName;
	Configuration.logging.console = ConsoleLogging;
	
	If ValueIsFilled(ReturnCodeFileName) Then
		Configuration.exitCode = ReturnCodeFileName;
	EndIf;
	
	Configuration.filter.Clear();
	
	If Not (IsExtensionFilterSet(Configuration) Or IsModuleFilterSet(Configuration)) Then
		SetTestFilter(Configuration);
	EndIf;
	
	Writer = New JSONWriter();
	IndentSymbols = "  ";
	WriterSettings = New JSONWriterSettings(, IndentSymbols);
	Writer.OpenFile(ConfigurationFile, , , WriterSettings);
	WriteJSON(Writer, Configuration);
	Writer.Close();
#EndIf
	
EndProcedure

&AtClient
Function HasMarkedTests()
	
	For Each ExtensionRow In TestTree.GetItems() Do
		If ExtensionRow.Set > 0 Then
			Return True;
		EndIf;
	EndDo;
	
	Return False;
	
EndFunction

&AtClient
Function IsExtensionFilterSet(Configuration)
	
	Extensions = New Array();
	For Each ExtensionRow In TestTree.GetItems() Do
		
		If ExtensionRow.Set = 2 Then
			Return False;
		ElsIf ExtensionRow.Set = 1 Then
			Extensions.Add(ExtensionRow.Id);
		EndIf;
		
	EndDo;
	
	If Extensions.Count() Then
		Configuration.filter.Insert("extensions", Extensions);
	EndIf;
	
	Return Extensions.Count() > 0;
	
EndFunction

&AtClient
Function IsModuleFilterSet(Configuration)
	
	Modules = New Array();
	
	For Each ExtensionRow In TestTree.GetItems() Do
		
		If ExtensionRow.Set = 0 Then
			Continue;
		EndIf;
		
		For Each ModuleRow In ExtensionRow.GetItems() Do
			
			If ModuleRow.Set = 2 Then
				Return False;
			ElsIf ModuleRow.Set = 1 Then
				Modules.Add(ModuleRow.Id);
			EndIf;
			
		EndDo;
		
	EndDo;
	
	If Modules.Count() Then
		Configuration.filter.Insert("modules", Modules);
	EndIf;
	
	Return Modules.Count() > 0;
	
EndFunction

&AtClient
Procedure SetTestFilter(Configuration)
	
	Tests = New Array();
	AddMarkedTests(TestTree.GetItems(), Tests);
	
	Configuration.filter.Insert("tests", Tests);
	
EndProcedure

&AtClient
Procedure AddMarkedTests(Rows, Tests)
	
	For Each Row In Rows Do
		If Row.Set = 0 Then
			Continue;
		EndIf;
		
		If Row.ObjectType = 3 Then
			Tests.Add(Row.Id);
		Else
			AddMarkedTests(Row.GetItems(), Tests);
		EndIf;
	EndDo;
	
EndProcedure

&AtClient
Procedure CloseConfirmationProcessing(Answer, AdditionalParameters) Export
	
	If Answer = DialogReturnCode.Yes Then
		SkipCloseQuestion = True;
		Close();
	EndIf;
	
EndProcedure

&AtClient
Procedure SetDefaultParameters()
	
	Configuration = YAxLaunchParametersInternal.DefaultTestParameters();
	ReportFormat = Configuration.reportFormat;
	LogLevel = Configuration.logging.level;
	ShowReport = Configuration.showReport;
	CloseAfterTesting = Configuration.closeAfterTests;
	ProjectDirectory = Configuration.projectPath;
	ConsoleLogging = Configuration.logging.console;
	
EndProcedure

&AtClient
Procedure LoadRegisteredTests()

	Handler = New NotifyDescription("DisplayTestTree", ThisObject);
	YAxRunnerInternalClient.LoadRegisteredTests(YAxFactory.LaunchParameters(), Handler);
	
EndProcedure

#EndRegion