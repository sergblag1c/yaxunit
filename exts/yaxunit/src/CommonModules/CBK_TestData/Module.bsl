////////////////////////////////////////////////////////////////////////////////
// CBK_TestData: test data for the CustomBooks unit tests
//------------------------------------------------------------------------------
// Objects are written with DataExchange.Load = True, so a test depends only on
// the method it checks and not on write handlers of the configuration.
//
// Every test module that uses this module must run its tests in a transaction.
//
// Functional options: inside a transaction the platform returns the value an option had
// before the transaction, even after its constant is changed. A test that depends on
// an option must be in a suite that changes the constant outside the transaction:
//
//  .AddTestSuite("...")
//      .Before("TurnMultiCurrencyOn").After("RestoreFunctionalOptions")
//
// See SetFunctionalOptionConstant() and RestoreFunctionalOptionConstants().
////////////////////////////////////////////////////////////////////////////////

#Region Public

// Creates an account.
//
// Parameters:
//  AccountTypeName   - String    - name of the Enum.AccountTypes value
//  Attributes        - Structure - other attribute values
//  ExtDimensionNames - String    - comma-separated names of predefined Dimensions, for example "Company,Document"
//
// Returns:
//  ChartOfAccountsRef.ChartOfAccounts
//
Function NewAccount(AccountTypeName, Attributes = Undefined, ExtDimensionNames = "") Export

	Account = ChartsOfAccounts.ChartOfAccounts.CreateAccount();
	Account.Code        = UniqueCode(10);
	Account.Order       = Account.Code;
	Account.Description = "Test account " + Account.Code;
	Account.Type        = AccountType.ActivePassive;
	Account.AccountType = Enums.AccountTypes[AccountTypeName];

	If Attributes <> Undefined Then
		FillPropertyValues(Account, Attributes);
	EndIf;
	Account.CurrencyAccounting = ValueIsFilled(Account.Currency);

	If Not IsBlankString(ExtDimensionNames) Then
		For Each ExtDimensionName In StrSplit(ExtDimensionNames, ",") Do
			Row = Account.ExtDimensionTypes.Add();
			Row.ExtDimensionType = ChartsOfCharacteristicTypes.Dimensions[ExtDimensionName];
		EndDo;
	EndIf;

	Account.DataExchange.Load = True;
	Account.Write();

	Return Account.Ref;

EndFunction

// Creates a currency.
//
// Parameters:
//  AlphaCode  - String    - alphabetical code, stored as the description
//  Attributes - Structure - other attribute values
//
// Returns:
//  CatalogRef.Currencies
//
Function NewCurrency(AlphaCode = "QTA", Attributes = Undefined) Export

	AllAttributes = New Structure("Code, LongDescription", UniqueCode(3), "Test currency " + AlphaCode);
	AddProperties(AllAttributes, Attributes);

	Return NewCatalogItem("Currencies", AlphaCode, AllAttributes);

EndFunction

// Creates a catalog item.
//
// Parameters:
//  CatalogName - String
//  Description - String
//  Attributes  - Structure - other attribute values
//
// Returns:
//  CatalogRef
//
Function NewCatalogItem(CatalogName, Description, Attributes = Undefined) Export

	Item = Catalogs[CatalogName].CreateItem();
	If Metadata.Catalogs[CatalogName].CodeLength > 0 Then
		Item.Code = UniqueCode(Metadata.Catalogs[CatalogName].CodeLength);
	EndIf;
	If Metadata.Catalogs[CatalogName].DescriptionLength > 0 Then
		Item.Description = Description;
	EndIf;
	If Attributes <> Undefined Then
		FillPropertyValues(Item, Attributes);
	EndIf;

	Item.DataExchange.Load = True;
	Item.Write();

	Return Item.Ref;

EndFunction

// Creates a document without posting it.
//
// Parameters:
//  DocumentName    - String
//  DocumentDate    - Date
//  Attributes      - Structure - other attribute values
//  TabularSections - Structure - key: tabular section name, value: Array of Structure with row values
//
// Returns:
//  DocumentRef
//
Function NewDocument(DocumentName, DocumentDate, Attributes = Undefined, TabularSections = Undefined) Export

	Document = Documents[DocumentName].CreateDocument();
	Document.Date   = DocumentDate;
	Document.Number = UniqueCode(Metadata.Documents[DocumentName].NumberLength);
	If Attributes <> Undefined Then
		FillPropertyValues(Document, Attributes);
	EndIf;

	If TabularSections <> Undefined Then
		For Each TabularSection In TabularSections Do
			For Each RowValues In TabularSection.Value Do
				FillPropertyValues(Document[TabularSection.Key].Add(), RowValues);
			EndDo;
		EndDo;
	EndIf;

	Document.AdditionalProperties.Insert("PermitWrite", True);
	Document.AdditionalProperties.Insert("AllowChangeBlockedObject", True);
	Document.DataExchange.Load = True;
	Document.Write(DocumentWriteMode.Write);

	Return Document.Ref;

EndFunction

// Returns a reference to a document that is not in the database.
//
// Parameters:
//  DocumentName - String
//
// Returns:
//  DocumentRef
//
Function NotExistingDocument(DocumentName) Export

	Return Documents[DocumentName].GetRef(New UUID);

EndFunction

// Sets a constant without running its write handlers and clears the session cache,
// so that reusable modules read the new value. YAxUnit clears the cache before each test.
// For a constant that stores a functional option use SetFunctionalOptionConstant().
//
// Parameters:
//  ConstantName - String
//  Value        - Arbitrary
//
Procedure SetConstant(ConstantName, Value) Export

	ValueManager = Constants[ConstantName].CreateValueManager();
	ValueManager.Value = Value;
	ValueManager.DataExchange.Load = True;
	ValueManager.Write();

	RefreshReusableValues();

EndProcedure

// Changes a constant that stores a functional option and remembers its previous value.
// Call it only from a handler that runs before a test suite, that is outside a transaction.
//
// The change is saved to the database. The same suite must call RestoreFunctionalOptionConstants()
// in its After handler. If the session is terminated during the suite, the constant keeps the test value.
//
// Parameters:
//  ConstantName - String
//  Value        - Boolean
//
Procedure SetFunctionalOptionConstant(ConstantName, Value) Export

	If TransactionActive() Then
		Raise "SetFunctionalOptionConstant() must be called outside a transaction";
	EndIf;

	ModuleContext = YAxUnit.ModuleContext();
	If Not ModuleContext.Property("PreviousConstantValues") Then
		ModuleContext.Insert("PreviousConstantValues", New Map);
	EndIf;

	PreviousValue = Constants[ConstantName].Get();
	If PreviousValue = Value Then
		Return;
	EndIf;

	SetConstant(ConstantName, Value);
	ModuleContext.PreviousConstantValues.Insert(ConstantName, PreviousValue);

EndProcedure

// Returns the constants changed by SetFunctionalOptionConstant() to their previous values.
//
Procedure RestoreFunctionalOptionConstants() Export

	ModuleContext = YAxUnit.ModuleContext();
	If Not ModuleContext.Property("PreviousConstantValues") Then
		Return;
	EndIf;

	For Each PreviousValue In ModuleContext.PreviousConstantValues Do
		SetConstant(PreviousValue.Key, PreviousValue.Value);
	EndDo;
	ModuleContext.PreviousConstantValues.Clear();

EndProcedure

// Sets attributes of the settings of an account type. Creates the settings if there are none.
//
// Parameters:
//  AccountTypeName - String
//  Attributes      - Structure
//
Procedure SetAccountTypeSettings(AccountTypeName, Attributes) Export

	Query = New Query("SELECT Ref FROM Catalog.AccountTypeSettings WHERE AccountType = &AccountType");
	Query.SetParameter("AccountType", Enums.AccountTypes[AccountTypeName]);
	ExistingSettings = Query.Execute().Unload().UnloadColumn("Ref");

	For Each Settings In ExistingSettings Do
		SettingsObject = Settings.GetObject();
		FillPropertyValues(SettingsObject, Attributes);
		SettingsObject.DataExchange.Load = True;
		SettingsObject.Write();
	EndDo;

	If ExistingSettings.Count() = 0 Then
		AllAttributes = New Structure("AccountType", Enums.AccountTypes[AccountTypeName]);
		AddProperties(AllAttributes, Attributes);
		NewCatalogItem("AccountTypeSettings", AccountTypeName, AllAttributes);
	EndIf;

EndProcedure

// Writes one record to an independent information register.
//
// Parameters:
//  RegisterName - String
//  Values       - Structure - values of dimensions, resources and the period
//
Procedure NewRegisterRecord(RegisterName, Values) Export

	RecordSet = InformationRegisters[RegisterName].CreateRecordSet();
	If Metadata.InformationRegisters[RegisterName].InformationRegisterPeriodicity
		<> Metadata.ObjectProperties.InformationRegisterPeriodicity.Nonperiodical Then
		RecordSet.Filter.Period.Set(Values.Period);
	EndIf;
	For Each Dimension In Metadata.InformationRegisters[RegisterName].Dimensions Do
		RecordSet.Filter[Dimension.Name].Set(Values[Dimension.Name]);
	EndDo;

	FillPropertyValues(RecordSet.Add(), Values);
	RecordSet.DataExchange.Load = True;
	RecordSet.Write();

EndProcedure

// Writes one record to the GeneralJournal accounting register.
//
// Parameters:
//  Period         - Date
//  RecordTypeName - String - "Debit" or "Credit"
//  Account        - ChartOfAccountsRef.ChartOfAccounts
//  Values         - Structure - Amount, AmountRC, Currency
//  ExtDimensions  - Structure - key: name of a predefined Dimension, value: its value
//
// Returns:
//  DocumentRef.GeneralJournalEntry - recorder of the record
//
Function NewGeneralJournalRecord(Period, RecordTypeName, Account, Values, ExtDimensions = Undefined) Export

	Recorder = NewDocument("GeneralJournalEntry", Period);

	RecordSet = AccountingRegisters.GeneralJournal.CreateRecordSet();
	RecordSet.Filter.Recorder.Set(Recorder);

	Record = RecordSet.Add();
	Record.Recorder   = Recorder;
	Record.Period     = Period;
	Record.RecordType = AccountingRecordType[RecordTypeName];
	Record.Account    = Account;
	FillPropertyValues(Record, Values);
	If ExtDimensions <> Undefined Then
		For Each ExtDimension In ExtDimensions Do
			Record.ExtDimensions[ChartsOfCharacteristicTypes.Dimensions[ExtDimension.Key]] = ExtDimension.Value;
		EndDo;
	EndIf;

	RecordSet.AdditionalProperties.Insert("AllowChangeBlockedObject", True);
	RecordSet.DataExchange.Load = True;
	RecordSet.Write();

	Return Recorder;

EndFunction

#EndRegion

#Region Private

Function UniqueCode(Length)

	Return Left(Upper(StrReplace(New UUID, "-", "")), Length);

EndFunction

Procedure AddProperties(Target, Source)

	If Source = Undefined Then
		Return;
	EndIf;

	For Each Property In Source Do
		Target.Insert(Property.Key, Property.Value);
	EndDo;

EndProcedure

#EndRegion
