<div align="center">

<img src="https://capsule-render.vercel.app/api?type=waving&height=200&color=gradient&customColorList=12,20,24&text=KALEIDOSCOPE&fontSize=60&fontColor=ffffff&fontAlignY=38&desc=the%20control%20center%20Plasma%20should%20have%20shipped%20with&descSize=18&descAlignY=60" alt="Kaleidoscope" width="100%"/>

**Search. Theme. Wallpaper. Toggle. Monitor. Vibe.**<br>
One popup for your entire KDE Plasma 6 desktop, with a live audio visualizer and real weather rolling over the glass.

<br>

![Plasma 6](https://img.shields.io/badge/Plasma-6-00f0ff?style=for-the-badge&logo=kde&logoColor=white&labelColor=0d0d1a)
![Qt 6](https://img.shields.io/badge/Qt-6-ff2bd6?style=for-the-badge&logo=qt&logoColor=white&labelColor=0d0d1a)
![C++ + QML](https://img.shields.io/badge/C++%20%2B%20QML-b967ff?style=for-the-badge&labelColor=0d0d1a)
![License](https://img.shields.io/badge/license-MIT-05ffa1?style=for-the-badge&labelColor=0d0d1a)
![Terra](https://img.shields.io/badge/packaged%20on-Terra-ff9d3b?style=for-the-badge&labelColor=0d0d1a)

<br>

🎉 **Kaleidoscope is now officially packaged on [Terra](https://docs.terrapkg.com)!** Install it and get updates straight from `dnf`. [Jump to install →](#-install)

<br>

[**Install**](#-install) &nbsp;•&nbsp; [**Features**](#-what-you-get) &nbsp;•&nbsp; [**Keyboard**](#-keyboard-first) &nbsp;•&nbsp; [**Theming**](#-it-matches-your-desktop) &nbsp;•&nbsp; [**Troubleshooting**](#-troubleshooting)

</div>

<!-- Drop a screenshot or GIF here:
<p align="center"><img src="docs/hero.png" width="85%"></p>
-->

---

## ⚡ What you get

Hit one button and the whole desktop is under your fingers.

<table>
<tr>
<td width="50%" valign="top">

### 🔎 Search that finds everything
A single bar backed by **KRunner**: apps, System Settings pages, files, calculator, unit conversion, windows, and every runner you've enabled. Type a panel name (`themes`, `wifi`, `shutdown`) and it jumps straight there.

### 🎨 Themes
Every installed color scheme in a live-preview grid. Filter All / Dark / Light, flip light and dark in one click, and pick Plasma accent colors.

### 🖼 Wallpapers
Thumbnail grid of your wallpaper folder. Click one and it's your desktop. Subfolders are optional, so it only shows what you point it at.

### 🎚 Quick controls
Wi-Fi, Bluetooth, night light, keep awake, power profile, volume and brightness. Tiles gray out and tell you why if a tool or device is missing.

</td>
<td width="50%" valign="top">

### 🎛 Audio visualizer
Mirrored bars with peak caps and glow, driven by **cava**, in your palette colors. Draw them over your live wallpaper, even in the panel icon.

### 📊 Live system monitor
Dial or slim-bar gauges for CPU, memory, GPU, temperature and battery (⚡ while charging), plus network sparklines.

### 🎵 Now playing
Any MPRIS player, with big album art, progress and full controls. A dedicated **Audio** tab gives you master volume, output device and a per-app volume slider and mute.

### 🌦 Weather that's actually in the UI
Live temperature and conditions, plus rain, snow, thunderstorm and fog effects that lean with the real wind and scale with the forecast intensity.

</td>
</tr>
</table>

<div align="center">

| 🪟 Panel styles | 🧩 Panel icon | 🌈 Palettes | ⏻ Session |
|:---:|:---:|:---:|:---:|
| Glass · Solid · Transparent · Plasma | Native launcher-style, or live effects | Accent · Scheme · Gradient · Rainbow | Lock · Sleep · Log out · Restart · Shut down |

</div>

Everything is tweakable in the widget's **Configure** dialog.

---

## 🚀 Install

### 📦 From Terra (Fedora and friends, recommended)

Kaleidoscope is officially packaged on [Terra](https://docs.terrapkg.com), so it installs and updates like any other package. If you haven't enabled Terra yet:

```bash
sudo dnf install --nogpgcheck --repofrompath 'terra,https://repos.fyralabs.com/terra$releasever' terra-release
```

Then install the widget:

```bash
sudo dnf install kaleidoscope
```

Updates arrive with your regular `sudo dnf upgrade`. Log out and back in once so Plasma picks up the plugin path, then add **Kaleidoscope** to your desktop or panel. 🎉

### 🛠 From source (any distro)

```bash
git clone https://github.com/SuicideFromVenus/kaleidoscope.git
cd kaleidoscope
./install.sh
```

Log out and back in once so Plasma picks up the plugin path, then add **Kaleidoscope** to your desktop or panel. 🎉

The installer detects your distro and pulls in what it needs:

| Family | Package manager | Covers |
|:---|:---:|:---|
| 🏔 Arch | `pacman` | Arch, CachyOS, EndeavourOS, Manjaro |
| 🎩 Fedora | `dnf` | Fedora, Nobara |
| 🌀 Debian | `apt` | Debian, Ubuntu, KDE neon, Mint |

```text
./install.sh              # interactive
./install.sh -y           # don't prompt for package installs
./install.sh --no-deps    # skip system packages (you handle them)
./install.sh --uninstall  # remove the widget and plugin
```

Installed from Terra? Remove it with `sudo dnf remove kaleidoscope`.

<details>
<summary><b>📋 Requirements & notes</b></summary>

<br>

Plasma 6, CMake, a C++ compiler, Qt 6 base and declarative dev packages, KDE Kirigami / KCMUtils / libksysguard, the **KRunner development package** for the search bar (`krunner` on Arch, `kf6-krunner-devel` on Fedora, `libkf6runner-dev` on Debian/Ubuntu), and [`cava`](https://github.com/karlstav/cava) for live audio.

- Package names for the KDE bits vary between releases. The installer tries known alternatives and warns on anything it can't find.
- `cava` isn't in Fedora's main repos. Use a COPR or [build it from source](https://github.com/karlstav/cava).
- Without the plugin or `cava`, the widget still runs and shows an idle demo animation.
- Without the KRunner dev package the plugin still builds, but the search bar only finds the popup's own panels. Install it and re-run `./install.sh`.
- If the plugin itself is missing, the popup falls back to the plain dashboard with a note.

**Test without logging out:**

```bash
QML_IMPORT_PATH=~/.local/lib/qt6/qml plasmawindowed org.kaleidoscope.plasmoid
```

</details>

---

## ⌨ Keyboard first

Open the widget and **just start typing**. Everything goes to the search bar.

| Key | Does |
|:---:|:---|
| `↑` `↓` | Pick a result |
| `Enter` | Run it |
| `Esc` | Back to search → clear text → close popup |
| `↓` `→` | Next control (from empty search: into the panel rail) |
| `↑` `←` | Previous control |
| `Enter` / `Space` | Activate the focused tile, button, scheme, wallpaper or swatch |

Sliders keep `←` `→` for adjusting their value, and the focused control gets a white outline. The popup always opens on your start panel (Home by default, change it in **Configure → Shell**) with search focused.

> 💡 **Tip:** right-click the widget → **Configure → Keyboard Shortcuts** and bind it to `Meta` to replace the application launcher.

### 🗂 The panels

| Tab | What's in it | Powered by |
|:---|:---|:---|
| **Home** | Weather, wallpaper + visualizer, gauges, network, now playing | KSysGuard, cava, MPRIS |
| **Themes** | Every color scheme, All/Dark/Light filter, light/dark switch, accent swatches | `plasma-apply-colorscheme` |
| **Wallpaper** | Images from your folder (**Configure → Shell**) | `plasma-apply-wallpaperimage` |
| **Controls** | Toggles and sliders | `nmcli`, `rfkill`, `kwriteconfig6`, `wpctl`, PowerDevil (D-Bus), `powerprofilesctl` / PowerProfiles D-Bus (power-profiles-daemon, **tuned-ppd**) / `tuned-adm` |
| **Audio** | Master volume, output device, per-app volume + mute | `pactl` (PipeWire or PulseAudio) |
| **Media** | Full now-playing: artwork, title, artist, album, progress, transport | MPRIS over D-Bus |
| **Settings** | ~20 System Settings shortcuts | `systemsettings` |
| **Session** | Lock, sleep, log out, restart, shut down | `loginctl`, `systemctl`, Plasma's logout prompt |

Each control uses one system tool. If it's missing, or the hardware isn't there, the tile grays out and says why. Log out / restart / shut down go through Plasma's own confirmation dialog. **Keep awake** holds a power-management and screensaver inhibition while the widget runs and releases itself if Plasma restarts. 🔒 All commands run with explicit argument lists, **never through a shell**.

---

## 🖼 Wallpaper folder

Set it under **Configure → Shell → Wallpaper**: type a path or hit **Browse…**.

- Only images **directly in that folder** show up by default.
- Tick **Include subfolders** to also scan two levels down.
- Leave it empty to use `~/Pictures/Wallpapers`, falling back to `~/Pictures`.

---

## 🎨 It matches your desktop

Every color follows your active **Plasma color scheme and accent** and updates live. Switch schemes, change the accent, and nothing needs restarting.

| Role | Follows |
|:---|:---|
| Panel base | Window background |
| Text, secondary text, gauge track | Window text (secondary and track are faded copies) |
| Bars, gauges, glow, logo tint, graphs | Accent color, as shades of itself |
| Warning / critical | Scheme's neutral / negative text colors |
| Battery charging | Scheme's positive text color |
| Weather effects | A tint from the accent palette |

Want your own look? Under **Configure → Appearance** every role has a **Custom** checkbox. **Reset all colors to Plasma** undoes everything in one click.

<details>
<summary><b>🌈 Palettes, glow & contrast details</b></summary>

<br>

- **Palette** (bars and gauges): *Plasma accent (shades)* is the default. *Plasma scheme colors* uses the scheme's highlight, link and visited-link colors. *Custom gradient* and *Rainbow* are there when you want to go loud.
- **Glow shade:** follows your palette by default. Give it its own color under **Configure → Appearance**.
- Colors are read from the Window color set no matter where the widget is drawn, so the panel icon and the popup always agree.
- On a custom glass or solid base, text flips light or dark automatically if the scheme's text would be hard to read (unless you set the text color yourself). *Transparent* sits on your wallpaper, so it uses the scheme's text color.

</details>

---

## 🧩 Panel icon

By default it behaves like the application launcher's: your logo fills the panel thickness, highlights on hover, and costs nothing while collapsed.

Flip on **Configure → Appearance → Panel icon → Live effects** and the party starts: mirrored visualizer bars drawn over your **active wallpaper**, or over the translucent logo.

| Option | Effect |
|:---|:---|
| **Visualizer bars over the wallpaper** | Mirrored bars on top of the current wallpaper, cropped to fit |
| **Backdrop tile** | Glass tile behind it |
| **Pulse** | Logo swells slightly with the bass |
| **Wallpaper / logo opacity** | How strong the wallpaper or logo is under the bars (also used in the popup) |

With effects off, the engine, audio backend and sensors stay asleep until you open the popup.

---

## 🔋 Battery

Sits next to CPU, memory, GPU and temperature, with ⚡ while charging. Reads `/sys/class/power_supply` directly, averages internal batteries, ignores peripherals like controllers and mice, and hides itself on machines without one. Thresholds for amber and red live under **Configure → System monitor**.

---

<details>
<summary><h2>🌦 Weather: details, location & privacy</h2></summary>

<br>

On by default. Turn it off under **Configure → Weather** and nothing is fetched.

**Readout.** Icon, temperature, condition and a detail line (today's high/low, feels-like, place name, each optional). Units: **Automatic** (follows your system region), **Celsius** or **Fahrenheit**. The tooltip shows the same summary without opening the popup.

**Overlay.** Rain, snow, thunderstorms and fog drawn over the popup to match current conditions. Rain and snow lean with real wind direction and speed; density follows forecast intensity. Adjust **Intensity**, turn lightning off, or use **Preview effect** to force one while tuning. Skipped when Plasma's animation speed is set to instant.

**Location** (pick one):

| Mode | How it works |
|:---|:---|
| **Automatically** | Approximate position from your public IP via [ipwho.is](https://ipwho.is), re-checked hourly so it follows a laptop between networks |
| **City name** | Resolved once through Open-Meteo's geocoder. Add a region to disambiguate, e.g. `Portland, OR` |
| **Coordinates** | Latitude and longitude typed in. Makes no location request at all |

**Privacy.** Weather comes from [Open-Meteo](https://open-meteo.com) (free, no account or key), which only receives coordinates. Automatic mode also contacts ipwho.is, which sees your IP; City and Coordinates modes avoid that. The last reading and location are cached in the widget's own config so it isn't blank after a restart. Open-Meteo's free tier is for non-commercial use.

**Reliability.** 15 s request timeout, retry with backoff (30 s, doubling, capped at your refresh interval). The last good reading stays on screen and dims once old; the overlay hides if it's over 3 hours stale.

</details>

---

## 🧬 Under the hood

```text
plugin/     C++ QML module (org.kaleidoscope.audio)
            cava spectrum · battery · wallpaper · command runner · color schemes
            wallpaper folder · MPRIS · keep-awake · KRunner search
package/    The plasmoid (QML)
install.sh  Dependency resolution, build, and install
```

---

## 🛠 Troubleshooting

| Symptom | Fix |
|:---|:---|
| "Demo (audio plugin missing)" | Log out and back in, or re-run `./install.sh` |
| "Demo (cava not found)" | Install `cava`, or set its path under **Configure → Visualizer** |
| `kpackagetool6 not found` | You need Plasma 6. Install `plasma-workspace` / `kpackage` for your distro |
| Search only shows "Panels" | KRunner dev files were missing at build time. Install `krunner` / `kf6-krunner-devel` / `libkf6runner-dev`, re-run `./install.sh`, log out and in |
| Popup shows the dashboard and a note | Helper plugin isn't installed or isn't on `QML_IMPORT_PATH`. Re-run `./install.sh`, log out and back in |
| A control is grayed out | Read its subtitle: it names the missing tool. Install it and reopen the popup |
| Accent swatches say they failed | `plasma-apply-colorscheme --accent-color` needs a Plasma 6 release with accent colors. Update Plasma, or set the accent in System Settings |
| Wallpaper tab is empty | Set the folder under **Configure → Shell**. Images in subfolders need **Include subfolders** ticked |
| Settings tile opens the wrong page | A module ID differs on your distro. Use the search bar (KRunner lists every page) or "Open all settings" |

---

<div align="center">

**Built by [MurderFromMars / SuicideFromVenus](https://github.com/SuicideFromVenus)** · Licensed under the **[MIT License](LICENSE)**

<sub>If Kaleidoscope made your desktop cooler, drop a ⭐</sub>

<img src="https://capsule-render.vercel.app/api?type=waving&height=100&color=gradient&customColorList=12,20,24&section=footer" width="100%"/>

</div>
