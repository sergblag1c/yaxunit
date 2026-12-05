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

Function ReportGenerationParameters() Export
	
	Params = YAxFactoryInternal.ReportGeneratorParameters();
	
	FormatDescription = YAxFactoryInternal.ReportFormatDescription("allure", "Allure 2 (json)");
	FormatDescription.WriteToDirectory = True;
	FormatDescription.StandaloneReportRecording = True;
	Params.Formats.Insert(FormatDescription.Id, FormatDescription);
	
	Return Params;
	
EndFunction

Procedure WriteReport(ExecutionResult, Folder, Format, Handler) Export
	
#If WebClient Then
	Raise "Allure report generation is not supported in the web client";
#Else
	For Each Module In ExecutionResult Do
		
		For Each Suite In Module.TestSets Do
			
			For Each TestResult In Suite.Tests Do
				
				Try
					Description = DescribeTest(TestResult, Suite, Module);
					SaveTestReport(Description, Folder);
				Except
					YAxLogging.Error("Failed to save the Allure report. " + DetailErrorDescription(ErrorInfo()));
				EndTry;
				
			EndDo;
			
		EndDo;
		
	EndDo;
	
	WriteEnvironmentInfo(Folder);
#EndIf
	
	YAxAsyncProcessingInternalClient.CallHandler(Handler);
EndProcedure

#EndRegion

#Region Private

Function IsSmokeTest(Module)
	
	// Smoke tests are identified by the module name
	// Smoke test modules start with "Smoke"
	ModuleName = Module.Metadata.Name;
	Return StrStartsWith(ModuleName, "Smoke");
	
EndFunction

#If NOT WebClient Then
Procedure SaveTestReport(Description, Folder)
	
	FileName = YAxFiles.CombinePaths(Folder, Description.uuid + "-result.json");
	Writer = New JSONWriter();
	Writer.OpenFile(FileName, TextEncoding.UTF8, False);
	WriteJSON(Writer, Description);
	Writer.Close();
	
EndProcedure

Function DescribeTest(TestResult, Suite, Module) Export
	
	Statuses = YAxFactory.TestExecutionStatuses();
	FullMethodName = StrTemplate("%1.%2", Module.Metadata.Name, TestResult.Method);
	ModePresentationText = ModePresentation(TestResult);
	FullTestId = StrTemplate("%1_%2_%3", TestResult.NumberInSet, FullMethodName, TestResult.Mode);
	
	Tags = YAxReportInternalClientServer.UniqueTags(Module, Suite, TestResult);
	Properties = ReportProperties(TestResult, Suite, Module);
	
	Keys = YAxFactoryInternal.AllureProperties();
		
	Description = NewTestDescription();

	Description.name = TestResult.Name;
	If IsSmokeTest(Module) Then
		Description.fullName = TestResult.Name;
	Else
		Description.fullName = FullMethodName + ModePresentationText;
	EndIf;
	Description.status = ReportStatus(TestResult.Status, Statuses);
	Description.start = UnixTime(TestResult.StartDate);
	Description.stop = UnixTime(TestResult.StartDate) + TestResult.Duration;
	
	Description.testCaseId = ?(Properties[Keys.Id] = Undefined,
							YAxCommonInternal.MD5Hash(FullTestId),
							Properties[Keys.Id]);
	SetProperty(Description, Properties, Keys.Description);
	SetProperty(Description, Properties, Keys.DescriptionHtml);
	
	AddLabel(Description, "language", "bsl");
	AddLabel(Description, "framework", "YAxUnit");
	
	AddPropertyLabel(Description, Properties, Keys.Owner);
	AddPropertyLabel(Description, Properties, Keys.Severity);
	AddOtherPropertyLabels(Description, Properties, Keys);
	
	Hierarchy = TestHierarchy(TestResult, Suite, Module, Properties);
	For Each Item In Hierarchy Do
		If ValueIsFilled(Item.Value) Then
			AddLabel(Description, Item.Key, Item.Value);
		EndIf;
	EndDo;
	
	AddLabel(Description, "tag", TestResult.Mode);
	
	For Each Tag In Tags Do
		AddLabel(Description, "tag", Tag);
	EndDo;
	
	If ValueIsFilled(TestResult.Parameters) Then
		For Each Param In TestResult.Parameters Do
			Description.parameters.Add(New Structure("name, value", "P" + Description.parameters.Count(), String(Param)));
			FullTestId = FullTestId + String(Param);
		EndDo;
	EndIf;
	
	Description.historyId = YAxCommonInternal.MD5Hash(FullTestId);
	
	For Each ErrorDescription In TestResult.Errors Do
		
		Description.statusDetails.message = YAxStrings.AppendString(Description.statusDetails.message, ErrorDescription.Message, Chars.LF);
		Description.statusDetails.trace = YAxStrings.AppendString(Description.statusDetails.trace, ErrorDescription.Stack, Chars.LF);
		
	EndDo;
	
	If TestResult.Errors.Count() = 0 And TestResult.Status <> Statuses.Success Then
		
		If TestResult.Status = Statuses.Pending Then
			Description.statusDetails.message = "The test was not called";
		Else
			Description.statusDetails.message = "The test is not successful, but there are no error messages";
		EndIf;
		
	EndIf;
	
	Return Description;
	
EndFunction

Function NewTestDescription()
	
	Description = New Structure;
	Description.Insert("uuid", YAxTestData.UniqueString());
	Description.Insert("historyId", "");
	Description.Insert("testCaseId", "");
	Description.Insert("fullName", "");
	Description.Insert("name", "");
	Description.Insert("parameters", New Array());
	Description.Insert("links", New Array());
	Description.Insert("labels", New Array());
	Description.Insert("status", "");
	Description.Insert("statusDetails", NewStatusDescription());
	Description.Insert("start", 0);
	Description.Insert("stop", 0);
	Description.Insert("steps", New Array());
	
	Return Description;
	
EndFunction

Function NewStatusDescription()
	
	Description = New Structure();
	Description.Insert("message");
	Description.Insert("trace");
	
	Return Description;
	
EndFunction

Function ReportStatus(Status, Statuses)
	
	If Status = Statuses.Success Then
		ReportStatusValue = "passed";
	ElsIf Status = Statuses.Error Then
		ReportStatusValue = "failed";
	ElsIf Status = Statuses.Skipped Then
		ReportStatusValue = "skipped";
	Else
		ReportStatusValue = "broken";
	EndIf;
	
	Return ReportStatusValue;
	
EndFunction

Procedure AddLabel(TestDescription, LabelName, LabelValue)
	
	TestDescription.labels.Add(New Structure("name, value", LabelName, LabelValue));
	
EndProcedure

Procedure AddPropertyLabel(TestDescription, Properties, LabelName)
	
	If Properties[LabelName] <> Undefined Then
		AddLabel(TestDescription, LabelName, Properties[LabelName]);
	EndIf;
	
EndProcedure

Procedure AddOtherPropertyLabels(TestDescription, Properties, Keys)
	
	KnownKeys = YAxCollections.ToMap(Keys, "Value", "Value");
	
	For Each Item In Properties Do
		If KnownKeys[Item.Key] = Undefined Then
			AddLabel(TestDescription, Item.Key, Item.Value);
		EndIf;
	EndDo;
	
EndProcedure

Procedure SetProperty(TestDescription, Properties, PropertyKey)
	
	If Properties[PropertyKey] <> Undefined Then
		TestDescription.Insert(PropertyKey, Properties[PropertyKey]);
	EndIf;
	
EndProcedure

Function TestHierarchy(TestResult, Suite, Module, Properties) Export
	
	ModuleDescription = ModuleNameBySchema(Module.Metadata.Name);
	SuiteName = Module.Metadata.Name;
	
	Keys = YAxFactoryInternal.AllureProperties();
	
	Hierarchy = New Structure;
	Hierarchy.Insert(Keys.Epic, ModuleDescription.epic);
	Hierarchy.Insert(Keys.Feature, ModuleDescription.feature);
	Hierarchy.Insert(Keys.Story, ModuleDescription.story);
	Hierarchy.Insert(Keys.ParentSet, "Unit tests");
	Hierarchy.Insert(Keys.Set, SuiteName);
	Hierarchy.Insert(Keys.SubordinateSet, Undefined);
	Hierarchy.Insert(Keys.Package, Undefined);
	
	// Take the keys out of the Hierarchy structure
	HierarchyKeys = YAxCollections.UnloadValues(Hierarchy, "Key");
	For Each HierarchyKey In HierarchyKeys Do
		If Properties[HierarchyKey] <> Undefined Then
			Hierarchy.Insert(HierarchyKey, Properties[HierarchyKey]);
		EndIf;
	EndDo;
	
	If Hierarchy[Keys.SubordinateSet] = Undefined
			And (Module.TestSets.Count() > 1 Or Module.Metadata.Name <> Suite.Presentation) Then
		Hierarchy[Keys.SubordinateSet] = Suite.Presentation + ModePresentation(TestResult);
	EndIf;
	
	Return Hierarchy;
	
EndFunction

Function ModuleNameBySchema(ModuleName)
	
	Parts = StrSplit(ModuleName, "_");
	Description = New Structure("epic, feature, story");
	If Parts.Count() < 2 Then
		Description.epic = ModuleName;
		Return Description;
	EndIf;

	Suffix = Parts[Parts.Count() - 1];
	// ModuleTypeBySuffix returns the source string when the suffix is not recognized,
	// so a result different from the source value means a known module type suffix
	ModuleType = ModuleTypeBySuffix(Suffix);
	HasSuffix = (ModuleType <> Suffix);

	Prefix = Parts[0];
	Parts.Delete(0);
	If HasSuffix Then
		Parts.Delete(Parts.Count() - 1);
	EndIf;

	// After cutting off the prefix and the suffix the object name must remain
	If Parts.Count() = 0 Then
		Description.epic = ModuleName;
		Return Description;
	EndIf;

	Description.epic = ObjectTypeByPrefix(Prefix);
	Description.feature = StrConcat(Parts, "_");

	If HasSuffix Then
		Description.story = ModuleType;
	EndIf;

	Return Description;
	
EndFunction

Function ObjectTypeByPrefix(Prefix)
	
	ObjectType = Undefined;
	
	If Prefix = "OM" Then
		ObjectType = "Common module";
	ElsIf Prefix = "AccReg" Then
		ObjectType = "Accounting register";
	ElsIf Prefix = "AccumReg" Then
		ObjectType = "Accumulation register";
	ElsIf Prefix = "CalcReg" Then
		ObjectType = "Calculation register";
	ElsIf Prefix = "InfoReg" Then
		ObjectType = "Information register";
	ElsIf Prefix = "BP" Then
		ObjectType = "Business process";
	ElsIf Prefix = "Cat" Then
		ObjectType = "Catalog";
	ElsIf Prefix = "CoA" Then
		ObjectType = "Chart of accounts";
	ElsIf Prefix = "CoCT" Then
		ObjectType = "Chart of calculation types";
	ElsIf Prefix = "CoCHT" Then
		ObjectType = "Chart of characteristic types";
	ElsIf Prefix = "Doc" Then
		ObjectType = "Document";
	ElsIf Prefix = "Enum" Then
		ObjectType = "Enum";
	ElsIf Prefix = "EP" Then
		ObjectType = "Exchange plan";
	ElsIf Prefix = "Task" Then
		ObjectType = "Task";
	ElsIf Prefix = "DP" Then
		ObjectType = "Data processor";
	ElsIf Prefix = "Rep" Then
		ObjectType = "Report";
	Else ObjectType = Prefix;
	EndIf;
	
	Return ObjectType;
EndFunction

Function ModuleTypeBySuffix(Suffix)
	
	ModuleType = Undefined;
	
	If Suffix = "OM" Then
		ModuleType = "Object module";
	ElsIf Suffix = "MM" Then
		ModuleType = "Manager module";
	ElsIf Suffix = "RSM" Then
		ModuleType = "Record set module";
	Else ModuleType = Suffix;
	EndIf;
	
	Return ModuleType;
	
EndFunction

Function UnixTime(DateInMilliseconds)
	
	If DateInMilliseconds <> 0 Then
		Return DateInMilliseconds - 62135596800000;
	Else
		Return 0;
	EndIf;
	
EndFunction

Procedure WriteEnvironmentInfo(Folder)
	
	Environment = YAxUnit.Environment();
	
	If NOT ValueIsFilled(Environment) Then
		Return;
	EndIf;
	
	FileName = YAxFiles.CombinePaths(Folder, "environment.properties");
	Writer = New TextWriter(FileName, "ISO-8859-1", , False);
	
	For Each Item In YAxUnit.Environment() Do
		WritePropertiesLine(Writer, StrTemplate("%1=%2", Item.Key, Item.Value));
	EndDo;
	Writer.Close();
	
EndProcedure

Procedure WritePropertiesLine(Writer, InputString)
	
	LatinBoundary = 127;
	
	For Index = 1 To StrLen(InputString) Do
		CharCodeValue = CharCode(InputString, Index);
		If CharCodeValue > LatinBoundary Then
			Writer.Write("\u" + ToHexadecimal(CharCodeValue));
		Else
			Writer.Write(Mid(InputString, Index, 1));
		EndIf;
	EndDo;
	
	Writer.Write(Chars.LF);
	
EndProcedure

Function ToHexadecimal(Val Number)
	
	Base = 16;
	Length = 4;
	
	SystemDigits = StrSplit("0 1 2 3 4 5 6 7 8 9 A B C D E F", " ");
	
	Result = "";
	While Number <> 0 Do
		Remainder = Number % Base;
		Result = SystemDigits[Remainder] + Result;
		Number = Int(Number / Base);
	EndDo;
	
	While StrLen(Result) < Length Do
		Result = "0" + Result;
	EndDo;
	
	Return Result;
	
EndFunction

Function ModePresentation(TestResult)
	
	Return StrTemplate(" [%1]", TestResult.Mode);
	
EndFunction

Function ReportProperties(TestResult, Suite, Module)
	
	Properties = New Map;
	
	Owners = YAxCollections.ValueToArray(Module, Suite, TestResult);
	
	// Add the properties of the plain report
	For Each Owner In Owners Do
		If Owner.Property("ReportProperties") Then
			YAxCollections.AppendStructure(Properties, Owner.ReportProperties);
		EndIf;
	EndDo;
	
	// Add the properties of the Allure report
	For Each Owner In Owners Do
		If Owner.Property("AllureProperties") Then
			YAxCollections.AppendStructure(Properties, Owner.AllureProperties);
		EndIf;
	EndDo;
	
	Return Properties;
	
EndFunction

#EndIf

#EndRegion
