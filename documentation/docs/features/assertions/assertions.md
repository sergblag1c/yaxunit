---
tags: [Getting started, Assertions]
sidebar_position: 1
---

# Assertions

Testing is checking a system for **compliance with requirements**. It follows that when testing we must have requirements for the tested functionality, formulated expectations.  
To describe expectations in tests that use YAxUnit, the assertion mechanism is used, with which the developer describes the requirements for the tested functionality.

Assertions not only record expectations, they also help to form:

1. a more readable and simpler test,
2. "friendly" and understandable error messages,
3. uniformity and fewer "reinvented wheels".

```bsl title="Assertion example"
YAxUnit.ExpectThat(RecordData)
   .Property("Supplier").Equal(ObjectData.Supplier)
   .Property("Products")
       .HasLength(1)
       .Property("Products[0].LineNumber").Equal(2)
       .Property("Products[0].Product").Equal(ObjectData.Products[0].Product);
```

As a result of this (failing) check the following exception is thrown:

> Expected the checked value `Goods receipt 000000001 dated 12.03.2024 3:06:17` to have the property `Products[0].LineNumber` equal to `2`, but it does not.

And this is how it looks in EDT.

![report](images/assertions-report.png)

## Why YAxUnit assertions are needed

The main task of assertions is to formulate and verify our expectations.
For example, adding 2 and 3 should return 5.  
We can rephrase this requirement (expectation) - the test expects that `2 + 3` equals `5`.  
With assertions this turns into the following code - `YAxUnit.ExpectThat(2 + 3).Equal(5)`.

You can also check the result without assertions - `If 2 + 3 <> 5 Then Raise "2 + 3 <> 5";EndIf;`
Unlike a manual check with conditions and exceptions, assertions give a number of advantages:

* Always, or almost always, understandable error messages that help localize the cause.
* You do not have to rack your brains over what to write in the exception.
* Tests become more readable; call chains form something like sentences.
* Not all checks are as simple as in the example: there are predicates, table comparison, checking nested properties and infobase data.
* Assertion failures are marked with a different error type, which allows you to understand whether the test failed (the expectation did not match) or our code broke.

Bottom line: assertions are a useful thing, study and use them.

## Capabilities

* Checks of [values](assertions-base.md#available-methods)
* Checks of [object methods for throwing exceptions](assertions-base.md#checking-method-execution)
* Checks of [infobase data](assertions-db.md)
* [Creating your own checks](assertions-custom.md)

These are the basic check methods with which you can verify any (or almost any) behavior of the system. On their basis you can build a library of your own "business" assertions tailored to your solution, which will make test development easier.

:::tip Recommendations

* Use indentation and formatting to improve readability.
* Do not forget to specify descriptions for checks.
* Do not write checks for the sake of checks; check only what the scenario needs.
 Too much code (assertion chains in particular) is hard to maintain; if necessary, split it into blocks (methods).
:::
