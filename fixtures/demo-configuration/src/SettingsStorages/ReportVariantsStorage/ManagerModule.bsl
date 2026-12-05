Procedure LoadProcessing(ObjectKey, SettingsKey, Settings, SettingsDescription, User)
	
	Query = New Query;
	Query.Text = "SELECT
	               |	ReportVariantsStorage.ReportVariant,
	               |	ReportVariantsStorage.Description
	               |FROM
	               |	Catalog.ReportVariantsStorage AS ReportVariantsStorage
	               |WHERE
	               |	ReportVariantsStorage.ObjectKey = &ObjectKey
	               |	AND ReportVariantsStorage.Code = &Code";
				   
	Query.Parameters.Insert("ObjectKey", ObjectKey);
	Query.Parameters.Insert("Code", SettingsKey);
	QueryResult = Query.Execute();
	
	If Not QueryResult.IsEmpty() Then
		
		Selection = QueryResult.Select();
		Selection.Next();
		Settings = Selection.ReportVariant.Get();
		
		If SettingsDescription <> Undefined Then
			
			SettingsDescription.Presentation = Selection.Description;
			
		EndIf;
		
	EndIf;
	
EndProcedure

Procedure SaveProcessing(ObjectKey, SettingsKey, Settings, SettingsDescription, User)
	
	Query = New Query;
	Query.Text = "SELECT
	               |	ReportVariantsStorage.Ref
	               |FROM
	               |	Catalog.ReportVariantsStorage AS ReportVariantsStorage
	               |WHERE
	               |	ReportVariantsStorage.ObjectKey = &ObjectKey
	               |	AND ReportVariantsStorage.Code = &Code";
				   
	Query.Parameters.Insert("ObjectKey", ObjectKey);
	Query.Parameters.Insert("Code", SettingsKey);
	QueryResult = Query.Execute();
	
	If Not QueryResult.IsEmpty() Then
		
		Selection = QueryResult.Select();
		Selection.Next();
		SettingsObject = Selection.Ref.GetObject();
		SettingsObject.ReportVariant = New ValueStorage(Settings, New Deflation());
		
		If SettingsDescription <> Undefined Then
			
			SettingsObject.Description = SettingsDescription.Presentation;
			
		EndIf;
		
		SettingsObject.Write();
		
	EndIf;
	
EndProcedure

Procedure GetDescriptionProcessing(ObjectKey, SettingsKey, SettingsDescription, User)
	
	Query = New Query;
	Query.Text = "SELECT
	               |	ReportVariantsStorage.Description AS Description
	               |FROM
	               |	Catalog.ReportVariantsStorage AS ReportVariantsStorage
	               |WHERE
	               |	ReportVariantsStorage.ObjectKey = &ObjectKey
	               |	AND ReportVariantsStorage.Code = &Code";
				   
	Query.Parameters.Insert("ObjectKey", ObjectKey);
	Query.Parameters.Insert("Code", SettingsKey);
	
	SettingsDescription.ObjectKey = ObjectKey;
	SettingsDescription.SettingsKey = SettingsKey;
	
	QueryResult = Query.Execute();
	
	If Not QueryResult.IsEmpty() Then
		
		Selection = QueryResult.Select();
		Selection.Next();
		SettingsDescription.Presentation = Selection.Description;
		
	EndIf;
	
EndProcedure

Procedure SetDescriptionProcessing(ObjectKey, SettingsKey, SettingsDescription, User)
	
	Var SettingsObject;
	
	SettingsDescription.ObjectKey = ObjectKey;
	SettingsDescription.SettingsKey = SettingsKey;
	
	If SettingsKey <> Undefined Then
		
		Query = New Query;
		Query.Text = "SELECT
		               |	ReportVariantsStorage.Ref
		               |FROM
		               |	Catalog.ReportVariantsStorage AS ReportVariantsStorage
		               |WHERE
		               |	ReportVariantsStorage.ObjectKey = &ObjectKey
		               |	AND ReportVariantsStorage.Code = &Code";
					   
		Query.Parameters.Insert("ObjectKey", ObjectKey);
		Query.Parameters.Insert("Code", SettingsKey);
		
		QueryResult = Query.Execute();
		
		If Not QueryResult.IsEmpty() Then
			
			Selection = QueryResult.Select();
			Selection.Next();
			SettingsObject = Selection.Ref.GetObject();
			
		EndIf;
		
	Else
		
		SettingsObject = Catalogs.ReportVariantsStorage.CreateItem();
		SettingsObject.ObjectKey = SettingsDescription.ObjectKey;
		SettingsObject.SetNewCode();
		SettingsDescription.SettingsKey = SettingsObject.Code;
		
	EndIf;
	
	If SettingsObject <> Undefined Then
		
		SettingsObject.Description = SettingsDescription.Presentation;
		SettingsObject.Write();
		
	EndIf;
	
EndProcedure
