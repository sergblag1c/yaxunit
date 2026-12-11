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

#Region RecordingErrorsToResult

// Registers a test execution event handling error
//
// Parameters:
//  EventName - String
//  EventDescription - see YAxFactoryInternal.TestExecutionEventDescription
//  Error - ErrorInfo
//        - String
Procedure RegisterExecutionEventError(EventName, EventDescription, Error) Export
	
	ErrorTypeValue = YAxFactoryInternal.ErrorTypes().EventHandlingError;
	Explanation = YAxMessagesInternal.EventErrorMessage(EventName, Error);
	ErrorDataRecord = Undefined;
	// Handling of a test skip for test events.
	If EventDescription.Test <> Undefined Then
		ErrorTypeValue = ErrorType(Error, EventDescription.Test.FullMethodName);
		If ErrorTypeValue = YAxFactoryInternal.ErrorTypes().Skipped Then
			ErrorDataRecord = SkipErrorData(Error);
		EndIf;
	EndIf;

	If ErrorDataRecord = Undefined Then
		ErrorDataRecord = ErrorData(Error, Explanation, ErrorTypeValue);
	EndIf;

	If EventDescription.Test <> Undefined Then
		TargetObject = EventDescription.Test;
	ElsIf EventDescription.Set <> Undefined Then
		TargetObject = EventDescription.Set;
	Else
		TargetObject = EventDescription.Module;
	EndIf;
	
	TargetObject.Errors.Add(ErrorDataRecord);
	
EndProcedure

// Registers a test loading error
//
// Parameters:
//  TargetObject - Structure - Description of the module, test set or test being registered
//  Description - String - Error description and the place where it occurred
//  Error - ErrorInfo
Procedure RegisterTestReadingError(TargetObject, Description, Error) Export
	
	ErrorDataRecord = ErrorData(Error, Description, YAxFactoryInternal.ErrorTypes().TestLoadingError);
	TargetObject.Errors.Add(ErrorDataRecord);
	
EndProcedure

// Registers a test execution error
// Parameters:
//  Test - see YAxFactory.ExecutableTestDescription
//  Error - ErrorInfo
Procedure RegisterTestExecutionError(Test, Error) Export
	
	ErrorTypeValue = ErrorType(Error, Test.FullMethodName);
	
	If ErrorTypeValue = YAxFactoryInternal.ErrorTypes().AssertionError Then
		ErrorDataRecord = AssertionErrorData(Error);
	ElsIf ErrorTypeValue = YAxFactoryInternal.ErrorTypes().Skipped Then
		ErrorDataRecord = SkipErrorData(Error);
	Else
		ErrorDataRecord = ErrorData(Error, YAxMessagesInternal.BriefErrorMessage(Error), ErrorTypeValue);
	EndIf;
	
	Test.Errors.Add(ErrorDataRecord);
	
EndProcedure

// Registers a test execution error
// Parameters:
//  TargetObject - see YAxFactory.ExecutableTestDescription
//  MessageText - String
Procedure RegisterSimpleExecutionError(TargetObject, MessageText) Export
	
	ErrorDataRecord = ErrorData(Undefined, MessageText, YAxFactoryInternal.ErrorTypes().ExecutionError);
	TargetObject.Errors.Add(ErrorDataRecord);
	YAxLogging.Error(MessageText);
	
EndProcedure

// Registers a test execution mode error
// Parameters:
//  TargetObject - see YAxFactory.ExecutableTestDescription
//  Error - String
Procedure RegisterExecutionModeError(TargetObject, Error) Export
	
	ErrorDataRecord = ErrorData(Undefined, Error, YAxFactoryInternal.ErrorTypes().InvalidExecutionContext);
	TargetObject.Errors.Add(ErrorDataRecord);
	
EndProcedure

#EndRegion

// Raises a test execution error based on a caught error
//
// Parameters:
//  ErrorInfo - ErrorInfo
//  CheckDescription - see YAxFactoryInternal.CheckDescription
Procedure RaiseExecutionError(ErrorInfo, CheckDescription = Undefined) Export
	
	ErrorStructure = ErrorContext();
	ErrorStructure.AssertionError = False;
	
	RaiseExecutionErrorInternal(ErrorInfo, CheckDescription);
	
EndProcedure

// Raises a value comparison error
// At the same time it stores the state in the context for further processing
//
// Parameters:
//  CheckDescription - see YAxFactoryInternal.CheckDescription
//  MessageText - String
//  ActualValue - Arbitrary
//  ExpectedValue - Arbitrary
//  CheckObject - String - Human-readable description of the value being checked
Procedure RaiseComparisonError(CheckDescription,
							   MessageText,
							   ActualValue,
							   ExpectedValue,
							   CheckObject = "actual value") Export
	
	SetComparisonErrorData(ActualValue, ExpectedValue);
	ErrorText = YAxMessagesInternal.FormattedAssertionErrorText(CheckDescription, MessageText, CheckObject);
	RaiseCheckError(ErrorText, CheckDescription);
	
EndProcedure

// Raises an assertion check error
// At the same time it stores the state in the context for further processing
//
// Parameters:
//  CheckDescription - see YAxFactoryInternal.CheckDescription
//  MessageText - String
//  ActualValue - Arbitrary
//  CheckObject - String - Human-readable description of the value being checked
Procedure RaiseAssertionError(CheckDescription, MessageText, ActualValue, CheckObject = "actual value") Export
	
	SetAssertionErrorData(ActualValue);
	ErrorText = YAxMessagesInternal.FormattedAssertionErrorText(CheckDescription, MessageText, CheckObject);
	RaiseCheckError(ErrorText, CheckDescription);
	
EndProcedure

Procedure Skip(MessageText) Export
	
	ErrorStructure = ErrorContext();
	ErrorStructure.AssertionError = False;
	
	ErrorMessage = ErrorMessageText(MessageText, SkipErrorPrefix());
	Raise ErrorMessage;
	
EndProcedure

Function ErrorPresentation(Description, Error) Export
	
	If TypeOf(Error) = Type("ErrorInfo") Then
		Presentation = Chars.LF + DetailErrorDescription(Error);
	Else
		Presentation = Error;
	EndIf;
	
	Return YAxStrings.AppendString(Description, Presentation, ": ");
	
EndFunction

// Raises a test execution error
// Service method, the context must be configured beforehand (see YAxContextInternal.SetAssertionsContext)
// Parameters:
//  ErrorText - String
//  CheckDescription - see YAxFactoryInternal.CheckDescription
Procedure RaiseCheckError(Val ErrorText, CheckDescription = Undefined) Export
	
	ErrorMessage = ErrorMessageText(ErrorText, AssertionErrorPrefix(), CheckDescription);
	Raise ErrorMessage;
	
EndProcedure

Procedure RegisterEngineInitializationError(Error, Description) Export
	
	YAxLogging.Error(Description, Error);
	ReportErrorToUser(Error, Description);
	
EndProcedure

// Returns the error type
//
// Parameters:
//  Error - ErrorInfo
//  CalledMethodName - String - Name of the method being called
//
// Returns:
//  String - see YAxFactoryInternal.ErrorTypes
Function ErrorType(Error, CalledMethodName) Export
	
	ErrorTypes = YAxFactoryInternal.ErrorTypes();
	
	Description = Error.Description;
	
	MethodName = Mid(CalledMethodName, StrFind(CalledMethodName, ".") + 1);
	
	Texts = MethodCallErrorTexts(MethodName);
	
	If Description = Texts.MethodNotFound
		And StrStartsWith(Error.SourceLine, CalledMethodName) Then
		
		DetectedErrorType = ErrorTypes.NotImplemented;
		
	ElsIf Description = Texts.TooFewParameters And StrStartsWith(Error.SourceLine, CalledMethodName) Then
		
		DetectedErrorType = ErrorTypes.TooFewParameters;
		
	ElsIf Description = Texts.TooManyParameters And StrStartsWith(Error.SourceLine, CalledMethodName) Then
		
		DetectedErrorType = ErrorTypes.TooManyParameters;
		
	ElsIf StrStartsWith(Description, AssertionErrorPrefix()) Then
		
		DetectedErrorType = ErrorTypes.AssertionError;
		
	ElsIf IsSkipError(Error) Then
		
		DetectedErrorType = ErrorTypes.Skipped;
		
	Else
		
		DetectedErrorType = ErrorTypes.ExecutionError;
		
	EndIf;
	
	Return DetectedErrorType;
	
EndFunction

Function AssertionErrorPrefix() Export
	
	Return "[Failed]";
	
EndFunction

Function ExecutionErrorPrefix() Export
	
	Return "[Broken]";
	
EndFunction

Function SkipErrorPrefix() Export
	
	Return "[Skip]";
	
EndFunction

// Determines whether the error is a test skip exception ([Skip] ...).
//
// Parameters:
//  Error - ErrorInfo, Undefined - caught exception
//
// Returns:
//  Boolean - True if the error means the test was skipped
//
// See CommonModule.YAxErrorRegistrationInternal
Function IsSkipError(Val Error) Export
	
	Return Error <> Undefined
		And StrStartsWith(Error.Description, SkipErrorPrefix());
	
EndFunction

// Returns the reason text from a test skip error ([Skip] <reason>).
// Call only when IsSkipError(Error) = True: for other errors the result is undefined.
//
// Parameters:
//  Error - ErrorInfo - caught exception
//
// Returns:
//  String - skip reason text
//
// See CommonModule.YAxErrorRegistrationInternal
Function SkipReason(Val Error) Export
	
	Return ExtractErrorText(Error, SkipErrorPrefix());
	
EndFunction

Function TestExecutionStatus(Test) Export
	
	TestExecutionStatuses = YAxFactory.TestExecutionStatuses();
	
	If Test.Errors.Count() = 0 Then
		Return TestExecutionStatuses.Success;
	EndIf;
	
	StatusOrder = New Array();
	StatusOrder.Add(TestExecutionStatuses.Success);
	StatusOrder.Add(TestExecutionStatuses.Running);
	StatusOrder.Add(TestExecutionStatuses.NotImplemented);
	StatusOrder.Add(TestExecutionStatuses.Pending);
	StatusOrder.Add(TestExecutionStatuses.Skipped);
	StatusOrder.Add(TestExecutionStatuses.Error);
	StatusOrder.Add(TestExecutionStatuses.Broken);
	
	Status = Test.Status;
	
	For Each ErrorRecord In Test.Errors Do
		
		ErrorStatusValue = ErrorStatus(ErrorRecord.ErrorType);
		
		If StatusOrder.Find(ErrorStatusValue) > StatusOrder.Find(Status) Then
			Status = ErrorStatusValue;
		EndIf;
		
		If Status = TestExecutionStatuses.Broken Then
			Break;
		EndIf;
		
	EndDo;
	
	Return Status;
	
EndFunction

Function ErrorStatus(ErrorTypeName) Export
	
	Status = YAxFactoryInternal.ErrorTypeParameters()[ErrorTypeName].Status;
	
	If Status = Undefined Then
		Status = YAxFactory.TestExecutionStatuses().Broken;
	EndIf;
	
	Return Status;
	
EndFunction

Procedure SetComparisonErrorData(ActualValue, ExpectedValue) Export
	
	ErrorStructure = ErrorContext();
	
	ErrorStructure.AssertionError = True;
	ErrorStructure.CheckedValue = YAxCommon.ValuePresentation(ActualValue);
	ErrorStructure.ExpectedValue = YAxCommon.ValuePresentation(ExpectedValue);
	
EndProcedure

Procedure SetAssertionErrorData(ActualValue) Export
	
	ErrorStructure = ErrorContext();
	
	ErrorStructure.AssertionError = True;
	ErrorStructure.CheckedValue = YAxCommon.ValuePresentation(ActualValue);
	ErrorStructure.ExpectedValue = Undefined;
	
EndProcedure

Function AddDescriptions(ErrorText, CheckDescription = Undefined) Export
	
	If CheckDescription <> Undefined Then
		ErrorPrefix = YAxStrings.AppendString(CheckDescription.ErrorPrefix, CheckDescription.CheckDescription, " ");
		ErrorMessage = YAxStrings.AppendString(ErrorPrefix, ErrorText, ": ");
	Else
		ErrorMessage = ErrorText;
	EndIf;
	
	ErrorMessage = Upper(Left(ErrorMessage, 1)) + Mid(ErrorMessage, 2);
	Return ErrorMessage;
	
EndFunction

Procedure AddErrorToCheckResult(CheckResult, Val Error, CheckDescription = Undefined) Export
	
	If TypeOf(Error) = Type("ErrorInfo") Then
		Error = DetailErrorDescription(Error);
	EndIf;
	
	ErrorText = AddDescriptions(Error, CheckDescription);
	CheckResult.Success = False;
	CheckResult.Messages.Add(ErrorText);
	
EndProcedure

Procedure AddComparisonErrorToCheckResult(CheckResult, MessageText, ActualValue, ExpectedValue) Export
	
	ErrorContextData = ErrorContextDescription();
	ErrorContextData.CheckedValue = ActualValue;
	ErrorContextData.ExpectedValue = ExpectedValue;
	ErrorContextData.AssertionError = True;
	ErrorContextData.Message = MessageText;
	
	CheckResult.Success = False;
	CheckResult.Messages.Add(ErrorContextData);
	
EndProcedure

Procedure AddErrorExplanation(Explanation) Export
	
	Details = ErrorDetailsContext();
	IsNew = Details = Undefined;
	
	If IsNew Then
		Details = New Array();
	EndIf;
	
	Details.Add(Explanation);
	
	If IsNew Then
		YAxContextInternal.SetContextValue(ErrorDetailsContextName(), Details);
	EndIf;
	
EndProcedure

#EndRegion

#Region Private

#Region Context

// Error context.
// 
// Returns:
//  see ErrorContextDescription
Function ErrorContext() Export
	
	Context = YAxContextInternal.ContextValue(ErrorContextName());
	
	If Context = Undefined Then
		Context = SetErrorContext();
	EndIf;
	
	//@skip-check constructor-function-return-section
	Return Context;
	
EndFunction

Function SetErrorContext() Export
	
	ErrorDataRecord = ErrorContextDescription();
	YAxContextInternal.SetContextValue(ErrorContextName(), ErrorDataRecord);
	
	Return ErrorDataRecord;
	
EndFunction

Function ErrorDetailsContext(GetFromServer = False)
	
	Return YAxContextInternal.ContextValue(ErrorDetailsContextName(), GetFromServer);
	
EndFunction

// ErrorContextDescription
//  Returns the description of the error details/transcript
// Returns:
//  Structure - Error details:
// * AssertionError - Boolean - Indicates this is an assertion check error
// * CheckedValue - Arbitrary - Actual value
// * ExpectedValue - Arbitrary - Expected value
// * Message - String
// * AdditionalData - Array of Arbitrary
// * Explanations - Array of Arbitrary
Function ErrorContextDescription()
	
	ContextDescription = New Structure("CheckedValue, ExpectedValue");
	ContextDescription.Insert("AssertionError", False);
	ContextDescription.Insert("Message", "");
	ContextDescription.Insert("AdditionalData", New Array());
	ContextDescription.Insert("Explanations", New Array());
	
	//@skip-check constructor-function-return-section
	Return ContextDescription;
	
EndFunction

Function ErrorContextName()
	
	Return "ErrorData";
	
EndFunction

Function ErrorDetailsContextName()
	
	Return "ErrorDetails";
	
EndFunction

// Clears the accumulated error details.
// The details buffer is scoped to a single check: explanations added by one check must not
// be appended to the message of another one. Called when a new test or a new series of
// assertions starts.
Procedure ClearErrorDetails() Export
	
	YAxContextInternal.SetContextValue(ErrorDetailsContextName(), Undefined);
	
EndProcedure

#EndRegion

#Region ErrorDescriptionConstructors

Function ErrorDetails()
	
#If Server Then
	Details = ErrorDetailsContext(True);
#Else
	ServerDetails = ErrorDetailsContext(True);
	ClientDetails = ErrorDetailsContext();
	
	If ValueIsFilled(ClientDetails) And ValueIsFilled(ServerDetails) Then
		YAxCollections.AppendArray(ServerDetails, ClientDetails);
		Details = ServerDetails;
	ElsIf ValueIsFilled(ClientDetails) Then
		Details = ClientDetails;
	ElsIf ValueIsFilled(ServerDetails) Then
		Details = ServerDetails;
	Else
		Details = Undefined;
	EndIf;
#EndIf
	
	If ValueIsFilled(Details) Then
		YAxContextInternal.SetContextValue(ErrorDetailsContextName(), Undefined);
		
		Return StrConcat(Details, Chars.LF);
	Else
		Return Undefined;
	EndIf;
	
EndFunction

Function ErrorData(Error, Val MessageText, ErrorTypeName)
	
	DetailsText = ErrorDetails();
	
	If DetailsText <> Undefined Then
		MessageText = DetailsText + Chars.LF + MessageText;
	EndIf;
	
	ErrorDataRecord = YAxFactoryInternal.SkipOccurredErrorDescription(ErrorTypeName + ": " + MessageText);
	
	If Error <> Undefined Then
		ErrorDataRecord.Stack = ErrorStack(Error);
	EndIf;
	ErrorDataRecord.ErrorType = ErrorTypeName;
	
	AddUserMessages();
	AddTestLog(ErrorDataRecord);
	
	Return ErrorDataRecord;
	
EndFunction

Function AssertionErrorData(Error)
	
	Description = ExtractErrorText(Error, AssertionErrorPrefix());
	
	DetailsText = ErrorDetails();
	If DetailsText <> Undefined Then
		Description = Description + Chars.LF + DetailsText;
	EndIf;
	
	ErrorDataRecord = YAxFactoryInternal.ComparisonOccurredErrorDescription(Description);
	ErrorDataRecord.Stack = ErrorStack(Error);
	
	AddUserMessages();
	AddTestLog(ErrorDataRecord);
	
	ErrorStructure = ErrorContext();
	
	If ErrorStructure <> Undefined And ErrorStructure.AssertionError Then
		ErrorDataRecord.CheckedValue = ErrorStructure.CheckedValue;
		ErrorDataRecord.ExpectedValue = ErrorStructure.ExpectedValue;
	EndIf;
	
	Return ErrorDataRecord;
	
EndFunction

Function SkipErrorData(Error)
	
	Description = SkipReason(Error);
	
	ErrorDataRecord = YAxFactoryInternal.SkipOccurredErrorDescription(Description);
	
	AddUserMessages();
	AddTestLog(ErrorDataRecord);
	
	Return ErrorDataRecord;
	
EndFunction

Procedure AddTestLog(Data)
	
	LogRecords = YAxTestExecutionLogInternal.Entries();
	If LogRecords <> Undefined Then
		YAxCollections.AppendArray(Data.Log, LogRecords);
	EndIf;
	
EndProcedure

Function ErrorStack(Error)
	
	If TypeOf(Error) = Type("ErrorInfo") Then
		Return DetailErrorDescription(Error);
	Else
		Return Undefined;
	EndIf;
	
EndFunction

Function ExtractErrorText(Error, Prefix)
	
	PrefixLength = StrLen(Prefix);
	
	Description = Mid(Error.Description, PrefixLength + 1);
	Description = TrimAll(Description);
	
	If StrStartsWith(Description, "<") And StrEndsWith(Description, ">") Then
		Description = Mid(Description, 2, StrLen(Description) - 2);
	EndIf;
	
	Return Description;
	
EndFunction

#EndRegion

Function AssertionModules()
	
	// The module name is resolved at run time, keep it in sync with the common module name
	Return YAxCollections.ValueToArray("YAxAssertions");
	
EndFunction

Procedure ReportErrorToUser(Error, Description)
	
	YAxCommon.MessageToUser(ErrorPresentation(Description, Error));
	
EndProcedure

Function ErrorInfoToString(Error, ReasonNumber = 0)
	
	ErrorText = "";
	
	If Error = Undefined Then
		
		ErrorText = "Unknown error.";
		
	ElsIf TypeOf(Error) = Type("String") Then
		
		ErrorText = Error;
		
	ElsIf IsServiceModuleError(Error) Then
		
		If Error.Cause = Undefined Then
			
			ErrorText = Error.Description;
			
		Else
			
			ErrorText = ErrorInfoToString(Error.Cause, ReasonNumber);
			
		EndIf;
		
	Else
		
		If Not IsBlankString(Error.ModuleName) Then
			
			ErrorText = ErrorText + "{"
				+ Error.ModuleName + "("
				+ Error.LineNumber + ")}: ";
			
		EndIf;
		
		ErrorText = ErrorText + Error.Description + ?(IsBlankString(Error.SourceLine), "", "
						|" + Error.SourceLine);
		
		If Error.Cause <> Undefined Then
			
			ErrorText = ErrorText + "
				|
				|REASON #" + String(ReasonNumber + 1) + "
				|" + ErrorInfoToString(Error.Cause, ReasonNumber + 1);
			
		EndIf;
		
	EndIf;
	
	Return ErrorText;
	
EndFunction

Function IsServiceModuleError(Error)
	
	If Not ValueIsFilled(Error.ModuleName) Then
		Return False;
	EndIf;
	
	For Each ModuleName In AssertionModules() Do
		If StrFind(Error.ModuleName, ModuleName) > 0 Then
			Return True;
		EndIf;
	EndDo;
	
	Return False;
	
EndFunction

Procedure AddUserMessages()
	
#If Server Or ThickClientOrdinaryApplication Or ThickClientManagedApplication Then
	For Each UserMessageItem In GetUserMessages(True) Do
		YAxUnit.AddMessage(UserMessageItem.Text);
	EndDo;
#EndIf
	
EndProcedure

Procedure RaiseExecutionErrorInternal(Val ErrorInfo, CheckDescription)
	
	ErrorText = ErrorInfoToString(ErrorInfo);
	ErrorMessage = ErrorMessageText(ErrorText, ExecutionErrorPrefix(), CheckDescription);
	Raise ErrorMessage;
	
EndProcedure

Function ErrorMessageText(ErrorText, ErrorTypePrefix, CheckDescription = Undefined)
	
	ErrorMessage = AddDescriptions(ErrorText, CheckDescription);
	
	Return StrTemplate("%1 <%2>", ErrorTypePrefix, ErrorMessage);
	
EndFunction

Function MethodCallErrorTexts(MethodName)
	
	Texts = New Structure("MethodNotFound, TooManyParameters, TooFewParameters");
	
	Texts.MethodNotFound = StrTemplate("Object method not found (%1)", MethodName);
	Texts.TooManyParameters = "Too many actual parameters";
	Texts.TooFewParameters = "Not enough actual parameters";
	
	Return Texts;
	
EndFunction

#EndRegion
