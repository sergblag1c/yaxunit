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

	YAxTests
		.AddServerTest("BreakingContextTest")
		.AddTest("TransactionCheck")
			.WithParameters(False).InTransaction(False)
			.WithParameters(True).InTransaction(True);

EndProcedure

Procedure BreakingContextTest() Export

#If ThickClientManagedApplication Or ThickClientOrdinaryApplication Then
	YAxUnit.Skip("Does not work on the file infobase");
#EndIf
	YAxUnit.ExpectThat(YAxContextInternal.ContextData())
		.IsNotUndefined();

	BeginTransaction();
	Try
		Catalogs.Meetings.CreateItem().Write();
		CommitTransaction();
	Except
		RefreshReusableValues();
		If YAxContextInternal.ContextData() <> Undefined Then
			Raise "The context is not broken";
		EndIf;
		RollbackTransaction();
	EndTry;

EndProcedure

Procedure TransactionCheck(TransactionActivity) Export

	YAxUnit.ExpectThat(TransactionActive(), "TransactionActive")
		.Equal(TransactionActivity);

EndProcedure

#EndRegion
