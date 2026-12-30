<div align="center">

# Oppacrypt

A dark teal vault-guard theme for [Omarchy](https://omarchy.org/) 4.6. It is the companion theme for the [Oppacrypt](https://github.com/hexawulf/oppacrypt) plugin.

[![Listed on Omarchy Theme Marketplace](https://themes.omarchy.org/badge-logo.svg)](https://themes.omarchy.org/themes/oppacrypt)

[![Omarchy 4.6](https://img.shields.io/badge/Omarchy-4.6-2FD6DC?style=flat-square&labelColor=09181C)](https://omarchy.org/)
[![Mode Dark](https://img.shields.io/badge/Mode-Dark-148F8C?style=flat-square&labelColor=09181C)](#color-palette)
[![Plugin Oppacrypt](https://img.shields.io/badge/Plugin-Oppacrypt-2BC4C6?style=flat-square&labelColor=09181C)](https://github.com/hexawulf/oppacrypt)
[![Ghostty Theme](https://img.shields.io/badge/Ghostty-Theme-4FC58F?style=flat-square&labelColor=09181C)](#ghostty-theme)
[![Fastfetch Pixel Art](https://img.shields.io/badge/Fastfetch-Pixel%20Art-F0B35A?style=flat-square&labelColor=09181C)](#fastfetch-theme)
[![Wallpaper 4K Animated](https://img.shields.io/badge/Wallpaper-4K%20Animated-2FD6DC?style=flat-square&labelColor=09181C)](#animated-wallpaper)
[![Intro Zoom](https://img.shields.io/badge/Intro-Zoom-5FA8DC?style=flat-square&labelColor=09181C)](#zoom-intro)
[![License MIT](https://img.shields.io/badge/License-MIT-A796E0?style=flat-square&labelColor=09181C)](LICENSE)

</div>

![Ghostty with the curved teal frame and Fastfetch beside the vault guard](previews/ghostty-glass.jpg)

The curved frame around the terminal is the optional [glass effect for Ghostty](#glass-effect-for-ghostty). The logo and layout are the optional [Fastfetch theme](#fastfetch-theme).

## The guard

An old spacecraft rests in the fog. Its main hatch is a round vault door, several times the height of a person. A thin ring of cyan light runs around the seam.

A robot stands in front of the door. It has a closed padlock on its chest and one line of light for eyes. It carries no weapon. It has not moved for a long time.

One amber lamp burns on the door frame. Everything else is teal. The guard knows what is behind the door, and it will not tell you.

## Animated wallpaper

![The guard folds its arms, stares, and flexes in front of the vault](previews/loop.webp)

The guard cracks its neck, folds its arms, and stares at you. Then it flexes both arms and goes back to its post. The loop is 3840x2160, 16 seconds long, and has no sound. Omarchy plays it after the intro. You can [turn it off or on](#turn-the-animated-wallpaper-on-or-off) with one command.

## Turn the animated wallpaper on or off

Copy one of these commands into a terminal. You do not need to download anything first.

**Off** (show the still wallpaper):

```bash
curl -fsSL https://raw.githubusercontent.com/hexawulf/omarchy-theme-extras/main/loop.sh | bash -s off
```

**On** (play the animated wallpaper again):

```bash
curl -fsSL https://raw.githubusercontent.com/hexawulf/omarchy-theme-extras/main/loop.sh | bash -s on
```

The switch works for every Omarchy theme with an animated wallpaper. It stays set after a restart, a theme change, or a theme update. The intro still plays once.

**Power use:** The animated wallpaper plays all the time, like the ones in the stock Omarchy themes. It stops behind a fullscreen window. On a desktop with a GeForce RTX 2080 Ti, the graphics card used about 90 W with the animation and about 50 W with the still wallpaper. Other graphics cards can differ. The [Omarchy manual](https://github.com/omacom/omarchy/blob/HEAD/manual/40-backgrounds.md) says that laptops on battery show the still wallpaper.

## Gallery

![Oppacrypt desktop with Neovim, btop and Fastfetch beside the vault guard](previews/desktop.jpg)

| Neovim, ANSI colors and btop | Omarchy menu and notification |
|---|---|
| ![Tiled Neovim, ANSI color test and btop](previews/tiled.jpg) | ![Omarchy menu and a notification](previews/menu.jpg) |

### With the Oppacrypt plugin

![Oppacrypt plugin panel in this theme](previews/plugin.jpg)

The vault names and paths in this picture are demo data from the plugin's own test renderer. The theme works without the plugin.

### Zoom intro

![Zoom intro preview](previews/zoom.webp)

### Palette

![Palette preview](previews/palette.png)

## Color palette

The surfaces, teals, cyan and amber come from the wallpaper. The other colors were chosen to match them. Main text reaches 14.21:1 contrast on the background. Every normal ANSI color passes the WCAG AA limit of 4.5:1, except black, which is a surface color.

Amber means "look here": warnings, the Neovim mode label and the notification countdown. Red is for errors.

### Surfaces and text

| Token | Use | Hex | OKLCH | Contrast on `#09181C` |
|---|---|---|---|---|
| `background` | Terminal and app canvas | `#09181C` | `oklch(0.198 0.0221 216.9)` | 1.00:1 |
| `dark_background` | Top bar | `#061216` | `oklch(0.173 0.0197 220.6)` | 1.05:1 |
| `darker_background` | Recessed surfaces | `#040C0F` | `oklch(0.147 0.0158 220.0)` | 1.09:1 |
| `lighter_background` | Tooltips and raised surfaces | `#10262B` | `oklch(0.253 0.0294 214.2)` | 1.15:1 |
| `selection` | Selected rows | `#17464A` | `oklch(0.364 0.0504 203.0)` | 1.74:1 |
| `foreground` | Main text | `#D3E8E7` | `oklch(0.915 0.0223 193.3)` | 14.21:1 |
| `bright_foreground` | Bold text | `#EFFCFB` | `oklch(0.981 0.0137 191.4)` | 17.24:1 |
| `light_foreground` | Secondary text | `#A9C8C8` | `oklch(0.810 0.0333 196.5)` | 10.17:1 |
| `muted` | Comments and dim labels | `#7A9EA1` | `oklch(0.674 0.0398 202.6)` | 6.24:1 |
| `accent` | Focus and links, from the vault seam | `#2FD6DC` | `oklch(0.799 0.1278 198.7)` | 10.16:1 |

The active window border runs from `#4EE6EA` to `#148F8C` at 45 degrees. The inactive border is `#24474C`.

### ANSI colors

| Slot | Name | Hex | OKLCH | Contrast on `#09181C` |
|---|---|---|---|---|
| Black (`0`) | Hull panel | `#10262B` | `oklch(0.253 0.0294 214.2)` | 1.15:1 |
| Bright Black (`8`) | Fog gray | `#7A9EA1` | `oklch(0.674 0.0398 202.6)` | 6.24:1 |
| Red (`1`) | Alarm red | `#E5727A` | `oklch(0.688 0.1428 17.2)` | 6.06:1 |
| Bright Red (`9`) | Bright alarm red | `#F5929A` | `oklch(0.765 0.1198 15.1)` | 8.16:1 |
| Green (`2`) | Bolt-closed green | `#4FC58F` | `oklch(0.742 0.1331 160.5)` | 8.38:1 |
| Bright Green (`10`) | Bright bolt-closed green | `#7BE0B0` | `oklch(0.832 0.1180 161.7)` | 11.33:1 |
| Yellow (`3`) | Amber status light | `#F0B35A` | `oklch(0.806 0.1272 74.5)` | 9.75:1 |
| Bright Yellow (`11`) | Bright status light | `#FFCC80` | `oklch(0.874 0.1102 76.5)` | 12.25:1 |
| Blue (`4`) | Hull blue | `#5FA8DC` | `oklch(0.705 0.1059 241.4)` | 7.01:1 |
| Bright Blue (`12`) | Bright hull blue | `#8CC6F0` | `oklch(0.802 0.0846 240.6)` | 9.88:1 |
| Magenta (`5`) | Cipher violet | `#A796E0` | `oklch(0.716 0.1073 294.1)` | 6.97:1 |
| Bright Magenta (`13`) | Bright cipher violet | `#C6B8F2` | `oklch(0.814 0.0819 295.6)` | 9.96:1 |
| Cyan (`6`) | Vault seam | `#2BC4C6` | `oklch(0.747 0.1194 196.3)` | 8.47:1 |
| Bright Cyan (`14`) | Bright vault seam | `#6FF0F2` | `oklch(0.884 0.1139 196.7)` | 13.31:1 |
| White (`7`) | Mist white | `#D3E8E7` | `oklch(0.915 0.0223 193.3)` | 14.21:1 |
| Bright White (`15`) | Bright mist white | `#EFFCFB` | `oklch(0.981 0.0137 191.4)` | 17.24:1 |
| Orange | Heated copper | `#E8925A` | `oklch(0.737 0.1265 52.6)` | 7.50:1 |
| Brown | Old bronze | `#B08F6E` | `oklch(0.672 0.0609 66.5)` | 6.04:1 |

## Installation

### Omarchy

```bash
omarchy theme install https://github.com/hexawulf/omarchy-oppacrypt-theme
omarchy theme set oppacrypt
```

You can also open the Omarchy menu, go to **Install > Style > Theme** and paste the repository address.

The Ghostty file below needs this full install from GitHub. An install from the Omarchy Marketplace contains only the core theme files, which include the intro and the animated wallpaper.

### Ghostty theme

Omarchy already colors Ghostty from this theme. Use this file on a system without Omarchy, or to keep these colors with another theme.

```bash
mkdir -p ~/.config/ghostty/themes
cp ~/.config/omarchy/themes/oppacrypt/extras/ghostty/oppacrypt ~/.config/ghostty/themes/oppacrypt
```

Then add this line to `~/.config/ghostty/config`:

```ini
theme = oppacrypt
```

### Glass effect for Ghostty

The picture at the top of this page shows the effect.

`ghostty.frag` puts a curved teal frame around each Ghostty window, like the glass of an old monitor. It also adds faint scan lines and a weak glow. The text stays sharp. The effect does not move, so it needs almost no extra power.

The effect is optional and off by default.

**Turn it on:** add these lines to `~/.config/ghostty/config`.

```ini
custom-shader = ?~/.local/state/omarchy/current/theme/ghostty.frag
custom-shader-animation = false
```

The frame needs some space around the text. If it covers the first letters, also set `window-padding-x = 14` and `window-padding-y = 14`. The Ghostty config of Omarchy already has these values.

**Turn it off:** delete the `custom-shader` line, or put a `#` in front of it.

```ini
# custom-shader = ?~/.local/state/omarchy/current/theme/ghostty.frag
```

After each change, run `omarchy theme set oppacrypt` to load the config again. Open windows change too.

The effect belongs to this theme. When you select a theme without a `ghostty.frag`, Ghostty shows plain windows again.

To turn off only one part, set its value at the top of `~/.config/omarchy/themes/oppacrypt/ghostty.frag` to `0.0`. For example, `RIM` is the teal line and `SCAN` is the scan lines. Then select the theme again.

### Fastfetch theme

![Fastfetch with the pixel-art vault guard](previews/fastfetch.png)

The [omarchy-theme-extras](https://github.com/hexawulf/omarchy-theme-extras) repository has an installer. It adds this layout and an Omarchy hook. Fastfetch then uses the layout while the theme is active and returns to your own layout with other themes. It keeps a copy of your current config as `default.jsonc`.

```bash
git clone https://github.com/hexawulf/omarchy-theme-extras.git
cd omarchy-theme-extras
./fastfetch-theme.sh install oppacrypt --dry-run
./fastfetch-theme.sh install oppacrypt
```

Run `./fastfetch-theme.sh uninstall oppacrypt` to remove it. The layout needs a Nerd Font and a terminal with true color. This also works if you installed the theme from the Omarchy Marketplace.

#### Compact layout for small screens

The compact layout needs only 61 columns and 18 rows. It fits half of a 1366x768 laptop screen.

![Oppacrypt compact Fastfetch layout](previews/fastfetch-compact.png)

```bash
./fastfetch-theme.sh install oppacrypt --compact
```

To go back to the full layout, run the same command without `--compact`.

### Zoom intro

The theme includes the intro video. It starts close to the guard and pulls back to the full vault door in 5 seconds. The last frame matches the wallpaper. Omarchy plays it at login and when you select the theme.

The video is 2560x1440. To make another size, use `render-intro.sh` from [omarchy-theme-extras](https://github.com/hexawulf/omarchy-theme-extras). It needs `ffmpeg`. This example replaces the video with a 4K version:

```bash
git clone https://github.com/hexawulf/omarchy-theme-extras.git
cd omarchy-theme-extras
./render-intro.sh oppacrypt --res 3840x2160
```

To turn all Omarchy intros off, run `omarchy theme bg intro disable`.

## Files

- `colors.toml`: the full palette. Omarchy creates the app colors from it.
- `shell.toml`: bar, menu, launcher, notification and lock screen colors.
- `btop.theme`: btop colors that go from teal through amber to red.
- `chromium.theme`: the browser frame color.
- `backgrounds/01-oppacrypt.jpeg`: the 2720x1530 wallpaper.
- `backgrounds/intros/01-oppacrypt.mp4`: the 5-second zoom intro (2560x1440, 60 fps).
- `backgrounds/loops/01-oppacrypt.mp4`: the 16-second animated wallpaper (3840x2160, 24 fps).
- `ghostty.frag`: the optional glass effect for Ghostty.
- `extras/ghostty/oppacrypt`: the standalone Ghostty theme.
- `extras/fastfetch/`: the pixel-art logo and the layout, in full and compact size.

## Credits and license

The robot is the mascot of the [Oppacrypt](https://github.com/hexawulf/oppacrypt) plugin. The wallpaper was generated with Google Gemini (Nano Banana) from that mascot. Google Veo 3.1 made the movement of the animated wallpaper, and Real-ESRGAN enlarged it to 4K.

Created by **Erling Wulf Weinreich (0xWulf)**, `dev@0xwulf.dev`.
Licensed under the [MIT License](LICENSE).
