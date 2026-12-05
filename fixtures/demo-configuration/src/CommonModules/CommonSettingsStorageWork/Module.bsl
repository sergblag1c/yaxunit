////////////////////////////////////////////////////////////////////////
// The module supports working with the common settings storage

// Loading the scanner driver connection parameters from the settings storage. 
// 
// Parameters: 
//  OSType - String - operating system type.  (IN)
// 
// Returns: 
//  Arbitrary - scanner connection parameters
Function LoadScannerConnectionParameters(OSType) Export

	If OSType = "Windows" Then
		
		Return CommonSettingsStorage.Load("CurrentScannerSettingsWindows");
		
	ElsIf OSType = "Linux" Then
	
		Return CommonSettingsStorage.Load("CurrentScannerSettingsLinux");
		
	EndIf;

EndFunction

// Getting the directory used to store local files
//
// Returns: 
//  String - directory path
Function GetWorkingDirectory() Export

	Return CommonSettingsStorage.Load("UserWorkingDirectory");

EndFunction

// Saving the directory used to store local files
//
// Parameters: 
//  Directory - String - directory path
Procedure SaveWorkingDirectory(Directory) Export
	
	CommonSettingsStorage.Save("UserWorkingDirectory",,Directory);	

EndProcedure

// Getting the string that will be set as the application short caption
//
// Returns: 
//  String - short caption text
Function GetShortCaptionText() Export

	ShortCaption = CommonSettingsStorage.Load("ApplicationShortCaption");
	Return ?(ShortCaption = Undefined, "", ShortCaption);

EndFunction

// Saving the string set as the application short caption
//
// Parameters: 
//  CaptionText - String - short caption text
Procedure SetShortCaptionText(CaptionText) Export

	CommonSettingsStorage.Save("ApplicationShortCaption", , CaptionText);

EndProcedure

// Getting the period variant for the meetings calendar
//
// Returns: 
//  String - period variant
Function GetMeetingCalendarPeriodVariant() Export

	PeriodVariant = CommonSettingsStorage.Load("MeetingCalendarPeriodVariant");
	Return ?(PeriodVariant = Undefined, "Day", PeriodVariant);

EndFunction

// Saving the period variant for the meetings calendar
//
// Parameters: 
//  PeriodVariant - String - period variant
Procedure SaveMeetingCalendarPeriodVariant(PeriodVariant) Export

	CommonSettingsStorage.Save("MeetingCalendarPeriodVariant", , PeriodVariant);

EndProcedure

// Getting the flag that controls displaying other users' meetings
//
// Returns: 
//  Boolean - True if other users' meetings are displayed
Function GetOtherUsersMeetingsVisible() Export

	Visible = CommonSettingsStorage.Load("OtherUsersMeetingsVisible");
	Return ?(Visible = Undefined, False, Visible);

EndFunction

// Saving the flag that controls displaying other users' meetings
//
// Parameters: 
//  VisibleFlag - Boolean - True if other users' meetings are displayed
Procedure SetOtherUsersMeetingsVisible(VisibleFlag) Export

	CommonSettingsStorage.Save("OtherUsersMeetingsVisible", , VisibleFlag);

EndProcedure
