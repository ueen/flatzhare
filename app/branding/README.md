# Flatzhare logo and icons

A house whose roof turns into a Z, with four windows for the flatmates. The SVGs here are the
source; everything else is rendered from them.

| File | Used for |
|---|---|
| `logo.svg`, `logo-dark.svg` | The logo alone (README, docs), for light and dark backgrounds |
| `icon.svg` → `icon.png` | Full square: iOS, Android before 8.0, `web/icons/apple-touch-icon.png` (the OS rounds it) |
| `icon-foreground.svg` → `icon-foreground.png` | Android adaptive icon, 108 dp layer, on `#2F7D6D` |
| `icon-monochrome.svg` → `icon-monochrome.png` | Android 13+ themed icon |
| `icon-rounded.svg` | `web/icons/Icon-192.png`, `Icon-512.png` |
| `icon-maskable.svg` | `web/icons/Icon-maskable-*.png` |
| `favicon.svg` | `web/favicon.svg`, `web/favicon.png` (32 px) |

On Android the logo fills the 66 dp safe circle of the adaptive icon (with 1.5 dp to spare), so
no launcher mask cuts it. The maskable web icon keeps it inside the 40 % safe circle.

Colours: house and roof `#A0F2DD` (tone on tone; dark theme `#3FA28C`), Z `#17463D` (on the
icon) or `#1F5A4E`, windows `#257DE0` `#F2A600` `#EE7FAC` `#F47230`, icon background `#2F7D6D`
(the app's seed colour).

## Regenerating

1. Render the PNGs at the sizes in the table with any SVG renderer, e.g.
   `rsvg-convert -w 1024 icon.svg -o icon.png` (web icons: `-w 192`, `-w 512`, favicon `-w 32`,
   apple-touch-icon `-w 180`). `icon.png` must have no transparency.
2. `cd app && dart run flutter_launcher_icons` for Android and iOS (see `flutter_launcher_icons.yaml`).
