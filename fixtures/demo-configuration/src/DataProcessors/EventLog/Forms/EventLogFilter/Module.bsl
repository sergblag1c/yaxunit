/////////////////////////////////////////////////////////////////////////////////////////////////////
// Helper procedures and functions
&AtServer
Procedure FillSeverityAndStatus()
	// Fill the Severity control
	Severity.Add("Error", NStr("en = 'Error'", "en"));
	Severity.Add("Warning", NStr("en = 'Warning'", "en"));
	Severity.Add("Information", NStr("en = 'Information'", "en"));
	Severity.Add("Note", NStr("en = 'Note'", "en"));
	
	// Fill the TransactionStatus control
	TransactionStatus.Add("NotApplicable", NStr("en = 'No Transaction'", "en"));
	TransactionStatus.Add("Committed", NStr("en = 'Committed'", "en"));
	TransactionStatus.Add("Unfinished", NStr("en = 'Not finished'", "en"));
	TransactionStatus.Add("RolledBack", NStr("en = 'Canceled'", "en"));
	
EndProcedure

&AtClient
Function GetEventLogFilter()
	EventLogFilter.Clear();
	// Start date, end date
	If StartDate <> '00010101000000' Then 
		EventLogFilter.Insert("StartDate", StartDate);
	EndIf;
	If EndDate <> '00010101000000' Then
		EventLogFilter.Insert("EndDate", EndDate);
	EndIf;
	// User
	If Users.Count() > 0 Then 
		EventLogFilter.Insert("User", Users);
	EndIf;
	// Event
	If Events.Count() > 0 Then 
		EventLogFilter.Insert("Event", Events);
	EndIf;
	// Computer
	If Computers.Count() > 0 Then 
		EventLogFilter.Insert("Computer", Computers);
	EndIf;
	// ApplicationName
	If Applications.Count() > 0 Then 
		EventLogFilter.Insert("ApplicationName", Applications);
	EndIf;
	// Comment
	If NOT IsBlankString(Comment) Then 
		EventLogFilter.Insert("Comment", Comment);
	EndIf;
	// Metadata
	If Metadata.Count() > 0 Then 
		EventLogFilter.Insert("Metadata", Metadata);
	EndIf;
	// Data
	If (Data <> Undefined) And (NOT Data.IsEmpty()) Then
		EventLogFilter.Insert("Data", Data);
	EndIf;
	// DataPresentation
	If NOT IsBlankString(DataPresentation) Then 
		EventLogFilter.Insert("DataPresentation", DataPresentation);
	EndIf;
	// TransactionID
	If NOT IsBlankString(Transaction) Then 
		EventLogFilter.Insert("Transaction", Transaction);
	EndIf;
	// ServerName
	If WorkingServers.Count() > 0 Then 
		EventLogFilter.Insert("WorkingServer", WorkingServers);
	EndIf;
	// Connection
	If Connections.Count() > 0 Then 
		EventLogFilter.Insert("Connection", Connections);
	EndIf;
	// Port
	If MainIPPorts.Count() > 0 Then 
		EventLogFilter.Insert("MainIPPort", MainIPPorts);
	EndIf;
	// SyncPort
	If AdditionalIPPorts.Count() > 0 Then 
		EventLogFilter.Insert("AdditionalIPPort", AdditionalIPPorts);
	EndIf;
	// Level
	LevelList = New ValueList;
	For Each ListValueItem In Severity Do
		If ListValueItem.Check Then 
			LevelList.Add(ListValueItem.Value, ListValueItem.Presentation);
		EndIf;
	EndDo;
	If LevelList.Count() > 0 And LevelList.Count() <> Severity.Count() Then
		EventLogFilter.Insert("Level", LevelList);
	EndIf;
	// TransactionStatus
	StatusList = New ValueList;
	For Each ListValueItem In TransactionStatus Do
		If ListValueItem.Check Then 
			StatusList.Add(ListValueItem.Value, ListValueItem.Presentation);
		EndIf;
	EndDo;
	If StatusList.Count() > 0 And StatusList.Count() <> TransactionStatus.Count() Then
		EventLogFilter.Insert("TransactionStatus", StatusList);
	EndIf;
	
	Return EventLogFilter;
EndFunction

/////////////////////////////////////////////////////////////////////////////////////////////////////
// Event handlers
&AtServer
Procedure OnCreateAtServer(Cancel, StandardProcessing)
	If Parameters.Filter <> Undefined Then
		EventLogFilter = Parameters.Filter;
	EndIf;
	
	FillSeverityAndStatus();
EndProcedure

&AtClient
Procedure OnOpen(Cancel)
	
	// StartDate
	PropertyValue = Undefined;
	If EventLogFilter.Property("StartDate", PropertyValue) Then
		StartDate = PropertyValue;
	EndIf;
	// EndDate
	If EventLogFilter.Property("EndDate", PropertyValue) Then
		EndDate = PropertyValue;
	EndIf;
	// User
	If EventLogFilter.Property("User", PropertyValue) Then
		Users = PropertyValue;
	EndIf;
	// Event
	If EventLogFilter.Property("Event", PropertyValue) Then
		Events = PropertyValue;
	EndIf;
	// Computer
	If EventLogFilter.Property("Computer", PropertyValue) Then
		Computers = PropertyValue;
	EndIf;
	// ApplicationName
	If EventLogFilter.Property("ApplicationName", PropertyValue) Then
		Applications = PropertyValue;
	EndIf;
	// Comment
	If EventLogFilter.Property("Comment", PropertyValue) Then
		Comment = PropertyValue;
	EndIf;
	// Metadata
	If EventLogFilter.Property("Metadata", PropertyValue) Then
		Metadata = PropertyValue;
	EndIf;
	// Data
	If EventLogFilter.Property("Data", PropertyValue) Then
		Data = PropertyValue;
	EndIf;
	// DataPresentation
	If EventLogFilter.Property("DataPresentation", PropertyValue) Then
		DataPresentation = PropertyValue;
	EndIf;
	// TransactionID
	If EventLogFilter.Property("Transaction", PropertyValue) Then
		Transaction = PropertyValue;
	EndIf;
	// ServerName
	If EventLogFilter.Property("WorkingServer", PropertyValue) Then
		WorkingServers = PropertyValue;
	EndIf;
	// Connection
	If EventLogFilter.Property("Connection", PropertyValue) Then
		Connections = PropertyValue;
	EndIf;
	// Port
	If EventLogFilter.Property("MainIPPort", PropertyValue) Then
		MainIPPorts = PropertyValue;
	EndIf;
	// SyncPort
	If EventLogFilter.Property("AdditionalIPPort", PropertyValue) Then
		AdditionalIPPorts = PropertyValue;
	EndIf;
	// Level
	If EventLogFilter.Property("Level", PropertyValue) Then
		For Each ListValueItem In Severity Do
			If PropertyValue.FindByValue(ListValueItem.Value) <> Undefined Then
				ListValueItem.Check = True;
			EndIf;
		EndDo;
	Else
		For Each ListValueItem In Severity Do
			ListValueItem.Check = True;
		EndDo;
	EndIf;
	// TransactionStatus
	If EventLogFilter.Property("TransactionStatus", PropertyValue) Then
		For Each ListValueItem In TransactionStatus Do
			If PropertyValue.FindByValue(ListValueItem.Value) <> Undefined Then
				ListValueItem.Check = True;
			EndIf;
		EndDo;
	Else
		For Each ListValueItem In TransactionStatus Do
			ListValueItem.Check = True;
		EndDo;
	EndIf;

EndProcedure

&AtClient
Procedure BeforeClose(Cancel, JobEnded, WarningText, StandardProcessing)
	GetEventLogFilter();
EndProcedure

&AtClient
Procedure SeveritySetAll()
	Severity.FillCheckMarks(True);
EndProcedure

&AtClient
Procedure SeverityClearAll()
	Severity.FillCheckMarks(False);
EndProcedure

&AtClient
Procedure TransactionStatusSetAll()
	TransactionStatus.FillCheckMarks(True);
EndProcedure

&AtClient
Procedure TransactionStatusClearAll()
	TransactionStatus.FillCheckMarks(False);
EndProcedure

&AtClient
Procedure ChoiceProcessing(Element, ChoiceData, StandardProcessing)
	StandardProcessing = False;
	If Element = Items.Users Then
		EditableList = Users;
		FilterParameters = "User";
	ElsIf Element = Items.Events Then
		EditableList = Events;
		FilterParameters = "Event";
	ElsIf Element = Items.Computers Then
		EditableList = Computers;
		FilterParameters = "Computer";
	ElsIf Element = Items.Applications Then
		EditableList = Applications;
		FilterParameters = "ApplicationName";
	ElsIf Element = Items.Metadata Then
		EditableList = Metadata;
		FilterParameters = "Metadata";
	ElsIf Element = Items.WorkingServers Then
		EditableList = WorkingServers;
		FilterParameters = "WorkingServer";
	ElsIf Element = Items.MainIPPorts Then
		EditableList = MainIPPorts;
		FilterParameters = "MainIPPort";
	ElsIf Element = Items.AdditionalIPPorts Then
		EditableList = AdditionalIPPorts;
		FilterParameters = "AdditionalIPPort";
	Else
		StandardProcessing = True;
		Return;
	EndIf;
	
	// Open the property editor
	EditorForm = GetForm("DataProcessor.EventLog.Form.PropertyCompositionEditor");
	EditorForm.SetEditorParameters(EditableList, FilterParameters);
	CompletionParameters = New Structure(
		"Element, EditorForm",
		Element, EditorForm);
	EditorForm.NotifyDescriptionOnClose =
		New NotifyDescription("ChoiceProcessingCompletion", ThisObject, CompletionParameters);
	EditorForm.Open();
	
EndProcedure

&AtClient
Procedure ChoiceProcessingCompletion(ReturnCode, CompletionParameters) Export
	Element = CompletionParameters.Element;
	If ReturnCode = DialogReturnCode.OK Then
		EditedList = New ValueList;
		CompletionParameters.EditorForm.GetEditedList(EditedList);
		EditableList = EditedList;
		If Element = Items.Users Then
			Users = EditableList;
		ElsIf Element = Items.Events Then
			Events = EditableList;
		ElsIf Element = Items.Computers Then
			Computers = EditableList;
		ElsIf Element = Items.Applications Then
			Applications = EditableList;
		ElsIf Element = Items.Metadata Then
			Metadata = EditableList;
		ElsIf Element = Items.WorkingServers Then
			WorkingServers = EditableList;
		ElsIf Element = Items.MainIPPorts Then
			MainIPPorts = EditableList;
		ElsIf Element = Items.AdditionalIPPorts Then
			AdditionalIPPorts = EditableList;
		EndIf;
	EndIf;
EndProcedure

&AtClient
Procedure OK(Command)
	Close(EventLogFilter);
EndProcedure

&AtClient
Procedure Cancel(Command)
	Close();
EndProcedure
