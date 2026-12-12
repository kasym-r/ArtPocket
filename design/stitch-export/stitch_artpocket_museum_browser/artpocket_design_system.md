---
name: "ArtPocket — After Hours in the Museum"
description: "An image-first, dark-mode mobile design system for browsing Art Institute of Chicago artworks with translucent glass chrome and dynamic artwork-derived tinting."
---

## Overview

ArtPocket is a mobile museum companion designed around the mood of **after hours in the museum**. The interface recedes into deep ink so that paintings, woodblock prints, and sculptures command the screen in full-bleed proportions. Rather than feeling like an institutional catalog or a generic Material template, ArtPocket borrows the quiet confidence of a modern photo or cinema app: thin, blurred glass chrome floating over luminous art, high-contrast editorial serif titles, and an adaptive ambient tint drawn from the artwork currently in focus.

## Colors

ArtPocket is a dark-mode-native experience anchored on deep gallery ink (`#101418`), raised slate surfaces (`#1A2026`), and subtle hairlines (`#2A323A`). Primary typography uses warm archival paper (`#F2F0EB`) paired with cool pewter (`#A7AEB5`) for secondary attribution.

There is **no fixed brand accent color**. Each screen derives its subtle ambient tint from the artwork featured on it—for example, a cool cerulean wash on a Monet waterlily study or a deep crimson wash on a Rothko canvas. Translucent glass chrome uses `60%` opacity deep ink (`bg-surface/60`) with backdrop blur over imagery.

```yaml
colors:
  surface: "#101418"
  on-surface: "#F2F0EB"
  surface-container-low: "#14191E"
  surface-container: "#1A2026"
  surface-container-high: "#222930"
  on-surface-variant: "#A7AEB5"
  on-surface-reading: "#D9D6CF"
  outline: "#2A323A"
  primary: "#F2F0EB"
  on-primary: "#101418"
  secondary: "#1A2026"
  on-secondary: "#F2F0EB"
  error: "#FFB4AB"
  on-error: "#690005"
  light-surface: "#F6F4EF"
  light-surface-container-low: "#EFECE6"
  light-surface-container: "#FFFFFF"
  light-surface-container-high: "#E8E4DC"
  light-on-surface: "#1B1E22"
  light-on-surface-variant: "#5E646B"
  light-on-surface-reading: "#343940"
  light-outline: "#DEDAD2"
  light-primary: "#1B1E22"
  light-on-primary: "#F6F4EF"
```

## Typography

Display headings, headlines, and artwork titles use **Newsreader** (display optical size); artwork titles are always set in *italic* at weight `400`, with `-0.5%` (`-0.005em`) letter spacing on large sizes. Artwork descriptions on detail views use **Newsreader** regular (text optical size) at `17px` with `1.6` line height in `#D9D6CF` (`on-surface-reading`). All UI chrome, navigation labels, artist names, buttons, and general body copy use **Schibsted Grotesk** (weights `400` and `500`, with `600` for buttons) in clean sentence case.

```yaml
typography:
  display-lg:
    fontFamily: "Newsreader"
    fontSize: 44px
    fontWeight: 400
    lineHeight: 48px
    letterSpacing: -0.005em
  display-lg-mobile:
    fontFamily: "Newsreader"
    fontSize: 32px
    fontWeight: 400
    lineHeight: 35px
    letterSpacing: -0.005em
  headline-lg:
    fontFamily: "Newsreader"
    fontSize: 36px
    fontWeight: 400
    lineHeight: 39px
    letterSpacing: -0.005em
  headline-lg-mobile:
    fontFamily: "Newsreader"
    fontSize: 28px
    fontWeight: 400
    lineHeight: 31px
    letterSpacing: -0.005em
  headline-md:
    fontFamily: "Newsreader"
    fontSize: 22px
    fontWeight: 400
    lineHeight: 25px
    letterSpacing: -0.005em
  title-lg:
    fontFamily: "Newsreader"
    fontSize: 19px
    fontWeight: 400
    lineHeight: 22px
    letterSpacing: 0px
  editorial-prose:
    fontFamily: "Newsreader"
    fontSize: 17px
    fontWeight: 400
    lineHeight: 1.6
    letterSpacing: 0px
  title-sm:
    fontFamily: "Schibsted Grotesk"
    fontSize: 14px
    fontWeight: 500
    lineHeight: 18px
    letterSpacing: 0px
  body-md:
    fontFamily: "Schibsted Grotesk"
    fontSize: 14px
    fontWeight: 400
    lineHeight: 20px
    letterSpacing: 0px
  label-lg:
    fontFamily: "Schibsted Grotesk"
    fontSize: 13px
    fontWeight: 600
    lineHeight: 16px
    letterSpacing: 0px
  label-sm:
    fontFamily: "Schibsted Grotesk"
    fontSize: 12px
    fontWeight: 500
    lineHeight: 15px
    letterSpacing: 0px
```

## Layout & Spacing

Designed for a `390x844` Android mobile viewport with generous edge breathing room (`20px` horizontal page margin) and an `8px` / `4px` rhythmic spacing scale. Artworks in the Discover feed appear in a 2-column masonry grid preserving each piece's true aspect ratio rather than forcing uniform crops.

```yaml
spacing:
  gutter-xs: 4px
  gutter-sm: 8px
  gutter-md: 12px
  gutter-lg: 16px
  gutter-xl: 24px
  page-margin: 20px
  section: 28px
```

## Elevation & Depth

Depth is achieved through **translucent glassmorphism** and **tonal surface steps**—never heavy grey drop shadows. Floating controls (such as the "Save" glass pill, collection chips, and the floating pill bottom navigation bar) sit on `bg-surface/60 backdrop-blur-xl` with a delicate `1px` `border-outline` hairline.

## Shapes

Generous, gallery-soft corners anchor the imagery: `24px` (`rounded-xl`) on the featured Artwork of the Day card, `20px` (`rounded-lg`) on masonry artwork cards, and full pills (`rounded-full`) on buttons, collection chips, and the floating bottom navigation bar.

```yaml
rounded:
  sm: 8px
  DEFAULT: 12px
  md: 16px
  lg: 20px
  xl: 24px
  full: 9999px
```

## Motion & Micro-interaction

Interactions feel calm and deliberate, like stepping quietly through a darkened gallery. State transitions settle swiftly without bounce, and nothing loops or pulses decoratively.

```yaml
motion:
  state-change:
    duration: 140ms
    delay: 0ms
    timingFunction: ease-out
  surface-enter:
    duration: 240ms
    delay: 0ms
    timingFunction: cubic-bezier(0.2, 0, 0, 1)
  surface-exit:
    duration: 160ms
    delay: 0ms
    timingFunction: cubic-bezier(0.3, 0, 1, 1)
```

## Voice & Content Strategy

Copy is quiet, curated, and sentence-case throughout.

- **Strict avoidances:** Never use all-caps labels, `"A · B · C"` middot metadata strings, gradient blobs, neon accents, identical uniform cards with grey shadows, or emoji.
- **Attribution format:** Display the artist name in geometric sans (`Schibsted Grotesk`) and the artwork title in *italic* editorial serif (`Newsreader`).
- **Action labels:** Concise, direct verbs (`Save`, `Saved`, `Explore`, `Discover`).

## Components

Component implementations live as individual HTML sticker sheet files in
`components/`. Each file contains the canonical, styled HTML components with
`<!-- COMPONENT: name -->` comment markers. Read each file before use.

- **Button** → `@components/button.html` — `button-primary`, `button-icon`, `button-with-icon`
- **Card** → `@components/card.html` — `card-elevated`, `card-action`, `card-interactive`, `card-interactive-2`
- **Chip** → `@components/chip.html` — `chip-action`, `chip-input`, `chip-with-icon`
- **Tabs** → `@components/tabs.html` — `tabs-horizontal`, `tabs-with-icon`
- **Typography** → `@components/typography.html` — `typography-display`, `typography-body`, `typography-label`
