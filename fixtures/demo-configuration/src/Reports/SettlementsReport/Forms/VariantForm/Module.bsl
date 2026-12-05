//©///////////////////////////////////////////////////////////////////////////©//
//
//  Copyright 2021-2024 BIA-Technologies Limited Liability Company
//
//  Licensed under the Apache License, Version 2.0 (the "License");
//  you may not use this file except in compliance with the License.
//  You may obtain a copy of the License at
//
//      http://www.apache.org/licenses/LICENSE-2.0
//
//  Unless required by applicable law or agreed to in writing, software
//  distributed under the License is distributed on an "AS IS" BASIS,
//  WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
//  See the License for the specific language governing permissions and
//  limitations under the License.
//
//©///////////////////////////////////////////////////////////////////////////©//

&AtClient
Procedure GroupingFieldsUnavailable()
	
	Items.GroupingFieldsPages.CurrentPage = Items.UnavailableGroupingFieldsSettings;
					
EndProcedure

&AtClient
Procedure SelectedFieldsAvailable(StructureItem)
	
	If Report.SettingsComposer.Settings.HasItemSelection(StructureItem) Then
				
		LocalSelectedFields = True;
		Items.SelectionFieldsPages.CurrentPage = Items.SelectedFieldsSettings;
			
	Else
			
		LocalSelectedFields = False;
		Items.SelectionFieldsPages.CurrentPage = Items.DisabledSelectedFieldsSettings;
			
	EndIf;
		
	Items.LocalSelectedFields.ReadOnly = False;
					
EndProcedure

&AtClient
Procedure SelectedFieldsUnavailable()
	
	LocalSelectedFields = False;
	Items.LocalSelectedFields.ReadOnly = True;
	Items.SelectionFieldsPages.CurrentPage = Items.UnavailableSelectedFieldsSettings;
					
EndProcedure

&AtClient
Procedure FilterAvailable(StructureItem)
	
	If Report.SettingsComposer.Settings.HasItemFilter(StructureItem) Then
		
		LocalFilter = True;
		Items.FilterPages.CurrentPage = Items.FilterSettings;
			
	Else
		
		LocalFilter = False;
		Items.FilterPages.CurrentPage = Items.DisabledFilterSettings;
			
	EndIf;
			
	Items.LocalFilter.ReadOnly = False;
	
EndProcedure
		
&AtClient
Procedure FilterUnavailable()
	
	LocalFilter = False;
	Items.LocalFilter.ReadOnly = True;
	Items.FilterPages.CurrentPage = Items.UnavailableFilterSettings;
		
EndProcedure

&AtClient
Procedure OrderAvailable(StructureItem)
	
	If Report.SettingsComposer.Settings.HasItemOrder(StructureItem) Then
		
		LocalOrder = True;
		Items.OrderPages.CurrentPage = Items.OrderSettings;
					
	Else
		
		LocalOrder = False;
		Items.OrderPages.CurrentPage = Items.DisabledOrderSettings;
					
	EndIf;
			
	Items.LocalOrder.ReadOnly = False;
		
EndProcedure

&AtClient
Procedure OrderUnavailable()
	
	LocalOrder = False;
	Items.LocalOrder.ReadOnly = True;
	Items.OrderPages.CurrentPage = Items.UnavailableOrderSettings;
		
EndProcedure

&AtClient
Procedure ConditionalAppearanceAvailable(StructureItem)
	
	If Report.SettingsComposer.Settings.HasItemConditionalAppearance(StructureItem) Then
		
		LocalConditionalAppearance = True;
		Items.ConditionalAppearancePages.CurrentPage = Items.ConditionalAppearanceSettings;
					
	Else
		
		LocalConditionalAppearance = False;
		Items.ConditionalAppearancePages.CurrentPage = Items.DisabledConditionalAppearanceSettings;
					
	EndIf;
			
	Items.LocalConditionalAppearance.ReadOnly = False;
		
EndProcedure

&AtClient
Procedure ConditionalAppearanceUnavailable()
	
	LocalConditionalAppearance = False;
	Items.LocalConditionalAppearance.ReadOnly = True;
	Items.ConditionalAppearancePages.CurrentPage = Items.UnavailableConditionalAppearanceSettings;
		
EndProcedure

&AtClient
Procedure OutputParametersAvailable(StructureItem)
	
	If Report.SettingsComposer.Settings.HasItemOutputParameters(StructureItem) Then
		
		LocalOutputParameters = True;
		Items.OutputParametersPages.CurrentPage = Items.OutputParametersSettings;
					
	Else
		
		LocalOutputParameters = False;
		Items.OutputParametersPages.CurrentPage = Items.DisabledOutputParametersSettings;
					
	EndIf;
			
	Items.LocalOutputParameters.ReadOnly = False;
		
EndProcedure

&AtClient
Procedure OutputParametersUnavailable()
	
	LocalOutputParameters = False;
	Items.LocalOutputParameters.ReadOnly = True;
	Items.OutputParametersPages.CurrentPage = Items.UnavailableOutputParametersSettings;
	
EndProcedure

&AtClient
Procedure SettingsTableOnActivateField(Element)
		
	Var SelectedPage;

	If Items.SettingsTable.CurrentItem.Name = "SettingsTableНаличиеВыбора" Then
		
		SelectedPage = Items.SelectionFieldsPage;
		
	ElsIf Items.SettingsTable.CurrentItem.Name = "SettingsTableНаличиеОтбора" Then
		
		SelectedPage = Items.FilterPage;
		
	ElsIf Items.SettingsTable.CurrentItem.Name = "SettingsTableНаличиеПорядка" Then
		
		SelectedPage = Items.OrderPage;
		
	ElsIf Items.SettingsTable.CurrentItem.Name = "SettingsTableНаличиеУсловногоОформления" Then
		
		SelectedPage = Items.ConditionalAppearancePage;
		
	ElsIf Items.SettingsTable.CurrentItem.Name = "SettingsTableНаличиеПараметровВывода" Then
		
		SelectedPage = Items.OutputParametersPage;
		
	EndIf;

	If SelectedPage <> Undefined Then
		
		Items.SettingsPages.CurrentPage = SelectedPage;
		
	EndIf;

EndProcedure

&AtClient
Procedure SettingsTableOnActivateRow(Element)
	
	StructureItem = Report.SettingsComposer.Settings.GetObjectByID(Items.SettingsTable.CurrentRow);
	ItemType = TypeOf(StructureItem);
	
	If ItemType = Undefined  OR
		 ItemType = Type("DataCompositionChartStructureItemCollection") OR
		 ItemType = Type("DataCompositionTableStructureItemCollection") Then
		 
		GroupingFieldsUnavailable();
		SelectedFieldsUnavailable();
		FilterUnavailable();
		OrderUnavailable();
		ConditionalAppearanceUnavailable();
		OutputParametersUnavailable();
		
	ElsIf ItemType = Type("DataCompositionSettings") OR
		 	  ItemType = Type("DataCompositionNestedObjectSettings") Then
		
		GroupingFieldsUnavailable();
		
		LocalSelectedFields = True;
		Items.LocalSelectedFields.ReadOnly = True;
		Items.SelectionFieldsPages.CurrentPage = Items.SelectedFieldsSettings;
		
		LocalFilter = True;
		Items.LocalFilter.ReadOnly = True;
		Items.FilterPages.CurrentPage = Items.FilterSettings;
		
		LocalOrder = True;
		Items.LocalOrder.ReadOnly = True;
		Items.OrderPages.CurrentPage = Items.OrderSettings;
		
		LocalConditionalAppearance = True;
		Items.LocalConditionalAppearance.ReadOnly = True;
		Items.ConditionalAppearancePages.CurrentPage = Items.ConditionalAppearanceSettings;
		
		LocalOutputParameters = True;
		Items.LocalOutputParameters.ReadOnly = True;
		Items.OutputParametersPages.CurrentPage = Items.OutputParametersSettings;
		
	ElsIf ItemType = Type("DataCompositionGrouping") OR
		 	  ItemType = Type("DataCompositionTableGrouping") OR
		 	  ItemType = Type("DataCompositionChartGrouping") Then
		 
		Items.GroupingFieldsPages.CurrentPage = Items.GroupingFieldsSettings;
			
		SelectedFieldsAvailable(StructureItem);
		FilterAvailable(StructureItem);
		OrderAvailable(StructureItem);
		ConditionalAppearanceAvailable(StructureItem);
		OutputParametersAvailable(StructureItem);
		
	ElsIf ItemType = Type("DataCompositionTable") OR
		      ItemType = Type("DataCompositionChart") Then
		
		GroupingFieldsUnavailable();
		SelectedFieldsAvailable(StructureItem);
		FilterUnavailable();
		OrderUnavailable();
		ConditionalAppearanceAvailable(StructureItem);
		OutputParametersAvailable(StructureItem);
		
	EndIf;
	
EndProcedure

&AtClient
Procedure GoToReport(Element)
	
	StructureItem = Report.SettingsComposer.Settings.GetObjectByID(Items.SettingsTable.CurrentRow);
	ItemSettingsObject =  Report.SettingsComposer.Settings.ItemSettings(StructureItem);
	Items.SettingsTable.CurrentRow = Report.SettingsComposer.Settings.GetIDByObject(ItemSettingsObject);
	
EndProcedure

&AtClient
Procedure LocalSelectedFieldsOnChange(Element)
	
	If LocalSelectedFields Then
		
		Items.SelectionFieldsPages.CurrentPage = Items.SelectedFieldsSettings;
			
	Else
		
		Items.SelectionFieldsPages.CurrentPage = Items.DisabledSelectedFieldsSettings;

		StructureItem = Report.SettingsComposer.Settings.GetObjectByID(Items.SettingsTable.CurrentRow);
		Report.SettingsComposer.Settings.ClearItemSelection(StructureItem);
		
	EndIf;
	
EndProcedure

&AtClient
Procedure LocalFilterOnChange(Element)
	
	If LocalFilter Then
		
		Items.FilterPages.CurrentPage = Items.FilterSettings;
			
	Else
		
		Items.FilterPages.CurrentPage = Items.DisabledFilterSettings;

		StructureItem = Report.SettingsComposer.Settings.GetObjectByID(Items.SettingsTable.CurrentRow);
		Report.SettingsComposer.Settings.ClearItemFilter(StructureItem);
		
	EndIf;
	
EndProcedure

&AtClient
Procedure LocalOrderOnChange(Element)
	
	If LocalOrder Then
		
		Items.OrderPages.CurrentPage = Items.OrderSettings;
					
	Else
		
		Items.OrderPages.CurrentPage = Items.DisabledOrderSettings;
					
		StructureItem = Report.SettingsComposer.Settings.GetObjectByID(Items.SettingsTable.CurrentRow);
		Report.SettingsComposer.Settings.ClearItemOrder(StructureItem);
		
	EndIf;
				
EndProcedure

&AtClient
Procedure LocalConditionalAppearanceOnChange(Element)

	If LocalConditionalAppearance Then
		
		Items.ConditionalAppearancePages.CurrentPage = Items.ConditionalAppearanceSettings;
					
	Else
		
		Items.ConditionalAppearancePages.CurrentPage = Items.DisabledConditionalAppearanceSettings;
					
		StructureItem = Report.SettingsComposer.Settings.GetObjectByID(Items.SettingsTable.CurrentRow);
		Report.SettingsComposer.Settings.ClearItemConditionalAppearance(StructureItem);
					
	EndIf;
				
EndProcedure

&AtClient
Procedure LocalOutputParametersOnChange(Element)
	
	If LocalOutputParameters Then
		
		Items.OutputParametersPages.CurrentPage = Items.OutputParametersSettings;
					
	Else
		
		Items.OutputParametersPages.CurrentPage = Items.DisabledOutputParametersSettings;
					
		StructureItem = Report.SettingsComposer.Settings.GetObjectByID(Items.SettingsTable.CurrentRow);
		Report.SettingsComposer.Settings.ClearItemOutputParameters(StructureItem);
	EndIf;
			
EndProcedure
