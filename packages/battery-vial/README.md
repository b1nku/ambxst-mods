# Battery vial

A lightning-shaped vial that fills with your battery level, for the Ambxst
shell.

Hold a key and move the pointer to the middle of the right screen edge: the edge
swells out and the vial slides into view. Let go and it sinks back. The liquid
takes your theme's main colour, or the error colour when the battery is low.

![The screen edge swelling out, the vial sliding into view, and sinking back](media/demo.gif)

## Keybind

Bind one key to `ambxst run battery-vial`, either in Ambxst's shortcut settings
with the Run Command action, or in `hyprland.lua`:

```lua
hl.bind("SUPER + B", hl.dsp.exec_cmd("ambxst run battery-vial"))
```

No release shortcut is needed: the mod asks Hyprland which keys are held and
hides the vial when one of them is let go. This needs a Lua config.

### With Release shortcuts

The [Release shortcuts](../release-binds/README.md) mod is optional, but makes a
good backup. It adds a **Play on release** field to Ambxst's shortcut settings,
so the same shortcut can also hide the vial:

| Field | Command |
|---|---|
| Command | `ambxst run battery-vial` |
| Play on release | `ambxst run battery-vial-release` |

Hyprland then sends the release itself, so the vial still hides if the key check
above ever fails. Without either, it stays up for 15 seconds. The two work side
by side: the key check covers letting go of SUPER before B, which a release
shortcut misses.

Release shortcuts needs a Lua config too.

## Development

- `vial.webp` holds all 101 fill levels. To rebuild it from the original
  renders: `python3 tools/build_atlas.py <folder with level_000.gif ... level_100.gif>`
- Visual check: `qml tests/render.qml -- <folder for the frames>`
- After editing a shader:
  `qsb --glsl "100 es,120,150" --hlsl 50 --msl 12 -o vial.frag.qsb vial.frag`
