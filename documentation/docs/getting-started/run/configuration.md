# Launch configuration

The configuration is set up in a json file and can have the following parameters.

## Main parameters

| Parameter name    | Type      | Default value                                            | Description                                                                                                  |
|-------------------|-----------|----------------------------------------------------------|--------------------------------------------------------------------------------------------------------------|
| `filter`          | `Object`  | [Object, see below](#filtering-parameters)               | Filtering and test search parameters                                                                         |
| `reportFormat`    | `String`  | `"jUnit"`                                                | Test report format, possible values: `"jUnit"`, `"JSON"`, `"allure"`, `"ctrf"`                               |
| `reports`         | `Array`   | `[]`                                                     | Multiple reports. Item: object `\{ "format": "jUnit\|allure\|ctrf\|...", "path"?: "..." }`. When absent, `reportFormat`/`reportPath` are used (backward compatibility) |
| `reportPath`      | `String`  | `""`                                                     | Path of the generated report; you can specify either a directory (in which the report file will be created) or a file path |
| `closeAfterTests` | `Boolean` | `True`                                                   | Whether 1C:Enterprise is closed after testing finishes                                                       |
| `showReport`      | `Boolean` | `True`                                                   | Open the report form when testing finishes                                                                   |
| `logging`         | `Object`  | [Object, see below](#logging-parameters)                 | Logging parameters, see below                                                                                |
| `exitCode`        | `String`  | `""`                                                     | Path of the file where the success flag will be written (0 - success, 1 - there are errors)                  |
| `projectPath`     | `String`  | `""`                                                     | Path to the project directory containing the test files                                                      |
| `workspacePath`   | `String`  | `""`                                                     | Base directory for resolving relative paths. Takes precedence over `projectPath` when resolving.             |
| `rpc`             | `Object`  | [Object, see below](#external-management-parameters)     | External management server connection parameters, see below                                                  |

## Overriding via the command line

Starting from version `25.09`, YAxUnit supports overriding configuration parameters via the 1C:Enterprise command line. This provides flexibility when setting up CI/CD and running tests in different environments.

### Command format

Parameters are passed in `key=value` format, separated by semicolons, inside the `/C"RunUnitTests..."` parameter.

```bash
/C"RunUnitTests[=path_to_file.json|true];[parameter1]=[value1];[parameter2]=[value2]"
```

- **`RunUnitTests`**: Mandatory part. Can be used as a flag (`RunUnitTests`) or with a value (`RunUnitTests=...`).
- **Without a value**: `RunUnitTests` is equivalent to `RunUnitTests=true`. Default settings are used and can be overridden.
- **With a value**:
	- `RunUnitTests=path_to_file.json`: The specified configuration file is used.
	- `RunUnitTests=true`: Explicit indication to use the default settings.
- **`;[parameter]=[value]`**: Optional override pairs.

### Parameter precedence

Parameters are applied in the following order (each subsequent level overrides the previous one):
1. **Default values**: Built into YAxUnit.
2. **Configuration file `*.json`**: Values from the specified file.
3. **Command line parameters**: Values passed via `/C"..."`.

### Relative path support

Relative paths in parameters such as `reportPath`, `exitCode`, `logging.file` and `reports[].path` are resolved against the base directory.

Base directory resolution logic (by precedence):
1. **`workspacePath`**: If specified, its value is used.
2. **`projectPath`**: If `workspacePath` is not specified, the `projectPath` value is used.
3. **Current directory**: If neither of the above parameters is set (the directory 1C:Enterprise was started from).

## Filtering parameters

| Parameter name | Type    | Default value | Description                                                                       |
|----------------|---------|---------------|-----------------------------------------------------------------------------------|
| `extensions`   | `Array` | `["tests"]`   | List of extension names from which tests are loaded                               |
| `modules`      | `Array` | `Null`        | List of module names from which tests are loaded                                  |
| `tests`        | `Array` | `Null`        | List of full paths to executable tests (`[module name.test name{.Context name}]`) |
| `suites`       | `Array` | `Null`        | List of test suite names to be run                                                |
| `tags`         | `Array` | `Null`        | List of tags to be run                                                            |
| `contexts`     | `Array` | `Null`        | List of execution context names in which tests will be run                        |

## Logging parameters

| Parameter name | Type      | Default value | Description                                                                                                                     |
|----------------|-----------|---------------|---------------------------------------------------------------------------------------------------------------------------------|
| `file`         | `String`  | `""`          | Path to the log file                                                                                                            |
| `enable`       | `Boolean` | `Null`        | Use of logging.<br/>If not specified, it depends on the `file` and `console` parameters: enabled if they are set, disabled if not |
| `console`      | `Boolean` | `false`       | Output the log to stdout (console)                                                                                              |
| `level`        | `String`  | `"debug"`     | Log verbosity level. Possible values: `"debug"`, `"info"`, `"warning"`, `"error"`                                              |

## External management parameters

Service parameters for setting up interaction between YAxUnit and 1C:EDT.

| Parameter name | Type      | Default value | Description                       |
|----------------|-----------|---------------|-----------------------------------|
| `enable`       | `Boolean` | `false`       | Use of external management        |
| `transport`    | `String`  | `"ws"`        | Transport protocol used           |
| `port`         | `Boolean` | `0`           | Server port                       |
| `key`          | `String`  | `""`          | Client key for the handshake      |

## Examples

1. Run the tests located in the `TestModule1`, `TestModule2` modules, close the application when finished and save the report in `junit` format

    ```json
    {
        "filter": {
            "modules": ["TestModule1", "TestModule2"]
        },
        "reportPath": "C:\\temp\\jUnit\\report.xml",
        "reportFormat": "jUnit",
        "closeAfterTests": true
    }
    ```

2. Run all tests from the `YAXUNIT` extension and save the report to the `C:\temp\jUnit\report.xml` file, the remaining parameters will be set to their defaults

    ```json
    {
        "filter": {
            "extensions": ["YAXUNIT"]
        },
        "reportPath": "C:\\temp\\jUnit\\report.xml"
    }
    ```

3. Run all tests with a detailed log written to a file, save the report to the `C:\temp\jUnit\report.xml` file

    ```json
    {
        "reportPath": "C:\\temp\\jUnit\\report.xml",
        "logging": {
            "file": "C:\\temp\\jUnit\\tests.log",
            "level": "debug"
        }
    }
    ```

4. Generate two reports: `jUnit` to a file and `Allure` to a directory

    ```json
    {
        "reports": [
            { "format": "jUnit", "path": "C:\\temp\\jUnit\\report.xml" },
            { "format": "allure", "path": "C:\\temp\\allure" }
        ]
    }
    ```

5. Generate two reports: `jUnit` to a file and `ctrf` to a directory

    ```json
    {
        "reports": [
            { "format": "jUnit", "path": "C:\\temp\\jUnit\\report.xml" },
            { "format": "ctrf", "path": "C:\\temp\\ctrf" }
        ]
    }
    ```
