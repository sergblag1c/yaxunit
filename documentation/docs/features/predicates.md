---
tags: [Getting started, Predicates, Assertions, Queries, Mocking]
sidebar_position: 4
---

# Predicates

> **Predicates** are a declarative way of describing conditions for checking objects, collections and data in the database. They allow you to build complex checks using method chains (fluent interface), which makes tests more readable and maintainable.

Predicates are a rather powerful and universal tool. With predicates you build a set of conditions, similar to a filter. Which can be used:

1. In assertions for [checking collections](assertions/assertions-base.md#checking-compliance-with-a-set-of-conditions-a-predicate)
2. In assertions for [checking database records](assertions/assertions-db)
3. For [getting database data](auxiliary-modules/queries.md)
4. For specifying conditions when [training Mockito](mocking/mockito/mockito.md#preparation)

Predicates extend and unify the functionality of the test engine.  

The predicate mechanism ([YAxUnit.Predicate](/api/YAxUnit#predicate)):

* allows you to build sets of conditions (filters) and pass them as parameters;
* is built on the [fluent expression](/docs/getting-started/fluent-api.md) model and has a syntax similar to the base assertions ([`YAxUnit.ExpectThat()`](/api/YAxAssertions));
* allows you to simplify and unify many engine mechanisms, some are still only planned;
* thanks to this, extending the predicate functionality automatically extends the functionality of many engine mechanisms.

To use predicates you first need to create them with the [YAxUnit.Predicate](/api/YAxUnit#predicate) builder and then pass them to a method.

For example, we need to check the formation of register records.

```bsl
Procedure NotificationActualization() Export
   
   // The test will make sure there are no required records before calling the method
   // Will call the method that forms records in the register
   // Will check that the formed records exist
   // And will check the records against the requirements

   RegisterName = "InformationRegister.UserNotifications";
   Object = TestData.Object();
   
   // To do this we build a filter for searching records
   Filter = YAxUnit.Predicate()
       .Attribute("Source").Equal(Object)
       .Attribute("NotificationType").Equal(Catalogs.UserNotificationTypes.Notification)
       .Get();
   
   // With this filter we check that the required records are absent
   YAxUnit.ExpectThatDatabaseTable(RegisterName)
       .DoesNotContainRecords(Filter);
   
   NotificationServerCall.ActualizeNotifications();
   
   // And after the method call - that they are present
   YAxUnit.ExpectThatDatabaseTable(RegisterName)
       .ContainsRecords(Filter);
   
   // Let us also get the records themselves using the same filter
   NotificationData = YAxQueries.Record(RegisterName, Filter);
   
   YAxUnit.ExpectThat(NotificationData)
       .Property("IsRead").IsFalse()
       .Property("User").Equal(Catalogs.UserNotificationGroups.Engineer);
   
EndProcedure
```

## Capabilities

* Checking nested properties:
 * [`Attribute`](/api/YAxPredicates#attribute) - Sets the name of the attribute to check. All subsequent checks will relate to it.
 * [`Property`](/api/YAxPredicates#property) - This is an alias (pseudonym) for `Attribute`
* Checks
 * [`Equal`](/api/YAxPredicates#equal) - Adds a predicate checking that the object (property) equals the specified value
 * [`NotEqual`](/api/YAxPredicates#notequal) - Adds a predicate checking that the object (property) does not equal the specified value
 * [`Filled`](/api/YAxPredicates#filled) - Adds a predicate checking that the object (property) is filled
 * [`Empty`](/api/YAxPredicates#empty) - Adds a predicate checking that the object (property) is not filled
 * [`GreaterThan`](/api/YAxPredicates#greaterthan) - Adds a predicate checking that the object (property) value is greater than the specified one
 * [`GreaterOrEqual`](/api/YAxPredicates#greaterorequal) - Adds a predicate checking that the object (property) value is greater than or equal to the specified one
 * [`LessThan`](/api/YAxPredicates#lessthan) - Adds a predicate checking that the object (property) value is less than the specified one
 * [`LessOrEqual`](/api/YAxPredicates#lessorequal) - Adds a predicate checking that the object (property) value is less than or equal to the specified one
 * [`HasType`](/api/YAxPredicates#hastype) - Adds a predicate checking that the object (property) value has the specified type
 * [`HasTypeOtherThan`](/api/YAxPredicates#hastypeotherthan) - Adds a predicate checking that the object (property) value has a type other than the specified one
 * [`HasLength`](/api/YAxPredicates#haslength) - Adds a predicate checking that the length/size of the object (property) value equals the specified value
 * [`HasLengthOtherThan`](/api/YAxPredicates#haslengthotherthan) - Adds a predicate checking that the length/size of the object (property) value does not equal the specified value
 * [`HasProperty`](/api/YAxPredicates#hasproperty) - Adds a predicate checking that the object (attribute) value contains a nested property
 * [`DoesNotHaveProperty`](/api/YAxPredicates#doesnothaveproperty) - Adds a predicate checking that the object (attribute) value does not contain a nested property
 * [`Contains`](/api/YAxPredicates#contains) - Adds a predicate checking that the object (attribute) value contains the specified value
 * [`DoesNotContain`](/api/YAxPredicates#doesnotcontain) - Adds a predicate checking that the object (attribute) value does not contain the specified value
 * [`ContainsStringByPattern`](/api/YAxPredicates#containsstringbypattern) - Adds a predicate checking that the string matches the specified regular expression
 * [`DoesNotContainStringByPattern`](/api/YAxPredicates#doesnotcontainstringbypattern) - Adds a predicate checking that the string does not match the specified regular expression
 * [`InList`](/api/YAxPredicates#inlist) - Adds a condition that the checked value (or its property value) is in the list of values
 * Between
   * [`Between`](/api/YAxPredicates#between)/[`BetweenInclusive`](/api/YAxPredicates#betweeninclusive) - Adds a condition that the checked value (or its property value) is within the given interval.  
     The checked value **may** be on the interval boundary.
   * [`BetweenExclusive`](/api/YAxPredicates#betweenexclusive) - Adds a condition that the checked value (or its property value) is within the given interval.  
     The checked value **may not** be on the interval boundary.
   * [`BetweenIncludingStart`](/api/YAxPredicates#betweenincludingstart) - Adds a condition that the checked value (or its property value) is within the given interval.  
     The checked value **may** be on the **start** boundary of the interval.
   * [`BetweenIncludingEnd`](/api/YAxPredicates#betweenincludingend) - Adds a condition that the checked value (or its property value) is within the given interval.  
     The checked value **may** be on the **end** boundary of the interval.
* Service
 * [`Get`](/api/YAxPredicates#get) - Returns the set of built assertions.  
 It is recommended to use this method if a deferred check of predicates is planned. For example, you want to build two predicate sets and check them depending on a condition.  
 The method copies the configured assertion set into an array and returns it, so the state is preserved and can be passed further.

Predicates can also be created on the basis of a structure - `YAxUnit.Predicate(Structure)`, for example:

```bsl
// Instead of
Predicate = YAxUnit.Predicate()
   .Property("Name").Equal(ObjectName)
   .Property("Code").Equal(ObjectCode);

// You can write
Predicate = YAxUnit.Predicate(New Structure("Name, Code", ObjectName, ObjectCode));
```
