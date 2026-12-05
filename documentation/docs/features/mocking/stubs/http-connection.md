---
tags: [Getting started, Mocking, Stubs]
title: HTTPConnection
---

# Testing requests to external services. `HTTPConnection`

In some cases, when testing HTTP requests you need a mock to emulate the `HTTPConnection` object.

For such cases [`YAxUnit.TestData().HTTPConnection`](/api/YAxTestData#httpconnection) has been added, implementing the `HTTPConnection` interface.

## Properties

* `SecureConnection`
* `UseOSAuthentication`
* `Password`
* `User`
* `Port`
* `Proxy`
* `Host`
* `Timeout`

## Methods

* `CallHTTPMethod()`
* `Put()`
* `Patch()`
* `Post()`
* `Get()`
* `Head()`
* `Delete()`

## Setup

Setup methods implemented as [fluent expressions](/docs/getting-started/fluent-api.md)

* `ThrowException()` - Specifies that an exception must be thrown when the HTTP request is executed
* `SetHTTPResponse()` - Sets the returned [HTTP response](http-response.md)
* `SetSecureConnection()` - Sets the secure connection
* `SetOSAuthentication()` - Sets the use of OS authentication
* `SetPassword()` - Sets the password for authentication
* `SetUser()` - Sets the user for authentication
* `SetPort()` - Sets the connection port
* `SetProxy()` - Sets the connection proxy
* `SetServer()` - Sets the server address
* `SetTimeout()` - Sets the connection timeout
* `DefaultConstructor()` - Default constructor
