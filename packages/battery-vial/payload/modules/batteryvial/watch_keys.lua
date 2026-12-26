-- Runs inside Hyprland when the vial's key is pressed. Remembers which keys are
-- down and hides the vial as soon as one of them is let go. A release shortcut
-- alone is not enough: Hyprland skips it when SUPER is let go first.
if ambxst_battery_vial then ambxst_battery_vial:set_enabled(false) end

local held = {}
for code = 9, 255 do
	if hl.is_key_down(code) then held[#held + 1] = code end
end

local function all_down()
	for _, code in ipairs(held) do
		if not hl.is_key_down(code) then return false end
	end
	return #held > 0
end

local timer
timer = hl.timer(function()
	if all_down() then return end
	timer:set_enabled(false)
	hl.exec_cmd("ambxst run battery-vial-release")
end, { timeout = 30, type = "repeat" })
ambxst_battery_vial = timer
