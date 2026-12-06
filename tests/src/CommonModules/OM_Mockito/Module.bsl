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

Procedure ExecutableScenarios() Export
	
	YAxTests.Tag("Mocking")
		.AddTest("Learning")
		.AddTest("Learning_CallChain")
		.AddTest("Verify")
		.AddTest("Run_StatisticsAccumulation").WithParameters(True).WithParameters(False)
		.AddTest("ReactionMatchingError")
		.AddTest("UsingPredicates")
		.AddServerTest("MockingReferenceObjectMethods")
		.AddServerTest("MockingThroughManager")
		.AddServerTest("MockingThroughRef")
		.AddServerTest("MockingThroughObject")
		.AddServerTest("MockingRegisterMethods")
		.AddServerTest("MockingDataProcessorMethods")
		.AddTest("MockingCallChain")
		.AddTest("ParameterArray");
	
EndProcedure

Procedure Learning() Export
	
	Description = "Training through an explicit method call";
	
	AnyParameter = Mockito.AnyParameter();
	Address = "service.com";
	
	Mockito.Train(Integration)
		.When(Integration.ExecuteRequest(AnyParameter, AnyParameter, AnyParameter))
			.ThenReturn(1)
		.When(Integration.ExecuteRequest(Address, AnyParameter, AnyParameter))
			.ThenReturn(2)
		.Run();
	
	YAxUnit.ExpectThat(Integration.ExecuteRequest(Undefined, 2), Description + ". Case 1")
		.Equal(1);
	YAxUnit.ExpectThat(Integration.ExecuteRequest(Address, 1), Description + ". Case 2")
		.Equal(2);
	
	Description = "Training through the method name and a parameter set";
	
	Mockito.Train(Integration)
		.When("ExecuteRequest", Mockito.ParameterArray(Address, 1))
			.ThenReturn(1)
		.When("ExecuteRequest", Mockito.ParameterArray(, 2))
			.ThenReturn(2)
		.When("ExecuteRequest")
			.ThenReturn(20)
		.Run();
	
	YAxUnit.ExpectThat(Integration.ExecuteRequest(Address, 1), Description + ". Case 1")
		.Equal(1);
	YAxUnit.ExpectThat(Integration.ExecuteRequest(Address, 2), Description + ". Case 2")
		.Equal(2);
	YAxUnit.ExpectThat(Integration.ExecuteRequest(Address, 10), Description + ". Case 3")
		.Equal(20);
	
EndProcedure

Procedure Learning_CallChain() Export
	
	Address = "service.com";
	Mockito.Train(Integration)
		.When("ExecuteRequest").ThenReturn(0)
		.When(Integration.ExecuteRequest(Address)).ThenReturn(1)
		.When(Integration.ExecuteRequest(Address)).ThenReturn(2)
		.When(Integration.ExecuteRequest(Address)).ThenReturn(3)
		.Run();
	
	YAxUnit.ExpectThat(Integration.ExecuteRequest(Address), "Call 1").Equal(1);
	YAxUnit.ExpectThat(Integration.ExecuteRequest(Address), "Call 2").Equal(2);
	YAxUnit.ExpectThat(Integration.ExecuteRequest(Address), "Call 3").Equal(3);
	YAxUnit.ExpectThat(Integration.ExecuteRequest(Address), "Call 4").Equal(3);
	YAxUnit.ExpectThat(Integration.ExecuteRequest("Address"), "Call 5").Equal(0);
	
EndProcedure

Procedure Verify() Export
	
	AnyParameter = Mockito.AnyParameter();
	Address = "service.com";
	
	Mockito.Train(Integration)
		.When(Integration.ExecuteRequest(AnyParameter, AnyParameter)).ThenReturn(1)
		.When(Integration.ExecuteRequest(Address, 2)).ThenReturn(10)
		.Run();
	
	Integration.ExecuteRequest("Address", Undefined);
	Integration.ExecuteRequest(Address, 2);
	Integration.ExecuteRequest(1, 2);
	
	Mockito.Verify(Integration)
		.CallCount(Integration.ExecuteRequest(AnyParameter, Mockito.NumericParameter())).Greater(1).Equal(2)
		.CallCount("ExecuteRequest").Filled().Equal(3).Less(6)
		.CallCount("GetIMAPMailboxes").Empty().Less(1)
		.CallCount(Integration.ExecuteRequest(1, 2)).Equal(1)
		.CallCount(Integration.ExecuteRequest(AnyParameter, AnyParameter)).Equal(3)
		.CallCount(Integration.ExecuteRequest(Mockito.TypedParameter(Type("String")), AnyParameter)).Equal(2);
	
	MethodCalls = Mockito.Verify(Integration).Calls("ExecuteRequest");
	YAxUnit.ExpectThat(MethodCalls, "Calls of the ExecuteRequest method")
		.HasType("Array")
		.HasLength(3)
		.EveryItemHasPropertyWithValue("Object", Integration)
		.EveryItemHasPropertyWithValue("MethodName", "ExecuteRequest")
		.EveryItemHasProperty("Parameters")
		.Property("[0].Parameters[0]").Equal("Address")
		.Property("[1].Parameters[0]").Equal(Address)
		.Property("[2].Parameters[1]").Equal(2);
	
EndProcedure

#If Server Then
Procedure MockingReferenceObjectMethods() Export
	
	Result = New UUID();
	// Mocking the posting handler (disabling the posting algorithm)
	Document = YAxUnit.TestData().CreateDocument("Documents.GoodsReceipt");
	Mockito.Train(Document)
		.When("Posting").Skip()
		.Run();
	
	Object = Document.GetObject();
	Object.Write(DocumentWriteMode.Posting);
	
	Mockito.Verify(Object).CallCount("Posting").Filled();
	Mockito.Verify(Document).CallCount("Posting").Filled();
	
	SetPrivilegedMode(True);
	Catalog = YAxUnit.TestData().CreateItem(Catalogs.Products);
	CatalogObject = Catalog.GetObject();
	
	// Mocking an exported object method, specifying the method name
	Description = "Mocking an exported object method, specifying the method name";
	Mockito.Train(Catalog)
		.When("BarcodePrintForm").ThenReturn(Result)
		.Run();
	
	YAxUnit.ExpectThat(CatalogObject.BarcodePrintForm(Undefined), Description)
		.Equal(Result);
	
	Mockito.Verify(Catalog).CallCount("BarcodePrintForm").Filled();
	
	// Mocking an exported object method, an explicit method call
	Mockito.Reset();
	Description = "Mocking an exported object method, an explicit method call";
	Mockito.Train(CatalogObject)
		.When(CatalogObject.BarcodePrintForm(Undefined)).ThenReturn(Result)
		.Run();
	
	YAxUnit.ExpectThat(CatalogObject.BarcodePrintForm(Undefined), Description)
		.Equal(Result);
	
	Mockito.Verify(Catalog).CallCount("BarcodePrintForm").Filled(Description);
	
	// Mocking a private method
	User = YAxUnit.TestData().CreateItem(Catalogs.Users);
	Mockito.Reset();
	Description = "Mocking a private method";
	Catalog = YAxUnit.TestData().CreateItem(Catalogs.Meetings, , New Structure("Owner", User));
	CatalogObject = Catalog.GetObject();
	CatalogObject.StartTime = CurrentSessionDate();
	
	YAxUnit.ExpectThat(CatalogObject.CheckFilling())
		.IsFalse();
	
	Mockito.Train(CatalogObject)
		.When("IsPeriodValid").ThenReturn(True)
		.Run();
	
	YAxUnit.ExpectThat(CatalogObject.CheckFilling(), Description + ". After mocking")
		.IsTrue();
	
	// Mocking the manager module
	Mockito.Reset();
	Elements = New Array(2);
	
	Description = "Mocking the manager module";
	Mockito.Train(Catalogs.Meetings)
		.When(Catalogs.Meetings.SaveChanges(Elements)).ThenReturn(Result)
		.Run();
	
	YAxUnit.ExpectThat(Catalogs.Meetings.SaveChanges(Elements), Description)
		.Equal(Result);
	
EndProcedure

Procedure MockingThroughManager() Export
	
	WriteParameters = YAxCommon.WriteParameters();
	WriteParameters.DataExchangeLoading = True;
	
	Owner = New Structure("Name", YAxUnit.TestData().RandomString());
	YAxUnit.TestData().ObjectBuilder(Catalogs.Users)
		.Set("Code", Owner.Name)
		.Write();
	
	Record = New Structure("Meeting, StartTime, EndTime, Owner");
	Record.Meeting = YAxUnit.TestData().CreateItem(Catalogs.Meetings, , , WriteParameters);
	Record.Owner = Owner;
	
	Mockito.Train(Catalogs.Meetings)
		.Observe("SaveChanges")
		.Observe("FillObject")
		.Observe("BeforeWrite")
		.Run();
	
	YAxUnit.ExpectThat(MockitoInternal.Settings()) // Check of the built settings
		.Property("Interception").HasProperty(Catalogs.Meetings)
		.Property("InterceptedObjectTypes").HasLength(2);
	
	Success = Catalogs.Meetings.SaveChanges(YAxCollections.ValueToArray(Record));
	
	YAxUnit.ExpectThat(Success).IsTrue();
	
	Mockito.Verify(Record.Meeting, "Check through the reference")
		.CallCount("BeforeWrite").Equal(1);
	
	Mockito.Verify(Catalogs.Meetings, "Check through the manager")
		.CallCount("FillObject").Equal(1)
		.CallCount("BeforeWrite").Equal(1);
EndProcedure

Procedure MockingThroughRef() Export
	
	WriteParameters = YAxCommon.WriteParameters();
	WriteParameters.DataExchangeLoading = True;
	Meeting = YAxUnit.TestData().ObjectBuilder(Catalogs.Meetings)
		.FakeRequiredFields()
		.Write();
	
	Mockito.Train(Meeting)
		.When("IsPeriodValid").ThenReturn(True)
		.When("IsPeriodValid").ThenReturn(False)
		.Run();
	
	Object = Meeting.GetObject();
	
	YAxUnit.ExpectThat(Object.CheckFilling(), "First check")
		.IsTrue()
		.What(Object.CheckFilling(), "Second check")
		.IsFalse();
	
	Mockito.Verify(Meeting)
		.CallCount("IsPeriodValid").Equal(2);
	
EndProcedure

Procedure MockingThroughObject() Export
	
	WriteParameters = YAxCommon.WriteParameters();
	WriteParameters.DataExchangeLoading = True;
	Meeting = YAxUnit.TestData().ObjectBuilder(Catalogs.Meetings)
		.FakeRequiredFields()
		.Write();
	
	Object1 = Meeting.GetObject();
	Object2 = Meeting.GetObject();
	
	Mockito.Train(Object1)
			.When("IsPeriodValid").ThenReturn(True)
			.When("IsPeriodValid").ThenReturn(False)
		.Train(Object2)
			.When("IsPeriodValid").ThenReturn(False)
		.Run();
	
	YAxUnit.ExpectThat(Object1.CheckFilling(), "First check")
		.IsTrue()
		.What(Object1.CheckFilling(), "Second check")
		.IsFalse()
		.What(Object2.CheckFilling(), "Check of the second object")
		.IsFalse();
	
	Mockito.Verify(Object1)
		.CallCount("IsPeriodValid").Equal(2);
	Mockito.Verify(Object2)
		.CallCount("IsPeriodValid").Equal(1);
EndProcedure

Procedure MockingRegisterMethods() Export
	
	Mockito.Train(InformationRegisters.GoodsPrices)
		.Observe("FillCheckProcessing")
		.When("FilledCorrectly").Skip()
		.When("FilledCorrectly").ThenThrow("Product price cannot be negative")
		.Run();
	
	Recorder = YAxUnit.TestData().CreateDocument(Documents.PriceSetting);
	
	RecordSet = InformationRegisters.GoodsPrices.CreateRecordSet();
	RecordSet.Filter.Recorder.Set(Recorder);
	
	YAxUnit.ExpectThat(RecordSet)
		.Method("CheckFilling")
		.DoesNotThrowException()
		.ThrowsException("Product price cannot be negative");
	
	Mockito.Verify(InformationRegisters.GoodsPrices, "Through the manager")
		.CallCount("FilledCorrectly").Equal(2)
		.CallCount("FillCheckProcessing").Equal(2);
	
	Mockito.Verify(RecordSet, "Through the record set")
		.CallCount("FilledCorrectly").Equal(0)
		.CallCount("FillCheckProcessing").Equal(2);
	
	// Through a record set
	Mockito.Reset();
	RecordSet2 = InformationRegisters.GoodsPrices.CreateRecordSet();
	RecordSet2.Filter.Recorder.Set(Recorder);
	
	Mockito.Train(RecordSet)
		.Observe("BeforeWrite")
		.Run();
	
	RecordSet.Write();
	RecordSet2.Write();
	
	Mockito.Verify(RecordSet, "Training through a record set, check of the first record set")
		.CallCount("BeforeWrite").Equal(1);
	Mockito.Verify(RecordSet2, "Training through a record set, check of the second record set")
		.CallCount("BeforeWrite").Equal(0);
	Mockito.Verify(InformationRegisters.GoodsPrices, "Training through a record set, check through the manager")
		.CallCount("BeforeWrite").Equal(1);
	
EndProcedure

Procedure MockingDataProcessorMethods() Export
	
	DataProcessor = DataProcessors.DocumentPosting.Create();
	DataProcessor.FillList();
	YAxUnit.ExpectThat(DataProcessor.DocumentList)
		.Filled();
	
	Mockito.Train(DataProcessors.DocumentPosting)
		.When("FillList").Skip()
		.Run();
	
	DataProcessor = DataProcessors.DocumentPosting.Create();
	
	DataProcessor.FillList();
	
	YAxUnit.ExpectThat(DataProcessor.DocumentList)
		.NotFilled("The event interception configured through the manager did not work");
	
	Mockito.Verify(DataProcessor)
		.CallCount("FillList").Equal(1);
	Mockito.Verify(DataProcessors.DocumentPosting)
		.CallCount("FillList").Equal(1);
EndProcedure

#EndIf

Procedure Run_StatisticsAccumulation(StatisticsAccumulation) Export
	
	Description = ?(StatisticsAccumulation, "Statistics accumulation", "Statistics reset");
	Address = "service.com";
	
	Mockito.Train(Integration)
		.When("ExecuteRequest").ThenReturn(1)
		.Observe("HTTPMethods")
		.Run();
	
	Integration.ExecuteRequest(Address);
	Integration.HTTPMethods();
	
	Mockito.Verify(Integration)
		.CallCount("ExecuteRequest").Equal(1)
		.CallCount("HTTPMethods").Equal(1);
	
	Mockito.Run(NOT StatisticsAccumulation);
	
	Integration.ExecuteRequest(Address);
	Integration.HTTPMethods();
	
	If StatisticsAccumulation Then
		Mockito.Verify(Integration)
			.CallCount("ExecuteRequest").Equal(2)
			.CallCount("HTTPMethods").Equal(2);
	Else
		Mockito.Verify(Integration)
			.CallCount("ExecuteRequest").Equal(1)
			.CallCount("HTTPMethods").Equal(1);
	EndIf;
	
EndProcedure

Procedure ReactionMatchingError() Export
	
	Mockito.Train(Integration)
		.When("ExecuteRequest").ThenThrow("No response is set")
		.When("ExecuteRequest", Mockito.ParameterArray("api/versions"))
			.ThenReturn(200)
		.When("ExecuteRequest", Mockito.ParameterArray("sessions"))
			.ThenReturn(200)
		.Run();
	
	YAxUnit.ExpectThat(Integration.ExecuteRequest("api/versions")).Equal(200);
	YAxUnit.ExpectThat(Integration.ExecuteRequest("sessions")).Equal(200);
	
	Mockito.Train(Integration, False)
		.When("ExecuteRequest", Mockito.ParameterArray("sessions"))
			.ThenReturn(403)
		.Run();
	
	YAxUnit.ExpectThat(Integration.ExecuteRequest("api/versions")).Equal(200);
	YAxUnit.ExpectThat(Integration.ExecuteRequest("sessions")).Equal(403);
	
EndProcedure

Procedure UsingPredicates() Export
	
	AnyParameter = Mockito.AnyParameter();
	StructureCondition = YAxUnit.Predicate()
		.HasType("Structure")
		.Attribute("Flag").Equal(1)
		.Get();
	Address = "service.ru";
	
	Mockito.Train(Integration)
		.When("ExecuteRequest")
		.ThenThrow("The interception did not work")
		.When("ExecuteRequest", Mockito.ParameterArray(AnyParameter, StructureCondition))
			.ThenReturn(1)
		.When("ExecuteRequest", Mockito.ParameterArray(AnyParameter, YAxUnit.Predicate().Attribute("Flag").Equal(2)))
			.ThenReturn(2)
		.When("ExecuteRequest", Mockito.ParameterArray(AnyParameter, YAxUnit.Predicate().HasType("Array").Attribute(0).Equal(3)))
			.ThenReturn(3)
		.When("ExecuteRequest", Mockito.ParameterArray(AnyParameter, YAxUnit.Predicate().Equal(4)))
			.ThenReturn(4)
		.When("ExecuteRequest", Mockito.ParameterArray(YAxUnit.Predicate().Contains("com"), YAxUnit.Predicate().Equal(4)))
			.ThenReturn(5)
		.When("ExecuteRequest", Mockito.ParameterArray(YAxUnit.Predicate().Contains("org").Get(), YAxUnit.Predicate().Equal(4)))
			.ThenReturn(6)
		.Run();
	
	YAxUnit.ExpectThat(Integration.ExecuteRequest(Address, New Structure("Flag", 1)))
		.Equal(1);
	YAxUnit.ExpectThat(Integration.ExecuteRequest(Address, 4))
		.Equal(4);
	YAxUnit.ExpectThat(Integration.ExecuteRequest("service.com", 4))
		.Equal(4); // Will not return 5, because with several predicates in the parameter conditions you must use Get
	YAxUnit.ExpectThat(Integration.ExecuteRequest("service.org", 4))
		.Equal(6); //
	YAxUnit.ExpectThat(Integration.ExecuteRequest(Address, YAxCollections.ValueToArray(3)))
		.Equal(3);
	YAxUnit.ExpectThat(Integration.ExecuteRequest(Address, New Structure("Flag", 2)))
		.Equal(2);
	
	Mockito.Verify(Integration)
		.CallCount("ExecuteRequest").Equal(6)
		.CallCount("ExecuteRequest", Mockito.ParameterArray(YAxUnit.Predicate().Contains("ru"))).Equal(4)
		.CallCount("ExecuteRequest", Mockito.ParameterArray(AnyParameter, New Structure("Flag", 2))).Equal(1);
	
EndProcedure

Procedure MockingCallChain() Export
	
	Mockito.Train(Integration)
		.When("ExecuteRequest")
		.ThenReturn(1)
		.ThenReturn(2)
		.ThenReturn(3)
		.Run();
	
	YAxUnit.ExpectThat(Integration.ExecuteRequest(""))
		.Equal(1);
	YAxUnit.ExpectThat(Integration.ExecuteRequest(""))
		.Equal(2);
	YAxUnit.ExpectThat(Integration.ExecuteRequest(""))
		.Equal(3);
	YAxUnit.ExpectThat(Integration.ExecuteRequest(""))
		.Equal(3);
	
EndProcedure

Procedure ParameterArray() Export
	
	Result = Mockito.ParameterArray();
	YAxUnit.ExpectThat(Result, "Getting an empty parameter array")
		.HasType("Array").HasLength(0);
	
	Result = Mockito.ParameterArray(42);
	YAxUnit.ExpectThat(Result, "Getting a parameter array")
		.HasType("Array").HasLength(1)
		.Property("[0]").Equal(42);
	
	Result = Mockito.ParameterArray( , 42);
	YAxUnit.ExpectThat(Result, "Getting a parameter array with a skipped value")
		.HasType("Array").HasLength(2)
		.Property("[0]").Equal(Mockito.AnyParameter())
		.Property("[1]").Equal(42);
	
EndProcedure

#EndRegion
