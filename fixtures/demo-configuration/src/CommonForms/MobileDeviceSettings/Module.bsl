// Writes the settings to the database. Updates the reused values if necessary
//
&AtServer
Procedure WriteConstants()
    
    Set = FormAttributeToValue("ConstantsSet");
    Set.Write();
    ValueToFormAttribute(Set, "ConstantsSet");
    Modified = False;

EndProcedure

// Rebuilds the form according to the selected provider type
//
&AtClient
Procedure SetProviderName()
	
	SelectionMode = ConstantsSet.GeolocationProviderSelection;
	If SelectionMode = PredefinedValue("Enum.UseGeolocationProvider.ChooseFromList") Then
		Items.ProviderNameConstantsSet.ReadOnly = False;
	Else
		Items.ProviderNameConstantsSet.ReadOnly = True;
#If MobileClient Then
		Provider = Undefined;
		If SelectionMode = PredefinedValue("Enum.UseGeolocationProvider.MostEconomicalProvider") Then
			Provider = LocationTools.GetMostEnergyEfficientProvider();
		ElsIf SelectionMode = PredefinedValue("Enum.UseGeolocationProvider.MostAccurateProvider") Then
			Provider = LocationTools.GetMostAccurateProvider();
		EndIf;
		If Provider = Undefined Then
			ConstantsSet.ProviderName = "";
		Else
			ConstantsSet.ProviderName = Provider.Name;
		EndIf;
		WriteConstants();
#EndIf
	EndIf;

EndProcedure

//////////////////////////////////////////////////////////////////////////////// 
// EVENT HANDLERS 
// 

&AtServer
Procedure OnCreateAtServer(Cancel, StandardProcessing)
    
    Set = Constants.CreateSet();
    Set.Read();
    ValueToFormAttribute(Set, "ConstantsSet");
	
	Items.ProviderNameConstantsSet.ReadOnly = ConstantsSet.GeolocationProviderSelection <> Enums.UseGeolocationProvider.ChooseFromList;
	
	SwitchPage = False;
	If Parameters.Property("Geolocation", SwitchPage) And SwitchPage Then
		Items.Pages.CurrentPage = Items.Geolocation;
	EndIf;
    
EndProcedure

&AtClient
Procedure OnOpen(Cancel)
	
	SetProviderName();
	
EndProcedure

&AtClient
Procedure FreeOnlyOnChange(Item)
    
    WriteConstants();
    
EndProcedure

&AtClient
Procedure UseCellularNetworkOnChange(Item)
    
    WriteConstants();
    
EndProcedure

&AtClient
Procedure UseDataNetworkOnChange(Item)
    
    WriteConstants();
    
EndProcedure

&AtClient
Procedure UseSatellitesOnChange(Item)
    
    WriteConstants();
    
EndProcedure

&AtClient
Procedure GeolocationProviderSelectionOnChange(Item)
	
	WriteConstants();
	SetProviderName();
    
EndProcedure

&AtClient
Procedure ProviderNameOnChange(Item)
    
    WriteConstants();
    
EndProcedure

&AtClient
Procedure ProviderNameStartChoice(Item, ChoiceData, StandardProcessing)
	
	StandardProcessing = False;
#If MobileClient Then
	ChoiceData = New ValueList();
	ProvidersArray = LocationTools.GetProviders();
	For Each Provider In ProvidersArray Do
		If ConstantsSet.FreeOnly And Provider.Paid Then
			Continue;
		EndIf;
		If Not ConstantsSet.UseCellularNetwork And Provider.UsesCellNetwork Then
			Continue;
		EndIf;
		If Not ConstantsSet.UseDataNetwork And Provider.UsesDataNetwork Then
			Continue;
		EndIf;
		If Not ConstantsSet.UseSatellites And Provider.UsesSatellites Then
			Continue;
		EndIf;
		ChoiceData.Add(Provider.Name);
	EndDo;
#EndIf
	
EndProcedure


&AtClient
Procedure PlayNotificationTextOnChange(Item)
    
    WriteConstants();
    
EndProcedure
