---
sidebar_position: 1
---

# Developer Guide

Materials on extending the test engine will be collected here.

## Environment

- Development is done using [1C:Enterprise Development Tools](https://edt.1c.ru/) of the current release version
- After cloning the repository, you must set up `precommit4onec`
  - Install [oscript](https://oscript.io/)
  - Install precommit4onec: `opm install precommit4onec`
  - Connect precommit4onec to the repository: `precommit4onec install -source-dir "exts" /path/to/cloned/repository`. For example, if the cloned repository path is '/home/valery/reps/yaxunit', the command is `precommit4onec install -source-dir "exts" ~/reps/yaxunit`

## Testing

To run the tests, the [modified demo configuration](https://github.com/bia-technologies/yaxunit/tree/develop/fixtures/demo-configuration) from [1C](https://github.com/1C-Company) is used.

You need to import it into the workspace, bind the yaxunit project to it, and run the tests.

## Useful links

- [Guide for contributors to open-source projects](https://alei1180.github.io/open-source-contributor-guide/)
