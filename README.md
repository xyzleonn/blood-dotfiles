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

### <img src="assets/h-preview.png" alt="PREVIEW" height="44" />

<p align="center">
  <picture>
    <source media="(prefers-reduced-motion: reduce)" srcset="assets/desktop-preview.jpg">
    <img src="assets/desktop-preview.webp" alt="Blood desktop running live on Hyprland + Quickshell with animated BloodWallFx, Bayer-dithered 4K wallpaper, BloodDrop top bar, LOCAL TIME card, VeinFlow, Cardiac, Drip widgets, and stamped workspaces" width="100%" />
  </picture>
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

### <img src="assets/h-widgets.png" alt="WIDGETS" height="44" />

12 animated Blood desktop widgets in a cohesive Bayer-dithered medical & print aesthetic — **01–06** for live performance telemetry (`Stats.qml`) and **07–12** for clock, calendar, weather, music, tasks, and quick controls.

| Widget | What it shows |
| --- | --- |
| VeinFlow | CPU utilization and a flow speed from 0.7× to 2.8× as load goes from 0% to 100%. |
| Cardiac | Simulated beats per minute. Round `62 + 106 × load`, where load is NVIDIA GPU utilization when available and CPU utilization otherwise, as a fraction from 0 to 1. |
| Blood Bank | Used and total RAM and VRAM in GiB. RAM used is total minus available memory. |
| ECG Scope | CPU utilization over the latest 60 samples, taken about two seconds apart, with the peak and arithmetic mean of those samples. |
| Pressure | NVIDIA-reported GPU power on a 0–300 W gauge, or CPU utilization on a 0–100% gauge when power is unavailable. The power readout can exceed the gauge range. |
| Drip Pump | Simulated drops per minute. Round `28 + 112 × CPU load`, with CPU load as a fraction from 0 to 1. |

CPU utilization comes from the change in aggregate Linux CPU counters between samples, counting idle and I/O wait as idle. GPU readings use the first NVIDIA device reported by `nvidia-smi`.

<p align="center">
  <picture>
    <source media="(prefers-reduced-motion: reduce)" srcset="assets/widgets-showcase.png">
    <img src="assets/widgets-showcase.webp" alt="Blood performance monitor widgets (01–06): VeinFlow, Cardiac, Blood Bank, ECG Scope, Pressure, Drip" width="100%" />
  </picture>
</p>

<p align="center">
  <picture>
    <source media="(prefers-reduced-motion: reduce)" srcset="assets/lifestyle-widgets-showcase.png">
    <img src="assets/lifestyle-widgets-showcase.webp" alt="Blood lifestyle widgets V2 (07–12): Chrono, Calendar, Atmosphere, Vinyl, Checklist, Switches" width="100%" />
  </picture>
</p>

V2 is active for `07–12`.

<p align="center">
  <img src="assets/divider.svg" width="100%" alt="" />
</p>

### <img src="assets/h-inside.png" alt="INSIDE" height="44" />

| path | contents |
|---|---|
| `quickshell/` | standalone shell locked to `"style": "blood"` (no theme selector): detailed `BloodDrop` bar icon, red status icons with state-reactive alerts (`muted`, `dnd`, `offline`, `vpn`), `BloodStamp` workspaces, `Anton` desktop clock, sharp `0px` controls, `BloodFrame` crop marks, lock screen (`LockView`), Polkit prompt (`Prompt`), OSD (`Osd`), and Threadgate window (`VpnWindow`) |
| `rice/blood-icons/` | 65 custom Blood print SVGs + 41 aliases for common Linux apps |
| `rice/icons/` | shared geometric app/category SVGs and `names.json` |
| `icons/Blood/` | sharp `0px` Blood-red folder icon pack (`#dc1f3a` / `#8f1325` / `#0a0a0a` over `Papirus-Dark`) |
| `rice/wallpapers/` | raymarched Bayer-dithered drop wallpapers (`blood.png` 4K, `blood-1440p.png` 2560×1440, `blood-1080p.png` 1920×1080, `blood-tall.png` 1080×1920) with automatic resolution selection |
| `fastfetch/` | proportional high-res ASCII Blood drop logo + Blood-styled `config.jsonc` |
| `fonts/blood/` | `Anton`, `OpenMono Kinky` (Regular/Italic), `OpenMono Condensed Medium`, `OpenMono Nerd` (Regular/Bold) + SIL OFL licenses |
| `hypr/*.lua` | the Hyprland config: keys, window rules, monitors, workspaces |
| `matugen/`, `foot/`, `luciole/`, `spicetify/` | colors and themes for all apps, terminal, file manager, and Spotify |
| `packages.txt` | CachyOS/Arch package list for the shell and helper scripts |
| `hypr/scripts/` | the helpers behind the shell: `ask`, `ai-usage`, `notes`, `calendar`, `screenshot`, `updates` and the rest, plus `app-icons`, `recolor`, `look` |
| `assets/` | raymarched Bayer-4×4 animated (`banner.webp`) and static (`banner.png`) banners, torn red section stamps (`h-*.png`), `desktop-preview.{webp,jpg}`, `widgets-showcase.{webp,png}`, `lifestyle-widgets-showcase.{webp,png}`, `badges.svg`, `divider.svg`, and `icons-showcase.png` |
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

<a id="install"></a>
### <img src="assets/h-install.png" alt="INSTALL" height="44" />

requires **Hyprland >= 0.55** (Lua config) and `[multilib]` enabled (for `lib32-mangohud`). install the packages first (names as on CachyOS, the list is in [`packages.txt`](packages.txt); on plain Arch, packages like `quickshell`, `matugen`, `luciole`, `gpu-screen-recorder`, `lsfg-vk`, and `hyprshutdown` come from CachyOS repos or the AUR, and `spicetify-cli` is optional for Spotify theming):

```sh
sed 's/#.*//; /^[[:space:]]*$/d' packages.txt | sudo pacman -S --needed -
```

then:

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

design language and fonts derived from [Blood](https://blood-lang.org) ([`anomalyco/blood`](https://github.com/anomalyco/blood); see [`DESIGN.md`](DESIGN.md)). `Anton` and `OpenMono` are included under the SIL Open Font License (`fonts/blood/*-OFL.txt`).
