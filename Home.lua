-- Er Patto: the "Casa" tab, the first one you see, and Er Bollettino.
--   Casa answers four questions at a glance: where am I against the cap and what should I do now; who is playing
--   now; what happened lately; who is leading this week (and my tombola).
--   Er Bollettino is last week's recap: it opens by itself at the first login after the weekly reset.
local ADDON, ns = ...
local U, M, P, C, T, UI = ns.U, ns.M, ns.P, ns.C, ns.T, ns.UI
local H = UI.H
local Home = {}
ns.Home = Home

local GREY = "|cff9d9d9d"
local function Short(m) return U.Short(m and m.name) end
local function Colored(m) return "|c" .. H.ClassHex(m.cls) .. Short(m) .. "|r" .. (H.Mark and H.Mark(m) or "") end
local function Gold(c) return ns.Money and ns.Money(c or 0, true) or string.format("%d oro", math.floor((c or 0) / 10000)) end
local function Hours(sec) return U.Hours((sec or 0) / 3600) end

-- the leader of a week for a value: member, value (nil when nobody did anything)
-- a unit token for this member if the game can draw him right now (group, raid, target)
local function UnitOf(guid)
  if not (UnitGUID and guid) then return nil end
  local units = { "target", "focus", "mouseover" }
  for i = 1, 4 do units[#units + 1] = "party" .. i end
  for i = 1, 40 do units[#units + 1] = "raid" .. i end
  for _, u in ipairs(units) do
    local ok, g = pcall(UnitGUID, u)
    if ok and g and not U.IsSecret(g) and g == guid then
      local vis = not UnitIsVisible or UnitIsVisible(u)
      if not U.IsSecret(vis) and vis then return u end
    end
  end
  return nil
end

-- a face in 3D in an item slot (the king's on the Baretto, er paparazzo's): the game draws him when it can (me, or
-- him in the group or targeted); otherwise his race and his gear on a dressing model; if the client can't do that
-- either, the round class icon. Never a stand-in (an empty model would show my own character). Done again only when
-- he, his gear or the unit changes
function Home.FaceSlot(parent, size)
  local face = CreateFrame("Frame", nil, parent)
  face:SetSize(size, size)
  face:SetFrameLevel(parent:GetFrameLevel() + 2)
  face.icon = face:CreateTexture(nil, "BACKGROUND")
  face.icon:SetAllPoints()
  local model = CreateFrame("DressUpModel", nil, face)
  model:SetAllPoints()
  model:SetFrameLevel(face:GetFrameLevel() + 1)
  model:Hide()
  if model.SetScript then model:SetScript("OnModelLoaded", function(self) if self.SetPortraitZoom then pcall(self.SetPortraitZoom, self, 1) end end) end
  face.model = model
  -- the slot round it, as an item's (ItemButtonTemplate: 64 for 37), over the model
  local over = CreateFrame("Frame", nil, face)
  over:SetAllPoints()
  over:SetFrameLevel(face:GetFrameLevel() + 3)
  local ring = over:CreateTexture(nil, "OVERLAY")
  ring:SetTexture("Interface\\Buttons\\UI-Quickslot2")
  ring:SetSize(size * 90 / 52, size * 90 / 52)
  ring:SetPoint("CENTER", face, "CENTER", 0, -1)
  face.over = over
  return face
end
-- empty: the icon (and its coordinates) when nobody
function Home.SetFace(face, guid, rec, empty)
  local m = face.model
  local unit = guid and ((guid == ns.recordGuid) and "player" or UnitOf(guid))
  local key = tostring(guid) .. "|" .. tostring(rec and rec.eq) .. "|" .. tostring(unit)
  if face.key == key then return end
  face.key = key
  local shown = false
  if rec and unit and m.SetUnit then shown = pcall(m.SetUnit, m, unit) end
  if rec and not shown and m.SetCustomRace and rec.rid then
    shown = pcall(m.SetCustomRace, m, rec.rid, (rec.sex == 3) and 1 or 0)
    if shown then
      if m.Undress then pcall(m.Undress, m) end
      for _, it in pairs(T.ParseEquipment(rec.eq)) do
        if it.id and m.TryOn then pcall(m.TryOn, m, "item:" .. it.id) end
      end
    end
  end
  if shown then
    m:Show()
    if m.SetPortraitZoom then pcall(m.SetPortraitZoom, m, 1) end
    if m.SetFacing then pcall(m.SetFacing, m, 0) end
    face.icon:Hide()
  else
    if m.ClearModel then pcall(m.ClearModel, m) end
    m:Hide()
    face.icon:Show()
    if rec then
      face.icon:SetTexture("Interface\\TargetingFrame\\UI-Classes-Circles")
      local c = CLASS_ICON_TCOORDS and rec.cls and CLASS_ICON_TCOORDS[rec.cls]
      if c then face.icon:SetTexCoord(c[1], c[2], c[3], c[4]) else face.icon:SetTexCoord(0, 0.25, 0, 0.25) end
      face.icon:SetDesaturated(false)
    else
      face.icon:SetTexture(empty or "Interface\\Icons\\INV_Misc_QuestionMark")
      face.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
      face.icon:SetDesaturated(true)
    end
  end
end
local function KingFace(v, guid, rec)
  Home.SetFace(v.crownFace, guid, rec, "Interface\\Icons\\INV_Crown_01")
  -- the little crown on his head; with nobody, the big one in the slot is enough
  v.crownOn:SetShown(rec ~= nil)
end

local function Leader(list, fn)
  local best, bestV
  for _, m in ipairs(list) do
    local v = fn(m) or 0
    if v > 0 and (not bestV or v > bestV or (v == bestV and tostring(m.name) < tostring(best.name))) then best, bestV = m, v end
  end
  return best, bestV
end
-- a week's count (in test mode, before the start, the pre-start week stands in for week 1)
local function W(m, wk, k)
  if ns.Tombola then return ns.Tombola.Weekly(m, wk)[k] or 0 end
  local w = m.stats and m.stats.w and m.stats.w[wk]
  return type(w) == "table" and (w[k] or 0) or 0
end
-- level against the cap, short enough for a narrow column
local function ShortState(lv, cap)
  local s, d = M.PlayerState(lv, cap)
  if s == "over" then return "|cffff4040+" .. d .. "|r" end
  if s == "at" then return "|cff40ff40cap|r" end
  if s == "behind" then return "|cffffd100-" .. d .. "|r" end
  return ""
end

----------------------------------------------------------------------
-- build
----------------------------------------------------------------------
-- the top band (er cartellone, er paparazzo) and how much it takes from the boxes under it
Home.BAND = 72
Home.BAND_TAKES = 78
-- the caciare: the next two (the others are in their tab); the news take the rest of the column
Home.CAC, Home.CAC_H, Home.NEWS_H = 2, 70, 190

local function Title(box, text)
  local t = H.Text(box, "GameFontNormal", text, 330)
  t:SetPoint("TOPLEFT", 12, -10)
  return t
end

local function Build()
  local v = H.NewView("casa")
  -- my cap
  local a = H.Box(v, 368, 176)
  a:SetPoint("TOPLEFT", 0, 0)
  v.capBox = a
  v.capTitle = Title(a, "Er cap tuo")
  v.team = H.Text(a, "GameFontHighlightSmall", "", 160, "RIGHT")
  v.team:SetPoint("TOPRIGHT", -12, -12)
  v.capBig = H.Text(a, "GameFontNormalLarge", "", 120)
  v.capBig:SetPoint("TOPLEFT", 14, -32)
  v.capState = H.Text(a, "GameFontHighlight", "", 220)
  v.capState:SetPoint("TOPLEFT", 130, -36)
  v.bar = H.CapBar(a, 344, 18)
  v.bar:SetPoint("TOPLEFT", 12, -66)
  v.next = H.Text(a, "GameFontHighlightSmall", "", 344)
  v.next:SetPoint("TOPLEFT", 14, -90)
  v.tip = H.Text(a, "GameFontNormalSmall", "", 344)
  v.tip:SetPoint("TOPLEFT", 14, -106)
  v.tip:SetHeight(44)
  if v.tip.SetJustifyV then v.tip:SetJustifyV("TOP") end
  -- (from 60 on, la strada der 60 in its place)
  if ns.Strada then ns.Strada.Build(v) end

  -- online now
  local b = H.Box(v, 368, 96)
  b:SetPoint("TOPLEFT", 376, 0)
  v.onBox = b
  v.onTitle = Title(b, "Mo' online")
  v.online = {}
  for i = 1, 4 do
    local r = {}
    r.name = H.Text(b, "GameFontHighlightSmall", "", 120)
    r.name:SetPoint("TOPLEFT", 12, -29 - (i - 1) * 16)
    r.lv = H.Text(b, "GameFontHighlightSmall", "", 76)
    r.lv:SetPoint("TOPLEFT", 134, -29 - (i - 1) * 16)
    if r.lv.SetWordWrap then r.lv:SetWordWrap(false) end
    r.zone = H.Text(b, "GameFontDisableSmall", "", 140)
    r.zone:SetPoint("TOPLEFT", 210, -29 - (i - 1) * 16)
    if r.zone.SetWordWrap then r.zone:SetWordWrap(false) end
    v.online[i] = r
  end

  -- Re de la gogna: his face in 3D in a slot, the little gold crown on his head; then the title, his name under it,
  -- and how he's doing with it. The rules in the tooltip
  local cb = H.Box(v, 368, 76)
  cb:SetPoint("TOPLEFT", 376, -100)
  v.crownBox = cb
  local face = Home.FaceSlot(cb, 52)
  face:SetPoint("TOPLEFT", 16, -17)
  v.crownFace = face
  -- the round class icon when the game can't draw him, the crown of the gogna when nobody has it
  v.crownIcon = face.icon
  v.crownIcon:SetTexture("Interface\\Icons\\INV_Crown_01")
  v.crownModel = face.model
  local over = face.over
  v.crownOn = over:CreateTexture(nil, "OVERLAY", nil, 2)
  v.crownOn:SetTexture("Interface\\GroupFrame\\UI-Group-LeaderIcon")
  v.crownOn:SetSize(26, 26)
  v.crownOn:SetPoint("CENTER", face, "TOP", 0, 2)
  v.crownTitle = H.Text(cb, "GameFontNormalLarge", "Re de la gogna", 270)
  v.crownTitle:SetPoint("TOPLEFT", 80, -9)
  v.crownName = H.Text(cb, "GameFontHighlight", "", 270)
  v.crownName:SetPoint("TOPLEFT", 80, -28)
  if v.crownName.SetWordWrap then v.crownName:SetWordWrap(false) end
  v.crownLine = H.Text(cb, "GameFontHighlightSmall", "", 276)
  v.crownLine:SetPoint("TOPLEFT", 80, -45)
  if v.crownLine.SetWordWrap then v.crownLine:SetWordWrap(false) end
  v.crownStats = H.Text(cb, "GameFontHighlightSmall", "", 276)
  v.crownStats:SetPoint("TOPLEFT", 80, -59)
  if v.crownStats.SetWordWrap then v.crownStats:SetWordWrap(false) end
  cb:EnableMouse(true)
  cb:SetScript("OnEnter", function(self)
    local S = ns.Sfide
    H.Tip(self, { "Re de la gogna", "Chi lo batte a la gogna se pija la corona; si è libera, se la pija chi vince la prossima gogna. Dura 'na settimana.",
      "Si vince 'na gogna che j'hanno chiesto, pija " .. (S and S.CROWN_PAY or 100) .. " piotte (da ognuno 'na vorta, una ar giorno). Si la rifiuta, è 'n pollo pe' tutto er patto.",
      "Pe' sfidallo: tasto destro su de lui, quanno ce l'hai vicino." })
  end)
  cb:SetScript("OnLeave", H.HideTip)

  -- the caciare of my squadra still to come: when, how long to go, and if I'm in (a click opens it)
  local k = H.Box(v, 368, Home.CAC_H)
  k:SetPoint("TOPLEFT", 0, -184)
  v.cacBox = k
  v.cacTitle = Title(k, "Caciare")
  v.cacNew = H.Btn(k, "Nova", 60, function() if ns.Lunario then ns.Lunario.OpenNew() end end, 18)
  v.cacNew:SetPoint("TOPRIGHT", -10, -7)
  v.cac = {}
  for i = 1, Home.CAC do
    local r = CreateFrame("Button", nil, k)
    r:SetSize(346, 16)
    r:SetPoint("TOPLEFT", 10, -28 - (i - 1) * 17)
    r:SetHighlightTexture("Interface\\Buttons\\UI-Listbox-Highlight2", "ADD")
    r.icon = r:CreateTexture(nil, "ARTWORK")
    r.icon:SetSize(14, 14)
    r.icon:SetPoint("LEFT", 2, 0)
    r.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    r.text = H.Text(r, "GameFontHighlightSmall", "", 210)
    r.text:SetPoint("LEFT", 20, 0)
    if r.text.SetWordWrap then r.text:SetWordWrap(false) end
    r.right = H.Text(r, "GameFontHighlightSmall", "", 120, "RIGHT")
    r.right:SetPoint("RIGHT", -2, 0)
    if r.right.SetWordWrap then r.right:SetWordWrap(false) end
    r:SetScript("OnClick", function(self) if ns.Lunario then ns.Lunario.Show(self.id) end end)
    v.cac[i] = r
  end

  -- news
  -- (shorter, with fewer lines, when the top is taken)
  local c = H.Box2(v, 368, Home.NEWS_H - Home.BAND_TAKES, 368, Home.NEWS_H)
  c:SetPoint("TOPLEFT", 0, -192 - Home.CAC_H)
  v.newsBox = c
  v.newsTitle = Title(c, "Notizie")
  v.news = {}
  for i = 1, 9 do
    local r = CreateFrame("Frame", nil, c)
    r:SetSize(344, 16)
    r:SetPoint("TOPLEFT", 12, -30 - (i - 1) * 17)
    r:EnableMouse(true)
    r.text = H.Text(r, "GameFontHighlightSmall", "", 290)
    r.text:SetPoint("LEFT", 0, 0)
    if r.text.SetWordWrap then r.text:SetWordWrap(false) end
    r.when = H.Text(r, "GameFontDisableSmall", "", 52, "RIGHT")
    r.when:SetPoint("RIGHT", 0, 0)
    r:SetScript("OnEnter", function(self) if self.full then H.Tip(self, { self.full }) end end)
    r:SetScript("OnLeave", H.HideTip)
    v.news[i] = r
  end

  -- this week
  local d = H.Box2(v, 368, 268 - Home.BAND_TAKES, 368, 268)
  d:SetPoint("TOPLEFT", 376, -184)
  v.weekBox = d
  v.weekTitle = Title(d, "'Sta settimana")
  v.week = {}
  for i = 1, 9 do
    local l = H.Text(d, "GameFontHighlightSmall", "", 344)
    l:SetPoint("TOPLEFT", 12, -30 - (i - 1) * 17)
    if l.SetWordWrap then l:SetWordWrap(false) end
    v.week[i] = l
  end
  -- my piotte of the week: from the tombola, and from all the rest (schedina, sfide, taje, gufate...)
  v.tomb = H.Text(d, "GameFontHighlightSmall", "", 344)
  v.tomb:SetPoint("TOPLEFT", d, "BOTTOMLEFT", 12, 77)
  -- the piotte for the hours played in a group with the patto: they're not winnings, so apart from er resto
  v.paga = H.Text(d, "GameFontHighlightSmall", "", 170, "RIGHT")
  v.paga:SetPoint("TOPRIGHT", d, "BOTTOMRIGHT", -12, 77)
  v.rest = H.Text(d, "GameFontHighlightSmall", "", 344)
  v.rest:SetPoint("TOPLEFT", d, "BOTTOMLEFT", 12, 62)
  -- (no Botteghino button: it's the tab right under)
  v.bullBtn = H.Btn(d, "Bollettino", 84, function() Home.ShowBulletin(true) end, 20)
  v.bullBtn:SetPoint("BOTTOMLEFT", 12, 10)
  v.shareBtn = H.Btn(d, "Condividi", 84, function() if ns.Extras then ns.Extras.ShowShare() end end, 20)
  v.shareBtn:SetPoint("LEFT", v.bullBtn, "RIGHT", 6, 0)

  -- the top, when somebody paid for it (Sfizi.lua): er cartellone, big letters; er paparazzo, a member and one of
  -- his numbers. Alone, the whole width; both, half each
  v.cbBox = H.Box2(v, 368, Home.BAND, 744, Home.BAND)
  v.cbText = v.cbBox:CreateFontString(nil, "OVERLAY")
  v.cbText:SetPoint("CENTER", v.cbBox, "CENTER", 0, 6)
  v.cbText:SetJustifyH("CENTER")
  if v.cbText.SetJustifyV then v.cbText:SetJustifyV("MIDDLE") end
  v.cbBy = H.Text(v.cbBox, "GameFontDisableSmall", "", 340, "RIGHT")
  v.cbBy:SetPoint("BOTTOMRIGHT", -12, 8)
  if v.cbBy.SetWordWrap then v.cbBy:SetWordWrap(false) end
  v.cbBox:Hide()
  v.pzBox = H.Box2(v, 368, Home.BAND, 744, Home.BAND)
  v.photo = Home.BuildPhoto(v.pzBox)
  v.pzBox:Hide()
end

-- er paparazzo's photo: his face in a slot, "Paparazzato:" and his name, the number chosen with his place in the
-- patto, this week's and who took it, in the Baretto (the Botteghino shows the small one of the screen)
function Home.BuildPhoto(parent)
  local f = CreateFrame("Frame", nil, parent)
  f:SetAllPoints()
  f.face = Home.FaceSlot(f, 50)
  f.face:SetPoint("TOPLEFT", 16, -11)
  f.name = H.Text(f, "GameFontNormalLarge", "", 600)
  f.name:SetPoint("TOPLEFT", 80, -9)
  if f.name.SetWordWrap then f.name:SetWordWrap(false) end
  f.metric = H.Text(f, "GameFontHighlight", "", 600)
  f.metric:SetPoint("TOPLEFT", 80, -29)
  if f.metric.SetWordWrap then f.metric:SetWordWrap(false) end
  f.line = H.Text(f, "GameFontHighlightSmall", "", 600)
  f.line:SetPoint("TOPLEFT", 80, -48)
  if f.line.SetWordWrap then f.line:SetWordWrap(false) end
  return f
end
-- x = { g = his guid, m = the number's key, by = who paid (nil: not taken yet), at = when }
function Home.FillPhoto(f, x, width)
  local state = ns.state
  local m = x and state and state.members[x.g]
  local w = math.max(120, (width or 368) - 92)
  f.name:SetWidth(w) f.metric:SetWidth(w) f.line:SetWidth(w)
  Home.SetFace(f.face, m and x.g, m, "Interface\\Icons\\INV_Misc_Spyglass_02")
  if not m then
    f.name:SetText(GREY .. "Er paparazzo|r")
    f.metric:SetText(GREY .. "Scegli chi e che numero.|r")
    f.line:SetText("")
    return
  end
  f.name:SetText("|cffff8000Paparazzato:|r " .. Colored(m) .. (x.g == ns.recordGuid and " |cffffd100(tu)|r" or ""))
  local ph = x.m and ns.Progress and ns.Progress.PhotoOf(x.m, m)
  if not x.m then
    f.metric:SetText(GREY .. "Scegli che numero.|r")
  elseif ph then
    local place = ph.place and ph.of and ph.of > 1 and (ph.place == 1 and ", |cffffd100er primo der patto|r" or (", er " .. ph.place .. "º su " .. ph.of)) or ""
    f.metric:SetText("|cffffd100" .. ph.title .. ":|r |cffffffff" .. tostring(ph.text) .. "|r" .. place)
  else
    f.metric:SetText(GREY .. "Er numero nun se trova.|r")
  end
  local bits = {}
  if ph and ph.week then bits[#bits + 1] = "'Sta settimana: " .. tostring(ph.week) .. "." end
  local by = x.by and state.members[x.by]
  if by then
    local left = math.max(60, (x.at or 0) + 86400 - U.Now())
    bits[#bits + 1] = "Foto de " .. Colored(by) .. ", " .. (left >= 3600 and ("ancora " .. math.floor(left / 3600 + 0.5) .. " h") or ("ancora " .. math.floor(left / 60) .. " min")) .. "."
  end
  f.line:SetText(table.concat(bits, "  "))
end

----------------------------------------------------------------------
-- refresh
----------------------------------------------------------------------
local function CapAdvice(st, rec)
  if not st then return GREY .. "Scegli la squadra (tab Squadre) pe' vede er cap tuo.|r" end
  if not st.started then
    return "Er patto parte tra " .. U.Until(ns.state.settings.start - U.Now()) .. ". Intanto: fatte er personaggio, entra in gilda co' l'amichi e invitali (/patto invita Nome)."
  end
  if st.lifted then return "Niente più cap: vai ar 60!" end
  local s, d = M.PlayerState(rec and rec.lv, st.cap)
  if s == "over" then
    return "|cffff4040Sei sopra er cap de " .. d .. (d == 1 and " livello" or " livelli") .. ": fermete!|r Niente quest e niente mostri finché nun te raggiungono. Professioni, pesca o 'n alt."
  elseif s == "at" then
    return "|cff40ff40Sei ar cap.|r Pe' nun scappà: dungeon co' l'amichi più bassi, professioni, pesca (la tombola ringrazia) o 'n alt. Occhio a l'XP: consegna le quest dopo."
  elseif s == "behind" then
    local left = M.HoursToCap(ns.state.settings, st.week, rec.lv, rec.xp, rec.xpm, st.cap)
    local untilUnlock = st.unlockAt and (st.unlockAt - U.Now()) or 0
    return "Te " .. (d == 1 and "manca 1 livello" or ("mancano " .. d .. " livelli")) .. ": circa " .. U.Hours(left) .. " de gioco ar ritmo der patto" ..
      (untilUnlock > 0 and (", e er prossimo cap se sblocca tra " .. U.Until(untilUnlock)) or "") .. "."
  end
  return ""
end

-- er cartellone's letters: as big as fit (two lines at most)
local CB_SIZES = { 26, 22, 18, 15 }
local function CartelloneText(v, text, width)
  local font = (GameFontNormal and GameFontNormal.GetFont and GameFontNormal:GetFont()) or "Fonts\\FRIZQT__.TTF"
  v.cbText:SetWidth(width)
  for _, size in ipairs(CB_SIZES) do
    v.cbText:SetFont(font, size, "")
    v.cbText:SetText(text)
    local h = tonumber(v.cbText.GetStringHeight and v.cbText:GetStringHeight()) or 0
    if h <= Home.BAND - 26 then break end
  end
  v.cbText:SetTextColor(1, 0.82, 0)
  if v.cbText.SetShadowOffset then v.cbText:SetShadowOffset(1, -1) v.cbText:SetShadowColor(0, 0, 0, 1) end
end

-- the top band: who's there, and the boxes under it moved down (the bottom ones shorter, with fewer lines)
local function Band(v)
  local SZ = ns.Sfizi
  local cb = SZ and SZ.Active("cb")
  local pz = SZ and SZ.Active("pz")
  local taken = (cb or pz) and Home.BAND_TAKES or 0
  local function put(box, x, y) box:ClearAllPoints() box:SetPoint("TOPLEFT", x, y - taken) end
  put(v.capBox, 0, 0) put(v.onBox, 376, 0)
  if v.roadBox then put(v.roadBox, 0, 0) end
  put(v.crownBox, 376, -100) put(v.cacBox, 0, -184)
  put(v.newsBox, 0, -192 - Home.CAC_H) put(v.weekBox, 376, -184)
  v.newsBox:SetBig(taken == 0)
  v.weekBox:SetBig(taken == 0)
  -- the lines that fit
  v.newsFit = math.floor((Home.NEWS_H - taken - 52) / 17) + 1
  v.weekFit = math.floor(((taken == 0 and 268 or 268 - taken) - 30 - 79 - 12) / 17) + 1
  local both = cb and pz
  if cb then
    v.cbBox:ClearAllPoints()
    v.cbBox:SetPoint("TOPLEFT", 0, 0)
    v.cbBox:SetBig(not both)
    local width = (both and 368 or 744) - 24
    CartelloneText(v, cb.x.t or "", width)
    local by = ns.state.members[cb.g]
    local left = math.max(60, cb.at + 86400 - U.Now())
    v.cbBy:SetText("Er cartellone de " .. (by and Colored(by) or "?") .. ", ancora " .. (left >= 3600 and (math.floor(left / 3600 + 0.5) .. " h") or (math.floor(left / 60) .. " min")))
    v.cbBox:Show()
  else
    v.cbBox:Hide()
  end
  if pz then
    v.pzBox:ClearAllPoints()
    v.pzBox:SetPoint("TOPLEFT", both and 376 or 0, 0)
    v.pzBox:SetBig(not both)
    Home.FillPhoto(v.photo, { g = pz.x.g, m = pz.x.m, by = pz.g, at = pz.at }, both and 368 or 744)
    v.pzBox:Show()
  else
    v.pzBox:Hide()
  end
end

local function Refresh(v)
  local state = ns.state
  local rec = ns.MyRecord()
  local st = ns.MyStatus()
  local list = UI.Members()
  Band(v)
  local road = v.roadBox and ns.Strada.On() or false
  v.capBox:SetShown(not road)
  if v.roadBox then v.roadBox:SetShown(road) end
  if road then ns.Strada.Refresh(v) end
  -- my cap
  local team = st and st.team
  v.team:SetText(team and team.name or "")
  if st and not st.lifted then
    v.capBig:SetText("Cap " .. st.cap)
    v.capState:SetText(st.started and H.StateText(rec and rec.lv, st.cap) or (GREY .. "se parte tra " .. U.Until(state.settings.start - U.Now()) .. "|r"))
    local future = {}
    for _, r in ipairs(st.rows or {}) do if r.cap and r.cap > st.cap and #future < 8 then future[#future + 1] = r.cap end end
    v.bar:Set(H.Position(rec or {}), st.cap, future)
    v.bar:Show()
    v.next:SetText(st.nextCap and st.nextCap > st.cap and ("Prossimo cap |cffffffff" .. st.nextCap .. "|r, " .. U.When(st.unlockAt) .. " (tra " .. U.Until(st.unlockAt - U.Now()) .. ")") or "")
  elseif st and st.lifted then
    v.capBig:SetText("Niente cap")
    v.capState:SetText("|cff40ff40se va ar 60|r")
    v.bar:Hide()
    v.next:SetText("")
  else
    v.capBig:SetText("")
    v.capState:SetText("")
    v.bar:Hide()
    v.next:SetText("")
  end
  v.tip:SetText(CapAdvice(st, rec))
  -- the caciare to come (a short count, to fit the column: "1g 20h", "23h 29m", "12 min")
  local function Left(sec)
    local m = math.max(0, math.floor(sec / 60))
    local d, h, mm = math.floor(m / 1440), math.floor((m % 1440) / 60), m % 60
    if d > 0 then return d .. "g" .. (h > 0 and (" " .. h .. "h") or "") end
    if h > 0 then return h .. "h" .. (mm > 0 and (" " .. mm .. "m") or "") end
    return mm .. " min"
  end
  local L = ns.Lunario
  local up = L and L.Upcoming() or {}
  local open = 0
  local now = U.Now()
  for _, e in ipairs(up) do local _, _, mine = L.Answers(e) if mine == nil and L.State(e, now) == "prossimo" then open = open + 1 end end
  v.cacTitle:SetText("Caciare" .. (open > 0 and (" |cffff8000(" .. open .. (open == 1 and " nova" or " nove") .. ")|r") or "")
    .. (#up > Home.CAC and (GREY .. "  e artre " .. (#up - Home.CAC) .. "|r") or ""))
  for i, r in ipairs(v.cac) do
    local e = up[i]
    if e then
      local yes, _, mine = L.Answers(e)
      local live = L.State(e, now) == "incorso"
      r.id = e.id
      r.icon:SetTexture((L.KINDS[e.k] or L.KINDS.al).icon)
      r.icon:Show()
      r.text:SetText(GREY .. L.DayWord(e.t, now) .. " " .. U.HM(e.t) .. "|r " .. (mine == 1 and "|cffffd100" or "|cffffffff") .. e.n .. "|r " .. GREY .. "(" .. #yes .. ")|r")
      local right
      if live then right = (mine == 1 or mine == 2) and "|cff20ff20mo'! vai|r" or "|cff20ff20mo'|r"
      elseif mine == 1 then right = "|cff20ff20tra " .. Left(e.t - now) .. "|r"
      elseif mine == 2 then right = "|cffffd100forse, tra " .. Left(e.t - now) .. "|r"
      elseif mine == nil then right = "|cffff8000nova: ce stai?|r"
      else right = GREY .. "nun ce vai|r" end
      r.right:SetText(right)
      r:Show()
    else
      r.id = nil
      r.icon:Hide()
      r.text:SetText(i == 1 and (GREY .. "Gnente in programma.|r") or "")
      r.right:SetText("")
      r:SetShown(i == 1)
    end
  end

  -- online now: me first, then by level
  local on = {}
  for _, m in ipairs(list) do if H.Online(m) then on[#on + 1] = m end end
  table.sort(on, function(x, y)
    if (x.guid == ns.recordGuid) ~= (y.guid == ns.recordGuid) then return x.guid == ns.recordGuid end
    return (x.lv or 0) > (y.lv or 0)
  end)
  v.onTitle:SetText("Mo' online |cffffffff(" .. #on .. ")|r")
  for i, r in ipairs(v.online) do
    local m = on[i]
    if m then
      local mst = m.team and P.HasSettings(state) and M.Status(state.settings, m.team, U.Now())
      r.name:SetText(Colored(m))
      r.lv:SetText("Liv " .. tostring(m.lv or "?") .. (mst and mst.started and not mst.lifted and (" " .. ShortState(m.lv, mst.cap)) or ""))
      r.zone:SetText(m.zone or "")
    else
      r.name:SetText(i == 1 and (GREY .. "Nessuno, pe' mo'.|r") or "")
      r.lv:SetText("")
      r.zone:SetText("")
    end
  end
  if #on > #v.online then v.online[#v.online].zone:SetText("e artri " .. (#on - #v.online + 1)) end

  -- Re de la gogna: his face, his name, how long it has left, whom he took it from; the challengers he beat, the
  -- piotte, the polli
  local S = ns.Sfide
  local crown = S and S.Crown and S.Crown()
  local king = crown and state.members[crown.g]
  KingFace(v, king and crown.g, king)
  if king then
    local now = U.Now()
    v.crownName:SetText(Colored(king) .. (crown.g == ns.recordGuid and " |cffffd100(tu)|r" or ""))
    local left = math.max(60, crown.til - now)
    local when = left >= 86400 and (math.floor(left / 86400 + 0.5) .. " g") or left >= 3600 and (math.floor(left / 3600 + 0.5) .. " h") or (math.floor(left / 60) .. " m")
    local beat = crown.beat and state.members[crown.beat]
    v.crownLine:SetText("Scade tra " .. when .. (beat and (".  L'ha levata a " .. Colored(beat) .. ".") or "."))
    local paid = 0
    for _, d in ipairs(crown.defs or {}) do if d.paid then paid = paid + 1 end end
    local GOLDC = "|cffffd100"
    v.crownStats:SetText(GOLDC .. "Sfidanti stesi:|r " .. #(crown.defs or {}) .. "   " .. GOLDC .. "Piotte:|r " .. (paid > 0 and ("|cff20ff20+" .. paid * (S.CROWN_PAY or 100) .. "|r") or "0")
      .. "   " .. GOLDC .. "Pollo:|r " .. ((crown.polli or 0) > 0 and ("|cffff4040" .. crown.polli .. "|r") or "0"))
  else
    v.crownName:SetText(GREY .. "Nessuno: la corona è libera.|r")
    v.crownLine:SetText(GREY .. "Se la pija chi vince la prossima gogna.|r")
    v.crownStats:SetText("")
  end

  -- news
  local news = ns.News and ns.News.List() or {}
  for i, r in ipairs(v.news) do
    local n = i <= (v.newsFit or #v.news) and news[i]
    r:SetShown(i <= (v.newsFit or #v.news))
    if n then
      r.text:SetText(n.t)
      r.when:SetText(U.Ago(U.Now() - (n.at or 0)))
      r.full = n.t
    else
      r.text:SetText(i == 1 and (GREY .. "Ancora gnente.|r") or "")
      r.when:SetText("")
      r.full = nil
    end
  end

  -- this week
  local testing = ns.Tombola and ns.Tombola.Testing()
  local wk = (testing and ns.Tombola.Week()) or (P.HasSettings(state) and M.WeekIndex(state.settings, U.Now())) or 0
  local lines = {}
  local function add(label, m, text) if m then lines[#lines + 1] = label .. ": " .. Colored(m) .. " " .. GREY .. text .. "|r" end end
  if wk >= 1 then
    local m, val = Leader(list, function(x) return W(x, wk, "ding") end)
    add("Più livelli", m, "+" .. tostring(val))
    m, val = Leader(list, function(x) return W(x, wk, "q") end)
    add("Più quest", m, tostring(val))
    m, val = Leader(list, function(x) return W(x, wk, "pt") end)
    add("Più ore", m, val and Hours(val) or "")
    m, val = Leader(list, function(x) return W(x, wk, "g") end)
    add("Più sordi", m, val and Gold(val) or "")
    m, val = Leader(list, function(x) return ns.Fun and ns.Fun.LuckOf(x, "w") or 0 end)
    add("Più fortunato", m, m and (W(m, wk, "lb") .. " blu, " .. W(m, wk, "le") .. " epici") or "")
    m, val = Leader(list, function(x) return W(x, wk, "dt") end)
    add("Più morti", m, tostring(val))
    m, val = Leader(list, function(x) return W(x, wk, "rk") end)
    add("Più rari", m, tostring(val))
    m, val = Leader(list, function(x) return W(x, wk, "dg") end)
    add("Più dungeon", m, tostring(val))
    m, val = Leader(list, function(x) return W(x, wk, "hw") end)
    add("Più ammazzati pe' strada", m, tostring(val))
  end
  if #lines == 0 then lines[1] = GREY .. (wk >= 1 and "Ancora gnente 'sta settimana." or "Se comincia quanno parte er patto.") .. "|r" end
  for i, l in ipairs(v.week) do l:SetText(i <= (v.weekFit or #v.week) and lines[i] or "") end
  local TB = ns.Tombola
  local sc = TB and rec and TB.Score(rec)
  local GOLDC = "|cffffd100"
  if sc then
    v.tomb:SetText(GOLDC .. "Tombola:|r " .. sc.cells .. "/9 caselle" .. (sc.full and " |cff20ff20TOMBOLA!|r" or "") .. "  |cff20ff20+" .. sc.points .. "|r " .. TB.Coin(12))
    -- the rest of the week, from li scontrini (an open bet counts what it took)
    local from = TB.WeekStart(math.max(1, wk))
    local net = 0
    for _, x in ipairs(TB.Ledger()) do
      if x.k ~= "st" and x.k ~= "tp" and x.k ~= "tb" and x.k ~= "gp" and x.k ~= "qt" and x.k ~= "cu" and (x.at or 0) >= from then net = net + (x.g or 0) - (x.s or 0) end
    end
    -- playing together and quests turned in together: those of this week
    local gt = rec.stats and rec.stats.t and rec.stats.t.gp or 0
    local hourS = TB.GROUP_HOUR or 3600
    local paga = math.floor(gt / hourS) - math.floor(math.max(0, gt - W(rec, wk, "gp")) / hourS)
    paga = paga + W(rec, wk, "qt") * (TB.QUEST_PIOTTE or 10) + W(rec, wk, "qp")
    -- (who's behind: what catching up gave this week)
    local cu = W(rec, wk, "cu")
    local behind = ns.T and ns.T.Behind and ns.T.Behind()
    v.paga:SetText(GOLDC .. "Paghetta pe' giocà assieme:|r " .. (paga > 0 and ("|cff20ff20+" .. paga) or (GREY .. "0")) .. "|r " .. TB.Coin(12)
      .. ((behind or cu > 0) and ("  " .. GOLDC .. "Pe' recuperà:|r " .. (cu > 0 and ("|cff20ff20+" .. cu) or (GREY .. "0")) .. "|r " .. TB.Coin(12)) or ""))
    v.rest:SetText(GOLDC .. "Er resto:|r schedina, sfide, taje, gufate  " .. (net > 0 and "|cff20ff20+" or net < 0 and "|cffff4040" or GREY) .. net .. "|r " .. TB.Coin(12))
  else
    v.tomb:SetText("") v.rest:SetText("") v.paga:SetText("")
  end
  v.bullBtn:SetEnabled(wk >= 2 or testing)
end

UI.AddView("casa", "Baretto", Build, Refresh, true)

-- Er Bollettino lives in Bollettino.lua
