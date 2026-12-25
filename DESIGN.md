# Designsprache: Blood

Abgeleitet aus https://blood-lang.org und `anomalyco/blood` (`site/`), Stand 25.12.2026.

## Kurz gesagt

Fast schwarzer Grund, eine einzige Akzentfarbe (Blutrot), Monospace überall, Druck-Optik statt Glanz:
gestempelte Markierungen, gerasterte Illustrationen, viel Luft. Keine Karten, keine Verläufe als Deko.

## Farben

| Rolle | Wert |
|---|---|
| Grund | `#0a0a0a` |
| Fläche (Befehlszeile) | `#131211` |
| Akzent | `#dc1f3a` |
| Akzent Hover / gedrückt | `#f23652` / `#c0182f` |
| Warnung im Akzentton | `#ff4057` |
| Text | `#ffffff` |
| Überschrift | `#f2f2f2` |
| Text zweitrangig | `#a2a2a2` (schmal: `#8a8a8a`) |
| Text leise | `#686868` |
| Trennlinie | `#262626` / `#1d1d1d` |
| Papier / Tinte der Illustrationen | `#edece7` / `#0c0c0c` |

Syntaxfarben: Schlüsselwort `#dc1f3a`, Typ `#a8a195`, String und Zahl `#d1bc8c`,
Satzzeichen und Kommentar `#686868` (Kommentar kursiv), Code `#e3e1dd`.

## Schrift

| Rolle | Schrift | Details |
|---|---|---|
| Text und UI | OpenMono Kinky (Anomaly, auf Iosevka-Basis) | 15–16 px, Zeilenhöhe 1.65 |
| Abschnittstitel | OpenMono Cond 500 | GROSS, 1.3×, Laufweite .04em |
| Wortmarke | Anton | rot, neben dem Tropfen |

Fallback: `Open Mono, IBM Plex Mono, monospace`. Beide Familien stehen unter der SIL OFL.
Dateien: `site/vendor/landing-base/public/fonts/`.

## Markenzeichen

**Stempel-Markierung.** Rotes Rechteck (Radius 2 px) mit unruhigem Rand, darauf Text
`#0a0a0a`, fett, GROSS, Laufweite .04em. Der Rand entsteht im SVG-Filter:
`feTurbulence fractalNoise, baseFrequency .055 .085, 2 Oktaven` plus
`feDisplacementMap scale 3.4`. Vier Seeds (7, 19, 31, 43), damit sich Stempel nicht gleichen.

**Wortmarke.** Tropfen und Schriftzug mit demselben Effekt, feiner:
`baseFrequency .025 .0325, scale 1.9, seed 3`.

**Tropfen** (viewBox 0 0 1024 1024):
`M494.75 307.37a20 20 0 0 1 34.5 0L648.24 509.99a158 158 0 1 1-272.48 0Z`
App-Icon: Grund `#0e0e0e`, Eckenradius 224.

**Raster-Illustrationen.** Versetztes Punktraster, die Helligkeit bestimmt die Größe
quadratischer Tintenpunkte (`site/Halftone.ts`). Motive: Mond, Uhr, Festplatte, Luftschleuse.

**Stift-Linien.** Leicht zittrige Verbindungslinien, an den Enden ruhig (`site/Scribble.ts`).

## Bausteine

- **Tabs:** nur Text, GROSS, Abstand 24 px. Inaktiv 45 % Deckkraft, aktiv voll mit roter Strichlinie.
- **Befehlszeile:** flache Fläche `#131211`, rechts leises `copy`.
- **Links:** rot, mit `↗`.
- **Handlungshinweis:** graue Erklärung, dann rotes `▸` und der Hinweis in Weiß.
- **Zustand:** Wort als Stempel (`BOTH OPEN`), daneben ein Satz in Grau.
- **Balken:** gerastert, Rot gegen schraffiertes Grau.
- **Diff:** Zeilen dunkelrot bzw. dunkelgrün hinterlegt.

## Layout

- Abstände: 8, 16, 32, 64, 128 px.
- Seite maximal 1200 px, Rand `clamp(16px, 4vw, 48px)`.
- Zwei Spalten: links Titel (260 px), rechts Text.
- Große Abstände zwischen Abschnitten (72–136 px).
- Radien klein (2–6 px), so gut wie keine Schatten.

## Bewegung und Ton

- Farbwechsel 120–160 ms, Markierungen gleiten 240 ms mit `cubic-bezier(.3,.7,.2,1)`.
- `prefers-reduced-motion` wird beachtet.
- Klicks sind kurz und trocken (synthetisiert, `site/Click.ts`), abschaltbar.

## Sprache

Kleinschreibung im Fließtext, kurze sachliche Sätze, Zahlen statt Adjektive,
Warnungen offen ausgesprochen ("early pre-alpha.").

## Nicht übernehmen

- Das Anomaly-Logo im Footer gehört der Firma, nicht in eigene Werkzeuge.
- Die Seite enthält auch ein rosa Zweitthema (`Kawaii.css`). Diese Datei beschreibt nur das rote.
