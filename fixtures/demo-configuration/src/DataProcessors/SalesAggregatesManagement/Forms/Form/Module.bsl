&AtServer
Procedure UseScheduledJob(Name, Use)
	Job = ScheduledJobs.FindPredefined(Name);
	Job.Use = Use;
	Job.Write();
EndProcedure

// Refreshes the form state according to the register aggregates mode
&AtServer
Procedure RefreshForm()
	AggregatesMode = AccumulationRegisters.Sales.GetAggregatesMode();	
	
	// Control availability.
	Items.UpdateGroup.Enabled = AggregatesMode;
	Items.RebuildGroup.Enabled = AggregatesMode;
	
	// Scheduled job check boxes.
	ScheduledRebuildFlag = ScheduledJobs.FindPredefined("RebuildSalesAggregates").Use;
	ScheduledUpdateFlag = ScheduledJobs.FindPredefined("UpdateSalesAggregates").Use;
	
	// Rebuild state.
	Aggregates = AccumulationRegisters.Sales.GetAggregates();
	RebuildInfo = NStr("en = 'Rebuilt: '", "en") 
		+ Aggregates.BuildDate 
		+ NStr("en = '. Effect: '", "en")  
		+ Aggregates.Effect
		+ NStr("en = '. Size: '", "en") 
		+ Aggregates.Size 
		+ ".";
EndProcedure

&AtServer
Procedure ChangeAggregatesMode()
	// Switches the aggregates mode. Brings the register into a working state. Switches the scheduled jobs, if any.
	If AggregatesModeFlag Then
		// Enabling the aggregates mode.
		AccumulationRegisters.Sales.SetAggregatesMode(True);
		
		// Rebuilding the aggregates usage.
		AccumulationRegisters.Sales.RebuildAggregatesUse();
		
		// Updating the aggregates (non-batch).
		AccumulationRegisters.Sales.UpdateAggregates(False);
	Else             
		// Disabling the aggregates mode.
		AccumulationRegisters.Sales.SetAggregatesMode(False);
	EndIf;
EndProcedure

&AtClient
Procedure AggregatesModeOnChange(Element)
	ChangeAggregatesMode();
	RefreshForm();	
EndProcedure

&AtServer
Procedure UpdateAggregatesOnServer()
	// Non-batch aggregates update.
	AccumulationRegisters.Sales.UpdateAggregates(False);
EndProcedure

&AtClient
Procedure RefreshClick(Command)
	Status(NStr("en = 'Please wait!'", "en") 
		+ Chars.LF 
		+ NStr("en = 'Aggregates are being updated...'", "en"));	
	
	UpdateAggregatesOnServer();
	
	Status(NStr("en = 'Aggregates updated.'", "en"));		
EndProcedure

&AtClient
Procedure ScheduledUpdateOnChange(Element)
	UseScheduledJob("UpdateSalesAggregates", ScheduledUpdateFlag);
	RefreshForm();	
EndProcedure

&AtServer
Procedure RebuildAggregatesUse()
	AccumulationRegisters.Sales.RebuildAggregatesUse();
EndProcedure

&AtClient
Procedure Rebuild(Command)
	Status(NStr("en = 'Please wait!'", "en") 
		+ Chars.LF 
		+ NStr("en = 'Aggregates usage is being rebuilt...'", "en"));	
	
	RebuildAggregatesUse();
	
	RefreshForm();
	Status(NStr("en = 'Aggregates usage rebuild completed...'", "en"));	
EndProcedure

&AtClient
Procedure ScheduledRebuildOnChange(Element)
	UseScheduledJob("RebuildSalesAggregates", ScheduledRebuildFlag);
	RefreshForm();	
EndProcedure

&AtServer
Function DetermineOptimalAggregates()

	OptimalAggregates = AccumulationRegisters.Sales.DetermineOptimalAggregates();
	
	// State of the optimal aggregates determination.
	If IsOptimal(OptimalAggregates.Aggregates) Then
		 OptimalityText = NStr("en = 'Optimal: '", "en");	// The configuration aggregates list can be optimal.
	Else
		 OptimalityText = NStr("en = 'Non-optimal: '", "en");	// The configuration aggregates list cannot be optimal.
	EndIf;
	
	OptimalityText = OptimalityText + OptimalAggregates.BuildDate 
		+ NStr("en = '. Effect: '", "en") 
		+ OptimalAggregates.Effect 
		+ NStr("en = '. Size: '", "en") 
		+ OptimalAggregates.Size 
		+ ".";
					
	TempFileName = GetTempFileName("XML");
	
	XMLWriterObject = New XMLWriter();
	XMLWriterObject.OpenFile(TempFileName);
	XMLWriterObject.WriteXMLDeclaration();
	XDTOSerializer.WriteXML(XMLWriterObject, OptimalAggregates);
	XMLWriterObject.Close();
	
	Return PutToTempStorage(New BinaryData(TempFileName), UUID);

EndFunction

&AtClient
Procedure DetermineOptimal(Command)
	Status(NStr("en = 'Please wait!'", "en") 
		+ Chars.LF 
		+ NStr("en = 'Determining the optimal aggregates...'", "en"));	
	
	TempStorageAddress = DetermineOptimalAggregates();
	
	GetFile(TempStorageAddress, "OptimalAggregates.xml");
     	
	Status(NStr("en = 'Determining the optimal aggregates completed.'", "en"));	
EndProcedure

&AtServer
Procedure OnCreateAtServer(Cancel, StandardProcessing)
	RefreshForm();
EndProcedure

// Determines whether the configuration aggregates list can be optimal.
&AtServer
Function IsOptimal(OptimalAggregates)
	ConfigAggregates = Metadata.AccumulationRegisters.Sales.Aggregates;
	
	// Indices of the configuration aggregates that match the optimal aggregates.
	FoundAggregates = New Map();
	
	// Every optimal aggregate must have a matching configuration aggregate.
	For Each OptimalAggregate In OptimalAggregates Do
		IsFound = False;
		
		// Search for an aggregate with exactly the same periodicity and dimensions. 
		// The aggregate must not be in FoundAggregates.
		For ConfigIndex = 0 To ConfigAggregates.Count() - 1 Do
			If OptimalAggregate.Periodicity = ConfigAggregates[ConfigIndex].Periodicity And
				 FoundAggregates[ConfigIndex] = Undefined And
				 AggregateDimensionsMatch(OptimalAggregate, ConfigAggregates[ConfigIndex]) Then
				 
				 // Mark the aggregate as reserved.
				 FoundAggregates.Insert(ConfigIndex, True);
				 IsFound = True;
				 Break;
			EndIf
		EndDo;
		
		If IsFound Then
			Continue;
		EndIf;
		
		// If not found, search for an aggregate with the Auto periodicity and exactly the same dimensions. 
		// The aggregate must not be in FoundAggregates.
		For ConfigIndex = 0 To ConfigAggregates.Count() - 1 Do
			If ConfigAggregates[ConfigIndex].Periodicity = AccumulationRegisterAggregatePeriodicity.Auto And
				 FoundAggregates[ConfigIndex] = Undefined And
				 AggregateDimensionsMatch(OptimalAggregate, ConfigAggregates[ConfigIndex]) Then
				 
				 // Mark the aggregate as reserved.
				 FoundAggregates.Insert(ConfigIndex, True);
				 IsFound = True;
				 Break;
			EndIf
		EndDo;
		
		If NOT IsFound Then
			Return False;
		EndIf;
			
	EndDo;
	
	Return True;
EndFunction

// Checks whether the dimensions of the optimal aggregate and the configuration aggregate match.
&AtServer
Function AggregateDimensionsMatch(OptimalAggregate, ConfigAggregate)

	// The number of dimensions must be the same.
	If OptimalAggregate.Dimensions.Count() <> ConfigAggregate.Dimensions.Count() Then
		Return False;
	EndIf;
	
	// Every dimension of the optimal aggregate must exist in the configuration aggregate.
	For Each DimensionName In OptimalAggregate.Dimensions Do
		IsFound = False;
		
		// Search for the dimension in the configuration aggregate.
		For Each ConfigDimension In ConfigAggregate.Dimensions Do
			If DimensionName = ConfigDimension.Name Then
				IsFound = True;
				Break;
			EndIf;
		EndDo;
		
		If NOT IsFound Then
			Return False;
		EndIf;
	EndDo;

	Return True;
EndFunction

