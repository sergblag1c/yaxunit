---
tags: [Getting started, Mocking, Stubs]
title: IntegrationServiceMessage
toc_max_heading_level: 4
---

# Testing integrations using 1C:Bus. `IntegrationServiceMessage`

When testing integrations using 1C:Bus there is often a need to test the assembly and disassembly of integration service messages. However, the `IntegrationServiceMessage` object has no constructor, which makes creating and configuring it in tests difficult. To solve this problem a stub was developed that imitates the `IntegrationServiceMessage` interface and simplifies testing.

## Stub capabilities

To simplify testing a stub `IntegrationServiceMessage` was developed that implements the interface of this object and provides methods for configuring data. The stub is included in the YAxUnit library and is available via the [`YAxUnit.TestData().IntegrationServiceMessage`](/api/YAxTestData#integrationservicemessage) method.

The stub for `IntegrationServiceMessage` provides the following capabilities:

### Implementation of `IntegrationServiceMessage` properties and methods

- **Properties:**
 - `SendDate` - message sending date.
 - `ExpirationDate` - message expiration date.
 - `Id` - unique message identifier.
 - `RequestMessageId` - identifier of the request message.
 - `SenderCode` - sender code of the message.
 - `RecipientCode` - recipient code of the message.
 - `Parameters` - message parameters.
 - `BodySize` - size of the message body.

- **Methods:**
 - `GetBodyAsStream()` - getting the message body as a stream.

### Setup methods

The stub also provides setup methods implemented as fluent expressions (fluent API), which makes the process of configuring data more convenient and readable.

#### Setting the message body

**`SetBodyAsBinaryData(BinaryData)`**

- **Description:** Sets the message body as binary data.
- **Parameters:**
 - `BinaryData` - the binary data to be used as the message body.
- **Return value:** The `IntegrationServiceMessage` stub.

**`SetBodyAsString(String)`**

- **Description:** Sets the message body as a string. When the body is requested in another format (for example, as a stream or binary data), automatic conversion is performed.
- **Parameters:**
 - `String` - the string to be used as the message body.
- **Return value:** The `IntegrationServiceMessage` stub.

**`SetBodyAsStringJSON(Data)`**

- **Description:** Sets the message body as a JSON string. The passed object is automatically serialized into a JSON string.
- **Parameters:**
 - `Data` - an arbitrary object to be serialized into JSON and used as the message body.
- **Return value:** The `IntegrationServiceMessage` stub.

#### Setting message properties

**`AddParameter(ParameterName, Value)`**

- **Description:** Adds a parameter to the message.
- **Parameters:**
 - `ParameterName` - string, the parameter name.
 - `Value` - string, the parameter value.
- **Return value:** The `IntegrationServiceMessage` stub.

**`SendDate(Value)`**

- **Description:** Sets the message sending date.
- **Parameters:**
 - `Value` - date, the message sending date.
- **Return value:** The `IntegrationServiceMessage` stub.

**`ExpirationDate(Value)`**

- **Description:** Sets the message expiration date.
- **Parameters:**
 - `Value` - date, the message expiration date.
- **Return value:** The `IntegrationServiceMessage` stub.

**`Id(Value)`**

- **Description:** Sets the unique message identifier.
- **Parameters:**
 - `Value` - unique identifier.
- **Return value:** The `IntegrationServiceMessage` stub.

**`RequestMessageId(Value)`**

- **Description:** Sets the identifier of the request message.
- **Parameters:**
 - `Value` - unique identifier.
- **Return value:** The `IntegrationServiceMessage` stub.

**`SenderCode(Value)`**

- **Description:** Sets the sender code of the message.
- **Parameters:**
 - `Value` - string, the sender code.
- **Return value:** The `IntegrationServiceMessage` stub.

**`RecipientCode(Value)`**

- **Description:** Sets the recipient code of the message.
- **Parameters:**
 - `Value` - string, the recipient code.
- **Return value:** The `IntegrationServiceMessage` stub.

**`BodySize(Value)`**

- **Description:** Sets the size of the message body.
- **Parameters:**
 - `Value` - number, the size of the message body.
- **Return value:** The `IntegrationServiceMessage` stub.

## Example of using the stub

An example of using the stub to test code that works with `IntegrationServiceMessage`:

```bsl
Procedure ConfigureMessage()
   // Create the stub
   Stub = YAxUnit.TestData().IntegrationServiceMessage();

   // Configure the properties and the message body
   Stub.Id("12345")
           .SenderCode("Sender1")
           .RecipientCode("Receiver1")
           .SendDate("2023-10-01T12:00:00")
           .ExpirationDate("2023-10-02T12:00:00")
           .AddParameter("Param1", "Value1")
           .SetBodyAsStringJSON(New Structure("key", "value"));

   // Check the result
   YAxUnit.ExpectThat(Stub)
       .Property("Id").Equal("12345")
       .Property("SenderCode").Equal("Sender1")
       .Property("Parameters.Param1").Equal("Value1")
   ;
   YAxUnit.ExpectThat(StringFromStream(Stub.GetBodyAsStream()))
       .Equal("{\"key\":\"value\"}");
EndProcedure
```

## Conclusion

Using the stub for `IntegrationServiceMessage` significantly simplifies the process of testing code that works with integration service messages. Thanks to the capabilities provided by the YAxUnit library, you can now easily configure data and emulate the `IntegrationServiceMessage` behavior without resorting to complex and cumbersome solutions. This makes the development and testing process more flexible and efficient.
