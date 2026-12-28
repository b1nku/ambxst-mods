# OLED pixel shift

Burn-in protection for OLED laptops and monitors running Ambxst.

The shell's chrome (screen frame, bar, notch, dock and pinned assistant sidebar)
is the most static thing on screen: the same glyphs and hard edges on the same
subpixels for hours. This mod walks all of it around a small square, one
physical pixel every few minutes, so those edges are spread over a band of
pixels instead of one line. Each step is a single pixel, which is not visible
in normal use.

## How it works

| Piece | Where | What it does |
|---|---|---|
| `PixelShift` singleton | `modules/services/PixelShift.qml` (new) | Holds the current offset. Walks a serpentine path through every point of a `(2r+1)x(2r+1)` grid and back, so every move is exactly one pixel. Position comes from the wall clock, so shell reloads and suspend never reset it to the centre, and every position gets the same dwell time. |
| Shared `Translate` | `modules/shell/UnifiedShellPanel.qml` (patch) | One transform applied to the frame, bar, dock, notch and sidebar layers, so they move together and stay aligned with each other. The offset is whole physical pixels divided by the window's device pixel ratio, so text stays sharp at fractional scales like 1.25. Paused (offset 0) while a fullscreen window is up. |
| `PixelShiftEdgeFill` | `modules/frame/PixelShiftEdgeFill.qml` (new) | When the frame moves away from a screen edge, fills the uncovered sliver with the frame's own `bg` style, so the frame never shows a gap. |

The patch only inserts lines (24 added, none changed), so it composes with
other mods that edit `UnifiedShellPanel.qml` or the frame. It was tested
alongside `drpezzer.clean-load` and `drpezzer.vram-diet`.

## Settings

| Setting | Default | Notes |
|---|---|---|
| Shift the shell | on | Turns shifting off without disabling the mod. |
| Shift radius | 2 px | Physical pixels in each direction. Keep it at or below your compositor's outer window gap, or the frame edge will overlap tiled windows by that much at the extremes. |
| Minutes between moves | 3 | With radius 2 there are 25 positions; a full sweep there and back takes 48 moves (2.4 hours at 3 minutes). |

All settings apply live; no restart needed.

## Install

```bash
ambxst mods install https://github.com/b1nku/ambxst-mods/tree/main/packages/oled-pixel-shift
ambxst mods enable b1nku.oled-pixel-shift
```

Then restart Ambxst. Or use **Settings > Mods**.

## Limitations

- Without the screen frame, a bar or dock that touches a screen edge will show
  a gap of up to `radius` pixels on that edge at the extremes of the path.
- Shifts the shell only. Tiled window borders, the wallpaper and app content are
  up to the compositor and the apps. Pair this with a dark theme, moderate
  brightness, and a short screen-off timeout.
- With a multi-stop gradient or halftone `bg` style, the edge fill draws its own
  copy of the pattern, which may not line up exactly with the frame's.

## Check it is running

The bar should sit a pixel or two off its usual place after a few minutes. To
see moves quickly, set the interval to 1 minute and the radius to 4 for a while.

## License

AGPL-3.0-only, the same as Ambxst, since the patch modifies Ambxst source.
