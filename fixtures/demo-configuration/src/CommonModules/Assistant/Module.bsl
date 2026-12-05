Procedure Initialize() Export
	
	If NOT CollaborationSystem.InfoBaseRegistered() Then
		
		Return;
		
	EndIf;
	
	SetPrivilegedMode(True);
	
	// Create the Assistant infobase user
	AssistantInfoBaseUser = InfoBaseUsers.FindByName("Assistant");
	If AssistantInfoBaseUser = Undefined Then
		
		AssistantInfoBaseUser = InfoBaseUsers.CreateUser();
		AssistantInfoBaseUser.Name = "Assistant";
		AssistantInfoBaseUser.FullName = "Assistant";
		AssistantInfoBaseUser.ShowInSelectionList = False;
		AssistantInfoBaseUser.Roles.Add(Metadata.Roles.Assistant);
		AssistantInfoBaseUser.Write();
		
		AssistantCollaborationUser = CollaborationSystem.CreateUser(AssistantInfoBaseUser);
		AssistantCollaborationUser.Write();
		
	EndIf;
	
	AssistantCollaborationUserID =
		CollaborationSystem.GetUserID(AssistantInfoBaseUser.UUID);
	
	// Create collaboration system users
	For Each InfoBaseUser In InfoBaseUsers.GetUsers() Do	
		
		If InfoBaseUser.Roles.Contains(Metadata.Roles.Administrator) OR
			 InfoBaseUser.Roles.Contains(Metadata.Roles.PurchasingManager) OR
			 InfoBaseUser.Roles.Contains(Metadata.Roles.SalesManager) OR
			 InfoBaseUser.Roles.Contains(Metadata.Roles.Seller)
		Then
			
			Try
				
				CollaborationUserID =
					CollaborationSystem.GetUserID(InfoBaseUser.UUID);
				CollaborationUser = 
					CollaborationSystem.GetUser(CollaborationUserID);
				
			Except		
					
				CollaborationUser = CollaborationSystem.CreateUser(InfoBaseUser);
				CollaborationUser.Write();
				
			EndTry;
		
		EndIf;
		
	EndDo;
	
	// Discussion for unprocessed orders
	Conversation = CollaborationSystem.GetConversation("UnprocessedOrders");
	If Conversation = Undefined Then
	
		// If not found, create a new one
		Conversation = CollaborationSystem.CreateConversation();
		Conversation.Title = "Unprocessed orders";
		Conversation.Key = "UnprocessedOrders";
		
		Conversation.Members.Add(AssistantCollaborationUserID);
		
		For Each InfoBaseUser In InfoBaseUsers.GetUsers() Do	
		
			If InfoBaseUser.Roles.Contains(Metadata.Roles.Administrator) OR
				 InfoBaseUser.Roles.Contains(Metadata.Roles.SalesManager)
			Then
		
				CollaborationUserID = 
					CollaborationSystem.GetUserID(InfoBaseUser.UUID);
					
				If NOT Conversation.Members.Contains(CollaborationUserID) Then
					
					Conversation.Members.Add(CollaborationUserID);
					
				EndIf;
			
			EndIf;
		
		EndDo;
		
		Conversation.Write();
		
	EndIf;
	
	// Enable scheduled jobs
	Job = ScheduledJobs.FindPredefined("AssistantUnprocessedOrders");
	Job.Use = True;
	Job.UserName = "Assistant";
	Job.Write();
	
	// Write the welcome message
	CheckPeriod = Constants.UnprocessedOrdersCheckPeriod.Get();
	If CheckPeriod = 0 Then
		
		CheckPeriod = 30;

	EndIf;
	
	Text = "Welcome to the discussions!" + Chars.LF +
	        "In this discussion the assistant will report every " +
			String(Job.Schedule.DaysRepeatPeriod) + " day(s)" +
	        " about orders that have been unclosed for more than " +
			String(CheckPeriod) + " day(s)";
	
	Message = CollaborationSystem.CreateMessage(Conversation.ID);
	Message.Author = AssistantCollaborationUserID;
	Message.Text = New FormattedString(Text);
	Message.Actions.Add("Settings", "Settings");
	Message.Actions.Add("CheckNow", "Check now");
	Message.Write();
	
EndProcedure

Procedure Deinitialize() Export
	
	// Disable scheduled jobs
	Job = ScheduledJobs.FindPredefined("AssistantUnprocessedOrders");
	Job.Use = False;
	Job.Write();

EndProcedure

Procedure NotifyUnprocessedOrders() Export
	
	If NOT CollaborationSystem.InfoBaseRegistered() Then
		Return;
	EndIf;
	
	Conversation = CollaborationSystem.GetConversation("UnprocessedOrders");
	If Conversation = Undefined Then
		
		Return;
		
	EndIf;
	
	// Select orders
	Query = New Query;
	Query.Text = "SELECT
	               |	Order.Ref AS Ref,
	               |	Order.Amount AS Amount,
	               |	Order.Customer AS Customer
	               |FROM
	               |	Document.Order AS Order
	               |WHERE
	               |	Order.DeletionMark = FALSE
	               |	AND Order.OrderStatus <> VALUE(Enum.OrderStates.Closed)
	               |	AND Order.OrderStatus <> VALUE(Enum.OrderStates.Completed)
	               |	AND Order.Date < &Date
	               |
	               |ORDER BY
	               |	Order.Date";
	
	CheckPeriod = Constants.UnprocessedOrdersCheckPeriod.Get();
	If CheckPeriod = 0 Then
		
		CheckPeriod = 30;

	EndIf;
	
	Query.SetParameter("Date", BegOfDay(CurrentDate()) - CheckPeriod * 24 * 60 * 60);
	
	Result = Query.Execute();
	If Result.IsEmpty() Then
		Return;
	EndIf;
	
	SetPrivilegedMode(True);
	AssistantInfoBaseUser = InfoBaseUsers.FindByName("Assistant");
	AssistantCollaborationUserID =
		CollaborationSystem.GetUserID(AssistantInfoBaseUser.UUID);
		
	Message = CollaborationSystem.CreateMessage(Conversation.ID);
	Message.Author = AssistantCollaborationUserID;
	Text = "Orders unclosed for more than " +
		String(CheckPeriod) + " day(s)";
	
	Selection = Result.Select();
	
	While Selection.Next() Do
		
		Text = Text + Chars.LF;
		Text = Text + GetURL(Selection.Ref) +
		        " (" + "Total: " + Format(Selection.Amount, "NFD=2") +
		        "  " + "Counterparty: " + GetURL(Selection.Customer) + ")";
		
	EndDo;
	
	Message.Text = New FormattedString(Text);
	Message.Actions.Add("Settings", "Settings");
	Message.Actions.Add("CheckNow", "Check now");
	Message.Write();
	
EndProcedure

Procedure SettingsChanged() Export
	
	If NOT CollaborationSystem.InfoBaseRegistered() Then
		
		Return;
		
	EndIf;
	
	Conversation = CollaborationSystem.GetConversation("UnprocessedOrders");
	If Conversation = Undefined Then
		
		Return;
		
	EndIf;
	
	SetPrivilegedMode(True);
	
	CheckPeriod = Constants.UnprocessedOrdersCheckPeriod.Get();
	If CheckPeriod = 0 Then
		
		CheckPeriod = 30;

	EndIf;
	
	Job = ScheduledJobs.FindPredefined("AssistantUnprocessedOrders");
	
	AssistantInfoBaseUser = InfoBaseUsers.FindByName("Assistant");
	AssistantCollaborationUserID =
		CollaborationSystem.GetUserID(AssistantInfoBaseUser.UUID);
		
		
	Text = "The assistant will report every " +
			String(Job.Schedule.DaysRepeatPeriod) + " day(s)" +
	        " about orders that have been unclosed for more than " +
			String(CheckPeriod) + " day(s)";
	
	Message = CollaborationSystem.CreateMessage(Conversation.ID);
	Message.Author = AssistantCollaborationUserID;
	Message.Text = New FormattedString(Text);
	Message.Actions.Add("Settings", "Settings");
	Message.Actions.Add("CheckNow", "Check now");
	Message.Write();
	
EndProcedure