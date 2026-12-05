---
tags: [Test data, Code generation]
sidebar_position: 3
---

# Test data code generator

The **Test data code generator** data processor allows you to automatically generate 1C language code for creating test objects based on existing data in the infobase.

:::note
Created following the community data processors ["Code generator"](./object-builder-generator.md) and "Test data creation assistant"
:::

## Purpose

Code generation solves the following tasks:

* **Quick test data creation** - automatically generates code for creating objects with all attributes and tabular sections filled
* **Solving the "blank page" problem** - helps you start working with tests by generating basic code that can be refined
* **Creating related objects** - automatically determines dependencies between objects and generates code in the correct order
* **Reusing references** - creates variables for objects that are used several times

## Data processor interface

The data processor consists of two main parts:

![General view of the code generator form](./images/code-generation-form.png)

### The "Data" page

This page displays a table of objects for which code can be generated:

* **Mark** - a checkbox to select the objects to be included in the generation
* **Value** - a reference to an object (catalog, document and so on)

The standard commands are available for working with the table:
* Adding new objects via the **Add** button or the **Pick** command
* Setting/clearing all checkboxes
* Moving rows up/down to change the generation order

![The "Data" page](./images/code-generation-data-page.png)

### The "Settings" page

The settings allow you to control the code generation process:

#### Attribute setting mode

Determines how reference values in object attributes will be handled:

* **Auto** - automatic mode. For the types listed in `CodeGenerationSettings.ConstantData`, a database search is performed; for the rest, new objects are created
* **Search** - existing data in the database is used. A search is performed by number (for documents), by code or by name (for catalogs)
* **Create** - programmatically created data is used. All reference values will be created via the YAxUnit builders

:::info
The **Auto** mode is available only if the `CodeGenerationSettings` module exists in the configuration.
:::

#### Skip empty values

If set, attributes with empty values will not be included in the generated code. This allows you to get cleaner code without unnecessary default value assignments.

#### Variable naming format

Determines how variable names will be built for objects used several times:

* **Based on type** - the name is built from the object type. For example, for `Catalog.Products.Universal teleport` the name will be `Products`
* **Based on presentation** - the name is built from the object presentation. For example, `UniversalTeleport`. If the presentation starts with a digit, the `_` character is added
* **Based on type and presentation** - a combination of type and presentation. For example, `ProductsUniversalTeleport`

:::tip
If a variable with such a name already exists, a numeric suffix is added automatically: `Products`, `Products2`, `Products3` and so on.
:::

#### Ignore initialization code by types

If set, the settings from `CodeGenerationSettings.InitializationCodeByTypes` are ignored. This allows using the standard generation logic instead of the custom settings.

:::info
This setting is available only if the [`CodeGenerationSettings`](#configuring-via-the-codegenerationsettings-module) module exists in the configuration.
:::

![The "Settings" page](./images/code-generation-settings-page.png)

### The "Result" field

The right part of the form displays the generated code. The code can be copied to the clipboard and used in tests.

![The "Result" field with the generated code](./images/code-generation-result.png)

## Work process

1. Open the **Test data code generator** data processor
2. On the **Data** page add the objects for which code needs to be generated:
  * Click the **Add** button and select an object
  * Or use the **Pick** command to select several objects
3. Check the objects that should be included in the generation
4. On the **Settings** page choose the required generation parameters
5. Click the **Generate text** button
6. Copy the generated code from the **Result** field and use it in tests

## Usage example

Suppose you need to create a counterparty with contact information. Instead of manually writing code to fill all the attributes:

1. Add to the table a reference to an existing counterparty with filled contact information
2. Check it
3. Configure the generation parameters
4. Generate the code
5. Get the ready code that can be copied into the test and refined if necessary

## Generation specifics

### Automatic order detection

The generator automatically determines the order of object creation based on dependencies. Objects that other objects depend on are created first.

### Reference reuse

If the same object is used in several places (for example, the same counterparty in different documents), the generator will create a variable for this object and use it everywhere.

### Handling tabular sections

Code for filling all tabular sections of objects with all row attributes is generated automatically.

## Configuring via the CodeGenerationSettings module

For advanced configuration of the code generation behavior you need to

1. Create a **server** common module `CodeGenerationSettings` in the extension with tests (not necessarily in the yaxunit extension).
2. Create a **subsystem** `Tests_YAxPluggableModules` and a **child** `CodeGeneration` in the extension with tests.
3. Add the `CodeGenerationSettings` module to the `CodeGeneration` subsystem.

  ![Module configuration](images/code-generation-settings-module.png)

4. Implement the following exported functions in it.

### InitializationCodeByTypes()

Returns a map of data types and the code for their initialization. Allows you to specify special object creation code for certain types instead of the standard generation.

**Example:**

```bsl
Function InitializationCodeByTypes() Export
   
   InitializationCode = New Map;
   InitializationCode.Insert(
       Type("CatalogRef.CounterpartyBankAccounts"), 
       "TestData.CounterpartyAccount(\"%1\", Counterparty)"
   );
   
   Return InitializationCode;
   
EndFunction
```

### ValueRetrievalExpression(Value, ValueType)

Allows you to specify a special expression for retrieving a value of a certain type.

**Example:**

```bsl
Function ValueRetrievalExpression(Value, ValueType) Export
   
   If ValueType = Type("CatalogRef.Organizations") Then
       Return "TestData.TestOrganization()";
   EndIf;
   
EndFunction
```

### ConstantData()

Returns a map of data types and the ways to search them for the system constant data. Used in the **Auto** mode to determine which objects should be searched in the database and which should be created.

**Example:**

```bsl
Function ConstantData() Export
   
   ConstantData = New Map;
   ConstantData.Insert(Type("CatalogRef.Currencies"), "Code");
   
   Return ConstantData;
   
EndFunction
```

### VariableSortOrder()

Returns the order in which variables are sorted in the generated code, allowing you to put the most important objects first.
