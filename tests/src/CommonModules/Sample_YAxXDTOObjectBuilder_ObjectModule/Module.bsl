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

#Region Internal

Procedure ExecutableScenarios() Export
	
	YAxTests.Tag("TestData")
		.AddTest("Set")
		.AddTest("SetAttributes")
		.AddTest("Fake")
		.AddTest("FakeRequiredFields")
		.AddTest("FakeUnfilled")
		.AddTest("FakeUnfilledExcept")
		.AddTest("AddNew")
		.AddTest("GoToOwner")
		.AddTest("FakeAttributes");
	
EndProcedure

Procedure Set() Export
	
	Number = YAxUnit.TestData().RandomString(9);
	Amount = YAxUnit.TestData().RandomNumber();
	Buyer = YAxUnit.TestData().CreateItem(Catalogs.Counterparties);
	
	Object = NewBuilder()
		.Set("Number", Number)
		.Set("Amount", Amount)
		.Set("Customer", Buyer)
		.ObjectData();
	
	YAxUnit.ExpectThat(Object)
		.HasType(Type("XDTODataObject"))
		.Property("Number").Equal(Number)
		.Property("Amount").Equal(Amount)
		.Property("Customer").Equal(Buyer);
	
EndProcedure

Procedure SetAttributes() Export
	
	Number = YAxUnit.TestData().RandomString(9);
	Amount = YAxUnit.TestData().RandomNumber();
	Attributes = New Structure("Number, Amount", Number, Amount);
	
	Object = NewBuilder()
		.SetAttributes(Attributes)
		.ObjectData();
	
	YAxUnit.ExpectThat(Object)
		.HasType(Type("XDTODataObject"))
		.Property("Number").Equal(Number)
		.Property("Amount").Equal(Amount);
	
EndProcedure

Procedure Fake() Export
	
	Object = NewBuilder()
		.Fake("Number")
		.Fake("Amount")
		.Fake("Customer")
		.ObjectData();
	
	YAxUnit.ExpectThat(Object)
		.HasType(Type("XDTODataObject"))
		.Property("Number").Filled()
		.Property("Amount").Filled()
		.Property("Customer").Filled();
	
EndProcedure

Procedure FakeRequiredFields() Export
	
	Date = YAxUnit.TestData().RandomDate();
	
	Object = NewBuilder()
		.Set("Date", Date)
		.FakeRequiredFields()
		.ObjectData();
	
	YAxUnit.ExpectThat(Object)
		.HasType(Type("XDTODataObject"))
		.Property("Number").Filled()
		.Property("Date").Equal(Date)
		.Property("Amount").Filled()
		.Property("Customer").Filled()
		.Property("Products").Filled();
	
EndProcedure

Procedure FakeUnfilled() Export
	
	Date = YAxUnit.TestData().RandomDate();
	
	Object = NewBuilder()
		.Set("Date", Date)
		.FakeUnfilled()
		.ObjectData();
	
	YAxUnit.ExpectThat(Object)
		.HasType(Type("XDTODataObject"))
		.Property("Number").Filled()
		.Property("Date").Equal(Date)
		.Property("Amount").Filled()
		.Property("Customer").Filled()
		.Property("Products").Filled();
	
EndProcedure

Procedure FakeUnfilledExcept() Export
	
	Date = YAxUnit.TestData().RandomDate();
	
	Object = NewBuilder()
		.Set("Date", Date)
		.FakeUnfilledExcept("Amount, Products")
		.ObjectData();
	
	YAxUnit.ExpectThat(Object)
		.HasType(Type("XDTODataObject"))
		.Property("Number").Filled()
		.Property("Date").Equal(Date)
		.Property("Amount").NotFilled()
		.Property("Customer").Filled()
		.Property("Products").NotFilled();
	
EndProcedure

Procedure AddNew() Export
	
	Object = NewBuilder()
		.AddNew("Products")
			.Fake("Price")
			.Fake("Quantity")
			.GoToOwner()
		.AddNew("Products")
			.Fake("Price")
			.Fake("Quantity")
		.ObjectData();
	
	YAxUnit.ExpectThat(Object)
		.HasType(Type("XDTODataObject"))
		.Property("Products").HasLength(2)
		.Property("Products[0].Price").Filled()
		.Property("Products[0].Amount").NotFilled();
	
EndProcedure

Procedure GoToOwner() Export
	
	Object = NewBuilder()
		.AddNew("Products")
			.GoToOwner()
		.Fake("Amount")
		.ObjectData();
	
	YAxUnit.ExpectThat(Object)
		.HasType(Type("XDTODataObject"))
		.Property("Products").HasLength(1)
		.Property("Products[0].Amount").NotFilled()
		.Property("Amount").Filled();
	
EndProcedure

Procedure FakeAttributes() Export
	
	Object = NewBuilder()
		.FakeAttributes("Number, Amount, Customer")
		.ObjectData();
	
	YAxUnit.ExpectThat(Object)
		.HasType(Type("XDTODataObject"))
		.Property("Number").Filled()
		.Property("Amount").Filled()
		.Property("Customer").Filled();
	
EndProcedure

#EndRegion

#Region Private

Function NewBuilder()
	
	Type = XDTOSerializer.XMLType(Type("DocumentObject.Order"));
	
	Return YAxUnit.TestData().XDTOObjectBuilder(Type.TypeName, Type.NamespaceURI);
	
EndFunction

#EndRegion
