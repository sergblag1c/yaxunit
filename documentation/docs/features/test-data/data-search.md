---
tags: [Test data]
toc_max_heading_level: 4
---

# Data search

YAxUnit provides a set of functions for searching data in the infobase. It allows you to easily find the necessary objects for use in tests, using various search criteria. It is accessed through `YAxUnit.TestData()`.


The main capabilities include:

- **Search by attribute:** finds a reference to an object by the value of a specific attribute.
- **Random reference search:** returns a random reference to an object satisfying the given conditions.
- **Universal search:** searches for a reference by standard attributes such as "Code" and "Name".
- **Flexible filter configuration:** supports complex filter conditions using [predicates](../predicates.md).

---

## Usage examples

#### Searching a counterparty by INN

```bsl
// Searching a counterparty by INN
INN = "1234567890";
CounterpartyRef = YAxUnit.TestData().RefByAttribute("Catalog.Counterparties", "INN", INN);

If CounterpartyRef <> Undefined Then
   Message("Counterparty found: " + CounterpartyRef);
Else
   Message("Counterparty with INN " + INN + " not found.");
EndIf;
```

---

#### Searching a random contract

```bsl
// Searching a random contract with the "WithBuyer" kind
Filter = New Structure;
Filter.Insert("ContractKind", Enums.CounterpartyContractKinds.WithBuyer);

RandomContract = YAxUnit.TestData().RandomRef("Catalog.CounterpartyContracts", Filter);

If RandomContract <> Undefined Then
   Message("Random contract found: " + RandomContract);
EndIf;
```

---

#### Searching an organization by name

```bsl
// Searching an organization by name
OrganizationName = "Main organization";
OrganizationRef = YAxUnit.TestData().Ref("Catalog.Organizations", OrganizationName);

If OrganizationRef <> Undefined Then
   Message("Organization found: " + OrganizationRef);
EndIf;
```
---

#### Searching a user by code with an additional filter

```bsl
// Searching a user by code with an additional filter
UserCode = "00-000001";
Filter = New Structure("IsActive", False);
UserRef = YAxUnit.TestData().Ref(Catalogs.Users, UserCode, Filter);

If UserRef <> Undefined Then
   Message("Active user found: " + UserRef);
EndIf;
```

## Predicates for filtering

Predicates allow you to specify complex filter conditions when searching data. You can use them in the `RandomRef` and `Ref` methods to filter the results.

#### Example of using a predicate

```bsl
// Find a random counterparty whose name starts with "Test"
// and whose INN is not filled.
Predicate = YAxUnit.Predicate()
   .Attribute("Name").Like("Test%")
   .Attribute("INN").Equal("");

RandomCounterparty = YAxUnit.TestData().RandomRef("Catalog.Counterparties", Predicate);
```

You can find more information about predicates in the [corresponding section](../predicates.md).

---

## Methods

#### `RefByAttribute(MetadataObject, AttributeName, AttributeValue)`

Searches for and returns a reference to an object by the value of its attribute.

- **Parameters:**
 - `MetadataObject` (MetadataObject, Arbitrary, String, Type, TypeDescription): Specifies the type of the object being searched for. Can be:
     - `MetadataObject` - An explicit metadata object.
     - `Arbitrary` - a manager, for example `Catalogs.Products`.
     - `String` -  The full name of a metadata object or manager, for example `"Catalog.Products"`.
     - `Type`, `TypeDescription` - The type of the object being searched for.
 - `AttributeName` (String): The name of the attribute used for the search.
 - `AttributeValue` (Arbitrary): The attribute value to search for.

- **Return value:**
 - `AnyRef`, `Undefined`: A reference to the found object or `Undefined` if the object was not found.

**Examples of specifying metadata:**

```bsl
// 1. By string
Ref = YAxUnit.TestData().RefByAttribute("Catalog.Counterparties", "INN", "123");

// 2. By manager
Ref = YAxUnit.TestData().RefByAttribute(Catalogs.Counterparties, "INN", "123");

// 3. By metadata object
Ref = YAxUnit.TestData().RefByAttribute(Metadata.Catalogs.Counterparties, "INN", "123");

// 4. By type
Ref = YAxUnit.TestData().RefByAttribute(Type("CatalogRef.Counterparties"), "INN", "123");
```

---

#### `RandomRef(MetadataObject, Filters)`

Returns a random reference to an object from the infobase satisfying the given filter conditions.

- **Parameters:**
 - `MetadataObject` (MetadataObject, Arbitrary, String, Type, TypeDescription): Specifies the type of the object being searched for.
 - `Filters` (Array, Structure, Map, Undefined, Predicate): A set of filter conditions. Can be:
     - `Predicate` - a predicate object created with `YAxUnit.Predicate()`.
     - `Structure`, `Map` - a simple filter by "key-value" fields.
     - `Array` - an array of predicate expressions.
     - `Undefined` - no filter is used.

- **Return value:**
 - `AnyRef`, `Undefined`: A random reference to the found object or `Undefined` if nothing was found.

**Example:**

```bsl
// Simple filter by structure
Filter = New Structure("ContractKind", Enums.CounterpartyContractKinds.WithBuyer);
RandomContract = YAxUnit.TestData().RandomRef("Catalog.CounterpartyContracts", Filter);

// Filter using a predicate
Predicate = YAxUnit.Predicate().Attribute("Name").Like("Test%");
RandomContract = YAxUnit.TestData().RandomRef(Catalogs.CounterpartyContracts, Predicate);
```

---

#### `Ref(MetadataObject, Value, Filters)`

Searches for and returns a reference to an object by a value that is checked against the standard attributes (Code, Name) and the main presentation.

- **Parameters:**
 - `MetadataObject` (MetadataObject, Arbitrary, String, Type, TypeDescription): Specifies the type of the object being searched for.
 - `Value` (String, Number, UUID): The value to search for.
 - `Filters` (Array, Structure, Map, Undefined, Predicate): Additional filter conditions (similar to `RandomRef`).

- **Return value:**
 - `AnyRef`, `Undefined`: A reference to the found object or `Undefined` if the object was not found.

**Example:**

```bsl
// Searching an organization by name
OrganizationRef = YAxUnit.TestData().Ref("Catalog.Organizations", "Main organization");

// Searching a user by code with an additional filter
Filter = New Structure("IsActive", False);
UserRef = YAxUnit.TestData().Ref(Catalogs.Users, "00-000001", Filter);

// Searching using a predicate
Predicate = YAxUnit.Predicate()
   .Attribute("DeletionMark").Equal(False);
UserRef = YAxUnit.TestData().Ref(Catalogs.Users, "Ivanov", Predicate);
```
