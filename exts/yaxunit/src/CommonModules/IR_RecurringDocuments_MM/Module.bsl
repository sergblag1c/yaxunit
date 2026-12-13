// Tests of the manager module of InformationRegister.RecurringDocuments
//
// CalculateScheduledDate() compares dates with the current date, so the tests use dates in the far future.

#Region Public

Procedure ExecutableScenarios() Export

	YAxTests
		.Tag("Document engine")
		.AddTestSuite("Information register RecurringDocuments. Schedule")
			.AddServerTest("GetDefaultSchedule", "GetDefaultSchedule(). Daily generation of drafts without a stop date")
			.AddServerTest("PutToSchedule", "PutToSchedule(). Stores only the known parameters")
		.AddTestSuite("Information register RecurringDocuments. CalculateScheduledDate()")
			.AddServerTest("CalculateScheduledDate_Daily", "CalculateScheduledDate(). Every 3 days: completed up to, next date")
				.WithParameters('00010101', '29990110')
				.WithParameters('29990110', '29990113')
			.AddServerTest("CalculateScheduledDate_Monthly", "CalculateScheduledDate(). Monthly: day (29 means the last one), start, next date")
				.WithParameters(15, '29990201', '29990215')
				.WithParameters(29, '29990201', '29990228')
				.WithParameters(1, '29990201', '29990201')
			.AddServerTest("CalculateScheduledDate_MonthlyWeekDay", "CalculateScheduledDate(). Monthly: week of the month (5 is the last one), day of the week")
				.WithParameters(1, 1)
				.WithParameters(2, 5)
				.WithParameters(5, 3)
				.WithParameters(5, 7)
			.AddServerTest("CalculateScheduledDate_Weekly", "CalculateScheduledDate(). Weekly: the day of the week in the week of the start date")
			.AddServerTest("CalculateScheduledDate_Yearly", "CalculateScheduledDate(). Yearly: month and day")
			.AddServerTest("CalculateScheduledDate_StopDate", "CalculateScheduledDate(). Returns an empty date after the stop date")
			.AddServerTest("CalculateScheduledDate_StopAfter", "CalculateScheduledDate(). Two occurrences allowed: occurred, next date")
				.WithParameters(1, '29990110')
				.WithParameters(2, '00010101')
			.AddServerTest("CalculateScheduledDate_EventDate", "CalculateScheduledDate(). The event occurs the specified number of days in advance")
			.AddServerTest("CalculateScheduledDate_NoAction", "CalculateScheduledDate(). Returns an empty date when documents are only saved")
	;

EndProcedure

#Region Schedule

Procedure GetDefaultSchedule() Export

	YAxUnit.ExpectThat(InformationRegisters.RecurringDocuments.GetDefaultSchedule())
		.Property("Action").Equal(1)
		.Property("Interval").Equal(1)
		.Property("Days").Equal(1)
		.Property("StopType").Equal(1)
		.Property("StopDate").Equal('00010101');

EndProcedure

Procedure PutToSchedule() Export

	Schedule = InformationRegisters.RecurringDocuments.GetDefaultSchedule();
	Schedule.Days = 3;
	Schedule.Insert("Unknown", 1);

	Result = InformationRegisters.RecurringDocuments.PutToSchedule(Schedule).Get();

	YAxUnit.ExpectThat(Result.Days).Equal(3);
	YAxUnit.ExpectThat(Result.Property("Unknown")).IsFalse();

EndProcedure

#EndRegion

#Region CalculateScheduledDate

Procedure CalculateScheduledDate_Daily(CompletedUpTo, ExpectedDate) Export

	Result = ScheduledDate(New Structure("Interval, Days", 1, 3), '29990110', CompletedUpTo);

	YAxUnit.ExpectThat(Result).Equal(ExpectedDate);

EndProcedure

Procedure CalculateScheduledDate_Monthly(MonthsDay, FromDate, ExpectedDate) Export

	Result = ScheduledDate(New Structure("Interval, MonthType, MonthsDay", 3, 1, MonthsDay), FromDate);

	YAxUnit.ExpectThat(Result).Equal(ExpectedDate);

EndProcedure

Procedure CalculateScheduledDate_MonthlyWeekDay(MonthsWeek, MonthsWeekDay) Export

	Schedule = New Structure("Interval, MonthType, MonthsWeek, MonthsWeekDay", 3, 2, MonthsWeek, MonthsWeekDay);

	Result = ScheduledDate(Schedule, '29990201');

	YAxUnit.ExpectThat(BegOfMonth(Result)).Equal('29990201');
	YAxUnit.ExpectThat(WeekDay(Result)).Equal(MonthsWeekDay);
	If MonthsWeek = 5 Then
		YAxUnit.ExpectThat(Month(Result + 7 * 86400)).Equal(3);
	Else
		YAxUnit.ExpectThat(Int((Day(Result) - 1) / 7) + 1).Equal(MonthsWeek);
	EndIf;

EndProcedure

Procedure CalculateScheduledDate_Weekly() Export

	Result = ScheduledDate(New Structure("Interval, Weeks, WeeksDay", 2, 1, 3), '29990201');

	YAxUnit.ExpectThat(Result).Equal(BegOfWeek('29990201') + 2 * 86400);

EndProcedure

Procedure CalculateScheduledDate_Yearly() Export

	Result = ScheduledDate(New Structure("Interval, YearsMonth, YearsMonthDay", 4, 7, 4), '29990101');

	YAxUnit.ExpectThat(Result).Equal('29990704');

EndProcedure

Procedure CalculateScheduledDate_StopDate() Export

	Schedule = New Structure("Interval, MonthType, MonthsDay, StopType, StopDate", 3, 1, 15, 1, '29990210');

	YAxUnit.ExpectThat(ScheduledDate(Schedule, '29990201')).Equal('00010101');

EndProcedure

Procedure CalculateScheduledDate_StopAfter(OccurrencesCount, ExpectedDate) Export

	Schedule = New Structure("Interval, Days, StopType, StopAfter", 1, 1, 2, 2);

	YAxUnit.ExpectThat(ScheduledDate(Schedule, '29990110', , OccurrencesCount)).Equal(ExpectedDate);

EndProcedure

Procedure CalculateScheduledDate_EventDate() Export

	EventDate = '00010101';
	Schedule  = New Structure("DaysAdvance", 5);

	InformationRegisters.RecurringDocuments.CalculateScheduledDate('29990110', Schedule, '00010101', '00010101', 0, EventDate);

	YAxUnit.ExpectThat(EventDate).Equal('29990105');

EndProcedure

Procedure CalculateScheduledDate_NoAction() Export

	YAxUnit.ExpectThat(ScheduledDate(New Structure("Action", 3), '29990110')).Equal('00010101');

EndProcedure

#EndRegion

#EndRegion

#Region Private

Function ScheduledDate(Schedule, FromDate, CompletedUpTo = '00010101', OccurrencesCount = 0)

	Return InformationRegisters.RecurringDocuments.CalculateScheduledDate(
		FromDate, Schedule, '00010101', CompletedUpTo, OccurrencesCount);

EndFunction

#EndRegion
