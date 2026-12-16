# Manual & SQL testing – eDálnice

[![SQL checks](https://github.com/Veronika181/manual-testing-edalnice/actions/workflows/sql-checks.yml/badge.svg)](https://github.com/Veronika181/manual-testing-edalnice/actions/workflows/sql-checks.yml)

![pytest run of the SQL data-quality checks: 14 passed](docs/images/sql-checks.png)

Manual testing documentation and SQL data-quality checks for [edalnice.gov.cz](https://edalnice.gov.cz), the official Czech e-shop for electronic motorway vignettes. The same site is covered by my automated tests in [Python](https://github.com/Veronika181/AutomationTesting_OwnProject) and [Java](https://github.com/Veronika181/selenium-java-edalnice). This repository shows the manual side: planning, test design, exploratory testing and bug reporting.

## 1. Manual testing

Executed on 8 December 2026 on the production site, desktop and mobile.

| Metric | Result |
|---|---|
| Test cases executed | 20 |
| Passed | 18 |
| Failed | 2 |
| Defects reported | 2 (1 medium, 1 low) |
| Usability observations | 3 |

| Document | Contents |
|---|---|
| [Test plan](docs/test-plan.md) | Scope, approach (equivalence partitioning, boundary values, negative and exploratory testing), environment, risks |
| [Test cases](docs/test-cases.md) | 20 test cases with steps, expected and actual results |
| [Bug reports](bug-reports) | Defects with steps to reproduce, evidence, impact and suggested fix |
| [Test summary report](docs/test-summary-report.md) | Results by area, defects, usability observations, conclusion |

**Defects found**

- [BUG-002](bug-reports/BUG-002-czech-aria-labels-in-other-languages.md) (Medium): navigation landmarks keep Czech `aria-label`s on the English and German pages, so screen reader users hear Czech.
- [BUG-001](bug-reports/BUG-001-untranslated-alt-text.md) (Low): an image has the translation key `carsImageAlt` as its alt text.

**Testing on a production system.** The tests never go past step 1 of the purchase and never submit a real licence plate, because the shop would look it up in the vehicle registry. Plate validation is tested on the client side only.

## 2. SQL testing

A model database of a vignette e-shop (vehicles, customers, orders, payments) with SQL checks that find data-quality defects. The data is fictional; the prices match the real price list.

| File | Contents |
|---|---|
| [`sql/schema.sql`](sql/schema.sql) | Tables and the business rules they must follow |
| [`sql/seed.sql`](sql/seed.sql) | Test data with deliberately planted defects |
| [`sql/checks.sql`](sql/checks.sql) | 11 checks: each returns the rows that break a rule |
| [`tests/test_sql_checks.py`](tests/test_sql_checks.py) | pytest suite that runs every check |

**What the checks find**

| Check | Business rule | SQL used |
|---|---|---|
| C01 | Licence plate: uppercase letters and digits, 1–10 characters | `GLOB`, `length()` |
| C02 | A vehicle is stored only once | `GROUP BY … HAVING` |
| C03 | Every customer has a valid e-mail | `IS NULL`, `LIKE` |
| C04 | Validity end = start + length of the vignette | date arithmetic, `JOIN` |
| C05 | Price paid = price list | `JOIN` |
| C06 | A paid order has a successful payment | `NOT EXISTS` |
| C07 | Payment amount = order price | `JOIN` |
| C08 | Order references an existing vehicle | `LEFT JOIN … IS NULL` |
| C09 | Payment belongs to an existing order | `LEFT JOIN … IS NULL` |
| C10 | An order is not charged twice | `GROUP BY … HAVING` |
| C11 | A vehicle has no two paid vignettes for the same days | self-join, interval overlap |

The suite tests the checks themselves too: every check must find exactly the planted defects, and all checks must return nothing once the data is fixed (no false alarms). One more test shows that a change inside a transaction is undone by `ROLLBACK`.

```
pip install -r requirements.txt
pytest
```

The queries run on SQLite (built into Python, nothing to install). Comments in `checks.sql` show the MySQL syntax where it differs.

## Author

Veronika Ondrušová · QA Engineer · [LinkedIn](https://www.linkedin.com/in/veronika-ondrusova/) · [Portfolio](https://veronika181.github.io/)
