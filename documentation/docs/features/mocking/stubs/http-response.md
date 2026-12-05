---
tags: [Getting started, Mocking, Stubs]
title: HTTPResponse
---

# Testing requests to external services. `HTTPResponse`

When testing HTTP requests you need a mock to emulate the `HTTPResponse` object.

For such cases [`YAxUnit.TestData().HTTPResponse`](/api/YAxTestData#httpresponse) has been added, implementing the `HTTPResponse` interface.

## Properties

* `Headers`
* `StatusCode`

## Methods

* `GetBodyFileName()`
* `GetBodyAsBinaryData()`
* `GetBodyAsStream()`
* `GetBodyAsString()`

## Setup

Setup methods implemented as [fluent expressions](/docs/getting-started/fluent-api.md)

* `WriteBodyToFile()` - Writes the body to a file, sets the body and the file name for reading the body
* `AddHeaders()` - Adds headers
* `AddHeader()` - Adds a header
* `SetBodyFileName()` - Sets the file name for reading the body
* `SetStatusCode()` - Sets the status code
* `SetBody()` - Sets the body from a string or binary data
