# Release shortcuts

Adds a **Run when the key is released** option to Ambxst's shortcut settings.

It appears under the command when a shortcut's action is **Run Command**. To do
something only while a key is held, give one shortcut two actions, for example
with the [battery vial](../battery-vial):

| Action | Command | Run when released |
|---|---|---|
| 1 | `ambxst run battery-vial` | off |
| 2 | `ambxst run battery-vial-release` | on |

Needs Hyprland with a Lua config: the older `hyprland.conf` format that Ambxst
writes leaves out the release part.

Shortcuts are saved in a form Ambxst already understands, so they keep working
if the mod is turned off. They are then listed as "Legacy Dispatcher".

## Tests

`node tests/release.test.js [path to the Ambxst source]`
