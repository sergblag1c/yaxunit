# Manual Corrections Plan — yaxunit English localization

This document lists every remaining item that **cannot** be completed by the metadata/API automation
and therefore needs a **manual action in EDT** or a **decision** from the owner. Everything else in the
Russian→English translation is handled by automation (see `phase4-fixture-renames.md` and the plan file).

Status legend: **GUI** = rename by hand in EDT · **DECISION** = needs an owner decision · **DEFERRED** = blocked by a dependent item.

---

## 1. Metadata that the API refuses to rename — do it in EDT (F2)

### 1.1 DataProcessor object commands (7) — ✅ DONE 2026-12-04 (verified: all 6 objects renamed to English — GenerateCode / Description / GenerateBasedOnData / TestDataCreationAssistant / YAxTestEditor / RunTests+GenerateTestSettings — 0 Cyrillic command names, 0 stale refs in .rights/.cmi/.html/.form/.mdo and in tests/smoke/configuration)

`renameChild` has no `child_kind=command`; `setChildProperty`/`setObjectProperty`/`setChildType` do not
resolve a command. `removeObjectCommand` + `addObjectCommand` is destructive (drops the
`NavigationPanelOrdinary` group and the UUID; `addObjectCommand` rejects `group`). Their names are
referenced only inside the `.mdo`, so an F2 rename is safe and preserves everything.

| Object                                       | Current (Cyrillic)                  | Suggested English           | Note                                        |
| -------------------------------------------- | ----------------------------------- | --------------------------- | ------------------------------------------- |
| `DataProcessor.YAxCodeGenerator`             | `ГенераторКода`                     | `GenerateCode`              | synonym `Генератор кода` → `Code generator` |
| `DataProcessor.YAxRecordSet`                 | `Описание`                          | `Description`               | synonym `Описание` → `Description`          |
| `DataProcessor.YAxTestDataCodeGenerator`     | `ГенераторНаОснованииДанных`        | `GenerateBasedOnData`       |                                             |
| `DataProcessor.YAxTestDataCreationAssistant` | `ПомощникДляСозданияТестовыхДанных` | `TestDataCreationAssistant` |                                             |
| `DataProcessor.YAxTestEditor`                | `ЮТРедакторТестов`                  | `YAxTestEditor`             |                                             |
| `DataProcessor.YAxUnitTests`                 | `ЗапускТестов`                      | `RunTests`                  |                                             |
| `DataProcessor.YAxUnitTests`                 | `СформироватьНастройкиТестирования` | `GenerateTestSettings`      |                                             |

**Unblock:** in EDT, open the data processor → Commands → select the command → F2 → type the English name → also fix its synonym.

### 1.2 `DataProcessor.YAxUnitTests` form `SettingsCreation` — StartChoice handlers (5) — ✅ DONE 2026-12-04 (verified: ConfigurationFileFieldStartChoice / ProjectDirectoryFieldStartChoice / LogOutputFieldStartChoice / ReturnCodeFileNameFieldStartChoice / ReportFileNameFieldStartChoice; no `НачалоВыбора`, no Cyrillic form names)

`StartChoice` is a **silent no-op** for both `addFormEventHandler` and `removeFormEventHandler`: a field
rebuild removes the binding but cannot re-add it, so these handlers were left with Russian procedure names.

| Current handler (form + module) | Field |
|---|---|
| `ФайлКонфигурацииНачалоВыбора` | configuration file choice |
| `КаталогПроектаНачалоВыбора` | project folder choice |
| `ВыводЛогаНачалоВыбора` | log output choice |
| `ИмяФайлаКодаВозвратаНачалоВыбора` | return-code file name choice |
| `ИмяФайлаОтчетаНачалоВыбора` | report file name choice |

**Unblock:** in EDT, for each field open the `StartChoice` event, remove the current handler and pick it
again — EDT generates the English procedure name and updates the module in one step.

### 1.3 `DataProcessor.YAxTestEditor` form `Form` — `EditorURL` HTMLDocumentField children (3) — ✅ DONE 2026-12-04 (verified: EditorURLExtendedTooltip / EditorURLContextMenu / EditorURLOnClick; no Cyrillic child names)

Auto-generated children of the `EditorURL` field; the two `*РасширеннаяПодсказка` / `*КонтекстноеМеню`
are predefined and cannot be renamed, and the `EditorURLПриНажатии` OnClick handler lives in the field's
`extInfo` (not reachable by `removeFormEventHandler`).

- `EditorURLРасширеннаяПодсказка` (tooltip child)
- `EditorURLКонтекстноеМеню` (context-menu child)
- `EditorURLПриНажатии` (OnClick handler)

**Unblock:** after the final `scriptVariant` flip, **re-create the `EditorURL` field** (remove + add) so
EDT regenerates the children with English names, then re-bind the OnClick handler.

---

## 2. Binary / external assets — cannot be translated in-repo

### 2.1 `.addin` templates (~1,757 Cyrillic)

The native add-in exposes a **binary** API whose method/property names are Russian (`Ожидать`, `Напечатать`,
`Совпадает`, `ВызыватьИсключения`, …). The platform calls them by those names; the English spelling does not
exist in the component. In code these stay Russian (`Component.Ожидать(...)`, `RegexComponent.Совпадает(...)`,
`AddIn.ВызыватьИсключения`, `Connection.НачатьВызов*`).

**DECIDED 2026-12-04 — path 3: accept as a documented binary exclusion.** The two template bodies
(`exts/yaxunit/src/CommonTemplates/YAxYaxUnitAddIn/Template.addin`,
`exts/yaxunit/src/CommonTemplates/YAxRegEx1CAddin/Template.addin`) are compiled native binaries (they contain
NUL bytes; `Read`/`Edit`/`Write` refuse them). The Cyrillic is baked into the compiled payload — both the
exported method/property names and the embedded resource strings — so it is physically untranslatable in-repo.
These files are excluded from the zero-Cyrillic criterion as a binary asset (~1,757 hits). The BSL call sites
above stay Russian by contract. If an English component is ever rebuilt or shipped by the vendor, replacing the
two `Template.addin` binaries would make the API English; until then this is the documented end state.

### 2.2 Faker `_ru` `.txt` datasets (~1,458 Cyrillic)

These are **Russian-locale data** (names, cities, streets, companies) that the faker produces on purpose.
Their `.mdo` synonyms are already translated; the data itself is Russian by design.

**DECISION:** keep the `_ru` datasets (semantic value) or drop them. Dropping removes the data, not just a name.

---

## 3. Locale / `scriptVariant` compatibility branches — RESOLVED 2026-12-04 (collapsed to English)

These are the **Russian branch** of a `UsesEnglishPlatformLocale()` / `UsesRussianScriptVariant()` conditional,
kept so the framework also works against Russian-locale platforms / Russian script variants. Translating them
would break that path.

| Location                                                                                           | Content                                                                                                | Note                                                                                                                                                                                 |
| -------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------ | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| `YAxAsyncProcessingInternalClient:35`, `YAxReactiveClient:67`, `YAxUserInterfaceInternalClient:57` | `ВыполнитьОбработкуОповещения(...)`                                                                    | **Marker-proven block:** the English spelling `DoNotificationProcessing` returns *"Procedure or function not defined"*. The English name genuinely does not resolve in this project. |
| `YAxErrorRegistrationInternal` (`MethodCallErrorTexts`)                                            | Russian platform error texts (`Метод объекта не обнаружен`, `Слишком много фактических параметров`, …) | Needed to match platform-thrown Russian errors when the locale is Russian.                                                                                                           |
| `YAxDataTypesInternal`                                                                             | `?(UsesRussianScriptVariant(), "Ссылка", "Ref")` etc.                                                  | Russian script-variant branch.                                                                                                                                                       |
| `YAxQueriesInternalServer`                                                                         | `?(UsesEnglishScriptVariant(), "Date", "Дата")` etc.                                                   | Russian script-variant branch.                                                                                                                                                       |
| `YAxLaunchParametersInternal`                                                                      | `"истина"` / `"ложь"` boolean parsing                                                                  | Russian boolean input compatibility.                                                                                                                                                 |

**RESOLVED 2026-12-04 — collapsed to the English side (the table above is the historical pre-collapse list).**
Verified state: Russian platform error texts = 0; `"истина"/"ложь"` = 0; `UsesRussianScriptVariant` usages = 0;
`YAxQueriesInternalServer` uses `"Date"`/`"Ref"`; `YAxDataTypesInternal.NewType` default `"Ссылка"`→`"Ref"`
(0 callers omit it, so behaviour is unchanged; 0 errors). `ВыполнитьОбработкуОповещения`→`RunCallback` in the
three client modules — the platform doc maps `ВыполнитьОбработкуОповещения` to `RunCallback`, and the fixture
(`configuration` project) resolves `RunCallback` (not deprecated). The adopted-extension EDT index still flags
`RunCallback` "not defined": a **marker false positive** — the same call resolves cleanly in the `configuration`
project, and at runtime the extension runs inside the base config that provides the global. The two English-only
helper functions `UsesEnglishScriptVariant()` / `UsesEnglishPlatformLocale()` are kept: they are public API
(used by the `tests` extension) and carry no Cyrillic.

---

## 4. Deferred (blocked by a dependent item)

| Item | Hit | Blocked by |
|---|---|---|
| `fixtures/demo-configuration` → `Email` `ConditionalAppearance.dcssca` | `IncomingList.Прочитано` | The fixture form column it addresses is not yet translated. Do it together with that form. |

---

## 5. Not manual — automated work still queued (for reference, so nothing is lost)

These will be handled by the automation; they are listed here only to avoid duplication/omission:

- **`tests` extension** — 2,238 Cyrillic hits / 98 files. Mostly broken references to the now-English
  framework keys plus local comments/proc-names/strings; translated module by module.
- **Framework `.bsl` leftovers needing a producer check:** `Metadata.Тип` (`YAxEventsInternal`,
  `YAxRunnerInternalClientServer`), `Metadata.Глобальный/ВызовСервера` (`YAxReaderInternal`),
  `YAxFakerInternal "Подражатель"`, `YAxTestDataTemplateEditor` `#Область`/`#КонецОбласти` (coupled to the
  `YAx_TestDataTemplate` templates — must change writer + template together).
- **Documentation** (`.md`) and the final `scriptVariant` flip.

---

## Summary of what a person must do

1. ~~F2-rename 7 commands (§1.1), re-pick 5 StartChoice handlers (§1.2), regenerate the `EditorURL` field (§1.3)~~ — **DONE 2026-12-04 (verified, no stale references)**.
2. ~~Decide on the `.addin` English API (§2.1)~~ — **DONE 2026-12-04: path 3, binary exclusion**. **Decide** on the faker `_ru` data (§2.2).
3. **Decide** whether to keep Russian-locale/`scriptVariant` compatibility (§3); if dropping it, the branches
   can be collapsed.
4. Everything else is automated.
