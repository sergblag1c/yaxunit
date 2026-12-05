//////////////////////////////////////////////////////////////////////////////// 
// EVENT HANDLERS
// 

&AtClient
Procedure OrganizationOnChange(Item)
	
	OptionParameters = New Structure("Organization", Object.Organization);
	SetFormFunctionalOptionParameters(OptionParameters);
	
EndProcedure

&AtServer
Procedure OnCreateAtServer(Cancel, StandardProcessing)
	
	If Parameters.Key.IsEmpty() Then 
		
		OptionParameters = New Structure("Organization", Object.Organization);
		SetFormFunctionalOptionParameters(OptionParameters);
		
	EndIf;
	
EndProcedure


&AtServer
Procedure OnWriteAtServer(Cancel, CurrentObject, WriteParameters)
	
	OptionParameters = New Structure("Organization", Object.Organization);
	SetFormFunctionalOptionParameters(OptionParameters);
	
EndProcedure


&AtServer
Procedure AfterWriteAtServer(CurrentObject, WriteParameters)
	
	OptionParameters = New Structure("Organization", Object.Organization);
	SetFormFunctionalOptionParameters(OptionParameters);
	
EndProcedure

&AtServer
Procedure FillCheckProcessingAtServer(Cancel, AttributesToCheck)
	
	GoodsStock = FormAttributeToValue("Object.RegisterRecords.Inventory");
	
	If GoodsStock.Count() = 0 Then
		
		UserMsg = New UserMessage;
		UserMsg.Text = "Movement data is not filled!";
		UserMsg.Message();
		Cancel = True;
		
	EndIf;
	
	If Not GoodsStock.CheckFilling() Then
		
		Cancel = True;
		
	EndIf;
	
EndProcedure
