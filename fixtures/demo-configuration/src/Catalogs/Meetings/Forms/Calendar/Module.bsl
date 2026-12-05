//////////////////////////////////////////////////////////////////////////////// 
// EVENT HANDLERS
//

&AtServer
Procedure OnCreateAtServer(Cancel, StandardProcessing)
	
	LoadWindow = New Structure;
	LoadWindow.Insert("Start", CurrentDate());
	LoadWindow.Insert("End", CurrentDate());

	ShowOtherUsersMeetings = CommonSettingsStorageWork.GetOtherUsersMeetingsVisible();
	
	PeriodVariant = CommonSettingsStorageWork.GetMeetingCalendarPeriodVariant();
	
	Planner.TimeScale.Items[0].DayFormat = TimeScaleDayFormat.DayOfMonthDayOfWeek;
	
	DisplayDate = CurrentDate();
	SelectDisplayDates(ThisObject);
	SetPeriodPresentation(ThisObject);
	
	UpdatePlannerDataAtServer();
	
EndProcedure

&AtClient
Procedure OnOpen(Cancel)
	UpdatePlannerDataAtClient();
EndProcedure

&AtClient
Procedure DisplayDateOnChange(Item)
	
	SmoothScrolling = False;
	AttachIdleHandler("UpdatePlannerDataAtClient", 0.2, True);
	
EndProcedure

&AtClient
Procedure DateDisplayOnDateActivation(Item)
	
	SelectDisplayDates(ThisObject);
	SetPeriodPresentation(ThisObject);
	Items.DisplayDate.Refresh();
	
EndProcedure

&AtClient
Procedure PeriodVariantOnChange(Item)
	CommonSettingsStorageWork.SaveMeetingCalendarPeriodVariant(PeriodVariant);
	
	SelectDisplayDates(ThisObject);
	SetPeriodPresentation(ThisObject);
	Items.DisplayDate.Refresh();
	UpdatePlannerDataAtClient();
	
EndProcedure

&AtClient
Procedure PlannerBeforeCreate(Item, Start, End, Values, Text, StandardProcessing)
	
	StandardProcessing = False;
	
	FillValues = New Structure;
	FillValues.Insert("StartTime", Start);
	FillValues.Insert("EndTime", End);
	
	If Values.Count() = 0 Then
		FillValues.Insert("Owner", Undefined);
	Else
		FillValues.Insert("Owner", Values.Get("User"));
	EndIf;
	
	FormParameters = New Structure;
	FormParameters.Insert("FillingValues", FillValues);
	OpenForm("Catalog.Meetings.Form.ItemForm", FormParameters, ThisObject);
	
EndProcedure

&AtClient
Procedure PlannerAfterEdit(Item, NewItem, EditCancelled)
	
	ProcessedItems = New Array;
	
	For Each SelectedItem In Item.SelectedItems Do
		
		ProcessedItem = New Structure;
		ProcessedItem.Insert("Meeting",	SelectedItem.Value);
		ProcessedItem.Insert("StartTime",	SelectedItem.Start);
		ProcessedItem.Insert("EndTime",	SelectedItem.End);
		
		If Planner.Dimensions.Count() = 0 Then
			ProcessedItem.Insert("Owner",	Undefined);
		Else
			ProcessedItem.Insert("Owner", SelectedItem.DimensionValues.Get("User"));
		EndIf;
		
		ProcessedItems.Add(ProcessedItem);
		
	EndDo;
	
	EditCancelled = Not SaveChangesToBase(ProcessedItems);
	
EndProcedure

&AtClient
Procedure PlannerBeforeEditStart(Item, NewItem, StandardProcessing)
	
	StandardProcessing = False;
	
	OpenCurrentPlannerItemForm();
	
EndProcedure

&AtClient
Procedure PlannerBeforeDelete(Item, Cancel)
	
	ProcessedItems = New Array;
	
	For Each SelectedItem In Item.SelectedItems Do
		
		ProcessedItem = New Structure;
		ProcessedItem.Insert("Meeting", SelectedItem.Value);
		ProcessedItem.Insert("DeletionMark", True);
		
		ProcessedItems.Add(ProcessedItem);
		
	EndDo;
	
	Cancel = Not SaveChangesToBase(ProcessedItems);
	
EndProcedure

&AtClient
Procedure PlannerOnCurrentDisplayPeriodChange(Item, CurrentDisplayPeriods, StandardProcessing)
	
	SmoothScrolling = True;
	If PeriodVariant = "Month" Then
		
		StandardProcessing = False;
		Today = CurrentDate();
		
		If CurrentDisplayPeriods[0].Start = BegOfDay(Today) Then
			DisplayDate = Today;
		ElsIf CurrentDisplayPeriods[0].Start < Planner.CurrentDisplayPeriods[0].Start Then
			DisplayDate = AddMonth(DisplayDate, -1);
		ElsIf CurrentDisplayPeriods[0].Start > Planner.CurrentDisplayPeriods[0].Start Then
			DisplayDate = AddMonth(DisplayDate, 1);
		EndIf;
		
		DataPeriod = GetDataPeriod(PeriodVariant, DisplayDate);
		Planner.CurrentDisplayPeriods.Clear();
		Planner.CurrentDisplayPeriods.Add(DataPeriod.StartDate, DataPeriod.EndDate);
		
		Planner.BackgroundIntervals.Clear();
		Interval = Planner.BackgroundIntervals.Add(BegOfWeek(BegOfMonth(DisplayDate)), BegOfMonth(DisplayDate));
		Interval.Color = New Color(230, 230, 230);
		
		Interval = Planner.BackgroundIntervals.Add(EndOfMonth(DisplayDate), EndOfWeek(EndOfMonth(DisplayDate)));
		Interval.Color = New Color(230, 230, 230);
			
		Interval = Planner.BackgroundIntervals.Add(BegOfDay(Today), EndOfDay(Today));
	    Interval.Color = New Color(223, 255, 223);
		
		SmoothScrolling = False;
		
	Else
		
		DisplayDate = CurrentDisplayPeriods[0].Start;
		
	EndIf;
	
	SelectDisplayDates(ThisObject);
	SetPeriodPresentation(ThisObject);
	Items.DisplayDate.Refresh();
	UpdatePlannerDataAtClient(SmoothScrolling);
	
EndProcedure

&AtClient
Procedure PlannerBeforeQuickEditStart(Item, StandardProcessing)
	
	StandardProcessing = False;
	
	OpenCurrentPlannerItemForm();
	
EndProcedure

&AtClient
Procedure ShowOtherUsersMeetingsOnChange(Item)
	CommonSettingsStorageWork.SetOtherUsersMeetingsVisible(ShowOtherUsersMeetings);
	UpdatePlannerDataAtClient();
EndProcedure


//////////////////////////////////////////////////////////////////////////////// 
// PROCEDURES AND FUNCTIONS
//

// Returns the Planner display period based on the current settings
//
// Parameters:
//
//  PeriodVariant - String - day/week/month for the current date
//  DisplayDate - Date - the current display date
//
// Returns:
//  Structure - Structure - the period start date and end date.
&AtClientAtServerNoContext
Function GetDataPeriod(PeriodVariant, DisplayDate)
	
	Result = New Structure("StartDate, EndDate");
	
	If PeriodVariant = "Day" Then
		Result.StartDate	= BegOfDay(DisplayDate);
		Result.EndDate	= EndOfDay(DisplayDate);
	ElsIf PeriodVariant = "Week" Then
		Result.StartDate	= BegOfWeek(DisplayDate);
		Result.EndDate	= EndOfWeek(DisplayDate);
	ElsIf PeriodVariant = "Month" Then
		Result.StartDate	= BegOfWeek(BegOfMonth(DisplayDate));
		Result.EndDate	= EndOfWeek(EndOfMonth(DisplayDate));
	EndIf;
	
	Return Result;
	
EndFunction

// Highlights the corresponding dates in the calendar field
//
// Parameters:
//
// Form - Form - the form the calendar is placed in
&AtClientAtServerNoContext
Procedure SelectDisplayDates(Form)
	
	CalendarField = Form.Items.DisplayDate;
	
	CalendarField.SelectedDates.Clear();
	
	If Form.PeriodVariant = "Month" Then
		// For the "Month" variant the highlighted calendar dates differ from the actual period.
		// The actual period must be a multiple of 7 days (weeks).
		// But the calendar field highlights dates within the month only.
		DataPeriod = New Structure("StartDate, EndDate");
		DataPeriod.StartDate		= BegOfMonth(Form.DisplayDate);
		DataPeriod.EndDate	= EndOfMonth(Form.DisplayDate);
	Else
		DataPeriod = GetDataPeriod(Form.PeriodVariant, Form.DisplayDate);
	EndIf;
	
	CurrentDay = DataPeriod.StartDate;
	
	While CurrentDay < DataPeriod.EndDate Do
		CalendarField.SelectedDates.Add(CurrentDay);
		CurrentDay = CurrentDay + 86400;
	EndDo;
	
EndProcedure

// Saves the modified meetings in the catalog
//
// Parameters:
//
//  ProcessedItems - Array - array of modified meetings
//
// Returns:
//  Boolean - Boolean - whether the data was saved successfully.
&AtServerNoContext
Function SaveChangesToBase(Val ProcessedItems)
	
	Return Catalogs.Meetings.SaveChanges(ProcessedItems);
	
EndFunction

// Sets the appropriate textual presentation of the displayed period based on the current settings
//
// Parameters:
//
// Form - Form - the form the presentation element is placed in
&AtClientAtServerNoContext
Procedure SetPeriodPresentation(Form)
	
	If Form.PeriodVariant = "Day" Then
		
		Form.PeriodPresentation = Format(Form.DisplayDate, "DF='dddd, d MMM'");
		
	ElsIf Form.PeriodVariant = "Week" Then
		
		DataPeriod = GetDataPeriod(Form.PeriodVariant, Form.DisplayDate);
		Form.PeriodPresentation = StrTemplate(
			"%1 - %2",
			Format(DataPeriod.StartDate, "DF='d MMM'"),
			Format(DataPeriod.EndDate, "DF='d MMM yyyy'")
		);
		
	ElsIf Form.PeriodVariant = "Month" Then
		
		Form.PeriodPresentation = PeriodPresentation(BegOfMonth(Form.DisplayDate), EndOfMonth(Form.DisplayDate));
		
	EndIf;
	
EndProcedure

// Configures the Planner presentation based on the current settings
&AtClient
Procedure SetPlannerPresentation()
	
	If PeriodVariant = "Day" Then
		
		Planner.ShowCurrentDate = True;
		Planner.PeriodicVariantUnit = TimeScaleUnitType.Hour;
		Planner.PeriodicVariantRepetition = 24;
		Planner.TimeScaleTransferStartOffset = 9;
		Planner.TimeScaleTransferEndOffset = 6;
		Planner.ShowTransferredHeaders = True;
		Planner.ShowTimeScaleTransferredHeaders = False;
		Planner.ItemsTimeRepresentation = PlannerItemsTimeRepresentation.BeginAndEndTime;
		Planner.TimeScaleTransferredHeadersFormat = "DF='dddd, d MMMM yyyy'";
		Planner.TimeScale.Position = TimeScalePosition.Left;
		Planner.TimeScale.Items[0].Format = "DF=HH:mm";
		Planner.TimeScale.Items[0].Repetition = 1;
		Planner.TimeScale.Items[0].Unit = TimeScaleUnitType.Hour;
		
		If Planner.TimeScale.Items.Count() = 1 Then
			Planner.TimeScale.Items.Add();
		EndIf;
			
		Planner.TimeScale.Items[1].Repetition = 15;
		Planner.TimeScale.Items[1].Unit = TimeScaleUnitType.Minute;
		Planner.TimeScale.Items[1].ShowPeriodicLabels = False;
		
	ElsIf PeriodVariant = "Week" Then
		
		Planner.ShowCurrentDate = True;
		Planner.PeriodicVariantUnit = TimeScaleUnitType.Hour;
		Planner.PeriodicVariantRepetition = 24;
		Planner.TimeScaleTransferStartOffset = 9;
		Planner.TimeScaleTransferEndOffset = 6;
		Planner.ShowTransferredHeaders = True;
		Planner.ShowTimeScaleTransferredHeaders = False;
		Planner.ItemsTimeRepresentation = PlannerItemsTimeRepresentation.DontShow;
		Planner.TimeScaleTransferredHeadersFormat = "DF='ddd, d MMMM'";
		Planner.TimeScale.Position = TimeScalePosition.Left;
		Planner.TimeScale.Items[0].Format = "DF=HH:mm";
		Planner.TimeScale.Items[0].Repetition = 1;
		Planner.TimeScale.Items[0].Unit = TimeScaleUnitType.Hour;
		
		If Planner.TimeScale.Items.Count() = 1 Then
			Planner.TimeScale.Items.Add();
		EndIf;
		
		Planner.TimeScale.Items[1].Repetition = 15;
		Planner.TimeScale.Items[1].Unit = TimeScaleUnitType.Minute;
		Planner.TimeScale.Items[1].ShowPeriodicLabels = False;
		
	ElsIf PeriodVariant = "Month" Then
		
		Planner.ShowCurrentDate = False;
		Planner.PeriodicVariantUnit = TimeScaleUnitType.Day;
		Planner.PeriodicVariantRepetition = 7;
		Planner.TimeScaleTransferStartOffset = 0;
		Planner.TimeScaleTransferEndOffset = 0;
		Planner.ShowTransferredHeaders = False;
		Planner.ShowTimeScaleTransferredHeaders = True;
		Planner.ItemsTimeRepresentation = PlannerItemsTimeRepresentation.DontShow;
		Planner.TimeScaleTransferredHeadersFormat = "DF='ddd, d MMM yyyy'";
		Planner.TimeScale.Position = TimeScalePosition.Top;
		
		If Planner.TimeScale.Items.Count() = 2 Then
			Planner.TimeScale.Items.Delete(Planner.TimeScale.Items.Get(1));
		EndIf;
		
		Planner.TimeScale.Items[0].Format = "DF='ddd, d MMM yyyy'";
		Planner.TimeScale.Items[0].Repetition = 1;
		Planner.TimeScale.Items[0].Unit = TimeScaleUnitType.Day;
		
		
		Interval = Planner.BackgroundIntervals.Add(BegOfWeek(BegOfMonth(DisplayDate)), BegOfMonth(DisplayDate));
		Interval.Color = New Color(230, 230, 230);
		
		Interval = Planner.BackgroundIntervals.Add(EndOfMonth(DisplayDate), EndOfWeek(EndOfMonth(DisplayDate)));
		Interval.Color = New Color(230, 230, 230);

		Today = CurrentDate();
		Interval = Planner.BackgroundIntervals.Add(BegOfDay(Today), EndOfDay(Today));
		Interval.Color = New Color(223, 255, 223);
		
	EndIf;
	
	Planner.Dimensions.Clear();
	If ShowOtherUsersMeetings Then
		
		GetPlannerDimensions();
		PlannerDimension = Planner.Dimensions.Add("User");
		
		For Each Dimension In Dimensions Do
			DimensionItem = PlannerDimension.Items.Add(Dimension.Value);
			DimensionItem.Text = Dimension.Presentation;
		EndDo;

		GetCurrentUserCode();
		
		ValueMapping = New Map;
		ValueMapping.Insert("User",CurrentInfoBaseUser);

		DataPeriod = GetDataPeriod(PeriodVariant, DisplayDate);
		Interval = Planner.BackgroundIntervals.Add(LoadWindow.Start, LoadWindow.End);
		Interval.Color = New Color(223, 223, 255);
		Interval.DimensionValues = New FixedMap(ValueMapping);
	EndIf;
	
EndProcedure

// Gets the list of users from the server to set the Planner dimensions
&AtServer
Procedure GetPlannerDimensions()
	Dimensions.Clear();
	BaseUsers = Catalogs.Users.Select();
	While BaseUsers.Next() Do
		If Not BaseUsers.DeletionMark = True Then
			DimensionItem = Dimensions.Add(BaseUsers.Code);
			DimensionItem.Presentation = BaseUsers.Description;
		EndIf;
	EndDo;
EndProcedure

// Gets the dimension matching the current user from the server
&AtServer
Procedure GetCurrentUserCode()
	CurrentInfoBaseUser = "" + InfoBaseUsers.CurrentUser();
EndProcedure

// Updates the Planner parameters that can only be obtained on the server
//
// Parameters:
//
//  SmoothScrolling - Boolean - the data is updated as a result of wheel scrolling and new meetings probably do not need to be loaded
&AtServer
Procedure UpdatePlannerDataAtServer(SmoothScrolling = False)
	
	If SmoothScrolling Then
		Planner.Items.DeleteUnused();
	Else
		Planner.Items.Clear();
	EndIf;
	
	UsersToLoad = New Array();
	
	If ShowOtherUsersMeetings Then
		BaseUsers = Catalogs.Users.Select();
		While BaseUsers.Next() Do
			If Not BaseUsers.DeletionMark = True Then
				UsersToLoad.Add(BaseUsers.Code);
			EndIf;
		EndDo;
	Else
		User = InfoBaseUsers.CurrentUser();
		UsersToLoad.Add(User);
	EndIf;
	
	For Each User In UsersToLoad Do
		Owner = Catalogs.Users.FindByCode(User);
		Query = New Query;
		Query.Text = 
		"SELECT ALLOWED
		|	Meetings.Ref AS Meeting,
		|	Meetings.Description AS Description,
		|	Meetings.StartTime AS StartTime,
		|	Meetings.EndTime AS EndTime,
		|	Meetings.Notes AS Notes
		|FROM
		|	Catalog.Meetings AS Meetings
		|WHERE
		|	Meetings.DeletionMark = FALSE
		|	AND Meetings.StartTime < &EndDate
		|	AND Meetings.EndTime > &StartDate
		|	AND Meetings.Owner = &User
		|
		|ORDER BY
		|	StartTime";
		
		Query.SetParameter("StartDate", LoadWindow.Start);
		Query.SetParameter("EndDate", LoadWindow.End);
		Query.SetParameter("User", Owner);
		
		Selection = Query.Execute().Select();
		
		While Selection.Next() Do
			Value = Selection.Meeting;
			If Planner.Items.Find(Value) = Undefined Then
				PlannerItem = Planner.Items.Add(Selection.StartTime, Selection.EndTime);
				PlannerItem.Value 	= Value;
				PlannerItem.Text		= Selection.Description;
				PlannerItem.ToolTip	= Selection.Notes;
				
				If UsersToLoad.Count() > 1 Then
					ValueMapping = New Map;
					ValueMapping.Insert("User", User);
					PlannerItem.DimensionValues  = New FixedMap(ValueMapping);
				EndIf;
			EndIf;
		EndDo;
	EndDo;
	
EndProcedure

// Fully refreshes the Planner data
&AtClient
Procedure Refresh(Command)
	
	UpdatePlannerDataAtClient();
	
EndProcedure

// Opens the edit form of the selected meeting
&AtClient
Procedure OpenCurrentPlannerItemForm()
	
	ItemValue = Items.Planner.SelectedItems[0].Value;
	
	FormParameters = New Structure;
	FormParameters.Insert("Key", ItemValue);
	OpenForm("Catalog.Meetings.Form.ItemForm", FormParameters, ThisObject);
	
EndProcedure

// Refreshes the Planner data
&AtClient
Procedure UpdatePlannerDataAtClient(SmoothScrolling = False)
	
	DataPeriod = GetDataPeriod(PeriodVariant, DisplayDate);
	
	// RefreshItems
	NeedToLoadItems = False;
	
	If SmoothScrolling Then
		If LoadWindow.End <= DataPeriod.EndDate 
			OR LoadWindow.Start >= DataPeriod.StartDate Then
			NeedToLoadItems = True;
		EndIf;
	Else
		NeedToLoadItems = True;
	EndIf;
	
	If NeedToLoadItems Then
		UpdateLoadWindow();
		UpdatePlannerDataAtServer(SmoothScrolling);
	EndIf;
	
	If Not SmoothScrolling OR NeedToLoadItems Then
		// PlannerAppearance
		Planner.BackgroundIntervals.Clear();
		SetPlannerPresentation();
	EndIf;


	If Not SmoothScrolling Then
		Planner.CurrentDisplayPeriods.Clear();
		Planner.CurrentDisplayPeriods.Add(DataPeriod.StartDate, DataPeriod.EndDate);
	EndIf;
	
EndProcedure

// Handles an incoming notification
&AtClient
Procedure NotificationProcessing(EventName, Parameter, Source)
	
	If EventName = "Meeting_Write" Then
	
		UpdatePlannerDataAtClient();
		
	EndIf;
	
EndProcedure

// Refreshes the window inside which the meetings are cached
&AtClient
Procedure UpdateLoadWindow()
	// The display window is expanded by three periods forward and backward to speed up item loading (7 periods in total)

	DataPeriod = GetDataPeriod(PeriodVariant, DisplayDate);
	
	If PeriodVariant = "Month" Then
		LoadWindow.Start = AddMonth(DataPeriod.StartDate, -3);
		LoadWindow.End = AddMonth(DataPeriod.EndDate, 3);
	ElsIf PeriodVariant = "Week" Then
		LoadWindow.Start = DataPeriod.StartDate - 3 * 7 * 24 * 60 * 60;
		LoadWindow.End = DataPeriod.EndDate + 3 * 7 * 24 * 60 * 60;
	ElsIf PeriodVariant = "Day" Then
		LoadWindow.Start = DataPeriod.StartDate - 3 * 24 * 60 * 60;
		LoadWindow.End = DataPeriod.EndDate + 3 * 24 * 60 * 60;
	EndIf;

EndProcedure
