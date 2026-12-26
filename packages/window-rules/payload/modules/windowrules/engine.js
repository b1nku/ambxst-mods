.pragma library
// The Lua that runs inside Hyprland, after the generated `rules` table.
var SOURCE = String.raw`
-- Loading this file again replaces the rules of the previous load.
if ambxst_window_rules then ambxst_window_rules.stop() end

local handles, subscriptions = {}, {}
ambxst_window_rules = {
	stop = function()
		for _, handle in ipairs(handles) do pcall(function() handle:set_enabled(false) end) end
		for _, subscription in ipairs(subscriptions) do pcall(function() subscription:remove() end) end
	end,
}

for _, rule in ipairs(rules) do
	table.insert(handles, hl.window_rule({
		name = "ambxst-" .. rule.id,
		match = { class = rule.class_regex, title = rule.title_regex },
		float = true,
		size = rule.w and (rule.w .. " " .. rule.h) or nil,
		move = rule.x and (rule.x .. " " .. rule.y) or nil,
		pin = rule.pin,
		workspace = rule.workspace and (rule.workspace .. " silent") or nil,
	}))
end

-- Hyprland checks the rules above only when a window opens. Some apps set
-- their title a moment later, so apply the rule once if it fits by then.
local SETTLE_SECONDS = 5
local waiting = {}

for _, rule in ipairs(rules) do
	rule.pattern = "^" .. rule.title:gsub("[%^%$%(%)%%%.%[%]%+%-%?]", "%%%0"):gsub("%*", ".*") .. "$"
end

local function fits(rule, window)
	if window.class ~= rule.class then return false end
	if window.title:find(rule.pattern) then return true end
	if not rule.ignore_count then return false end
	local front = window.title:gsub("^[%(%[]%d+%+?[%)%]] ", "")
	local back = window.title:gsub(" [%(%[]%d+%+?[%)%]]$", "")
	local both = front:gsub(" [%(%[]%d+%+?[%)%]]$", "")
	return (front:find(rule.pattern) or back:find(rule.pattern) or both:find(rule.pattern)) ~= nil
end

local function apply(rule, address)
	local target = "address:" .. address
	hl.dispatch(hl.dsp.window.float({ action = "enable", window = target }))
	if rule.workspace then
		hl.dispatch(hl.dsp.window.move({ workspace = rule.workspace, follow = false, window = target }))
	end
	-- Resizing keeps the centre in place, so the position has to come last.
	if rule.w then hl.dispatch(hl.dsp.window.resize({ x = rule.w, y = rule.h, window = target })) end
	if rule.x then
		local window = hl.get_window(target)
		local monitor = window and window.monitor
		if monitor then
			hl.dispatch(hl.dsp.window.move({ x = monitor.x + rule.x, y = monitor.y + rule.y, window = target }))
		end
	end
	if rule.pin then hl.dispatch(hl.dsp.window.pin({ action = "enable", window = target })) end
end

table.insert(subscriptions, hl.on("window.open", function(window)
	if not window then return end
	for _, rule in ipairs(rules) do
		if fits(rule, window) then return end
	end
	for _, rule in ipairs(rules) do
		if rule.class == window.class then waiting[window.address] = os.time() end
	end
end))

table.insert(subscriptions, hl.on("window.title", function(window)
	local since = window and waiting[window.address]
	if not since then return end
	if os.time() - since > SETTLE_SECONDS then
		waiting[window.address] = nil
		return
	end
	for _, rule in ipairs(rules) do
		if fits(rule, window) then
			waiting[window.address] = nil
			apply(rule, window.address)
		end
	end
end))

table.insert(subscriptions, hl.on("window.close", function(window)
	if window then waiting[window.address] = nil end
end))
`;
