---
sidebar_label: Guide
sidebar_position: 1
---

# YAxUnit capabilities

```mermaid
mindmap
 t((Test))
   (Registration)
     Registration and execution context
     Configuration
       Call parameters
       Event handlers
       Data cleanup
   (Mocking)
     Configuration methods
     HTTP request
     ADO.RecordSet
   (Infobase data creation)
     Object builder
     Creating dummies
     Loading from a template
   (Data generation)
     Random data generation
     Plausible data generation
   (Verification)
     Base assertions
     Infobase data assertions
     Call statistics verification
     Predicates
   (Reports)
     JUnit
     Allure
   (Conveniences)
     EDT plugin
     Test configuration/run form
     Fluent expressions
```

YAxUnit provides a relatively rich set of tools to help developers write tests.

## Registering and configuring test execution

[Description](test-registration.md), [API](/api/YAxTests)

Creating tests starts with registering them in the engine; you have to tell the engine which tests exist, how to run them and with which parameters.

For this a mandatory predefined exported method `ExecutableScenarios` is used

```bsl
Procedure ExecutableScenarios() Export
   
   YAxTests.Add...

EndProcedure
```

See the [description](test-registration.md) for details.

## Implementing tests

Most of the YAxUnit programmatic interface methods are collected in the [YAxUnit](/api/YAxUnit) module. This module is the entry point to the API used in tests; it provides access to other engine modules:

* [`YAxUnit.TestData()`](/api/YAxTestData) - Returns the module for working with [test data](test-data/)
* [`YAxUnit.ExpectThat()`](/api/YAxAssertions) - Returns the module for working with [assertions](assertions/assertions-base.md)
* [`YAxUnit.ExpectThatDatabaseTable()`](/api/YAxAssertionsInfobase)  - Returns the module for working with [assertions for checking infobase objects](assertions/assertions-db.md)
* [`YAxUnit.Context()`](/api/YAxTestContext)  - Returns the module for working with the [context](context.md)
* [`YAxUnit.Predicate()`](/api/YAxPredicates)  - Returns the [predicate](predicates.md) builder
* [`YAxUnit.Variants()`](/api/YAxUnit#variants)  - Returns the builder of test run variants.

### Creating test data

[Description](test-data/), [API](/api/YAxTestData)

Almost all tests rely on data, be it call parameters or infobase records. You will have to create this data.  
I strongly recommend creating data programmatically, not by loading from templates or manually, but by generating it programmatically. You can read about the reasons in the [article](test-data/) about test data

The engine provides various tools for creating data:

* [`YAxUnit.TestData().ObjectBuilder`](/api/YAxTestData#objectbuilder), with which you can create an infobase object with the required attributes.
* Creating dummies - primitive objects with minimal filling.
 * [`YAxUnit.TestData().CreateItem`](/api/YAxTestData#createitem)
 * [`YAxUnit.TestData().CreateDocument`](/api/YAxTestData#createdocument)
 * [`YAxUnit.TestData().CreateGroup`](/api/YAxTestData#creategroup)
* Loading from a template is possible. You can create all the necessary data by [loading it from a template](test-data/load-from-templates.md)
* Working with temporary files.
* [YAxFaker](/api/YAxFaker), for generating plausible data.
* Random value generation.
* [`YAxUnit.TestData().XDTOObjectBuilder`](/api/YAxTestData#xdtoobjectbuilder), with which you can create an XDTO object.

### Mocking

[Description](mocking), [API](/api/Mockito)

When testing it is useful to minimize the "external" impact on the tested functionality. For example, do not use an external http service but emulate interaction with it, or return a predefined result instead of executing a database query, or pass a structure instead of a document as a parameter.  
That is, replace some object with a decoy, a simplified version of it.

* [`Mockito`](mocking/mockito/mockito.md) allows you to configure/change the behavior of the required configuration methods
 * [`Return`](/api/MockitoLearning#return) the required result for specific parameters.
 * [`ThrowException`](/api/MockitoLearning#throwexception) at the right moment.
 * [`Skip`](/api/MockitoLearning#skip) the method (do not execute it).
 * Just [`Observe`](/api/MockitoLearning#observe) the method (collect call statistics).
 * The conditions under which certain actions are triggered are configured by the [`When`](/api/MockitoLearning#when) method
* [`YAxUnit.TestData().HTTPServiceRequest()`](/api/YAxTestData#httpservicerequest) allows you to configure and emulate an incoming http service request.
 If the request handling logic is moved into a separate common module, you can easily test your service with it without using a web server.
* [`YAxUnit.TestData().ADORecordSet()`](/api/YAxTestData#adorecordset) allows you to test "direct" SQL queries.

### Verifying expectations

[Description](assertions/)

* Checking the result of a function. To check variables (method results) [base assertions](assertions/assertions-base) are implemented; you can see the list of capabilities in the [generated API description](/api/YAxAssertions).
* If a method must change data in the infobase, these changes can be checked with [infobase assertions](assertions/assertions-db), [API description of the assertions](/api/YAxAssertionsInfobase).
* In some cases you need to analyze which methods were called and with which parameters. The [call statistics verification](/api/MockitoVerifications#calls) collected by [Mockito](mocking) will help here

### Helper methods

* Changing data in the database
 * [`YAxUnit.TestData().SetAttributeValue`](/api/YAxTestData#setattributevalue)
 * [`YAxUnit.TestData().SetAttributeValues`](/api/YAxTestData#setattributevalues)
* [Predicates](predicates.md)
* [Getting data from the database and working with queries](auxiliary-modules/queries.md)
* Call variants. To increase the coverage of a method by a test you can build sets (variants) of method call parameters. To simplify working with them you can use the [`YAxUnit.Variants()`](/api/YAxUnit#variants) method
* [`YAxUnit.Skip`](/api/YAxUnit#skip)
* [`YAxUnit.Fail`](/api/YAxUnit#fail) - Fails the test explicitly with the ability to specify a message and values for comparison
* [`YAxUnit.Sleep`](/api/YAxUnit#sleep)
* [`YAxUnit.ConsoleOutput`](/api/YAxUnit#consoleoutput)

## Examples

If you have difficulties writing tests you can always

* Look at the [engine test](https://github.com/bia-technologies/yaxunit/tree/develop/tests/src/CommonModules) examples
* Tests of other open projects
 * [bellerage-ssl](https://github.com/Bellerage-IT/bellerage-ssl/tree/master/src/cfe/yaxunit/src/CommonModules)
