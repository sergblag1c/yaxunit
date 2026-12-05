Function SaveChanges(ProcessedItems) Export
	
	BeginTransaction();
	
	Try
	
		For Each ProcessedItem In ProcessedItems Do
			
			MeetingObject = ProcessedItem.Meeting.GetObject();
			
			If ProcessedItem.Property("DeletionMark") Then
				MeetingObject.SetDeletionMark(ProcessedItem.DeletionMark);
				Continue;
			EndIf;
			
			FillObject(MeetingObject, ProcessedItem);
			MeetingObject.Write();
			
		EndDo;
		
		CommitTransaction();
		Success = True;
		
	Except
		
		RollbackTransaction();
		Raise;
		
	EndTry;
	
	Return Success;
	
EndFunction

Procedure FillObject(TargetObject, ProcessedItem)
	
	TargetObject.StartTime	= ProcessedItem.StartTime;
	TargetObject.EndTime	= ProcessedItem.EndTime;
	
	User = ProcessedItem.Owner;
	If User = Undefined Then
		User = InfoBaseUsers.CurrentUser();
	EndIf;
	
	Owner = Catalogs.Users.FindByCode(User.Name);
	
	TargetObject.Owner = Owner;
	
EndProcedure
