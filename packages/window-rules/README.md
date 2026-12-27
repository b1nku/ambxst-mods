# Window rules

Save how a floating window opens, by clicking it. For the Ambxst shell on
Hyprland with a Lua config.

Pick a window and a card shows its current size, position, workspace and pinned
state. Tick what to keep. Rules apply the next time the window opens, and are
listed under **Settings > Window rules**.

![Shrinking a rename dialog, saving a rule for it, and opening it again at the saved size and position](media/demo.gif)

- Titles match exactly, apart from counts such as `Messages (1)`. File names and
  quoted names become `*` for you, so `Rename "a.txt"` is saved as `Rename "*"`.
  Use `*` for any other part that changes, such as `* - Editor`.
- Positions are relative to the monitor the window opens on.
- Apps that set their title late are handled for 5 seconds after opening; such
  a window may jump into place.
- Saved workspaces open quietly, without switching to them.

![The Window rules section in Settings, with four saved rules](media/settings.png)

## Setup

Add to the end of `hyprland.lua`:

```lua
hl.bind("SUPER + SHIFT + W", hl.dsp.exec_cmd("ambxst run window-rules"))
pcall(dofile, os.getenv("HOME") .. "/.config/ambxst/window-rules.lua")
```

Rules live in `~/.config/ambxst/window-rules.json`. The Lua file is generated
from it. Rules keep working if the mod is turned off; remove the `dofile` line
to stop them.

## Tests

`node tests/rules.test.js`
