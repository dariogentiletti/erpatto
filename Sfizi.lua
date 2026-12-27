-- Er Patto: li sfizi, what the rich spend their piotte on (Botteghino, the "Sfizi" page):
--   Er jukebox (20): a song for everybody in the patto who's playing; not while another one plays
--   Er cartellone (150): a line of yours in big letters at the top of the Baretto and of everybody's screen, for a
--     day; a newer one covers it, but not in its first hour, and costs 10 more than the one it covers (150 again
--     when none is up)
--   Er paparazzo (100): a member and one of his numbers (Classifiche, Chicche) for a day, in a section of the Baretto
--     and small at the top of everybody's screen, under er cartellone; one at a time
--   Er padrone (150): for a day, every friend near him says out loud (/say), in capitals, that he's his slave, once
--     a minute; one at a time
--   Lo squillo (25): Er Paolo calls a friend who's on, with one of his voice notes (Cellulare.lua rings it)
-- A purchase goes in the buyer's record (sz, with the urgent pieces); everybody puts all of them in the same order,
-- by time: one that came while the place was taken (two bought at the same moment) doesn't count, and its buyer
-- gets the piotte back. Cost: a walk over everybody's last purchases (8 each at most, and 4 squilli) when the Baretto
-- or the page refreshes and when a friend's record comes; a song is a file played once.
local ADDON, ns = ...
local U, M, P, C, T, UI = ns.U, ns.M, ns.P, ns.C, ns.T, ns.UI
local H = UI.H
local SZ = {}
ns.Sfizi = SZ

local GREY, GOLD = "|cff9d9d9d", "|cffffd100"
SZ.PRICE = { jb = 20, cb = 150, pz = 100, pd = 150, sq = 25 }
-- er cartellone: 150 when none is up; covering one costs 10 more than it did. (Before CB_SINCE it was 100: the ones
-- put up then stay good)
SZ.CB_BASE, SZ.CB_STEP = 150, 10
SZ.CB_OLD_BASE, SZ.CB_SINCE = 100, 1796926800
-- how long the place stays taken (the next one waits), and how long it shows. The jukebox: as long as its song
-- plays; a squillo takes no place
SZ.HOLD = { cb = 3600, pz = 86400, pd = 86400, sq = 0 }
SZ.LASTS = { cb = 86400, pz = 86400, pd = 86400 }
SZ.KINDS = { "jb", "cb", "pz", "pd", "sq" }
-- in my record: the other sfizi (8), and the squilli apart (4, a day), after them: an old addon keeps the first 8
SZ.KEEP, SZ.SQ_KEEP, SZ.SQ_EVERY = 8, 4, 5
SZ.CB_LETTERS = 60
-- a song older than this when it gets here isn't played (who comes in later doesn't hear it)
SZ.FRESH = 90

local function TB() return ns.Tombola end
local function Now() return U.Now() end
local function Short(m) return U.Short(m and m.name) end
local function Colored(m) return H.Colored(m) end
local function Members() return ns.state and ns.state.members or {} end
local function MetricTitleOf(key)
  for _, mt in ipairs(ns.Progress and ns.Progress.PhotoMetrics() or {}) do if mt.key == key then return mt.title end end
  return nil
end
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
-- two songs in three come out "storte", from 0.4x to 2x, the pitch with the speed: the buyer's
-- addon picks it, his record says it (v) so everybody hears the same. The files: Media/jukebox, louder than the
-- originals (tools/make_jukebox.py)
SZ.JB_STORTE, SZ.JB_OF = 2, 3
SZ.JB_SPEEDS = { 40, 60, 80, 130, 160, 200 }
SZ.JB_WEIGHTS = { 1, 1, 1, 1, 1, 1 }
function SZ.PickSpeed()
  if math.random(SZ.JB_OF) > SZ.JB_STORTE then return 100 end
  local total = 0
  for _, w in ipairs(SZ.JB_WEIGHTS) do total = total + w end
  local r, acc = math.random(total), 0
  for i, w in ipairs(SZ.JB_WEIGHTS) do
    acc = acc + w
    if r <= acc then return SZ.JB_SPEEDS[i] end
  end
  return 100
end
-- an entry's speed (one of the known ones; else 1x)
function SZ.Speed(x)
  local v = type(x) == "table" and tonumber(x.v)
  for _, sp in ipairs(SZ.JB_SPEEDS) do if v == sp then return sp end end
  return 100
end
-- "a 1,5x"
function SZ.SpeedText(v)
  if not v or v == 100 then return "" end
  return " a " .. (tostring(v / 100):gsub("%.", ",")) .. "x"
end
-- how long it plays at that speed
local function SongLen(song, v) return ((song and song.s) or 10) * 100 / (v or 100) end
SZ.SongLen = SongLen
function SZ.SongName(id)
  local x = SZ.Song(id)
  return x and ("«" .. x.n .. "»") or "'na canzone"
end
-- the jukebox's own file (louder, at that speed); missing (a new ding clip): the original, at 1x
local function PlayFile(song, v)
  if not song then return end
  v = v or 100
  local played = false
  if PlaySoundFile then
    local ok, will = pcall(PlaySoundFile, H.MEDIA .. "jukebox\\" .. song.id:gsub(":", "_") .. string.format("_%03d", v) .. ".ogg", "Master")
    played = ok and will and true or false
    if not played then pcall(PlaySoundFile, H.MEDIA .. song.f, "Master") v = 100 end
  end
  U.Busy(SongLen(song, v) + 1)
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
  local base = at < SZ.CB_SINCE and SZ.CB_OLD_BASE or SZ.CB_BASE
  if not cur or at >= cur.at + SZ.LASTS.cb then return base end
  return math.max(base, tonumber(cur.x.p) or base) + SZ.CB_STEP
end
-- how long one keeps the place: the jukebox's, its song (and a second)
local function Hold(kind, e)
  if kind == "jb" then return SongLen(SZ.Song(e.x.s), SZ.Speed(e.x)) + 1 end
  return SZ.HOLD[kind] or 0
end
SZ.Hold = Hold
-- the ones that took the place, in order, and the ones that came while it was taken (or, a cartellone, paid less
-- than it cost then: bought at the same moment as another)
function SZ.Chain(kind)
  local ok, bad, cur = {}, {}, nil
  for _, e in ipairs(Entries(kind)) do
    local free = not cur or e.at >= cur.at + Hold(kind, cur)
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
  local lasts = kind == "jb" and SongLen(SZ.Song(cur.x.s), SZ.Speed(cur.x)) or SZ.LASTS[kind]
  if Now() < cur.at + lasts then return cur end
  return nil
end
-- when the place is free again, and who has it (nil: it's free)
function SZ.FreeAt(kind)
  local ok = SZ.Chain(kind)
  local cur = ok[#ok]
  if cur and Now() < cur.at + Hold(kind, cur) then return cur.at + Hold(kind, cur), cur end
  return nil
end

-- what it costs now
function SZ.Price(kind)
  if kind == "cb" then return CbPrice(SZ.Active("cb"), Now()) end
  return SZ.PRICE[kind]
end

-- paid: in my book (the scontrini) and in my record for everybody
-- free: the capo's squillo for a test, for real but paid by nobody (not in the book)
local function Pay(kind, x, o, free)
  local tb = TB()
  local p = SZ.Price(kind)
  if kind == "cb" then x.p = p end
  if tb.Testing() and not free then testSz[#testSz + 1] = x return x end
  if not free then
    local b = tb.Book()
    b.spent = b.spent + p
    b.sz = type(b.sz) == "table" and b.sz or {}
    table.insert(b.sz, 1, { at = x.at, k = kind, p = p, o = o })
    while #b.sz > 40 do table.remove(b.sz) end
  end
  -- my last ones: the jukebox's for an hour, the squilli a day, the others two days; the squilli after the others
  -- (an old addon keeps only the first 8: so they never push out a cartellone)
  local rec = ns.MyRecord and ns.MyRecord()
  local list, sq = {}, {}
  local all = { x }
  for _, y in ipairs(rec and type(rec.sz) == "table" and rec.sz or {}) do all[#all + 1] = y end
  for _, y in ipairs(all) do
    local age = Now() - (tonumber(y.at) or 0)
    if y.k == "sq" then
      if #sq < SZ.SQ_KEEP and age < 86400 then sq[#sq + 1] = y end
    elseif #list < SZ.KEEP and age < (y.k == "jb" and 3600 or 2 * 86400) then
      list[#list + 1] = y
    end
  end
  for _, y in ipairs(sq) do list[#list + 1] = y end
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
    if kind == "jb" then
      local song = SZ.Song(cur.x.s)
      return false, "Mo' sona " .. (song and ("«" .. song.n .. "»") or "'n'antra canzone") .. ": finisce tra " .. math.max(1, math.ceil(free - Now())) .. " s."
    end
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
    f:AddMessage("|cffffd100[Er Patto]|r Er jukebox: " .. (by and Colored(by) or "quarcuno") .. " |cffffffffmette " .. (song and ("«" .. song.n .. "»") or "'na canzone") .. SZ.SpeedText(SZ.Speed(e.x)) .. ".|r")
  end
  if ns.News then ns.News.Add((by and Colored(by) or "Quarcuno") .. " ha messo " .. SZ.SongName(e.x.s) .. SZ.SpeedText(SZ.Speed(e.x)) .. " ar jukebox.", e.at) end
end
local function Play(e)
  played[Key(e)] = true
  PlayFile(SZ.Song(e.x.s), SZ.Speed(e.x))
  SayPlaying(e)
end
-- what's just been bought (not an old one coming with a record later): a song plays here too, a cartellone or a
-- paparazzo goes in the news
local function NewsOf(kind, e)
  local by = Members()[e.g]
  local who = by and Colored(by) or "Quarcuno"
  if kind == "cb" then return who .. " ha attaccato er cartellone." end
  if kind == "pd" then return who .. " s'è fatto padrone: chi je sta vicino strilla che è lo schiavo sua." end
  if kind == "sq" then
    local to = Members()[e.x.o]
    return who .. " ha fatto chiamà " .. (to and Colored(to) or "quarcuno") .. " da Er Paolo."
  end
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
            -- one line in the chat for the others, as the patto's announcements (a squillo: only in the news)
            if kind ~= "sq" and e.g ~= ns.recordGuid and ns.News.Banner then ns.News.Banner(NewsOf(kind, e), nil, { 1, 1, 1 }) end
          end
          -- er cartellone and er paparazzo go up on everybody's screen (who paid too: it's what he paid for)
          if kind == "cb" then SZ.RefreshBoard(true) end
          if kind == "pz" then SZ.RefreshSnap(true) end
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

-- in test mode the capo's song goes to everybody for real, paid by nobody (to hear it as they do)
function SZ.Jukebox(id)
  local song = SZ.Song(id)
  if not song then return false, "Scegli 'na canzone." end
  local ok, why = CanBuy("jb")
  if not ok then return false, why end
  local free = TB().Testing() and ns.IsCapo and ns.IsCapo() or false
  if free and (not ns.state or ns.alt) then return false, "Co' 'st'antro personaggio no: dar principale." end
  local v = SZ.PickSpeed()
  local x = Pay("jb", { k = "jb", at = Now(), s = id, v = v ~= 100 and v or nil }, id, free)
  Play({ g = ns.recordGuid, x = x, at = x.at })
  return true, nil, v
end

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
-- where one was dragged (ns.db.ui[key]): put there; false: never dragged
local function Dragged(f, key)
  local at = ns.db and ns.db.ui and ns.db.ui[key]
  if type(at) == "table" and at[1] and Num(at[3]) and Num(at[4]) then
    f:SetPoint(at[1], UIParent, at[2] or at[1], at[3], at[4])
    return true
  end
  return false
end
-- at the top in the middle: under the cap bar when the bar sits up there
local function TopY()
  local y = -8
  local hud = _G.ErPattoHUD
  local h = UIParent.GetHeight and Num(UIParent:GetHeight()) or 0
  local top = hud and hud.IsShown and hud:IsShown() and hud.GetTop and Num(hud:GetTop())
  local bottom = hud and hud.GetBottom and Num(hud:GetBottom())
  if h > 0 and top and bottom then
    local hs = hud.GetEffectiveScale and Num(hud:GetEffectiveScale()) or 1
    local us = UIParent.GetEffectiveScale and Num(UIParent:GetEffectiveScale()) or 1
    local r = (hs > 0 and us > 0) and hs / us or 1
    -- (lower when something else hangs under the bar)
    local deep = ns.Registro and ns.Registro.TrackDepth and ns.Registro.TrackDepth() or 0
    if top * r > h - 130 then y = bottom * r - h - math.max(40, deep + 8) end
  end
  return y
end
local function PlaceBoard(f)
  f:ClearAllPoints()
  if Dragged(f, "board") then return end
  f:SetPoint("TOP", UIParent, "TOP", 0, TopY())
end
-- fresh: just put up (it comes in slowly, with the sound of the announcements)
function SZ.RefreshBoard(fresh)
  local cur = ns.state and SZ.Active("cb")
  if not cur or type(cur.x) ~= "table" or not cur.x.t then
    if board then board:Hide() end
    if SZ.RefreshSnap then SZ.RefreshSnap() end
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
  -- er paparazzo comes under it
  if SZ.RefreshSnap then SZ.RefreshSnap() end
end
function SZ.Board() return board end

----------------------------------------------------------------------
-- er paparazzo on the screen: small, under er cartellone (at the top in the middle when there's none), for as long
-- as it's up (a day): his face in a slot, his name, the number; his place in the patto, this week's and who took the
-- photo in its tooltip. Over the world, under every window; dragged, it stays where put (ns.db.ui.pz). The same one,
-- in the Botteghino, shows it before it's taken. Cost: one frame, built the first time, with his face (the model of
-- a portrait); filled again when it changes and once a minute
----------------------------------------------------------------------
SZ.SNAP_W, SZ.SNAP_H = 250, 48
local SPYGLASS = "Interface\\Icons\\INV_Misc_Spyglass_02"
local snap
local function SnapFrame(parent, name)
  local f = H.Box(parent, SZ.SNAP_W, SZ.SNAP_H)
  if name then _G[name] = f end
  f.face = ns.Home.FaceSlot(f, 30)
  f.face:SetPoint("LEFT", f, "LEFT", 11, 0)
  f.name = H.Text(f, "GameFontNormalSmall", "", SZ.SNAP_W - 62)
  f.name:SetPoint("TOPLEFT", 50, -10)
  f.metric = H.Text(f, "GameFontHighlightSmall", "", SZ.SNAP_W - 62)
  f.metric:SetPoint("TOPLEFT", 50, -25)
  for _, t in ipairs({ f.name, f.metric }) do if t.SetWordWrap then t:SetWordWrap(false) end end
  f:EnableMouse(true)
  f:SetScript("OnEnter", function(self)
    local x = self.shot
    local m = x and Members()[x.g]
    if not m then return end
    local ph = ns.Progress and ns.Progress.PhotoOf(x.m, m)
    local lines = { "Er paparazzo", "Paparazzato: " .. Colored(m) }
    if ph then
      lines[#lines + 1] = GOLD .. ph.title .. ":|r " .. tostring(ph.text)
        .. (ph.place and ph.of and ph.of > 1 and (ph.place == 1 and ", er primo der patto" or (", er " .. ph.place .. "º su " .. ph.of)) or "")
      if ph.week then lines[#lines + 1] = "'Sta settimana: " .. tostring(ph.week) end
    end
    local by = x.by and Members()[x.by]
    if by then lines[#lines + 1] = GREY .. "Foto de " .. Colored(by) .. GREY .. ", ancora " .. Left((x.at or 0) + SZ.LASTS.pz - Now()) .. ".|r" end
    H.Tip(self, lines)
  end)
  f:SetScript("OnLeave", H.HideTip)
  return f
end
-- x = { g = his guid, m = the number's key, by = who paid (nil: not taken yet), at = when }; nil: nobody chosen
local function FillSnap(f, x)
  local m = x and Members()[x.g]
  f.shot = m and x or nil
  ns.Home.SetFace(f.face, m and x.g, m, SPYGLASS)
  if not m then
    f.name:SetText(GREY .. "Er paparazzo|r")
    f.metric:SetText(GREY .. "Scegli chi e che numero.|r")
    return
  end
  f.name:SetText("|cffff8000Paparazzato:|r " .. Colored(m))
  local title = x.m and MetricTitleOf(x.m)
  local ph = title and ns.Progress and ns.Progress.PhotoOf(x.m, m)
  if not x.m then f.metric:SetText(GREY .. "Scegli che numero.|r")
  elseif ph then f.metric:SetText(GOLD .. ph.title .. ":|r |cffffffff" .. tostring(ph.text) .. "|r")
  else f.metric:SetText(GREY .. "Er numero nun se trova.|r") end
end
SZ.FillSnap = FillSnap
local function BuildSnap()
  local f = SnapFrame(UIParent, "ErPattoPaparazzo")
  f:SetFrameStrata("LOW")
  f:SetClampedToScreen(true)
  f:SetMovable(true)
  f:RegisterForDrag("LeftButton")
  f:SetScript("OnDragStart", function(self) self:StartMoving() end)
  f:SetScript("OnDragStop", function(self)
    self:StopMovingOrSizing()
    local p, _, rp, x, y = self:GetPoint()
    if ns.db and ns.db.ui and p then ns.db.ui.pz = { p, rp, x, y } end
  end)
  f:SetScript("OnUpdate", function(self, el)
    if not self.fade then return end
    self.fade = math.min(1, self.fade + (el or 0) / 0.6)
    self:SetAlpha(self.fade)
    if self.fade >= 1 then self.fade = nil end
  end)
  f:Hide()
  snap = f
  return f
end
local function PlaceSnap(f)
  f:ClearAllPoints()
  if Dragged(f, "pz") then return end
  if board and board:IsShown() then f:SetPoint("TOP", board, "BOTTOM", 0, -2) return end
  f:SetPoint("TOP", UIParent, "TOP", 0, TopY())
end
-- fresh: just taken (it comes in slowly)
function SZ.RefreshSnap(fresh)
  local cur = ns.state and SZ.Active("pz")
  local m = cur and type(cur.x) == "table" and Members()[cur.x.g]
  if not m then
    if snap then snap:Hide() end
    return
  end
  if not UIParent then return end
  local f = snap or BuildSnap()
  -- (his number again only when it's another photo, or a minute later)
  local key = tostring(cur.g) .. ":" .. tostring(cur.at)
  local t = GetTime and GetTime() or 0
  if f.key ~= key or not f.filled or t - f.filled >= 59 then
    FillSnap(f, { g = cur.x.g, m = cur.x.m, by = cur.g, at = cur.at })
    f.key, f.filled = key, t
  end
  PlaceSnap(f)
  if fresh then
    f.fade = 0
    f:SetAlpha(0)
  elseif not f.fade then
    f:SetAlpha(1)
  end
  f:Show()
end
function SZ.Snap() return snap end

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
  -- (in a fight the game doesn't let an addon ask how far he is, nor take a key)
  if InCombatLockdown and InCombatLockdown() then return end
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
-- lo squillo: Er Paolo calls a friend who's on, with one of his voice notes (Cellulare.lua: the notes, and the call
-- on his side, when it's a good moment for him). Only to whom has the phone on and an addon that knows the note
-- (his record says: ph, how many notes his phone knows, plus one; 0 off); never to yourself. The capo's test rings
-- on his own phone
----------------------------------------------------------------------
-- may he get this note (idx: its place in the list)? and why not. listing: for the list of whom (a busy phone stays in
-- it: the button says it's busy)
function SZ.CanRing(m, idx, listing)
  if not m then return false, "Scegli a chi." end
  if TB().Mine(m.guid) then return false, "A te stesso no." end
  if not (C and C.IsOnline and C.IsOnline(m.guid)) then return false, Short(m) .. " nun è collegato." end
  local ph = tonumber(m.ph)
  if not ph then return false, Short(m) .. " c'ha l'addon vecchio: er cellulare nun ce l'ha." end
  if ph < 1 then return false, Short(m) .. " c'ha er cellulare spento." end
  if idx and ph < idx + 1 then return false, Short(m) .. " c'ha l'addon vecchio: 'sta nota nun ce l'ha." end
  -- already on the phone (Er Paolo talking to him, or a squillo just sent to him that hasn't finished)
  local busy = not listing and SZ.BusyTill(m)
  if busy then return false, "Er cellulare de " .. Short(m) .. " è impegnato: riprova tra " .. math.max(1, math.ceil(busy - Now())) .. " s." end
  return true
end
-- till when his phone is busy (nil: free): what his record says, and the squilli sent to him (ring, note, a pause)
function SZ.BusyTill(m)
  local till = tonumber(m.pb) or 0
  local CE = ns.Cellulare
  for _, e in ipairs(Entries("sq")) do
    if e.x.o == m.guid then
      local note = CE and CE.Squillo(e.x.n)
      till = math.max(till, e.at + (CE and CE.RING or 2) + (note and note.s or 25) + (CE and CE.SQ_GAP or 30))
    end
  end
  return till > Now() and till or nil
end
-- free: the capo's test (also in test mode), to a friend for real, paid by nobody; in test mode with nobody chosen
-- (or one of the fake members) it rings on his own phone
function SZ.Squillo(guid, id, free)
  local CE = ns.Cellulare
  local note, idx
  if CE and CE.Squillo then note, idx = CE.Squillo(id) end
  if not note then return false, "Scegli che je fai sentì." end
  free = (free or TB().Testing()) and ns.IsCapo and ns.IsCapo() or false
  local m = guid and Members()[guid]
  if TB().Testing() and not (m and not m.fake) then
    if not (ns.state and not ns.alt) then return false, "Co' 'st'antro personaggio no: dar principale." end
    if CE.Call() then return false, CE.NAME .. " sta già a parlà." end
    CE.RingSquillo({ key = "prova:" .. Now(), g = ns.recordGuid, at = Now(), n = id }, true)
    return true
  end
  local ok, why = SZ.CanRing(m, idx)
  if not ok then return false, why end
  -- (two clicks are one squillo)
  local rec = ns.MyRecord and ns.MyRecord()
  for _, y in ipairs(rec and type(rec.sz) == "table" and rec.sz or {}) do
    if y.k == "sq" and math.abs(Now() - (tonumber(y.at) or 0)) < SZ.SQ_EVERY then return false, "Piano: uno a la vorta." end
  end
  if free then
    if not ns.state or ns.alt then return false, "Co' 'st'antro personaggio no: dar principale." end
  else
    ok, why = CanBuy("sq")
    if not ok then return false, why end
  end
  Pay("sq", { k = "sq", at = Now(), o = guid, n = id }, guid, free)
  SZ.Check()
  return true
end
-- /patto squillo <nome> [nota]: the capo's free squillo to a friend (no note: one at random)
function SZ.Command(arg)
  if not (ns.IsCapo and ns.IsCapo()) then U.Say("Lo squillo gratis è solo pe' er capo: l'antri lo pagheno ar Botteghino.") return end
  local CE = ns.Cellulare
  local notes = CE and CE.SQUILLI or {}
  arg = U.Trim and U.Trim(arg or "") or (arg or ""):match("^%s*(.-)%s*$")
  if arg == "" or #notes == 0 then
    local ids = {}
    for _, x in ipairs(notes) do ids[#ids + 1] = x.id end
    U.Say("/patto squillo <nome> [nota]. Le note: " .. table.concat(ids, ", ") .. ".")
    return
  end
  -- the note: the last word, when it's one; else one at random
  local id
  local head, last = arg:match("^(.-)%s+(%S+)$")
  if last and CE.Squillo(last) then id, arg = last, head end
  id = id or notes[math.random(#notes)].id
  -- the friend: his name, whole or without "er"/"re", or its start
  local want = arg:lower()
  local wantBare = want:gsub("^%a%a%s+", "")
  local found
  for g, m in pairs(Members()) do
    local n = tostring(m.name or ""):lower()
    local short = tostring(U.Short(m.name) or ""):lower()
    local bare = short:gsub("^%a%a%s+", "")
    if n == want or short == want or bare == want or bare == wantBare or short == wantBare then found = g break end
  end
  if not found then
    for g, m in pairs(Members()) do
      local short = tostring(U.Short(m.name) or ""):lower()
      if want ~= "" and (short:find(want, 1, true) == 1 or short:gsub("^%a%a%s+", ""):find(want, 1, true) == 1) then found = g break end
    end
  end
  if want == "io" or want == "me" then found = ns.recordGuid end
  if not found then U.Say("Nun trovo \"" .. arg .. "\" ner patto.") return end
  -- himself (or one of his characters): on his own phone, to hear it
  if TB().Mine(found) then
    if CE.Call() then U.Say(CE.NAME .. " sta già a parlà.") return end
    CE.RingSquillo({ key = "prova:" .. Now(), g = ns.recordGuid, at = Now(), n = id }, true)
    return
  end
  local ok, why = SZ.Squillo(found, id, true)
  if ok then U.Say("Squillo gratis a " .. Short(Members()[found]) .. ": «" .. CE.Squillo(id).n .. "».")
  else U.Say(why or "Nun è annato.") end
end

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
-- (a day later they come down by themselves: er cartellone, and er paparazzo with it)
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
  -- what's up now, on the title's line
  local now = H.Text(box, "GameFontHighlightSmall", "", 480)
  now:SetPoint("TOPLEFT", 130, -12)
  if now.SetWordWrap then now:SetWordWrap(false) end
  return t, now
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
local MetricTitle = MetricTitleOf
-- the friends for a squillo: first who Er Paolo can call now, then the others in grey with why not (the list always
-- opens; the button says it again)
local function RingWhy(m)
  if not (C and C.IsOnline and C.IsOnline(m.guid)) then return "scollegato" end
  local ph = tonumber(m.ph)
  if not ph then return "addon vecchio" end
  if ph < 1 then return "cellulare spento" end
  return nil
end
local function RingItems()
  local on, off = {}, {}
  for _, m in pairs(Members()) do
    if not TB().Mine(m.guid) then
      if SZ.CanRing(m, nil, true) then on[#on + 1] = m else off[#off + 1] = m end
    end
  end
  local function byName(a, b) return tostring(a.name) < tostring(b.name) end
  table.sort(on, byName)
  table.sort(off, byName)
  local items = {}
  for _, m in ipairs(on) do items[#items + 1] = { m.guid, Colored(m) } end
  for _, m in ipairs(off) do items[#items + 1] = { m.guid, GREY .. Short(m) .. " (" .. (RingWhy(m) or "no") .. ")|r" } end
  return items
end
local function NoteItems()
  local items = {}
  for _, x in ipairs(ns.Cellulare and ns.Cellulare.SQUILLI or {}) do items[#items + 1] = { x.id, x.n .. GREY .. "  " .. x.s .. "s|r" } end
  return items
end
local function Btn(box, text, w, onClick)
  local b = H.Btn(box, text, w, onClick, 22)
  b:SetPoint("BOTTOMRIGHT", -12, 10)
  return b
end

-- five boxes, each: the title, what's up now on its line and the price; under it the choice and the button
function SZ.BuildPage(v)
  local p = CreateFrame("Frame", nil, v)
  p:SetAllPoints()
  v.sfizi = p
  -- er jukebox
  local a = H.Box(p, 744, 64)
  a:SetPoint("TOPLEFT", 0, -28)
  p.jbNow = select(2, Title(a, "Er jukebox", SZ.PRICE.jb))
  Label(a, "Canzone", 14, -40)
  p.song = H.Dropdown(a, 260, function(self) ns.Sfide.Choose(self, SongItems(), function(id) form.song = id end) end)
  p.song:SetPoint("TOPLEFT", 84, -33)
  p.jbGo = Btn(a, "Mettila", 110, function()
    local ok, msg, v = SZ.Jukebox(form.song)
    local test = TB().Testing() and " (prova: gratis)" or ""
    PageSay(ok, msg, (v and v ~= 100) and ("Sta a sonà pe' tutto er patto, ma storta:" .. SZ.SpeedText(v) .. "!" .. test)
      or ("Sta a sonà pe' tutto er patto." .. test))
  end)

  -- er cartellone
  local b = H.Box(p, 744, 64)
  b:SetPoint("TOPLEFT", 0, -98)
  p.cbNow = select(2, Title(b, "Er cartellone", SZ.PRICE.cb))
  p.cbBox = b
  Label(b, "Frase", 14, -43)
  p.cbText = H.Input(b, 500, SZ.CB_LETTERS)
  p.cbText:SetPoint("TOPLEFT", 90, -38)
  p.cbGo = Btn(b, "Attaccalo", 110, function()
    local ok, msg = SZ.Cartellone(p.cbText:GetText())
    if ok then p.cbText:SetText("") p.cbText:ClearFocus() end
    PageSay(ok, msg, "Attaccato: sta in cima ar Baretto e su lo schermo de tutti.")
  end)

  -- er paparazzo: who, which number, and the photo as it comes out on the screens
  local c = H.Box(p, 744, 116)
  c:SetPoint("TOPLEFT", 0, -168)
  p.pzNow = select(2, Title(c, "Er paparazzo", SZ.PRICE.pz))
  Label(c, "Chi", 14, -40)
  p.pzWho = H.Dropdown(c, 200, function(self) ns.Sfide.Choose(self, MemberItems(), function(g) form.who = g end) end)
  p.pzWho:SetPoint("TOPLEFT", 50, -33)
  Label(c, "Che", 280, -40)
  p.pzWhat = H.Dropdown(c, 240, function(self) ns.Sfide.Choose(self, MetricItems(), function(k) form.what = k end) end)
  p.pzWhat:SetPoint("TOPLEFT", 316, -33)
  p.photo = SnapFrame(c)
  p.photo:SetPoint("TOPLEFT", 10, -60)
  p.pzGo = Btn(c, "Scatta", 110, function()
    local ok, msg = SZ.Paparazzo(form.who, form.what)
    PageSay(ok, msg, "Scattata: sta ner Baretto e su lo schermo de tutti pe' 'n giorno.")
  end)

  -- er padrone
  local d = H.Box(p, 744, 60)
  d:SetPoint("TOPLEFT", 0, -290)
  p.pdNow = select(2, Title(d, "Er padrone", SZ.PRICE.pd))
  p.pdGo = H.Btn(d, "Fatte servì", 110, function()
    local ok, msg = SZ.Padrone()
    PageSay(ok, msg, "Mo' sei er padrone: chi te sta vicino lo strilla.")
  end, 22)
  p.pdGo:SetPoint("BOTTOMRIGHT", -12, 9)

  -- lo squillo (there when Er Paolo has notes)
  local e = H.Box(p, 744, 64)
  e:SetPoint("TOPLEFT", 0, -356)
  p.sqBox = e
  p.sqNow = select(2, Title(e, "Lo squillo", SZ.PRICE.sq))
  Label(e, "A chi", 14, -40)
  p.sqWho = H.Dropdown(e, 200, function(self)
    ns.Sfide.Choose(self, RingItems(), function(g)
      form.ring = g
      -- one who can't get it: why, at once
      local m = Members()[g]
      local ok, why = SZ.CanRing(m, nil, true)
      if m and not ok then PageSay(false, why) end
    end)
  end)
  p.sqWho:SetPoint("TOPLEFT", 56, -33)
  Label(e, "Che", 280, -40)
  p.sqWhat = H.Dropdown(e, 240, function(self) ns.Sfide.Choose(self, NoteItems(), function(id) form.note = id end) end)
  p.sqWhat:SetPoint("TOPLEFT", 316, -33)
  p.sqGo = Btn(e, "Fallo squillà", 120, function()
    local ok, msg = SZ.Squillo(form.ring, form.note)
    local to = form.ring and Members()[form.ring]
    local real = to and not to.fake
    PageSay(ok, msg, (TB().Testing() and not real) and "Prova: squilla er cellulare tuo."
      or (TB().Testing() and ("Prova, gratis: er cellulare de " .. Short(to) .. " sta a squillà."))
      or ("Er cellulare de " .. Short(to) .. " sta a squillà."))
  end)
end

function SZ.RefreshPage(v)
  local p = v.sfizi
  local now = Now()
  local all = Members()
  local function Who(g) return all[g] and Colored(all[g]) or "?" end
  -- er jukebox
  local on = SZ.Active("jb")
  local song = on and SZ.Song(on.x.s)
  p.jbNow:SetText(on and ("Mo' sona " .. GOLD .. "«" .. (song and song.n or "?") .. "»|r" .. SZ.SpeedText(SZ.Speed(on.x)) .. ", messa da " .. Who(on.g) .. ".") or (GREY .. "Er jukebox è libero.|r"))
  local s = form.song and SZ.Song(form.song)
  p.song:SetText(s and s.n or "Scegli")
  -- er cartellone: who, how long, when it can be covered, and the sentence last (it's on the screen anyway)
  local cb = SZ.Active("cb")
  local cbFree = SZ.FreeAt("cb")
  if cb then
    p.cbNow:SetText("De " .. Who(cb.g) .. ", ancora " .. Left(cb.at + SZ.LASTS.cb - now) .. (cbFree and (", se copre tra " .. Left(cbFree - now)) or "")
      .. ": " .. GOLD .. "«" .. tostring(cb.x.t) .. "»|r")
  else
    p.cbNow:SetText(GREY .. "Er cartellone è vòto.|r")
  end
  -- what it costs now: 10 more than the one up
  if p.cbBox and p.cbBox.price then p.cbBox.price:SetText(TB().Piotte(SZ.Price("cb")) .. " " .. TB().Coin(14)) end
  -- er paparazzo
  local pz = SZ.Active("pz")
  if pz then
    p.pzNow:SetText("Mo' c'è " .. Who(pz.x.g) .. " (" .. (MetricTitle(pz.x.m) or "?") .. "), foto de " .. Who(pz.g) .. ": libero tra " .. Left(pz.at + SZ.HOLD.pz - now) .. ".")
  else
    p.pzNow:SetText(GREY .. "Er paparazzo è libero.|r")
  end
  local who = form.who and all[form.who]
  p.pzWho:SetText(who and Short(who) or "Scegli")
  p.pzWhat:SetText(MetricTitle(form.what) or "Scegli")
  FillSnap(p.photo, who and { g = form.who, m = form.what } or nil)
  -- er padrone
  local pd = SZ.Active("pd")
  if pd then
    p.pdNow:SetText("Mo' er padrone è " .. Who(pd.g) .. ": ancora " .. Left(pd.at + SZ.LASTS.pd - now) .. ".")
  else
    p.pdNow:SetText(GREY .. "Nessun padrone.|r")
  end
  -- lo squillo: my last one
  local CE = ns.Cellulare
  local notes = CE and CE.SQUILLI or {}
  if #notes == 0 then p.sqBox:Hide() return end
  p.sqBox:Show()
  local last
  local rec = ns.MyRecord and ns.MyRecord()
  for _, y in ipairs(rec and type(rec.sz) == "table" and rec.sz or {}) do
    if y.k == "sq" and (not last or (tonumber(y.at) or 0) > (tonumber(last.at) or 0)) then last = y end
  end
  if last then
    local n = CE.Squillo(last.n)
    local ago = math.max(0, now - (tonumber(last.at) or now))
    p.sqNow:SetText("L'urtimo tuo: " .. (n and ("«" .. n.n .. "»") or "'na nota") .. " a " .. Who(last.o) .. ", " .. (ago < 60 and "mo'" or (Left(ago) .. " fa")) .. ".")
  else
    p.sqNow:SetText("")
  end
  local to = form.ring and all[form.ring]
  p.sqWho:SetText(to and Short(to) or "Scegli")
  local n = form.note and CE.Squillo(form.note)
  p.sqWhat:SetText(n and n.n or "Scegli")
end
