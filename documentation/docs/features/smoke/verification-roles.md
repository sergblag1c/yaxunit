# Testing rights verification

## Capabilities

Smoke tests of rights verification allow you to check the basic expectations regarding role rights on metadata objects.

The tests check that roles do not have interactive deletion rights (interactive deletion of marked ones), and that objects are available for reading to at least one role, excluding the main configuration roles and the exceptions.

### Test kinds

3 kinds of rights verification tests are implemented:

* `InteractiveDeletion` - checks that roles do not have the `InteractiveDelete` right
* `InteractiveDeletionOfMarkedObjects` - checks that roles do not have the `InteractiveDeleteMarked` right
* `NonAdminRead` - checks that at least one role, excluding the main configuration roles and the exceptions, has the `Read` right

### Metadata objects

For interactive deletion verification the following are analyzed:

* Exchange plans
* Catalogs
* Documents
* Charts of characteristic types
* Charts of accounts
* Charts of calculation types
* Business processes
* Tasks

For reading not by administrators verification the following are analyzed:

* Exchange plans
* Constants
* Catalogs
* Documents
* Charts of characteristic types
* Charts of accounts
* Charts of calculation types
* Information registers
* Accumulation registers
* Accounting registers
* Calculation registers
* Business processes
* Tasks

### Filtering

Settings for filtering/excluding tests:

* Enabling or disabling each kind of verification
* Excluding metadata objects with the ability to use wildcard patterns (for example, `Delete_*`)
* Excluding roles with the ability to use wildcard patterns

The main configuration roles are always excluded from the role verification.

## Settings

The settings have a tree structure:

```plain
└─ SmokeTests                                                                                          // Level 0
  └─ RightsCheck                                                                                       // Level 1
     └─ [Verification kind] InteractiveDeletion, InteractiveDeletionOfMarkedObjects, NonAdminRead // Level 2
        └─ Exceptions                                                                                   // Level 3
        └─ RoleExceptions                                                                              // Level 3

```

Basic setting for the rights verification test:

```json
{
   "SmokeTests": {
       "Use": true,
       "RightsCheck": {
           "Use": true,
           "InteractiveDeletion": true,
           "InteractiveDeletionOfMarkedObjects": true,
           "NonAdminRead": true
       }
   }
}
```

### Configuring rights verification tests

| Parameter name                    | Type              | Default value | Description                                                                       |
|-----------------------------------|-------------------|---------------|-----------------------------------------------------------------------------------|
| `Use`                    | `boolean`         | `true`        | Use of rights verification tests                                                  |
| `InteractiveDeletion`           | `Object\|boolean` | `true`        | [Configuring the verification](#configuring-a-rights-verification-kind) of the absence of the `InteractiveDelete` right |
| `InteractiveDeletionOfMarkedObjects` | `Object\|boolean` | `true`        | [Configuring the verification](#configuring-a-rights-verification-kind) of the absence of the `InteractiveDeleteMarked` right |
| `NonAdminRead`        | `Object\|boolean` | `true`        | [Configuring the verification](#configuring-a-rights-verification-kind) of reading not by administrators |

### Configuring a rights verification kind

| Parameter name    | Type            | Default value | Description                                                              |
|-------------------|-----------------|---------------|---------------------------------------------------------------------------|
| `Use`    | `boolean`       | `true`        | Use of the verification kind                                             |
| `Exceptions`      | `Array\|String` | `Null`        | Names of excluded objects; wildcard patterns are allowed                 |
| `RoleExceptions` | `Array\|String` | `Null`        | Names of excluded roles; wildcard patterns are allowed                   |

## Examples

At the level of each verification you can add both metadata object exceptions and role exceptions from the verification. 

Below is a variant where exceptions are configured for each test.

```json
{
   "SmokeTests": {
       "Use": true,
       "RightsCheck": {
           "Use": true,
           "InteractiveDeletion": {
               "Use": true,
               "Exceptions": [
                   "Delete*"
               ],
               "RoleExceptions": [
                   "Administrator"
               ]
           },
           "InteractiveDeletionOfMarkedObjects": {
               "Use": true,
               "Exceptions": [
                   "Delete*"
               ],
               "RoleExceptions": [
                   "Administrator"
               ]
           },
           "NonAdminRead": {
               "Use": true,
               "Exceptions": [
                   "Delete*"
               ],
               "RoleExceptions": [
                   "Administrator"
               ]
           }
       }
   }
}
```
