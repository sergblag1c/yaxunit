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

// NOTE ON DEFERRED NAMES.
// ReportGenerationParameters and ReportData form the report-generator plugin contract: YAxReportInternal
// calls them dynamically through the module value returned by YAxPluginsInternal.ReportGenerators(),
// so they are renamed together with every other generator module and with YAxReportInternal. The same goes for the format-description keys (DefaultFileName,
// FileSelectionFilter, Id), the status keys of YAxFactory.TestExecutionStatuses()
// (Error, Skipped, Pending, Success) and every structure key read from test results.

#If NOT WebClient Then

#Region Internal

Function ReportGenerationParameters() Export
	
	Params = YAxFactoryInternal.ReportGeneratorParameters();
	
	FormatDescription = YAxFactoryInternal.ReportFormatDescription("jUnit", "JUnit");
	FormatDescription.DefaultFileName = "junit.xml";
	FormatDescription.FileSelectionFilter = "jUnit(*.xml)|*.xml";
	Params.Formats.Insert(FormatDescription.Id, FormatDescription);
	
	Return Params;
	
EndFunction

// Generates a report in the jUnit format.
// 
// Parameters:
//  ExecutionResult - Arbitrary - Test execution results
//  Format - Structure - Report format description
//
// Returns:
//  BinaryData - Report data
//
Function ReportData(Val ExecutionResult, Format) Export
	
	Return BuildTestReport(ExecutionResult);
	
EndFunction

Function DescribeSuite(Module, Suite, Number) Export
	
	Statuses = YAxFactory.TestExecutionStatuses();
	Description = New Structure;
	Description.Insert("id", Number);
	Description.Insert("name", StrTemplate("%1 [%2]", Suite.Presentation, Suite.Mode));
	Description.Insert("tests", Suite.Tests.Count());
	Description.Insert("errors", 0);
	Description.Insert("skipped", 0);
	Description.Insert("failures", 0);
	Description.Insert("timestamp", YAxCommon.LocalTimeByTimestamp(Suite.StartDate));
	Description.Insert("time", YAxCommon.DurationInSeconds(Suite.Duration));
	Description.Insert("context", Suite.Mode);
	
	If Module <> Undefined Then
		Description.Insert("package", Module.Metadata.Extension);
	EndIf;
	
	Description.Insert("testcase", New Array);
	
	For Each Test In Suite.Tests Do
		
		Description.testcase.Add(DescribeTest(Test, Statuses));
		If Test.Status = Statuses.Error Then
			Description.failures = Description.failures + 1;
		ElsIf Test.Status = Statuses.Skipped Or Test.Status = Statuses.Pending Then
			Description.skipped = Description.skipped + 1;
		ElsIf Test.Status <> Statuses.Success Then
			Description.errors = Description.errors + 1;
		EndIf;
		
	EndDo;
	
	SuiteErrors = New Array;
	
	For Each ErrorDescription In Suite.Errors Do
		
		Message = ErrorMessage(ErrorDescription);
		
		Error = New Structure;
		Error.Insert("message", Message);
		
		If ValueIsFilled(ErrorDescription.ErrorType) Then
			Error.Insert("type", ErrorDescription.ErrorType);
		EndIf;
		
		If ErrorDescription.Stack <> Undefined Then
			Error.Insert("trace", ErrorDescription.Stack);
		EndIf;
		
		SuiteErrors.Add(Error);
	EndDo;
	
	If ValueIsFilled(SuiteErrors) Then
		Description.Insert("error", SuiteErrors);
	EndIf;
	
	Return Description;
	
EndFunction

#EndRegion

#Region Private

// Builds the test report (an xml file) and returns it as binary data.
//  
// Parameters:
// 	ExecutionResult - Arbitrary - Test execution results
//
// Returns:
// 	BinaryData - The generated report
//
Function BuildTestReport(ExecutionResult)
	
	Stream = New MemoryStream();
	XMLWriter = New XMLWriter();
	
	XMLWriter.OpenStream(Stream, "UTF-8", False);
	XMLWriter.WriteXMLDeclaration();
	XMLWriter.WriteStartElement("testsuites");
	
	Number = 0;
	
	For Each Module In ExecutionResult Do
		
		For Each Suite In Module.TestSets Do
			
			WriteSuite(XMLWriter, Module, Suite, Number);
			Number = Number + 1;
			
		EndDo;
		
	EndDo;
	
	Environment = YAxUnit.Environment();
	WriteProperties(XMLWriter, Environment);
	
	XMLWriter.WriteEndElement();
	XMLWriter.Close();
	
	Return Stream.CloseAndGetBinaryData();
	
EndFunction

// Writes a test result.
// 
// Parameters:
//  XMLWriter - XMLWriter - XML writer
//  TestResult - Structure - Test result
//
Procedure WriteTest(XMLWriter, TestResult)
	
	Statuses = YAxFactory.TestExecutionStatuses();
	
	XMLWriter.WriteStartElement("testcase");
	XMLWriter.WriteAttribute("name", TestResult.Name);
	XMLWriter.WriteAttribute("classname", TestResult.FullMethodName);
	XMLWriter.WriteAttribute("time", XMLString(YAxCommon.DurationInSeconds(TestResult.Duration)));
	XMLWriter.WriteAttribute("context", TestResult.Mode);
	
	For Each ErrorDescription In TestResult.Errors Do
		
		Status = YAxErrorRegistrationInternal.ErrorStatus(ErrorDescription.ErrorType);
		
		NodeName = Undefined;
		WriteValues = False;
		WriteStack = False;
		If Status = Statuses.Error Then
			NodeName = "failure";
			WriteValues = True;
			WriteStack = True;
		ElsIf Status = Statuses.Skipped Then
			NodeName = "skipped";
			WriteStack = True;
		ElsIf Status = Statuses.Pending Then
			NodeName = "skipped";
			WriteStack = True;
		ElsIf Status <> Statuses.Success Then
			NodeName = "error";
			WriteStack = True;
		EndIf;
		
		Message = ErrorMessage(ErrorDescription);
		XMLWriter.WriteStartElement(NodeName);
		XMLWriter.WriteAttribute("message", Message);
		
		If ValueIsFilled(ErrorDescription.ErrorType) Then
			XMLWriter.WriteAttribute("type", XMLString(ErrorDescription.ErrorType));
		EndIf;
		
		If WriteStack And ErrorDescription.Stack <> Undefined Then
			XMLWriter.WriteText(ErrorDescription.Stack);
		EndIf;
		
		If WriteValues Then
			If ErrorDescription.ExpectedValue <> Undefined Then
				XMLWriter.WriteStartElement("expected");
				XMLWriter.WriteText(ValueToStringJUnit(ErrorDescription.ExpectedValue));
				XMLWriter.WriteEndElement();
			EndIf;
			
			If ErrorDescription.CheckedValue <> Undefined Then
				XMLWriter.WriteStartElement("actual");
				XMLWriter.WriteText(ValueToStringJUnit(ErrorDescription.CheckedValue));
				XMLWriter.WriteEndElement();
			EndIf;
		EndIf;
		
		XMLWriter.WriteEndElement();
		
	EndDo;
	
	If TestResult.Errors.Count() = 0 And TestResult.Status <> Statuses.Success Then
		
		If TestResult.Status = Statuses.Pending Then
			
			XMLWriter.WriteStartElement("skipped");
			XMLWriter.WriteAttribute("message", "The test was not called");
			XMLWriter.WriteEndElement();
			
		Else
			
			XMLWriter.WriteStartElement("error");
			XMLWriter.WriteAttribute("message", "The test is not successful, but there are no error messages");
			XMLWriter.WriteEndElement();
			
		EndIf;
		
	EndIf;
	
	WriteProperties(XMLWriter, YAxCollections.StructureValue(TestResult, "ReportProperties"), TestResult.Tags);
	
	XMLWriter.WriteEndElement();
	
EndProcedure

Procedure WriteError(XMLWriter, ErrorDescription)
	
	Message = ErrorMessage(ErrorDescription);
	XMLWriter.WriteStartElement("error");
	If Message <> Undefined Then
		XMLWriter.WriteAttribute("message", Message);
	EndIf;
	
	If ValueIsFilled(ErrorDescription.ErrorType) Then
		XMLWriter.WriteAttribute("type", XMLString(ErrorDescription.ErrorType));
	EndIf;
	
	If ValueIsFilled(ErrorDescription.Stack) Then
		XMLWriter.WriteText(ErrorDescription.Stack);
	EndIf;
	
	XMLWriter.WriteEndElement();
	
EndProcedure

Procedure WriteSuite(XMLWriter, Module, Suite, Number)
	
	TestCount = 0;
	SkippedCount = 0;
	FailedCount = 0;
	BrokenCount = 0;
	
	Statuses = YAxFactory.TestExecutionStatuses();
	
	For Each TestResult In Suite.Tests Do
		
		TestCount = TestCount + 1;
		
		If TestResult.Status = Statuses.Error Then
			FailedCount = FailedCount + 1;
		ElsIf TestResult.Status = Statuses.Skipped Or TestResult.Status = Statuses.Pending Then
			SkippedCount = SkippedCount + 1;
		ElsIf TestResult.Status <> Statuses.Success Then
			BrokenCount = BrokenCount + 1;
		EndIf;
		
	EndDo;
	
	XMLWriter.WriteStartElement("testsuite");
	XMLWriter.WriteAttribute("id", XMLString(Number));
	XMLWriter.WriteAttribute("name", StrTemplate("%1 [%2]", Suite.Presentation, Suite.Mode));
	XMLWriter.WriteAttribute("classname", Module.Metadata.Name);
	XMLWriter.WriteAttribute("tests", XMLString(TestCount));
	XMLWriter.WriteAttribute("errors", XMLString(BrokenCount));
	XMLWriter.WriteAttribute("skipped", XMLString(SkippedCount));
	XMLWriter.WriteAttribute("failures", XMLString(FailedCount));
	XMLWriter.WriteAttribute("timestamp", XMLString(YAxCommon.LocalTimeByTimestamp(Suite.StartDate)));
	XMLWriter.WriteAttribute("time", XMLString(YAxCommon.DurationInSeconds(Suite.Duration)));
	XMLWriter.WriteAttribute("package", Module.Metadata.Extension);
	XMLWriter.WriteAttribute("context", Suite.Mode);
	
	For Each ErrorDescription In Suite.Errors Do
		WriteError(XMLWriter, ErrorDescription);
	EndDo;
		
	For Each TestResult In Suite.Tests Do
		WriteTest(XMLWriter, TestResult);
	EndDo;
	
	Tags = YAxCollections.MergeArrays(Module.Tags, Suite.Tags);
	
	SuiteProperties = New Map;
	SuiteProperties.Insert("context", Suite.Mode);
	If Module.Property("ReportProperties") Then
		YAxCollections.AppendStructure(SuiteProperties, Module.ReportProperties);
	EndIf;
	If Suite.Property("ReportProperties") Then
		YAxCollections.AppendStructure(SuiteProperties, Suite.ReportProperties);
	EndIf;
	WriteProperties(XMLWriter, SuiteProperties, Tags);
	
	XMLWriter.WriteEndElement(); // testsuite
	
EndProcedure

Function ValueToStringJUnit(Val Value)
	
	ValueType = TypeOf(Value);
	
	If ValueType = Type("String") Then
	
		Return XMLString(Value);
	
	ElsIf ValueType = Type("Array") Then
	
		Return ArrayValueToStringJUnit(Value);
	
	ElsIf ValueType = Type("Structure") Or ValueType = Type("Map") Or ValueType = Type("ValueList") Then
		
		Return SimpleCollectionValueToStringJUnit(Value);
		
	ElsIf ValueType = Type("Type") Or ValueType = Type("StandardPeriod") Then
		
		Return String(Value);
		
	Else
		
		Try
			
			Return XMLString(Value);
			
		Except
			
			Return String(Value);
			
		EndTry;
		
	EndIf;
	
EndFunction

Function ArrayValueToStringJUnit(Collection)
	
	Str = "";
	
	For Index = 0 To Collection.Count() - 1 Do
		
		Str = Str + ValueToStringJUnit(Collection[Index]);
		
		If Index < Collection.Count() - 1 Then
			
			Str = Str + Chars.LF;
			
		EndIf;
		
	EndDo;
	
	Return Str;
	
EndFunction

Function SimpleCollectionValueToStringJUnit(Collection)
	
	Str = "|";
	
	For Each Item In Collection Do
		
		Str = " " + Str + Item.Value + " |";
		
	EndDo;
	
	Return Str;
	
EndFunction

Function ErrorMessage(ErrorDescription)
	
	If TypeOf(ErrorDescription) = Type("Structure") Then
		Message = ErrorDescription.Message;
	ElsIf ValueIsFilled(ErrorDescription) Then
		Message = String(ErrorDescription);
	Else
		Message = Undefined;
	EndIf;
	
	Return Message;
	
EndFunction

Procedure WriteProperties(XMLWriter, Properties, TagList = Undefined)
	
	If NOT ValueIsFilled(Properties) And NOT ValueIsFilled(TagList) Then
		Return;
	EndIf;
	
	XMLWriter.WriteStartElement("properties");
	
	If Properties <> Undefined Then
		For Each PropertyItem In Properties Do
			XMLWriter.WriteStartElement("property");
			XMLWriter.WriteAttribute("name", PropertyItem.Key);
			XMLWriter.WriteAttribute("value", ValueToStringJUnit(PropertyItem.Value));
			XMLWriter.WriteEndElement(); // property
		EndDo;
	EndIf;
	
	WriteTags(XMLWriter, TagList);
	
	XMLWriter.WriteEndElement(); // properties
	
EndProcedure

Procedure WriteTags(XMLWriter, TagList)
	
	If NOT ValueIsFilled(TagList) Then
		Return;
	EndIf;
	
	UniqueTags = YAxStrings.UniqueStrings(TagList);
	
	For Each Tag In UniqueTags Do
		XMLWriter.WriteStartElement("property");
		XMLWriter.WriteAttribute("name", "tag");
		XMLWriter.WriteAttribute("value", ValueToStringJUnit(Tag));
		XMLWriter.WriteEndElement(); // property
	EndDo;
	
EndProcedure

Function DescribeTest(TestResult, Statuses)
	
	Description = New Structure;
	Description.Insert("name", TestResult.Name);
	Description.Insert("classname", TestResult.FullMethodName);
	Description.Insert("time", YAxCommon.DurationInSeconds(TestResult.Duration));
	Description.Insert("context", TestResult.Mode);
	
	For Each ErrorDescription In TestResult.Errors Do
		
		Status = YAxErrorRegistrationInternal.ErrorStatus(ErrorDescription.ErrorType);
		
		NodeName = Undefined;
		WriteValues = False;
		WriteStack = False;
		If Status = Statuses.Error Then
			NodeName = "failure";
			WriteValues = True;
			WriteStack = True;
		ElsIf Status = Statuses.Skipped Then
			NodeName = "skipped";
			WriteStack = True;
		ElsIf Status = Statuses.Pending Then
			NodeName = "skipped";
			WriteStack = True;
		ElsIf Status <> Statuses.Success Then
			NodeName = "error";
			WriteStack = True;
		EndIf;
		
		Message = ErrorMessage(ErrorDescription);
		
		Error = New Structure;
		Error.Insert("message", Message);
		
		If ValueIsFilled(ErrorDescription.ErrorType) Then
			Error.Insert("type", ErrorDescription.ErrorType);
		EndIf;
		
		If WriteValues Then
			If ErrorDescription.ExpectedValue <> Undefined Then
				Error.Insert("expected", ValueToStringJUnit(ErrorDescription.ExpectedValue));
			EndIf;
			
			If ErrorDescription.CheckedValue <> Undefined Then
				Error.Insert("actual", ValueToStringJUnit(ErrorDescription.CheckedValue));
			EndIf;
		EndIf;
		
		If WriteStack And ErrorDescription.Stack <> Undefined Then
			Error.Insert("trace", ErrorDescription.Stack);
		EndIf;
		
		If NOT Description.Property(NodeName) Then
			Description.Insert(NodeName, New Array);
		EndIf;
		
		Description[NodeName].Add(Error);
	EndDo;
	
	If TestResult.Errors.Count() = 0 And TestResult.Status <> Statuses.Success Then
		
		If TestResult.Status = Statuses.Pending Then
			NodeName = "skipped";
			Error = New Structure("message", "The test was not called");
		Else
			NodeName = "error";
			Error = New Structure("message", "The test is not successful, but there are no error messages");
		EndIf;
		
		If NOT Description.Property(NodeName) Then
			Description.Insert(NodeName, New Array);
		EndIf;
		
		Description[NodeName].Add(Error);
		
	EndIf;
	
	Return Description;
	
EndFunction

#EndRegion

#EndIf
