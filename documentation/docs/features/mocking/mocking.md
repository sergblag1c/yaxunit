---
tags: [Getting started, Mocking]
sidebar_position: 3
---

# Mocking

## Introduction

Mocking is a powerful approach used in software development to isolate the components under test and manage their dependencies. Instead of working with real objects, which can be difficult to set up or require external resources, developers use mocks - special "doubles" imitating the behavior of real objects. This simplifies the testing process and makes it more predictable and independent of external factors.

Mocking can be applied at different levels: from replacing external services (for example, mail servers or databases) to creating simplified objects (for example, "dummies" or stubs) to pass into the tested methods. For example, instead of a real SMTP server you can use a lightweight analog, and instead of an industrial DBMS - an embedded database such as SQLite or H2. This not only speeds up the testing process but also reduces the cost of maintaining the test environment.

In this article we will look at the basic principles of mocking, its advantages and limitations, as well as practical examples of using mocks in various testing scenarios.

## Applicability examples

Here are some examples of where mocking can be applied in 1C:

### 1. Testing integrations with external systems

In 1C it is often necessary to interact with external services such as REST/SOAP APIs, mail servers or electronic document management systems. Instead of real calls to external services you can use mocks to imitate their behavior.

**Example:**

Instead of a real call to a third-party service API (for example, getting currency rates) you can create a mock that returns pre-prepared data. This allows testing the data processing logic without depending on the availability of the external service.

```bsl
// When the dollar rate is requested, returns 27
Mockito.Train(CurrencyRateProvider)
 .When(CurrencyRateProvider.GetRate(840))
   .ThenReturn(27)
 .Run();
```

### 2. Testing work with the database

In 1C it is often necessary to test logic that interacts with the database. Instead of using real data from the database you can use mocks to imitate the data.

**Example:**

Instead of executing database queries you can create a mock that returns fictitious data. For example, to test a data processor that works with "Sales" documents, you can create a mock returning a pre-prepared set of documents.

```bsl
Sales1 = TestSalesData(Counterparty1, 1000); // Returns a structure with a set of sales attributes
Sales2 = TestSalesData(Counterparty2, 2000); // Returns a structure with a set of sales attributes

DataProcessor.ProcessSales(YAxCollections.ValueToArray(Sales1, Sales2));
```

### 3. Testing complex business logic

Complex business logic that depends on many factors is not uncommon. Mocking allows you to isolate the tested logic from dependencies.

Example:

When testing discount calculation for customers you can create a mock that returns fictitious customer data (for example, customer category, purchase history). This allows checking the correctness of discount calculation without having to create real data in the database.

```bsl
CustomerData = New Structure("Category, PurchaseHistory", "VIP", New Array);
CustomerData.PurchaseHistory.Add(New Structure("Date, Amount", '311212000', 2500));
CustomerData.PurchaseHistory.Add(New Structure("Date, Amount", '01012001', 12500));

Mockito.Train(DiscountCalculation)
 .When("CustomerData")
   .ThenReturn(CustomerData)
 .Run();
```

Mocking in 1C allows you to simplify testing, isolate the components under test and make the testing process **more predictable**. It is especially useful when working with external systems, databases, complex business logic and hardware. Using mocks helps you focus on the tested logic while minimizing the influence of external factors.

:::tip In short
Mocking is an approach in which real objects are replaced with their **fictitious doubles**, such as structures, value tables, configuration objects created in memory, or dedicated emulator data processors.
This allows you to isolate the tested code, simplifies checking various scenarios and reduces dependence on external resources, making the testing process more flexible and predictable.
:::

In reality using mocks involves some difficulties. They are easy to apply when dependencies are passed into a method explicitly, for example through parameters. However, if an object is created inside a method, injecting a mock may require additional effort, such as refactoring the code or using dedicated tools.

## Mockito

To solve this problem, as well as to simplify working with mocks and unify the testing approach, the **[Mockito](mockito/mockito.md)** tool was developed. It provides:

* a unified approach to injecting mocks;
* a programmatic interface for managing their behavior.

Consider an example: a method for sending SMS through a gateway that uses requests to an external resource (an SMS gateway). This creates difficulties when testing, since it requires interaction with an external system.

```mermaid
sequenceDiagram
   autonumber
   actor SendRobot
   participant SendSMS
   participant SendDriver as SendDriver <br/>SendSMS_Provider1
   participant Gateway as SMS gateway

   SendRobot->>+SendSMS: Send SMS
   SendSMS->>SendSMS: Driver detection
   SendSMS->>SendSMS: Getting SMS to send
   SendSMS->>+SendDriver: Send a message batch
   loop Sending messages
     SendDriver-->>SendDriver: Preparing the request body
     critical Request to an external resource
       SendDriver->>Gateway: Message sending request
       Gateway-->>SendDriver: Sending status
     end
     SendDriver->>SendDriver: Status analysis
   end
   SendDriver-->>-SendSMS: Message sending status
   SendSMS-->>-SendRobot: Sending status
```

To solve this problem you can:

1. Send real SMS in tests.
2. Use a test gateway, if the provider offers such a capability.
3. Set up a mocking web server.
4. Add workarounds for testing to the code.
5. Use **Mockito** by writing in the test:

 ```bsl
   Response = New HTTPServiceResponse(200);
   Response.SetBodyFromString(JSONSerialization.ValueToString(New Structure("id, status",
                                                 "9999",
                                                 "delivered")));

   Mockito.Train(SendSMS_Provider1)
     .When("SendMessage") // Now, instead of a real request to the gateway
       .ThenReturn(Response) // the method will always return the response we need
     .Run();

   SendRobot.SendSMS();
 ```
 
 In this case requests to the gateway will not be executed, and the `SendMessage` method will return a predefined result.

You can learn more about the capabilities and principles of working with **Mockito** in a separate [article](mockito/mockito.md).

## Stubs

`Mockito` helps change the system behavior to isolate the tested method and minimize the influence of other components.  
It solves many tasks, but in some cases it may be insufficient. Dedicated stubs are provided for such situations:

* **[`HTTPServiceRequest`](stubs/http-service-request.md)** - for testing HTTP services in 1C.
* **[`HTTPResponse`](stubs/http-response.md)** and **[`HTTPConnection`](stubs/http-connection.md)** - for testing requests to external services.
* **[`IntegrationServiceMessage`](stubs/integration-service-message.md)** - for testing integrations with 1C:Bus.
* **[`ADO.RecordSet`](stubs/ado-recordset.md)** - for testing direct DBMS queries.

### Creating your own stubs

If your tests require objects with specific logic or methods, you can create your own stubs by analogy with the examples given. This allows you to:

* Simplify testing by avoiding complex dependencies.
* Minimize interference with the tested code.
* Provide flexibility and control over test scenarios.
