-- Er Patto: la strada der 60. At 60 the cap has nothing more to say: in its place, on the Baretto and on the bar on
-- screen, what there is to do now. The raids, one at a time with the arrows, each boss in grey until the patto kills it
-- (by itself); the next raid night (a caciara as the others: who's in); my weakest piece; the gold for the epic mount; the
-- PvP rank, up to the last one.
-- The kills are counters as the others (stats.t.b1, b2...): a boss is down when anyone of the patto has it.
-- Cost: one look at a table when a boss dies, one for each boss when a record changes; the rest only while it's on screen.
local ADDON, ns = ...
local U, T, UI = ns.U, ns.T, ns.UI
local H = UI.H
local R = {}
ns.Strada = R

local GREY, GOLD, GREEN, ORANGE = "|cff9d9d9d", "|cffffd100", "|cff20ff20", "|cffff8000"
local ICONS = "Interface\\Icons\\"

-- the raids, the smallest first (the number: the game's own of the fight, the same in every language). The order is
-- the counters' name (b1, b2...): once out, a new raid goes at the end and nothing moves
local DOOR, AMULET = "Dietro la porta: ce vò la Brooch of the Wardens.", "Ognuno deve avecce er Drakefire Amulet."
R.RAIDS = {
  { n = "The Barrow Deeps", men = 10,
    { 3491, "Chillhowl", "Spell_Nature_SpiritWolf" }, { 3486, "Elder Tangleclaw", "Ability_Hunter_Pet_Bear" },
    { 3489, "Khalith the Dreadspinner", "Ability_Hunter_Pet_Spider" }, { 3483, "Well of Sorrow", "Spell_Frost_SummonWaterElemental" },
    { 3484, "Amethrax", "INV_Misc_Gem_Amethyst_02" }, { 3485, "Ravus and Darlissa", "Spell_Shadow_Charm", DOOR },
    { 3487, "Del'lynar Songwood", "Spell_Nature_StarFall", DOOR }, { 3490, "Sonya Darkhallow", "INV_Weapon_ShortBlade_06", DOOR },
    { 3488, "Umbrinoth", "Spell_Shadow_Twilight", "Er boss segreto." } },
  { n = "Hyjal Summit", men = 20,
    { 3337, "Bandalar, Summit Guardian", "Spell_Nature_ProtectionformNature" }, { 3338, "Old Gloomlurker", "INV_Misc_MonsterClaw_04" },
    { 3339, "Time-Lost Battalion", "INV_Misc_PocketWatch_02" }, { 3340, "Sylvestris and Stormwraith", "Spell_Nature_Lightning" },
    { 3341, "Priestess of the Eclipse", "Spell_Holy_ElunesGrace" }, { 3342, "The Restoration of Ala'ro", "Spell_Nature_HealingTouch" },
    { 3343, "Tracker Stillwind", "INV_Weapon_Bow_07" }, { 3344, "Ancient of Decay", "Spell_Nature_NatureTouchDecay" },
    { 3345, "Gharalis the Abyssal", "Spell_Frost_SummonWaterElemental_2" }, { 3346, "Kathris the Haunted", "Spell_Shadow_Possession" },
    { 3347, "Council of Thorns", "Spell_Nature_Thorns" }, { 3348, "Nythus the Dreambound", "INV_Misc_Head_Dragon_Green" },
    { 3349, "The Wild King", "INV_Crown_02" } },
  { n = "Onyxia's Lair", men = 40, { 1084, "Onyxia", "INV_Misc_Head_Dragon_01", AMULET } },
}
R.BOSSES = {}
for _, raid in ipairs(R.RAIDS) do
  for _, x in ipairs(raid) do
    x.i = #R.BOSSES + 1
    R.BOSSES[x.i] = { id = x[1], n = x[2], icon = x[3], raid = raid }
  end
end
R.SETTLE = 900          -- seconds from my first time here: what comes in is old
R.TOGETHER = 5          -- how many of the patto in the group for a kill to be the patto's
R.MOUNT = 1000          -- the gold of the riding for the epic mount
R.MOUNT_SPELL = 33391   -- Journeyman Riding
R.FACTION = 2800        -- the game keeps the PvP rank as this faction's renown
R.RANKS, R.POINTS = 14, 24750

local function Num(x) return U.Plain(x, "number") end
-- mine, from 60 on
function R.On()
  local rec = ns.MyRecord and ns.MyRecord()
  return rec and (rec.lv or 0) >= 60 and not ns.alt or false
end

----------------------------------------------------------------------
-- the bosses
----------------------------------------------------------------------
local function Has(rec, i) local t = rec and rec.stats and rec.stats.t return t and (t["b" .. i] or 0) > 0 or false end
-- is boss i down; how many of a raid's are
-- (one seen down once stays down: also with who did it gone from the patto, or a copy of his counters come through a
-- version older than this, which leaves them out)
function R.Down(i)
  local st = ns.state
  local seen = st and ns.db and type(ns.db.strada) == "table" and ns.db.strada[st.code]
  if type(seen) == "table" and seen[i] then return true end
  for _, m in pairs(ns.state and ns.state.members or {}) do if Has(m, i) then return true end end
  return false
end
function R.Count(raid)
  local n = 0
  for _, x in ipairs(raid) do if R.Down(x.i) then n = n + 1 end end
  return n
end
function R.IsBoss(name)
  for _, b in ipairs(R.BOSSES) do if b.n == name then return true end end
  return false
end
-- a boss dead in front of me (two of the game's events say it: once)
local lastAt = {}
function R.Killed(id)
  id = Num(id)
  if not id or ns.alt or not (ns.MyRecord and ns.MyRecord()) then return end
  for i, b in ipairs(R.BOSSES) do
    if b.id == id then
      local now = U.Now()
      if now - (lastAt[i] or 0) < 300 then return end
      local _, with = T.WithPatto()
      if with + 1 < R.TOGETHER then return end
      lastAt[i] = now
      T.Bump("b" .. i)
      return
    end
  end
end
-- one never seen down in a record that changed: in the news, and announced if it's now and not from while I was away (one
-- for all, if they're more). What was done before I came in (or before this version) isn't news: marked, and that's all
function R.Check(rec)
  local st, N = ns.state, ns.News
  if not (st and ns.db and N and rec) or ns.db.opts.testMode then return end
  ns.db.strada = type(ns.db.strada) == "table" and ns.db.strada or {}
  local seen = ns.db.strada[st.code]
  if type(seen) ~= "table" then seen = { at = U.Now() } ns.db.strada[st.code] = seen end
  local new = U.Now() - (seen.at or 0) < R.SETTLE
  local last
  for i, b in ipairs(R.BOSSES) do
    if not seen[i] and Has(rec, i) then
      seen[i] = true
      last = b
      if not new then N.Add(GOLD .. b.n .. "|r è ito giù!") end
    end
  end
  if not last or new or not N.Live() then return end
  local n = R.Count(last.raid)
  N.Banner(last.n .. " è ito giù!", n >= #last.raid and (last.raid.n .. " è robba nostra!") or (last.raid.n .. ": " .. n .. " boss su " .. #last.raid .. "."),
    nil, "evento", { head = "La strada der 60", icon = ICONS .. last.icon, secs = 9 })
end
ns.On("MemberUpdated", function(rec) R.Check(rec) end)
ns.On("SelfChanged", function(state) if state == ns.state and not ns.alt then R.Check(ns.MyRecord()) end end)

----------------------------------------------------------------------
-- what's still to do
----------------------------------------------------------------------
-- the next night, whatever the raid: the caciara, "7 su 10", my answer
function R.Next()
  local L = ns.Lunario
  for _, e in ipairs(L and L.Upcoming() or {}) do
    if L.IsRaid(e) then
      local yes, _, mine = L.Answers(e)
      return e, #yes .. ((e.m or 0) > 0 and (" su " .. e.m) or ""), mine
    end
  end
end

-- (the game's own word for each slot)
local SLOTS = { { 1, "HEADSLOT", "Head" }, { 2, "NECKSLOT", "Neck" }, { 3, "SHOULDERSLOT", "Shoulder" }, { 5, "CHESTSLOT", "Chest" },
  { 6, "WAISTSLOT", "Waist" }, { 7, "LEGSSLOT", "Legs" }, { 8, "FEETSLOT", "Feet" }, { 9, "WRISTSLOT", "Wrist" },
  { 10, "HANDSSLOT", "Hands" }, { 11, "FINGER0SLOT", "Finger" }, { 12, "FINGER1SLOT", "Finger" }, { 13, "TRINKET0SLOT", "Trinket" },
  { 14, "TRINKET1SLOT", "Trinket" }, { 15, "BACKSLOT", "Back" }, { 16, "MAINHANDSLOT", "Main Hand" },
  -- (the other hand and the ranged one only when there's something in them)
  { 17, "SECONDARYHANDSLOT", "Off Hand", true }, { 18, "RANGEDSLOT", "Ranged", true } }
-- (the PvP insignia says item level 1: it's not a weak piece)
-- my weakest piece: its slot's name, its item level (0: nothing there), its item
function R.Weakest()
  local rec = ns.MyRecord()
  if not (rec and type(rec.eq) == "string") then return nil end
  local gear = T.ParseEquipment(rec.eq)
  local name, low, item
  for _, s in ipairs(SLOTS) do
    local it = gear[s[1]]
    local il = it and (it.il or 0) or 0
    if (it and il > 1 or not it and not s[4]) and (not low or il < low) then
      name, low, item = type(_G[s[2]]) == "string" and _G[s[2]] or s[3], il, it and it.id
    end
  end
  return name, low, item
end

local function Knows(id)
  for _, fn in ipairs({ IsPlayerSpell or false, IsSpellKnown or false, C_SpellBook and C_SpellBook.IsSpellKnown or false }) do
    if fn then
      local ok, yes = pcall(fn, id)
      if ok and U.Plain(yes, "boolean") then return true end
    end
  end
  return false
end
function R.Mount()
  if Knows(R.MOUNT_SPELL) then return GREEN .. "ce l'hai|r" end
  local rec = ns.MyRecord()
  if rec and (rec.cls == "PALADIN" or rec.cls == "WARLOCK") then return "co' la quest de classe" end
  local left = R.MOUNT - math.floor((Num(GetMoney and GetMoney()) or 0) / 10000)
  return left > 0 and ("te mancano " .. (U.Thousands and U.Thousands(left) or left) .. " oro") or (GREEN .. "c'hai li sordi: valla a pijà!|r")
end

-- my PvP rank, my points, how many for the last rank, how far one can get this week (nil: the client doesn't say)
function R.Rank()
  local api = C_MajorFactions
  if not (api and api.GetMajorFactionProgressionInfo) then return nil end
  local ok, d = pcall(api.GetMajorFactionProgressionInfo, R.FACTION)
  if not ok or type(d) ~= "table" then return nil end
  local rank, max = Num(d.renownLevel) or 0, Num(d.maxLevel) or 0
  if max <= 0 then max = R.RANKS end
  local function Total(lv)
    local okT, v = pcall(api.GetTotalReputationForRenownLevel, R.FACTION, lv)
    return okT and Num(v) or 0
  end
  local goal = Total(max)
  if goal <= 0 then goal = R.POINTS end
  return { rank = rank, max = max, goal = goal, pts = rank >= max and goal or math.min(goal, Total(rank) + (Num(d.renownReputationEarned) or 0)),
    week = Num(d.currentWeekProgressiveMaxLevel) }
end
-- the badge of 1.12 (the client's newer one if it has lost it)
local function Badge(n)
  local file = string.format("Interface\\PvPRankBadges\\PvPRank%02d", n)
  if GetFileIDFromPath then
    local ok, id = pcall(GetFileIDFromPath, file)
    if ok and not id then return nil, "UI-Character-Info-Honor-Icon-" .. n end
  end
  return file
end
local function SetBadge(tex, n)
  local file, atlas = Badge(n)
  if file then tex:SetTexture(file) elseif tex.SetAtlas then pcall(tex.SetAtlas, tex, atlas) end
end
-- "High Warlord", as the client calls it (the ranks begin at 5 in its names)
function R.RankName(n)
  local side = UnitFactionGroup and U.Plain((UnitFactionGroup("player")), "string") == "Alliance" and 1 or 0
  local t = _G["PVP_RANK_" .. (n + 4) .. "_" .. side]
  return type(t) == "string" and t or n == 14 and (side == 1 and "Grand Marshal" or "High Warlord") or ("Rank " .. n)
end

-- the last rank by name, and how far one can get this week
function R.RankTip(rk)
  local max = rk and rk.max or R.RANKS
  local tip = { "Rank " .. max .. ": " .. R.RankName(max) }
  if rk and rk.week and rk.week > 0 and rk.week < max then tip[2] = "'Sta settimana se pò arrivà ar rank " .. rk.week .. "." end
  return tip
end

----------------------------------------------------------------------
-- the two bars on screen, one on the other: "Boss (3/22)", all the raids' together, and "Rank 5/14 (5.550/24.750)", up to
-- the last rank
----------------------------------------------------------------------
local function K(x) return U.Thousands and U.Thousands(x) or tostring(x) end
function R.Hud()
  local all, tip = 0, { "Li boss der patto" }
  for _, raid in ipairs(R.RAIDS) do
    local c = R.Count(raid)
    all = all + c
    tip[#tip + 1] = raid.n .. ": " .. c .. " boss su " .. #raid .. "."
  end
  local e, count = R.Next()
  if e then tip[#tip + 1] = "Prossimo raid: " .. e.n .. ", " .. U.Day(e.t) .. ", " .. U.HM(e.t) .. " (" .. count .. ")." end
  local rk = R.Rank()
  return { fill = all / #R.BOSSES, text = "Boss (" .. all .. "/" .. #R.BOSSES .. ")", tip = tip },
    { fill = rk and rk.pts / rk.goal or 0, text = rk and ("Rank " .. rk.rank .. "/" .. rk.max .. " (" .. K(rk.pts) .. "/" .. K(rk.goal) .. ")") or "Rank ?", tip = R.RankTip(rk) }
end

----------------------------------------------------------------------
-- the box on the Baretto, where er cap was
----------------------------------------------------------------------
local function Cell(box, x, label)
  local c = CreateFrame("Frame", nil, box)
  c:SetSize(168, 28)
  c:SetPoint("TOPLEFT", x, -103)
  c:EnableMouse(true)
  c.icon = c:CreateTexture(nil, "ARTWORK")
  c.icon:SetSize(24, 24)
  c.icon:SetPoint("LEFT", 0, 0)
  c.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
  c.label = H.Text(c, "GameFontNormalSmall", label, 138)
  c.label:SetPoint("TOPLEFT", 30, -2)
  c.text = H.Text(c, "GameFontHighlightSmall", "", 138)
  c.text:SetPoint("TOPLEFT", 30, -15)
  if c.text.SetWordWrap then c.text:SetWordWrap(false) end
  c:SetScript("OnLeave", H.HideTip)
  return c
end

-- one raid at a time: the arrows of the spellbook, its name, its bosses in a row (as big as they fit)
local ROW, MOST = 344, 13
local shown -- the raid looked at (nil: the first one not finished)
local function Page()
  if shown then return shown end
  for i, raid in ipairs(R.RAIDS) do if R.Count(raid) < #raid then return i end end
  return #R.RAIDS
end
local function Arrow(box, dir)
  local a = CreateFrame("Button", nil, box)
  a:SetSize(22, 22)
  a:SetPoint(dir < 0 and "TOPLEFT" or "TOPRIGHT", dir < 0 and 9 or -9, -24)
  local base = "Interface\\Buttons\\UI-SpellbookIcon-" .. (dir < 0 and "Prev" or "Next") .. "Page-"
  a:SetNormalTexture(base .. "Up")
  a:SetPushedTexture(base .. "Down")
  a:SetDisabledTexture(base .. "Disabled")
  a:SetHighlightTexture("Interface\\Buttons\\UI-Common-MouseHilight", "ADD")
  a:SetScript("OnClick", function() shown = math.max(1, math.min(#R.RAIDS, Page() + dir)) UI.Refresh() end)
  return a
end
local function BossIcon(box)
  local s = CreateFrame("Frame", nil, box)
  s:EnableMouse(true)
  s.icon = s:CreateTexture(nil, "ARTWORK")
  s.icon:SetAllPoints()
  s.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
  s.ring = s:CreateTexture(nil, "OVERLAY")
  s.ring:SetTexture("Interface\\Buttons\\UI-Quickslot2")
  s.ring:SetPoint("CENTER", 0, -1)
  s:SetScript("OnEnter", function(self)
    local x = self.boss
    if x then H.Tip(self, { x[2], self.down and (GREEN .. "Ito giù.|r") or "Er patto nun l'ha ancora buttato giù.", not self.down and x[4] or nil }) end
  end)
  s:SetScript("OnLeave", H.HideTip)
  return s
end

function R.Build(v)
  local b = H.Box(v, 368, 176)
  b:SetPoint("TOPLEFT", 0, 0)
  v.roadBox = b
  local t = H.Text(b, "GameFontNormal", "La strada der 60", 200)
  t:SetPoint("TOPLEFT", 12, -10)
  b.count = H.Text(b, "GameFontHighlightSmall", "", 140, "RIGHT")
  b.count:SetPoint("TOPRIGHT", -12, -12)
  b.prev, b.next = Arrow(b, -1), Arrow(b, 1)
  b.raid = H.Text(b, "GameFontNormalSmall", "", 280, "CENTER")
  b.raid:SetPoint("TOP", 0, -30)
  b.boss = {}
  for i = 1, MOST do b.boss[i] = BossIcon(b) end
  -- the next night: a click opens the caciara
  local r = CreateFrame("Button", nil, b)
  r:SetSize(346, 18)
  r:SetPoint("TOPLEFT", 10, -82)
  r:SetHighlightTexture("Interface\\Buttons\\UI-Listbox-Highlight2", "ADD")
  r.text = H.Text(r, "GameFontHighlightSmall", "", 250)
  r.text:SetPoint("LEFT", 2, 0)
  if r.text.SetWordWrap then r.text:SetWordWrap(false) end
  r.right = H.Text(r, "GameFontHighlightSmall", "", 100, "RIGHT")
  r.right:SetPoint("RIGHT", -2, 0)
  r:SetScript("OnClick", function(self) if self.id and ns.Lunario then ns.Lunario.Show(self.id) end end)
  b.night = r
  b.new = H.Btn(b, "Mettilo", 70, function() if ns.Lunario then ns.Lunario.OpenRaid(R.RAIDS[Page()].n) end end, 18)
  b.new:SetPoint("TOPRIGHT", -10, -82)
  -- (over the line, which took its clicks)
  b.new:SetFrameLevel(r:GetFrameLevel() + 5)
  -- my weakest piece, the epic mount
  b.weak = Cell(b, 12, "Er pezzo più scarso")
  b.weak:SetScript("OnEnter", function(self)
    if not (self.item and GameTooltip) then return end
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    if GameTooltip.SetHyperlink then pcall(GameTooltip.SetHyperlink, GameTooltip, "item:" .. self.item) end
    GameTooltip:Show()
  end)
  b.mount = Cell(b, 188, "Epic mount")
  b.mount.icon:SetTexture(ICONS .. "Ability_Mount_Undeadhorse")
  -- the PvP rank: my badge, the points on the way, the last one's badge
  local p = CreateFrame("Frame", nil, b)
  p:SetSize(344, 36)
  p:SetPoint("TOPLEFT", 12, -133)
  p:EnableMouse(true)
  p.mine = p:CreateTexture(nil, "ARTWORK")
  p.mine:SetSize(26, 26)
  p.mine:SetPoint("LEFT", 0, 0)
  p.goal = p:CreateTexture(nil, "ARTWORK")
  p.goal:SetSize(36, 36)
  p.goal:SetPoint("RIGHT", 0, 0)
  local slot = H.Box(p, 264, 22)
  slot:SetPoint("LEFT", 34, 0)
  p.bar = CreateFrame("StatusBar", nil, slot)
  p.bar:SetPoint("TOPLEFT", 4, -4)
  p.bar:SetPoint("BOTTOMRIGHT", -4, 4)
  p.bar:SetStatusBarTexture("Interface\\TargetingFrame\\UI-StatusBar")
  p.bar:SetStatusBarColor(0.75, 0.1, 0.1)
  p.bar:SetMinMaxValues(0, 1)
  p.text = H.Text(p.bar, "GameFontHighlightSmall", "", 250, "CENTER")
  p.text:SetPoint("CENTER", 0, 0)
  p:SetScript("OnEnter", function(self) if self.tip then H.Tip(self, self.tip) end end)
  p:SetScript("OnLeave", H.HideTip)
  b.pvp = p
  b:Hide()
end

local function ItemIcon(id)
  local fn = C_Item and C_Item.GetItemIconByID or GetItemIcon
  if not (fn and id) then return nil end
  local ok, icon = pcall(fn, id)
  return ok and icon or nil
end

function R.Refresh(v)
  local b = v.roadBox
  local all = 0
  for _, raid in ipairs(R.RAIDS) do all = all + R.Count(raid) end
  b.count:SetText(all .. " boss su " .. #R.BOSSES)
  local page = Page()
  local raid = R.RAIDS[page]
  b.prev:SetEnabled(page > 1)
  b.next:SetEnabled(page < #R.RAIDS)
  local n = R.Count(raid)
  b.raid:SetText(raid.n .. GREY .. "  in " .. raid.men .. "|r  " .. (n >= #raid and GREEN or "|cffffffff") .. n .. " su " .. #raid .. "|r")
  local step = math.min(44, math.floor((ROW + 4) / #raid))
  local size = math.min(30, step - 4)
  local x0 = 12 + math.floor((ROW - step * (#raid - 1) - size) / 2)
  for i, s in ipairs(b.boss) do
    local x = raid[i]
    s.boss = x
    s:SetShown(x ~= nil)
    if x then
      s:ClearAllPoints()
      s:SetPoint("LEFT", b, "TOPLEFT", x0 + (i - 1) * step, -62)
      s:SetSize(size, size)
      s.ring:SetSize(size * 52 / 30, size * 52 / 30)
      s.down = R.Down(x.i)
      s.icon:SetTexture(ICONS .. x[3])
      s.icon:SetDesaturated(not s.down)
      s.icon:SetAlpha(s.down and 1 or 0.5)
    end
  end
  local e, count, mine = R.Next()
  b.night.id = e and e.id or nil
  b.night:EnableMouse(e ~= nil)
  b.new:SetShown(not e)
  if e then
    b.night.text:SetText(GOLD .. e.n .. ":|r " .. U.Day(e.t) .. ", " .. U.HM(e.t))
    b.night.right:SetText(count .. (mine == nil and (" " .. ORANGE .. "ce stai?|r") or mine == 1 and (" " .. GREEN .. "ce stai|r") or mine == 2 and (" " .. GOLD .. "forse|r") or (" " .. GREY .. "nun ce vai|r")))
  else
    b.night.text:SetText(GREY .. "Nessun raid in programma.|r")
    b.night.right:SetText("")
  end
  local name, il, item = R.Weakest()
  b.weak.item = item
  b.weak.icon:SetTexture(ItemIcon(item) or "Interface\\PaperDoll\\UI-PaperDoll-Slot-Trinket")
  b.weak.text:SetText(name and (name .. (il > 0 and (", item level " .. il) or ": gnente")) or "?")
  b.mount.text:SetText(R.Mount())
  local rk = R.Rank()
  local p = b.pvp
  local max = rk and rk.max or R.RANKS
  SetBadge(p.goal, max)
  p.mine:SetShown(rk ~= nil and rk.rank > 0)
  if rk and rk.rank > 0 then SetBadge(p.mine, rk.rank) end
  p.bar:SetValue(rk and rk.pts / rk.goal or 0)
  p.text:SetText(rk and ("PvP, rank " .. rk.rank .. ": " .. K(rk.pts) .. " su " .. K(rk.goal)) or "PvP, rank ?")
  p.tip = R.RankTip(rk)
end
