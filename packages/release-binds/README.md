# Release shortcuts

Adds a **Run when the key is released** option to Ambxst's shortcut settings.

It appears under the command when a shortcut's action is **Run Command**. To do
something only while a key is held, give one shortcut two actions, for example
push-to-talk:

| Action | Command | Run when released |
|---|---|---|
| 1 | `wpctl set-mute @DEFAULT_AUDIO_SOURCE@ 0` | off |
| 2 | `wpctl set-mute @DEFAULT_AUDIO_SOURCE@ 1` | on |

**Let go of the main key before SUPER, CTRL, ALT or SHIFT.** Hyprland skips the
release if the modifier goes first. A shortcut without modifiers avoids this.

Needs Hyprland with a Lua config: the older `hyprland.conf` format that Ambxst
writes leaves out the release part.

Shortcuts are saved in a form Ambxst already understands, so they keep working
if the mod is turned off. They are then listed as "Legacy Dispatcher".

## Tests

`node tests/release.test.js [path to the Ambxst source]`
