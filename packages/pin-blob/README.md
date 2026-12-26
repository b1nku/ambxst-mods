# Pin blob

Pin floating windows in Hyprland from their border, for the Ambxst shell.

Turn on pin mode and move the pointer near a floating window: a blob swells out
of the border and follows you around it. Click to pin or unpin; that also turns
pin mode off. Pinned windows stay on every workspace. Esc, a right click, or a
click elsewhere leaves without changing anything.

![Sliding the pin blob around a window, pinning it, and switching workspace](media/demo.gif)

## Keybind

The mod adds a command; bind it in `hyprland.lua`:

```lua
hl.bind("SUPER + W", hl.dsp.exec_cmd("ambxst run pin-blob"))
```

## Development

- Preview without installing: `qs -p preview.qml`
- Outline geometry tests: `node tests/geometry.test.js`
- After editing the shader:
  `qsb --glsl "100 es,120,150" --hlsl 50 --msl 12 -o pin_blob.frag.qsb pin_blob.frag`
