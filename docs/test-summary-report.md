# Test Summary Report – eDálnice e-shop

| | |
|---|---|
| **Application** | edalnice.gov.cz (production) |
| **Test date** | 8 December 2026 |
| **Tester** | Veronika Ondrušová |
| **Documents** | [Test plan](test-plan.md) · [Test cases](test-cases.md) · [Bug reports](../bug-reports) |

## Results

| Metric | Value |
|---|---|
| Test cases executed | 20 |
| Passed | 18 |
| Failed | 2 |
| Blocked / not run | 0 |
| Pass rate | 90 % |
| Defects found | 2 (0 critical, 0 high, 1 medium, 1 low) |
| Usability observations | 3 |

| Area | Executed | Passed | Failed |
|---|---|---|---|
| Home page | 3 | 3 | 0 |
| Purchase wizard, step 1 | 9 | 9 | 0 |
| Validity check | 1 | 1 | 0 |
| Info pages | 1 | 1 | 0 |
| Localisation | 3 | 2 | 1 |
| Accessibility | 1 | 0 | 1 |
| Responsive layout | 1 | 1 | 0 |
| Cookies | 1 | 1 | 0 |

## Defects

| ID | Title | Severity |
|---|---|---|
| [BUG-002](../bug-reports/BUG-002-czech-aria-labels-in-other-languages.md) | Navigation landmarks keep Czech labels on the English and German pages | Medium |
| [BUG-001](../bug-reports/BUG-001-untranslated-alt-text.md) | Image in "Bulk purchase" has the translation key `carsImageAlt` as its alt text | Low |

Both defects come from the same root cause: some UI strings (alt texts, ARIA labels) are not in the translation files.

## Usability observations

These are not defects against a requirement, but they are worth discussing with the product owner.

| ID | Observation | Suggestion |
|---|---|---|
| O-1 | Letters with diacritics (`Ř`, `Ž`) typed into the plate field disappear without any message (TC-10). A user who types `ŘŽ12345` ends up with `12345` and may not notice. | Show a hint such as "Diacritics are not allowed" instead of silently dropping the letters. |
| O-2 | **Zrušit nákup** on step 1 immediately clears the form and stays on the page, without asking (TC-12). It is not clear whether the purchase was cancelled. | Ask for confirmation, or return the user to the home page. |
| O-3 | An empty plate gives "Zadejte SPZ" in the validity check, but a long format message in the purchase wizard (TC-05, TC-13). | Use the same message for the same situation. |

## Not tested

Steps 2–5 of the purchase, payment, e-mails, bulk purchase, vignette management, server-side plate validation and the Polish version. These would require real orders or real licence plates on a production system.

## Conclusion

The tested part of the shop works correctly: prices are shown, the plate fields validate and normalise input as expected, the site is usable on mobile, and optional cookies can be declined. No critical or high-severity defects were found. The two defects are accessibility and localisation issues with a low-effort fix, recommended for the next release.
