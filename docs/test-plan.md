# Test Plan – eDálnice e-shop (manual testing)

| | |
|---|---|
| **Application** | [edalnice.gov.cz](https://edalnice.gov.cz) – official Czech e-shop for electronic motorway vignettes |
| **Version** | Production, as available on 8 December 2026 |
| **Author** | Veronika Ondrušová |
| **Type** | Functional, exploratory, UI, accessibility and localisation testing |

## 1. Objective

Verify that a customer can start buying a vignette and check vignette validity without confusing errors, in every supported language, on desktop and mobile. Find defects and usability issues and document them so a developer can reproduce them.

## 2. Scope

**In scope**

- Home page: vignette types and prices, navigation, cookie banner
- Purchase wizard, step 1 "Vehicle information": plate fields, validation messages, input normalisation, cancel
- Validity check form (client-side validation only)
- Language versions: Czech, English, German
- Accessibility basics: image alt texts, accessible names of navigation landmarks
- Responsive layout: desktop 1366 px, mobile 375 px

**Out of scope**

- Steps 2–5 of the purchase wizard, payment and e-mails. This is a production government shop: going further would create real orders.
- Submitting real licence plates. The shop looks them up in the vehicle registry, so plate tests stop at client-side validation.
- Bulk purchase, vignette management, load and security testing.

## 3. Approach

| Technique | Where it is used |
|---|---|
| Equivalence partitioning | Valid / invalid plate formats |
| Boundary value analysis | Plate length (1 and 10+ characters) |
| Negative testing | Empty fields, mismatched plates, special characters, diacritics |
| Exploratory testing | Language versions, accessibility, cookie banner, cancel button |
| Cross-device check | Desktop and mobile viewport |

Test cases are in [test-cases.md](test-cases.md). Defects are logged in [`bug-reports/`](../bug-reports) with severity and priority. Repeatable checks are also automated in [AutomationTesting_OwnProject](https://github.com/Veronika181/AutomationTesting_OwnProject) (Python) and [selenium-java-edalnice](https://github.com/Veronika181/selenium-java-edalnice) (Java).

## 4. Environment

- Windows 11, Chromium-based browser (desktop 1366 × 900, mobile emulation 375 × 812)
- Optional cookies declined
- Browser developer tools for checking alt texts and ARIA attributes

## 5. Entry and exit criteria

**Entry:** the site is reachable, the test cases are reviewed.

**Exit:** every test case is executed, every failure has a bug report, the summary report is written.

## 6. Severity scale

| Severity | Meaning |
|---|---|
| Critical | Purchase or payment impossible, data loss |
| High | Main function broken, no workaround |
| Medium | Function works with difficulty, or a group of users is affected |
| Low | Cosmetic, wording, minor accessibility issue |

## 7. Risks

- The production site can change at any time, so results are valid for the test date only.
- Server-side validation of plates is not covered (see Out of scope).

## 8. Deliverables

- Test plan (this document)
- [Test cases with results](test-cases.md)
- [Bug reports](../bug-reports)
- [Test summary report](test-summary-report.md)
