# Daytime Themes for Mixxx

Light and high-contrast skins for [Mixxx](https://mixxx.org/), a free,
open-source DJ application.

## Skins

| Skin | Description | Preview |
| --- | --- | --- |
| **Deere Daylight** | A bright, light-gray daytime adaptation of Deere, with dark text and pastel active controls. | [Preview](DeereDaylight/skin_preview.png) |
| **Deere Daylight v2** | A higher-contrast Deere variant with vivid controls and deeper text. | [Preview](DeereDaylightv2/skin_preview.png) |
| **LateDay** | A bright resizable skin based on the LateNight/LateDay layout, with alternate Bright Sun and Not So Classic styles. | [Bright Sun preview](LateDay/skin_preview_BrightSun.png), [Not So Classic preview](LateDay/skin_preview_NotSoClassic.png) |

## Installation

1. Download or clone this repository.
2. Copy the complete skin folder you want to use into Mixxx's user skins directory:
   - **Windows:** `%LOCALAPPDATA%\Mixxx\skins`
   - **macOS:** `~/Library/Containers/org.mixxx.mixxx/Data/Library/Application Support/Mixxx/skins`
   - **Linux:** `~/.mixxx/skins`
3. Restart Mixxx.
4. Open **Preferences → Interface → Skin** and choose the installed skin.

For example, to install Deere Daylight v2, copy the entire
`DeereDaylightv2` folder, not only `skin.xml` or `style.qss`.

## Repository layout

- `DeereDaylight/` - Deere Daylight skin
- `DeereDaylightv2/` - Deere Daylight v2 skin
- `LateDay/` - LateDay skin and alternate style resources

## Compatibility

The skin manifests identify these themes for Mixxx 2.x. Mixxx skin layouts may
change between major releases, so always test a skin with the Mixxx version you
use.

## Credits and license

These skins are derived from Mixxx skins and artwork licensed under the
**Creative Commons Attribution-ShareAlike 3.0 Unported** license.

Deere-based skins credit RJ Ryan and S.Brandt. The LateDay skin credits the
Mixxx LateNight/LateDay contributors, including Owen Williams and ronso0.

Adaptations and distributions must retain appropriate attribution and remain
under the same or a compatible ShareAlike license.
