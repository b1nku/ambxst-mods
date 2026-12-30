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

## Development

- `vial.webp` holds all 101 fill levels. To rebuild it from the original
  renders: `python3 tools/build_atlas.py <folder with level_000.gif ... level_100.gif>`
- Visual check: `qml tests/render.qml -- <folder for the frames>`
- After editing a shader:
  `qsb --glsl "100 es,120,150" --hlsl 50 --msl 12 -o vial.frag.qsb vial.frag`
