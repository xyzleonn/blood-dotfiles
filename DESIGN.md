# Design Language: Blood

Derived from https://blood-lang.org and `anomalyco/blood` (`site/`), as of 2026-12-25.

## In short

Near-black ground, a single accent color (blood red), monospace everywhere, print aesthetic over gloss:
stamped marks, halftone illustrations, generous whitespace. No glossy cards, no decorative gradients.

## Colors

| Role | Value |
|---|---|
| Ground | `#0a0a0a` |
| Surface (command bar) | `#131211` |
| Accent | `#dc1f3a` |
| Accent hover / pressed | `#f23652` / `#c0182f` |
| Warning in accent tone | `#ff4057` |
| Text | `#ffffff` |
| Heading | `#f2f2f2` |
| Secondary text | `#a2a2a2` (narrow: `#8a8a8a`) |
| Muted text | `#686868` |
| Hairline divider | `#262626` / `#1d1d1d` |
| Illustration paper / ink | `#edece7` / `#0c0c0c` |

Syntax colors: keyword `#dc1f3a`, type `#a8a195`, string & number `#d1bc8c`,
punctuation & comment `#686868` (comment italic), code `#e3e1dd`.

## Typography

| Role | Font | Details |
|---|---|---|
| Body & UI | OpenMono Kinky (Anomaly, Iosevka-based) | 15–16 px, line-height 1.65 |
| Section titles | OpenMono Cond 500 | UPPERCASE, 1.3×, tracking `.04em` |
| Wordmark | Anton | red, beside the drop |

Fallback: `Open Mono, IBM Plex Mono, monospace`. Both families (OpenMono and Anton) are licensed under SIL OFL.
Files: `site/vendor/landing-base/public/fonts/` (bundled locally in `fonts/blood/`, including `OpenMono Nerd` Regular/Bold for shell glyphs).

## Signature Marks

**Stamp mark.** Red rectangle (2 px radius in print, `0px` sharp in dotfiles) with a rough displaced edge, dark text `#0a0a0a`, bold, UPPERCASE, tracking `.04em`. Edge produced via SVG filter:
`feTurbulence fractalNoise, baseFrequency .055 .085, 2 octaves` + `feDisplacementMap scale 3.4`. Four seeds (7, 19, 31, 43) so stamps don't repeat identically.

**Wordmark.** Drop and lettering with the same effect, finer:
`baseFrequency .025 .0325, scale 1.9, seed 3`.

**Drop** (viewBox `0 0 1024 1024`):
`M494.75 307.37a20 20 0 0 1 34.5 0L648.24 509.99a158 158 0 1 1-272.48 0Z`
App icon: ground `#0e0e0e`, corner radius 224.

**Halftone illustrations.** Offset dot grid where brightness drives the size of square ink dots (`site/Halftone.ts`). Motifs: moon, clock, disk, airlock.

**Scribble lines.** Slightly jittered connector lines that settle smoothly at the ends (`site/Scribble.ts`).

## Components

- **Tabs:** text only, UPPERCASE, 24 px gap. Inactive 45% opacity, active full with a red underline.
- **Command bar:** flat `#131211` surface, muted `copy` on the right.
- **Links:** red, with `↗`.
- **Action hint:** muted explanation, then red `▸` and white hint text.
- **Status:** word as a stamp (`BOTH OPEN`), muted sentence beside it.
- **Bars:** halftone/dithered red against hatched grey.
- **Diff:** dark red / dark green row backgrounds.

## Layout

- Spacing scale: 8, 16, 32, 64, 128 px.
- Page max width 1200 px, margin `clamp(16px, 4vw, 48px)`.
- Two columns: title on the left (260 px), copy on the right.
- Generous section gaps (72–136 px).
- Small radii (2–6 px; `0px` sharp in `blood-dotfiles`), virtually no shadows.

## Motion & Tone

- Color transitions 120–160 ms, highlights slide 240 ms with `cubic-bezier(.3,.7,.2,1)`.
- Respects `prefers-reduced-motion`.
- Short, dry synthesized clicks (`site/Click.ts`), muteable.

## Voice

Lowercase body prose, short factual sentences, numbers over adjectives,
honest warnings ("early pre-alpha.").

## Do Not Reuse

- The Anomaly footer logo belongs to the company, not to third-party tools.
- The site also contains a pink alternate theme (`Kawaii.css`). This file covers only the red theme.
