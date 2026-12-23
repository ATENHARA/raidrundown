-- Run from the project folder: luajit tests/run.lua
local checks, failures = 0, 0
local function check(ok, name)
	checks = checks + 1
	if not ok then failures = failures + 1; print("FAIL  " .. name) end
end

-- A fake game: enough of the interface to run the addon, recording what it sends.
local function NewGame()
	local W = {sent = {}, printed = {}, timers = {}, now = 100, group = "RAID", locked = false, shift = false, instance = 0}
	local G = setmetatable({}, {__index = _G})
	W.G, G._G = G, G
	local F = {}
	F.__index = function(_, k) return F[k] or (k:match("^%u") and function() end or nil) end
	local function NewFrame(kind, name) return setmetatable({kind = kind, name = name, shown = true, enabled = true, scripts = {}, h = 12}, F) end
	function F:SetScript(n, f) self.scripts[n] = f end
	function F:SetText(t) self.label = t end
	function F:SetTexture(t) self.file = t end
	function F:SetEnabled(e) self.enabled = e end
	function F:SetShown(s) self.shown = s end
	function F:Show() self.shown = true end
	function F:Hide() self.shown = false end
	function F:IsShown() return self.shown end
	function F:SetSize(_, h) self.h = h end
	function F:SetHeight(h) self.h = h end
	function F:GetHeight() return self.h end
	function F:GetStringHeight() return 12 end
	function F:CreateTexture() return NewFrame("Texture") end
	function F:CreateFontString() return NewFrame("FontString") end
	function F:Click() if self.enabled and self.shown then self.scripts.OnClick(self) end end
	function G.CreateFrame(kind, name) local f = NewFrame(kind, name); if name then G[name] = f end; return f end
	G.UIParent, G.GameTooltip, G.UISpecialFrames, G.SlashCmdList = NewFrame(), NewFrame(), {}, {}
	G.GameTooltip_Hide = function() end
	G.tinsert = table.insert
	G.LE_PARTY_CATEGORY_INSTANCE = 2
	function G.IsInGroup(category) if category == 2 then return W.group == "INSTANCE_CHAT" end return W.group ~= nil end
	function G.IsInRaid() return W.group == "RAID" end
	function G.IsShiftKeyDown() return W.shift end
	function G.GetTime() return W.now end
	function G.GetInstanceInfo() return "", "", 0, "", 0, 0, false, W.instance end
	function G.print(t) W.printed[#W.printed + 1] = t end
	G.C_Timer = {After = function(d, f) W.timers[#W.timers + 1] = {W.now + d, f} end}
	G.C_ChatInfo = {
		InChatMessagingLockdown = function() return W.locked end,
		SendChatMessage = function(msg, channel)
			assert(not W.locked, "sent while the game blocks chat")
			W.sent[#W.sent + 1] = {msg, channel}
		end,
	}
	function W.Run(seconds)
		local stop = W.now + (seconds or 60)
		while W.timers[1] and W.timers[1][1] <= stop do
			local t = table.remove(W.timers, 1)
			W.now = t[1]
			t[2]()
		end
		W.now = stop
	end
	W.ns = {}
	for _, file in ipairs{"Data", "RaidRundown"} do
		local chunk = assert(loadfile("RaidRundown/" .. file .. ".lua"))
		setfenv(chunk, G)
		chunk("RaidRundown", W.ns)
	end
	return W
end

-- Texts: everything that can be posted fits in a chat message and is safe to send
do
	local ns = NewGame().ns
	local count, bosses, seen = 0, 0, {}
	for _, raid in ipairs(ns.RAIDS) do
		for _, boss in ipairs(raid.bosses) do
			bosses = bosses + 1
			check(not seen[boss.name], boss.name .. " is listed twice"); seen[boss.name] = true
			check(#boss.brief == 2, boss.name .. ": the brief has 2 lines")
			check(#boss.mechanics >= 5, boss.name .. ": at least 5 mechanics")
			check(#("https://wowfguides.com/" .. raid.url .. boss.url) < 100 and raid.url:match("^[a-z-]+/$"), boss.name .. ": guide link")
			local whats, names = {"brief", "full", "link"}, {}
			for i, m in ipairs(boss.mechanics) do
				whats[#whats + 1] = i
				check(ns.ICONS[m[1]], boss.name .. ": unknown kind " .. tostring(m[1]))
				check(#m == 3 and not names[m[2]], boss.name .. ": mechanic " .. tostring(m[2])); names[m[2]] = true
			end
			for _, what in ipairs(whats) do
				for _, line in ipairs(ns.Lines(raid, boss, what)) do
					count = count + 1
					check(#line <= 255, ("%s %s: %d characters: %s"):format(boss.name, what, #line, line))
					check(not line:find("[^\32-\126]") and not line:find("|", 1, true), boss.name .. ": special character in: " .. line)
				end
			end
		end
	end
	check(bosses == 23, "23 bosses, found " .. bosses)
	print(count .. " chat lines checked for " .. bosses .. " bosses")
end

-- Posting through the window
do
	local W = NewGame()
	local ns = W.ns
	W.instance = 3052
	W.G.SlashCmdList.RAIDRUNDOWN()
	local w = W.G.RaidRundownWindow
	check(w.shown and w.bossName.label == "Chillhowl", "opens on the raid you're in")
	check(not w.bosses[10].shown and w.bosses[9].shown, "9 bosses listed for Barrow Deeps")
	w.raids[1]:Click()
	check(w.bossName.label == "Bandalar" and w.bosses[13].shown, "switches raid")
	w.bosses[3]:Click()
	local raid, boss = ns.Selected()
	check(boss.name == "Time-Lost Battalion" and #w.rows == 10 and w.rows[10].shown, "switches boss, one row per mechanic")

	w.full:Click()
	check(#W.sent == 1 and not w.brief.enabled and w.stop.shown, "the first line goes out at once, buttons lock")
	w.brief:Click(); w.rows[2]:Click()
	W.Run()
	check(#W.sent == 11 and W.sent[11][2] == "RAID", "full: title and 10 mechanics to raid chat, nothing mixed in")
	check(W.sent[2][1]:find("^{rt5} Order: "), "mechanic lines start with their icon")
	check(w.brief.enabled and not w.stop.shown, "buttons unlock afterwards")

	w.rows[7]:Click(); w.rows[7]:Click()
	check(#W.sent == 12 and W.sent[12][1]:find("^{rt1} Time%-Lost Battalion {rt8} Basaltus: Boulder Toss: "), "one mechanic; a double click posts once")
	W.Run(6); w.rows[7]:Click()
	check(#W.sent == 13, "the same mechanic can be posted again later")

	W.Run(); w.full:Click(); W.Run(1); w.stop:Click(); W.Run()
	check(#W.sent == 15, "Stop ends a post, sent " .. #W.sent)

	W.Run(); w.full:Click(); W.locked = true; W.Run()
	check(#W.sent == 16 and w.status.label:find("Stopped"), "stops when the game starts blocking chat")
	w.brief:Click()
	check(#W.sent == 16 and w.status.label:find("blocks"), "says so instead of posting while chat is blocked")
	W.locked = false; w.brief:Click(); W.Run()
	check(#W.sent == 18, "a blocked post can be retried at once")

	W.Run(); w.full:Click(); W.group = "PARTY"; W.Run()
	check(#W.sent == 19, "stops when the group changes, nothing goes to another chat")
	W.Run(); w.link:Click()
	check(#W.sent == 20 and W.sent[20][2] == "PARTY" and W.sent[20][1]:find("wowfguides.com/hyjal-summit/battalion/", 1, true), "link to party chat")
	W.Run(); W.group = "INSTANCE_CHAT"; w.link:Click()
	check(W.sent[21] and W.sent[21][2] == "INSTANCE_CHAT", "instance groups use instance chat")

	W.Run(); W.shift = true; w.brief:Click(); W.shift = false
	check(#W.sent == 21 and #W.printed == 2 and W.printed[1]:find("|T.-UI%-RaidTargetingIcon_1:0|t"), "shift-click shows it only to you, with icons")
	W.group = nil; w.brief:Click()
	check(#W.sent == 21 and #W.printed == 4, "without a group it's shown only to you")

	w.bosses[1]:Click()
	check(w.rows[6].shown and not w.rows[7].shown, "unused rows are hidden")
	W.G.RaidRundown_Toggle(); check(not w.shown, "/rr closes the window")
	W.instance = 0; W.G.RaidRundown_Toggle(); check(w.bossName.label == "Bandalar", "remembers the last boss")
end

print(("%d checks, %d failed"):format(checks, failures))
os.exit(failures == 0 and 0 or 1)
