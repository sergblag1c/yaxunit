---
sidebar_position: 3
tags: [Smoke tests, Allure, Reports, Integration]
---

# Integrating smoke tests with Allure reports

YAxUnit provides full integration of smoke tests with the Allure report generation system, allowing you to get detailed information about every smoke test.

## Integration specifics

### Automatic smoke test detection

The system automatically detects smoke tests by module name. Modules starting with the "Smoke" prefix (for example, `SmokeFormOpening`) are automatically treated as smoke tests.

### Individual test display

Unlike the group display, where all smoke tests were shown as one test, now every smoke test is displayed individually:

- **Before the fix**: the report displayed 2 group tests
- **After the fix**: the report displays each of the 1754 individual smoke tests

### Preserving the grouping structure

At the same time the correct grouping is preserved by:
- Application types
- Metadata collections
- Test suites

## Technical implementation

### Smoke test detection function

```bsl
Function IsSmokeTest(Module)
   ModuleName = Module.Metadata.Name;
   Return StrStartsWith(ModuleName, "Smoke");
EndFunction
```

### Report generation logic

A special generation logic is used for smoke tests:

```bsl
// For smoke tests use the test presentation instead of the method name
If IsSmokeTest(Module) Then
   Description.name = TestResult.Presentation;
   Description.fullName = TestResult.Presentation + ModePresentation;
Else
   Description.name = TestResult.Name;
   Description.fullName = FullMethodName + ModePresentation;
EndIf;
```

## Usage examples

### Running smoke tests with an Allure report

```json
{
   "filter": {
       "extensions": ["smoke"]
   },
   "showReport": true,
   "reports": ["allure"],
   "SmokeTests": {
       "Use": true,
       "FormOpening": true
   }
}
```

### Result in the Allure report

After the smoke tests are executed you will see in the Allure report:

1. **Individual tests**: every smoke test is displayed separately
2. **Correct names**: understandable test names are used
3. **Correct grouping**: the structure by applications is preserved
4. **Detailed information**: the results of each test are available

## Advantages

### For developers

- The ability to analyze each smoke test separately
- Quick identification of problematic tests
- Detailed execution statistics

### For CI/CD

- Integration with continuous integration systems
- The ability to configure notifications based on results
- Test execution history

### For analytics

- Statistics by application types
- Analysis of test performance
- Tracking quality trends

## Limitations

1. **Module prefix**: smoke tests must have modules with the "Smoke" prefix
2. **Presentation field**: tests must contain a valid `Presentation` field
3. **Compatibility**: the changes do not affect the operation of regular unit tests

## Migration

If you have existing smoke tests, they automatically get Allure report support without additional changes. The system automatically detects them by the module prefix and applies the corresponding report generation logic.

## Support

If problems occur with displaying smoke tests in Allure reports:

1. Make sure the module starts with the "Smoke" prefix
2. Check that the `Presentation` field is present in the test data
3. Run the tests with the `reports: ["allure"]` parameter
4. Check the generated Allure report
