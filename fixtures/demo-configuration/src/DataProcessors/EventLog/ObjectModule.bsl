// Returns the value of the event log transaction status enumeration by its name
//
// Parameters:
//  Name - String - the enumeration value name
//
// Returns:
//  Arbitrary - the enumeration value, or Undefined if the name is wrong
Function EventLogTransactionStatusByName(Name) Export
	EnumValue = Undefined;
	If Name = "Committed" Then
		EnumValue = EventLogEntryTransactionStatus.Committed;
	ElsIf Name = "Unfinished" Then
		EnumValue = EventLogEntryTransactionStatus.Unfinished;
	ElsIf Name = "NotApplicable" Then
		EnumValue = EventLogEntryTransactionStatus.NotApplicable;
	ElsIf Name = "RolledBack" Then
		EnumValue = EventLogEntryTransactionStatus.RolledBack;
	EndIf;
	Return EnumValue;
EndFunction

// Returns the value of the event log level enumeration by its name
//
// Parameters:
//  Name - String - the enumeration value name
//
// Returns:
//  Arbitrary - the enumeration value, or Undefined if the name is wrong
Function EventLogLevelByName(Name) Export
	EnumValue = Undefined;
	If Name = "Information" Then
		EnumValue = EventLogLevel.Information;
	ElsIf Name = "Error" Then
		EnumValue = EventLogLevel.Error;
	ElsIf Name = "Warning" Then
		EnumValue = EventLogLevel.Warning;
	ElsIf Name = "Note" Then
		EnumValue = EventLogLevel.Note;
	EndIf;
	Return EnumValue;
EndFunction