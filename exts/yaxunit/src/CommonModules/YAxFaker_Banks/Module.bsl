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

#Region Public

// Returns a random Bank account number, by default
// Details of the algorithm can be read at the link
// http://keysystems.ru/files/fo/arm_budjet/show_docum/BKS/onlinehelphtm/ro_kr_algor_klyuch_rs.htm
// Parameters:
//  BIC - String - Bank identification code
//  CurrencyCode - String - Currency code
//  LegalEntity - Boolean - Generate a legal entity account, otherwise a natural person account
//
// Returns:
//  String - Account number
Function AccountNumber(BIC, CurrencyCode = "810", LegalEntity = True) Export

	If StrLen(CurrencyCode) <> 3 Then
		Raise YAxExceptions.IncorrectMethodParameters("AccountNumber", "The currency code length must be 3");
	EndIf;
	
	BalanceAccount = ?(LegalEntity, "40702", "40802");
	BankAccountNumber = YAxTestData.RandomString(11, , "0123456789");
	
	CheckSumInput = Right(BIC, 3) + BalanceAccount + CurrencyCode + "0" + BankAccountNumber;
	Weights = AccountCheckSumWeights();
	
	CheckSum = 0;
	For Index = 0 To 22 Do
		CheckSum =
			CheckSum
			+ Number(Mid(CheckSumInput, Index + 1, 1)) * Number(Weights.Get(Index));
	EndDo;
	
	CheckNumber = ((CheckSum % 10) * 3) % 10;
	
	Return StrTemplate(
		"%1%2%3%4",
		BalanceAccount,
		CurrencyCode,
		CheckNumber,
		BankAccountNumber);
	
EndFunction

// Generates a random valid Bank BIC
//
// Returns:
//  String - BIC
Function BIC() Export
	Return	StrTemplate(
		"%1%2%3%4",
		"04", // country code
		YAxTestData.RandomString(2, , "0123456789"), // OKATO territory code
		YAxTestData.RandomString(2, , "0123456789"), // Central Bank settlement network subdivision code
		ZeroPad(YAxTestData.RandomNumber(50, 999), 3)); // credit institution number
EndFunction

#EndRegion

#Region Private

Function AccountCheckSumWeights()
	Return StrSplit("7,1,3,7,1,3,7,1,3,7,1,3,7,1,3,7,1,3,7,1,3,7,1", ",");
EndFunction

Function ZeroPad(Value, Width)
	
	Padded = String(Value);
	While StrLen(Padded) < Width Do
		Padded = "0" + Padded;
	EndDo;
	
	Return Padded;
	
EndFunction

#EndRegion
