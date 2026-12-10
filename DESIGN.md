---
name: ERP Académico
description: A university notebook that runs the institution: graph paper, navy ink outlines, hard offset shadows, index tabs and stamps.
colors:
  ink: "#0e1233"
  muted-ink: "#444b78"
  paper: "#f4f7ff"
  grid-line: "#dde5fb"
  card: "#ffffff"
  soft-paper: "#eaefff"
  highlight-hover: "#fff3c2"
  logo-blue: "#0a62e6"
  blue-bright: "#0a74ff"
  blue-text: "#0b4fc2"
  marker-yellow: "#ffcf33"
  coral: "#ff5d4a"
  coral-text: "#b3261e"
  green: "#12a066"
  green-text: "#0a6b43"
  violet: "#7b5cff"
  pink: "#ff9ccc"
  teal: "#12b3b8"
  stamp-ok: "#b6f0d4"
  stamp-bad: "#ffc7bf"
  stamp-info: "#bcd8ff"
  stamp-muted: "#e1e5f6"
typography:
  display:
    fontFamily: "Bricolage Grotesque, Segoe UI, system-ui, sans-serif"
    fontSize: "clamp(2rem, 3.4vw, 3rem)"
    fontWeight: 800
    lineHeight: 1.05
    letterSpacing: "-0.035em"
  headline:
    fontFamily: "Bricolage Grotesque, Segoe UI, system-ui, sans-serif"
    fontSize: "1.15rem"
    fontWeight: 800
    letterSpacing: "-0.015em"
  numeric:
    fontFamily: "Bricolage Grotesque, Segoe UI, system-ui, sans-serif"
    fontSize: "clamp(1.3rem, 2.2vw, 1.8rem)"
    fontWeight: 800
    lineHeight: 1.1
  body:
    fontFamily: "Atkinson Hyperlegible Next, Segoe UI, system-ui, sans-serif"
    fontSize: "0.95rem"
    fontWeight: 400
    lineHeight: 1.5
  label:
    fontFamily: "Atkinson Hyperlegible Next, Segoe UI, system-ui, sans-serif"
    fontSize: "0.78rem"
    fontWeight: 800
    letterSpacing: "0.06em"
rounded:
  sm: "6px"
  md: "8px"
  lg: "10px"
  xl: "14px"
spacing:
  xs: "4px"
  sm: "8px"
  md: "16px"
  lg: "24px"
  xl: "32px"
components:
  button-primary:
    backgroundColor: "{colors.logo-blue}"
    textColor: "{colors.card}"
    rounded: "{rounded.md}"
    padding: "8px 15px"
  button-primary-hover:
    backgroundColor: "#0b55c8"
  button-secondary:
    backgroundColor: "{colors.card}"
    textColor: "{colors.ink}"
    rounded: "{rounded.md}"
    padding: "8px 15px"
  button-secondary-hover:
    backgroundColor: "{colors.highlight-hover}"
  button-danger:
    backgroundColor: "{colors.coral}"
    textColor: "{colors.ink}"
    rounded: "{rounded.md}"
    padding: "8px 15px"
  nav-link-active:
    backgroundColor: "{colors.marker-yellow}"
    textColor: "{colors.ink}"
    rounded: "{rounded.md}"
    padding: "6px 11px"
  input:
    backgroundColor: "{colors.card}"
    textColor: "{colors.ink}"
    rounded: "{rounded.md}"
  card:
    backgroundColor: "{colors.card}"
    textColor: "{colors.ink}"
    rounded: "{rounded.lg}"
    padding: "14px"
  panel:
    backgroundColor: "{colors.card}"
    textColor: "{colors.ink}"
    rounded: "{rounded.lg}"
    padding: "28px 22px 20px"
  hero:
    backgroundColor: "{colors.logo-blue}"
    textColor: "{colors.card}"
    rounded: "{rounded.xl}"
    padding: "26px 30px"
  table-header:
    backgroundColor: "{colors.ink}"
    textColor: "{colors.card}"
    padding: "11px 14px"
  table-tools:
    backgroundColor: "{colors.marker-yellow}"
    textColor: "{colors.ink}"
    padding: "13px 16px"
  stamp-ok:
    backgroundColor: "{colors.stamp-ok}"
    textColor: "{colors.ink}"
    rounded: "{rounded.sm}"
    padding: "2px 9px"
  stamp-bad:
    backgroundColor: "{colors.stamp-bad}"
    textColor: "{colors.ink}"
    rounded: "{rounded.sm}"
    padding: "2px 9px"
  stamp-info:
    backgroundColor: "{colors.stamp-info}"
    textColor: "{colors.ink}"
    rounded: "{rounded.sm}"
    padding: "2px 9px"
  dialog-heading:
    backgroundColor: "{colors.marker-yellow}"
    textColor: "{colors.ink}"
    padding: "13px 20px"
---

# Design System: ERP Académico

## Overview

**Creative North Star: "The Notebook That Runs the University"**

The system is a university cuaderno that happens to run enrollments and grade sheets. The ground is cool graph paper (28px grid, with a coral margin line down the workspace); the shell is a blue notebook cover with spiral holes; every object is outlined in navy ink at 2px and sits on a hard offset shadow, as if cut from card and stuck onto the page. Colour is flat and assigned by role, never gradated. It deliberately is not a grey SaaS admin and not a dark glass dashboard.

Density is that of an operating tool: standard Bootstrap controls (tables, forms, dialogs, pagination) restyled, not replaced. The world contributes type, palette, outline-and-shadow grammar, and two signature moves: index tabs that colour-code cards and panels, and stamp-style statuses. Geometric figures (circle, triangle, semicircle, rounded square) are decoration reserved for the dashboard hero and the login cover.

**Key Characteristics:**
- Navy ink (#0e1233) is the only outline, shadow and header colour; nothing is grey-bordered.
- Blue is the committed shell colour (sidebar, hero, primary buttons); yellow marks "you are here" and "this is a tool row".
- Hard offset shadows that collapse on press; no blur anywhere.
- Colour identifies category (tabs, bars, metric icons), never severity; severity is a stamp.
- Hyperlegible body type with heavy display headings.

## Colors

A cool blue-and-ink base with five flat marker colours used as category and status roles.

### Primary
- **Logo Blue** (#0a62e6): the shell. Sidebar, dashboard hero, login cover, primary buttons, checked checkboxes. Matches the ERP Académico logo square.
- **Bright Blue** (#0a74ff): default tab and bar colour when no category colour applies; tab for first card in a grid.
- **Link Blue** (#0b4fc2): text links and icon glyphs on white; the AA-safe blue for text.

### Secondary
- **Marker Yellow** (#ffcf33): active navigation tab, table toolbar, dialog header, notification toast, avatar, search shortcut key, text selection. It always means "the thing you are working in" or "a control row".
- **Coral** (#ff5d4a): danger buttons, error toast, margin line (at 40% alpha), the highest-priority bar and the "full" occupancy bar. Text version is **Coral Text** (#b3261e) for errors and low grades.
- **Green** (#12a066): optimum meter fill, positive bar, tab. Text version **Green Text** (#0a6b43) for passing grades.

### Tertiary
- **Violet** (#7b5cff), **Pink** (#ff9ccc), **Teal** (#12b3b8): category-only colours for tabs and occupancy bars. Never used for text or status.
- Metric icon tints (#7db4ff, #6fe0b0, #c4b5ff) are lighter variants used inline on the four dashboard metrics and their tabs.

### Neutral
- **Navy Ink** (#0e1233): all text, every outline, every shadow, table header fill, backdrop (at 65%).
- **Muted Ink** (#444b78): secondary text, captions.
- **Graph Paper** (#f4f7ff) with **Grid Line** (#dde5fb): page ground.
- **Card White** (#ffffff): every raised surface. **Soft Paper** (#eaefff): pagination bars, dialog footers, progress tracks.
- **Highlight Hover** (#fff3c2): row, menu and ghost-button hover.
- **Stamp fills**: ok #b6f0d4, bad #ffc7bf, info #bcd8ff, muted #e1e5f6.

### Named Rules
**The Ink Rule.** Every outline is 2px navy ink and every shadow is navy ink. A coloured or grey border is a bug; colour lives inside the outline.
**The Role-Not-Gradient Rule.** Colours are flat fills assigned to a role (shell, active, danger, category). No gradients, no tints on tints.
**The Text-Blue Rule.** Bright and Logo Blue are fills. Blue text on white uses Link Blue (#0b4fc2); red and green text use the dark text variants.

## Typography

**Display Font:** Bricolage Grotesque (with Segoe UI, system-ui)
**Body Font:** Atkinson Hyperlegible Next (with Segoe UI, system-ui)

**Character:** A characterful, heavy grotesque for headings and big numbers against a hyperlegible humanist body made for reading tables and small data. Both are self-hosted woff2 (latin and latin-ext) with swap. Tabular numerals are on globally so grades and counts align.

### Hierarchy
- **Display** (800, clamp 2rem-3rem, 1.05, -0.035em): page h1; login h1 goes larger (clamp 2.6rem-5rem).
- **Hero score** (800, clamp 3.2rem-5rem, 1, -0.04em): the period average in the dashboard hero.
- **Headline** (800, 1.15rem, -0.015em): h2 panel and dialog titles; card h3 at 1.08rem.
- **Numeric** (800, clamp 1.3rem-1.8rem, 1.1): metric values, mini-stats at 1.15rem.
- **Body** (400, 0.95rem, ~1.5): everything else; table cells 0.92rem; headings' description capped at 67ch.
- **Label** (800, 0.78rem, +0.06em, uppercase): table column headers on the navy band. Sidebar group labels (0.72rem, +0.09em, uppercase, white) follow the same pattern.

### Named Rules
**The Two-Voices Rule.** Bricolage speaks only in headings, big numbers, and avatar initials; Atkinson carries all running text, labels and data.

## Layout

An operate shell: fixed-height white top bar (66px, three columns: logo at sidebar width, module search up to 440px, account at right), a 236px blue sidebar that sticks beneath it, and a paper workspace with content centred at a max of 1540px, padded 32px/48px. Spacing is Bootstrap-scale multiples of 4px (gaps 8, 10, 12, 14, 16, 18, 20, 24).

The dashboard stacks a hero (1.35fr text, .9fr meter card), a four-up metrics row (gap 16px), then a two-column panel row (1.18fr/1fr). Card grids use auto-fill at 290px minimum. Page headers are a flex row with the h1 left and primary actions at the right, wrapping on narrow widths.

Responsive: at 1120px the nav narrows to 214px; at 880px metrics go two-up and panels single-column; at 760px the sidebar becomes an off-canvas drawer (84vw, max 280px) behind a menu toggle, the margin line and grid-in-workspace drop, and search collapses to an icon; at 600px the hero stacks and login becomes a single column; at 380px the logo reduces to its mark. Coarse pointers get 44px minimum targets. Tables scroll horizontally with a minimum width (565px; grade grid 720px).

## Elevation & Depth

Depth is entirely hard offset shadow plus outline; there is no blur, no glow and no tonal layering beyond white-on-paper. Resting objects carry 3-4px offsets; the hero and login copy carry 7px; dialogs 8px.

### Shadow Vocabulary
- **Small** (`box-shadow: 3px 3px 0 #0e1233`): buttons, search field, active nav tab, hero meter card.
- **Standard** (`4px 4px 0 #0e1233`): cards, panels, metrics, account menu, toast.
- **Large** (`7px 7px 0 #0e1233`): dashboard hero, login intro card. Dialog uses `8px 8px 0`.
- **Micro** (`2px 2px 0`): small buttons, chips, mobile menu toggle.
- **Focus-ink** (`3px 3px 0 #0a62e6`, coral when invalid): form fields on focus; the shadow turns blue instead of a glow.

### Named Rules
**The Press Rule.** Interactive objects lift on hover (translate -1px,-1px, shadow grows one step) and sink on press (translate +3px,+3px, shadow to 0). Static objects never move. Reduced-motion removes the translation.
**The No-Blur Rule.** Shadows are solid ink with zero blur radius. Only the mobile drawer uses a 33%-alpha solid offset.

## Shapes

Softly squared: 8px on controls, 10px on cards and panels, 14px on hero, login blocks and dialogs, 6px on stamps, 50% on avatars and the hero circle. Everything is outlined at 2px (1.5px on stamps and the keycap). Signature silhouettes:

- **Index tab:** a 54-64px x 11-14px strip hanging from the top edge of a card, filled with its category colour, outlined, flat top, 8px bottom corners.
- **Spiral:** a column of 20px-pitch-36px holes (paper-coloured dots ringed in ink) running down the sidebar's right edge; on login the same column runs down the form side in blue.
- **Geometric figures:** circle (yellow), triangle (coral), semicircle (pink), tilted rounded square (green), always outlined, clipped by the container edge; only on the dashboard hero (circle, triangle) and the login cover (all four).

## Components

### Buttons
- **Shape:** 8px radius, 2px ink border, small ink shadow, bold weight (700).
- **Primary:** Logo Blue fill, white text, ink border; hover darkens to #0b55c8. One per page, at the top right of the page header.
- **Secondary:** white fill, ink text; hover Highlight Hover, active Marker Yellow.
- **Danger:** Coral fill, ink text (not white).
- **Disabled:** flat, no shadow, pale fill (#dfe3f3 / #eef0f9) with #7c82ab border.
- **Icon button:** 36px, transparent; hover fills yellow with ink border; delete variant fills coral.

### Navigation
The notebook cover: Logo Blue sidebar, white text, 40px rows, 8px radius, group labels in white uppercase. Hover is a 18%-white wash. **Active tab** is a Marker Yellow row with ink outline, small shadow, ink text at weight 800, shifted 3px right (aria-current). Focus ring turns yellow on blue grounds.

### Top bar and search
White bar with a 2px ink bottom edge. Quick search is an outlined, shadowed field with a yellow keycap hint; it opens a dialog of navigation results (hover = Highlight Hover with ink outline). Account is an avatar chip (yellow circle with initials) opening a bordered, shadowed menu.

### Inputs / Fields
White, 2px ink border, 8px radius. Focus: cream fill (#fffdf0) and a blue offset shadow (3px 3px 0), no glow. Invalid: coral-text border and coral offset shadow with plain-Spanish message below in bold coral text. Disabled: pale fill, #7c82ab border. Checkboxes are 1.2em, ink-bordered, blue when checked.

### Tables
A table panel is a white outlined box with the standard shadow. Above it a **yellow tool bar** (search, filters, status text). Headers sit on a solid **navy band**: white, uppercase, 0.78rem, tracked. Rows: 11px/14px padding, hairline #c6cff0 dividers, Highlight Hover on hover or focus-within, last column right-aligned with row actions. Footer is a Soft Paper pagination bar with an ink top edge.

### Stamps (status)
Small uppercase bordered pills, 6px radius, 1.5px ink border, ink text at 800: ok (mint), bad (blush), info (sky), muted (lavender grey). A status is always a stamp, never bare coloured text; text-only grades use Green Text / Coral Text.

### Index-tab cards and panels
Metrics, dashboard panels and section cards each carry a coloured tab on the top edge. Metric tabs run blue, mint, yellow, lilac; dashboard panels coral then violet; section cards cycle blue, yellow, coral, green, violet, pink. The tab encodes faculty/subject/category and nothing else.

### Dashboard hero and meter
Logo Blue block, 14px radius, large shadow, white text, yellow circle and coral triangle overlapping the top edge (settle-in animation 520-640ms). A white inset card holds a native `meter` (ink-bordered track; green / yellow / coral fills). Progress bars in panels use native `progress` with category colour fills.

### Dialogs
Ink-outlined, 14px radius, 8px shadow, 580px wide, ink-65% backdrop. Yellow header band, white body, Soft Paper action footer, 200ms rise-in.

### Chips and toast
Chips: white, outlined, 8px, 2px shadow, with a small icon-button to remove. Toast: yellow (coral on error), bottom-right, outlined and shadowed, bold text.

### Login
Split cover: Logo Blue intro with logo in a white outlined plate, four geometric shapes, and a white copy card tilted -1.2deg (untilted on phones); right side graph paper with a blue spiral column and a white outlined form hanging a yellow tab from its top edge.

## Do's and Don'ts

### Do:
- **Do** outline every raised object at 2px #0e1233 and give it a zero-blur ink offset shadow from the shadow vocabulary.
- **Do** colour-code categories (faculty, subject, panel) with an index tab or bar fill from the marker palette, and keep severity in stamps.
- **Do** use Marker Yellow only for the active nav tab, tool rows, dialog headers, toasts and keycaps.
- **Do** put the single primary solid-blue button at the top right of the page header.
- **Do** show rule rejections as plain Spanish text in the form error block (coral text on #ffe6e2, ink-coral border) or the coral toast.
- **Do** use Link Blue / Coral Text / Green Text for coloured text on white, and keep focus outlines at 3px (blue on light, yellow on blue).
- **Do** keep geometric figures to the dashboard hero and login cover.

### Don't:
- **Don't** use grey borders, soft blurred shadows, gradients or glass; they belong to the worlds this system refuses.
- **Don't** use marker colours (violet, pink, teal) for text or status.
- **Don't** move static elements; only buttons, metric links and the search field lift and press.
- **Don't** add decorative geometric shapes to data screens.
- **Don't** replace Bootstrap controls with custom widgets; restyle them with the tokens above.

## Defects carried, not canonized
The build still pulls a few icons from the Bootstrap Icons glyph font (search, chevron, key, list, logout) alongside the 25-symbol inline SVG sprite; the sprite is the system icon language and glyph icons are not a rule for new surfaces.
