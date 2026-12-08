# BUG-002: Navigation landmarks keep Czech labels on the English and German pages

| | |
|---|---|
| **Severity** | Medium (accessibility, affects every screen reader user of the foreign language versions) |
| **Priority** | Medium |
| **Area** | Header and footer navigation, all pages in `/en` and `/de` |
| **Environment** | Production, edalnice.gov.cz, Chromium on Windows 11, 8 December 2026 |
| **Found by** | Exploratory testing, test case [TC-17](../docs/test-cases.md#tc-17) |
| **Status** | Open (not yet reported to the site operator) |

## Steps to reproduce

1. Open https://edalnice.gov.cz/en.
2. Open developer tools and inspect the `<nav>` elements in the header and footer.
3. Repeat on https://edalnice.gov.cz/de.

## Expected result

The `aria-label` of each navigation landmark is in the page language, for example "Main navigation" and "Footer navigation" in English, "Hauptnavigation" and "Fußzeilennavigation" in German.

## Actual result

```html
<nav aria-label="Hlavní navigace"> …      <!-- header -->
<nav aria-label="Navigace v patičce"> …   <!-- footer, used twice -->
```

The labels are in Czech on the English and German pages, while the visible menu items, the skip link ("Skip to content", "Zum Inhalt springen") and the page `lang` attribute are translated correctly.

In the same way, the flag image next to the main heading has `alt="Czech"` in English on the Czech and German pages.

## Impact

A screen reader user who switches to English or German hears the landmark names in Czech, and because the page is marked `lang="en"` / `lang="de"`, the reader pronounces the Czech words with English or German pronunciation. Landmarks are the main way these users navigate the page.

## Suggested fix

Move the `aria-label` values of the `<nav>` elements and the flag `alt` text into the translation files, like the other UI strings.
