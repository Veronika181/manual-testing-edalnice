# BUG-001: Image in "Bulk purchase" has the translation key `carsImageAlt` as its alt text

| | |
|---|---|
| **Severity** | Low |
| **Priority** | Medium (one-line fix, affects every visitor using a screen reader) |
| **Area** | Home page, section "Hromadný nákup" / "Bulk purchase" / "Gruppenzahlung" |
| **Environment** | Production, edalnice.gov.cz, Chromium on Windows 11, 8 December 2026 |
| **Found by** | Exploratory testing, test case [TC-18](../docs/test-cases.md#tc-18) |
| **Status** | Open (not yet reported to the site operator) |

## Steps to reproduce

1. Open https://edalnice.gov.cz/cs (also `/en`, `/de`).
2. Scroll to the section **Hromadný nákup**.
3. Open developer tools and inspect the image of cars next to the text.

## Expected result

The image has a human-readable alt text in the page language, for example "Ilustrace vozidel" / "Illustration of vehicles", or `alt=""` if it is decorative.

## Actual result

The alt text is the untranslated translation key:

```html
<img alt="carsImageAlt" width="329" height="257" class="px-5"
     src="/_next/static/media/cars.37unuetqx9iv-.webp">
```

The same value is used in Czech, English and German.

## Impact

Screen readers read "cars image alt" to blind and partially sighted users. It also shows that a translation string is missing from the language files, so other keys may be missing too.

## Suggested fix

Add the `carsImageAlt` key to the translation files for all languages, or set `alt=""` if the picture is purely decorative.
