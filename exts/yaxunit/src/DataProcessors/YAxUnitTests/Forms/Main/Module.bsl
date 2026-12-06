//©///////////////////////////////////////////////////////////////////////////©//
//
//  Copyright 2021-2023 BIA-Technologies Limited Liability Company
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

// Contains the descriptions of the executable test modules (sets and tests)
&AtClient
Var ExecutableTestModules;

// Stores the test run parameters by identifiers
&AtClient
Var DataByIdentifiers;

&AtClient
Var TestRunParameters;

// Flag that the question before closing the form is not needed
&AtClient
Var SkipCloseQuestion;

#EndRegion

#Region FormEventHandlers

&AtServer
Procedure OnCreateAtServer(Cancel, StandardProcessing)
	
	If IsTempStorageURL(Parameters.StorageAddress) Then
		ReportAddress = Parameters.StorageAddress;
	Else
		LoadTestsOnOpen = True;
	EndIf;
	
	For Each FormatItem In ErrorOutputFormats() Do
		Items.ErrorOutputFormatField.ChoiceList.Add(FormatItem.Key, FormatItem.Key);
	EndDo;
	
	ParametersFileName = SavedParametersFileName();
	
EndProcedure

&AtClient
Procedure OnOpen(Cancel)
	
	If ValueIsFilled(ReportAddress) Then
		ReportDataValue = ReportData(ReportAddress);
		AfterTestsLoading(ReportDataValue.TestResults, ReportDataValue.LaunchParameters);
		ParametersFileName = YAxLaunchParametersInternal.TestLaunchParametersFile();
	ElsIf LoadTestsOnOpen Then
		LoadTestParameters();
		AttachIdleHandler("LoadRegisteredTests", 0.1, True);
	EndIf;
	
	SwitchErrorOutput();
	UpdateCaption();
	
	SkipCloseQuestion = False;
	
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
Procedure ErrorOutputFormatOnChange(Item)
	
	SwitchErrorOutput();
	
EndProcedure

#EndRegion

#Region FormTableItemsEventHandlers

&AtClient
Procedure TestTreeOnActivateRow(Item)
	
	CurrentTestTreeItemChanged();
	
EndProcedure

#EndRegion

#Region FormCommandsEventHandlers

&AtClient
Procedure Compare(Command)
	
	Data = CurrentErrorData();
	
	If Data = Undefined Or IsBlankString(Data.ExpectedValue) And IsBlankString(Data.ActualValue) Then
		Return;
	EndIf;
	
	FormParameters = New Structure("ExpectedValue, ActualValue", Data.ExpectedValue, Data.ActualValue);
	
	OpenForm("DataProcessor.YAxUnitTests.Form.Comparison", FormParameters, ThisObject, , , , , FormWindowOpeningMode.LockOwnerWindow);
	
EndProcedure

&AtClient
Procedure ExecutionTimeMeasurement(Command)
	
	Handler = New NotifyDescription("AfterIterationsCountInput", ThisObject);
	ShowInputNumber(Handler, 100, "Specify the number of measurement iterations", 3, 0);
	
EndProcedure

#Region TestRun

&AtClient
Procedure RunAllTests(Command)
	
	ExecuteTestModules(ExecutableTestModules);
	
EndProcedure

&AtClient
Procedure RerunFailedTests(Command)
	
	TestExecutionStatuses = YAxFactory.TestExecutionStatuses();
	Statuses = YAxCollections.ValueToArray(TestExecutionStatuses.Error, TestExecutionStatuses.Broken);
	
	Modules = ModulesByStatus(Statuses);
	ExecuteTestModules(Modules);
	
EndProcedure

&AtClient
Procedure RunSelectedTests(Command)
	
	Modules = SelectedTestModules();
	ExecuteTestModules(Modules);
	
EndProcedure

&AtClient
Procedure AfterSelectedModulesExecution(Result, ExecutionParameters) Export
	
	AfterTestsExecution(Result);
	
EndProcedure

#EndRegion

#Region Settings

&AtClient
Procedure EditSettings(Command)
	
	OpenForm("DataProcessor.YAxUnitTests.Form.SettingsCreation", , ThisObject);
	
EndProcedure

&AtClient
Procedure LoadSettings(Command)
	
	Handler = New NotifyDescription("ParametersFileSelectionHandler", ThisObject);
	YAxUserInterfaceInternalClient.ChooseFileToOpen(
		YAxUserInterfaceInternalClient.SettingsFileFilter(),
		ParametersFileName, Handler);
	
EndProcedure

&AtClient
Procedure ReloadSettings(Command)

	LoadTestParameters();

	Handler = New NotifyDescription("ReloadTestsQuestionHandler", ThisObject);
	ShowQueryBox(Handler, "Reload the tests?", QuestionDialogMode.YesNo);
	
EndProcedure

#EndRegion

&AtClient
Procedure ReloadTests(Command)

	LoadRegisteredTests();
	
EndProcedure

#EndRegion

#Region Private

#Region ReportOutput

&AtServerNoContext
Function ReportData(Val StorageAddress)
	
	Data = GetFromTempStorage(StorageAddress);
	DeleteFromTempStorage(StorageAddress);
	
	Return Data;
	
EndFunction

&AtClient
Procedure DisplayTestResult(TestRow, Test, TestSet)
	
	TestRow.Presentation = Test.Name;
	TestRow.Context = NormalizeContext(TestSet.Mode);
	TestRow.PresentationExecutionTime = YAxCommon.DurationPresentation(Test.Duration);
	TestRow.ExecutionTime = Test.Duration;
	TestRow.State = Test.Status;
	TestRow.ObjectType = 3;
	TestRow.Picture = StatusPicture(Test.Status);
	
	FillErrors(TestRow, Test);
	
EndProcedure

&AtClient
Function UpdateSetStatistics(SetRow)
	
	SetStatistics = CalcSetStatistics(SetRow);
	Statuses = YAxFactory.TestExecutionStatuses();
	
	If SetStatistics.Broken Then
		SetRow.State = Statuses.Broken;
	ElsIf SetStatistics.Failed Then
		SetRow.State = Statuses.Error;
	ElsIf SetStatistics.Skipped Then
		SetRow.State = Statuses.Skipped;
	ElsIf SetStatistics.Unknown Then
		SetRow.State = Statuses.Error;
	ElsIf SetStatistics.Pending Then
		SetRow.State = Statuses.Pending;
	Else
		SetRow.State = Statuses.Success;
	EndIf;
	
	If SetRow.State = Statuses.Pending And ValueIsFilled(SetRow.Errors) Then
		SetRow.Progress = StatusPicture(Statuses.Broken);
		Return SetStatistics;
	EndIf;
	
	SetRow.Progress = StatisticsPicturePresentation(SetStatistics);
	
	SetRow.PresentationExecutionTime = YAxCommon.DurationPresentation(SetStatistics.TotalDuration);
	SetRow.ExecutionTime = SetStatistics.TotalDuration;
	
	Return SetStatistics;
	
EndFunction

&AtClient
Procedure UpdateTotalStatistics(RefreshSetStatistics)
	
	TotalStatistics = NewStatistics();
	
	For Each SetRow In TestTree.GetItems() Do
		
		If RefreshSetStatistics Then
			SetStatistics = UpdateSetStatistics(SetRow);
		Else
			SetStatistics = CalcSetStatistics(SetRow);
		EndIf;
		
		For Each StatisticItem In SetStatistics Do
			YAxCommon.Increment(TotalStatistics[StatisticItem.Key], StatisticItem.Value);
		EndDo;
		
	EndDo;
	
	Items.ExecutionStatistics.Title = StatisticsPresentation(TotalStatistics);
	
EndProcedure

&AtClient
Function CalcSetStatistics(SetRow)
	
	SetStatistics = NewStatistics();
	Statuses = YAxFactory.TestExecutionStatuses();
	
	For Each TestRow In SetRow.GetItems() Do
		
		IncrementStatistics(SetStatistics, TestRow.State, Statuses);
		YAxCommon.Increment(SetStatistics.TotalDuration, TestRow.ExecutionTime);
		
	EndDo;
	
	Return SetStatistics;
	
EndFunction

&AtClient
Procedure FillErrors(TreeRow, ObjectDescription)
	
	TreeRow.Errors.Clear();
	For Each ErrorItem In ObjectDescription.Errors Do
		
		ErrorRow = TreeRow.Errors.Add();
		FillPropertyValues(ErrorRow, ErrorItem);
		ErrorRow.Log.LoadValues(ErrorItem.Log);
		ErrorRow.ExpectedValue = YAxCollections.StructureValue(ErrorItem, "ExpectedValue");
		ErrorRow.ActualValue = YAxCollections.StructureValue(ErrorItem, "CheckedValue");
		
	EndDo;
	
EndProcedure

&AtClient
Function NewStatistics()
	
	Statistics = New Structure();
	Statistics.Insert("Total", 0);
	Statistics.Insert("Success", 0);
	Statistics.Insert("Failed", 0);
	Statistics.Insert("Broken", 0);
	Statistics.Insert("Skipped", 0);
	Statistics.Insert("Pending", 0);
	Statistics.Insert("Unknown", 0);
	Statistics.Insert("TotalDuration", 0);
	
	Return Statistics;
	
EndFunction

&AtClient
Function NormalizeContext(Context)
	
	ExecutionMode = YAxFactoryInternal.ExecutionContext(Context);
	
	If ExecutionMode = Undefined Then
		Return Context;
	EndIf;
	
	Return ExecutionMode;
	
EndFunction

&AtClient
Procedure IncrementStatistics(Statistics, Status, Val Statuses = Undefined)
	
	If Statuses = Undefined Then
		Statuses = YAxFactory.TestExecutionStatuses();
	EndIf;
	
	YAxCommon.Increment(Statistics.Total);
	
	If Status = Statuses.Success Then
		
		YAxCommon.Increment(Statistics.Success);
		
	ElsIf Status = Statuses.Broken Or Status = Statuses.NotImplemented Then
		
		YAxCommon.Increment(Statistics.Broken);
		
	ElsIf Status = Statuses.Error Then
		
		YAxCommon.Increment(Statistics.Failed);
		
	ElsIf Status = Statuses.Skipped Then
		
		YAxCommon.Increment(Statistics.Skipped);
		
	ElsIf Status = Statuses.Pending Then
		
		YAxCommon.Increment(Statistics.Pending);
		
	Else
		
		YAxCommon.Increment(Statistics.Unknown);
		
	EndIf;
	
EndProcedure

#EndRegion

#Region UserInterface

&AtClient
Function StatusPicture(Status)
	
	Statuses = YAxFactory.TestExecutionStatuses();
	
	If Status = Statuses.Success Then
		
		Return PictureLib.YAxSuccess;
		
	ElsIf Status = Statuses.Broken Or Status = Statuses.NotImplemented Then
		
		Return PictureLib.YAxError;
		
	ElsIf Status = Statuses.Error Then
		
		Return PictureLib.YAxFailed;
		
	ElsIf Status = Statuses.Skipped Then
		
		Return PictureLib.YAxSkipped;
		
	Else
		
		Return PictureLib.YAxUnknown;
		
	EndIf;
	
EndFunction

&AtClient
Function StatisticsPresentation(Statistics)
	
	StatisticsBlocks = New Array();
	Separator = ";    ";
	
	StatisticsBlocks.Add(StrTemplate("Tests: %1/%2", Statistics.Total - Statistics.Skipped - Statistics.Pending, Statistics.Total));
	
	If Statistics.Pending Then
		StatisticsBlocks.Add(Separator);
		StatisticsBlocks.Add(PictureLib.YAxUnknown);
		StatisticsBlocks.Add(" Pending: " + Statistics.Pending);
	EndIf;
	
	If Statistics.Skipped Then
		StatisticsBlocks.Add(Separator);
		StatisticsBlocks.Add(PictureLib.YAxSkipped);
		StatisticsBlocks.Add(" Skipped: " + Statistics.Skipped);
	EndIf;
	
	StatisticsBlocks.Add(Separator);
	StatisticsBlocks.Add(PictureLib.YAxSuccess);
	StatisticsBlocks.Add(" Passed: " + Statistics.Success);
	
	StatisticsBlocks.Add(Separator);
	StatisticsBlocks.Add(PictureLib.YAxError);
	StatisticsBlocks.Add(" Broken: " + Statistics.Broken);
	
	StatisticsBlocks.Add(Separator);
	StatisticsBlocks.Add(PictureLib.YAxFailed);
	StatisticsBlocks.Add(" Failed: " + Statistics.Failed);
	
	If Statistics.Unknown Then
		StatisticsBlocks.Add(Separator);
		StatisticsBlocks.Add(PictureLib.YAxUnknown);
		StatisticsBlocks.Add(" Unknown: " + Statistics.Unknown);
	EndIf;
	
	StatisticsBlocks.Add(Separator);
	StatisticsBlocks.Add(" Execution time: " + YAxCommon.DurationPresentation(Statistics.TotalDuration));
	
	Return New FormattedString(StatisticsBlocks);
	
EndFunction

&AtClient
Function StatisticsPicturePresentation(Statistics)
	
	Text = StatisticsBlocks(Statistics);
	
	Return New Picture(GetBinaryDataFromString(Text));
	
EndFunction

&AtClient
Function StatisticsBlocks(Statistics)
	
	Blocks = New Array();
	Keys = "Quantity, Color";
	
	Blocks.Add(New Structure(Keys, Statistics.Success, "25AE88"));
	Blocks.Add(New Structure(Keys, Statistics.Skipped, "999999"));
	Blocks.Add(New Structure(Keys, Statistics.Failed, "EFCE4A"));
	Blocks.Add(New Structure(Keys, Statistics.Broken, "D75A4A"));
	Blocks.Add(New Structure(Keys, Statistics.Pending, "BBBBBB"));
	Blocks.Add(New Structure(Keys, Statistics.Unknown, "9400d3"));
	
	Shift = 0;
	Height = 20;
	
	Text = "";
	
	For Index = 0 To Blocks.UBound() Do
		
		If Blocks[Index].Quantity = 0 Then
			Continue;
		EndIf;
		
		CountText = String(Blocks[Index].Quantity);
		BlockWidth = Max(Height * 2, StrLen(CountText) * 8 + 12);
		
		Text = Text + StrTemplate(
			"	<rect x=""%1"" y=""2"" width=""%2"" height=""%3"" rx=""4"" ry=""4"" style=""fill:none;stroke:#%4;stroke-width:2""/>
			|	<text x=""%5"" y=""%6"" dominant-baseline=""middle"" text-anchor=""middle"" style=""fill:#%4;"">%7</text>
			|",
			Shift + 2,
			BlockWidth - 4,
			Height - 3,
			Blocks[Index].Color,
			Shift + BlockWidth / 2,
			Height - 4,
			CountText);

		YAxCommon.Increment(Shift, Height * 2 + 2);
		
	EndDo;
	
	Return StrTemplate("<svg version=""1.1"" xmlns=""http://www.w3.org/2000/svg"" xmlns:xlink=""http://www.w3.org/1999/xlink""
					  |  x=""0px"" y=""0px"" width=""%1px"" height=""%2px""
					  |  viewBox=""0 0 %1 %2"">
					  |	%3
					  |</svg>", Shift, Height + 2, Text);
	
EndFunction

&AtClient
Procedure CurrentTestTreeItemChanged()
	
	Data = Items.TestTree.CurrentData;
	
	If Data = Undefined Then
		Return;
	EndIf;
	
	If Data.Errors.Count() Then
		Items.TestTreeErrors.CurrentRow = Data.Errors[0].GetID();
	EndIf;
	
	DisplayErrorData();
	UpdateCompareAvailability();
	
EndProcedure

#EndRegion

#Region TestLoading

&AtClient
Procedure LoadRegisteredTests()
	
	If TestRunParameters = Undefined Then
		TestRunParameters = YAxLaunchParametersInternal.DefaultTestParameters();
	EndIf;
	
	Handler = New NotifyDescription("AfterTestsLoading", ThisObject, TestRunParameters);
	YAxRunnerInternalClient.LoadExecutableTests(TestRunParameters, Handler);
	ShowUserNotification("Test tree", , "Tests loaded", PictureLib.YAxStructure);
	
EndProcedure

&AtClient
Procedure AfterTestsLoading(Result, LaunchParameters) Export
	
	ExecutableTestModules = Result;
	TestRunParameters = LaunchParameters;
	
	DataByIdentifiers = New Structure("Tests, Sets, Modules", New Map, New Map, New Map);
	TestTree.GetItems().Clear();
	
	For Each TestModuleItem In ExecutableTestModules Do
		
		For Each TestSetItem In TestModuleItem.TestSets Do
			
			SetTags = YAxStrings.UniqueStrings(YAxCollections.MergeArrays(TestModuleItem.Tags, TestSetItem.Tags));
			
			SetRow = TestTree.GetItems().Add();
			SetRow.Set = True;
			SetRow.Presentation = TestSetItem.Presentation;
			SetRow.Context = NormalizeContext(TestSetItem.Mode);
			SetRow.PresentationExecutionTime = YAxCommon.DurationPresentation(TestSetItem.Duration);
			SetRow.ExecutionTime = TestSetItem.Duration;
			SetRow.ObjectType = 2;
			SetRow.Tags = StrConcat(SetTags, ", ");
			
			FillErrors(SetRow, TestSetItem);
			
			TestSetItem.Insert("Id", SetRow.GetID());
			DataByIdentifiers.Sets.Insert(TestSetItem.Id, TestSetItem);
			DataByIdentifiers.Modules.Insert(TestSetItem.Id, TestModuleItem);
			
			For Each TestItem In TestSetItem.Tests Do
				
				TestRow = SetRow.GetItems().Add();
				
				DisplayTestResult(TestRow, TestItem, TestSetItem);
				TestRow.Tags = StrConcat(TestItem.Tags, ", ");
				
				TestItem.Insert("Id", TestRow.GetID());
				DataByIdentifiers.Tests.Insert(TestItem.Id, TestItem);
				
			EndDo;
			
		EndDo;
		
	EndDo;
	
	UpdateTotalStatistics(True);
	
	YAxRunnerInternalClient.ResetExecutionState();
	
EndProcedure

#EndRegion

#Region TestRun

&AtClient
Procedure BeforeTestsExecution(Modules, Cancel)
	
	If Modules.Count() = 0 Then
		ShowMessageBox( , "There are no tests to run");
		Cancel = True;
		Return;
	EndIf;
	
	NotifyUser("Test run", "Test execution started");
	
	For Each ModuleItem In Modules Do
		ResetTestState(ModuleItem);
	EndDo;
	
EndProcedure

&AtClient
Procedure AfterTestsExecution(Modules)
	
	For Each ModuleItem In Modules Do
		
		For Each TestSetItem In ModuleItem.TestSets Do
			
			For Each TestItem In TestSetItem.Tests Do
				
				Row = TestTree.FindById(TestItem.Id);
				DisplayTestResult(Row, TestItem, TestSetItem);
				
			EndDo;
			
			Row = TestTree.FindById(TestSetItem.Id);
			FillErrors(Row, TestSetItem);
			UpdateSetStatistics(Row);
			
		EndDo;
		
	EndDo;
	
	UpdateTotalStatistics(False);
	
	YAxRunnerInternalClient.ResetExecutionState();
	
	CurrentTestTreeItemChanged();
	NotifyUser("Test run finished", "Test execution finished");
	
EndProcedure

&AtClient
Procedure ExecuteTestModules(Modules)
	
	Cancel = False;
	
	BeforeTestsExecution(Modules, Cancel);
	
	If Cancel Then
		Return;
	EndIf;
	
	Handler = New NotifyDescription("AfterSelectedModulesExecution", ThisObject);
	YAxRunnerInternalClient.RunTestModules(TestRunParameters, Modules, Handler);
	
EndProcedure

&AtClient
Procedure ResetTestState(ModuleItem)
	
	Statuses = YAxFactory.TestExecutionStatuses();
	
	ModuleItem.Errors.Clear();
	
	For Each TestSetItem In ModuleItem.TestSets Do
		TestSetItem.Errors.Clear();
		TestSetItem.Run = True;
		
		For Each TestItem In TestSetItem.Tests Do
			TestItem.Errors.Clear();
			TestItem.Status = Statuses.Pending;
		EndDo;
	EndDo;
	
EndProcedure

&AtClient
Function SelectedTestModules()
	
	ModulesToRun = New Array();
	
	SelectedRows = Items.TestTree.SelectedRows;
	
	If SelectedRows.Count() = 0 Then
		Return ModulesToRun;
	EndIf;
	
	Sets = New Array;
	Tests = New Array;
	ModulesToRunMap = New Map();
	SetsToRunMap = New Map();
	
	For Each RowIdentifier In SelectedRows Do
		
		If DataByIdentifiers.Sets[RowIdentifier] <> Undefined Then
			Sets.Add(DataByIdentifiers.Sets[RowIdentifier]);
			ModulesToRunMap.Insert(DataByIdentifiers.Modules[RowIdentifier]);
		EndIf;
		
	EndDo;
	
	For Each RowIdentifier In SelectedRows Do
		
		TestItem = DataByIdentifiers.Tests[RowIdentifier];
		If TestItem = Undefined Then
			Continue;
		EndIf;
		
		SetIdentifier = TestTree.FindById(RowIdentifier).GetParent().GetID();
		TestSetItem = DataByIdentifiers.Sets[SetIdentifier];
		ModuleItem = DataByIdentifiers.Modules[SetIdentifier];
		
		If TestSetItem <> Undefined And Sets.Find(TestSetItem) = Undefined Then
			Tests.Add(New Structure("Test, Set", TestItem, TestSetItem));
			ModulesToRunMap.Insert(ModuleItem);
			SetsToRunMap.Insert(TestSetItem);
		EndIf;
		
	EndDo;
	
	For Each TestSetItem In YAxCollections.UnloadValues(SetsToRunMap, "Key") Do
		Copy = YAxCollections.CopyStructure(TestSetItem, False);
		Copy.Tests = New Array;
		SetsToRunMap.Insert(TestSetItem, Copy);
		Sets.Add(Copy);
	EndDo;
	
	For Each TestItem In Tests Do
		SetToRun = SetsToRunMap[TestItem.Set];
		SetToRun.Tests.Add(TestItem.Test);
	EndDo;
	
	For Each ModuleItem In YAxCollections.UnloadValues(ModulesToRunMap, "Key") Do
		Copy = YAxCollections.CopyStructure(ModuleItem, False);
		Copy.TestSets = New Array;
		ModulesToRunMap.Insert(ModuleItem, Copy);
		ModulesToRun.Add(Copy);
	EndDo;
	
	For Each TestSetItem In Sets Do
		
		ModuleItem = DataByIdentifiers.Modules[TestSetItem.Id];
		ModuleToRun = ModulesToRunMap[ModuleItem];
		ModuleToRun.TestSets.Add(TestSetItem);
		
	EndDo;
	
	Return ModulesToRun;
	
EndFunction

&AtClient
Function ModulesByStatus(Statuses)
	
	ModulesToRun = New Array();
	
	For Each ModuleItem In ExecutableTestModules Do
		
		SetsToRun = New Array();
		
		For Each TestSetItem In ModuleItem.TestSets Do
			
			TestsToRun = New Array();
			
			For Each TestItem In TestSetItem.Tests Do
				If Statuses.Find(TestItem.Status) <> Undefined Then
					TestsToRun.Add(TestItem);
				EndIf;
			EndDo;
			
			If TestsToRun.Count() Then
				SetToRun = YAxCollections.CopyStructure(TestSetItem, False);
				SetToRun.Tests = TestsToRun;
				SetsToRun.Add(SetToRun);
			EndIf;
			
		EndDo;
		
		If SetsToRun.Count() Then
			
			ModuleToRun = YAxCollections.CopyStructure(ModuleItem, False);
			ModuleToRun.TestSets = SetsToRun;
			ModulesToRun.Add(ModuleToRun);
			
		EndIf;
		
	EndDo;
	
	Return ModulesToRun;
	
EndFunction

&AtClient
Procedure RunTestsByParameters(LaunchParameters, Handler)
	
	YAxRunnerInternalClient.RunUnitTestsBySettings(LaunchParameters, Handler);
	
EndProcedure

#EndRegion

#Region LaunchParameters

&AtClient
Function NewLaunchParameters()
	
	LaunchParameters = YAxLaunchParametersInternal.DefaultTestParameters();
	LaunchParameters.closeAfterTests = False;
	LaunchParameters.showReport = False;
	LaunchParameters.RunUnitTests = True;
	
	Return LaunchParameters;
	
EndFunction

#EndRegion

&AtClient
Procedure UpdateCompareAvailability()
	
	Data = CurrentErrorData();
	Items.CompareButton.Enabled = Data <> Undefined And (Not IsBlankString(Data.ExpectedValue) Or Not IsBlankString(Data.ActualValue));
	
EndProcedure

&AtClient
Function CurrentErrorData()
	
	Data = Items.TestTreeErrors.CurrentData;
	
	If Data <> Undefined Or ErrorOutputFormat = ErrorOutputFormats().Text Then
		Return Data;
	EndIf;
	
	CurrentTestNode = Items.TestTree.CurrentData;
	
	If CurrentTestNode <> Undefined And ValueIsFilled(CurrentTestNode.Errors) Then
		Return CurrentTestNode.Errors[0];
	EndIf;
	
EndFunction

&AtClient
Procedure AfterIterationsCountInput(Result, AdditionalParameters) Export
	
	If Not ValueIsFilled(Result) Then
		Return;
	EndIf;
	
	MeasurementParameters = New Structure();
	MeasurementParameters.Insert("LaunchParameters", NewLaunchParameters());
	MeasurementParameters.Insert("IterationCount", Result);
	MeasurementParameters.Insert("CurrentIteration", 0);
	MeasurementParameters.Insert("Measurements", New Array());
	MeasurementParameters.Insert("IterationStart");

	AfterIterationExecution(Undefined, MeasurementParameters);
	
EndProcedure

&AtClient
Procedure AfterIterationExecution(Result, MeasurementParameters) Export
	
	If MeasurementParameters.CurrentIteration > 0 Then
		Duration = CurrentUniversalDateInMilliseconds() - MeasurementParameters.IterationStart;
		MeasurementParameters.Measurements.Add(Duration);
	EndIf;
	
	If YAxCommon.Increment(MeasurementParameters.CurrentIteration) <= MeasurementParameters.IterationCount Then
		
		Handler = New NotifyDescription("AfterIterationExecution", ThisObject, MeasurementParameters);
		MeasurementParameters.IterationStart = CurrentUniversalDateInMilliseconds();
		RunTestsByParameters(MeasurementParameters.LaunchParameters, Handler);
		
	Else
		
		TotalTime = 0;
		For Each Measurement In MeasurementParameters.Measurements Do
			YAxCommon.Increment(TotalTime, Measurement);
		EndDo;
		
		List = New ValueList();
		List.LoadValues(MeasurementParameters.Measurements);
		List.SortByValue();
		
		TotalTime = Round(TotalTime / 1000, 2);
		AverageTime = Round(TotalTime / MeasurementParameters.Measurements.Count(), 2);
		MedianTime = Round(List[Int(List.Count() / 2) + 1].Value / 1000, 2);
		
		MessageText = StrTemplate("Iterations: %1
							  |Total time: %2 s
							  |Average time: %3 s
							  |Median time: %4 s", MeasurementParameters.Measurements.Count(), TotalTime, AverageTime, MedianTime);
		
		YAxCommon.MessageToUser(MessageText);
		
	EndIf;
	
EndProcedure

&AtClient
Procedure NotifyUser(Text, Explanation)
	
	ShowUserNotification(Text,
								   ,
								   Explanation,
								   PictureLib.YAxSubsystem,
								   UserNotificationStatus.Important,
								   UUID);
	
EndProcedure

#Region ErrorOutput

&AtClient
Procedure SwitchErrorOutput()
	
	Formats = ErrorOutputFormats();
	If Not ValueIsFilled(ErrorOutputFormat) Then
		ErrorOutputFormat = Formats.HTML;
	EndIf;
	
	Items.TestTreeErrors.Visible = ErrorOutputFormat = Formats.Text;
	Items.TestTreeErrorsStack.Visible = ErrorOutputFormat = Formats.Text;
	Items.ErrorDisplayField.Visible = ErrorOutputFormat = Formats.HTML;
	
	If ErrorOutputFormat = Formats.HTML Then
		DisplayErrorData();
	EndIf;
	
EndProcedure

&AtClientAtServerNoContext
Function ErrorOutputFormats()
	
	Formats = New Structure();
	Formats.Insert("Text", "Text");
	Formats.Insert("HTML", "HTML");
	
	Return Formats;
	
EndFunction

&AtClient
Procedure DisplayErrorData()
	
	CurrentTestNode = Items.TestTree.CurrentData;
	If CurrentTestNode = Undefined Or Not ValueIsFilled(CurrentTestNode.Errors) Then
		If IsTempStorageURL(ErrorDisplayField) Then
			DeleteFromTempStorage(ErrorDisplayField);
		EndIf;
		
		Formats = ErrorOutputFormats();
		
		If ErrorOutputFormat = Formats.HTML Then
			ErrorDisplayField = "<html></html>";
		Else
			ErrorDisplayField = Undefined;
		EndIf;

		Return;
	EndIf;
	
	ErrorDisplayField = ErrorTreeHTML(ErrorDisplayField, CurrentTestNode.Errors);
	
EndProcedure

&AtServerNoContext
Function ErrorTreeHTML(Val StorageAddress, Val Errors)
	
	If IsTempStorageURL(StorageAddress) Then
		DeleteFromTempStorage(StorageAddress);
	EndIf;
	
	Blocks = New Array();
	
	For Each ErrorItem In Errors Do
		OutputErrorData(Blocks, ErrorItem);
	EndDo;
	
	ErrorPresentationTemplate = YAxCommon.Template("CommonTemplate.YAxErrorInfo").GetText();
	ErrorPresentation = StrReplace(ErrorPresentationTemplate, "TREE_CONTENT", StrConcat(Blocks, Chars.LF));
	
	Return ErrorPresentation;

EndFunction

&AtServerNoContext
Procedure OutputErrorData(Blocks, ErrorItem)
	
	ErrorTypes = YAxFactoryInternal.ErrorTypes();
	If ErrorItem.ErrorType = ErrorTypes.AssertionError Then
		CssClass = "failure";
	ElsIf ErrorItem.ErrorType = ErrorTypes.Skipped Then
		CssClass = "skipped";
	Else
		CssClass = "error";
	EndIf;
	
	Blocks.Add(StrTemplate("<div class='row main %1'>
							 |<div class='row-title'>
							 |	<span class='caret'></span>
							 |	<span class='status'></span>
							 |	<pre>%2</pre>
							 |</div>
							 |", CssClass, EscapeSpecialCharacters(ErrorItem.Message)));
	If ValueIsFilled(ErrorItem.Log) Or ValueIsFilled(ErrorItem.Stack) Then
		Blocks.Add("<div class='nested'>");
		OutputLog(Blocks, ErrorItem.Log);
		OutputStack(Blocks, ErrorItem.Stack, CssClass);
		Blocks.Add("</div>");
	EndIf;
	Blocks.Add("</div>");
	
EndProcedure

&AtServerNoContext
Procedure OutputLog(Blocks, Log)
	
	If Not ValueIsFilled(Log) Then
		Return;
	EndIf;
	
	Blocks.Add("<div class='log-block side'>
				   |	<span class='log-title'>Execution log</span>
				   |	<div class='nested'>");
	For Each LineItem In Log Do
		Blocks.Add(StrTemplate("	<pre class='note-line'>%1</pre>", EscapeSpecialCharacters(LineItem)));
	EndDo;
	Blocks.Add("</div></div>");
	
EndProcedure

&AtServerNoContext
Procedure OutputStack(Blocks, StackPresentation, CssClass)
	
	If Not ValueIsFilled(StackPresentation) Then
		Return;
	EndIf;
	
	ParsedStack = ParseStack(StackPresentation);
	
	Blocks.Add(StrTemplate("<div class='row main %1' style='margin-left:1em'>
							 |<div class='row-title'>
							 |	<span class='caret'></span>
							 |	<span class='status'></span>
							 |	<pre>%2</pre>
							 |</div>
							 |<div class='nested'>
							 |", CssClass, EscapeSpecialCharacters(ParsedStack.Message)));
	
	For Each LineItem In ParsedStack.Lines Do
		Blocks.Add(StrTemplate("<div class='row-title side line' style='margin-left:1em'></span><span class='status'></span>
								 |<pre>%1</pre>
								 |</div>
								 |", EscapeSpecialCharacters(LineItem)));
	EndDo;
	
	Blocks.Add("</div></div>");
	
EndProcedure

&AtServerNoContext
Function EscapeSpecialCharacters(Val SourceString)

	SourceString = StrReplace(SourceString, "&", "&amp;");
	SourceString = StrReplace(SourceString, """", "&quot;");
	SourceString = StrReplace(SourceString, "<", "&lt;");
	SourceString = StrReplace(SourceString, ">", "&gt;");
	SourceString = StrReplace(SourceString, "‘", "&apos;");

	Return TrimAll(SourceString);

EndFunction

&AtServerNoContext
Function ParseStack(StackPresentation)
	
	Separator = Chars.LF;
	Lines = StrSplit(StackPresentation, Separator);
	
	Root = New Structure("Message, Lines", Undefined, New Array());
	
	For Index = 0 To Lines.UBound() Do
		
		LineItem = Lines[Index];
		If StrStartsWith(LineItem, "{") And StrFind(LineItem, ")}") Then
			LineNumber = Index;
			Break;
		EndIf;
		
		Root.Message = YAxStrings.AppendString(Root.Message, LineItem, Separator);
	EndDo;
	
	For Index = LineNumber To Lines.UBound() Do
		LineItem = Lines[Index];
		If StrStartsWith(LineItem, "{") And StrFind(LineItem, ")}") Then
			Root.Lines.Add(LineItem);
		EndIf;
	EndDo;
	
	Return Root;
	
EndFunction

#EndRegion

&AtClient
Procedure CloseConfirmationProcessing(Answer, AdditionalParameters) Export
	
	If Answer = DialogReturnCode.Yes Then
		SkipCloseQuestion = True;
		Close();
	EndIf;
	
EndProcedure

&AtClient
Procedure ParametersFileSelectionHandler(FileName, AdditionalParameters) Export

	ParametersFileName = FileName;
	LoadTestParameters();
	SaveParametersFileName(ParametersFileName);

	Handler = New NotifyDescription("ReloadTestsQuestionHandler", ThisObject);
	ShowQueryBox(Handler, "Reload the tests?", QuestionDialogMode.YesNo);

EndProcedure

&AtClient
Procedure ReloadTestsQuestionHandler(Answer, AdditionalParameters) Export

	If Answer = DialogReturnCode.Yes Then
		LoadRegisteredTests();
	EndIf;
	
EndProcedure

&AtClient
Procedure UpdateCaption()
	
	DefaultCaption = "YAxUnit";
	
	If ValueIsFilled(ParametersFileName) Then
		Caption = StrTemplate("%1: %2", DefaultCaption, ParametersFileName);
	Else
		Caption = DefaultCaption;
	EndIf;
	
EndProcedure

&AtClient
Procedure LoadTestParameters()
	
	If Not ValueIsFilled(ParametersFileName) Then
		Return;
	EndIf;
	
	UpdateCaption();
	
	Try
		TestRunParameters = YAxLaunchParametersInternal.LaunchParametersFromFile(ParametersFileName, Undefined);
	Except
		Error = ErrorInfo();
	EndTry;
	
	If Error = Undefined Then
		ShowUserNotification("Test settings", , "Settings loaded", PictureLib.YAxSettings);
	Else
		ShowMessageBox(, "Failed to load the test settings. " + BriefErrorDescription(Error));
	EndIf;
	
EndProcedure

#Region SavedParameters

&AtServerNoContext
Function SavedParametersFileName()
	
	Return ValueFromCommonSettingsStorage(ObjectKey(), ParametersFileNameKey());
	
EndFunction

&AtServerNoContext
Procedure SaveParametersFileName(Val FileName)
	
	CommonSettingsStorage.Save(ObjectKey(), ParametersFileNameKey(), FileName);
	
EndProcedure

&AtServerNoContext
Function ValueFromCommonSettingsStorage(Val ObjectKey, Val SettingsKey, Val ExpectedType = Undefined)
	
	Value = CommonSettingsStorage.Load(ObjectKey, SettingsKey);
	
	If ExpectedType <> Undefined Then
		Value = ExpectedType.Cast(Value);
	EndIf;
	
	Return Value;
	
EndFunction

&AtServerNoContext
Function ParametersFileNameKey()
	
	Return "ParametersFileName";
	
EndFunction

&AtServerNoContext
Function ObjectKey()
	
	Return "YAxUnit";
	
EndFunction

#EndRegion

#EndRegion
