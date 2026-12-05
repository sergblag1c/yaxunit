//////////////////////////////////////////////////////////////////////////////////////////
// Event handlers

&AtServer
Procedure OnCreateAtServer(Cancel, StandardProcessing)
	EventLogFilter = New Structure;
	FilterParametersStructure = GetEventLogFilterValues("Event");
	EventFilterValues = FilterParametersStructure.Event;
	EventList = New ValueList;
	For Each EventFilterValue In EventFilterValues Do
		If Find(EventFilterValue.Value, "Transaction.") = 1 Then
			Continue;
		EndIf;
		If Find(EventFilterValue.Value, "Transaction.") = 1 Then
			Continue;
		EndIf;
		EventList.Add(EventFilterValue.Key, StrReplace(EventFilterValue.Value, ". ", "."));
	EndDo;
	If EventList.Count() <> 0 Then
		EventLogFilter.Insert("Event", EventList);
	EndIf;

	If Parameters.User <> Undefined Then
		UserName = Parameters.User;
		UserFilter = New ValueList;
		UserFilterItem = UserFilter.Add(UserName);
		If IsBlankString(UserName) Then
			UserFilterItem.Presentation = NStr("en = '<Default user>'", "en");
		Else
			UserFilterItem.Presentation = UserName;
		EndIf;

		EventLogFilter.Insert("User", UserFilter);
	EndIf;

	EventCountToShow = 200;

	ReadEventLog(EventLogFilter);
EndProcedure

&AtClient
Procedure ViewCurrentEventInSeparateWindow()
	RowData = Items.Journal.CurrentData;
	If RowData = Undefined Then
		Return;
	EndIf;
	EventForm = GetForm("DataProcessor.EventLog.Form.EventForm");
	EventForm.DateTime    = RowData.Date;
	EventForm.User = RowData.UserName;
	EventForm.Application   = RowData.ApplicationPresentation;
	EventForm.Computer    = RowData.Computer;
	EventForm.Event      = RowData.EventPresentation;
	EventForm.Comment  = RowData.Comment;
	EventForm.Metadata   = RowData.MetadataPresentation;
	EventForm.Data       = RowData.Data;
	EventForm.DataPresentation        = RowData.DataPresentation;
	EventForm.TransactionID    = RowData.Transaction;
	EventForm.TransactionCompletionStatus = RowData.TransactionStatus;
	EventForm.Session         = RowData.Session;
	EventForm.WorkingServer = RowData.WorkingServer;
	EventForm.MainIPPort        = RowData.MainIPPort;
	EventForm.AdditionalIPPort = RowData.AdditionalIPPort;
	EventForm.Open();
EndProcedure

&AtClient
Procedure OpenDataForView()
	CurrentRow = Items.Journal.CurrentData;
	If CurrentRow = Undefined OR CurrentRow.Data = Undefined Then
		Return;
	EndIf;

	ShowValue( ,CurrentRow.Data);
EndProcedure

&AtClient
Procedure SetDateIntervalForView()
	Dialog = New StandardPeriodEditDialog;
	BeginDate    = Undefined;
	EndDate = Undefined;
	EventLogFilter.Property("StartDate", BeginDate);
	EventLogFilter.Property("EndDate", EndDate);
	BeginDate    = ?(TypeOf(BeginDate)    = Type("Date"), BeginDate, '00010101000000');
	EndDate = ?(TypeOf(EndDate) = Type("Date"), EndDate, '00010101000000');
	If DateInterval.StartDate <> BeginDate Then
		DateInterval.StartDate = BeginDate;
	EndIf;
	If DateInterval.EndDate <> EndDate Then
		DateInterval.EndDate = EndDate;
	EndIf;
	Dialog.Period = DateInterval;
	Dialog.Show(
		New NotifyDescription(
			"SetDateIntervalForViewCommandCompletion", ThisObject));
EndProcedure

&AtClient
Procedure SetDateIntervalForViewCommandCompletion(Result, Parameters) Export
	NewDateInterval = Result;
	If NOT NewDateInterval = Undefined Then
		If NewDateInterval.StartDate = '00010101000000' Then
			EventLogFilter.Delete("StartDate");
		Else
			EventLogFilter.Insert("StartDate", NewDateInterval.StartDate);
		EndIf;
		If NewDateInterval.EndDate = '00010101000000' Then
			EventLogFilter.Delete("EndDate");
		Else
			EventLogFilter.Insert("EndDate", NewDateInterval.EndDate);
		EndIf;
		RefreshCurrentList();
	EndIf;
EndProcedure

&AtClient
Procedure SetFilterCommand()

	FormParameters = New Structure("Filter", EventLogFilter);
	Notification = New NotifyDescription(
			"SetFilterCommandCompletion", ThisObject);
	OpenForm("DataProcessor.EventLog.Form.EventLogFilter",
		FormParameters,,,,, Notification);

EndProcedure

&AtClient
Procedure SetFilterCommandCompletion(Result, Parameters) Export

	If Not Result = Undefined Then
		EventLogFilter = Result;
		RefreshCurrentList();
	EndIf;

EndProcedure

&AtClient
Procedure DisableFilter()
	EventLogFilter.Clear();
	RefreshCurrentList();
EndProcedure

&AtClient
Procedure ActiveUsersList()
	OpenForm("DataProcessor.ActiveUsersList.Form");
EndProcedure

&AtClient
Procedure RefreshCurrentList() Export
	ReadEventLog(EventLogFilter);
	// Position at the end of the list
	If JournalTable.Count() Then
		Items.Journal.CurrentRow = JournalTable[JournalTable.Count() - 1].GetID();
	EndIf;
EndProcedure

&AtClient
Procedure EventsToShowCountOnChange(Element)
	RefreshCurrentList();
EndProcedure

&AtClient
Procedure JournalSelection(Element, SelectedRow, Field, StandardProcessing)
	CurrentRow = Items.Journal.CurrentData;
	If CurrentRow = Undefined Then
		Return;
	EndIf;
	If Field.Name = "Data" OR Field.Name = "DataPresentation" Then
		If CurrentRow.Data <> Undefined And (NOT CurrentRow.Data.IsEmpty()) Then
			OpenDataForView();
			Return;
		EndIf;
	EndIf;
	ViewCurrentEventInSeparateWindow();
EndProcedure

///////////////////////////////////////////////////////////////////////////////////////////////
// PROCEDURES AND FUNCTIONS

&AtServer
Procedure ReadEventLog(Val EventLogFilterOnClient)
	// Upload the filtered events into a table
	Filter = New Structure;
	For Each FilterItem In EventLogFilterOnClient Do
		Filter.Insert(FilterItem.Key, FilterItem.Value);
	EndDo;
	EventValueTable = New ValueTable;
	ConvertFilter(Filter);
	UnloadEventLog(EventValueTable, Filter, , , EventCountToShow);
	EventValueTable.Columns.Add("PictureNumber", New TypeDescription("Number"));
	For Each EventRow In EventValueTable Do
		EventRow.PictureNumber = -1;
		If EventRow.Level = EventLogLevel.Information Then
			EventRow.PictureNumber = 0;
		ElsIf EventRow.Level = EventLogLevel.Warning Then
			EventRow.PictureNumber = 1;
		ElsIf EventRow.Level = EventLogLevel.Error Then
			EventRow.PictureNumber = 2;
		EndIf;
		EventRow.User = EventRow.UserName;
		If EventRow.UserName = "" Then
			EventRow.UserName = NStr("en = '<Default user>'", "en");
		EndIf;
	EndDo;

	// Convert into a universal object
	ValueToFormAttribute(EventValueTable, "JournalTable");
	// Show the filter parameters
	FillFilterPresentation();

EndProcedure

&AtServer
Procedure ConvertFilter(Filter)
	For Each FilterItem In Filter Do
		If TypeOf(FilterItem.Value) = Type("ValueList") Then
			ConvertFilterItem(Filter, FilterItem);
		EndIf;
	EndDo;
EndProcedure

&AtServer
Procedure ConvertFilterItem(Filter, FilterItem)
	// This procedure is called when a filter item is a value list,
	// while the filter itself needs an array of values. Convert the list into an array.
	NewValue = New Array;

	For Each ListValue In FilterItem.Value Do
		If FilterItem.Key = "Level" Then
			// Message levels are represented by a string, conversion into an enum value is required
			Processor = FormAttributeToValue("Object");
			NewValue.Add(Processor.EventLogLevelByName(ListValue.Value));
		ElsIf FilterItem.Key = "TransactionStatus" Then
			// Transaction statuses are represented by a string, conversion into an enum value is required
			Processor = FormAttributeToValue("Object");
			NewValue.Add(Processor.EventLogTransactionStatusByName(ListValue.Value));
		Else
			NewValue.Add(ListValue.Value);
		EndIf;
	EndDo;

	Filter.Insert(FilterItem.Key, NewValue);
EndProcedure
	
&AtServer
Procedure FillFilterPresentation()
	FilterPresentation = "";
	// Interval
	IntervalBeginDate    = Undefined;
	IntervalEndDate = Undefined;
	If NOT EventLogFilter.Property("StartDate", IntervalBeginDate) OR
		 IntervalBeginDate = Undefined Then 
		IntervalBeginDate    = '00010101000000';
	EndIf;
	If NOT EventLogFilter.Property("EndDate", IntervalEndDate) OR
		 IntervalEndDate = Undefined Then 
		IntervalEndDate = '00010101000000';
	EndIf;
	If NOT (IntervalBeginDate = '00010101000000' AND IntervalEndDate = '00010101000000') Then
		FilterPresentation = NStr("en = 'Interval ('", "en");
		UnlimitedText = NStr("en = 'unlimited'", "en");
		FilterPresentation = FilterPresentation + Format(IntervalBeginDate,    "DLF=DT; DP='" + UnlimitedText + "'") + " - ";
		FilterPresentation = FilterPresentation + Format(IntervalEndDate, "DLF=DT; DP='" + UnlimitedText + "'") + ")";
	EndIf;

	// The remaining restrictions are listed by presentation only, without their values
	For Each FilterItem In EventLogFilter Do
		FilterName = FilterItem.Key;
		If FilterName = "StartDate" OR FilterName = "EndDate" Then
			Continue; // The interval has already been output
		EndIf;
		
		// Replace the presentation for some restrictions
		If FilterName = "ApplicationName" Then
			FilterName = NStr("en = 'Application'", "en");
		ElsIf FilterName = "TransactionStatus" Then
			FilterName = NStr("en = 'Transaction status'", "en");
		ElsIf FilterName = "DataPresentation" Then
			FilterName = NStr("en = 'Data presentation'", "en");
		ElsIf FilterName = "WorkingServer" Then
			FilterName = NStr("en = 'Work server'", "en");
		ElsIf FilterName = "MainIPPort" Then
			FilterName = NStr("en = 'Primary IP port'", "en");
		ElsIf FilterName = "AdditionalIPPort" Then
			FilterName = NStr("en = 'Secondary IP port'", "en");
		EndIf;
		
		If NOT IsBlankString(FilterPresentation) Then 
			FilterPresentation = FilterPresentation + "; ";
		EndIf;
		FilterPresentation = FilterPresentation + FilterName;
	EndDo;
EndProcedure
