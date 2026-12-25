<p align="center">
  <picture>
    <source media="(prefers-reduced-motion: reduce)" srcset="assets/banner.png">
    <img src="assets/banner.webp" alt="BLOOD DOTFILES — standalone print-inspired rice for Hyprland and Quickshell with a raymarched Bayer-dithered 3D blood droplet" width="100%" />
  </picture>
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

### <img src="assets/h-icons.png" alt="ICONS" height="44" />

106 bespoke geometric vector icons (`65` custom glyphs + `41` aliases) on elevated `#121110` tiles with `#3a3533` hairline borders, `#dc1f3a` corner crop ticks, and subtle halftone dots — crisp at every dock and bar size.

<p align="center">
  <img src="assets/icons-showcase.png" alt="Blood custom SVG icon pack showcase" width="100%" />
</p>

Un-crafted apps (such as Steam games) automatically get a clean `#f2f0eb` monochrome fallback inside the same Blood frame and red crop ticks.

<p align="center">
  <img src="assets/divider.svg" width="100%" alt="" />
</p>

### <img src="assets/h-inside.png" alt="INSIDE" height="44" />

| path | contents |
|---|---|
| `quickshell/` | standalone shell locked to `"style": "blood"` (no theme selector): detailed `BloodDrop` bar icon, red status icons with state-reactive alerts (`muted`, `dnd`, `offline`, `vpn`), `BloodStamp` workspaces, `Anton` desktop clock, sharp `0px` controls, `BloodFrame` crop marks, lock screen (`LockView`), Polkit prompt (`Prompt`), OSD (`Osd`), and Threadgate window (`VpnWindow`) |
| `rice/blood-icons/` | 65 custom Blood print SVGs + 41 aliases for common Linux apps |
| `icons/Blood/` | sharp `0px` Blood-red folder icon pack (`#dc1f3a` / `#8f1325` / `#0a0a0a` over `Papirus-Dark`) |
| `rice/wallpapers/` | `blood.png` (1920×1080) and `blood-tall.png` (1080×1920) halftone drop wallpapers |
| `fastfetch/` | proportional high-res ASCII Blood drop logo + Blood-styled `config.jsonc` |
| `fonts/blood/` | `Anton`, `OpenMono Kinky` (Regular/Italic), `OpenMono Condensed Medium`, `OpenMono Nerd` (Regular/Bold) + SIL OFL licenses |
| `hypr/scripts/` | `app-icons`, `recolor`, `look` |
| `assets/` | raymarched Bayer-4×4 animated (`banner.webp`) and static (`banner.png`) banners, torn red section stamps (`h-*.png`), `badges.svg`, `divider.svg`, and `icons-showcase.png` |
| `install.sh` | non-destructive installer with timestamped backups |

<p align="center">
  <img src="assets/divider.svg" width="100%" alt="" />
</p>

### <img src="assets/h-palette.png" alt="PALETTE" height="44" />

| role | hex | notes |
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

### <img src="assets/h-install.png" alt="INSTALL" height="44" />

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

### <img src="assets/h-license.png" alt="LICENSE" height="44" />

design language derived from [blood-lang.org](https://blood-lang.org) (see [`DESIGN.md`](DESIGN.md)). readme art inspired by [vein](https://github.com/dudumiranda3105/vein), [muoi](https://github.com/louishuyng/muoi), and [bloodyframes](https://github.com/tuancookiez-hub/bloodyframes). `Anton` and `OpenMono` are included under the SIL Open Font License (`fonts/blood/*-OFL.txt`).
