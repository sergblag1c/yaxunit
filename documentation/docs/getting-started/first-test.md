---
sidebar_position: 2
tags: [Getting started]
---

# Writing the first test

## Preparing the environment

Before writing tests you need to:

* Create an infobase to run the tests on.
* Install the [test engine](install/install.md) into the project. Do not forget to clear the `Safe mode` and `Protection against dangerous actions` flags after loading the extension.
* If you use 1C:Enterprise Development Tools (EDT), install the [plugin](install/install-plugin.md) that will help you.

## The first test

You have installed everything; EDT or Designer is open in front of you, with the configuration under test and the extension containing the `YAxUnit` test engine.

Tests using YAxUnit are written in an extension - either a separate extension or the engine extension. You can read more about the pros and cons of these options in the [article about organizing tests](structure.md).
For the first test I **recommend** using the engine extension.

You need to create a common module in the extension (a new one, not an adopted one); let us call it `OM_FirstTest` - this will be our first test suite.

The next step is to create an exported procedure named `ExecutableScenarios` - this is the main method of a test suite, where you list the tests the module contains. This is necessary because 1C:Enterprise cannot determine at runtime which methods a module contains (there is no reflection).

```bsl title="OM_FirstTest"

Procedure ExecutableScenarios() Export
    
EndProcedure
```

Suppose **we want to test** how addition works.

To do that we need to create an **exported method** that implements the test and **register** it in the `ExecutableScenarios` method.

```bsl title="OM_FirstTest"
Procedure ExecutableScenarios() Export
    
    YAxTests.AddTest("Addition");

EndProcedure

Procedure Addition() Export

EndProcedure

```

[Test registration](../features/test-registration.md) is handled by the `YAxTests` module. It contains a set of methods that let you add tests and configure their execution (parameters, execution modes - client/server, running in a transaction and much more).
With the command `YAxTests.AddTest("Addition")` we add the `Addition` test to the test suite. At this point you can already [run](run/run.md) our test.

Now let us give the test some payload and check that `2 + 2 = 4`.

```bsl title="OM_FirstTest"
Procedure Addition() Export

    AdditionResult = 2 + 2; // 1
    YAxUnit.ExpectThat(AdditionResult) // 2
        .Equal(4); // 3

EndProcedure
```

1. The test executes the command we are interested in, `2 + 2` (it can be a call to some configuration method).
2. Using the [assertion mechanism](../features/assertions/assertions.md) we specify what we want to check: `YAxUnit.ExpectThat(AdditionResult)`
3. We check that `AdditionResult` equals `4`

With assertions the developer describes the expectations (requirements) of the command (method) behavior. During execution the test checks whether these expectations match the real data; on a mismatch an exception is thrown and recorded in the test report.

The time has come to run our first test - read the [article](run/run.md) to find out how.
After execution you will see a test report in which the test is "green". If you change the check `.Equal(4);` to `.Equal(3);` in the test and run it again, the test will change its status and you will see an error message.

We can also improve our test and check different addition cases; test parameters can help here.

```bsl title="OM_FirstTest"
Procedure ExecutableScenarios() Export
    
    YAxTests
        .AddTest("Addition")
            .WithParameters(2, 3, 5)
            .WithParameters(2, -3, -1)
            .WithParameters("2", "-3", "2-3")
            .WithParameters("2", -3, "2-3")
    ;

EndProcedure

Procedure Addition(FirstOperand, SecondOperand, Result) Export

    AdditionResult = FirstOperand + SecondOperand;
    YAxUnit.ExpectThat(AdditionResult)
        .Equal(Result);

EndProcedure
```

When registering, the parameters the test should be called with are specified; we extend the procedure signature so that it accepts the parameters and switch the test to using them.

More checks can be added as well.

```bsl title="OM_FirstTest"
Procedure Addition(FirstOperand, SecondOperand, Result) Export

    AdditionResult = FirstOperand + SecondOperand;
    YAxUnit.ExpectThat(AdditionResult)
        .Filled()
        .HasType("Number, String")
        .Equal(Result);

EndProcedure
```

Congratulations on your first implemented test.
Using the [guide](../features) and the existing tests you can study further and write more useful tests for your products.

Test examples:

* [Engine tests](https://github.com/bia-technologies/yaxunit/tree/develop/tests/src/CommonModules)
* Tests of other open projects
  * [bellerage-ssl](https://github.com/Bellerage-IT/bellerage-ssl/tree/master/src/cfe/yaxunit/src/CommonModules)
  * [AdvancedGlobalSearchOneS](https://github.com/SeiOkami/AdvancedGlobalSearchOneS/tree/main/%D0%A0%D0%B0%D1%81%D1%88%D0%B8%D1%80%D0%B5%D0%BD%D0%BD%D1%8B%D0%B9%D0%93%D0%BB%D0%BE%D0%B1%D0%B0%D0%BB%D1%8C%D0%BD%D1%8B%D0%B9%D0%9F%D0%BE%D0%B8%D1%81%D0%BA.%D0%A2%D0%B5%D1%81%D1%82%D0%B8%D1%80%D0%BE%D0%B2%D0%B0%D0%BD%D0%B8%D0%B5/src/CommonModules)

There is also a [video course](https://www.youtube.com/playlist?list=PLQ0oWbrgHNk5RF3dfH1QexQLr38Cm03Kj); it seems decent, but I have not watched it all.
