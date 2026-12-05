# Mocking platform methods

When developing unit tests you may need to mock platform methods. This cannot be done directly.
To work around this limitation you can wrap the platform method in your own procedure/function. And that can already be mocked.

For example, there is the following code:

``` bsl
Period = CurrentSessionDate();
```

`CurrentSessionDate()` cannot be mocked directly.

Let us implement a wrapper method:

`Common module PlatformMethods` (choose the module name and the naming of wrapper methods as you like)

```bsl
Function CurrentSessionDate_PM() Export
   Return CurrentSessionDate();
EndFunction
```

Replace the original call with a call to the wrapper:

``` bsl
Period = PlatformMethods.CurrentSessionDate_PM();
```

Now `PlatformMethods.CurrentSessionDate_PM()` can be mocked.

But you have to decide where the replacement with wrappers will be performed and stick to the chosen approach:
- in the production code. The downside is that code needed only for testing is added to the production code and makes it harder to understand.
- in a test extension through the `&ChangeAndValidate` annotation and preprocessor operators. The downside is that you take on the obligation to keep the extended method correct.
