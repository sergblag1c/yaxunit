&AtServer
Procedure GetReportNameAndVariantKey(CommandParameter, ReportName, VariantKey)

	SettingsObject = CommandParameter.GetObject();
	VariantKey = SettingsObject.Code;
	ReportName = SettingsObject.ObjectKey;

EndProcedure

&AtClient
Procedure CommandProcessing(CommandParameter, CommandExecutionParameters)

	Var ReportName, VariantKey;

	If Not ValueIsFilled(CommandParameter) Then
		Return;
	EndIf;

	GetReportNameAndVariantKey(CommandParameter, ReportName, VariantKey);

	If Not ValueIsFilled(ReportName) Then
		Return;
	EndIf;

	If Not ValueIsFilled(VariantKey) Then
		Return;
	EndIf;

	ReportForm = GetForm(ReportName + ".Form", , New UUID);
	ReportForm.SetCurrentVariant(VariantKey);
	ReportForm.Open();

EndProcedure
