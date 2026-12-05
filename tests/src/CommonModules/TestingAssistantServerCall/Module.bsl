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

#Region Internal

// Checks that the reference exists in the infobase
// 
// Parameters:
//  Ref - AnyRef
// 
// Returns:
//  Boolean - The reference exists
Function RefExists(Val Ref) Export
	
	TableName = Ref.Metadata().FullName();
	
	QueryText = StrTemplate("SELECT TOP 1 1 FROM %1 WHERE Ref = &Ref", TableName);
	Query = New Query(QueryText);
	Query.SetParameter("Ref", Ref);
	
	Return NOT Query.Execute().IsEmpty();
	
EndFunction

// Creates a full "deep" copy of the value
// 
// Parameters:
//  Value - Arbitrary
// 
// Returns:
//  Arbitrary - A copy of the value
Function CreateCopy(Val Value) Export
	
	Return ValueFromStringInternal(ValueToStringInternal(Value));
	
EndFunction

Function NewProduct(Val Code = Undefined) Export
	
	If Code = Undefined Then
		Code = YAxCommon.NumberToString(YAxUnit.TestData().RandomPositiveNumber(999999999));
	EndIf;
	
	Return YAxUnit.TestData().ObjectBuilder("Catalog.Products")
		.Set("Description", Code)
		.Set("Code", Code)
		.Write();
	
EndFunction

Procedure SetAttribute(Ref, AttributeName, AttributeValue) Export
	
	Object = Ref.GetObject();
	Object[AttributeName] = AttributeValue;
	Object.Write();
	
EndProcedure

Function TestDataForMetadataObjectDescription(ForServer) Export
	
	Data = New Array();
	
	Kind = "Catalog";
	
	For Each Catalog In Metadata.Catalogs Do
		
		Data.Add(Catalog.FullName());
		Data.Add(Type(StrTemplate("%1Ref.%2", Kind, Catalog.Name)));
		Data.Add(New(StrTemplate("%1Ref.%2", Kind, Catalog.Name)));
		
		If ForServer Then
			Data.Add(Catalog);
			Data.Add(New(StrTemplate("%1Manager.%2", Kind, Catalog.Name)));
			Data.Add(New(StrTemplate("%1Object.%2", Kind, Catalog.Name)));
			Data.Add(Type(StrTemplate("%1Object.%2", Kind, Catalog.Name)));
			Data.Add(Type(StrTemplate("%1Manager.%2", Kind, Catalog.Name)));
		EndIf;
		
	EndDo;
	
	Count = Data.Count();
	For Idx = 0 To Count - 1 Do
		Data.Add(Data[Idx]);
		Data.Add(Data[Idx]);
		Data.Add(Data[Idx]);
	EndDo;
	
	Return Data;
	
EndFunction

Procedure InitializePredefined() Export
	
	InitializePredefinedData();
	
EndProcedure

Procedure InitialSetup() Export
	
	InitializePredefinedData();
	RefreshObjectsNumbering();
	
EndProcedure

#EndRegion
