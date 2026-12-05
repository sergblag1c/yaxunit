//©///////////////////////////////////////////////////////////////////////////©//
//
//  Copyright 2021-2025 BIA-Technologies Limited Liability Company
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

// Function returns the geolocation provider name depending on the settings
//
// Returns:
//  Arbitrary - structure with the Choice and Name keys
Function GetProviderName() Export
	
	Choice = Constants.GeolocationProviderSelection.Get();
	If Not ValueIsFilled(Choice) Then
		
	    ConstantSet = Constants.CreateSet("GeolocationProviderSelection,FreeOnly,UseCellularNetwork,UseDataNetwork,UseSatellites");
	    ConstantSet.Read();
		ConstantSet.GeolocationProviderSelection = Enums.UseGeolocationProvider.MostEconomicalProvider;
		Choice = ConstantSet.GeolocationProviderSelection;
	    ConstantSet.FreeOnly  = True;
	    ConstantSet.UseCellularNetwork  = True;
	    ConstantSet.UseDataNetwork  = True;
	    ConstantSet.UseSatellites  = True;
	    ConstantSet.Write();
		
	EndIf;
	Result = New Structure();
	Result.Insert("Choice", Choice);
	Result.Insert("Name", Constants.ProviderName.Get());
    Return Result;
    
EndFunction

// Function returns the counterparties to track geofences for
//
// Returns:
//  Array of Structure - array of structures with the Ref, Description, Latitude and Longitude keys
Function GetCounterparties() Export
	
	Counterparties = New Array();
	
	// Select counterparties (no more than 20) by the most recent unclosed orders
	Query = New Query;
	Query.Text =
	 "SELECT TOP 20
	 |	Order.Customer.Latitude AS CounterpartyLatitude,
	 |	Order.Customer.Longitude AS CounterpartyLongitude,
	 |	Order.Customer.Ref AS CounterpartyRef,
	 |	Order.Customer.Description AS CounterpartyDescription
	 |FROM
	 |	Document.Order AS Order
	 |WHERE
	 |	Order.OrderStatus <> VALUE(Enum.OrderStates.Closed)
	 |	AND ISNULL(Order.Customer.Latitude, 0) <> 0
	 |	AND ISNULL(Order.Customer.Longitude, 0) <> 0
	 |
	 |GROUP BY
	 |	Order.Customer.Latitude,
	 |	Order.Customer.Longitude,
	 |	Order.Customer.Ref
	 |
	 |ORDER BY
	 |	MAX(Order.Date) DESC";
	 
	Selection = Query.Execute().Select();
	While Selection.Next() Do
		Counterparty = New Structure();
		Counterparty.Insert("Description", Selection.CounterpartyDescription);
		Counterparty.Insert("Latitude", Selection.CounterpartyLatitude);
		Counterparty.Insert("Longitude", Selection.CounterpartyLongitude);
		Counterparty.Insert("Ref", Selection.CounterpartyRef);
		Counterparties.Add(Counterparty);
	EndDo;
	Return Counterparties;
EndFunction
