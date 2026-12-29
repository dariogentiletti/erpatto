-- Er Patto: what my own character does (level, XP, quests, duels, dungeons, BGs) and the warnings before going over the cap.
-- Everything here only reads plain values; anything secret is skipped.
local ADDON, ns = ...
local U, M, P = ns.U, ns.M, ns.P
local T = {}
ns.T = T

local state, me, myName, myShort, myGuid
local Milestone -- defined with the adventure trackers below
local altMode = false
local warned = {}
local bg = nil

-- in alt mode the record belongs to the main character: nothing the alt does is counted
local function Ready()
  return state and not altMode and state.members[me] ~= nil
end

function T.IsAlt() return altMode end
function T.Ready() return Ready() end

local function Week()
  if not P.HasSettings(state) then return 0 end
  return M.WeekIndex(state.settings, U.Now())
end

local function Bump(key, n)
  local rec = state.members[me]
  rec.stats = rec.stats or { t = {}, w = {} }
  rec.stats.t = rec.stats.t or {}
  rec.stats.w = rec.stats.w or {}
  rec.stats.t[key] = (rec.stats.t[key] or 0) + (n or 1)
  local wk = Week()
  rec.stats.w[wk] = rec.stats.w[wk] or {}
  rec.stats.w[wk][key] = (rec.stats.w[wk][key] or 0) + (n or 1)
  for k in pairs(rec.stats.w) do if k < wk - 1 then rec.stats.w[k] = nil end end
  rec.up = U.Now()
  ns.Fire("SelfChanged", state, key)
end
T.Bump = Bump

-- my team's cap right now, or nil
function T.MyCap()
  if not Ready() or not P.HasSettings(state) then return nil end
  local rec = state.members[me]
  if not rec.team then return nil end
  local st = M.Status(state.settings, rec.team, U.Now())
  return st and st.cap, st
end

-- quiet: no box of its own (the quest warning has one, over the quest window)
local function Alert(text, key, quiet)
  if key then
    if warned[key] then return end
    warned[key] = true
  end
  U.Say("|cffff4040" .. text .. "|r")
  if not quiet and ns.News and ns.News.Annuncio then
    ns.News.Annuncio({ head = "Occhio ar cap!", title = text, color = { 1, 0.3, 0.3 }, icon = "Interface\\Icons\\INV_Misc_PocketWatch_01", secs = 8, force = true })
  end
  if PlaySound and SOUNDKIT and SOUNDKIT.RAID_WARNING then pcall(PlaySound, SOUNDKIT.RAID_WARNING) end
  ns.Fire("Alert", text)
end
T.Alert = Alert

----------------------------------------------------------------------
-- level, XP, zone
----------------------------------------------------------------------
-- the other characters of this account in this patto: the ones the player linked as alts, and the ones that joined
-- it as members of their own (so nobody bets on himself). One never linked stays out: the friends don't see it
local function AltsOf()
  local alts = {}
  local code = state and state.code
  for g, c in pairs(ns.db and ns.db.chars or {}) do
    if g ~= me and c.name and code and (c.alt == code or c.code == code) and #alts < 6 then
      alts[#alts + 1] = { name = c.name, lv = c.lv or 1, cls = c.cls }
    end
  end
  table.sort(alts, function(a, b) return a.lv > b.lv or (a.lv == b.lv and a.name < b.name) end)
  return alts
end

local function SameAlts(a, b)
  a, b = a or {}, b or {}
  if #a ~= #b then return false end
  for i = 1, #a do
    if a[i].name ~= b[i].name or a[i].lv ~= b[i].lv or a[i].cls ~= b[i].cls then return false end
  end
  return true
end

-- remember this character in the account-wide list (used for alts)
local function NoteChar(lv, cls)
  if not (ns.db and myGuid) then return end
  ns.db.chars = ns.db.chars or {}
  local c = ns.db.chars[myGuid] or {}
  c.name = myName or c.name
  if lv then c.lv = lv end
  if cls then c.cls = cls end
  ns.db.chars[myGuid] = c
end

function T.RefreshSelf(reason, levelOverride)
  if not state then return end
  local lv = levelOverride or U.Plain(UnitLevel("player"), "number")
  local cls
  if UnitClass then cls = select(2, UnitClass("player")) end
  cls = U.Plain(cls, "string")
  NoteChar(lv, cls)
  if altMode then
    -- an alt only refreshes the main's list of alts
    local rec = state.members[me]
    local alts = AltsOf()
    if rec and not SameAlts(alts, rec.alts) then P.UpdateSelf(state, me, { alts = alts }, "alts") end
    return
  end
  if not Ready() then return end
  -- the name too: on Forever the first versions kept only the first name ("Er" instead of "Er Nia")
  local fields = { ver = ns.VERSION, name = myName }
  if lv then fields.lv = lv end
  local xp, xpm = U.Plain(UnitXP("player"), "number"), U.Plain(UnitXPMax("player"), "number")
  if xp and xpm then fields.xp, fields.xpm = xp, xpm end
  if GetXPExhaustion then
    local rest = GetXPExhaustion()
    if not U.IsSecret(rest) then fields.rest = rest or 0 end
  end
  local zone = GetRealZoneText and GetRealZoneText()
  if type(zone) == "string" and not U.IsSecret(zone) and zone ~= "" then fields.zone = zone end
  if cls then fields.cls = cls end
  local il = T.ItemLevel()
  if il then fields.il = il end
  local raceFile, raceId
  if UnitRace then raceFile, raceId = select(2, UnitRace("player")) end
  fields.race = U.Plain(raceFile, "string")
  fields.rid = U.Plain(raceId, "number")
  fields.sex = UnitSex and U.Plain(UnitSex("player"), "number") or nil
  fields.eq = T.Equipment()
  -- alts of this account, so friends see them under my main
  local alts = AltsOf()
  if not SameAlts(alts, state.members[me].alts) then fields.alts = alts end
  local before = state.members[me].lv
  -- a ding: how long it took, in time played (from the ding before; unknown the first time)
  if fields.lv and before and fields.lv > before then
    local rec = state.members[me]
    local pt = rec.stats and rec.stats.t and rec.stats.t.pt
    -- when it happened, always (the others show the clip only for a ding just now)
    fields.dl = { lv = fields.lv, s = pt and rec.lp and math.max(0, pt - rec.lp) or nil, at = U.Now() }
    if pt then fields.lp = pt end
  end
  P.UpdateSelf(state, me, fields, reason)
  if fields.lv and before and fields.lv > before and fields.lv - before <= 5 and reason ~= "login" then
    for l = before + 1, fields.lv do Milestone(l) end
    Bump("ding", fields.lv - before)
  end
  if fields.lv and ((before and fields.lv > before) or reason == "login") then T.CheckCap(fields.lv) end
  T.CheckXp()
end

-- item level of one item link (live items are always cached)
function T.LinkLevel(link)
  if type(link) ~= "string" then return nil end
  local api = (C_Item and C_Item.GetDetailedItemLevelInfo) or GetDetailedItemLevelInfo
  if api then
    local ok, lvl = pcall(api, link)
    if ok and U.Plain(lvl, "number") and lvl > 0 then return lvl end
  end
  if GetItemInfo then
    local ok, _, _, _, lvl = pcall(GetItemInfo, link)
    if ok and U.Plain(lvl, "number") and lvl > 0 then return lvl end
  end
  return nil
end

-- what I'm wearing, compact: "2/slot.item.quality.itemlevel[.enchant[.suffix]]/..."
local EQUIP_SLOTS = { 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19 }
function T.Equipment()
  if not GetInventoryItemLink then return nil end
  local out = { "2" }
  for _, slot in ipairs(EQUIP_SLOTS) do
    local ok, link = pcall(GetInventoryItemLink, "player", slot)
    link = ok and U.Plain(link, "string") or nil
    local fields = link and link:match("item:([%-%d:]+)")
    if fields then
      local f = {}
      for x in (fields .. ":"):gmatch("([%-%d]*):") do f[#f + 1] = tonumber(x) or 0 end
      local q = GetInventoryItemQuality and U.Plain(GetInventoryItemQuality("player", slot), "number") or 1
      local item = { slot, f[1] or 0, q or 1, math.floor(T.LinkLevel(link) or 0) }
      local ench, suffix = f[2] or 0, f[7] or 0
      if ench ~= 0 or suffix ~= 0 then item[5] = ench end
      if suffix ~= 0 then item[6] = suffix end
      if item[2] > 0 then out[#out + 1] = table.concat(item, ".") end
    end
  end
  local s = table.concat(out, "/")
  return #s <= 600 and s or s:sub(1, 600):match("^(.*)/") or ""
end

-- the reverse, for showing someone else's gear: { [slot] = { id, q, il, ench, suffix } }
function T.ParseEquipment(s)
  local gear = {}
  if type(s) ~= "string" then return gear end
  local v2 = s:sub(1, 2) == "2/"
  for item in s:gmatch("[^/]+") do
    local f = {}
    for x in item:gmatch("[^%.]+") do f[#f + 1] = tonumber(x) end
    if f[1] and f[2] then
      if v2 then
        gear[f[1]] = { id = f[2], q = f[3] or 1, il = f[4] or 0, ench = f[5] or 0, suffix = f[6] or 0 }
      else
        gear[f[1]] = { id = f[2], q = f[3] or 1, il = 0, ench = f[4] or 0, suffix = f[5] or 0 }
      end
    end
  end
  return gear
end

-- average item level of what I'm wearing, one decimal; nil if the client can't tell
function T.ItemLevel()
  if not GetAverageItemLevel then return nil end
  local ok, avg, equipped = pcall(GetAverageItemLevel)
  if not ok then return nil end
  local v = U.Plain(equipped, "number") or U.Plain(avg, "number")
  if not v or v <= 0 then return nil end
  return math.floor(v * 10 + 0.5) / 10
end

----------------------------------------------------------------------
-- gold: what comes in from the world (loot, quests, what you sell to vendors) and, unless the capo turned it off,
-- auction sales. Money from other players (mail that isn't an auction sale, trades) is kept apart: a gift isn't
-- money made. At a merchant every sale counts; buying something back takes its price off again (sold and bought
-- back makes nothing), while buying new things and repairs are spending, like a trainer or a flight, and take
-- nothing off. Each window (mail, trade, merchant) counts as open until 2 s after it closes, for the money that
-- lands late; one whose closing never arrived is taken as closed once the game says it isn't open.
-- Net: of a thing bought at the auction and sold again (at the auction or to a vendor) only the gain counts: what
-- it sold for, less the auction's cut, less what it cost. The deposit an auction gives back was mine already. A
-- loss is owed: it comes off the next gold made.
----------------------------------------------------------------------
local lastMoney
local win = {}        -- mail, trade, merchant: { at = opened, closed = closed at }
local sales = {}      -- auction sales taken from the mailbox, their money still to land: { m, at, name, k, net }
local buys = {}       -- things won at the auction taken from the mailbox, still to land in the bags
local seen = {}       -- how many of each of those the bags held when last looked
local sold = {}       -- this session's sales to a vendor, newest last (the buyback tab keeps 12)
local vendCost = {}   -- this session's vendor sales of things bought at the auction: { id, name, n, c }
local debt = 0        -- owed, when there's no account store to keep it in

local function AuctionCounts()
  return not (state and state.settings and state.settings.noAh)
end
T.AuctionCounts = AuctionCounts

-- is the game still showing it? true, false, or nil when it can't tell
local KIND = { mail = "MailInfo", trade = "TradePartner", merchant = "Merchant" }
local FRAME = { mail = "MailFrame", trade = "TradeFrame", merchant = "MerchantFrame" }
local function StillOpen(source)
  local pim, kinds = C_PlayerInteractionManager, Enum and Enum.PlayerInteractionType
  if pim and pim.IsInteractingWithNpcOfType and kinds and kinds[KIND[source]] then
    local ok, v = pcall(pim.IsInteractingWithNpcOfType, kinds[KIND[source]])
    if ok and v == true then return true end
  end
  local f = _G[FRAME[source]]
  if type(f) == "table" and type(f.IsShown) == "function" then
    local ok, v = pcall(f.IsShown, f)
    if ok then return v and true or false end
  end
  return nil
end
T.StillOpen = StillOpen

local function IsOpen(source)
  local w = win[source]
  if not w then return false end
  local now = GetTime()
  if w.closed then
    if now - w.closed <= 2 then return true end
    win[source] = nil
    return false
  end
  if now - w.at > 5 and StillOpen(source) == false then win[source] = nil return false end
  return true
end
T.IsOpen = IsOpen

function T.SetWindow(source, open)
  if open then
    win[source] = { at = GetTime() }
    if source == "mail" then sales = {} end
  elseif win[source] and not win[source].closed then
    win[source].closed = GetTime()
  end
end
-- (the old name, for the events in Main.lua)
function T.SetMoneyBlock(source, on) T.SetWindow(source, on) end
function T.OnMerchant(open) T.SetWindow("merchant", open) end
T.InMerchant = function() return IsOpen("merchant") end

-- where the gold came from, kept on this account for the tooltip: w the world (loot, quests), v vendors,
-- a auctions, x what doesn't count (gifts, trades, auctions when the capo switched them off)
local function Sources()
  if not (ns.db and me) then return nil end
  ns.db.gsrc = ns.db.gsrc or {}
  local s = ns.db.gsrc[me]
  if not s then s = { since = U.Now() } ns.db.gsrc[me] = s end
  return s
end
function T.Sources() return ns.db and ns.db.gsrc and ns.db.gsrc[me] end
local function Note(key, n)
  local s = Sources()
  if s then s[key] = math.max(0, (s[key] or 0) + n) end
end

-- owed: gold lost (sold back, sold for less than it cost) comes off the next gold made; kept across sessions.
-- "oweA" the same for the auction's own count
local function Owed(key) local s = Sources() if s then return s[key or "owe"] or 0 end return key and 0 or debt end
local function Owe(n, key)
  local s = Sources()
  if s then s[key or "owe"] = (s[key or "owe"] or 0) + n elseif not key then debt = debt + n end
end
T.Owed = function() return math.max(0, Owed()) end

local function Made(n, key)
  Note(key, n)
  local o = Owed()
  if o > 0 then local k = math.min(o, n) Owe(-k) n = n - k end
  if n > 0 then Bump("g", n) end
end

-- what an auction brought in: its gain (< 0 a loss), and the money that landed
local function MadeAH(net, gross)
  ns.Fire("AuctionSold", gross, net)
  local oa = Owed("oweA")
  if net > 0 then
    local k = math.max(0, math.min(oa, net))
    Owe(-k, "oweA")
    if net - k > 0 then Bump("ga", net - k) end
  elseif net < 0 then Owe(-net, "oweA") end
  if not AuctionCounts() then Note("x", gross) return end
  if net >= 0 then Made(net, "a") else Note("a", net) Owe(-net) end
end

-- what I paid at the auction for things still to sell, per character, by name (the mail of a sale only names it)
local function Bought()
  if not (ns.db and myGuid) then return nil end
  ns.db.ahcost = ns.db.ahcost or {}
  ns.db.ahcost[myGuid] = ns.db.ahcost[myGuid] or {}
  return ns.db.ahcost[myGuid]
end
T.Bought = function() return ns.db and ns.db.ahcost and myGuid and ns.db.ahcost[myGuid] end
local function AddCost(name, id, n, c)
  local b = Bought()
  if not (b and type(name) == "string" and type(n) == "number" and n > 0 and type(c) == "number" and c >= 0) then return end
  local e = b[name] or { n = 0, c = 0 }
  e.n, e.c, e.id, e.at = e.n + n, e.c + c, id or e.id, U.Now()
  b[name] = e
  -- kept small: what was bought over 90 days ago goes, and past 400 things the oldest
  local count, oldest, oldAt = 0, nil, nil
  for k, v in pairs(b) do
    if U.Now() - (v.at or 0) > 90 * 86400 then b[k] = nil
    else
      count = count + 1
      if not oldAt or (v.at or 0) < oldAt then oldest, oldAt = k, v.at or 0 end
    end
  end
  if count > 400 and oldest then b[oldest] = nil end
end
-- what `n` of it cost (0 when it wasn't bought at the auction); they leave the store. By name, or by item id
local function TakeCost(name, n, id)
  local b = Bought()
  if not b then return 0, 0 end
  if not (name and b[name]) and id then
    for k, v in pairs(b) do if v.id == id then name = k break end end
  end
  local e = name and b[name]
  if not e or e.n <= 0 then return 0, 0 end
  n = math.min(n or 1, e.n)
  local c = math.floor(e.c * n / e.n + 0.5)
  e.n, e.c = e.n - n, e.c - c
  if e.n <= 0 then b[name] = nil end
  return c, n, name
end

local function ItemName(id)
  local f = (C_Item and C_Item.GetItemInfo) or GetItemInfo
  if type(f) ~= "function" or not id then return nil end
  local ok, name = pcall(f, id)
  return ok and U.Plain(name, "string") or nil
end
-- "Linen Cloth (20)": the name, and how many
local function NameCount(s)
  if type(s) ~= "string" then return nil end
  local n, k = string.match(s, "^(.-) %((%d+)%)$")
  if n then return n, tonumber(k) end
  return s, nil
end
local function BagCount(id)
  local bags = ns.J and ns.J.Bags and ns.J.Bags()
  return bags and bags[id] or 0
end

local soldPat
-- is mail number `index` the money from an auction I sold?
local function IsAuctionSale(index)
  if GetInboxInvoiceInfo then
    local ok, kind = pcall(GetInboxInvoiceInfo, index)
    if ok and kind == "seller" then return true end
    if ok and type(kind) == "string" then return false end
  end
  if GetInboxHeaderInfo and AUCTION_SOLD_MAIL_SUBJECT then
    local ok, _, _, _, subject = pcall(GetInboxHeaderInfo, index)
    soldPat = soldPat or T.PatternFrom(AUCTION_SOLD_MAIL_SUBJECT)
    if ok and type(subject) == "string" and soldPat and string.match(subject, soldPat.pattern) then return true end
  end
  return false
end

local function MailMoney(index)
  if not GetInboxHeaderInfo then return 0 end
  local ok, _, _, _, _, money = pcall(GetInboxHeaderInfo, index)
  return ok and U.Plain(money, "number") or 0
end

-- what the auction's paper says: kind ("seller", "buyer"), the thing, the price, deposit, cut, how many
local function Invoice(index)
  if not GetInboxInvoiceInfo then return nil end
  local ok, kind, name, _, bid, _, dep, cut, _, _, _, count = pcall(GetInboxInvoiceInfo, index)
  if not ok then return nil end
  return U.Plain(kind, "string"), U.Plain(name, "string"), U.Plain(bid, "number"), U.Plain(dep, "number"),
    U.Plain(cut, "number"), U.Plain(count, "number")
end
local function SoldName(index)
  if not (GetInboxHeaderInfo and AUCTION_SOLD_MAIL_SUBJECT) then return nil end
  local ok, _, _, _, subject = pcall(GetInboxHeaderInfo, index)
  soldPat = soldPat or T.PatternFrom(AUCTION_SOLD_MAIL_SUBJECT)
  return ok and type(subject) == "string" and soldPat and string.match(subject, soldPat.pattern) or nil
end

-- called right after the game takes the money or the things of a mail (by hand or with "open all")
function T.OnTakeMail(index)
  if type(index) ~= "number" then return end
  local m = MailMoney(index)
  local kind, name, bid, _, cut, count = Invoice(index)
  if m > 0 and IsAuctionSale(index) then
    local nm, k = NameCount(name or SoldName(index))
    sales[#sales + 1] = { m = m, at = GetTime(), name = nm, k = count or k, net = bid and bid - (cut or 0) or nil }
  elseif kind == "buyer" and bid and bid > 0 then
    -- won at the auction: what it cost counts once it lands in the bags (a second click on the mail lands nothing)
    local ok, iname, id, _, n = false, nil, nil, nil, nil
    if GetInboxItem then ok, iname, id, _, n = pcall(GetInboxItem, index, 1) end
    local nm, k = NameCount(name)
    nm = ok and U.Plain(iname, "string") or nm
    id, n = ok and U.Plain(id, "number") or nil, ok and U.Plain(n, "number") or count or k or 1
    if not id then AddCost(nm, nil, n, bid) return end
    local waiting = false
    for _, b in ipairs(buys) do if b.id == id then waiting = true end end
    if not waiting then seen[id] = BagCount(id) end
    buys[#buys + 1] = { name = nm, id = id, n = n, c = bid, at = GetTime() }
  end
end

-- the bags changed: what came from the auction's mail is mine now, at what it cost
function T.OnBags()
  if #buys == 0 then return end
  local now = GetTime()
  for i = #buys, 1, -1 do if now - buys[i].at > 30 then table.remove(buys, i) end end
  local came = {}
  for _, b in ipairs(buys) do
    if not came[b.id] then
      local have = BagCount(b.id)
      came[b.id] = have - (seen[b.id] or have)
      seen[b.id] = have
    end
  end
  local i = 1
  while buys[i] do
    local b = buys[i]
    if (came[b.id] or 0) >= b.n then
      came[b.id] = came[b.id] - b.n
      AddCost(b.name, b.id, b.n, b.c)
      table.remove(buys, i)
    else
      i = i + 1
    end
  end
  for id in pairs(seen) do
    local still = false
    for _, b in ipairs(buys) do if b.id == id then still = true end end
    if not still then seen[id] = nil end
  end
end

-- sold to a vendor (the diary saw what left the bags): if it came from the auction, what it cost comes off
function T.OnVendorSold(id, n)
  local c, k, name = TakeCost(ItemName(id), n, id)
  if c <= 0 then return end
  Owe(c) Note("v", -c)
  vendCost[#vendCost + 1] = { id = id, name = name, n = k, c = c }
  while #vendCost > 12 do table.remove(vendCost, 1) end
end
-- bought back from the vendor: it's mine again, at what it cost
function T.OnVendorBack(id, n)
  for i = #vendCost, 1, -1 do
    local v = vendCost[i]
    if n <= 0 then break end
    if v.id == id then
      local k = math.min(n, v.n)
      local c = math.floor(v.c * k / v.n + 0.5)
      AddCost(v.name, id, k, c) Owe(-c) Note("v", c)
      v.n, v.c, n = v.n - k, v.c - c, n - k
      if v.n <= 0 then table.remove(vendCost, i) end
    end
  end
end

-- the auction sales whose money is `d`: the one with just that money, or the oldest few together
local function SalesFor(d)
  local now = GetTime()
  for i = #sales, 1, -1 do if now - sales[i].at > 30 then table.remove(sales, i) end end
  for i, s in ipairs(sales) do if s.m == d then table.remove(sales, i) return { s } end end
  local got, sum = {}, 0
  while sales[1] and sum + sales[1].m <= d do
    local s = table.remove(sales, 1)
    sum = sum + s.m
    got[#got + 1] = s
  end
  return got
end

if type(hooksecurefunc) == "function" then
  for _, fn in ipairs({ "TakeInboxMoney", "AutoLootMailItem", "TakeInboxItem" }) do
    if type(_G[fn]) == "function" then
      hooksecurefunc(fn, function(index, attach) T.OnTakeMail(index) if T.OnGotMail then T.OnGotMail(index, attach, fn) end end)
    end
  end
  if type(SendMail) == "function" then hooksecurefunc("SendMail", function(to) if T.OnSendMail then T.OnSendMail(to) end end) end
end

function T.OnMoney()
  local m = U.Plain(GetMoney and GetMoney(), "number")
  if not m then return end
  local before = lastMoney
  lastMoney = m
  if not (before and m ~= before and Ready()) then return end
  local d = m - before
  if d < 0 then
    -- bought back at the merchant: the sale it undoes comes off
    if not IsOpen("merchant") then return end
    for i = #sold, 1, -1 do
      if sold[i] == -d then
        table.remove(sold, i)
        Owe(-d)
        Note("v", d)
        return
      end
    end
    return
  end
  if IsOpen("trade") then Note("x", d) return end
  if IsOpen("mail") then
    -- only the part that came from auction sales, at its gain
    local credit, net = 0, 0
    for _, s in ipairs(SalesFor(d)) do
      credit = credit + s.m
      net = net + (s.net or s.m) - (TakeCost(s.name, s.k or 1))
    end
    if credit > 0 then MadeAH(net, credit) end
    if d > credit then Note("x", d - credit) end
    return
  end
  if IsOpen("merchant") then
    table.insert(sold, d)
    while #sold > 12 do table.remove(sold, 1) end
    Made(d, "v")
    return
  end
  Made(d, "w")
end

----------------------------------------------------------------------
-- generosity ("gv"): what I give to the others of the patto (my own alts are me), gold and things (a thing at what
-- a vendor pays for it), by trade or by mail; what one of them gives me comes off. Kept per friend, so giving and
-- giving back (the same gold going round) makes nothing: gv is the sum, over the friends, of how much I'm ahead
-- with each. A mail with COD is a sale, not a gift. Only played on the main, as the other counters.
-- Cost: a few calls when a trade is accepted, a mail is sent or taken; nothing otherwise.
----------------------------------------------------------------------
local function GiftBook()
  if not (ns.db and me) then return nil end
  ns.db.gifts = type(ns.db.gifts) == "table" and ns.db.gifts or {}
  ns.db.gifts[me] = type(ns.db.gifts[me]) == "table" and ns.db.gifts[me] or {}
  return ns.db.gifts[me]
end

-- the patto record of a character (by its name, or as somebody's alt), when it isn't me or one of mine
local function FriendOf(name)
  name = U.Plain(name, "string")
  if not (name and name ~= "" and state and state.members) then return nil end
  local short = U.Short(name)
  local found
  for g, r in pairs(state.members) do
    if U.Short(r.name or "") == short then found = g break end
    for _, a in ipairs(type(r.alts) == "table" and r.alts or {}) do
      if type(a) == "table" and U.Short(a.name or "") == short then found = g end
    end
  end
  if not found or found == me or (ns.Tombola and ns.Tombola.Mine and ns.Tombola.Mine(found)) then return nil end
  return found
end
T.FriendOf = FriendOf

-- what a vendor pays for `count` of a thing (a link, an item id or a name)
local function SellValue(item, count)
  local f = (C_Item and C_Item.GetItemInfo) or GetItemInfo
  if not item or type(f) ~= "function" then return 0 end
  local ok, _, _, _, _, _, _, _, _, _, _, price = pcall(f, item)
  price = ok and U.Plain(price, "number") or 0
  return math.max(0, price) * math.max(1, U.Plain(count, "number") or 1)
end
T.SellValue = SellValue

-- given to a friend and got from him (copper): my generosity moves by how much further ahead of him I am now, my
-- debts ("db") by how much further behind (what he gave me and I never gave back)
local function Move(rec, key, d)
  local wk = Week()
  rec.stats.w[wk] = rec.stats.w[wk] or {}
  rec.stats.t[key] = math.max(0, (rec.stats.t[key] or 0) + d)
  rec.stats.w[wk][key] = math.max(0, (rec.stats.w[wk][key] or 0) + d)
end
local function Gift(guid, given, got)
  local book = GiftBook()
  if not (book and guid and Ready()) then return end
  local before = book[guid] or 0
  local after = before + (given or 0) - (got or 0)
  book[guid] = after
  local dg = math.max(0, after) - math.max(0, before)
  local dd = math.max(0, -after) - math.max(0, -before)
  if dg == 0 and dd == 0 then return end
  local rec = state.members[me]
  rec.stats = rec.stats or { t = {}, w = {} }
  rec.stats.t = rec.stats.t or {}
  rec.stats.w = rec.stats.w or {}
  if dg ~= 0 then Move(rec, "gv", dg) end
  if dd ~= 0 then Move(rec, "db", dd) end
  rec.up = U.Now()
  ns.Fire("SelfChanged", state, "gv")
end
-- the debts of before they were counted (the book of the gifts already had them): once
function T.DebtsFromBook()
  local book = GiftBook()
  if not (book and Ready()) then return end
  local rec = state.members[me]
  rec.stats = rec.stats or { t = {}, w = {} }
  rec.stats.t = rec.stats.t or {}
  if rec.stats.t.db ~= nil then return end
  local owe = 0
  for _, bal in pairs(book) do if type(bal) == "number" and bal < 0 then owe = owe - bal end end
  if owe <= 0 then return end
  rec.stats.t.db = owe
  rec.up = U.Now()
  ns.Fire("SelfChanged", state, "gv")
end
T.Gift = Gift

-- a thing in a slot (trade, mail): its count, whatever the client gives back (name, id, icon, count... or the
-- older name, icon, count)
local function CountOf(a2, a3, a4)
  if type(a2) == "number" then return U.Plain(a4, "number") or 1 end
  return U.Plain(a3, "number") or 1
end

-- the trade: who with, and what's on the table each time one of the two accepts; it counts once the game says
-- "Trade complete"
local trade
function T.OnTradeShow()
  -- (on Forever a name has a surname: "Er Nia" comes whole only from FullName)
  local name = U.FullName and U.FullName("NPC") or (UnitName and U.Plain((UnitName("NPC")), "string"))
  trade = { who = FriendOf(name) }
end
local function Side(info, link)
  local v = 0
  if type(info) ~= "function" then return 0 end
  for i = 1, (MAX_TRADABLE_ITEMS or 6) do
    -- (name, icon, how many, ...)
    local ok, name, _, n = pcall(info, i)
    if ok and name then
      local lok, l = false, nil
      if type(link) == "function" then lok, l = pcall(link, i) end
      v = v + SellValue(lok and U.Plain(l, "string") or name, U.Plain(n, "number") or 1)
    end
  end
  return v
end
function T.OnTradeAccept()
  if not (trade and trade.who) then return end
  trade.give = (U.Plain(GetPlayerTradeMoney and GetPlayerTradeMoney(), "number") or 0) + Side(GetTradePlayerItemInfo, GetTradePlayerItemLink)
  trade.get = (U.Plain(GetTargetTradeMoney and GetTargetTradeMoney(), "number") or 0) + Side(GetTradeTargetItemInfo, GetTradeTargetItemLink)
end
function T.OnInfoMessage(...)
  if not (trade and trade.who and trade.give and ERR_TRADE_COMPLETE) then return end
  for i = 1, select("#", ...) do
    if select(i, ...) == ERR_TRADE_COMPLETE then
      local t = trade
      trade = nil
      Gift(t.who, t.give, t.get)
      return
    end
  end
end

-- a mail sent to a friend: what's in it, once the game says it went
local sending
function T.OnSendMail(to)
  sending = nil
  local who = FriendOf(to)
  if not who then return end
  if GetSendMailCOD and (U.Plain(GetSendMailCOD(), "number") or 0) > 0 then return end
  local v = U.Plain(GetSendMailMoney and GetSendMailMoney(), "number") or 0
  if type(GetSendMailItem) == "function" then
    for i = 1, (ATTACHMENTS_MAX_SEND or 12) do
      local ok, name, a2, a3, a4 = pcall(GetSendMailItem, i)
      if ok and name then
        local lok, l = false, nil
        if GetSendMailItemLink then lok, l = pcall(GetSendMailItemLink, i) end
        v = v + SellValue(lok and U.Plain(l, "string") or name, CountOf(a2, a3, a4))
      end
    end
  end
  if v > 0 then sending = { who = who, give = v, at = GetTime() } end
end
function T.OnMailSent(ok)
  local s = sending
  sending = nil
  if ok and s and GetTime() - s.at < 60 then Gift(s.who, s.give, 0) end
end

-- a mail from a friend taken (its gold, a thing, or all of it): what he gave me. Not a COD (bought, not given)
-- nor the payment of one
local gotSeen = {}
function T.OnGotMail(index, attach, fn)
  if type(index) ~= "number" or not GetInboxHeaderInfo then return end
  local ok, _, _, sender, subject, money, cod, days = pcall(GetInboxHeaderInfo, index)
  if not ok then return end
  local who = FriendOf(sender)
  if not who or (U.Plain(cod, "number") or 0) > 0 then return end
  subject = U.Plain(subject, "string") or ""
  if COD_PAYMENT then
    local pat = T.PatternFrom(COD_PAYMENT)
    if pat and string.match(subject, pat.pattern) then return end
  end
  local v = 0
  if fn ~= "TakeInboxItem" then v = v + (U.Plain(money, "number") or 0) end
  if fn ~= "TakeInboxMoney" and type(GetInboxItem) == "function" then
    local from = type(attach) == "number" and attach or 1
    local to = type(attach) == "number" and attach or (ATTACHMENTS_MAX_RECEIVE or 16)
    for a = from, to do
      local iok, name, a2, a3, a4 = pcall(GetInboxItem, index, a)
      if iok and name then
        local lok, l = false, nil
        if GetInboxItemLink then lok, l = pcall(GetInboxItemLink, index, a) end
        v = v + SellValue(lok and U.Plain(l, "string") or (type(a2) == "number" and a2) or name, CountOf(a2, a3, a4))
      end
    end
  end
  if v <= 0 then return end
  -- (a second click before the mail empties is the same mail: once)
  local key = table.concat({ tostring(sender), subject, tostring(money), tostring(attach or "*"), fn or "",
    string.format("%.2f", U.Plain(days, "number") or 0) }, "|")
  if gotSeen[key] then return end
  gotSeen[key] = true
  Gift(who, 0, v)
end

function T.CheckCap(level)
  local cap = T.MyCap()
  if not cap or not level then return end
  if level > cap then
    Alert("Sei sopra er cap! Livello " .. level .. ", cap de 'sta settimana " .. cap .. ".", "over:" .. Week() .. ":" .. level)
  end
end

function T.CheckXp()
  local cap = T.MyCap()
  local rec = Ready() and state.members[me]
  if not cap or not rec or not rec.lv or not rec.xp or not rec.xpm or rec.xpm <= 0 then return end
  if rec.lv ~= cap then return end
  local pct = rec.xp / rec.xpm
  if pct >= 0.95 then
    Alert("Occhio: stai ar " .. math.floor(pct * 100) .. "% der livello " .. cap .. ". 'N altro po' e fai ding oltre er cap!", "xp95:" .. Week() .. ":" .. cap)
  elseif pct >= 0.85 then
    Alert("Barra ar " .. math.floor(pct * 100) .. "%: stai vicino ar ding oltre er cap " .. cap .. ".", "xp85:" .. Week() .. ":" .. cap)
  end
end

----------------------------------------------------------------------
-- quests
----------------------------------------------------------------------
local pendingTitle

function T.OnQuestComplete()
  pendingTitle = GetTitleText and U.Plain(GetTitleText(), "string") or nil
  local cap = T.MyCap()
  local lv = U.Plain(UnitLevel("player"), "number")
  local xp, xpm = U.Plain(UnitXP("player"), "number"), U.Plain(UnitXPMax("player"), "number")
  local reward = GetRewardXP and U.Plain(GetRewardXP(), "number")
  if not (lv and xp and xpm and reward) then return end
  local text
  if cap and lv > cap then
    text = "Stai già sopra er cap (" .. cap .. "). Questa quest te dà altri " .. U.Thousands(reward) .. " XP."
  elseif cap and lv == cap and xp + reward >= xpm then
    text = "Se consegni 'sta quest fai ding ar " .. (lv + 1) .. ", sopra er cap " .. cap .. "! Tienila pe' la settimana dopo."
  elseif lv == 59 and reward > 0 and xp + reward >= xpm and ns.Breccia then
    -- the 60 is for la breccia de Stormwind, all together
    text = "Se consegni 'sta quest fai ding ar 60 prima de la breccia de Stormwind! Tienila."
  end
  if text then
    Alert(text, nil, true)
    ns.Fire("QuestWarning", text)
  else
    ns.Fire("QuestWarning", nil)
  end
end

-- a { [key] = count } table that keeps only the `max` biggest entries
local function Count(t, key, max)
  t[key] = (t[key] or 0) + 1
  local n = 0
  for _ in pairs(t) do n = n + 1 end
  while n > max do
    local low, lowKey
    for k, v in pairs(t) do if k ~= key and (not low or v < low) then low, lowKey = v, k end end
    if not lowKey then break end
    t[lowKey] = nil
    n = n - 1
  end
end

-- this week's zone and dungeon lists start empty every week
local function WeekLists(rec)
  local wk = Week()
  if rec.wk ~= wk then rec.wk, rec.zqw, rec.dgw = wk, {}, {} end
  rec.zqw, rec.dgw = rec.zqw or {}, rec.dgw or {}
end

-- the quest diary: the full list stays on this account, friends get the last 5 and the zones
function T.OnQuestTurnedIn(questID, xpReward, moneyReward)
  if not Ready() then return end
  local title
  if type(questID) == "number" and C_QuestLog and C_QuestLog.GetTitleForQuestID then
    local ok, t = pcall(C_QuestLog.GetTitleForQuestID, questID)
    if ok then title = U.Plain(t, "string") end
  end
  title = title or pendingTitle or "Quest"
  pendingTitle = nil
  local zone = GetRealZoneText and U.Plain(GetRealZoneText(), "string") or nil
  if zone == "" then zone = nil end
  local lv = U.Plain(UnitLevel("player"), "number")
  local entry = { t = title:sub(1, 32), z = zone and zone:sub(1, 40), at = U.Now() }
  ns.db.qlog = ns.db.qlog or {}
  local log = ns.db.qlog[me] or {}
  ns.db.qlog[me] = log
  table.insert(log, 1, { t = entry.t, z = entry.z, at = entry.at, lv = lv, id = type(questID) == "number" and questID or nil,
    xp = U.Plain(xpReward, "number"), money = U.Plain(moneyReward, "number") })
  ns.Fire("J_Quest", log[1])
  while #log > 300 do table.remove(log) end
  local rec = state.members[me]
  rec.lq = rec.lq or {}
  table.insert(rec.lq, 1, entry)
  while #rec.lq > 3 do table.remove(rec.lq) end
  rec.zq = rec.zq or {}
  WeekLists(rec)
  if zone then
    Count(rec.zq, zone:sub(1, 40), 6)
    Count(rec.zqw, zone:sub(1, 40), 6)
  end
  Bump("q")
  if type(questID) == "number" and T.TurnedIn then pcall(T.TurnedIn, questID) end
  -- (behind: a quest that gives experience)
  local xp = U.Plain(xpReward, "number")
  if xp and xp > 0 and T.CatchUp then pcall(T.CatchUp, T.CATCH_QUEST, "quest consegnata") end
end

function T.QuestLog()
  return ns.db and ns.db.qlog and ns.db.qlog[me] or {}
end

-- rare mobs: remember the rares you fight; when one of them dies while you had the tag, it counts once
local rares, rareDone = {}, {}

local function Plain(f, ...)
  local ok, v = pcall(f, ...)
  if not ok or U.IsSecret(v) then return nil end
  return v
end

function T.CheckRare(unit)
  if not Ready() or not UnitExists or not Plain(UnitExists, unit) then return end
  local guid = Plain(UnitGUID, unit)
  if not guid or rareDone[guid] then return end
  local class = Plain(UnitClassification, unit)
  if class ~= "rare" and class ~= "rareelite" and not rares[guid] then return end
  if Plain(UnitIsDead, unit) then
    local r = rares[guid]
    if r and not Plain(UnitIsTapDenied, unit) then
      rareDone[guid] = true
      rares[guid] = nil
      local rec = state.members[me]
      rec.rl = rec.rl or {}
      table.insert(rec.rl, 1, { n = r.name:sub(1, 32), z = (GetRealZoneText and U.Plain(GetRealZoneText(), "string") or ""):sub(1, 40), at = U.Now() })
      while #rec.rl > 5 do table.remove(rec.rl) end
      Bump("rk")
      U.Say("raro ammazzato: |cffffffff" .. r.name .. "|r.")
    end
  elseif not Plain(UnitIsTapDenied, unit) then
    rares[guid] = { name = Plain(UnitName, unit) or "Raro", at = GetTime() }
  end
end

-- world PvP: honorable kills and honor, read from the game's own counters; only the increases count
local function ReadPvP()
  local hk, honor
  if GetPVPLifetimeStats then
    local ok, a = pcall(GetPVPLifetimeStats)
    if ok then hk = U.Plain(a, "number") end
  end
  if C_CurrencyInfo and C_CurrencyInfo.GetCurrencyInfo then
    local ok, info = pcall(C_CurrencyInfo.GetCurrencyInfo, 1792) -- honor
    if ok and type(info) == "table" then honor = U.Plain(info.quantity, "number") end
  end
  if not honor and GetPVPThisWeekStats then
    local ok, _, h = pcall(GetPVPThisWeekStats)
    if ok then honor = U.Plain(h, "number") end
  end
  return hk, honor
end

-- today's honorable kills: the game counts them at once (the lifetime total, on WoW Forever as in 1.12, moves
-- only when the day's honor is worked out, all the battleground's kills in one go, wherever I am then)
local function SessionKills()
  if not GetPVPSessionStats then return nil end
  local ok, a = pcall(GetPVPSessionStats)
  return ok and U.Plain(a, "number") or nil
end
T.LUMP = 15 -- the lifetime total jumping this much at once outside a battleground: the day worked out, not kills now

-- what's counted can't be more than the game's own total: every kill of a lifetime is in it (the ones before the
-- addon too: they came in with the catch-up), plus today's not worked out yet. More than that was counted twice
-- (a 0 read at login, then the real total: a lifetime again, pe' strada): it comes off, from the kills pe' strada
-- and from the newest week first. Cost: a few additions at every look.
function T.RepairPvP(life, today)
  local rec = state.members[me]
  local t = rec and rec.stats and rec.stats.t
  if not (t and life and life > 0) then return 0 end
  local extra = (t.hk or 0) - (life + (today or 0))
  if extra <= 0 then return 0 end
  t.hk = (t.hk or 0) - extra
  -- (pe' strada first: a total read at login lands there; what's left, from the battlegrounds)
  local fromW = math.min(extra, t.hw or 0)
  t.hw = (t.hw or 0) - fromW
  t.hb = math.max(0, (t.hb or 0) - (extra - fromW))
  local weeks = {}
  for wk in pairs(rec.stats.w or {}) do weeks[#weeks + 1] = wk end
  table.sort(weeks, function(a, b) return a > b end)
  for _, key in ipairs({ "hw", "hb" }) do
    local left = key == "hw" and fromW or (extra - fromW)
    for _, wk in ipairs(weeks) do
      if left <= 0 then break end
      local w = rec.stats.w[wk]
      local take = math.min(left, w[key] or 0)
      if take > 0 then w[key], w.hk, left = w[key] - take, math.max(0, (w.hk or 0) - take), left - take end
    end
  end
  rec.up = U.Now()
  U.Log("PvP", "uccisioni contate due vorte levate:", extra)
  ns.Fire("SelfChanged", state, "pvpfix")
  return extra
end

function T.CheckPvP()
  if not (Ready() and ns.db) then return end
  local hk, honor = ReadPvP()
  ns.db.pvp = ns.db.pvp or {}
  local last = ns.db.pvp[myGuid] or {}
  ns.db.pvp[myGuid] = last
  -- where the kills were made: in a battleground or out in the world. Read when the game says a kill was made
  -- (and every minute); if the place changed since the last look, the kills were made where I was before
  local bg = U.InBattleground()
  local sk = SessionKills()
  if sk then
    -- counted from today's kills, as they happen: where I am is where they were made
    if last.sk and sk > last.sk then
      local n = sk - last.sk
      local wasBG = last.bg
      if wasBG == nil then wasBG = bg end
      Bump("hk", n)
      Bump(wasBG and "hb" or "hw", n)
      if not wasBG then ns.Fire("MyWorldKills", n) end
    end
    if last.sk and sk < last.sk then
      -- lower: a new day (the lifetime total has just taken the day's kills in) starts again from zero, and the
      -- kills already made in it count; else the game hasn't its numbers yet (0 at login): the old one stays
      if hk and last.hk and hk > last.hk then
        if sk > 0 then Bump("hk", sk) Bump(bg and "hb" or "hw", sk) end
        last.sk = sk
      end
    else
      last.sk = sk
    end
    if hk and hk > 0 and hk > (last.hk or 0) then last.hk = hk end
  elseif hk and (hk > 0 or last.hk == nil) then
    -- the lifetime total never goes down: a 0 or a lower one (once it had a number) is the game not having its
    -- numbers yet (at login). Taken as true, the next real reading counted every kill of a lifetime again
    if last.hk and hk > last.hk then
      local n = hk - last.hk
      local wasBG = last.bg
      if wasBG == nil then wasBG = bg end
      Bump("hk", n)
      -- a lump outside a battleground is the day's honor worked out: kills of before, made who knows where
      if wasBG or n < T.LUMP then Bump(wasBG and "hb" or "hw", n) end
      if not wasBG and n < T.LUMP then ns.Fire("MyWorldKills", n) end
    end
    if hk > (last.hk or -1) then last.hk = hk end
  end
  last.bg = bg
  if hk and hk > 0 then pcall(T.RepairPvP, hk, sk or 0) end
  -- (a 0 is the game without its numbers yet, as for the kills: the honor already counted would count again)
  if honor and (honor > 0 or last.hn == nil) then
    if last.hn and honor > last.hn then Bump("hn", honor - last.hn) end
    last.hn = honor -- spending honor lowers it: only gains count
  end
end

-- catch-up for whoever installs the addon late: the game itself remembers some totals.
-- Quests completed, lifetime honorable kills and /played go in once, as "da sempre" numbers (never lowering them).
local pendingPlayed = false

local function CompletedQuests()
  if C_QuestLog and C_QuestLog.GetAllCompletedQuestIDs then
    local ok, ids = pcall(C_QuestLog.GetAllCompletedQuestIDs)
    if ok and type(ids) == "table" then return #ids end
  end
  if GetQuestsCompleted then
    local ok, ids = pcall(GetQuestsCompleted)
    if ok and type(ids) == "table" then
      local n = 0
      for _ in pairs(ids) do n = n + 1 end
      return n
    end
  end
  return nil
end

function T.Backfill()
  if not (Ready() and ns.db) then return end
  ns.db.bf = ns.db.bf or {}
  local key = tostring(state.code) .. ":" .. tostring(myGuid)
  if ns.db.bf[key] then return end
  -- (what the game told, apart from what's counted here: an old life coming back later already has it)
  local told = {}
  ns.db.bf[key] = told
  local rec = state.members[me]
  rec.stats = rec.stats or { t = {}, w = {} }
  rec.stats.t = rec.stats.t or {}
  local t = rec.stats.t
  local found = {}
  -- the game also marks hidden bookkeeping "quests" as done: only trust a number that a real character could have
  local q = CompletedQuests()
  local lv = U.Plain(UnitLevel("player"), "number") or 1
  if q and lv <= 60 and q <= lv * 25 + 20 and q > (t.q or 0) then told.q = q - (t.q or 0) t.q = q found[#found + 1] = q .. " quest" end
  local hk = ReadPvP()
  if hk and hk > (t.hk or 0) then told.hk = hk - (t.hk or 0) t.hk = hk found[#found + 1] = hk .. " uccisioni" end
  if #found > 0 then
    rec.up = U.Now()
    ns.Fire("SelfChanged", state, "backfill")
    U.Say("ho recuperato dar gioco quello che hai fatto prima dell'addon: " .. table.concat(found, ", ") .. ".")
  end
  if RequestTimePlayed then
    pendingPlayed = true
    pcall(RequestTimePlayed)
  end
end

-- TIME_PLAYED_MSG: total seconds on this character; counted up to the time since the patto started
function T.OnTimePlayed(total)
  if not pendingPlayed or not Ready() then return end
  pendingPlayed = false
  total = U.Plain(total, "number")
  if not total then return end
  local s = state.settings
  local since = (s and s.start and U.Now() > s.start) and (U.Now() - s.start) or 0
  total = math.min(total, since)
  local t = state.members[me].stats.t
  -- (my record came back from the friends meanwhile, with its hours: those are the right ones)
  if (t.pt or 0) >= 600 then return end
  if total > (t.pt or 0) then
    local told = ns.db and ns.db.bf and ns.db.bf[tostring(state.code) .. ":" .. tostring(myGuid)]
    if type(told) == "table" then told.pt = math.floor(total) - (t.pt or 0) end
    t.pt = math.floor(total)
    state.members[me].up = U.Now()
    ns.Fire("SelfChanged", state, "backfill")
  end
end

-- deaths
function T.OnDeath()
  if U.InBattleground() then return end
  if not U.FirstDeath("Tracker") then return end
  if not Ready() then return end
  -- when and where: two members dying close together is a wipe
  local rec = state.members[me]
  rec.dat = U.Now()
  local z = GetRealZoneText and U.Plain(GetRealZoneText(), "string")
  rec.dz = (z and z ~= "") and z or nil
  Bump("dt")
  T.WatchWipe()
end

-- a wipe: everyone of my group who's there dead at the same time (two out of five isn't one). Seen from inside the
-- group, where the game says who is dead: after my death, a look every second for half a minute (the others may
-- die after me). Who's there: connected and in sight (the game draws them, ~100 yards), or dead. A hunter faking
-- his death counts as dead. Written in my record (wp): everyone hears it from there, once even when five say it.
-- Cost: at most 30 looks at the group after a death of mine, nothing else.
T.WIPE_WATCH = 30
local function DeadUnit(u)
  local ok, dead = pcall(UnitIsDeadOrGhost, u)
  if ok and U.Plain(dead, "boolean") then return true end
  if UnitIsFeignDeath then
    local okf, fd = pcall(UnitIsFeignDeath, u)
    if okf and U.Plain(fd, "boolean") then return true end
  end
  return false
end
function T.GroupDead()
  if not (IsInGroup and UnitIsDeadOrGhost and UnitName) then return nil end
  local ok, grouped = pcall(IsInGroup)
  if not ok or U.IsSecret(grouped) or not grouped then return nil end
  local raid = IsInRaid and IsInRaid()
  local units = raid and {} or { "player" }
  for i = 1, raid and 40 or 4 do units[#units + 1] = (raid and "raid" or "party") .. i end
  local names, there = {}, 0
  for _, u in ipairs(units) do
    local okE, exists = pcall(UnitExists or function() return true end, u)
    local n = U.FullName(u)
    if okE and U.Plain(exists, "boolean") ~= false and n and n ~= "" and n ~= UNKNOWNOBJECT then
      local okC, on = pcall(UnitIsConnected or function() return true end, u)
      if not (okC and U.Plain(on, "boolean") == false) then
        local dead = DeadUnit(u)
        local seen = true
        if not dead and UnitIsVisible then
          local okV, vis = pcall(UnitIsVisible, u)
          seen = okV and U.Plain(vis, "boolean") == true
        end
        if dead or seen then
          there = there + 1
          if not dead then return false end
          names[#names + 1] = U.Short(n)
        end
      end
    end
  end
  if there < 2 then return false end
  return true, names
end
local wipeWatch
function T.WatchWipe()
  if not C_Timer then return end
  local id = {}
  wipeWatch = id
  local tries = 0
  local function look()
    if wipeWatch ~= id or not Ready() then return end
    tries = tries + 1
    local all, names = T.GroupDead()
    if all then
      wipeWatch = nil
      local z = GetRealZoneText and U.Plain(GetRealZoneText(), "string")
      table.sort(names)
      -- (a whole raid: the first ones, and how many more)
      local said = {}
      for i = 1, math.min(#names, #names == 9 and 9 or 8) do said[i] = names[i] end
      local text = table.concat(said, ", ") .. (#names > #said and (" e artri " .. (#names - #said)) or "")
      P.UpdateSelf(state, me, { wp = { at = U.Now(), z = (z and z ~= "") and z or nil, n = text:sub(1, 160), c = #names } }, "wipe")
      ns.Fire("MyWipe", z)
      return
    end
    if all == nil or tries >= T.WIPE_WATCH then wipeWatch = nil return end
    C_Timer.After(1, look)
  end
  look()
end

-- in a party or raid with someone of the patto: how many of them, and how many right next to me (in range, ~40
-- yards: playing together, not just sharing a group). Names whole: on Forever everyone is "Er Something".
-- (Never CheckInteractDistance: the game blocks it to addons, and its "blocked" window came up every minute)
local function Near(unit)
  if UnitIsConnected then
    local on = U.Plain(UnitIsConnected(unit), "boolean")
    if on == false then return false end
  end
  if UnitInRange then
    -- (in range, checked): not checked = the game doesn't know
    local ok, inRange, checked = pcall(UnitInRange, unit)
    if ok then
      inRange, checked = U.Plain(inRange, "boolean"), U.Plain(checked, "boolean")
      if inRange ~= nil and checked ~= false then return inRange end
    end
  end
  return false
end

-- where the friends stand: each says where he is once a minute, when someone of the patto online is in his zone
-- (one small message through the guild; inside a dungeon the game says nothing, and the group's range is enough)
T.NEAR_YARDS = 50
T.POS_FOR = 150
local posOf = {} -- guid -> { i (the continent), x, y, at }
local function Here()
  local i, x, y = U.WorldPos()
  if not i then return nil end
  return { i = i, x = x, y = y }
end
local function Close(a, b, yards)
  if not (a and b and a.i == b.i) then return false end
  local dx, dy = a.x - b.x, a.y - b.y
  return dx * dx + dy * dy <= (yards or T.NEAR_YARDS) ^ 2
end
local function Mine(g) return g == me or (ns.Tombola and ns.Tombola.Mine and ns.Tombola.Mine(g)) or false end
function T.OnPos(from, data)
  if type(from) ~= "string" or Mine(from) or not (state and state.members[from]) then return end
  local i, x, y = tonumber(data.i), tonumber(data.x), tonumber(data.y)
  if not (i and x and y) then return end
  posOf[from] = { i = i, x = x, y = y, at = GetTime() }
end
local function SayWhere()
  if not (Ready() and ns.C and ns.C.Send and ns.C.IsOnline) then return end
  local zone = GetRealZoneText and U.Plain(GetRealZoneText(), "string")
  local p = Here()
  if not (zone and p) then return end
  local anyone = false
  for g, r in pairs(state.members) do
    if not Mine(g) and r.zone == zone and ns.C.IsOnline(g) then anyone = true break end
  end
  if anyone then pcall(ns.C.Send, "X", { t = "pos", i = p.i, x = math.floor(p.x + 0.5), y = math.floor(p.y + 0.5) }) end
end
T.SayWhere = SayWhere
-- how many yards from me a friend is, by what he last said of where he was (nil: not known, or too old)
function T.Distance(guid)
  local p, h = posOf[guid], Here()
  if not (p and h and p.i == h.i and GetTime() - p.at <= T.POS_FOR) then return nil end
  local dx, dy = p.x - h.x, p.y - h.y
  return math.sqrt(dx * dx + dy * dy)
end
local function GroupedWithPatto()
  if not (IsInGroup and UnitName) then return false, 0, 0 end
  local ok, grouped = pcall(IsInGroup)
  if not ok or U.IsSecret(grouped) or not grouped then return false, 0, 0 end
  local names = {}
  for g, r in pairs(state.members) do
    if g ~= me and type(r.name) == "string" then names[U.Short(r.name):lower()] = true end
  end
  local raid = IsInRaid and IsInRaid()
  local with, near = 0, 0
  for i = 1, raid and 40 or 4 do
    local unit = (raid and "raid" or "party") .. i
    local n = U.FullName(unit)
    if n and names[U.Short(n):lower()] then
      with = with + 1
      if Near(unit) then near = near + 1 end
    end
  end
  return with > 0, with, near
end
T.WithPatto = GroupedWithPatto
-- the friends right next to me, in a group or not: the group's range, and where the others said they are
local function NearFriends()
  local out, n = {}, 0
  local here = Here()
  local now = GetTime()
  if here then
    for g, p in pairs(posOf) do
      if now - p.at <= T.POS_FOR and state.members[g] and not Mine(g) and Close(here, p) then out[g] = true end
    end
  end
  if IsInGroup and select(2, pcall(IsInGroup)) == true then
    local byName = {}
    for g, r in pairs(state.members) do
      if not Mine(g) and type(r.name) == "string" then byName[U.Short(r.name):lower()] = g end
    end
    local raid = IsInRaid and IsInRaid()
    for i = 1, raid and 40 or 4 do
      local unit = (raid and "raid" or "party") .. i
      local name = U.FullName(unit)
      local g = name and byName[U.Short(name):lower()]
      if g and Near(unit) then out[g] = true end
    end
  end
  for _ in pairs(out) do n = n + 1 end
  return out, n
end
T.NearFriends = NearFriends
-- piotte an hour playing together: 1 in a group with someone of the patto, +2 for each friend right next to me (in
-- a group or not), at most 9
T.GROUP_RATE_MAX = 9
T.NEAR_RATE = 2
function T.GroupRate()
  local grouped = GroupedWithPatto()
  local _, near = NearFriends()
  local rate = (grouped and 1 or 0) + T.NEAR_RATE * near
  return math.min(T.GROUP_RATE_MAX, rate), near
end
T.GroupedWithPatto = GroupedWithPatto

-- quests turned in together: the same quest, within two minutes of each other, standing next to each other (or near
-- in the same group). The more of the patto, the more piotte: 3 in two, 6 in three, 9 in four, 10 in five (Tombola
-- reads "qp", the piotte; "qt", how many at 10 each, is what was earned before). Each one tells the friends which
-- quest he turned in and where; each pays himself, and a friend who turns it in a moment later raises it. Cost: one
-- small message per quest turned in.
T.QUEST_WINDOW = 120
T.QUEST_PAY = { 3, 6, 9, 10 } -- by how many friends with me
local myTurnIns, theirTurnIns = {}, {}
local function Prune(now)
  for q, x in pairs(myTurnIns) do if now - x.at > 600 then myTurnIns[q] = nil end end
  for q, list in pairs(theirTurnIns) do
    for g, x in pairs(list) do if now - x.at > 600 then list[g] = nil end end
    if not next(list) then theirTurnIns[q] = nil end
  end
end
local function Together(q)
  local mine = myTurnIns[q]
  if not mine or not Ready() then return false end
  mine.with, mine.got = mine.with or {}, mine.got or 0
  local near, added
  for g, x in pairs(theirTurnIns[q] or {}) do
    if not mine.with[g] and math.abs(x.at - mine.at) <= T.QUEST_WINDOW and state.members[g] and not Mine(g) then
      local close
      if mine.p and x.p then close = Close(mine.p, x.p, 80)
      else near = near or NearFriends() close = near[g] == true end
      -- (two characters of one player count as one)
      for h in pairs(mine.with) do
        if ns.Tombola and ns.Tombola.SameAccount(state.members[h], state.members[g]) then close = false end
      end
      if close then mine.with[g] = true added = added or g end
    end
  end
  local n = 0
  for _ in pairs(mine.with) do n = n + 1 end
  local pay = n > 0 and T.QUEST_PAY[math.min(n, #T.QUEST_PAY)] or 0
  if pay <= mine.got then return false end
  Bump("qp", pay - mine.got)
  if ns.News and added then
    ns.News.Add("+" .. (pay - mine.got) .. " piotte: quest consegnata assieme a " .. U.Short(state.members[added].name)
      .. (n > 1 and (" (in " .. (n + 1) .. ", " .. pay .. " in tutto)") or "") .. ".")
  end
  mine.got = pay
  return true
end
function T.OnQuestTogether(from, data)
  local q = tonumber(data.q)
  if not (q and type(from) == "string" and state and state.members[from]) or Mine(from) then return end
  local now = GetTime()
  Prune(now)
  theirTurnIns[q] = theirTurnIns[q] or {}
  local p = tonumber(data.i) and { i = tonumber(data.i), x = tonumber(data.x) or 0, y = tonumber(data.y) or 0 } or nil
  theirTurnIns[q][from] = { at = now, p = p }
  Together(q)
end
local function TurnedIn(q)
  local now = GetTime()
  Prune(now)
  -- (the game may say it twice: the first time counts)
  if myTurnIns[q] then return end
  local p = Here()
  myTurnIns[q] = { at = now, p = p }
  if ns.C and ns.C.Send then
    pcall(ns.C.Send, "X", { t = "qt", q = q, i = p and p.i, x = p and math.floor(p.x + 0.5), y = p and math.floor(p.y + 0.5) })
  end
  Together(q)
end
T.TurnedIn = TurnedIn

ns.On("Live", function(from, data)
  if type(data) ~= "table" then return end
  if data.t == "pos" then T.OnPos(from, data)
  elseif data.t == "qt" then T.OnQuestTogether(from, data) end
end)

-- who's behind (well under the patto's level) earns more piotte, but only doing: a quest that gives experience, an
-- hour that gives experience (counted a minute at a time, one piotta every six), a level. Standing still gives
-- nothing. Not for a character of one who has another one up with the others. "cu": the piotte; at most a day's.
T.BEHIND_BY = 5     -- levels under the average of the others (the ones seen in the last two weeks)
T.CATCH_QUEST = 10
T.CATCH_HOUR = 10
T.CATCH_LEVEL = 20
T.CATCH_DAY = 100
local behindAt, behindWas, behindAvg = 0, false, nil
function T.Behind()
  local rec = Ready() and state and state.members[me]
  if not rec then return false end
  local now = U.Now()
  if now - behindAt < 60 then return behindWas, behindAvg end
  behindAt = now
  local sum, n = 0, 0
  for g, r in pairs(state.members) do
    if g ~= me and not Mine(g) and type(r.lv) == "number" and r.lv > 0 and now - (r.up or 0) <= 14 * 86400 then
      sum, n = sum + r.lv, n + 1
    end
  end
  behindWas, behindAvg = false, nil
  if n < 3 then return false end
  local avg = sum / n
  behindAvg = math.floor(avg + 0.5)
  if avg - (rec.lv or 1) < T.BEHIND_BY then return false, behindAvg end
  -- another character of mine is up there: this one is an alt
  for g, r in pairs(state.members) do
    if g ~= me and Mine(g) and (r.lv or 0) > avg - T.BEHIND_BY then return false, behindAvg end
  end
  for _, a in ipairs(rec.alts or {}) do if (a.lv or 0) > avg - T.BEHIND_BY then return false, behindAvg end end
  behindWas = true
  return true, behindAvg
end
function T.ForgetBehind() behindAt = 0 end
-- what today already gave (on this computer, for this character)
local function CatchDay()
  ns.db.catch = ns.db.catch or {}
  local r = U.RomeParts(U.Now())
  local day = string.format("%d-%02d-%02d", r.year, r.month, r.day)
  local c = ns.db.catch[me]
  if not c or c.day ~= day then c = { day = day, n = 0, min = c and c.min or 0 } ns.db.catch[me] = c end
  return c
end
function T.CatchUp(n, why)
  if not T.Behind() then return 0 end
  local c = CatchDay()
  local give = math.min(n, T.CATCH_DAY - c.n)
  if give <= 0 then return 0 end
  c.n = c.n + give
  Bump("cu", give)
  if why and ns.News then ns.News.Add("+" .. give .. (give == 1 and " piotta" or " piotte") .. " pe' recuperà: " .. why .. ".") end
  return give
end
-- a minute that gave experience (one in six makes a piotta)
local lastXp
local function CatchMinute()
  local lv, xp = U.Plain(UnitLevel("player"), "number"), U.Plain(UnitXP and UnitXP("player"), "number")
  if not (lv and xp) then return end
  local was = lastXp
  lastXp = { lv = lv, xp = xp }
  if not was or not (lv > was.lv or (lv == was.lv and xp > was.xp)) then return end
  if not T.Behind() then return end
  local c = CatchDay()
  c.min = (c.min or 0) + 1
  local per = math.floor(60 / T.CATCH_HOUR)
  if c.min >= per then
    c.min = c.min - per
    T.CatchUp(1)
  end
end
function T.OnLevelCatchUp()
  if T.Behind() then T.CatchUp(T.CATCH_LEVEL, "un livello") end
  T.ForgetBehind()
end

-- time played while the patto runs: one minute at a time, not while away
local playTicker
local function PlayedMinute()
  if not Ready() then return end
  if UnitIsAFK then
    local afk = UnitIsAFK("player")
    if not U.IsSecret(afk) and afk then return end
  end
  T.CheckPvP()
  if P.HasSettings(state) and M.WeekIndex(state.settings, U.Now()) < 1 then return end
  Bump("pt", 60)
  pcall(CatchMinute)
  -- "gp": a piotta every 3600 of it; a minute playing together counts 60 for each piotta an hour it's worth now
  local rate, near = T.GroupRate()
  if rate > 0 then
    local before = state.members[me].stats.t.gp or 0
    Bump("gp", 60 * rate)
    local after = state.members[me].stats.t.gp or 0
    local got = math.floor(after / 3600) - math.floor(before / 3600)
    if got > 0 and ns.News then
      ns.News.Add("+" .. got .. (got == 1 and " piotta" or " piotte") .. " pe' giocà co' er patto (" .. rate .. " l'ora" ..
        (near > 0 and (": " .. near .. (near == 1 and " amico vicino" or " amici vicini")) or "") .. ").")
    end
  end
  -- (where I am, for the friends in my zone: who stands next to whom)
  SayWhere()
end

-- level milestones (10, 20 ... 60) with the date they were reached
function Milestone(level)
  local rec = state.members[me]
  rec.ms = rec.ms or {}
  if level % 10 == 0 and level >= 10 and level <= 60 and not rec.ms[level] then
    rec.ms[level] = U.Now()
    -- the race: time played (since the patto started) when the milestone came
    rec.mp = rec.mp or {}
    rec.mp[level] = rec.stats and rec.stats.t and rec.stats.t.pt or nil
  end
end

-- professions: modern API if present, otherwise the classic skill list (professions are the ones you can unlearn)
-- profession names as the English client writes them, whatever the client's language, so titles and boards
-- match between friends with different clients: the spell of each profession gives its local name
local EN_BY_SPELL = { [2259] = "Alchemy", [2018] = "Blacksmithing", [7411] = "Enchanting", [4036] = "Engineering",
  [2575] = "Mining", [8613] = "Skinning", [2108] = "Leatherworking", [3908] = "Tailoring", [2550] = "Cooking",
  [7620] = "Fishing", [3273] = "First Aid" }
local EN_STATIC = { ["Erbalismo"] = "Herbalism", ["Kräuterkunde"] = "Herbalism", ["Herboristería"] = "Herbalism",
  ["Herboristerie"] = "Herbalism", ["Alchimia"] = "Alchemy", ["Forgiatura"] = "Blacksmithing", ["Incantamento"] = "Enchanting",
  ["Ingegneria"] = "Engineering", ["Estrazione"] = "Mining", ["Scuoiatura"] = "Skinning", ["Conciatura"] = "Leatherworking",
  ["Sartoria"] = "Tailoring", ["Cucina"] = "Cooking", ["Pesca"] = "Fishing", ["Primo Soccorso"] = "First Aid", ["Primo soccorso"] = "First Aid" }
local enBySpellName
local function English(name)
  if EN_STATIC[name] then return EN_STATIC[name] end
  if not enBySpellName then
    enBySpellName = {}
    for id, en in pairs(EN_BY_SPELL) do
      local ok, n = pcall(function() return (C_Spell and C_Spell.GetSpellName and C_Spell.GetSpellName(id)) or (GetSpellInfo and GetSpellInfo(id)) end)
      n = ok and U.Plain(n, "string")
      if n then enBySpellName[n] = en end
    end
  end
  return enBySpellName[name] or name
end
T.EnglishProfession = English

function T.Professions()
  local out = {}
  if GetProfessions and GetProfessionInfo then
    local list = { GetProfessions() }
    for i = 1, 6 do
      local idx = list[i]
      if type(idx) == "number" then
        local ok, name, _, lvl, max = pcall(GetProfessionInfo, idx)
        if ok and U.Plain(name, "string") then out[#out + 1] = { n = English(name):sub(1, 30), l = U.Plain(lvl, "number") or 0, m = U.Plain(max, "number") or 0 } end
      end
    end
  elseif GetNumSkillLines and GetSkillLineInfo then
    local secondary = {}
    for _, id in ipairs({ 2550, 7620, 3273 }) do -- cooking, fishing, first aid
      local n = GetSpellInfo and GetSpellInfo(id)
      if type(n) == "string" then secondary[n] = true end
    end
    for i = 1, GetNumSkillLines() do
      local ok, name, header, _, rank, _, _, max, abandon = pcall(GetSkillLineInfo, i)
      if ok and name and not header and (abandon or secondary[name]) and #out < 6 then
        out[#out + 1] = { n = English(tostring(name)):sub(1, 30), l = rank or 0, m = max or 0 }
      end
    end
  end
  return out
end

function T.RefreshProfessions()
  if not Ready() then return end
  local pr = T.Professions()
  local rec = state.members[me]
  local same = rec.pr and #rec.pr == #pr
  if same then
    for i = 1, #pr do
      if rec.pr[i].n ~= pr[i].n or rec.pr[i].l ~= pr[i].l or rec.pr[i].m ~= pr[i].m then same = false end
    end
  end
  if not same then P.UpdateSelf(state, me, { pr = pr }, "prof") end
end

----------------------------------------------------------------------
-- duels: parsed from the client's own format strings, so any client language works
----------------------------------------------------------------------
local function PatternFrom(fmt)
  if type(fmt) ~= "string" then return nil end
  local order, n = {}, 0
  for d in string.gmatch(fmt, "%%(%d)%$s") do order[#order + 1] = tonumber(d) end
  if #order == 0 then for _ in string.gmatch(fmt, "%%s") do n = n + 1 order[#order + 1] = n end end
  local p = fmt:gsub("([%(%)%.%%%+%-%*%?%[%]%^%$])", "%%%1")
  p = p:gsub("%%%%%d%%%$s", "(.+)"):gsub("%%%%s", "(.+)")
  return { pattern = "^" .. p .. "$", order = order }
end
T.PatternFrom = PatternFrom

local function MatchArgs(msg, pat)
  if not pat then return nil end
  local caps = { string.match(msg, pat.pattern) }
  if #caps == 0 then return nil end
  local args = {}
  for i, pos in ipairs(pat.order) do args[pos] = caps[i] end
  return args
end

local duelKO, duelFled

local function IsMe(name)
  return name == myName or name == myShort or (state and state.members[me] and name == state.members[me].name)
end

-- duel messages may carry "Name" or "Name Surname": use the patto member's name when it matches
local function Canon(name)
  for _, r in pairs(state.members) do
    if r.name == name then return name end
  end
  for _, r in pairs(state.members) do
    if type(r.name) == "string" and r.name:match("^(%S+)") == name then return r.name end
  end
  return name
end
T.Canon = function(name) return state and Canon(name) or name end

-- the duels I won by knockout against the patto this week (not one who ran away, not my own other characters): how
-- many against each one, at most three a week from the same one, so a friend losing on purpose over and over is
-- worth three and no more. What the schedina and the tombola count ("dv", the week's sum); this week and the last
T.DUEL_PER = 3
local function Beaten(guid, at, atLeast)
  local rec = state.members[me]
  local wk = Week()
  if wk < 1 or guid == me or not state.members[guid] then return end
  if ns.Tombola and ns.Tombola.Mine and ns.Tombola.Mine(guid) then return end
  local list = type(rec.dv) == "table" and rec.dv or {}
  local found
  for _, x in ipairs(list) do if x.o == guid and x.wk == wk then found = x end end
  if found then
    local had = found.n or 1
    local want = math.min(T.DUEL_PER, atLeast and math.max(had, atLeast) or had + 1)
    if want == had then return end
    found.n = want
  else
    table.insert(list, 1, { o = guid, wk = wk, at = at or U.Now(), n = math.min(T.DUEL_PER, atLeast or 1) })
  end
  local keep, sum = {}, 0
  for _, x in ipairs(list) do
    if (x.wk or 0) >= wk - 1 and #keep < 40 then
      keep[#keep + 1] = x
      if x.wk == wk then sum = sum + math.min(T.DUEL_PER, x.n or 1) end
    end
  end
  rec.dv = keep
  rec.stats = rec.stats or { t = {}, w = {} }
  rec.stats.w = rec.stats.w or {}
  rec.stats.w[wk] = rec.stats.w[wk] or {}
  rec.stats.w[wk].dv = sum
  rec.up = U.Now()
  ns.Fire("SelfChanged", state, "dv")
end
-- this week's knockouts already in the duel log (the last eight duels): each one as many times as it's there
local function BeatenFromLog()
  local rec = Ready() and state.members[me]
  if not (rec and P.HasSettings(state)) then return end
  local wk = Week()
  local count, first = {}, {}
  for i = #(rec.dd or {}), 1, -1 do
    local d = rec.dd[i]
    if d.w == 1 and d.k ~= 0 and M.WeekIndex(state.settings, d.at or 0) == wk then
      count[d.o] = (count[d.o] or 0) + 1
      first[d.o] = first[d.o] or d.at
    end
  end
  for o, n in pairs(count) do Beaten(o, first[o], n) end
end
T.BeatenFromLog = BeatenFromLog

local function Duel(winner, loser, ko)
  if not Ready() then return end
  winner, loser = Canon(winner), Canon(loser)
  -- every duel the game tells me about (mine, or one I'm watching): the bets on it are paid at once
  ns.Fire("SeenDuel", winner, loser)
  local rec = state.members[me]
  rec.h2h = rec.h2h or {}
  local function h(name)
    local n = 0
    for _ in pairs(rec.h2h) do n = n + 1 end
    if not rec.h2h[name] and n >= 30 then return nil end
    rec.h2h[name] = rec.h2h[name] or { w = 0, l = 0 }
    return rec.h2h[name]
  end
  -- the duel log for le sfide: only duels with patto members, by guid
  local function Log(name, won)
    for guid, r in pairs(state.members) do
      if guid ~= me and type(r.name) == "string" and (r.name == name or U.Short(r.name) == U.Short(name)) then
        local dd = {}
        table.insert(dd, { o = guid, w = won and 1 or 0, at = U.Now(), k = ko and 1 or 0 })
        for i = 1, 7 do if rec.dd and rec.dd[i] then dd[#dd + 1] = rec.dd[i] end end
        rec.dd = dd
        if won and ko then Beaten(guid) end
        return
      end
    end
  end
  if IsMe(winner) then Log(loser, true) elseif IsMe(loser) then Log(winner, false) end
  if IsMe(winner) then
    local e = h(loser)
    if e then e.w = e.w + 1 end
    Bump("dw")
    ns.Fire("J_Duel", loser, true)
  elseif IsMe(loser) then
    local e = h(winner)
    if e then e.l = e.l + 1 end
    Bump("dl")
    ns.Fire("J_Duel", winner, false)
  end
end

-- the game's line at the end of a duel: who won, who lost, and whether by knockout (else the loser ran away). Any other
-- line, a death too: nothing
function T.DuelOf(msg)
  if type(msg) ~= "string" or U.IsSecret(msg) then return nil end
  duelKO = duelKO or PatternFrom(DUEL_WINNER_KNOCKOUT)
  duelFled = duelFled or PatternFrom(DUEL_WINNER_RETREAT)
  local ko = MatchArgs(msg, duelKO)
  local a = ko or MatchArgs(msg, duelFled)
  if a and a[1] and a[2] then return a[1], a[2], ko ~= nil end
end
function T.OnSystemMessage(msg)
  local w, l, ko = T.DuelOf(msg)
  if w then Duel(w, l, ko) end
end

----------------------------------------------------------------------
-- dungeons: a run counts when you leave after a boss kill or after 5 minutes inside
----------------------------------------------------------------------
function T.OnEnteringWorld()
  if not Ready() or not GetInstanceInfo then return end
  local name, kind = GetInstanceInfo()
  if U.IsSecret(kind) then return end
  local run = ns.db.run
  if kind == "party" then
    if not run then
      ns.db.run = { name = U.Plain(name, "string") or "Dungeon", at = U.Now(), bosses = 0 }
    end
  elseif run then
    ns.Fire("J_Dungeon", run, run.bosses > 0 or U.Now() - run.at >= 300)
    if run.bosses > 0 or U.Now() - run.at >= 300 then
      state.members[me].ld = run.name
      state.members[me].dgl = state.members[me].dgl or {}
      Count(state.members[me].dgl, tostring(run.name):sub(1, 40), 8)
      WeekLists(state.members[me])
      Count(state.members[me].dgw, tostring(run.name):sub(1, 40), 8)
      Bump("dg")
    end
    ns.db.run = nil
  end
  if kind ~= "pvp" then bg = nil end
end

function T.OnBossKill(success)
  -- a secret result can't be compared: count it, the 5-minute rule covers the rest anyway
  if ns.db and ns.db.run and (U.IsSecret(success) or success == nil or success == 1 or success == true) then
    ns.db.run.bosses = ns.db.run.bosses + 1
    ns.Fire("J_Boss")
  end
end

----------------------------------------------------------------------
-- battlegrounds
----------------------------------------------------------------------
local function BGResult(winner)
  if not Ready() or bg == nil or bg.done then return end
  if U.IsSecret(winner) or (winner ~= 0 and winner ~= 1) then return end -- 255 or nil: draw or unknown
  local faction = UnitFactionGroup and UnitFactionGroup("player")
  if U.IsSecret(faction) then return end
  local mine = (faction == "Alliance") and 1 or 0
  bg.done = true
  Bump(winner == mine and "bw" or "bl")
  ns.Fire("J_BG", winner == mine, U.Now() - (bg.at or U.Now()))
end

function T.OnBattlefieldStatus(index)
  if not GetBattlefieldStatus then return end
  local status = GetBattlefieldStatus(index)
  if status == "active" and not bg then bg = { at = U.Now(), done = false } end
end

function T.OnMatchComplete(winner)
  local w = winner
  if (w == nil or U.IsSecret(w)) and C_PvP and C_PvP.GetActiveMatchWinner then w = C_PvP.GetActiveMatchWinner() end
  if (w == nil or U.IsSecret(w)) and GetBattlefieldWinner then w = GetBattlefieldWinner() end
  BGResult(w)
end

function T.OnBattlefieldScore()
  if bg and not bg.done and GetBattlefieldWinner then BGResult(GetBattlefieldWinner()) end
end

----------------------------------------------------------------------
-- recordGuid: the patto record this session writes (the main's, in alt mode); guid/playerName: the logged-in character
function T.Start(st, recordGuid, guid, playerName, isAlt)
  state, me, myGuid, myName, altMode = st, recordGuid, guid, playerName, isAlt and true or false
  myShort = playerName and U.Short(playerName) or playerName
  bg = nil
  lastMoney = U.Plain(GetMoney and GetMoney(), "number")
  win, sales, buys, seen, sold, vendCost, debt = {}, {}, {}, {}, {}, {}, 0
  -- (what was owed back by a buyback whose taking-off never came: forgotten)
  local s = ns.db and ns.db.gsrc and ns.db.gsrc[me]
  if s then
    if (s.owe or 0) < 0 then s.owe = 0 end
    if (s.oweA or 0) < 0 then s.oweA = 0 end
  end
  T.RefreshSelf("login")
  T.RefreshProfessions()
  T.CheckPvP()
  if C_Timer then C_Timer.After(8, T.Backfill) else T.Backfill() end
  if C_Timer then C_Timer.After(10, function() pcall(T.DebtsFromBook) end) else pcall(T.DebtsFromBook) end
  if C_Timer then C_Timer.After(12, function() pcall(BeatenFromLog) end) else pcall(BeatenFromLog) end
  if not playTicker and C_Timer then playTicker = C_Timer.NewTicker(60, PlayedMinute) end
end

function T.Stop()
  state = nil
end

function T.ResetWarnings()
  warned = {}
end
