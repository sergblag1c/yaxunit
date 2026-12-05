---
tags: [Getting started, Mocking, Stubs]
title: HTTPServiceRequest
---

# Testing HTTP services. `HTTPServiceRequest`

Testing HTTP services in 1C can be quite a difficult task. The main difficulties are related to the inability to call HTTP services programmatically and to create an `HTTPServiceRequest` object from 1C code. In this article we will look at how to work around these problems and simplify HTTP service testing using stubs and the YAxUnit library.

## Problems of testing HTTP services

When testing HTTP services in 1C developers face two key problems:

1. **No way to call HTTP services programmatically.**  
  1C has no built-in means to call HTTP services directly from code, which makes testing difficult and requires additional effort.

2. **No way to create and configure an `HTTPServiceRequest` object.**  
  The `HTTPServiceRequest` object cannot be created and configured from 1C code, which complicates testing services that use this object.

These problems lead to the need either to publish the solution on a web server or to change the service code so that it accepts structures instead of the `HTTPServiceRequest` object. However, such approaches are not always convenient and require additional effort.

### Solving the problem of programmatic service calls

To solve the problem of programmatic HTTP service calls it is recommended to move the request handling logic into a common module. This allows testing the service methods independently of its implementation.

An example of moving the logic into a common module:

```bsl
Function PathToProductGET(Request)
   Return HTTPServiceProducts.PathToProductGET(Request);
EndFunction

Function PathToProductDELETE(Request)
   Return HTTPServiceProducts.PathToProductDELETE(Request);
EndFunction
```

Now the service methods can be called from tests, passing stubs instead of real objects.

### The problem of using `HTTPServiceRequest`

Initially, when testing HTTP services that accept an `HTTPServiceRequest` object as input, developers faced the problem of being unable to create and configure this object from 1C code. Several of the first tests were implemented using structures, which, however, was not always convenient and required additional effort to maintain the tests.

To emulate the `HTTPServiceRequest` object you can use the `HTTPRequest` object, which implements methods for working with the request body. However, this approach also has limitations.

## Stub capabilities

To simplify the testing process the idea arose to create a stub that imitates the `HTTPServiceRequest` object and implements its interface. This stub can be configured from tests, which greatly simplifies the process of testing HTTP services.

The stub for `HTTPServiceRequest`, implemented in the YAxUnit library ([`YAxUnit.TestData().HTTPServiceRequest`](/api/YAxTestData#httpservicerequest)), provides the following capabilities:

### Implementation of `HTTPServiceRequest` methods and properties

- **Properties:**
 - `HTTPMethod`
 - `BaseURL`
 - `Headers`
 - `RelativeURL`
 - `URLParameters`
 - `QueryOptions`

- **Methods:**
 - `GetBodyAsBinaryData()`
 - `GetBodyAsStream()`
 - `GetBodyAsString()`

### Setup methods

The stub also provides setup methods implemented as fluent expressions (fluent API), which makes the setup process more convenient and readable.

- **Setting the request body:**
 - `SetBodyAsBinaryData()`
 - `SetBodyAsString()`
 - `SetBodyAsStringJSON()`

- **Property setting methods:**
 - `AddHeader()`
 - `AddQueryParameter()`
 - `AddURLParameter()`
 - `Method()`
 - `BaseURL()`
 - `RelativeURL()`

## Example of using the stub

An example of using the stub to test an HTTP service:

```bsl
Procedure TestHTTPService()
   // Create an HTTPServiceRequest stub
   Request = YAxUnit.TestData().HTTPServiceRequest();

   // Configure the stub
   Request.Method("POST")
         .BaseURL("http://example.com")
         .RelativeURL("/api/v1/resource")
         .AddHeader("Content-Type", "application/json")
         .SetBodyAsStringJSON(New Structure("key", "value"));

   // Call the tested service
   Result = MyHTTPService.HandleRequest(Request);

   // Check the result
   YAxUnit.ExpectThat(Result.GetBodyAsString()).Equal("{\"status\":\"success\"}");
EndProcedure
```

## Conclusion

Using stubs for `HTTPServiceRequest` significantly simplifies the process of testing HTTP services in 1C. Thanks to the capabilities provided by the YAxUnit library, you can now easily configure and test HTTP services without additional changes to the code or publishing on a web server. This makes the development and testing process more flexible and efficient.
