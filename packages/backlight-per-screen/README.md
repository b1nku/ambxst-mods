# Backlight per screen (Ambxst mod)

Makes Ambxst's brightness slider, OSD and keys control the backlight that actually drives your laptop panel.

On hybrid-GPU laptops `/sys/class/backlight` often holds a dead second device (`nvidia_0` next to `intel_backlight`). Without `-d`, `brightnessctl` picks it, and brightness changes do nothing. This mod picks each internal screen's own backlight through the kernel's link between DRM connector and backlight, falling back to firmware > platform > raw.

Check whether you're affected: `brightnessctl -l` lists more than one backlight, and `brightnessctl info` names one that isn't your panel.

Install: `ambxst mods install https://github.com/b1nku/ambxst-mods/tree/main/packages/backlight-per-screen`, then `ambxst mods enable b1nku.backlight-per-screen`, then `ambxst reload`.

Note: the idle dimmer's save/restore (`ambxst brightness 10 -s` / `-r`) goes through axctl and isn't covered by this mod. Until axctl is fixed, use `brightnessctl --device=intel_backlight --save set 10%` / `--restore` in the idle listener.

Stopgap until the upstream fix is merged; remove the mod after that.

License: AGPL-3.0-only (the patch modifies Ambxst).
