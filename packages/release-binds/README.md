# Release shortcuts

Adds a **Play on release** command to Ambxst's shortcut settings, and a scroll
bar to the shortcut list and editor.

The field is under **Command** when a shortcut's action is **Run Command**. The
first command runs when you press the key, the second when you let go. For
example, push-to-talk:

| Field | Command |
|---|---|
| Command | `wpctl set-mute @DEFAULT_AUDIO_SOURCE@ 0` |
| Play on release | `wpctl set-mute @DEFAULT_AUDIO_SOURCE@ 1` |

The switch next to the field turns the release off without losing the command.
Leave **Command** empty to only run something on release.

**Let go of the main key before SUPER, CTRL, ALT or SHIFT.** Hyprland skips the
release if the modifier goes first. A shortcut without modifiers avoids this.

Needs Hyprland with a Lua config: the older `hyprland.conf` format that Ambxst
writes leaves out the release part.

Shortcuts are saved in a form Ambxst already understands, so they keep working
if the mod is turned off. The release is then a second action, listed as "Legacy
Dispatcher". Shortcuts made with 0.1 show up in the new fields by themselves.

Only custom shortcuts have the field. Ambxst's own ones hold a single action.

## Tests

`node tests/release.test.js [path to the Ambxst source]`
