# Scroll tuning (Ambxst mod)

Makes touchpad scrolling on Ambxst's sliders and dials usable.

Stock Ambxst moves a full step (5 to 10%) for every scroll event. A mouse wheel sends one event per click, but a touchpad sends dozens per swipe, so a short swipe jumps straight to 0 or 100%. With natural scrolling on, the direction is flipped too: swiping up lowers the volume.

This mod:
- scales scrolling by how far you actually swiped, with separate touchpad and mouse sensitivity settings
- undoes natural scrolling on sliders and dials, so a finger moving up always raises the value (toggle)
- adds a "reverse direction" switch for every device

Covers the bar volume and microphone popups, the dashboard control rows (volume, mic, brightness), the dashboard brightness and circular dials, and every `StyledSlider`.

Settings: Settings > Mods > Scroll tuning. Changes apply instantly.

Install: `ambxst mods install https://github.com/b1nku/ambxst-mods/tree/main/packages/scroll-tuning`, then `ambxst mods enable b1nku.scroll-tuning`, then `ambxst reload`.

License: AGPL-3.0-only (the patch modifies Ambxst).
