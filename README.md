<p align="center">
  <img src="assets/banner-animated.svg" alt="Blood Dotfiles" width="100%" />
</p>

<p align="center">
  <img src="assets/badges.svg" alt="Hyprland · Quickshell · 106 SVG Icons · 0px · SIL OFL" />
</p>

<p align="center">
  standalone print-inspired desktop rice for <strong>hyprland + quickshell</strong>.<br/>
  near-black ground (<code>#0a0a0a</code>) · one accent (<code>#dc1f3a</code>) · sharp <code>0px</code> corners · hairline crop marks · halftone ink.
</p>

<p align="center">
  <img src="assets/divider.svg" width="100%" alt="" />
</p>

## `▸` icons

106 bespoke geometric vector icons (`65` custom glyphs + `41` aliases) on elevated `#121110` tiles with `#3a3533` hairline borders, `#dc1f3a` corner crop ticks, and subtle halftone dots — crisp at every dock and bar size.

<p align="center">
  <img src="assets/icons-showcase.png" alt="Blood custom SVG icon pack showcase" width="100%" />
</p>

Un-crafted apps (such as Steam games) automatically get a clean `#f2f0eb` monochrome fallback inside the same Blood frame and red crop ticks.

<p align="center">
  <img src="assets/divider.svg" width="100%" alt="" />
</p>

## `▸` what's inside

| path | contents |
|---|---|
| `quickshell/` | standalone shell locked to `"style": "blood"` (no theme selector): detailed `BloodDrop` bar icon, red status icons with state-reactive alerts (`muted`, `dnd`, `offline`, `vpn`), `BloodStamp` workspaces, `Anton` desktop clock, sharp `0px` controls, `BloodFrame` crop marks, lock screen (`LockView`), Polkit prompt (`Prompt`), OSD (`Osd`), and Threadgate window (`VpnWindow`) |
| `rice/blood-icons/` | 65 custom Blood print SVGs + 41 aliases for common Linux apps |
| `icons/Blood/` | sharp `0px` Blood-red folder icon pack (`#dc1f3a` / `#8f1325` / `#0a0a0a` over `Papirus-Dark`) |
| `rice/wallpapers/` | `blood.png` (1920×1080) and `blood-tall.png` (1080×1920) halftone drop wallpapers |
| `fastfetch/` | proportional high-res ASCII Blood drop logo + Blood-styled `config.jsonc` |
| `fonts/blood/` | `Anton`, `OpenMono Kinky` (Regular/Italic), `OpenMono Condensed Medium`, `OpenMono Nerd` (Regular/Bold) + SIL OFL licenses |
| `hypr/scripts/` | `app-icons`, `recolor`, `look` |
| `assets/` | animated (`banner-animated.svg`) and static (`banner-static.svg`) Blood banners, `badges.svg`, `divider.svg`, and `icons-showcase.png` |
| `install.sh` | non-destructive installer with timestamped backups |

<p align="center">
  <img src="assets/divider.svg" width="100%" alt="" />
</p>

## `▸` palette

| role | hex | preview |
|---|---|---|
| ground | `#0a0a0a` | near-black base |
| surface | `#131211` | command bars & cards |
| high | `#1d1d1d` | hover / raised |
| hairline | `#262626` | 1px print borders |
| primary | `#dc1f3a` | blood-red stamps & accents |
| hover | `#f23652` | active highlight |
| error | `#ff4057` | muted / offline / alerts |
| text | `#f2f2f2` | primary ink |
| muted | `#a2a2a2` | secondary ink |
| secondary | `#a8a195` | type / warm grey |
| tertiary | `#d1bc8c` | string / warm sand |

<p align="center">
  <img src="assets/divider.svg" width="100%" alt="" />
</p>

## `▸` static banner

Prefer no motion? Swap the top image to `assets/banner-static.svg`:

<p align="center">
  <img src="assets/banner-static.svg" alt="Blood Dotfiles (static)" width="100%" />
</p>

<p align="center">
  <img src="assets/divider.svg" width="100%" alt="" />
</p>

## `▸` install

dependencies (arch / cachyos):
`quickshell` · `hyprland` · `imagemagick` · `librsvg` · `jq` · `papirus-icon-theme` · `fastfetch` · `matugen`

```sh
git clone https://github.com/xyzleonn/blood-dotfiles.git
cd blood-dotfiles
chmod +x install.sh
./install.sh
```

existing files are backed up automatically to `~/.local/state/blood-dotfiles-backup/<timestamp>/`. restart quickshell or log back in after installing.

<p align="center">
  <img src="assets/divider.svg" width="100%" alt="" />
</p>

<p align="center">
  <sub>design language derived from <a href="https://blood-lang.org">blood-lang.org</a> (see <a href="DESIGN.md">DESIGN.md</a>). fonts under sil ofl.</sub>
</p>
