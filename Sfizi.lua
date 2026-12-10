-- Er Patto: li sfizi, what the rich spend their piotte on (Botteghino, the "Sfizi" page):
--   Er jukebox (50): a song for everybody in the patto who's playing; one every ten minutes in the whole patto
--   Er cartellone (100): a line of yours in big letters at the top of the Baretto and of everybody's screen, for a
--     day; a newer one covers it, but not in its first hour, and costs 10 more than the one it covers (100 again
--     when none is up)
--   Er paparazzo (100): a member and one of his numbers (Classifiche, Chicche) in a section of the Baretto for a day;
--     one at a time
--   Er padrone (150): for a day, every friend near him says out loud (/say), in capitals, that he's his slave, once
--     a minute; one at a time
-- A purchase goes in the buyer's record (sz, with the urgent pieces); everybody puts all of them in the same order,
-- by time: one that came while the place was taken (two bought at the same moment) doesn't count, and its buyer
-- gets the piotte back. Cost: a walk over everybody's last purchases (8 each at most) when the Baretto or the page
-- refreshes and when a friend's record comes; a song is a file played once.
local ADDON, ns = ...
local U, M, P, C, T, UI = ns.U, ns.M, ns.P, ns.C, ns.T, ns.UI
local H = UI.H
local SZ = {}
ns.Sfizi = SZ

local GREY, GOLD = "|cff9d9d9d", "|cffffd100"
SZ.PRICE = { jb = 50, cb = 100, pz = 100, pd = 150 }
-- er cartellone: 100 when none is up; covering one costs 10 more than it did
SZ.CB_BASE, SZ.CB_STEP = 100, 10
-- how long the place stays taken (the next one waits), and how long it shows
SZ.HOLD = { jb = 600, cb = 3600, pz = 86400, pd = 86400 }
SZ.LASTS = { cb = 86400, pz = 86400, pd = 86400 }
SZ.KINDS = { "jb", "cb", "pz", "pd" }
SZ.CB_LETTERS = 60
-- a song older than this when it gets here isn't played (who comes in later doesn't hear it)
SZ.FRESH = 90

local function TB() return ns.Tombola end
local function Now() return U.Now() end
local function Short(m) return U.Short(m and m.name) end
local function Colored(m) return H.Colored(m) end
local function Members() return ns.state and ns.state.members or {} end
local function Left(sec)
  sec = math.max(0, sec)
  if sec >= 3600 then return math.floor(sec / 3600 + 0.5) .. " h" end
  return math.max(1, math.ceil(sec / 60)) .. " min"
end

----------------------------------------------------------------------
-- the songs: the patto's own sounds, and everybody's ding
----------------------------------------------------------------------
SZ.BASE_SONGS = {
  { id = "corona", n = "Corona", f = "faccioni\\corona20.ogg", s = 20 },
  { id = "pupo", n = "Er burattino", f = "pupo\\fili.ogg", s = 10 },
  { id = "dipiu", n = "DI PIÙ", f = "duello\\dipiu.ogg", s = 8 },
  { id = "vinto", n = "Er duello vinto", f = "duello\\vinto.ogg", s = 7 },
  { id = "k1", n = "Karaoke 1", f = "karaoke\\k1_100.ogg", s = 7 },
  { id = "k2", n = "Karaoke 2", f = "karaoke\\k2_100.ogg", s = 8 },
  { id = "k3", n = "Karaoke 3", f = "karaoke\\k3_100.ogg", s = 7 },
  { id = "k4", n = "Karaoke 4", f = "karaoke\\k4_100.ogg", s = 23 },
  { id = "ding", n = "Er ding", f = "livello\\ding.ogg", s = 6 },
  { id = "cerbero", n = "Er Giampy", f = "giampy\\cerbero.ogg", s = 4 },
}
-- seconds of each ding clip's sound
SZ.DING_SECONDS = { becchino = 6, cortello = 6, ghiacciolino = 6, giapponese = 14, giapponesebis = 10, gnomo = 7, martellone = 6, matto = 6,
  mutanda = 8, nia = 6, piromane = 6, puma = 15, pumaprimo = 6 }
local songs
function SZ.Songs()
  if songs then return songs end
  songs = {}
  for _, x in ipairs(SZ.BASE_SONGS) do songs[#songs + 1] = x end
  local clips = ns.News and ns.News.DING_CLIPS or {}
  local names = {}
  for name in pairs(clips) do names[#names + 1] = name end
  table.sort(names)
  for _, name in ipairs(names) do
    local c = clips[name]
    local list = (type(c) == "table" and type(c[1]) == "table") and c or (type(c) == "table" and { c } or {})
    for i, clip in ipairs(list) do
      if clip.file then
        songs[#songs + 1] = { id = "d:" .. clip.file, n = "Er ding de " .. name .. (#list > 1 and (" (" .. i .. ")") or ""),
          f = "livello\\" .. clip.file .. ".ogg", s = SZ.DING_SECONDS[clip.file] or 8 }
      end
    end
  end
  return songs
end
function SZ.Song(id)
  for _, x in ipairs(SZ.Songs()) do if x.id == id then return x end end
  return nil
end
function SZ.SongName(id)
  local x = SZ.Song(id)
  return x and ("«" .. x.n .. "»") or "'na canzone"
end
local function PlayFile(song)
  if song and PlaySoundFile then pcall(PlaySoundFile, H.MEDIA .. song.f, "Master") end
  if song then U.Busy((song.s or 10) + 1) end
end

----------------------------------------------------------------------
-- everybody's purchases, in order
----------------------------------------------------------------------
local testSz = {} -- test mode: on my screen only, nothing paid, nothing sent
local function Entries(kind)
  local out = {}
  for g, m in pairs(Members()) do
    for _, x in ipairs(type(m.sz) == "table" and m.sz or {}) do
      local at = tonumber(x.at)
      if x.k == kind and at then out[#out + 1] = { g = g, x = x, at = at } end
    end
  end
  for _, x in ipairs(testSz) do if x.k == kind then out[#out + 1] = { g = ns.recordGuid or "?", x = x, at = x.at, test = true } end end
  table.sort(out, function(a, b) if a.at ~= b.at then return a.at < b.at end return tostring(a.g) < tostring(b.g) end)
  return out
end
-- er cartellone's price after the one up at that moment (nil: none up)
local function CbPrice(cur, at)
  if not cur or at >= cur.at + SZ.LASTS.cb then return SZ.CB_BASE end
  return math.max(SZ.CB_BASE, tonumber(cur.x.p) or SZ.CB_BASE) + SZ.CB_STEP
end
-- the ones that took the place, in order, and the ones that came while it was taken (or, a cartellone, paid less
-- than it cost then: bought at the same moment as another)
function SZ.Chain(kind)
  local ok, bad, cur = {}, {}, nil
  for _, e in ipairs(Entries(kind)) do
    local free = not cur or e.at >= cur.at + SZ.HOLD[kind]
    if free and kind == "cb" and e.x.p and (tonumber(e.x.p) or 0) < CbPrice(cur, e.at) then free = false end
    if free then cur = e ok[#ok + 1] = e else bad[#bad + 1] = e end
  end
  return ok, bad
end
-- the one showing now (the jukebox: the song playing); nil: none
function SZ.Active(kind)
  local ok = SZ.Chain(kind)
  local cur = ok[#ok]
  if not cur then return nil end
  local lasts = kind == "jb" and ((SZ.Song(cur.x.s) or {}).s or 10) or SZ.LASTS[kind]
  if Now() < cur.at + lasts then return cur end
  return nil
end
-- when the place is free again, and who has it (nil: it's free)
function SZ.FreeAt(kind)
  local ok = SZ.Chain(kind)
  local cur = ok[#ok]
  if cur and Now() < cur.at + SZ.HOLD[kind] then return cur.at + SZ.HOLD[kind], cur end
  return nil
end

-- what it costs now
function SZ.Price(kind)
  if kind == "cb" then return CbPrice(SZ.Active("cb"), Now()) end
  return SZ.PRICE[kind]
end

-- paid: in my book (the scontrini) and in my record for everybody
local function Pay(kind, x, o)
  local tb = TB()
  local p = SZ.Price(kind)
  if kind == "cb" then x.p = p end
  if tb.Testing() then testSz[#testSz + 1] = x return x end
  local b = tb.Book()
  b.spent = b.spent + p
  b.sz = type(b.sz) == "table" and b.sz or {}
  table.insert(b.sz, 1, { at = x.at, k = kind, p = p, o = o })
  while #b.sz > 40 do table.remove(b.sz) end
  -- my last ones: the jukebox's for an hour, the others two days
  local rec = ns.MyRecord and ns.MyRecord()
  local list = { x }
  for _, y in ipairs(rec and type(rec.sz) == "table" and rec.sz or {}) do
    if #list < 8 and Now() - (tonumber(y.at) or 0) < (y.k == "jb" and 3600 or 2 * 86400) then list[#list + 1] = y end
  end
  P.UpdateSelf(ns.state, ns.recordGuid, { sz = list }, "sfide")
  tb.Update()
  return x
end

local function CanBuy(kind)
  if not ns.state or ns.alt then return false, "Co' 'st'antro personaggio no: dar principale." end
  local tb = TB()
  local free, cur = SZ.FreeAt(kind)
  if free then
    local by = Members()[cur.g]
    if kind == "jb" then return false, "Er jukebox se pò rimette tra " .. Left(free - Now()) .. "." end
    if kind == "cb" then return false, "Er cartellone de " .. Short(by) .. " nun se pò coprì prima de " .. Left(free - Now()) .. "." end
    if kind == "pd" then return false, Short(by) .. " è già padrone: tocca aspettà " .. Left(free - Now()) .. "." end
    return false, "Er paparazzo sta già su " .. Short(Members()[cur.x.g]) .. ": è libero tra " .. Left(free - Now()) .. "."
  end
  if not tb.Testing() and tb.Balance() < SZ.Price(kind) then
    return false, "Te servono " .. tb.Piotte(SZ.Price(kind)) .. ": ce n'hai " .. tb.Balance() .. "."
  end
  return true
end
SZ.CanBuy = CanBuy

----------------------------------------------------------------------
-- er jukebox
----------------------------------------------------------------------
local played = {}
local function Key(e) return tostring(e.g) .. ":" .. tostring(e.at) end
-- one line in the chat, as the patto's announcements (no ping: the song is the sound)
local function SayPlaying(e)
  local song = SZ.Song(e.x.s)
  local by = Members()[e.g]
  local f = DEFAULT_CHAT_FRAME
  -- (who put it knows: the page says so, never the chat)
  if f and f.AddMessage and not ns.alt and e.g ~= ns.recordGuid then
    f:AddMessage("|cffffd100[Er Patto]|r Er jukebox: " .. (by and Colored(by) or "quarcuno") .. " |cffffffffmette " .. (song and ("«" .. song.n .. "»") or "'na canzone") .. ".|r")
  end
  if ns.News then ns.News.Add((by and Colored(by) or "Quarcuno") .. " ha messo " .. SZ.SongName(e.x.s) .. " ar jukebox.", e.at) end
end
local function Play(e)
  played[Key(e)] = true
  PlayFile(SZ.Song(e.x.s))
  SayPlaying(e)
end
-- what's just been bought (not an old one coming with a record later): a song plays here too, a cartellone or a
-- paparazzo goes in the news
local function NewsOf(kind, e)
  local by = Members()[e.g]
  local who = by and Colored(by) or "Quarcuno"
  if kind == "cb" then return who .. " ha attaccato er cartellone." end
  if kind == "pd" then return who .. " s'è fatto padrone: chi je sta vicino strilla che è lo schiavo sua." end
  local m = Members()[e.x.g]
  local mt
  for _, x in ipairs(ns.Progress and ns.Progress.PhotoMetrics() or {}) do if x.key == e.x.m then mt = x.title end end
  return who .. " ha paparazzato " .. (m and Colored(m) or "quarcuno") .. (mt and (": " .. mt .. ".") or ".")
end
function SZ.Check()
  if not ns.state then return end
  local now = Now()
  for _, kind in ipairs(SZ.KINDS) do
    for _, e in ipairs((SZ.Chain(kind))) do
      if not played[Key(e)] and now - e.at <= SZ.FRESH and now - e.at >= -30 then
        if kind == "jb" then Play(e)
        else
          played[Key(e)] = true
          if ns.News then
            ns.News.Add(NewsOf(kind, e), e.at)
            -- one line in the chat for the others, as the patto's announcements
            if e.g ~= ns.recordGuid and ns.News.Banner then ns.News.Banner(NewsOf(kind, e), nil, { 1, 1, 1 }) end
          end
          -- er cartellone goes up on everybody's screen (who put it too: it's what he paid for)
          if kind == "cb" then SZ.RefreshBoard(true) end
        end
      end
    end
  end
end
SZ.CheckJukebox = SZ.Check
-- at login, what's in the records was already heard and told (or came too late)
local function MarkHeard()
  for _, kind in ipairs(SZ.KINDS) do
    for _, e in ipairs((SZ.Chain(kind))) do played[Key(e)] = true end
  end
end

function SZ.Jukebox(id)
  local song = SZ.Song(id)
  if not song then return false, "Scegli 'na canzone." end
  local ok, why = CanBuy("jb")
  if not ok then return false, why end
  local x = Pay("jb", { k = "jb", at = Now(), s = id }, id)
  Play({ g = ns.recordGuid, x = x, at = x.at })
  return true
end
-- only for me, to choose: free
function SZ.Listen(id) PlayFile(SZ.Song(id)) end

----------------------------------------------------------------------
-- er cartellone
----------------------------------------------------------------------
local function Letters(s) return select(2, s:gsub("[^\128-\191]", "")) end
local function Clean(text)
  if type(text) ~= "string" then return "" end
  text = text:gsub("|", ""):gsub("[%c]", " "):gsub("%s+", " ")
  text = text:gsub("^%s+", ""):gsub("%s+$", "")
  return text
end
function SZ.Cartellone(text)
  text = Clean(text)
  if text == "" then return false, "Scrivi che ce metti." end
  if Letters(text) > SZ.CB_LETTERS then return false, "Massimo " .. SZ.CB_LETTERS .. " lettere." end
  local ok, why = CanBuy("cb")
  if not ok then return false, why end
  Pay("cb", { k = "cb", at = Now(), t = text })
  SZ.Check()
  return true
end

----------------------------------------------------------------------
-- er cartellone on the screen: at the top in the middle, for as long as it's up (a day, or till another covers
-- it), the sentence big in gold on the dialog box, who put it under it. Over the world, under every window; it can
-- be dragged where one wants it, and stays there (ns.db.ui.board). Under the cap bar when the bar sits up there;
-- the overlays that come at the top go under it. Cost: one frame, built the first time; a look at the cartellone
-- when a record comes and once a minute
----------------------------------------------------------------------
SZ.BOARD_W = 640
SZ.BOARD_SIZES = { 22, 20, 18, 16, 14 }
local board
local function BuildBoard()
  local f = CreateFrame("Frame", "ErPattoCartellone", UIParent, "BackdropTemplate")
  f:SetFrameStrata("LOW")
  f:SetClampedToScreen(true)
  f:SetMovable(true)
  f:EnableMouse(true)
  f:RegisterForDrag("LeftButton")
  f:SetScript("OnDragStart", function(self) self:StartMoving() end)
  f:SetScript("OnDragStop", function(self)
    self:StopMovingOrSizing()
    local p, _, rp, x, y = self:GetPoint()
    if ns.db and ns.db.ui then ns.db.ui.board = { p, rp, x, y } end
  end)
  H.Chrome(f)
  f.text = f:CreateFontString(nil, "OVERLAY", "GameFontNormal")
  f.text:SetJustifyH("CENTER")
  if f.text.SetWordWrap then f.text:SetWordWrap(true) end
  f.text:SetPoint("TOP", f, "TOP", 0, -16)
  f.by = f:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  f.by:SetJustifyH("CENTER")
  f.by:SetPoint("TOP", f.text, "BOTTOM", 0, -5)
  f:SetScript("OnUpdate", function(self, el)
    if not self.fade then return end
    self.fade = math.min(1, self.fade + (el or 0) / 0.6)
    self:SetAlpha(self.fade)
    if self.fade >= 1 then self.fade = nil end
  end)
  f:Hide()
  board = f
  return f
end
local function Num(x) return type(x) == "number" and x or nil end
local function PlaceBoard(f)
  f:ClearAllPoints()
  -- where he dragged it
  local at = ns.db and ns.db.ui and ns.db.ui.board
  if type(at) == "table" and at[1] and Num(at[3]) and Num(at[4]) then
    f:SetPoint(at[1], UIParent, at[2] or at[1], at[3], at[4])
    return
  end
  local y = -8
  local hud = _G.ErPattoHUD
  local h = UIParent.GetHeight and Num(UIParent:GetHeight()) or 0
  local top = hud and hud.IsShown and hud:IsShown() and hud.GetTop and Num(hud:GetTop())
  local bottom = hud and hud.GetBottom and Num(hud:GetBottom())
  if h > 0 and top and bottom then
    local hs = hud.GetEffectiveScale and Num(hud:GetEffectiveScale()) or 1
    local us = UIParent.GetEffectiveScale and Num(UIParent:GetEffectiveScale()) or 1
    local r = (hs > 0 and us > 0) and hs / us or 1
    if top * r > h - 130 then y = bottom * r - h - 40 end
  end
  f:SetPoint("TOP", UIParent, "TOP", 0, y)
end
-- fresh: just put up (it comes in slowly, with the sound of the announcements)
function SZ.RefreshBoard(fresh)
  local cur = ns.state and SZ.Active("cb")
  if not cur or type(cur.x) ~= "table" or not cur.x.t then
    if board then board:Hide() end
    return
  end
  if not UIParent then return end
  local f = board or BuildBoard()
  local by = Members()[cur.g]
  local font = (GameFontNormal and GameFontNormal.GetFont and GameFontNormal:GetFont()) or "Fonts\\FRIZQT__.TTF"
  f.text:SetWidth(SZ.BOARD_W - 40)
  for _, size in ipairs(SZ.BOARD_SIZES) do
    f.text:SetFont(font, size, "")
    f.text:SetText(tostring(cur.x.t))
    local th = f.text.GetStringHeight and tonumber(f.text:GetStringHeight()) or 0
    if th <= size * 2.6 then break end
  end
  f.text:SetTextColor(1, 0.82, 0)
  if f.text.SetShadowOffset then f.text:SetShadowOffset(1, -1) f.text:SetShadowColor(0, 0, 0, 1) end
  f.by:SetText("Er cartellone de " .. (by and Colored(by) or "quarcuno"))
  -- as wide as the sentence (one line) or the whole width (two), as tall as its lines
  local sw = f.text.GetStringWidth and tonumber(f.text:GetStringWidth()) or 0
  local w = math.max(300, math.min(SZ.BOARD_W, sw + 50))
  f.text:SetWidth(w - 40)
  local th = f.text.GetStringHeight and tonumber(f.text:GetStringHeight()) or 0
  f:SetSize(w, 16 + math.max(th, 20) + 5 + 12 + 16)
  f.key = tostring(cur.g) .. ":" .. tostring(cur.at)
  PlaceBoard(f)
  if fresh then
    f.fade = 0
    f:SetAlpha(0)
    if PlaySound then pcall(PlaySound, SOUNDKIT and SOUNDKIT.RAID_WARNING or 8959, "Master") end
  elseif not f.fade then
    f:SetAlpha(1)
  end
  f:Show()
end
function SZ.Board() return board end

----------------------------------------------------------------------
-- er paparazzo
----------------------------------------------------------------------
function SZ.Paparazzo(guid, key)
  local m = guid and Members()[guid]
  if not m then return false, "Scegli chi." end
  if not (key and ns.Progress and ns.Progress.PhotoOf(key, m)) then return false, "Scegli che numero." end
  local ok, why = CanBuy("pz")
  if not ok then return false, why end
  Pay("pz", { k = "pz", at = Now(), g = guid, m = key }, guid)
  SZ.Check()
  return true
end

----------------------------------------------------------------------
-- er padrone: for a day, whoever of the patto is near him (on screen, 30 yards) says once a minute in /say (as the
-- user asked: never a channel), all in capitals, "SO' LO SCHIAVO DER CANARO!"; if the game won't take the /say, an
-- /emote. The game lets an addon say or emote only on a key the player presses, so the line waits for his next key
-- (he's playing: a moment); a frame takes the keys only while a line waits, and lets every one go on to the game.
-- Cost: a look once a minute at where he is
----------------------------------------------------------------------
SZ.SLAVE_YARDS = 30
SZ.SLAVE_EVERY = 60
function SZ.Padrone()
  local ok, why = CanBuy("pd")
  if not ok then return false, why end
  Pay("pd", { k = "pd", at = Now() })
  SZ.Check()
  return true
end
-- "SO' LO SCHIAVO DER CANARO!" (Er + de = der)
function SZ.SlaveLine(m)
  local n = Short(m)
  local rest = n:match("^[Ee]r (.+)$")
  return "SO' LO SCHIAVO " .. (rest and ("DER " .. rest:upper()) or ("DE " .. n:upper())) .. "!"
end
local function Plain(x) return x ~= nil and not U.IsSecret(x) and x end
-- near enough to be on my screen: his unit if the game gives one (group, target, nameplate), otherwise where he
-- said he was
function SZ.NearMaster(m)
  local u = ns.Sfide and ns.Sfide.UnitFor and ns.Sfide.UnitFor(m.name)
  if u then
    local okv, vis = pcall(UnitIsVisible, u)
    local okd, close = pcall(CheckInteractDistance, u, 4)
    if okv and Plain(vis) == true and okd and Plain(close) == true then return true end
  end
  local yd = ns.T and ns.T.Distance and ns.T.Distance(m.guid)
  return yd ~= nil and yd <= SZ.SLAVE_YARDS
end
local pending, keys, saidAt = nil, nil, 0
local function SendNow(text)
  local send = (C_ChatInfo and C_ChatInfo.SendChatMessage) or SendChatMessage
  if not send then return false end
  if pcall(send, text, "SAY") then return true end
  -- the /say refused: the line as an emote, for who's around
  return pcall(send, "strilla: \"" .. text .. "\"", "EMOTE")
end
SZ.SendNow = SendNow
local function OnKey()
  local text = pending
  pending = nil
  if keys then pcall(keys.EnableKeyboard, keys, false) end
  if text then SendNow(text) end
end
-- the frame that takes the next key (and passes it on): made out of a fight (the game won't set it in one)
local function Keys()
  if keys then return keys end
  if not CreateFrame or (InCombatLockdown and InCombatLockdown()) then return nil end
  local f = CreateFrame("Frame", "ErPattoSchiavo", UIParent)
  if not (f.SetPropagateKeyboardInput and pcall(f.SetPropagateKeyboardInput, f, true)) then return nil end
  if f.GetPropagateKeyboardInput and not f:GetPropagateKeyboardInput() then return nil end
  pcall(f.EnableKeyboard, f, false)
  f:SetScript("OnKeyDown", OnKey)
  keys = f
  return f
end
-- once a minute: is there a padrone, not me, and is he near?
function SZ.Serve()
  if not ns.state or ns.alt then return end
  local e = SZ.Active("pd")
  if not e or e.g == ns.recordGuid or (TB().Mine and TB().Mine(e.g)) then return end
  local now = GetTime and GetTime() or 0
  if now - saidAt < SZ.SLAVE_EVERY - 1 or pending then return end
  local m = Members()[e.g]
  if not (m and SZ.NearMaster(m)) then return end
  local k = Keys()
  if not k then return end
  saidAt = now
  pending = SZ.SlaveLine(m)
  pcall(k.EnableKeyboard, k, true)
end
SZ.OnKey = OnKey
if C_Timer and C_Timer.NewTicker then C_Timer.NewTicker(SZ.SLAVE_EVERY, function() pcall(SZ.Serve) end) end

----------------------------------------------------------------------
-- two at the same moment: the one after gets his piotte back (and it leaves his record)
----------------------------------------------------------------------
function SZ.Settle()
  local tb = TB()
  if not ns.state or ns.alt or tb.Testing() then return end
  local me = ns.recordGuid
  local b = tb.Book()
  local lost = {}
  for _, kind in ipairs(SZ.KINDS) do
    local _, bad = SZ.Chain(kind)
    for _, e in ipairs(bad) do if e.g == me then lost[kind .. ":" .. e.at] = true end end
  end
  if not next(lost) then return end
  for _, y in ipairs(type(b.sz) == "table" and b.sz or {}) do
    if lost[tostring(y.k) .. ":" .. tostring(y.at)] and not y.back then
      y.back = true
      b.spent = b.spent - (y.p or 0)
    end
  end
  local rec = ns.MyRecord and ns.MyRecord()
  local keep = {}
  for _, y in ipairs(rec and type(rec.sz) == "table" and rec.sz or {}) do
    if not lost[tostring(y.k) .. ":" .. tostring(y.at)] then keep[#keep + 1] = y end
  end
  P.UpdateSelf(ns.state, me, { sz = keep }, "sfide")
  tb.Update()
end

ns.On("MemberUpdated", function()
  if not ns.state then return end
  SZ.Check()
  SZ.Settle()
  SZ.RefreshBoard()
end)
ns.On("Login", function() if ns.state then MarkHeard() end SZ.RefreshBoard() end)
-- (a day later it comes down by itself)
if C_Timer and C_Timer.NewTicker then C_Timer.NewTicker(60, function() pcall(SZ.RefreshBoard) end) end

----------------------------------------------------------------------
-- the page (Botteghino, "Sfizi")
----------------------------------------------------------------------
local form = {} -- the song, the member and the number chosen
local function PageSay(ok, msg, good)
  if ns.Botteghino and ns.Botteghino.Say then ns.Botteghino.Say(ok, msg or "Nun se pò fà.", good) end
end
local function Title(box, text, price)
  local t = H.Text(box, "GameFontNormal", text, 300)
  t:SetPoint("TOPLEFT", 12, -10)
  local p = H.Text(box, "GameFontHighlight", TB().Piotte(price) .. " " .. TB().Coin(14), 200, "RIGHT")
  p:SetPoint("TOPRIGHT", -14, -10)
  box.price = p
  return t
end
local function Label(box, text, x, y)
  local l = H.Text(box, "GameFontNormalSmall", text, 60)
  l:SetPoint("TOPLEFT", x, y)
  return l
end

local function SongItems()
  local items = {}
  for _, x in ipairs(SZ.Songs()) do items[#items + 1] = { x.id, x.n .. GREY .. "  " .. x.s .. "s|r" } end
  return items
end
local function MemberItems()
  local list = {}
  for _, m in pairs(Members()) do list[#list + 1] = m end
  table.sort(list, function(a, b) return tostring(a.name) < tostring(b.name) end)
  local items = {}
  for _, m in ipairs(list) do items[#items + 1] = { m.guid, Colored(m) .. (m.guid == ns.recordGuid and (GOLD .. " (tu)|r") or "") } end
  return items
end
local function MetricItems()
  local items = {}
  for _, mt in ipairs(ns.Progress and ns.Progress.PhotoMetrics() or {}) do items[#items + 1] = { mt.key, mt.title } end
  return items
end
local function MetricTitle(key)
  for _, mt in ipairs(ns.Progress and ns.Progress.PhotoMetrics() or {}) do if mt.key == key then return mt.title end end
  return nil
end

function SZ.BuildPage(v)
  local p = CreateFrame("Frame", nil, v)
  p:SetAllPoints()
  v.sfizi = p
  -- er jukebox
  local a = H.Box(p, 744, 96)
  a:SetPoint("TOPLEFT", 0, -28)
  Title(a, "Er jukebox", SZ.PRICE.jb)
  p.jbNow = H.Text(a, "GameFontHighlightSmall", "", 700)
  p.jbNow:SetPoint("TOPLEFT", 14, -32)
  Label(a, "Canzone", 14, -64)
  p.song = H.Dropdown(a, 260, function(self) ns.Sfide.Choose(self, SongItems(), function(id) form.song = id end) end)
  p.song:SetPoint("TOPLEFT", 84, -57)
  p.listen = H.Btn(a, "Senti", 70, function()
    if form.song then SZ.Listen(form.song) else PageSay(false, "Scegli 'na canzone.") end
  end, 22)
  p.listen:SetPoint("TOPLEFT", 360, -58)
  p.listen:HookScript("OnEnter", function(self) H.Tip(self, { "Senti", "La senti solo tu, gratis." }) end)
  p.listen:HookScript("OnLeave", H.HideTip)
  p.jbGo = H.Btn(a, "Mettila", 110, function()
    local ok, msg = SZ.Jukebox(form.song)
    PageSay(ok, msg, "Sta a sonà pe' tutto er patto.")
  end, 22)
  p.jbGo:SetPoint("BOTTOMRIGHT", -12, 12)

  -- er cartellone
  local b = H.Box(p, 744, 100)
  b:SetPoint("TOPLEFT", 0, -130)
  Title(b, "Er cartellone", SZ.PRICE.cb)
  p.cbBox = b
  p.cbNow = H.Text(b, "GameFontHighlightSmall", "", 700)
  p.cbNow:SetPoint("TOPLEFT", 14, -32)
  if p.cbNow.SetWordWrap then p.cbNow:SetWordWrap(false) end
  p.cbFree = H.Text(b, "GameFontHighlightSmall", "", 700)
  p.cbFree:SetPoint("TOPLEFT", 14, -47)
  Label(b, "Frase", 14, -78)
  p.cbText = H.Input(b, 520, SZ.CB_LETTERS)
  p.cbText:SetPoint("TOPLEFT", 90, -73)
  p.cbGo = H.Btn(b, "Attaccalo", 110, function()
    local ok, msg = SZ.Cartellone(p.cbText:GetText())
    if ok then p.cbText:SetText("") p.cbText:ClearFocus() end
    PageSay(ok, msg, "Attaccato: sta in cima ar Baretto e su lo schermo de tutti.")
  end, 22)
  p.cbGo:SetPoint("BOTTOMRIGHT", -12, 12)

  -- er paparazzo: who, which number, and the photo as it comes out
  local c = H.Box(p, 744, 150)
  c:SetPoint("TOPLEFT", 0, -236)
  Title(c, "Er paparazzo", SZ.PRICE.pz)
  p.pzNow = H.Text(c, "GameFontHighlightSmall", "", 700)
  p.pzNow:SetPoint("TOPLEFT", 14, -32)
  if p.pzNow.SetWordWrap then p.pzNow:SetWordWrap(false) end
  Label(c, "Chi", 14, -64)
  p.pzWho = H.Dropdown(c, 200, function(self) ns.Sfide.Choose(self, MemberItems(), function(g) form.who = g end) end)
  p.pzWho:SetPoint("TOPLEFT", 50, -57)
  Label(c, "Che", 280, -64)
  p.pzWhat = H.Dropdown(c, 220, function(self) ns.Sfide.Choose(self, MetricItems(), function(k) form.what = k end) end)
  p.pzWhat:SetPoint("TOPLEFT", 316, -57)
  -- the photo as it will be in the Baretto
  local shot = CreateFrame("Frame", nil, c)
  shot:SetSize(600, 66)
  shot:SetPoint("TOPLEFT", 0, -82)
  p.photo = ns.Home.BuildPhoto(shot)
  p.pzGo = H.Btn(c, "Scatta", 110, function()
    local ok, msg = SZ.Paparazzo(form.who, form.what)
    PageSay(ok, msg, "Scattata: sta ner Baretto pe' 'n giorno.")
  end, 22)
  p.pzGo:SetPoint("BOTTOMRIGHT", -12, 12)

  -- er padrone
  local d = H.Box(p, 744, 60)
  d:SetPoint("TOPLEFT", 0, -392)
  Title(d, "Er padrone", SZ.PRICE.pd)
  p.pdNow = H.Text(d, "GameFontHighlightSmall", "", 580)
  p.pdNow:SetPoint("TOPLEFT", 14, -32)
  if p.pdNow.SetWordWrap then p.pdNow:SetWordWrap(false) end
  p.pdGo = H.Btn(d, "Fatte servì", 110, function()
    local ok, msg = SZ.Padrone()
    PageSay(ok, msg, "Mo' sei er padrone: chi te sta vicino lo strilla.")
  end, 22)
  p.pdGo:SetPoint("BOTTOMRIGHT", -12, 9)
end

function SZ.RefreshPage(v)
  local p = v.sfizi
  local now = Now()
  local all = Members()
  -- er jukebox
  local on = SZ.Active("jb")
  local free = SZ.FreeAt("jb")
  local song = on and SZ.Song(on.x.s)
  p.jbNow:SetText((on and ("Mo' sona " .. GOLD .. "«" .. (song and song.n or "?") .. "»|r, messa da " .. (all[on.g] and Colored(all[on.g]) or "?") .. ". ") or "")
    .. (free and ("La prossima tra " .. Left(free - now) .. ".") or (on and "" or GREY .. "Er jukebox è libero.|r")))
  local s = form.song and SZ.Song(form.song)
  p.song:SetText(s and s.n or "Scegli")
  -- er cartellone
  local cb = SZ.Active("cb")
  if cb then
    p.cbNow:SetText("Mo': " .. GOLD .. "«" .. tostring(cb.x.t) .. "»|r de " .. (all[cb.g] and Colored(all[cb.g]) or "?") .. ", ancora " .. Left(cb.at + SZ.LASTS.cb - now) .. ".")
  else
    p.cbNow:SetText(GREY .. "Er cartellone è vòto.|r")
  end
  -- what it costs now: 10 more than the one up
  if p.cbBox and p.cbBox.price then p.cbBox.price:SetText(TB().Piotte(SZ.Price("cb")) .. " " .. TB().Coin(14)) end
  local cbFree = SZ.FreeAt("cb")
  p.cbFree:SetText(cbFree and ("Se pò coprì tra " .. Left(cbFree - now) .. ".") or "")
  -- er paparazzo
  local pz = SZ.Active("pz")
  if pz then
    p.pzNow:SetText("Mo' c'è " .. (all[pz.x.g] and Colored(all[pz.x.g]) or "?") .. " (" .. (MetricTitle(pz.x.m) or "?") .. "), foto de "
      .. (all[pz.g] and Colored(all[pz.g]) or "?") .. ": libero tra " .. Left(pz.at + SZ.HOLD.pz - now) .. ".")
  else
    p.pzNow:SetText(GREY .. "Er paparazzo è libero.|r")
  end
  -- er padrone
  local pd = SZ.Active("pd")
  if pd then
    p.pdNow:SetText("Mo' er padrone è " .. (all[pd.g] and Colored(all[pd.g]) or "?") .. ": ancora " .. Left(pd.at + SZ.LASTS.pd - now) .. ".")
  else
    p.pdNow:SetText(GREY .. "Nessun padrone.|r")
  end
  local who = form.who and all[form.who]
  p.pzWho:SetText(who and Short(who) or "Scegli")
  p.pzWhat:SetText(MetricTitle(form.what) or "Scegli")
  ns.Home.FillPhoto(p.photo, who and { g = form.who, m = form.what } or nil, 600)
end
