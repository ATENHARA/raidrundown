-- Raid Rundown: a window to pick a raid boss and post notes about it to group chat. All texts are in Data.lua.
local ADDON, ns = ...

local GUIDE = "https://wowfguides.com/"
local LINE_DELAY = 0.6     -- seconds between lines, so they arrive in order and the game doesn't drop any
local REPEAT_GUARD = 5     -- seconds before the same thing can be posted again (double clicks)
local MARKER = "Interface\\TargetingFrame\\UI-RaidTargetingIcon_"

local RAIDS, ICONS = ns.RAIDS, ns.ICONS

local function db()
	if type(RaidRundownDB) ~= "table" then RaidRundownDB = {} end
	return RaidRundownDB
end

-- Texts --------------------------------------------------------------------------------------------

local function tag(kind) return "{rt" .. ICONS[kind] .. "}" end

local function mechanicLine(m) return tag(m[1]) .. " " .. m[2] .. ": " .. m[3] end

-- The chat lines for a boss. what: "brief", "full", "link" or the number of a mechanic.
function ns.Lines(raid, boss, what)
	local title = tag("title") .. " " .. boss.name
	if what == "link" then return {title .. " guide: " .. GUIDE .. raid.url .. boss.url} end
	local mechanic = boss.mechanics[what]
	if mechanic then return {title .. " " .. mechanicLine(mechanic)} end
	local lines = {}
	if what == "brief" then
		for i, text in ipairs(boss.brief) do lines[i] = i == 1 and title .. ": " .. text or text end
	else
		lines[1] = title .. " (" .. raid.name .. ")"
		for _, m in ipairs(boss.mechanics) do lines[#lines + 1] = mechanicLine(m) end
	end
	return lines
end

-- Posting ------------------------------------------------------------------------------------------

local queue, position, queueChannel -- the lines being posted, how many are out, and where they go
local lastKey, lastTime
local refresh = function() end      -- redraws the window; set once the window exists
local status = ""

local function setStatus(text) status = text; refresh() end

-- Which chat the lines go to, or nil when not in a group.
function ns.Channel()
	if IsInGroup(LE_PARTY_CATEGORY_INSTANCE) then return "INSTANCE_CHAT", "instance chat" end
	if IsInRaid() then return "RAID", "raid chat" end
	if IsInGroup() then return "PARTY", "party chat" end
end

-- The game blocks addons from sending chat at certain times, such as during a boss fight.
local function chatLocked() return C_ChatInfo.InChatMessagingLockdown and C_ChatInfo.InChatMessagingLockdown() end

local function finish(text)
	queue = nil
	setStatus(text)
end

function ns.Stop()
	if queue then finish("Stopped.") end
end

local function sendNext(current)
	if queue ~= current then return end -- stopped, or replaced by a newer post
	local channel, name = ns.Channel()
	if channel ~= queueChannel then return finish("Stopped: your group changed.") end
	if chatLocked() then return finish("Stopped: the game blocks addon chat during a boss fight.") end
	position = position + 1
	C_ChatInfo.SendChatMessage(queue[position], channel)
	if position == #queue then return finish("Posted to " .. name .. ".") end
	setStatus(("Posting %d of %d..."):format(position, #queue))
	C_Timer.After(LINE_DELAY, function() sendNext(current) end)
end

-- Show the lines only to you, with the icons the way others would see them.
function ns.Preview(lines)
	for _, line in ipairs(lines) do
		print((line:gsub("{rt(%d)}", function(n) return "|T" .. MARKER .. n .. ":0|t" end)))
	end
end

function ns.Post(raid, boss, what, previewOnly)
	if queue then return end
	local lines = ns.Lines(raid, boss, what)
	local channel = ns.Channel()
	if previewOnly or not channel then
		ns.Preview(lines)
		return setStatus(previewOnly and "Shown only to you." or "You're not in a group, so it was shown only to you.")
	end
	if chatLocked() then return setStatus("The game blocks addon chat during a boss fight. Try again after it.") end
	local key = boss.name .. tostring(what)
	if key == lastKey and GetTime() - lastTime < REPEAT_GUARD then return setStatus("You just posted that.") end
	lastKey, lastTime = key, GetTime()
	queue, position, queueChannel = lines, 0, channel
	sendNext(lines)
end

-- Selection ----------------------------------------------------------------------------------------

function ns.Selected()
	local raid = RAIDS[db().raid] or RAIDS[1]
	return raid, raid.bosses[db().boss] or raid.bosses[1]
end

function ns.Select(raidIndex, bossIndex)
	db().raid, db().boss = raidIndex, bossIndex or 1
	refresh(true)
end

-- Inside a raid, open the window on that raid.
local function selectCurrentRaid()
	local instance = select(8, GetInstanceInfo())
	for i, raid in ipairs(RAIDS) do
		if raid.instance == instance and ns.Selected() ~= raid then ns.Select(i) end
	end
end

-- Window -------------------------------------------------------------------------------------------

local WIDTH, HEIGHT, LIST, TEXT = 720, 520, 170, 474
local window

local function button(parent, text, width, onClick)
	local b = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
	b:SetSize(width, 24)
	b:SetText(text)
	b:SetScript("OnClick", onClick)
	return b
end

local function text(parent, font, width)
	local t = parent:CreateFontString(nil, "ARTWORK", font)
	t:SetJustifyH("LEFT")
	t:SetJustifyV("TOP")
	if width then t:SetWidth(width) end
	return t
end

local function post(what)
	local raid, boss = ns.Selected()
	ns.Post(raid, boss, what, IsShiftKeyDown())
end

local function showTooltip(self)
	GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
	GameTooltip:SetText(self.tip)
	GameTooltip:AddLine("Shift-click: show it only to me", 0.7, 0.7, 0.7)
	GameTooltip:Show()
end

local function addTooltip(frame, tip)
	frame.tip = tip
	frame:SetScript("OnEnter", showTooltip)
	frame:SetScript("OnLeave", GameTooltip_Hide)
end

local function newRow(index)
	local row = CreateFrame("Button", nil, window.content)
	row:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight", "ADD")
	row.icon = row:CreateTexture(nil, "ARTWORK")
	row.icon:SetSize(18, 18)
	row.icon:SetPoint("TOPLEFT", 4, -5)
	row.name = text(row, "GameFontNormal", TEXT - 32)
	row.name:SetPoint("TOPLEFT", 28, -6)
	row.text = text(row, "GameFontHighlightSmall", TEXT - 32)
	row.text:SetPoint("TOPLEFT", row.name, "BOTTOMLEFT", 0, -3)
	row:SetScript("OnClick", function() post(index) end)
	addTooltip(row, "Click: post this mechanic")
	return row
end

local function createWindow()
	window = CreateFrame("Frame", "RaidRundownWindow", UIParent, "BasicFrameTemplateWithInset")
	window:SetSize(WIDTH, HEIGHT)
	window:SetPoint("CENTER")
	window:SetFrameStrata("HIGH")
	window:SetClampedToScreen(true)
	window:SetMovable(true)
	window:EnableMouse(true)
	window:RegisterForDrag("LeftButton")
	window:SetScript("OnDragStart", window.StartMoving)
	window:SetScript("OnDragStop", window.StopMovingOrSizing)
	window:Hide()
	tinsert(UISpecialFrames, "RaidRundownWindow") -- Escape closes it
	local title = text(window, "GameFontNormal")
	title:SetPoint("TOP", 0, -5)
	title:SetText("Raid Rundown")

	window.raids = {}
	for i, raid in ipairs(RAIDS) do
		local b = button(window, raid.name, 130, function() ns.Select(i) end)
		b:SetPoint("TOPLEFT", 14 + (i - 1) * 134, -32)
		window.raids[i] = b
	end

	window.bosses = {}
	for _, raid in ipairs(RAIDS) do
		for i = #window.bosses + 1, #raid.bosses do
			local b = button(window, "", LIST, function() ns.Select(db().raid or 1, i) end)
			b:SetPoint("TOPLEFT", 14, -66 - (i - 1) * 27)
			window.bosses[i] = b
		end
	end

	local left = LIST + 28
	window.bossName = text(window, "GameFontNormalLarge")
	window.bossName:SetPoint("TOPLEFT", left, -70)
	window.brief = button(window, "Brief", 90, function() post("brief") end)
	window.brief:SetPoint("TOPLEFT", left, -94)
	addTooltip(window.brief, "Click: post the short version (2 lines)")
	window.full = button(window, "Full", 90, function() post("full") end)
	window.full:SetPoint("LEFT", window.brief, "RIGHT", 6, 0)
	addTooltip(window.full, "Click: post every mechanic, one line each")
	window.link = button(window, "Guide link", 90, function() post("link") end)
	window.link:SetPoint("LEFT", window.full, "RIGHT", 6, 0)
	addTooltip(window.link, "Click: post the link to the wowfguides.com video guide")
	window.stop = button(window, "Stop", 90, ns.Stop)
	window.stop:SetPoint("LEFT", window.link, "RIGHT", 6, 0)
	window.briefText = text(window, "GameFontHighlightSmall", TEXT)
	window.briefText:SetPoint("TOPLEFT", left, -126)

	window.scroll = CreateFrame("ScrollFrame", "RaidRundownScroll", window, "UIPanelScrollFrameTemplate")
	window.scroll:SetPoint("TOPLEFT", left, -188)
	window.scroll:SetSize(TEXT, HEIGHT - 188 - 40)
	window.content = CreateFrame("Frame", nil, window.scroll)
	window.content:SetSize(TEXT, 1)
	window.scroll:SetScrollChild(window.content)
	window.rows = {}
	window.status = text(window, "GameFontDisableSmall", WIDTH - 40)
	window.status:SetPoint("BOTTOMLEFT", 16, 14)
	window:SetScript("OnEvent", function() refresh() end)
	window:RegisterEvent("GROUP_ROSTER_UPDATE")
end

-- selectionChanged also redraws the lists and goes back to the top
refresh = function(selectionChanged)
	if not window then return end
	local raid, boss = ns.Selected()
	local _, channelName = ns.Channel()
	window.status:SetText((channelName and "Posts to " .. channelName or "Not in a group: shows only to you") .. ".  " .. status)
	for _, b in ipairs{window.brief, window.full, window.link} do b:SetEnabled(not queue) end
	window.stop:SetShown(queue ~= nil)
	if not selectionChanged then return end

	for i, b in ipairs(window.raids) do b:SetEnabled(RAIDS[i] ~= raid) end -- the selected one looks pressed
	for i, b in ipairs(window.bosses) do
		local entry = raid.bosses[i]
		b:SetShown(entry ~= nil)
		if entry then
			b:SetText(entry.name)
			b:SetEnabled(entry ~= boss)
		end
	end
	window.bossName:SetText(boss.name)
	window.briefText:SetText(table.concat(boss.brief, "\n"))
	local y = 0
	for i = 1, math.max(#window.rows, #boss.mechanics) do
		local m = boss.mechanics[i]
		local row = window.rows[i] or newRow(i)
		window.rows[i] = row
		row:SetShown(m ~= nil)
		if m then
			row.icon:SetTexture(MARKER .. ICONS[m[1]])
			row.name:SetText(m[2])
			row.text:SetText(m[3])
			row:ClearAllPoints()
			row:SetPoint("TOPLEFT", 0, -y)
			row:SetSize(TEXT, row.name:GetStringHeight() + row.text:GetStringHeight() + 15)
			y = y + row:GetHeight()
		end
	end
	window.content:SetHeight(math.max(y, 1))
	window.scroll:SetVerticalScroll(0)
end

function RaidRundown_Toggle()
	if not window then createWindow() end
	if window:IsShown() then return window:Hide() end
	selectCurrentRaid()
	if not queue then status = "" end
	window:Show()
	refresh(true)
end

SLASH_RAIDRUNDOWN1 = "/rr"
SLASH_RAIDRUNDOWN2 = "/rundown"
SlashCmdList.RAIDRUNDOWN = RaidRundown_Toggle
