-- Er Patto: er cellulare. When something rare happens to you (the most damage of a battleground, ten minutes of
-- fishing, a whole group dead, a ding...), Er Paolo calls: a phone comes up from the bottom right with his face
-- (the ring is in his audio), and while his voice plays a little wave moves; then it goes down by itself. Hanging up
-- before ("Attacca") costs TB.PAOLO piotte. Only you hear it; with the game in the background too (alt-tab): while
-- he talks the game's "sound in background" is on, then back as it was.
-- Rare on purpose, so it's funny when it comes: one call at a time (one that comes while another is on is lost), at
-- most one every CE.GAP and CE.DAY_MAX a day, each kind at most once a day (or once in a life). A call waits for a good
-- moment, up to its wait: out of combat, not in a battleground (the battleground's ones ring when you're out of it),
-- not in a loading screen, not AFK, not during a cinematic, nor while the addon's own sounds play (a ding video, a
-- duel, the karaoke, the jukebox, a faccione, Giampy: U.MediaBusy). A call with no audio yet never rings.
-- Li squilli (Sfizi.lua): a friend pays and Er Paolo calls you with one of his voice notes, "da" the friend: none of
-- the limits above (he paid), only the good moment, CE.SQ_GAP after the last call, one at a time; it waits up to a
-- day (taken into my book as soon as a record brings it, so it rings even after his record lets it go). While a call
-- is on, my record says the phone is busy (pb): a friend is told so, and pays nothing.
-- Cost: one frame, built the first time, moving only while a call is on; a look once a minute (alone while the patto
-- plays, three in the morning, the auction house, the hour in a dungeon) and the events below; a walk over the
-- friends' last sfizi when a record comes.
local ADDON, ns = ...
local U, UI = ns.U, ns.UI
local H = UI.H
local CE = {}
ns.Cellulare = CE

CE.NAME = "Er Paolo"
CE.DIR = H.MEDIA .. "paolo\\"
CE.FACE = CE.DIR .. "paolo.tga"
CE.GAP = 45 * 60        -- between two calls
CE.DAY_MAX = 3          -- calls a day (the Rome day)
CE.RING = 1.6           -- ringing before he talks
CE.WAIT = 120           -- how long a call waits for a good moment
CE.SETTLE = 4           -- seconds after a loading screen
CE.TALK_MAX = 45        -- never longer than this on the screen
CE.TALK_NONE = 6        -- a test with no audio: the wave for this long

-- the calls. n: audio files in Media/paolo (id.ogg, then id2.ogg, id3.ogg...: one at random); s: their seconds;
-- every: at most once in so many seconds (a day if not said); once: once per character; wait: how long it waits
CE.CALLS = {
  bg_danno = { n = 1, s = { 19 }, wait = 900 },     -- the most damage of a whole battleground
  bg_cure = { n = 1, s = { 24 }, wait = 900 },      -- the most healing of a whole battleground
  bg_wsg = { n = 1, s = { 30 }, wait = 900 },       -- Warsong Gulch lost
  bg_ab = { n = 1, s = { 23 }, wait = 900 },        -- Arathi Basin lost
  pesca = { n = 1, s = { 15 } },                    -- ten minutes of fishing without a stop
  solo = { n = 1, s = { 18 } },                     -- half an hour alone while at least two of the patto are on
  wipe = { n = 1, s = { 23 }, wait = 300 },         -- the whole group dead in a dungeon
  dungeon_ora = { n = 1, s = { 17 }, wait = 600 },  -- more than an hour in the same dungeon
  alleanza = { n = 1, s = { 22 } },                 -- killed by an enemy player, out of battlegrounds
  pvp_basso = { n = 1, s = { 31 } },                -- the same, by one of a lower level than mine (instead of alleanza)
  pvp_tre = { n = 1, s = { 18 } },                  -- three enemy players killed out of battlegrounds, in a quarter of an hour
  boe = { n = 1, s = { 22 }, wait = 300 },          -- an epic that binds when equipped, looted
  asta_vendi = { n = 1, s = { 39 }, wait = 600 },   -- something sold at the auction house for more than 20 gold
  drink = { n = 1, s = { 27 } },                    -- tipsy, drunk or smashed
  scemo = { n = 1, s = { 20 } },                    -- a ridiculous death: a fall, drowned, killed by something far below
  duelli_persi = { n = 1, s = { 22 } },             -- three duels lost in a row
  cap_meta = { n = 1, s = { 18 } },                 -- at the cap and half the bar of experience: one and a half over
  solo_caso = { n = 1, s = { 13 }, every = 6 * 3600 }, -- playing alone, now and then at random (every five hours alone)
  -- the dings: a minute after the ding, to who dinged (CE.DINGS: whose is which)
  ding_nia = { n = 1, s = { 39 }, wait = 300 },
  ding_puma = { n = 1, s = { 38 }, wait = 300 },
  ding_barajin = { n = 1, s = { 25 }, wait = 300 },
  ding_giapponese = { n = 1, s = { 24 }, wait = 300 },
  ding_krokodyle = { n = 1, s = { 21 }, wait = 300 },
  ding_cortello = { n = 1, s = { 18 }, wait = 300 },
  ding_brillante = { n = 1, s = { 22 }, wait = 300 },
  ding_piromane = { n = 1, s = { 25 }, wait = 300 },
  ding_ghiacciolino = { n = 1, s = { 22 }, wait = 300 },
  ding_matto = { n = 1, s = { 18 }, wait = 300 },
  ding_mutanda = { n = 1, s = { 17 }, wait = 300 },
  ding_canaro = { n = 1, s = { 13 }, wait = 300 },
  -- ready, with no voice yet: they ring once their ogg is here and n is 1
  asta = { n = 0, s = {}, wait = 1800 },            -- twenty minutes at the auction house in an hour
  notte = { n = 0, s = {}, every = 20 * 3600 },     -- still playing between three and five in the morning
  viola = { n = 0, s = {}, once = true },           -- the first epic of your life
  zaino = { n = 0, s = {} },                        -- "Inventory is full" three times in a minute
  rotto = { n = 0, s = {} },                        -- most of what you wear broken
}
-- the character who dinged (lower case) and his call
CE.DINGS = { ["er nia"] = "ding_nia", ["re puma"] = "ding_puma", ["er barajin"] = "ding_barajin",
  ["er giapponese"] = "ding_giapponese", ["er krokodyle"] = "ding_krokodyle", ["er cortello"] = "ding_cortello",
  ["er brillante"] = "ding_brillante", ["er piromane"] = "ding_piromane", ["er ghiacciolino"] = "ding_ghiacciolino",
  ["er matto"] = "ding_matto", ["er mutanda"] = "ding_mutanda", ["er canaro"] = "ding_canaro" }
CE.DING_AFTER = 60      -- a minute after the ding
CE.LOST = { ["Warsong Gulch"] = "bg_wsg", ["Arathi Basin"] = "bg_ab" }
CE.DUNGEON_FOR = 3600   -- an hour in the same dungeon
CE.PVP_KILLS, CE.PVP_KILLS_IN = 3, 900
CE.DUELS_LOST = 3       -- duels lost in a row
CE.DUELS_FOR = 3600     -- the row breaks after an hour without a duel
CE.SOLO_CHANCE = 1 / 300 -- each minute played alone (out of any group): once in five hours
CE.CAP_HALF = 0.5       -- at the cap with this much of the bar
CE.AH_SOLD = 20 * 10000 -- one sale's price (the mail brings it less the house's 5%)
CE.AH_CUT = 0.95
CE.FISH_FOR = 600       -- fishing this long
CE.FISH_GAP = 150       -- a pause longer than this: fishing starts again
CE.SOLO_FOR = 1800      -- alone this long
CE.SOLO_FRIENDS = 2     -- with at least so many of the patto on
CE.AH_FOR = 1200        -- at the auction house this long
CE.AH_IN = 3600         -- in the last hour
CE.BAG_ERRORS, CE.BAG_IN = 3, 60
CE.BROKEN = 3           -- at least so many pieces broken, and at least half of what has a durability
CE.BG_MIN_PLAYERS = 10
CE.BG_MIN_SECONDS = 180

-- li squilli: Er Paolo's notes a friend can send (Sfizi.lua, 25 piotte), in Media/paolo/squilli (id.ogg); n: the
-- name in the list, s: its seconds. Only add at the end: a friend's addon knows the first ones of the list (ph)
CE.SQUILLI = {
  { id = "buonnatale", n = "Buon Natale", s = 17 },
  { id = "gpm", n = "GPM", s = 25 },
  { id = "meccaniche", n = "Meccaniche", s = 17 },
  { id = "paprika", n = "Paprika", s = 21 },
  { id = "pensieri", n = "Pensieri", s = 11 },
  { id = "ret", n = "Ret", s = 11 },
  { id = "67", n = "67", s = 18 },
  { id = "lambo", n = "Lambo", s = 23 },
  { id = "gassy", n = "Gassy", s = 15 },
  { id = "cipolla", n = "Cipolla", s = 41 },
}
CE.SQ_DIR = CE.DIR .. "squilli\\"
CE.SQ_FOR = 86400       -- a squillo rings within a day, or never
CE.SQ_GAP = 30          -- seconds after a call before a squillo

local function Now() return GetTime and GetTime() or 0 end

----------------------------------------------------------------------
-- the book: what rang and when (account-wide), and the switch (/patto paolo no)
----------------------------------------------------------------------
local function Today()
  local p = U.RomeParts(U.Now())
  return string.format("%04d-%02d-%02d", p.year or 0, p.month or 0, p.day or 0)
end
local function Book()
  if not ns.db then return nil end
  local b = ns.db.paolo
  if type(b) ~= "table" then b = {} ns.db.paolo = b end
  b.ev = type(b.ev) == "table" and b.ev or {}
  b.once = type(b.once) == "table" and b.once or {}
  local d = Today()
  if b.day ~= d then b.day, b.n = d, 0 end
  b.n = tonumber(b.n) or 0
  b.last = tonumber(b.last) or 0
  return b
end
function CE.On() return not (ns.db and ns.db.opts and ns.db.opts.paolo == false) end

-- may this call ring at all (now or a bit later)? and why not
function CE.Allowed(id)
  local c = CE.CALLS[id]
  if not c then return false, "nun esiste" end
  if not CE.On() then return false, "spento" end
  if (c.n or 0) < 1 then return false, "senza audio" end
  local b = Book()
  if not b then return false, "nun pronto" end
  local now = U.Now()
  if c.once and b.once[tostring(ns.me) .. ":" .. id] then return false, "già fatta" end
  if b.ev[id] and now - b.ev[id] < (c.every or 86400) then return false, "già oggi" end
  if b.n >= CE.DAY_MAX then return false, "troppe oggi" end
  if now - b.last < CE.GAP then return false, "troppo presto" end
  return true
end

----------------------------------------------------------------------
-- a good moment to ring
----------------------------------------------------------------------
local enteredAt = -100
local phone, call
local function Shown(name) local f = _G[name] return f and f.IsShown and f:IsShown() end
function CE.GoodMoment()
  if call then return false, "in chiamata" end
  if not ns.state then return false, "fori dar patto" end
  if Now() - enteredAt < CE.SETTLE then return false, "caricamento" end
  if UnitAffectingCombat and U.Plain(UnitAffectingCombat("player"), "boolean") then return false, "combattimento" end
  if InCombatLockdown and InCombatLockdown() then return false, "combattimento" end
  if U.InBattleground() then return false, "battleground" end
  if UnitIsAFK and U.Plain(UnitIsAFK("player"), "boolean") then return false, "afk" end
  if Shown("CinematicFrame") or Shown("MovieFrame") then return false, "cinematica" end
  if Shown("ErPattoQuaderno") then return false, "quaderno" end
  if U.MediaBusy and U.MediaBusy() then return false, "suona antro" end
  return true
end

----------------------------------------------------------------------
-- the phone
----------------------------------------------------------------------
local W, PH = 150, 252
local BARS, BAR_W, BAR_GAP, BAR_MAX = 13, 6, 2, 30
local SLIDE = 280

local function Home()
  local at = ns.db and ns.db.ui and ns.db.ui.phone
  if type(at) == "table" and at[1] and type(at[3]) == "number" and type(at[4]) == "number" then
    return at[1], at[2] or at[1], at[3], at[4]
  end
  return "BOTTOMRIGHT", "BOTTOMRIGHT", -110, 140
end
local function Place(f, dy)
  local p, rp, x, y = Home()
  f:ClearAllPoints()
  f:SetPoint(p, UIParent, rp, x, y - (dy or 0))
end

local function Build()
  local f = CreateFrame("Frame", "ErPattoCellulare", UIParent, "BackdropTemplate")
  f:SetSize(W, PH)
  f:SetFrameStrata("HIGH")
  f:SetClampedToScreen(true)
  f:SetMovable(true)
  f:EnableMouse(true)
  f:RegisterForDrag("LeftButton")
  f:SetScript("OnDragStart", function(self) if call and call.phase ~= "in" and call.phase ~= "out" then self:StartMoving() end end)
  f:SetScript("OnDragStop", function(self)
    self:StopMovingOrSizing()
    local p, _, rp, x, y = self:GetPoint()
    if ns.db and ns.db.ui and p then ns.db.ui.phone = { p, rp, x, y } end
  end)
  H.Chrome(f)
  f.top = f:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  f.top:SetPoint("TOP", 0, -16)
  f.face = f:CreateTexture(nil, "ARTWORK")
  f.face:SetSize(96, 96)
  f.face:SetPoint("TOP", 0, -34)
  f.face:SetTexture(CE.FACE)
  if f.face.SetMask then pcall(f.face.SetMask, f.face, "Interface\\CharacterFrame\\TempPortraitAlphaMask") end
  f.name = f:CreateFontString(nil, "OVERLAY", "GameFontNormal")
  f.name:SetPoint("TOP", f.face, "BOTTOM", 0, -8)
  f.name:SetText(CE.NAME)
  -- a squillo: the friend who sent it
  f.from = f:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  f.from:SetPoint("TOP", f.name, "BOTTOM", 0, -2)
  f.from:SetWidth(W - 24)
  if f.from.SetWordWrap then f.from:SetWordWrap(false) end
  -- the wave: the game's bar texture, bars growing up and down from a line
  f.bars = {}
  local left = -((BARS * BAR_W + (BARS - 1) * BAR_GAP) / 2) + BAR_W / 2
  for i = 1, BARS do
    local b = f:CreateTexture(nil, "ARTWORK")
    b:SetTexture("Interface\\TargetingFrame\\UI-StatusBar")
    b:SetVertexColor(0.1, 0.85, 0.2)
    b:SetSize(BAR_W, 2)
    b:SetPoint("CENTER", f, "TOP", left + (i - 1) * (BAR_W + BAR_GAP), -182)
    f.bars[i] = b
  end
  f.hang = H.Btn(f, "Attacca", 110, function() CE.PayHangUp() end)
  f.hang:SetPoint("BOTTOM", 0, 16)
  f.hang:SetScript("OnEnter", function(self)
    GameTooltip:SetOwner(self, "ANCHOR_TOP")
    GameTooltip:AddLine("Attaccà in faccia a " .. CE.NAME .. " costa " .. ((ns.Tombola and ns.Tombola.PAOLO) or 20) .. " piotte.", 1, 1, 1, true)
    GameTooltip:Show()
  end)
  f.hang:SetScript("OnLeave", function() GameTooltip:Hide() end)
  f.why = f:CreateFontString(nil, "OVERLAY", "GameFontRedSmall")
  f.why:SetPoint("BOTTOM", f.hang, "TOP", 0, 4)
  f.why:SetWidth(W - 24)
  f:SetScript("OnUpdate", function(self, el) CE.Tick(el) end)
  f:Hide()
  phone = f
  return f
end
function CE.Phone() return phone end
function CE.Call() return call end

local function Wave(t, on)
  for i, b in ipairs(phone.bars) do
    local h = 2
    if on then
      local a = math.abs(math.sin(t * 7.3 + i * 0.9) * math.sin(t * 3.1 + i * 1.7))
      local env = 0.55 + 0.45 * math.sin(t * 2.3 + i * 0.15)
      h = 2 + BAR_MAX * a * env
    end
    b:SetHeight(h)
  end
end
local function Clock(s)
  s = math.max(0, math.floor(s))
  return string.format("%d:%02d", math.floor(s / 60), s % 60)
end

-- the phone's life: up, ringing, talking, "Chiamata finita", down
function CE.Tick(el)
  if not (call and phone) then return end
  local t = Now() - call.at
  if call.phase == "in" then
    local p = math.min(1, t / 0.45)
    local e = 1 - (1 - p) ^ 3
    Place(phone, SLIDE * (1 - e))
    phone:SetAlpha(e)
    phone.face:SetAlpha(0.55 + 0.45 * math.abs(math.sin(t * 5)))
    if t >= CE.RING then CE.Answer() end
  elseif call.phase == "talk" then
    local talk = Now() - call.talkAt
    phone.top:SetText(Clock(talk))
    Wave(talk, true)
    local over = talk >= CE.TALK_MAX or (call.secs and talk >= call.secs)
    if not over and call.handle and C_Sound and C_Sound.IsPlaying and talk > 0.6 then
      local ok, playing = pcall(C_Sound.IsPlaying, call.handle)
      if ok and playing == false then over = true end
    end
    if over then CE.Finish() end
  elseif call.phase == "end" then
    if Now() - call.endAt >= 1.2 then call.phase = "out" call.outAt = Now() end
  elseif call.phase == "out" then
    local p = math.min(1, (Now() - call.outAt) / 0.35)
    Place(phone, SLIDE * p * p)
    phone:SetAlpha(1 - p)
    if p >= 1 then
      phone:Hide()
      Place(phone, 0)
      call = nil
      CE.Try()
    end
  end
end

-- the game's "sound in background": on while he talks (alt-tab doesn't cut him), then as it was
local BG_CVAR = "Sound_EnableSoundWhenGameIsInBG"
local function GetCV(k) local ok, v = pcall(C_CVar and C_CVar.GetCVar or GetCVar, k) return ok and v or nil end
local function SetCV(k, v) pcall(C_CVar and C_CVar.SetCVar or SetCVar, k, v) end
function CE.BackgroundOn()
  if not (GetCVar or C_CVar) then return end
  local was = GetCV(BG_CVAR)
  if was == nil or tostring(was) == "1" then return end
  if ns.db then ns.db.paoloBG = tostring(was) end
  SetCV(BG_CVAR, "1")
end
function CE.BackgroundBack()
  local was = ns.db and ns.db.paoloBG
  if was == nil then return end
  SetCV(BG_CVAR, was)
  ns.db.paoloBG = nil
end

-- he picks up: his voice, and the wave while it plays
function CE.Answer()
  if not call or call.phase ~= "in" then return end
  call.phase = "talk"
  call.talkAt = Now()
  phone:SetAlpha(1)
  phone.face:SetAlpha(1)
  Place(phone, 0)
  if call.file and PlaySoundFile then
    local ok, will, handle = pcall(PlaySoundFile, call.file, "Master")
    if ok and will then
      call.handle = handle
      CE.BackgroundOn()
    elseif call.test then
      call.file = nil
    else
      -- the file isn't there: the call never happened, it doesn't count
      local b = Book()
      if b and call.counted then b.n = math.max(0, b.n - 1) b.ev[call.id] = call.prevEv b.last = call.prevLast end
      if U.Log then U.Log("Paolo", "manca l'audio", call.file) end
      call.secs = 0
    end
  end
  if not call.file then call.secs = CE.TALK_NONE end
  if U.Busy then U.Busy((call.secs or 12) + 1) call.busy = U.mediaUntil end
end
-- the phone busy till then, in my record (pb); 0: free again
function CE.SetBusy(at)
  if not ns.state or ns.alt or not ns.recordGuid or not ns.P then return end
  local rec = ns.MyRecord and ns.MyRecord()
  if rec and rec.pb ~= at then ns.P.UpdateSelf(ns.state, ns.recordGuid, { pb = at }, "sfide") end
end
local lastEnd = -1000
function CE.Finish()
  if not call or call.phase ~= "talk" then return end
  lastEnd = Now()
  -- hung up before its end: free at once
  local rec = not call.test and ns.MyRecord and ns.MyRecord()
  if rec and (tonumber(rec.pb) or 0) > U.Now() + 2 then CE.SetBusy(0) end
  -- his voice is over: the addon's other sounds may play (unless one started meanwhile)
  if call.busy and U.mediaUntil == call.busy then U.mediaUntil = Now() end
  call.phase = "end"
  call.endAt = Now()
  CE.BackgroundBack()
  phone.why:SetText("")
  phone.top:SetText("Chiamata finita")
  Wave(0, false)
end
-- "Attacca": the piotte first (a test of the capo's is free); not enough, a red line on the phone and he goes on
function CE.PayHangUp()
  if not call or call.phase == "end" or call.phase == "out" then return false end
  if not call.test then
    local ok, why = false, "Er Botteghino nun c'è."
    if ns.Tombola and ns.Tombola.PayPaolo then ok, why = ns.Tombola.PayPaolo() end
    if not ok then phone.why:SetText(why or "") return false end
  end
  CE.HangUp()
  return true
end
function CE.HangUp()
  if not call then return end
  if call.handle and StopSound then pcall(StopSound, call.handle) end
  if call.phase == "in" then call.phase = "talk" call.talkAt = Now() end
  CE.Finish()
end

-- ring now: id (a call of CE.CALLS) or nil (a test with no voice); test: not counted, rings whatever the limits;
-- sq: a squillo (its note and who sent it), never counted
local function Ring(id, test, sq)
  local c = id and CE.CALLS[id]
  local file, secs
  if c and (c.n or 0) > 0 then
    local k = math.random(c.n)
    file = CE.DIR .. id .. (k > 1 and tostring(k) or "") .. ".ogg"
    secs = c.s and c.s[k]
  end
  local note = sq and CE.Squillo(sq.n)
  if note then file, secs = CE.SQ_DIR .. note.id .. ".ogg", note.s end
  local f = phone or Build()
  call = { id = id, file = file, secs = secs, test = test, sq = sq, at = Now(), phase = "in" }
  local by = sq and ns.state and ns.state.members[sq.g]
  f.from:SetText(by and ("da " .. H.Colored(by)) or "")
  if not test and c then
    local b = Book()
    call.counted, call.prevEv, call.prevLast = true, b.ev[id], b.last
    b.n = b.n + 1
    b.last = U.Now()
    b.ev[id] = U.Now()
    if c.once then b.once[tostring(ns.me) .. ":" .. id] = U.Now() end
  end
  -- my record says the phone is busy till he's done (a friend can't send a squillo on top of it); not a test
  if not test then CE.SetBusy(U.Now() + CE.RING + (secs or CE.TALK_MAX) + 1) end
  f.top:SetText("Chiamata in arrivo")
  Wave(0, false)
  Place(f, SLIDE)
  f.why:SetText("")
  f:SetAlpha(0)
  f:Show()
  return true
end

----------------------------------------------------------------------
-- calls waiting for a good moment: one at a time (the first one keeps its place)
----------------------------------------------------------------------
local pending, waiter
local function Watch()
  if waiter or not (C_Timer and C_Timer.NewTicker) then return end
  waiter = C_Timer.NewTicker(1, function() CE.Try() end)
end
local function Unwatch() if waiter then waiter:Cancel() waiter = nil end end

----------------------------------------------------------------------
-- li squilli waiting for me: my book (account-wide: ns.db.paoloSq), q the ones to ring, done the ones rung
----------------------------------------------------------------------
-- the note, and its place in the list
function CE.Squillo(id)
  for i, x in ipairs(CE.SQUILLI) do if x.id == id then return x, i end end
  return nil
end
local function SqBook()
  if not ns.db then return nil end
  local b = ns.db.paoloSq
  if type(b) ~= "table" then b = {} ns.db.paoloSq = b end
  b.q = type(b.q) == "table" and b.q or {}
  b.done = type(b.done) == "table" and b.done or {}
  return b
end
function CE.SqBook() return SqBook() end
-- the first one that can ring (a note this addon doesn't know waits: the next version has it)
local function NextSquillo()
  local b = SqBook()
  if not b or not CE.On() then return nil end
  for _, x in ipairs(b.q) do if CE.Squillo(x.n) then return x end end
  return nil
end
-- what the friends' records say was paid for me, into my book
function CE.TakeSquilli()
  local st = ns.state
  local b = SqBook()
  if not (st and b and ns.recordGuid) then return end
  local now = U.Now()
  for k, at in pairs(b.done) do if type(at) ~= "number" or now - at > 2 * CE.SQ_FOR then b.done[k] = nil end end
  local keep, queued = {}, {}
  for _, x in ipairs(b.q) do
    if type(x) == "table" and x.key and now - (tonumber(x.at) or 0) < CE.SQ_FOR and not b.done[x.key] then keep[#keep + 1] = x queued[x.key] = true end
  end
  for g, m in pairs(st.members) do
    if g ~= ns.recordGuid and type(m.sz) == "table" then
      for _, x in ipairs(m.sz) do
        local at = type(x) == "table" and tonumber(x.at)
        if at and x.k == "sq" and x.o == ns.recordGuid and type(x.n) == "string" and now - at < CE.SQ_FOR and at - now < 300 then
          local key = tostring(g) .. ":" .. at
          if not b.done[key] and not queued[key] then
            keep[#keep + 1] = { key = key, g = g, at = at, n = x.n }
            queued[key] = true
          end
        end
      end
    end
  end
  table.sort(keep, function(x, y) if x.at ~= y.at then return x.at < y.at end return x.key < y.key end)
  while #keep > 20 do table.remove(keep, 1) end
  b.q = keep
  if NextSquillo() then CE.Try() end
end
-- a squillo now: out of the book, never again; test: the capo's, from the Botteghino in test mode
function CE.RingSquillo(x, test)
  if not test then
    local b = SqBook()
    if b then
      for i, y in ipairs(b.q) do if y.key == x.key then table.remove(b.q, i) break end end
      b.done[x.key] = U.Now()
    end
  end
  return Ring(nil, test, x)
end

function CE.Try()
  if pending and Now() - pending.at > pending.wait then pending = nil end
  local sq = NextSquillo()
  if not pending and not sq then Unwatch() return false end
  if not CE.GoodMoment() then Watch() return false end
  if pending then
    local id = pending.id
    pending = nil
    if not sq then Unwatch() end
    -- the limits again: something else may have rung meanwhile
    if CE.Allowed(id) then return Ring(id, false) end
    if not sq then return false end
  end
  -- li squilli: not right after another call
  if Now() - lastEnd < CE.SQ_GAP then Watch() return false end
  return CE.RingSquillo(sq)
end

-- something happened: Er Paolo will call, if he may and when it's a good moment
function CE.Event(id)
  if call then return false, "in chiamata" end
  if pending then return false, "n'antra aspetta" end
  local ok, why = CE.Allowed(id)
  if not ok then return false, why end
  pending = { id = id, at = Now(), wait = CE.CALLS[id].wait or CE.WAIT }
  CE.Try()
  return true
end
function CE.Pending() return pending and pending.id end
-- my record says if Er Paolo can call me for a friend: how many notes my phone knows, plus one; 0 switched off
function CE.SyncPhone()
  if not ns.state or ns.alt or not ns.recordGuid or not ns.P then return end
  local rec = ns.MyRecord and ns.MyRecord()
  if not rec then return end
  local want = CE.On() and (#CE.SQUILLI + 1) or 0
  if rec.ph ~= want then ns.P.UpdateSelf(ns.state, ns.recordGuid, { ph = want }, "sfide") end
end
function CE.Waiting() return waiter ~= nil end
-- nothing waiting any more (the phone switched off)
function CE.Clear() pending = nil Unwatch() end

-- /patto paolo [chiamata]: a call now, to hear it (not counted); "no"/"sì": the phone off/on
function CE.Command(arg)
  arg = tostring(arg or ""):gsub("^%s+", ""):gsub("%s+$", ""):lower()
  if arg == "no" or arg == "off" then
    ns.db.opts.paolo = false
    CE.Clear()
    CE.SyncPhone()
    U.Say(CE.NAME .. " nun te chiama più, manco pe' li squilli de l'amichi. /patto paolo sì pe' riaccenne.")
    return
  end
  if arg == "sì" or arg == "si" or arg == "on" then
    ns.db.opts.paolo = nil
    CE.SyncPhone()
    U.Say(CE.NAME .. " te pò richiamà.")
    CE.Try()
    return
  end
  if not (ns.IsCapo and ns.IsCapo()) then
    U.Say(CE.NAME .. " nun se chiama: è lui che chiama te. /patto paolo no pe' nun sentillo più.")
    return
  end
  if call then U.Say(CE.NAME .. " sta già a parlà.") return end
  local id = arg ~= "" and arg or nil
  -- a squillo's note, as a friend would send it (from me)
  if id and not CE.CALLS[id] and CE.Squillo(id) then
    CE.RingSquillo({ key = "prova:" .. U.Now(), g = ns.recordGuid, at = U.Now(), n = id }, true)
    return
  end
  if id and not CE.CALLS[id] then
    local names = {}
    for k in pairs(CE.CALLS) do names[#names + 1] = k end
    table.sort(names)
    local notes = {}
    for _, x in ipairs(CE.SQUILLI) do notes[#notes + 1] = x.id end
    U.Say("le chiamate: " .. table.concat(names, ", ") .. "." .. (#notes > 0 and (" Li squilli: " .. table.concat(notes, ", ") .. ".") or ""))
    return
  end
  if not id then
    local with = {}
    for k, c in pairs(CE.CALLS) do if (c.n or 0) > 0 then with[#with + 1] = k end end
    table.sort(with)
    if #with > 0 then id = with[math.random(#with)] end
  end
  Ring(id, true)
end

----------------------------------------------------------------------
-- what makes him call
----------------------------------------------------------------------
local function InInstance()
  if not IsInInstance then return nil end
  local ok, inside, kind = pcall(IsInInstance)
  if not ok or U.IsSecret(kind) then return nil end
  return inside == true and kind or nil
end
local function Num(v) return U.Plain(v, "number") end

-- the battleground's table at the end: who did the most damage and healing of all
local scoresLogged = false
function CE.Scores()
  local n = GetNumBattlefieldScores and Num(GetNumBattlefieldScores()) or 0
  local rows = {}
  for i = 1, n do
    local name, dmg, heal
    if C_PvP and C_PvP.GetScoreInfo then
      local ok, info = pcall(C_PvP.GetScoreInfo, i)
      if ok and type(info) == "table" then name, dmg, heal = U.Plain(info.name, "string"), Num(info.damageDone), Num(info.healingDone) end
    end
    if not name and GetBattlefieldScore then
      local r = { pcall(GetBattlefieldScore, i) }
      if r[1] then
        name = U.Plain(r[2], "string")
        -- the class token is the 9th value in the new clients, the 10th in the classic ones; damage and healing follow
        for k = 10, 12 do
          local tok = U.Plain(r[k], "string")
          if tok and RAID_CLASS_COLORS and RAID_CLASS_COLORS[tok] then dmg, heal = Num(r[k + 1]), Num(r[k + 2]) break end
        end
      end
    end
    if name then rows[#rows + 1] = { n = U.Short(name), d = dmg, h = heal } end
  end
  if not scoresLogged and #rows > 0 and U.Log then
    scoresLogged = true
    U.Log("Paolo", "classifica bg", #rows, "righe, danno", tostring(rows[1].d), "cure", tostring(rows[1].h))
  end
  return rows
end
-- the top of a column: true when I'm alone at the top (and above zero)
function CE.TopOf(rows, key, myName)
  if #rows < CE.BG_MIN_PLAYERS then return false end
  local mine, best = nil, 0
  for _, r in ipairs(rows) do
    local v = r[key]
    if v == nil then return false end
    if r.n == myName then mine = v elseif v > best then best = v end
  end
  return mine ~= nil and mine > 0 and mine > best
end
-- one call for a battleground: the most damage, else the most healing, else the one lost (the first he may make)
local function ReadBattleground(lost, again)
  local me = U.Short(ns.myName or "")
  local rows = CE.Scores()
  if #rows == 0 and not again and C_Timer then
    if RequestBattlefieldScoreData then pcall(RequestBattlefieldScoreData) end
    C_Timer.After(3, function() pcall(ReadBattleground, lost, true) end)
    return
  end
  if not CE.meLogged and #rows > 0 and U.Log then
    CE.meLogged = true
    local found = false
    for _, r in ipairs(rows) do if r.n == me then found = true end end
    U.Log("Paolo", "classifica bg: io (" .. me .. ")", found and "ce sto" or "nun ce sto", "prima riga", rows[1].n)
  end
  local dmg, heal = CE.TopOf(rows, "d", me), CE.TopOf(rows, "h", me)
  if dmg and CE.Event("bg_danno") then return end
  if heal and CE.Event("bg_cure") then return end
  if lost then CE.Event(lost) end
end
-- which battleground: its name as the client writes it
local function BattlegroundName()
  if GetInstanceInfo then
    local ok, name = pcall(GetInstanceInfo)
    name = ok and U.Plain(name, "string")
    if name and name ~= "" then return name end
  end
  return GetRealZoneText and U.Plain(GetRealZoneText(), "string") or nil
end
ns.On("J_BG", function(won, secs)
  if (tonumber(secs) or 0) < CE.BG_MIN_SECONDS then return end
  local lost = not won and CE.LOST[BattlegroundName() or ""] or nil
  if RequestBattlefieldScoreData then pcall(RequestBattlefieldScoreData) end
  if C_Timer then C_Timer.After(1.5, function() pcall(ReadBattleground, lost) end) else pcall(ReadBattleground, lost) end
end)

-- fishing: catches less than FISH_GAP apart are the same fishing
local fishFrom, fishLast = nil, 0
ns.On("J_Fish", function()
  local now = U.Now()
  if not fishFrom or now - fishLast > CE.FISH_GAP then fishFrom = now end
  fishLast = now
  if now - fishFrom >= CE.FISH_FOR then
    fishFrom = nil
    CE.Event("pesca")
  end
end)

-- deaths: a stupid one; killed by an enemy player out of the battlegrounds (in them the deaths aren't told)
ns.On("MyDeath", function(kind, killer, kLv)
  if kind == "cascato" or kind == "affogato" or kind == "pischello" then CE.Event("scemo") return end
  if kind == "pvp" and not U.InBattleground() then
    -- killed by one below me: his own call (its day already used: the usual one)
    local me = U.Plain(UnitLevel and UnitLevel("player"), "number")
    kLv = U.Plain(kLv, "number")
    if me and kLv and kLv > 0 and kLv < me and CE.Event("pvp_basso") then return end
    CE.Event("alleanza")
  end
end)
-- enemy players killed out of the battlegrounds: three in a quarter of an hour
local worldKills = {}
ns.On("MyWorldKills", function(n)
  local now = U.Now()
  local keep = {}
  for _, t in ipairs(worldKills) do if now - t < CE.PVP_KILLS_IN then keep[#keep + 1] = t end end
  for _ = 1, math.min(10, math.max(1, tonumber(n) or 1)) do keep[#keep + 1] = now end
  worldKills = keep
  if #keep >= CE.PVP_KILLS then worldKills = {} CE.Event("pvp_tre") end
end)
-- an epic that binds when equipped: what the game knows of it may come a moment later
local function BoE(link, tries)
  if not (GetItemInfo and link) then return end
  local ok, name, _, q, _, _, _, _, _, slot, _, _, _, _, bind = pcall(GetItemInfo, link)
  if not ok or not name then
    if (tries or 0) < 3 and C_Timer then C_Timer.After(1, function() BoE(link, (tries or 0) + 1) end) end
    return
  end
  q, bind, slot = U.Plain(q, "number"), U.Plain(bind, "number"), U.Plain(slot, "string")
  if q and q >= 4 and bind == 2 and slot and slot ~= "" then CE.Event("boe") end
end
ns.On("J_Item", function(id, q, count, kind, link)
  if kind == "loot" and q and q >= 4 then BoE(link or id, 0) end
end)
-- an auction sold for more than 20 gold (the money of the mail, when taken)
ns.On("AuctionSold", function(gross)
  if (tonumber(gross) or 0) / CE.AH_CUT > CE.AH_SOLD then CE.Event("asta_vendi") end
end)
-- duels: three lost in a row (a win, or an hour without duels, starts the row again)
local lostRow, lostAt = 0, 0
ns.On("J_Duel", function(name, won)
  local now = U.Now()
  if won or now - lostAt > CE.DUELS_FOR then lostRow = 0 end
  if won then return end
  lostRow, lostAt = lostRow + 1, now
  if lostRow >= CE.DUELS_LOST then lostRow = 0 CE.Event("duelli_persi") end
end)
-- at the cap with half the bar: a level and a half where the patto says one (cap 40: 40 and a half)
function CE.CheckCap()
  if ns.alt or not (ns.state and ns.MyStatus and UnitLevel and UnitXP and UnitXPMax) then return end
  local st = ns.MyStatus()
  if not st or not st.started or st.lifted or not st.cap then return end
  local lv, xp, mx = U.Plain(UnitLevel("player"), "number"), U.Plain(UnitXP("player"), "number"), U.Plain(UnitXPMax("player"), "number")
  if lv and xp and mx and mx > 0 and lv == st.cap and xp / mx >= CE.CAP_HALF then CE.Event("cap_meta") end
end
-- alone (out of any group), now and then at random
function CE.CheckAloneRandom()
  if not ns.state or InInstance() == "pvp" then return end
  if (IsInGroup and U.Plain(IsInGroup(), "boolean")) or (UnitIsAFK and U.Plain(UnitIsAFK("player"), "boolean")) then return end
  if math.random() < CE.SOLO_CHANCE then CE.Event("solo_caso") end
end

-- the ding: a minute later, if he has a call
ns.On("MyDing", function()
  local id = CE.DINGS[string.lower(U.Short(ns.myName or "") or "")]
  if not id then return end
  if C_Timer then C_Timer.After(CE.DING_AFTER, function() CE.Event(id) end) else CE.Event(id) end
end)
-- more than an hour in the same dungeon (once a run). Out and back in the same one within CE.DUNGEON_BACK (a wipe,
-- the run back as a ghost) is still the same run
CE.DUNGEON_BACK = 900
local dungeon
function CE.Dungeon() return dungeon end
function CE.EnteredWorld()
  local kind = InInstance()
  local now = U.Now()
  if kind == "party" then
    local name = GetInstanceInfo and U.Plain((GetInstanceInfo()), "string") or "?"
    if not (dungeon and dungeon.name == name and (not dungeon.left or now - dungeon.left <= CE.DUNGEON_BACK)) then
      dungeon = { name = name, at = now }
    end
    dungeon.left = nil
  elseif dungeon and not dungeon.left then
    dungeon.left = now
  end
end
function CE.CheckDungeon()
  if not dungeon or dungeon.left or dungeon.called or InInstance() ~= "party" then return end
  if U.Now() - dungeon.at >= CE.DUNGEON_FOR then
    dungeon.called = true
    CE.Event("dungeon_ora")
  end
end

ns.On("MyWipe", function()
  local kind = InInstance()
  if kind == "party" or kind == "raid" then CE.Event("wipe") end
end)
ns.On("FirstEpic", function() CE.Event("viola") end)

-- the auction house: the minutes it was open, in the last hour
local ahOpen, ahPast = nil, {}
local function AhMinutes()
  local now, sum, keep = U.Now(), 0, {}
  for _, x in ipairs(ahPast) do
    if now - x[2] < CE.AH_IN then keep[#keep + 1] = x sum = sum + (x[2] - math.max(x[1], now - CE.AH_IN)) end
  end
  ahPast = keep
  if ahOpen then sum = sum + (now - math.max(ahOpen, now - CE.AH_IN)) end
  return sum
end
function CE.CheckAuction()
  if AhMinutes() >= CE.AH_FOR then
    ahPast, ahOpen = {}, ahOpen and U.Now() or nil
    CE.Event("asta")
  end
end

-- alone while the patto plays: not in a group with any of them, at least two of them on
local soloFrom
function CE.CheckAlone()
  local st = ns.state
  if not st or not ns.C or InInstance() == "pvp" or (UnitIsAFK and U.Plain(UnitIsAFK("player"), "boolean")) then soloFrom = nil return end
  local grouped = (ns.T and ns.T.GroupedWithPatto and ns.T.GroupedWithPatto())
    or (IsInGroup and U.Plain(IsInGroup(), "boolean"))
  local on = 0
  local mine = st.members[ns.recordGuid]
  for g, r in pairs(st.members) do
    if g ~= ns.recordGuid and ns.C.IsOnline(g) and not (ns.Tombola and ns.Tombola.SameAccount and mine and ns.Tombola.SameAccount(r, mine)) then
      on = on + 1
    end
  end
  if grouped or on < CE.SOLO_FRIENDS then soloFrom = nil return end
  soloFrom = soloFrom or U.Now()
  if U.Now() - soloFrom >= CE.SOLO_FOR then
    soloFrom = nil
    CE.Event("solo")
  end
end

-- three in the morning, in Rome
function CE.CheckNight()
  local p = U.RomeParts(U.Now())
  if p.hour >= 3 and p.hour < 5 and not (UnitIsAFK and U.Plain(UnitIsAFK("player"), "boolean")) then CE.Event("notte") end
end

-- "Inventory is full" again and again; most of what you wear broken
local bagErrors = {}
local function BagFull()
  local now = U.Now()
  local keep = {}
  for _, t in ipairs(bagErrors) do if now - t < CE.BAG_IN then keep[#keep + 1] = t end end
  keep[#keep + 1] = now
  bagErrors = keep
  if #keep >= CE.BAG_ERRORS then bagErrors = {} CE.Event("zaino") end
end
function CE.CheckBroken()
  if not GetInventoryItemDurability then return end
  local with, broken = 0, 0
  for slot = 1, 19 do
    local ok, cur, mx = pcall(GetInventoryItemDurability, slot)
    cur, mx = ok and Num(cur), ok and Num(mx)
    if mx and mx > 0 then
      with = with + 1
      if cur == 0 then broken = broken + 1 end
    end
  end
  if broken >= CE.BROKEN and broken * 2 >= with then CE.Event("rotto") end
end

-- drunk: the game's own lines ("You feel tipsy", "drunk", "completely smashed")
function CE.Drunk(msg)
  if type(msg) ~= "string" then return false end
  for _, k in ipairs({ "DRUNK_MESSAGE_SELF2", "DRUNK_MESSAGE_SELF3", "DRUNK_MESSAGE_SELF4" }) do
    local g = _G[k]
    if type(g) == "string" and g ~= "" and msg == g then return true end
  end
  local m = msg:lower()
  return m:find("^you feel tipsy") ~= nil or m:find("^you feel drunk") ~= nil or m:find("^you feel completely smashed") ~= nil
end

local ev = CreateFrame("Frame")
for _, e in ipairs({ "PLAYER_ENTERING_WORLD", "PLAYER_REGEN_ENABLED", "UI_ERROR_MESSAGE", "UPDATE_INVENTORY_DURABILITY",
  "AUCTION_HOUSE_SHOW", "AUCTION_HOUSE_CLOSED", "CHAT_MSG_SYSTEM", "PLAYER_XP_UPDATE" }) do
  pcall(ev.RegisterEvent, ev, e)
end
ev:SetScript("OnEvent", function(_, e, a, b)
  if e == "PLAYER_ENTERING_WORLD" then
    enteredAt = Now()
    -- the game closed while he talked: the sound in background back as it was
    if not call then pcall(CE.BackgroundBack) end
    pcall(CE.EnteredWorld)
    if pending or NextSquillo() then Watch() end
  elseif e == "PLAYER_REGEN_ENABLED" then
    if pending or NextSquillo() then Watch() end
  elseif e == "UI_ERROR_MESSAGE" then
    local msg = U.Plain(b, "string") or U.Plain(a, "string")
    if msg and (msg == ERR_INV_FULL or msg == "Inventory is full.") then BagFull() end
  elseif e == "UPDATE_INVENTORY_DURABILITY" then
    pcall(CE.CheckBroken)
  elseif e == "AUCTION_HOUSE_SHOW" then
    ahOpen = ahOpen or U.Now()
  elseif e == "AUCTION_HOUSE_CLOSED" then
    if ahOpen then ahPast[#ahPast + 1] = { ahOpen, U.Now() } ahOpen = nil end
  elseif e == "PLAYER_XP_UPDATE" then
    if a == nil or a == "player" then pcall(CE.CheckCap) end
  elseif e == "CHAT_MSG_SYSTEM" then
    if CE.Drunk(U.Plain(a, "string")) then CE.Event("drink") end
  end
end)
-- li squilli: a friend's record came (or mine at the start); my record says the phone is on
ns.On("MemberUpdated", function() pcall(CE.TakeSquilli) end)
ns.On("Login", function() pcall(CE.SyncPhone) pcall(CE.TakeSquilli) end)
if C_Timer and C_Timer.NewTicker then
  C_Timer.NewTicker(60, function()
    if not ns.state then return end
    pcall(CE.SyncPhone)
    pcall(CE.CheckAlone)
    pcall(CE.CheckNight)
    pcall(CE.CheckAuction)
    pcall(CE.CheckDungeon)
    pcall(CE.CheckAloneRandom)
  end)
end
