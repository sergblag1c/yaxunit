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
		.AddTest("Constructor")
		.AddTest("SetBody");
	
EndProcedure

Procedure Constructor() Export
	
	MessageId = New UUID("00000000-0000-0000-0000-000000000001");
	RequestMessageId = New UUID("00000000-0000-0000-0000-000000000002");
	
	Message = YAxUnit.TestData().IntegrationServiceMessage()
		.AddParameter("Parameter", "Parameter")
		.SendDate(Date(1, 1, 1))
		.ExpirationDate(Date(2, 1, 1))
		.MessageId(MessageId)
		.RequestMessageId(RequestMessageId)
		.SenderCode("Sender")
		.ReceiverCode("Recipient")
		.BodySize(123);
	
	YAxUnit.ExpectThat(Message)
		.Property("Parameters.Parameter").Equal("Parameter")
		.Property("SendDate").Equal(Date(1, 1, 1))
		.Property("ExpirationDate").Equal(Date(2, 1, 1))
		.Property("MessageId").Equal(MessageId)
		.Property("RequestMessageId").Equal(RequestMessageId)
		.Property("SenderCode").Equal("Sender")
		.Property("ReceiverCode").Equal("Recipient")
		.Property("BodySize").Equal(123);
	
EndProcedure

Procedure SetBody() Export
	
	Description = "The body is not set";
	Message = YAxUnit.TestData().IntegrationServiceMessage();
	YAxUnit.ExpectThat(Message, Description)
		.Method("GetBodyAsStream").DoesNotThrowException();
	StreamByBody = Message.GetBodyAsStream();
	YAxUnit.ExpectThat(StreamByBody, Description + ". Type check").HasType("Stream");
	Text = New TextReader(StreamByBody, TextEncoding.UTF8);
	YAxUnit.ExpectThat(Text.ReadLine(), Description + ". Empty check").IsUndefined();
	
	Description = "The body is set from binary data";
	Body = "Body";
	BinaryData = GetBinaryDataFromString(Body);
	Message = YAxUnit.TestData().IntegrationServiceMessage()
		.SetBodyAsBinaryData(BinaryData);
	Text = New TextReader(Message.GetBodyAsStream(), TextEncoding.UTF8);
	YAxUnit.ExpectThat(Text.ReadLine(), Description)
		.Equal(Body);
	
	Description = "The body is set from a string";
	Message = YAxUnit.TestData().IntegrationServiceMessage()
		.SetBodyAsString(Body);
	Text = New TextReader(Message.GetBodyAsStream(), TextEncoding.UTF8);
	YAxUnit.ExpectThat(Text.ReadLine(), Description)
		.Equal(Body);
	
	Description = "The body is set from JSON";
	Message = YAxUnit.TestData().IntegrationServiceMessage()
		.SetBodyAsJSONString(New Array());
	Text = New TextReader(Message.GetBodyAsStream(), TextEncoding.UTF8);
	YAxUnit.ExpectThat(Text.ReadLine(), Description)
		.Equal("[]");
	
EndProcedure

#EndRegion
