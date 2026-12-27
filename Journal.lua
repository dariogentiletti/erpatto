-- Er Patto: the journal. A raw record of the adventure, kept on this account for every character, so that a future
-- version can show (or turn into titles) things nobody thought of yet: which mobs you killed and how many times,
-- what dropped, where the gold came from and where it went, who you played with, how you died, and so on.
-- Nothing here is sent to the others: a later version can share totals computed from it.
-- Every list has a cap and every table only grows by keys that matter, so the saved file stays small.
local ADDON, ns = ...
local U, T = ns.U, ns.T
local J = {}
ns.J = J

J.VERSION = 1
local CAP = { deaths = 300, levels = 70, loot = 600, equip = 300, dungeons = 300, bgs = 300, duels = 400, flights = 300,
  profs = 400, sessions = 200, rep = 60, vend = 600 }

local function Plain(v, kind) return U.Plain(v, kind) end
local function Safe(f, ...)
  if type(f) ~= "function" then return nil end
  local ok, a, b, c, d, e, g, h, i = pcall(f, ...)
  if not ok then return nil end
  return a, b, c, d, e, g, h, i
end

local function Zone()
  local z = GetRealZoneText and Plain(Safe(GetRealZoneText), "string")
  return (z and z ~= "") and z or nil
end

local function Level() return Plain(Safe(UnitLevel, "player"), "number") end

-- the journal of the logged-in character
function J.Get()
  if not (ns.db and ns.me) then return nil end
  ns.db.journal = ns.db.journal or {}
  local j = ns.db.journal[ns.me]
  if not j then
    j = { v = J.VERSION, name = ns.myName, since = U.Now() }
    ns.db.journal[ns.me] = j
  end
  for _, k in ipairs({ "kills", "items", "spells", "zones", "together", "money", "xp", "deaths", "levels", "loot", "equip",
    "dungeons", "bgs", "duels", "flights", "profs", "sessions", "rep", "counters", "vend" }) do
    j[k] = j[k] or {}
  end
  return j
end

local function Push(list, entry, cap)
  table.insert(list, entry)
  while #list > cap do table.remove(list, 1) end
end

local function Add(t, key, n)
  t[key] = (t[key] or 0) + (n or 1)
end

----------------------------------------------------------------------
-- kills: mobs you had targeted when they died with your tag, and corpses you looted. Each mob counts once.
----------------------------------------------------------------------
local counted, seenName = {}, {}

local function NpcOf(guid)
  if type(guid) ~= "string" then return nil end
  local kind, _, _, _, _, id = guid:match("^(%a+)%-([^-]*)%-([^-]*)%-([^-]*)%-([^-]*)%-([^-]*)")
  if kind ~= "Creature" and kind ~= "Vehicle" then return nil end
  return tonumber(id)
end

local function Remember(unit)
  local guid = Plain(Safe(UnitGUID, unit), "string")
  if not guid or not NpcOf(guid) then return end
  local name = Plain(Safe(UnitName, unit), "string")
  if name then
    seenName[guid] = { n = name, lv = Plain(Safe(UnitLevel, unit), "number"), c = Plain(Safe(UnitClassification, unit), "string"),
      t = Plain(Safe(UnitCreatureType, unit), "string") }
  end
end

local function CountKill(guid)
  if counted[guid] then return end
  counted[guid] = true
  local j = J.Get()
  local id = NpcOf(guid)
  if not (j and id) then return end
  local info = seenName[guid] or {}
  local k = j.kills[id] or { n = info.n, c = 0 }
  k.c = k.c + 1
  k.n = k.n or info.n
  k.lv = info.lv or k.lv
  k.cl = info.c or k.cl
  k.ty = info.t or k.ty
  k.last = U.Now()
  k.z = Zone() or k.z
  j.kills[id] = k
  Add(j.counters, "kills")
  if info.c == "elite" or info.c == "rareelite" or info.c == "worldboss" then Add(j.counters, "eliteKills") end
  ns.Fire("J_Kill", id, k)
end

-- the game says who killed what (PARTY_KILL, the event Midnight and Forever give in place of the combat log): a
-- kill by me or by someone in my group, grey mobs too. Where the client has it, the guesses below aren't needed.
function J.UsesPartyKill()
  if not (C_EventUtils and C_EventUtils.IsEventValid) then return false end
  local ok, valid = pcall(C_EventUtils.IsEventValid, "PARTY_KILL")
  return ok and valid == true
end

local function InMyGroup(guid)
  if guid == ns.me then return true end
  if IsGUIDInGroup then
    local ok, yes = pcall(IsGUIDInGroup, guid)
    if ok and yes == true then return true end
  end
  return false
end

function J.OnPartyKill(attacker, target)
  attacker, target = Plain(attacker, "string"), Plain(target, "string")
  if not (attacker and target and NpcOf(target)) then return end
  if InMyGroup(attacker) then CountKill(target) end
end

function J.CheckDeath(unit)
  local guid = Plain(Safe(UnitGUID, unit), "string")
  if not guid or not NpcOf(guid) then return end
  Remember(unit)
  if Safe(UnitIsDead, unit) == true and Safe(UnitIsTapDenied, unit) ~= true then CountKill(guid) end
end

----------------------------------------------------------------------
-- loot window: every corpse you loot is a kill; items with source, fishing apart
----------------------------------------------------------------------
local function QualityOfLink(link)
  local id = link and tonumber(link:match("item:(%d+)"))
  if not id then return nil, nil end
  local q
  if C_Item and C_Item.GetItemQualityByID then q = Plain(Safe(C_Item.GetItemQualityByID, id), "number") end
  if not q then
    local hex = link:match("|c(%x%x%x%x%x%x%x%x)")
    local map = { ff9d9d9d = 0, ffffffff = 1, ff1eff00 = 2, ff0070dd = 3, ffa335ee = 4, ffff8000 = 5 }
    q = hex and map[hex:lower()]
  end
  return id, q
end

function J.OnLootOpened()
  local j = J.Get()
  if not j then return end
  local fishing = Safe(IsFishingLoot) == true
  if fishing then
    Add(j.counters, "fishingLoots")
    local caught = 0
    for slot = 1, Plain(Safe(GetNumLootItems), "number") or 0 do
      local _, _, qty = Safe(GetLootSlotInfo, slot)
      caught = caught + (Plain(qty, "number") or 1)
    end
    ns.Fire("J_Fish", math.max(1, caught))
  end
  local n = Plain(Safe(GetNumLootItems), "number") or 0
  for slot = 1, n do
    if GetLootSourceInfo then
      local src = { Safe(GetLootSourceInfo, slot) }
      for i = 1, #src, 2 do
        local g = Plain(src[i], "string")
        if g and NpcOf(g) then CountKill(g) end
      end
    end
    local link = Plain(Safe(GetLootSlotLink, slot), "string")
    if link then
      local id, q = QualityOfLink(link)
      if id and q and q >= 2 then
        Push(j.loot, { id = id, q = q, at = U.Now(), z = Zone(), lv = Level(), fish = fishing or nil }, CAP.loot)
      end
    end
  end
end

-- what lands in the bags (loot, quest rewards, crafts, purchases), counted by item
local lootPats
-- "You receive loot: %sx%d." -> "^You receive loot: (.+)x(%d+)%.$" (positional %1$s too)
local function LootPattern(fmt)
  local p = fmt:gsub("([%(%)%.%%%+%-%*%?%[%]%^%$])", "%%%1")
  p = p:gsub("%%%%%d%%%$s", "(.+)"):gsub("%%%%%d%%%$d", "(%%d+)"):gsub("%%%%s", "(.+)"):gsub("%%%%d", "(%%d+)")
  return "^" .. p .. "$"
end

function J.OnLootMessage(msg)
  if type(msg) ~= "string" or U.IsSecret(msg) then return end
  local j = J.Get()
  if not j then return end
  lootPats = lootPats or {}
  if not lootPats.ready then
    lootPats.ready = true
    for _, k in ipairs({ "LOOT_ITEM_SELF_MULTIPLE", "LOOT_ITEM_SELF", "LOOT_ITEM_PUSHED_SELF_MULTIPLE", "LOOT_ITEM_PUSHED_SELF",
      "LOOT_ITEM_CREATED_SELF_MULTIPLE", "LOOT_ITEM_CREATED_SELF" }) do
      local fmt = _G[k]
      if type(fmt) == "string" then
        lootPats[#lootPats + 1] = { pat = LootPattern(fmt), created = k:find("CREATED") and true, pushed = k:find("PUSHED") and true }
      end
    end
  end
  for _, p in ipairs(lootPats) do
    local caps = p.pat and { string.match(msg, p.pat) }
    if caps and #caps > 0 then
      local link = caps[1]
      local count = tonumber(caps[2] or "") or 1
      local id, q = QualityOfLink(link)
      if id then
        local it = j.items[id] or { c = 0 }
        it.c = it.c + count
        it.q = q or it.q
        it.first = it.first or U.Now()
        if p.created then it.made = (it.made or 0) + count end
        j.items[id] = it
        ns.Fire("J_Item", id, q, count, p.created and "created" or (p.pushed and "pushed" or "loot"), link)
      end
      return
    end
  end
end

----------------------------------------------------------------------
-- experience: from quests and from everything else
----------------------------------------------------------------------
local lastXp, lastXpMax, lastLevel
local questXpAt = 0
function J.OnQuestXp() questXpAt = U.Now() end
function J.OnXp()
  local j = J.Get()
  if not j then return end
  local xp, xpm, lv = Plain(Safe(UnitXP, "player"), "number"), Plain(Safe(UnitXPMax, "player"), "number"), Level()
  if not (xp and xpm and lv) then return end
  if lastXp and lastLevel then
    local gain
    if lv == lastLevel then gain = xp - lastXp
    elseif lv == lastLevel + 1 then gain = (lastXpMax - lastXp) + xp end
    if gain and gain > 0 then
      Add(j.xp, "total", gain)
      -- experience not from a quest: a mob killed (works where the target's death can't be read)
      if U.Now() - questXpAt > 2 and not J.UsesPartyKill() then ns.Fire("J_XpKill") end
    end
  end
  lastXp, lastXpMax, lastLevel = xp, xpm, lv
end

----------------------------------------------------------------------
-- gold: every change, filed under where you were when it happened
----------------------------------------------------------------------
local open = {}
local lastMoney, lastQuestAt = nil, 0
local PLACES = { MERCHANT_SHOW = "merchant", TRAINER_SHOW = "trainer", TAXIMAP_OPENED = "taxi", MAIL_SHOW = "mail",
  AUCTION_HOUSE_SHOW = "auction", TRADE_SHOW = "trade", BANKFRAME_OPENED = "bank", LOOT_OPENED = "loot" }
local CLOSES = { MERCHANT_CLOSED = "merchant", TRAINER_CLOSED = "trainer", TAXIMAP_CLOSED = "taxi", MAIL_CLOSED = "mail",
  AUCTION_HOUSE_CLOSED = "auction", TRADE_CLOSED = "trade", BANKFRAME_CLOSED = "bank", LOOT_CLOSED = "loot" }

local openedAt, closing = {}, {}
local function Where()
  if U.Now() - lastQuestAt <= 2 then return "quest" end
  for _, k in ipairs({ "auction", "mail", "trade", "taxi", "trainer", "merchant", "bank", "loot" }) do
    -- a window whose closing never arrived: once the game says it isn't open, it isn't
    if open[k] and not closing[k] and GetTime and GetTime() - (openedAt[k] or 0) > 5 and T and T.StillOpen and T.StillOpen(k) == false then
      open[k] = nil
    end
    if open[k] then return k end
  end
  return "other"
end

function J.OnMoney()
  local j = J.Get()
  local m = Plain(Safe(GetMoney), "number")
  if not (j and m) then return end
  if lastMoney and m ~= lastMoney then
    local d = m - lastMoney
    local where = Where()
    if d > 0 then Add(j.money, "in_" .. where, d) else Add(j.money, "out_" .. where, -d) end
    if where == "merchant" and d > 0 and J.OnVendorGold then J.OnVendorGold(d) end
    if where == "taxi" and d < 0 then
      Push(j.flights, { at = U.Now(), from = Zone(), cost = -d }, CAP.flights)
      Add(j.counters, "flights")
      ns.Fire("J_Flight")
    end
  end
  lastMoney = m
  if m > (j.money.peak or 0) then j.money.peak = m end
end

----------------------------------------------------------------------
-- sold to a vendor: what left the bags at a merchant, once the gold that came in matches what the vendor pays for
-- it. The auction house addons never see these sales; the AH radar reads them from here, so something sold to a
-- vendor doesn't stay "in your bags" there. Used, destroyed or equipped things bring no gold and don't count;
-- buying something back takes its sale off again.
----------------------------------------------------------------------
local bagsSeen, pending, credit, visitAt = nil, {}, { n = 0, at = 0 }, 0

local function SlotItem(bag, slot)
  if C_Container and C_Container.GetContainerItemInfo then
    local info = Safe(C_Container.GetContainerItemInfo, bag, slot)
    if type(info) ~= "table" then return nil end
    return Plain(info.itemID, "number"), Plain(info.stackCount, "number")
  end
  local _, n, _, _, _, _, link = Safe(GetContainerItemInfo, bag, slot)
  link = Plain(link, "string")
  return link and tonumber(link:match("item:(%d+)")), Plain(n, "number")
end

local function Bags()
  local out = {}
  local slotsOf = (C_Container and C_Container.GetContainerNumSlots) or GetContainerNumSlots
  for bag = 0, NUM_BAG_SLOTS or 4 do
    for slot = 1, Plain(Safe(slotsOf, bag), "number") or 0 do
      local id, n = SlotItem(bag, slot)
      if id and n then out[id] = (out[id] or 0) + n end
    end
  end
  return out
end

-- what a vendor pays for one (nil: the client doesn't know yet)
J.Bags = Bags

local function VendorPrice(id)
  local f = (C_Item and C_Item.GetItemInfo) or GetItemInfo
  if type(f) ~= "function" then return nil end
  local ok, _, _, _, _, _, _, _, _, _, _, price = pcall(f, id)
  return ok and Plain(price, "number") or nil
end

-- a sale counts when the gold that came in is what one of the things that left pays, or the oldest few together
local function Settle()
  local j, now = J.Get(), U.Now()
  for i = #pending, 1, -1 do if now - pending[i].at > 5 then table.remove(pending, i) end end
  if now - credit.at > 5 then credit.n = 0 end
  if not j or credit.n <= 0 or #pending == 0 then return end
  local function Log(s, p)
    Push(j.vend, { at = s.at, id = s.id, n = s.n, p = p }, CAP.vend)
    if ns.T and ns.T.OnVendorSold then ns.T.OnVendorSold(s.id, s.n) end
  end
  for i, s in ipairs(pending) do
    if s.p == credit.n or (not s.p and #pending == 1) then
      table.remove(pending, i)
      Log(s, credit.n)
      credit.n = 0
      return
    end
  end
  local sum, upto = 0, nil
  for i, s in ipairs(pending) do
    if not s.p then break end
    sum = sum + s.p
    if sum == credit.n then upto = i break end
    if sum > credit.n then break end
  end
  if not upto then return end
  for _ = 1, upto do local s = table.remove(pending, 1) Log(s, s.p) end
  credit.n = 0
end

function J.OnMerchantShow()
  bagsSeen, visitAt, pending, credit.n = Bags(), U.Now(), {}, 0
end

function J.OnBags()
  if not (bagsSeen and Where() == "merchant") then return end
  local j, now, at = J.Get(), Bags(), U.Now()
  for id, was in pairs(bagsSeen) do
    local left = now[id] or 0
    if left < was then
      local u = VendorPrice(id)
      -- a vendor pays nothing for it: it left the bags some other way
      if u ~= 0 then table.insert(pending, { at = at, id = id, n = was - left, p = u and u * (was - left) or nil }) end
    end
  end
  for id, n in pairs(now) do
    local back = n - (bagsSeen[id] or 0)
    -- bought back: off this visit's sales, newest first
    for i = #pending, 1, -1 do
      local s = pending[i]
      if back > 0 and s.id == id then local k = math.min(back, s.n) s.n, back = s.n - k, back - k if s.n <= 0 then table.remove(pending, i) end end
    end
    for i = j and #j.vend or 0, 1, -1 do
      local s = j.vend[i]
      if back <= 0 or s.at < visitAt then break end
      if s.id == id then
        local k, unit = math.min(back, s.n), s.p / s.n
        s.n, s.p, back = s.n - k, s.p - math.floor(unit * k + 0.5), back - k
        if ns.T and ns.T.OnVendorBack then ns.T.OnVendorBack(id, k) end
        if s.n <= 0 then table.remove(j.vend, i) end
      end
    end
  end
  bagsSeen = now
  Settle()
end

function J.OnVendorGold(d)
  credit.n, credit.at = credit.n + d, U.Now()
  Settle()
end

----------------------------------------------------------------------
-- places, people, time
----------------------------------------------------------------------
local currentZone
function J.OnZone()
  local j = J.Get()
  local z = Zone()
  if not (j and z) then return end
  currentZone = z
  local e = j.zones[z] or { first = U.Now(), sec = 0, visits = 0 }
  e.visits = e.visits + 1
  j.zones[z] = e
end

-- every minute: time in the zone, time grouped, and with which patto members
function J.Minute()
  local j = J.Get()
  if not j then return end
  local z = currentZone or Zone()
  if z then
    local e = j.zones[z] or { first = U.Now(), sec = 0, visits = 1 }
    e.sec = e.sec + 60
    j.zones[z] = e
  end
  local inGroup = Safe(IsInGroup) == true
  if inGroup then
    Add(j.counters, "groupSec", 60)
    local state = ns.state
    local units = {}
    if Safe(IsInRaid) == true then for i = 1, 40 do units[#units + 1] = "raid" .. i end
    else for i = 1, 4 do units[#units + 1] = "party" .. i end end
    for _, u in ipairs(units) do
      local g = Plain(Safe(UnitGUID, u), "string")
      if g and g ~= ns.me then
        local key = (state and state.members[g]) and g or nil
        if key then Add(j.together, key, 60) end
      end
    end
  end
  if Safe(IsResting) == true then Add(j.counters, "restingSec", 60) end
end

----------------------------------------------------------------------
-- life events
----------------------------------------------------------------------
function J.OnDeath()
  if U.InBattleground() then return end
  if not U.FirstDeath("Journal") then return end
  local j = J.Get()
  if not j then return end
  local killer
  if Safe(UnitExists, "target") == true and Safe(UnitCanAttack, "player", "target") == true then
    if Safe(UnitIsPlayer, "target") == true then killer = U.FullName("target") else killer = Plain(Safe(UnitName, "target"), "string") end
  end
  local _, kind = Safe(GetInstanceInfo)
  Push(j.deaths, { at = U.Now(), z = Zone(), lv = Level(), by = killer, inst = Plain(kind, "string") }, CAP.deaths)
end

function J.OnLevel(level)
  local j = J.Get()
  if not j then return end
  local rec = ns.MyRecord and ns.MyRecord()
  Push(j.levels, { lv = Plain(level, "number") or Level(), at = U.Now(), z = Zone(),
    pt = rec and rec.stats and rec.stats.t and rec.stats.t.pt or nil }, CAP.levels)
end

function J.OnSpell(unit, _, spellID)
  if unit ~= "player" then return end
  local j = J.Get()
  local id = Plain(spellID, "number")
  if not (j and id) then return end
  local e = j.spells[id]
  if not e then
    local n = 0
    for _ in pairs(j.spells) do n = n + 1 end
    if n >= 1500 then return end
    local name = C_Spell and C_Spell.GetSpellName and Plain(Safe(C_Spell.GetSpellName, id), "string")
      or (GetSpellInfo and Plain(Safe(GetSpellInfo, id), "string"))
    e = { n = name, c = 0 }
    j.spells[id] = e
  end
  e.c = e.c + 1
end

function J.OnEquip(slot)
  local j = J.Get()
  slot = Plain(slot, "number")
  if not (j and slot and GetInventoryItemLink) then return end
  local link = Plain(Safe(GetInventoryItemLink, "player", slot), "string")
  if not link then return end
  local id, q = QualityOfLink(link)
  local last = j.equip[#j.equip]
  if last and last.slot == slot and last.id == id then return end
  Push(j.equip, { slot = slot, id = id, q = q, il = T.LinkLevel and T.LinkLevel(link), at = U.Now(), lv = Level() }, CAP.equip)
end

-- professions: a line each time a skill goes up
local lastProf = {}
function J.OnProfessions()
  local j = J.Get()
  if not (j and T.Professions) then return end
  for _, p in ipairs(T.Professions()) do
    if lastProf[p.n] and p.l > lastProf[p.n] then
      Push(j.profs, { n = p.n, l = p.l, at = U.Now() }, CAP.profs)
    end
    lastProf[p.n] = p.l
  end
end

-- reputation, once a day
function J.Reputation()
  local j = J.Get()
  if not j then return end
  if j.repAt and U.Now() - j.repAt < 86400 then return end
  local snap = {}
  if C_Reputation and C_Reputation.GetNumFactions and C_Reputation.GetFactionDataByIndex then
    for i = 1, (Safe(C_Reputation.GetNumFactions) or 0) do
      local d = Safe(C_Reputation.GetFactionDataByIndex, i)
      if type(d) == "table" and not d.isHeader and d.name then snap[d.name] = { s = d.reaction, v = d.currentStanding } end
    end
  elseif GetNumFactions and GetFactionInfo then
    for i = 1, (Safe(GetNumFactions) or 0) do
      local name, _, standing, _, _, value, _, _, header = Safe(GetFactionInfo, i)
      if name and not header then snap[name] = { s = standing, v = value } end
    end
  end
  if next(snap) then
    j.repAt = U.Now()
    Push(j.rep, { at = U.Now(), f = snap }, CAP.rep)
  end
end

----------------------------------------------------------------------
-- from the tracker: quests, dungeons, battlegrounds, duels
----------------------------------------------------------------------
ns.On("J_Quest", function(entry)
  local j = J.Get()
  if not j then return end
  lastQuestAt = U.Now()
  Add(j.counters, "quests")
  if entry and entry.xp then Add(j.xp, "quest", entry.xp) end
  if entry and entry.money then Add(j.money, "questRewards", entry.money) end
end)

ns.On("J_Dungeon", function(run, counted)
  local j = J.Get()
  if not (j and run) then return end
  local mates = {}
  local state = ns.state
  for i = 1, 4 do
    local g = Plain(Safe(UnitGUID, "party" .. i), "string")
    if g and state and state.members[g] then mates[#mates + 1] = state.members[g].name end
  end
  Push(j.dungeons, { n = run.name, at = run.at, sec = U.Now() - (run.at or U.Now()), bosses = run.bosses, lv = Level(),
    counted = counted or nil, with = #mates > 0 and mates or nil }, CAP.dungeons)
end)

ns.On("J_BG", function(won, sec)
  local j = J.Get()
  if not j then return end
  local name = Safe(GetInstanceInfo)
  Push(j.bgs, { n = Plain(name, "string"), won = won and true or false, sec = sec, at = U.Now(), lv = Level() }, CAP.bgs)
end)

ns.On("J_Duel", function(opp, won)
  local j = J.Get()
  if not j then return end
  Push(j.duels, { o = opp, won = won and true or false, at = U.Now(), z = Zone(), lv = Level() }, CAP.duels)
end)

ns.On("J_Boss", function()
  local j = J.Get()
  if j then Add(j.counters, "bossKills") end
end)

----------------------------------------------------------------------
-- events
----------------------------------------------------------------------
local frame = CreateFrame("Frame")
local handlers = {
  PARTY_KILL = function(attacker, target) J.OnPartyKill(attacker, target) end,
  PLAYER_TARGET_CHANGED = function() J.CheckDeath("target") end,
  UPDATE_MOUSEOVER_UNIT = function() Remember("mouseover") end,
  NAME_PLATE_UNIT_ADDED = function(unit) Remember(unit) end,
  UNIT_HEALTH = function(unit) if unit == "target" then J.CheckDeath("target") end end,
  LOOT_OPENED = function() open.loot = true J.CheckDeath("target") J.OnLootOpened() end,
  CHAT_MSG_LOOT = function(msg) J.OnLootMessage(msg) end,
  PLAYER_XP_UPDATE = function() J.OnXp() end,
  QUEST_TURNED_IN = function() J.OnQuestXp() end,
  PLAYER_LEVEL_UP = function(level) J.OnLevel(level) J.OnXp() end,
  PLAYER_MONEY = function() J.OnMoney() end,
  MERCHANT_SHOW = function() J.OnMerchantShow() end,
  BAG_UPDATE_DELAYED = function() J.OnBags() if ns.T and ns.T.OnBags then ns.T.OnBags() end end,
  ZONE_CHANGED_NEW_AREA = function() J.OnZone() end,
  PLAYER_DEAD = function() J.OnDeath() end,
  UNIT_SPELLCAST_SUCCEEDED = function(...) J.OnSpell(...) end,
  PLAYER_EQUIPMENT_CHANGED = function(slot) J.OnEquip(slot) end,
  SKILL_LINES_CHANGED = function() J.OnProfessions() end,
  UPDATE_FACTION = function() J.Reputation() end,
  PLAYER_LOGOUT = function()
    local j = J.Get()
    local s = j and j.sessions[#j.sessions]
    if s and not s.out then s.out = U.Now() end
  end,
}
for ev, place in pairs(PLACES) do
  local prev = handlers[ev]
  handlers[ev] = function(...)
    open[place], closing[place], openedAt[place] = true, nil, GetTime and GetTime() or 0
    if prev then prev(...) end
  end
end
for ev, place in pairs(CLOSES) do
  local prev = handlers[ev]
  -- the money can arrive just after the window closes; opened again meanwhile, it stays open
  handlers[ev] = function(...)
    local token = {}
    closing[place] = token
    if C_Timer then C_Timer.After(2, function() if closing[place] == token then open[place], closing[place] = nil, nil end end)
    else open[place] = nil end
    if prev then prev(...) end
  end
end

frame:SetScript("OnEvent", function(_, event, ...)
  local fn = handlers[event]
  if fn then
    local ok, err = pcall(fn, ...)
    if not ok then U.Log("Errore", "diario", event, err) end
  end
end)

local UNIT_ONLY = { UNIT_HEALTH = "target", UNIT_SPELLCAST_SUCCEEDED = "player" }
for ev in pairs(handlers) do
  if UNIT_ONLY[ev] and frame.RegisterUnitEvent then pcall(frame.RegisterUnitEvent, frame, ev, UNIT_ONLY[ev])
  else pcall(frame.RegisterEvent, frame, ev) end
end

----------------------------------------------------------------------
-- a few of the journal's numbers into the record, for the patto to compare (the journal stays on his PC):
--   l: the level he had when the journal began (a number counted from then saw the rest of the road)
--   s: what he cast of the spells of each class and race (and a few professions'), by name
--   t: the five friends he played the most with (hours)
--   o: his hours by the clock (his PC's): the share at night (0-6) and on weekdays from 9 to 18, the hour that splits
--      his playing time in two (from 6 in the morning), the hours of the sample; only with 50 hours or more
-- Cost: one pass over the journal at the login and at each ding; sent only when something changed.
----------------------------------------------------------------------
J.SHARE_SPELLS = { "Charge", "Intercept", "Taunt", "Mocking Blow", "Challenging Shout", "Shield Block", "Conjure Water",
  "^Polymorph", "^Portal: ", "^Teleport: ", "Arcane Intellect", "Arcane Brilliance", "Ritual of Summoning", "Life Tap",
  "Eye of Kilrogg", "Power Word: Shield", "Mind Control", "Resurrection", "Redemption", "Ancestral Spirit", "Rebirth",
  "Divine Shield", "Divine Protection", "^Blessing of ", "^Greater Blessing of ", "Pick Pocket", "Vanish", "Revive Pet",
  "Feed Pet", "Feign Death", "Bear Form", "Dire Bear Form", "Cat Form", "Travel Form", "Aquatic Form", "Moonkin Form",
  "Ghost Wolf", "Totem$", "Water Walking", "Intimidating Shout", "Psychic Scream", "Fear", "Howl of Terror", "War Stomp",
  "Cannibalize", "Will of the Forsaken", "Berserking", "Blood Fury", "^Smelt ", "Sharpening Stone$", "Grinding Stone$",
  "Weightstone$", "Disenchant", "Duel" }
local function Shared(name)
  for _, p in ipairs(J.SHARE_SPELLS) do
    if p:find("[%^%$]") then if name:find(p) then return true end elseif name == p then return true end
  end
  return false
end
local function LevelAt(j, t)
  local best, after = nil, nil
  for _, x in ipairs(j.levels or {}) do
    local at, lv = Plain(x.at, "number") or 0, Plain(x.lv, "number") or 0
    if at > 0 and at <= t then if not best or lv > best then best = lv end
    elseif at > t and (not after or lv < after) then after = lv end
  end
  return best or (after and after - 1) or Level() or 1
end
local function Clock(j)
  if type(date) ~= "function" then return nil end
  local hours, tot, night, office = {}, 0, 0, 0
  for _, x in ipairs(j.sessions or {}) do
    local a, b = Plain(x.at, "number") or 0, Plain(x.out, "number") or 0
    if a > 0 and b > a and b - a < 86400 then
      local t = a
      while t < b do
        local ok, p = pcall(date, "*t", math.floor(t))
        if not (ok and type(p) == "table" and p.hour) then return nil end
        local step = math.min(math.max(60, 3600 - (p.min or 0) * 60 - (p.sec or 0)), b - t)
        hours[p.hour] = (hours[p.hour] or 0) + step
        tot = tot + step
        if p.hour < 6 then night = night + step end
        local wd = (p.wday or 1) - 1
        if wd >= 1 and wd <= 5 and p.hour >= 9 and p.hour < 18 then office = office + step end
        t = t + step
      end
    end
  end
  if tot < 50 * 3600 then return nil end
  local acc, mid = 0, nil
  for i = 0, 23 do
    acc = acc + (hours[(6 + i) % 24] or 0)
    if not mid and acc >= tot / 2 then mid = 6 + i end
  end
  return { n = math.floor(100 * night / tot + 0.5), u = math.floor(100 * office / tot + 0.5), m = mid, h = math.floor(tot / 3600) }
end
function J.ShareData(j)
  j = j or J.Get()
  if not (j and j.since) then return nil end
  local d = { l = LevelAt(j, Plain(j.since, "number") or 0), s = {} }
  for _, x in pairs(j.spells or {}) do
    local nm = type(x) == "table" and Plain(x.n, "string")
    local c = type(x) == "table" and Plain(x.c, "number")
    if nm and c and c > 0 and Shared(nm) then d.s[nm] = (d.s[nm] or 0) + c end
  end
  local t = {}
  for g, sec in pairs(j.together or {}) do
    sec = Plain(sec, "number") or 0
    if type(g) == "string" and sec >= 3600 then t[#t + 1] = { g = g, h = math.floor(sec / 3600) } end
  end
  d.o = Clock(j)
  -- (a journal begun again, the game reinstalled: what the friends had kept of the one of before goes with it)
  local was = type(j.was) == "table" and j.was
  if was then
    d.l = math.min(d.l, was.l or d.l)
    for k, v in pairs(was.s or {}) do d.s[k] = (d.s[k] or 0) + v end
    for _, x in ipairs(was.t or {}) do
      local y
      for _, z in ipairs(t) do if z.g == x.g then y = z end end
      if y then y.h = y.h + x.h else t[#t + 1] = { g = x.g, h = x.h } end
    end
    d.o = d.o or was.o
  end
  table.sort(t, function(a, b) if a.h ~= b.h then return a.h > b.h end return a.g < b.g end)
  for i = #t, 6, -1 do t[i] = nil end
  d.t = t
  return d
end
local function Same(a, b)
  if type(a) ~= type(b) then return false end
  if type(a) ~= "table" then return a == b end
  for k, v in pairs(a) do if not Same(v, b[k]) then return false end end
  for k in pairs(b) do if a[k] == nil then return false end end
  return true
end
function J.Share()
  if ns.alt or not (ns.state and ns.MyRecord) then return end
  local rec = ns.MyRecord()
  if not rec or rec.fresh then return end
  local d = J.ShareData()
  if d and rec.jd and (rec.jd.l or 60) < d.l then
    local j = J.Get()
    if j and not j.was then j.was = U.Copy(rec.jd) d = J.ShareData(j) end
  end
  if not d or Same(d, rec.jd) then return end
  rec.jd = d
  rec.up = U.Now()
  ns.Fire("SelfChanged", ns.state, "fun")
end
ns.On("MyDing", function() if C_Timer then C_Timer.After(8, function() pcall(J.Share) end) else pcall(J.Share) end end)

-- (my record is mine again a minute after the login, when the friends have been heard: not before)
ns.On("SelfChanged", function(_, why) if why == "fresh" then pcall(J.Share) end end)
ns.On("Login", function()
  if C_Timer then C_Timer.After(30, function() pcall(J.Share) end) C_Timer.After(150, function() pcall(J.Share) end) end
  local j = J.Get()
  if not j then return end
  Push(j.sessions, { at = U.Now(), lv = Level() }, CAP.sessions)
  Add(j.counters, "logins")
  lastMoney = Plain(Safe(GetMoney), "number")
  J.OnXp()
  J.OnZone()
  for _, p in ipairs(T.Professions and T.Professions() or {}) do lastProf[p.n] = p.l end
  if C_Timer then
    C_Timer.NewTicker(60, function() pcall(J.Minute) end)
    C_Timer.After(20, function() pcall(J.Reputation) end)
  end
end)
