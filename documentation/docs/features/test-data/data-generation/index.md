---
tags: [Getting started, Test data]
sidebar_position: 1
toc_max_heading_level: 4
---

# Programmatic test data creation

Access to test data generation methods is provided through [`YAxUnit.TestData()`](/api/YAxUnit#testdata); this method returns the [`YAxTestData`](/api/YAxTestData) common module.

:::tip
It is not recommended to access the `YAxTestData` module directly, use `YAxUnit.TestData()`
:::

## Capabilities

Test data tools can be divided into the following groups:

* Random value generators
* Methods for creating data in the infobase
* Methods for loading from templates
* Working with files

### Random data generators

As already mentioned in the [article](../test-data.md), YAxUnit puts a lot of emphasis on generating random test data, which improves coverage and reduces the amount of "extra" code. Having adopted this approach from the very beginning, we have never been disappointed in it.

Random data creation is based on generating primitive values:

* Numbers
 * [`YAxUnit.TestData().RandomNumber`](/api/YAxTestData#randomnumber) - Generates a random number within the specified range
 * [`YAxUnit.TestData().RandomPositiveNumber`](/api/YAxTestData#randompositivenumber) - Generates a random positive number limited by the maximum
 * [`YAxUnit.TestData().RandomNegativeNumber`](/api/YAxTestData#randomnegativenumber) - Generates a random negative number limited by the minimum
* Strings
 * [`YAxUnit.TestData().RandomString`](/api/YAxTestData#randomstring) - Generates a random string of the specified length
 * [`YAxUnit.TestData().RandomIdentifier`](/api/YAxTestData#randomidentifier) - Generates a random valid identifier (the first character must be a letter or an underscore, each of the following characters can be a letter, a digit or an underscore)
 * [`YAxUnit.TestData().RandomIPAddress`](/api/YAxTestData#randomipaddress) - Generates a random IP address
 * [`YAxUnit.TestData().RandomPhoneNumber`](/api/YAxTestData#randomphonenumber) - Generates a random phone number
 * [`YAxUnit.TestData().UniqueString`](/api/YAxTestData#uniquestring) - Creates a string based on a new unique identifier
* Dates
 * [`YAxUnit.TestData().RandomDate`](/api/YAxTestData#randomdate) - Generates a random date within the specified range
 * [`YAxUnit.TestData().RandomTime`](/api/YAxTestData#randomtime) - Generates a random time
 * [`YAxUnit.TestData().RandomFutureDate`](/api/YAxTestData#randomfuturedate) - Generates a random date in the future (greater than the current one) with the ability to limit the maximum value.  
   Example: `RandomFutureDate(2, "hours")` - a date will be generated in the interval (CurrentDate, CurrentDate + 2 hours]
 * [`YAxUnit.TestData().RandomPastDate`](/api/YAxTestData#randompastdate) - Generates a random date in the past (less than the current one) with the ability to limit the minimum value.  
   Example: `RandomPastDate(2, "hours")` - a date will be generated in the interval [CurrentDate - 2 hours, CurrentDate)
 * [`YAxUnit.TestData().RandomDateAfter`](/api/YAxTestData#randomdateafter) - Generates a random date greater than the specified one with the ability to limit the maximum value.  
   Example: `RandomDateAfter(Date, 2, "hours")` - a date will be generated in the interval (Date, Date + 2 hours]
 * [`YAxUnit.TestData().RandomDateBefore`](/api/YAxTestData#randomdatebefore) - Generates a random date less than the specified one with the ability to limit the minimum value.  
   Example: `RandomDateBefore(Date, 2, "hours")` - a date will be generated in the interval [Date - 2 hours, Date)
* Boolean
 * [`YAxUnit.TestData().RandomBoolean`](/api/YAxTestData#randomboolean) - Returns a random boolean
* Getting a random value from a predefined list
 * [`YAxUnit.TestData().RandomValueFromList`](/api/YAxTestData#randomvaluefromlist) - Returns a random value from the specified list

   ```bsl
   PossibleValues = YAxCollections.ValueInArray(-1, 0, 1);
   Return YAxUnit.TestData().RandomValueFromList(PossibleValues);
   ```

 * [`YAxUnit.TestData().RandomEnumValue`](/api/YAxTestData#randomenumvalue) - Returns a random enum value
   Examples:

   ```bsl
   Price = YAxUnit.TestData().RandomEnumValue(Enums.PriceTypes); // The value can be obtained by specifying the manager
   Price = YAxUnit.TestData().RandomEnumValue("Enum.PriceTypes"); // Or the metadata object name (suitable for working on the client)
   ```

 * [`YAxUnit.TestData().RandomPredefinedValue`](/api/YAxTestData#randompredefinedvalue) - Returns a random predefined value
   Examples:

   ```bsl
   Price = YAxUnit.TestData().RandomPredefinedValue(Catalogs.PriceTypes); // The value can be obtained by specifying the manager
   Price = YAxUnit.TestData().RandomPredefinedValue("Catalog.PriceTypes"); // Or the metadata object name (suitable for working on the client)
   ```

* [`YAxUnit.TestData().Faker`](/api/YAxTestData#faker) - a plausible data generator. Generates random data based on dictionaries and is an implementation of [faker](https://github.com/faker-js/faker) for 1C.
 * [`YAxUnit.TestData().Faker().People`](/api/YAxFaker#people)
   * [`FullName`](/api/YAxFaker_People#fullname) - Generates a random full name
   * [`LastName`](/api/YAxFaker_People#lastname) - Generates a random last name
   * [`FirstName`](/api/YAxFaker_People#firstname) - Generates a random first name
   * [`MiddleName`](/api/YAxFaker_People#middlename) - Generates a random middle name
   * [`INN`](/api/YAxFaker_People#inn) - Generates a random INN
   * [`SNILS`](/api/YAxFaker_People#snils) - Generates a random SNILS
 * [`YAxUnit.TestData().Faker().Companies`](/api/YAxFaker#companies)
   * [`Name`](/api/YAxFaker_Companies#name) - Generates a random company name
   * [`INN`](/api/YAxFaker_Companies#inn) - Generates a random company INN
   * [`KPP`](/api/YAxFaker_Companies#kpp) - Generates a random company KPP
 * [`YAxUnit.TestData().Faker().Banks`](/api/YAxFaker#banks)
   * [`AccountNumber`](/api/YAxFaker_Banks#accountnumber) - Generates a random bank account number
   * [`BIC`](/api/YAxFaker_Banks#bic) - Generates a random valid bank BIC

### Methods for creating data in the infobase

#### Creating empty objects

Creating records in the database with minimal filling (name, code, number, date).  
Useful when you need a reference of a certain type but its filling does not matter.

* [`YAxUnit.TestData().CreateItem`](/api/YAxTestData#createitem) - Creates a new catalog or chart of characteristic types item

 ```bsl
 Product = YAxUnit.TestData().CreateItem(Catalogs.Products); // Based on the manager
 Product = YAxUnit.TestData().CreateItem("Catalogs.Products"); // Based on the manager name

 WriteParameters = YAxCommon.WriteParameters();
 WriteParameters.DataExchangeLoad = True;
 Product = YAxUnit.TestData().CreateItem("Catalogs.Products", , , WriteParameters); // Writing with DataExchange.Load = True
 ```

* [`YAxUnit.TestData().CreateDocument`](/api/YAxTestData#createdocument) - Creates a new document

 ```bsl
 Product = YAxUnit.TestData().CreateDocument(Documents.GoodsReceipt); // Based on the manager
 Product = YAxUnit.TestData().CreateDocument("Documents.GoodsReceipt"); // Based on the manager name
 ```

* [`YAxUnit.TestData().CreateFolder`](/api/YAxTestData#createfolder) - Creates a new catalog or chart of characteristic types folder

 ```bsl
 Product = YAxUnit.TestData().CreateFolder(Documents.GoodsReceipt); // Based on the manager
 Product = YAxUnit.TestData().CreateFolder("Documents.GoodsReceipt"); // Based on the manager name
 ```

* [`YAxUnit.TestData().Fake`](/api/YAxTestData#fake) - Creates a new object based on its type

 ```bsl
 Product = YAxUnit.TestData().Fake(Type("DocumentRef.GoodsReceipt"));
 Product = YAxUnit.TestData().Fake(New TypeDescription("DocumentRef.GoodsReceipt"));
 Product = YAxUnit.TestData().Fake(New TypeDescription("DocumentRef.GoodsReceipt, DocumentRef.GoodsIssue")); // A random type will be chosen
 ```

#### Object builder

[`YAxUnit.TestData().ObjectBuilder`](/api/YAxTestData#objectbuilder) - a tool that allows you to create an infobase object with the required attributes.
The builder allows:

* Filling the object in a more compact form
* It has write and post methods
* On error it wraps them in human-readable descriptions
* Killer feature - `Fake`, `FakeAttributes` and `FakeRequiredFields`. Sets randomly generated attribute values. This way the focus is on the attributes important for the test and "lines" are saved on generating unnecessary values
* It can create data on the client and [delete it at the end of the test](../test-data-deletion.md)

:::info Full description
A description of all methods and examples can be found in the [object builder description](./object-builder.md)
:::

```bsl
Builder = YAxUnit.TestData().ObjectBuilder("Documents.GoodsReceipt")
   .FakeAttributes("Supplier, Warehouse")
   .FakeRequiredFields()
   .TabularSection("Goods")

CommonData = New Structure("PriceType, Supplier", PurchasePrice, Builder.ObjectData().Supplier);

For Iter = 1 To 3 Do
   Builder.AddRow()
       .Fake("Product")
       .SetAttributes(CommonData)
       .Set("Price", YAxUnit.TestData().RandomPositiveNumber(9999, 2))
       .Set("Quantity", YAxUnit.TestData().RandomPositiveNumber(20))
       .Set("Amount", Builder.RowData().Price * Builder.RowData().Quantity)
EndDo;

Return Builder.Post();
```

#### Document movements builder

[`YAxUnit.TestData().MovementsBuilder`](/api/YAxTestData#movementsbuilder) - a tool that allows you to build the document movements required for the test.  
With it you can reduce data preparation time and simplify the logic of creating it.

The builder allows:

* Building object movements in a more compact form.
* On error it wraps them in more human-readable descriptions.
* Killer feature - `Fake`, `FakeAttributes` and `FakeRequiredFields`. Sets randomly generated attribute values.  
 This way the focus is on the attributes important for the test and "lines" are saved on generating unnecessary values.
* It can create data on the client and [delete it at the end of the test](../test-data-deletion.md).

:::info Full description
A description of all methods and examples can be found in the [movements builder description](./register-records-builder.md)
:::

```bsl title="Example of setting document movements"
// Creating an empty document, it will be used as the registrar
Document = YAxUnit.TestData().CreateDocument("Documents.PriceSetting");

// Building the required entries on the ProductPrices register
YAxUnit.TestData().MovementsBuilder(Document, "ProductPrices") // Initializing the builder
   .AddRow()                                       // Adding a record to the set
       .FakeAttributes("Product, PriceType")        // Filling with fake data
       .Set("Price", 0)                            // Setting the price
   .Write();                                        // Saving

// Creating additional data
Document = YAxUnit.TestData().CreateDocument("Documents.GoodsIssue");
Customer = YAxUnit.TestData().CreateItem("Catalogs.Counterparties");

// Initializing the builder
Builder = YAxUnit.TestData().MovementsBuilder(Document, "Sales");

// Filling the movements
For Iter = 1 To 10 Do
   Builder
       .AddRow()
       .Set("Customer", Customer)
       .FakeAttributes("Product, Amount");
EndDo;

// Saving the records to the database
Builder.Write();
```

### Loading data from templates

Working with templates is described in a separate [article](../load-from-templates.md)

### Working with files

* [`YAxUnit.TestData().NewFile`](/api/YAxTestData#newfile) - Creates a new file that will be deleted after the test
* [`YAxUnit.TestData().NewTempFileName`](/api/YAxTestData#newtempfilename) - Returns the name of a new file; this file will be deleted at the end of the test

### Creating XDTO

When testing data exchanges or integrations that use SOAP or XML, [`YAxUnit.TestData().XDTOObjectBuilder`](/api/YAxTestData#xdtoobjectbuilder) may be useful. This tool allows XDTO objects to be created and filled easily with automatic data generation support. It was created on the basis of the already proven [`YAxUnit.TestData().ObjectBuilder`](/api/YAxTestData#objectbuilder) and has a similar API.

#### Main capabilities

* Creating XDTO objects with automatic data generation
* Support of nested objects and collections
* Automatic filling of required fields
* Generation of random values taking the data type into account
* Support of primitive types, objects and enums

#### Builder methods

* `Set(AttributeName, Value)` - Sets the value of the specified object attribute
* `SetAttributes(AttributeValues)` - Sets object attribute values from a structure
* `Fake(AttributeName)` - Generates and sets a random value for an attribute taking its type into account:
 * For primitive types a random value is generated
 * For object types a new object is created
 * For collections a random number of random elements is generated
* `FakeAttributes(AttributeNames)` - Generates random values for a list of attributes
* `FakeRequiredFields()` - Fills all required fields with random values
* `FakeUnfilled()` - Fills all unfilled attributes with random values
* `FakeUnfilledExcept(ExcludedNames)` - Fills all unfilled attributes with random values except the specified ones
* `AddNew(AttributeName)` - Adds a new object to the collection. All subsequent attribute setting calls will refer to this added object
* `GoToOwner()` - Returns the filling context to the parent object. Used after the `AddNew` method to switch the filling context back to the parent object
* `ObjectData()` - Returns the created XDTO object

#### Supported data types

The builder supports the following XDTO data types:

* **Primitive types**:
 * `string` - generates a random string
 * `boolean` - generates a random boolean value
 * `integer` - generates a random integer
 * `decimal` - generates a random number with up to 3 decimal places
 * `time` - generates a random time
 * `date` - generates a random date (start of the day)
 * `dateTime` - generates a random date and time
* **Reference types**:
 * `AnyRef` - generates a unique string
 * `AnyDBRef` - generates a unique string
* **Enums**:
 * For types with enum facets a random value is chosen from the list of allowed ones

#### Usage examples

```bsl
// Example 1: Creating a simple object
Type = XDTOFactory.XMLType(Type("DocumentObject.Order"));
Object = YAxUnit.TestData().XDTOObjectBuilder(Type.TypeName, Type.NamespaceURI)
   .Set("Number", "TES-000001")
   .Set("Date", CurrentDate())
   .FakeRequiredFields()
   .ObjectData();

// Example 2: Working with collections
Object = YAxUnit.TestData().XDTOObjectBuilder(Type.TypeName, Type.NamespaceURI)
   .FakeRequiredFields()
   // Adding the first goods row
   .AddNew("Goods")
       .Set("Quantity", 10)
       .FakeAttributes("Product, Price")
       .GoToOwner() // Returning to the main object to add the next row
   // Adding the second goods row
   .AddNew("Goods")
       .Set("Quantity", 20)
       .FakeAttributes("Product, Price")
   .ObjectData();

// Example 3: Using a structure to set values
Attributes = New Structure;
Attributes.Insert("Number", "TES-000001");
Attributes.Insert("Date", CurrentDate());

Object = YAxUnit.TestData().XDTOObjectBuilder(Type.TypeName, Type.NamespaceURI)
   .SetAttributes(Attributes)
   .FakeUnfilled()
   .ObjectData();
```

## Examples

### Generating a fake document

```bsl
#If Server Then
   Builder = YAxUnit.TestData().ObjectBuilder(Documents.GoodsReceipt);
#Else
   Builder = YAxUnit.TestData().ObjectBuilder("Documents.GoodsReceipt");
#EndIf

   Builder
       .FakeAttributes("Supplier, Warehouse, Currency")
       .Set("Organization", YAxUnit.TestData().ObjectBuilder("Catalogs.Organizations").Set("SomeAccountingFlag", True))
       .TabularSection("Goods");
   
   For Iter1 = 1 To YAxUnit.TestData().RandomNumber(1, 5) Do
       Builder.AddRow()
           .Fake("Product")
           .Set("Price", YAxUnit.TestData().RandomPositiveNumber(9999, 2))
           .Set("Quantity", YAxUnit.TestData().RandomPositiveNumber(20))
           .Set("Amount", Builder.RowData().Price * Builder.RowData().Quantity)
   EndDo;

   Ref = Builder.Post();
```

### Generating arbitrary fake data

```bsl
Function ServerDescription(Val Identifier = Undefined) Export
   
   Description = BaseObjectDescription(Identifier, "SRV");
   
   Description.Insert("Address", YAxTestData.RandomIPAddress());
   Description.Insert("CoreFrequency", YAxTestData.RandomPositiveNumber(4, 3));
   Description.Insert("CoreCount", YAxTestData.RandomPositiveNumber(10));
   Description.Insert("ThreadCount", Description.CoreCount * 2);
   Description.Insert("ProcessorPerformance", Description.CoreFrequency * Description.CoreCount);
   Description.Insert("MemorySize", YAxTestData.RandomPositiveNumber(1024, 3));
   Description.Insert("Disks", New Array());
   Description.Insert("Cluster");
   
   For Iter = 1 To YAxTestData.RandomNumber(1, 3) Do
       Description.Disks.Add(DiskDescription());
   EndDo;
   
   Return Description;
   
EndFunction

Function VirtualMachineCreationRequestDescription() Export
   
   Description = New Structure();
   
   Description.Insert("Name",              "req-" + YAxTestData.RandomString());
   Description.Insert("AddedDate",         GetMoscowTime());
   Description.Insert("RentEndDate",       AddToDate(GetMoscowTime(), "DAY", 2));
   Description.Insert("Address",           YAxTestData.RandomIPAddress());
   
   Description.Insert("Project",           Project());
   Description.Insert("Maintainer",        SessionParameters.Employee);
   
   Description.Insert("CPUCount",          YAxTestData.RandomNumber(1, 4));
   Description.Insert("MemoryCount",       YAxTestData.RandomNumber(1, 16));
   Description.Insert("DiskCount",         YAxTestData.RandomNumber(1, 16));
   Description.Insert("OperatingSystem",    YAxTestData.CreateItem(Catalogs.OperatingSystems));
   
   Description.Insert("RuntimeEnvironment", "");
   Description.Insert("Purpose",            YAxTestData.CreateItem(Catalogs.VirtualMachinePurposes));
   Description.Insert("EnvironmentType",    Catalogs.InformationEnvironmentTypes.BETA);
   Description.Insert("ServiceCode",        YAxTestData.RandomString(1));
   
   Return Description;
   
EndFunction

Function NewDockerImage(Version, ByDefault = True) Export
   
   Data = New Structure("Address, PlatformVersion, PlatformType, UseByDefault");
   Data.Address = "gitlab.ru/orais/ci_cd/1cws-apache24:" + Version;
   Data.PlatformVersion = Version;
   Data.PlatformType = Enums.DataSourceConnectionTypes.OneCEnterprise83ServerConnection;
   Data.UseByDefault = ByDefault;
   
   Return YAxTestData.CreateItem(Catalogs.DockerImages, Version, Data);
   
EndFunction
```

### Usage examples

```bsl
// Generating random numbers
Number = YAxUnit.TestData().RandomNumber(1, 100); // Random number from 1 to 100
PositiveNumber = YAxUnit.TestData().RandomPositiveNumber(100); // Random positive number up to 100
NegativeNumber = YAxUnit.TestData().RandomNegativeNumber(-100); // Random negative number up to -100

// Generating identifiers
UniqueId = YAxUnit.TestData().Fake(Type("UUID")); // A new unique identifier
StringId = YAxUnit.TestData().RandomIdentifier(10, "ID_"); // Random string identifier 10 characters long with the "ID_" prefix

// Using it in the object builder
Builder = YAxUnit.TestData().ObjectBuilder("Catalogs.Products")
   .Set("Name", "Product " + YAxUnit.TestData().RandomString())
   .Set("Identifier", YAxUnit.TestData().Fake(Type("UUID")))
   .Write();
```
