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

Procedure Posting(Cancel, Mode)
	//{{__REGISTER_RECORD_WIZARD
	//This fragment was built by the wizard.
	//Warning! All manually made changes will be lost next time you use the wizard.

	// register GoodsPrices
	RegisterRecords.GoodsPrices.Write = True;
	
	For Each PricesRow In Prices Do
		Record = RegisterRecords.GoodsPrices.Add();
		Record.Period = Date;
		Record.Product = PricesRow.Product;
		Record.PriceType = PricesRow.PriceType;
		Record.Price = PricesRow.Price;
	EndDo;

	//}}__REGISTER_RECORD_WIZARD
EndProcedure
