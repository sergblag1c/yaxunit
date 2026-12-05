//©///////////////////////////////////////////////////////////////////////////©//
//
//  Copyright 2021-2023 BIA-Technologies Limited Liability Company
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

// Returns a random company name
//
// Returns:
//	String
Function CompanyName() Export

	NamesDictionary = CompanyNamesDictionary();
	PrefixesDictionary = CompanyNamePrefixesDictionary();

	Return StrTemplate(
		"%1 %2",
		YAxFakerInternal.RandomValueFromDictionary(PrefixesDictionary),
		YAxFakerInternal.RandomValueFromDictionary(NamesDictionary));

EndFunction

// Generates a random valid Russian INN.
//
// Parameters:
//  RegionCode - String - Region code, the first two digits of the INN code. The list of current region codes
//    can be found at: https://www.nalog.gov.ru/html/docs/kods_regions.doc . If the region code is set
//    to "00", a random region code is generated. Defaults to "00" (random region code)
//  IsIndividualINN - Boolean - If True, this is an individual's INN, otherwise a legal entity's INN.
//    Defaults to False (legal entity INN)
//
// Returns:
//  String - Random INN, for example 3444140904
Function INN(RegionCode = "00", IsIndividualINN = False) Export
	
	INNDigits = New Array;
	
	AddINNTaxAuthorityCode(INNDigits, RegionCode);
	
	AddINNTaxpayerNumber(INNDigits, IsIndividualINN);
	
	AddINNCheckCode(INNDigits, IsIndividualINN);
	
	Result = StrConcat(INNDigits);
	
	Return Result;
	
EndFunction

// Generates a random valid Russian KPP
//
// Parameters:
//  TaxAuthorityCode - String - Tax authority code, the first four digits of the KPP.
//  Reason - Number - Registration reason. The following options are supported
//    # 2 - reason code "43", registration of a branch of a Russian organization
//    # any other digit - reason code "01", registration of a Russian organization
//    at its location
//
// Returns:
//  String - Random KPP, for example 344401001
Function KPP(TaxAuthorityCode = "0000", Reason = 1) Export

	RandomKPP = "";

	If TypeOf(Reason) = Type("Number") And Reason = 2 Then
		Code2 = "43";
	Else
		Code2 = "01";
	EndIf;

	If TypeOf(TaxAuthorityCode) = Type("String") And StrLen(TaxAuthorityCode) = 4 Then
		Code1 = TaxAuthorityCode;
	Else
		Code1Array = New Array(4);
		For Index = 0 To Code1Array.UBound() Do
			Code1Array.Set(Index, YAxTestData.RandomNumber(0, 9, 0));
		EndDo;
		Code1 = StrConcat(Code1Array);
	EndIf;

	Code3 = "00" + String(YAxTestData.RandomNumber(0, 9, 0));

	RandomKPP = StrTemplate("%1%2%3", Code1, Code2, Code3);

	Return RandomKPP;
EndFunction

#EndRegion

#Region Private

Function ImplementationName()
	Return "Companies";
EndFunction

Function CompanyNamesDictionary()
	Return YAxFakerInternal.Dictionary(ImplementationName(), "Names");
EndFunction

Function CompanyNamePrefixesDictionary()
	Return YAxFakerInternal.Dictionary(ImplementationName(), "NamePrefixes");
EndFunction

#Region INN
Procedure AddINNTaxAuthorityCode(INNDigits, RegionCode)
	
	If RegionCode = "00"
		Or StrLen(RegionCode) <> 2 Then
		FirstDigit = RandomINNDigit();
		SecondDigit = RandomINNDigit();
	Else
		FirstDigit = Number(Mid(RegionCode, 1, 1));
		SecondDigit = Number(Mid(RegionCode, 2, 1));
	EndIf;
	
	// Region code
	INNDigits.Add(FirstDigit);
	INNDigits.Add(SecondDigit);
	
	// Subdivision code in the region
	INNDigits.Add(RandomINNDigit());
	INNDigits.Add(RandomINNDigit());
	
EndProcedure

Procedure AddINNTaxpayerNumber(INNDigits, IsIndividualINN)
	
	If IsIndividualINN Then
		DigitsInNumber = 6;
	Else
		DigitsInNumber = 5;
	EndIf;
	
	For Counter = 1 To DigitsInNumber Do
		INNDigits.Add(RandomINNDigit());
	EndDo;
	
EndProcedure

Procedure AddINNCheckCode(INNDigits, IsIndividualINN)
	
	If IsIndividualINN Then
		
		// Weight for the 12-digit INN (first check digit)
		Weights = INNWeights(11);
		CheckDigit = INNCheckDigit(INNDigits, Weights);
		INNDigits.Add(CheckDigit);
		
		// Weight for the 12-digit INN (second check digit)
		Weights = INNWeights(12);
		CheckDigit = INNCheckDigit(INNDigits, Weights);
		INNDigits.Add(CheckDigit);
		
	Else
		
		// Weight for the 10-digit INN
		Weights = INNWeights(10);
		CheckDigit = INNCheckDigit(INNDigits, Weights);
		INNDigits.Add(CheckDigit);
		
	EndIf;
	
EndProcedure

Function INNWeights(INNCheckDigitNumber)
	
	Result = New Array;
	
	If INNCheckDigitNumber = 12 Then
		Result.Add(3);
	EndIf;
	
	If INNCheckDigitNumber = 12
		Or INNCheckDigitNumber = 11 Then
		Result.Add(7);
	EndIf;

	Result.Add(2);
	Result.Add(4);
	Result.Add(10);
	Result.Add(3);
	Result.Add(5);
	Result.Add(9);
	Result.Add(4);
	Result.Add(6);
	Result.Add(8);
	
	Return Result;
	
EndFunction

Function INNCheckDigit(INNDigits, Weights)
	
	Total = 0;
	
	WeightsUpperBound = Weights.UBound();
	For Index = 0 To WeightsUpperBound Do
		Total = Total + INNDigits[Index] * Weights[Index];
	EndDo;
	
	Result = Total % 11;
	
	If Result = 10 Then
		Result = 0;
	EndIf;
	
	Return Result;
	
EndFunction

Function RandomINNDigit()
	
	Result = YAxTestData.RandomNumber(0, 9, 0);
	
	Return Result;
	
EndFunction
#EndRegion

#EndRegion
