# ambxst-mods

Mods for [Ambxst](https://github.com/Axenide/Ambxst), packaged for its native
mod manager. Each folder under `packages/` is one installable mod.

## Mods

| Mod | What it does | Works on |
|---|---|---|
| [pin-blob](packages/pin-blob) | Pin floating windows from their border: a blob swells out of the edge, follows the pointer, and pins on click | Hyprland, Ambxst 1.4+ |
| [battery-vial](packages/battery-vial) | A lightning-shaped vial that fills with your battery level and slides out of the right screen edge while you hold a key | Ambxst 1.4+ |
| [window-rules](packages/window-rules) | Click a floating window and save how it opens next time: size, position, workspace or pinned | Hyprland with a Lua config, Ambxst 1.4+ |
| [release-binds](packages/release-binds) | Adds a "Play on release" command to Ambxst's shortcut settings, for shortcuts that act while a key is held, and a scroll bar to the list | Hyprland with a Lua config, Ambxst 1.4+ |
| [oled-pixel-shift](packages/oled-pixel-shift) | Burn-in protection: moves the bar, frame, notch and dock by a pixel every few minutes | Ambxst 1.3+ |
| [scroll-tuning](packages/scroll-tuning) | Makes touchpad scrolling on volume, microphone and brightness controls usable, with separate touchpad and mouse sensitivity | Ambxst 1.4+ |
| [backlight-per-screen](packages/backlight-per-screen) | Brightness controls the real laptop panel on hybrid-GPU laptops with two backlights | Ambxst 1.4+ |

![Pin blob demo](packages/pin-blob/media/demo.gif)

## Installing

Paste a mod's link into **Settings > Mods** and press **Install**:

```
https://github.com/b1nku/ambxst-mods/tree/main/packages/pin-blob
```

Or from a terminal:

```bash
ambxst mods install https://github.com/b1nku/ambxst-mods/tree/main/packages/pin-blob
ambxst mods enable b1nku.pin-blob
ambxst reload
```

Mods install disabled. `pin-blob`, `window-rules` and `battery-vial` also need a
keybind; their readmes have the lines to add.

## License

AGPL-3.0-only, like Ambxst. Each package has a copy.
