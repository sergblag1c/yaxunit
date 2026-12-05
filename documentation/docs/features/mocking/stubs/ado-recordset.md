---
tags: [Getting started, Mocking, Stubs]
title: ADO.RecordSet
---

# Testing direct DBMS queries. `ADO.RecordSet`

When testing direct DBMS queries there is often a need to emulate working with the `ADO.RecordSet` object. This object is used to read data from SQL query results, but using it directly in tests is difficult because there is no way to create and configure it programmatically. To solve this problem a stub was developed that imitates the `ADO.RecordSet` interface and simplifies testing.

To simplify testing a stub `ADO.RecordSet` was developed that implements the interface of this object and provides methods for configuring data. The stub is included in the YAxUnit library and is available via the [`YAxUnit.TestData().ADORecordSet`](/api/YAxTestData#adorecordset) method.

## Stub capabilities

The stub for `ADO.RecordSet` provides the following capabilities:

### Implementation of `ADO.RecordSet` properties and methods

- **Properties:**
 - `EOF` - end-of-data flag.
 - `BOF` - beginning-of-data flag.
 - `AbsolutePosition` - current cursor position.
 - `RecordCount` - number of records in the data set.
 - `Fields` - collection of fields (columns).

- **Methods:**
 - `MoveFirst()` - moves the cursor to the first record.
 - `MoveNext()` - moves the cursor to the next record.
 - `Close()` - closes the data set.
 - `Fields()` - gets a field value by name.
 - `EOF()` - checks whether the end of the data set has been reached.
 - `BOF()` - checks whether the cursor is at the beginning of the data set.

### Setup methods

The stub also provides setup methods implemented as fluent expressions (fluent API), which makes the process of configuring data more convenient and readable.

- **Creating the stub:**
 - `YAxUnit.TestData().ADORecordSet()` - takes information about the columns (names and data types).

- **Adding data:**
 - `Add()` - adds a new row of values to the data set.

## Example of using the stub

An example of using the stub to test code that works with `ADO.RecordSet`:

```bsl
Procedure TestADORecordSet()
   // Create an ADO.RecordSet stub with two columns: "ID" and "Name"
   Stub = YAxUnit.TestData().ADORecordSet("ID", "Name");

   // Add data to the stub
   Stub.Add(1, "Item 1")
           .Add(2, "Item 2")
           .Add(3, "Item 3");

   // Move to the first record
   Stub.MoveFirst();

   // Check the field values
   YAxUnit.ExpectThat(Stub.Fields("ID")).Equal(1);
   YAxUnit.ExpectThat(Stub.Fields("Name")).Equal("Item 1");

   // Move to the next record
   Stub.MoveNext();

   // Check the field values
   YAxUnit.ExpectThat(Stub.Fields("ID")).Equal(2);
   YAxUnit.ExpectThat(Stub.Fields("Name")).Equal("Item 2");

   // Check the number of records
   YAxUnit.ExpectThat(Stub.RecordCount).Equal(3);
EndProcedure
```

## Conclusion

Using the stub for `ADO.RecordSet` significantly simplifies the process of testing code that works with direct DBMS queries. Thanks to the capabilities provided by the YAxUnit library, you can now easily configure data and emulate the `ADO.RecordSet` behavior without resorting to complex and cumbersome solutions. This makes the development and testing process more flexible and efficient.
