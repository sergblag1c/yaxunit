
// handles the choice data retrieval event
Procedure ChoiceDataGetProcessing(ChoiceData, Parameters, StandardProcessing)
	
	If Parameters.SearchString = Undefined Then
		
		StandardProcessing = False;
		ChoiceData = New ValueList;
		
		//Build the list with warnings
		Query = New Query;
		Query.Text = 
			"SELECT
			|	Warehouses.Ref,
			|	Warehouses.Description,
			|	Warehouses.DontUse
			|FROM
			|	Catalog.Warehouses AS Warehouses";

		Result = Query.Execute();
		DetailRecords = Result.Select();
		
		While DetailRecords.Next() Do
			
			ChoiceValue = New Structure("Value",  DetailRecords.Ref);
			
			//Fill the warning
			If DetailRecords.DontUse Then
				 ChoiceValue.Insert("Warning", "This warehouse must not be used!");
			EndIf;
			
			Item = ChoiceData.Add();
			Item.Value = ChoiceValue;
			Item.Presentation = DetailRecords.Description;
			
		EndDo;
		
	Else
		
		//Exclude the unused ones from the string input
		Parameters.Filter.Insert("DontUse", False);
		
	EndIf;	
	
EndProcedure
