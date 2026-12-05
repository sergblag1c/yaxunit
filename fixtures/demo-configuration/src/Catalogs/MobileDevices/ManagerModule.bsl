Procedure NewNotificationSubscriberID(Subscriber, Identifier) Export
	
	Query = New Query;
	Query.Text = "SELECT
	               |	MobileDevices.Ref AS Ref,
	               |	MobileDevices.DeletionMark AS DeletionMark
	               |FROM
	               |	Catalog.MobileDevices AS MobileDevices
	               |WHERE
	               |	MobileDevices.Subscriber = &Subscriber";	
	Query.SetParameter("Subscriber", Subscriber);
	Selection = Query.Execute().Select();
	Device = 0;
	While Selection.Next() Do
		If Selection.DeletionMark = False Then
			Device = Selection.Ref.GetObject();
			Break;
        EndIf;
	EndDo;
	
	If Device = 0 Then
        Device = CreateItem();
		Device.Owner = Users.CurrentUser();
		Device.Subscriber = Subscriber;
	EndIf;
	
	Device.NotificationSubscriberID = New ValueStorage(Identifier);
	Device.Write();
	
EndProcedure
