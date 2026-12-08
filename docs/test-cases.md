# Test Cases – eDálnice e-shop

Executed on **8 December 2026** on the production site, desktop 1366 px unless stated otherwise. See the [test plan](test-plan.md) for scope and environment.

**Result:** 20 executed · 18 passed · 2 failed · 3 observations

| ID | Area | Priority | Result |
|---|---|---|---|
| [TC-01](#tc-01) | Home page | High | ✅ Pass |
| [TC-02](#tc-02) | Home page | High | ✅ Pass |
| [TC-03](#tc-03) | Home page | Medium | ✅ Pass |
| [TC-04](#tc-04) | Purchase wizard | High | ✅ Pass |
| [TC-05](#tc-05) | Purchase wizard | High | ✅ Pass |
| [TC-06](#tc-06) | Purchase wizard | High | ✅ Pass |
| [TC-07](#tc-07) | Purchase wizard | Medium | ✅ Pass |
| [TC-08](#tc-08) | Purchase wizard | Medium | ✅ Pass |
| [TC-09](#tc-09) | Purchase wizard | Medium | ✅ Pass |
| [TC-10](#tc-10) | Purchase wizard | Low | ✅ Pass · observation O-1 |
| [TC-11](#tc-11) | Purchase wizard | Low | ✅ Pass |
| [TC-12](#tc-12) | Purchase wizard | Medium | ✅ Pass · observation O-2 |
| [TC-13](#tc-13) | Validity check | High | ✅ Pass · observation O-3 |
| [TC-14](#tc-14) | Info pages | Medium | ✅ Pass |
| [TC-15](#tc-15) | Localisation | Medium | ✅ Pass |
| [TC-16](#tc-16) | Localisation | Medium | ✅ Pass |
| [TC-17](#tc-17) | Accessibility / localisation | Medium | ❌ Fail → [BUG-002](../bug-reports/BUG-002-czech-aria-labels-in-other-languages.md) |
| [TC-18](#tc-18) | Accessibility | Low | ❌ Fail → [BUG-001](../bug-reports/BUG-001-untranslated-alt-text.md) |
| [TC-19](#tc-19) | Responsive | Medium | ✅ Pass |
| [TC-20](#tc-20) | Cookies / privacy | Medium | ✅ Pass |

---

## Home page

### TC-01
**Home page loads in Czech**

| Steps | Expected result | Actual result |
|---|---|---|
| 1. Open https://edalnice.gov.cz | Page redirects to `/cs`, title "Dálniční známka – Oficiální státní e-shop eDalnice.gov.cz", main heading "Elektronická dálniční známka" | As expected |

### TC-02
**Four vignette types with prices are offered**

| Steps | Expected result | Actual result |
|---|---|---|
| 1. Open the home page<br>2. Read the vignette tiles | Tiles for 1 year, 30 days, 10 days and 1 day, each with a full price and an eco price range | 1 year 2 570 Kč (eco 640–1 280 Kč), 30 days 480 Kč (eco 120–240 Kč), 10 days 300 Kč (eco 70–150 Kč), 1 day 230 Kč (eco 50–110 Kč) |

### TC-03
**Each tile links to the purchase with its vignette type**

| Steps | Expected result | Actual result |
|---|---|---|
| 1. Open the home page<br>2. Check the link of each tile | Every tile links to `/cs/jednoduchy-nakup` with its own `chargeTypeId` | Four different `chargeTypeId` values, all pointing to the purchase wizard |

## Purchase wizard – step 1 "Vehicle information"

Test data: `1P35010` is the sample plate the shop itself shows in the placeholder. **"Continue" is never clicked with a valid plate**, so no registry lookup or order is created.

### TC-04
**"Buy a vignette" opens the 5-step wizard**

| Steps | Expected result | Actual result |
|---|---|---|
| 1. On the home page click **Koupit známku** | Wizard opens on step 1 of 5, heading "Informace o vozidle", country preselected "CZ – Česká republika" | As expected |

### TC-05
**Empty plate fields show a format error**

| Steps | Expected result | Actual result |
|---|---|---|
| 1. Open the wizard<br>2. Leave both plate fields empty<br>3. Click **Pokračovat** | Wizard stays on step 1, both fields show an error | Both fields: "Zadejte čísla a písmena, bez mezer, pomlček, diakritiky a speciálních znaků." |

### TC-06
**Mismatched plates are rejected**

| Steps | Expected result | Actual result |
|---|---|---|
| 1. SPZ: `1P35010`<br>2. SPZ pro kontrolu: `1P35011`<br>3. Leave the field | Error about plates not matching | "SPZ se neshodují." shown under the confirmation field |

### TC-07
**Spaces and dashes are removed from the plate**

| Steps | Expected result | Actual result |
|---|---|---|
| 1. Type `1P-35 010` into SPZ | Field value becomes `1P35010` | `1P35010` |

### TC-08
**Lowercase letters are converted to uppercase**

| Steps | Expected result | Actual result |
|---|---|---|
| 1. Type `1p35010` | `1P35010` | `1P35010` |

### TC-09
**Special characters are ignored**

| Steps | Expected result | Actual result |
|---|---|---|
| 1. Type `1P35010!@#` | `1P35010` | `1P35010` |

### TC-10
**Letters with diacritics are not accepted**

| Steps | Expected result | Actual result |
|---|---|---|
| 1. Type `ŘŽ12345` | Diacritics are not accepted (Czech plates do not use them) | Value `12345`: the letters Ř and Ž are silently dropped. See observation O-1. |

### TC-11
**Plate length is limited**

| Steps | Expected result | Actual result |
|---|---|---|
| 1. Type 1 character `A`<br>2. Type 25 characters `1234567890123456789012345` | 1 character is accepted by the field; long input is cut at the maximum length | `A`; `1234567890` (10 characters) |

### TC-12
**"Cancel purchase" on step 1**

| Steps | Expected result | Actual result |
|---|---|---|
| 1. Type `1P35010` into SPZ<br>2. Click **Zrušit nákup** | Purchase is cancelled and the entered data is cleared | Form is reset to an empty step 1, the page stays on the wizard. See observation O-2. |

## Validity check

### TC-13
**Validity check with an empty plate**

| Steps | Expected result | Actual result |
|---|---|---|
| 1. On the home page leave SPZ empty<br>2. Click **Ověřit platnost** | No request is sent, an error asks for the plate | "Zadejte SPZ". See observation O-3. |

## Info pages

### TC-14
**Info pages load**

| Steps | Expected result | Actual result |
|---|---|---|
| Open `/cs/kontakty`, `/cs/kde-plati`, `/cs/otazky-a-odpovedi`, `/cs/osvobozeni`, `/cs/ke-stazeni` | HTTP 200 and a matching heading | 200 for all: "Kontakty", "Mapa zpoplatněných úseků", "Otázky a odpovědi", "Osvobození", "Ke stažení" |

## Localisation

### TC-15
**English version**

| Steps | Expected result | Actual result |
|---|---|---|
| Open `/en` | `<html lang="en">`, English title, menu and heading | "About the Electronic Vignette", menu and tiles in English |

### TC-16
**German version**

| Steps | Expected result | Actual result |
|---|---|---|
| Open `/de` | `<html lang="de">`, German title, menu and heading | "Über die digitale Vignette", menu and tiles in German |

### TC-17
**Accessible names are translated**

| Steps | Expected result | Actual result |
|---|---|---|
| 1. Open `/en` and `/de`<br>2. Inspect `aria-label` of the `<nav>` elements | Labels in the page language, e.g. "Main navigation" | `aria-label="Hlavní navigace"` and `"Navigace v patičce"` in Czech on both pages. **Fail → [BUG-002](../bug-reports/BUG-002-czech-aria-labels-in-other-languages.md)** |

## Accessibility

### TC-18
**Images have meaningful alt text**

| Steps | Expected result | Actual result |
|---|---|---|
| 1. Open `/cs`, `/en`, `/de`<br>2. Inspect `alt` of all images | Every informative image has a human-readable alt text in the page language; decorative images have `alt=""` | Image `cars.webp` in the "Bulk purchase" section has `alt="carsImageAlt"` (a translation key) in all languages. **Fail → [BUG-001](../bug-reports/BUG-001-untranslated-alt-text.md)** |

## Responsive layout

### TC-19
**Mobile layout (375 × 812)**

| Steps | Expected result | Actual result |
|---|---|---|
| Open `/cs` and the wizard in a 375 px wide viewport | No horizontal scrolling, menu collapses into a button, form fields readable (≥ 16 px, so iOS does not zoom in) | Page width 375 px = viewport, "Otevřít menu" button shown, input font 16 px |

## Cookies

### TC-20
**Declining optional cookies**

| Steps | Expected result | Actual result |
|---|---|---|
| 1. Open the site in a fresh session<br>2. Click **Odmítnout** in the cookie banner | Banner closes, the page stays usable | Banner closed, wizard usable |
