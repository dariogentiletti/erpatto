-- Er Patto (li testi e li dati de 'sto file stanno in Fogli.lua)
local Fgl, ns = ...
Fgl = ns.Fogli
local U = ns.U
 local M = {}
ns.Registro = M

M.MAX = 400
 local floor, sqrt, sin, cos, max, min = math.floor, math.sqrt, math.sin, math.cos, math.max, math.min
 local function H() return ns.UI and ns.UI.H end
 local function Now() return (GetTime and GetTime()) or 0 end
 local function P(v, k) return U.Plain(v, k) end

local function UnitIs(u, name)
  if type(name) ~= "string" then return false end
  local full, first = U.FullName(u), P(UnitName and UnitName(u), "string")
  name = U.Short(name)
  return (full ~= nil and U.Short(full) == name) or (first ~= nil and U.Short(first) == name)
end
 local function B(v)
  if U.IsSecret and U.IsSecret(v) then return nil end
  if v == true or v == 1 then return true end
  if v == false or v == nil or v == 0 then return false end
  return nil
 end
 M.B = B
 local function DB()
  if not ns.db then return nil end
  ns.db.miss = type(ns.db.miss) == "table" and ns.db.miss or {}
  local d = ns.db.miss
  d.log = type(d.log) == "table" and d.log or {}
  return d
 end
 local function Clock() return (date and date(Fgl[1122])) or "" end
 local function R1(x) return x and floor(x * 10 + 0.5) / 10 or nil end
 local function R2(x) return x and floor(x * Fgl[1197] + 0.5) / 10 or nil end

function M.NpcId(guid)
  guid = P(guid, "string")
  if not guid then return nil end
  local kind, id = guid:match(Fgl[807])
  if not id then return nil end
  return tonumber(id), kind
 end

function M.Where()
  local w = {}
  local m = C_Map and C_Map.GetBestMapForUnit and P(C_Map.GetBestMapForUnit("player"), "number")
  w.m = m
  if m and C_Map.GetPlayerMapPosition then
    local p = C_Map.GetPlayerMapPosition(m, "player")
    if p then
      local x, y
      if p.GetXY then x, y = p:GetXY() else x, y = p.x, p.y end
      w.x, w.y = P(x, "number"), P(y, "number")
    end
  end
  if UnitPosition then
    local wy, wx, wz, inst = UnitPosition("player")
    w.wx, w.wy, w.wz, w.inst = P(wx, "number"), P(wy, "number"), P(wz, "number"), P(inst, "number")
  end
  w.zone = P(GetZoneText and GetZoneText(), "string")
  w.sub = P(GetSubZoneText and GetSubZoneText(), "string")
  return w
 end
 function M.WhereText(w)
  w = w or M.Where()
  local s = (w.zone or "?") .. ((w.sub and w.sub ~= "") and (" / " .. w.sub) or "")
  if w.m then s = s .. " [" .. w.m .. "]" end
  if w.x and w.y then s = s .. " " .. R2(w.x) .. " " .. R2(w.y) else s = s .. Fgl[1796] end
  if w.wz and w.wz ~= 0 then s = s .. Fgl[442] .. R1(w.wz) end
  return s
 end
 local function Yards(a, b)
  if not (a and b and a.wx and b.wx and a.wy and b.wy) then return nil end
  if a.inst and b.inst and a.inst ~= b.inst then return nil end
  local dx, dy = a.wx - b.wx, a.wy - b.wy
  return sqrt(dx * dx + dy * dy)
end
 M.Yards = Yards

local panel
 function M.Log(kind, msg)
  local d = DB()
  if not d then return end
  local line = Clock() .. " " .. kind .. ": " .. tostring(msg or "")
  if #line > 220 then line = line:sub(1, 220) end
  d.log[#d.log + 1] = line
  while #d.log > M.MAX do table.remove(d.log, 1) end
  if panel and panel:IsShown() then M.Draw() end
 end

local LINES = 13
 local function BuildPanel()
  local h = H()
  panel = h.Box(UIParent, 360, 40 + LINES * 13 + 26)
  panel:SetFrameStrata("MEDIUM")
  panel:SetMovable(true)
  panel:EnableMouse(true)
  panel:RegisterForDrag("LeftButton")
  panel:SetScript("OnDragStart", function(self) self:StartMoving() end)
  panel:SetScript("OnDragStop", function(self)
    self:StopMovingOrSizing()
    local p, _, rp, x, y = self:GetPoint()
    local d = DB()
    if d then d.pt = { p, rp, x, y } end
  end)
  local d = DB()
  local pt = d and d.pt
  if type(pt) == "table" and pt[1] then panel:SetPoint(pt[1], UIParent, pt[2], pt[3], pt[4]) else panel:SetPoint("TOPLEFT", UIParent, "TOPLEFT", 40, -160) end
  panel.title = panel:CreateFontString(nil, "OVERLAY", "GameFontNormal")
  panel.title:SetPoint("TOPLEFT", 12, -10)
  panel.title:SetText(Fgl[1072])
  panel.x = h.CloseX(panel, function() M.Stop() end)
  panel.head = panel:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  panel.head:SetPoint("TOPLEFT", 12, -28)
  panel.head:SetWidth(336)
  panel.head:SetJustifyH("LEFT")
  panel.lines = {}
  for i = 1, LINES do
    local l = panel:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    l:SetPoint("TOPLEFT", 12, -46 - (i - 1) * 13)
    l:SetWidth(336)
    l:SetJustifyH("LEFT")
    if l.SetWordWrap then l:SetWordWrap(false) end
    l:SetTextColor(0.8, 0.8, 0.8)
    panel.lines[i] = l
  end
 end
 local fight
 local aloe
function M.Draw()
  if not panel then return end
  local w = M.Where()
  local head = M.WhereText(w)
  if aloe then head = head .. Fgl[1669] .. R1(Now() - aloe.t0) .. Fgl[1092] .. (aloe.renew > 0 and (Fgl[532] .. aloe.renew) or "") end
  panel.head:SetText(head)
  local log = (DB() or {}).log or {}
  for i = 1, LINES do
    local x = log[#log - LINES + i]
    panel.lines[i]:SetText(x or "")
  end
 end

local platano = { [130] = true, [Fgl[432]] = true, [Fgl[344]] = true, [Fgl[1617]] = true }
local function IsSlow(name, id)
  if id and platano[id] then return true end
  name = name and name:lower() or ""
  return name:find(Fgl[14], 1, true) or name:find(Fgl[409], 1, true) or name:find(Fgl[1199], 1, true) or name:find(Fgl[882], 1, true)
end
 M.IsSlow = IsSlow
 function M.Zucca()
  local out = {}
  for i = 1, 40 do
    local name, id, exp
    if C_UnitAuras and C_UnitAuras.GetAuraDataByIndex then
      local a = C_UnitAuras.GetAuraDataByIndex("player", i, "HELPFUL")
      if not a then break end
      name, id, exp = a.name, a.spellId, a.expirationTime
    elseif UnitBuff then
      local n, _, _, _, _, e, _, _, _, sid = UnitBuff("player", i)
      if not n then break end
      name, id, exp = n, sid, e
    else
      break
    end
    name, id, exp = P(name, "string"), P(id, "number"), P(exp, "number")
    if name then out[id or name] = { name = name, id = id, exp = exp or 0 } end
  end
  return out
 end
 local lampone = {}
local lattuga = {}
function M.OnAura()
  local now = M.Zucca()
  for k, b in pairs(now) do
    local old = lampone[k]
    local abete = IsSlow(b.name, b.id)
    if not old then
      if aloe and abete then aloe.renew = aloe.renew + 1 aloe[Fgl[681]][b.name] = true end
      if (abete or not fight) and (not lattuga[k] or Now() - lattuga[k] > 10) then
        lattuga[k] = Now()
        M.Log(Fgl[548], b.name .. " (" .. tostring(b.id or "?") .. ")" .. (aloe and Fgl[403] or ""))
      end
    elseif b.exp > (old.exp or 0) + 1 then
      if aloe and abete then aloe.renew = aloe.renew + 1 aloe[Fgl[681]][b.name] = true end
      if abete or aloe then M.Log(Fgl[548], b.name .. Fgl[2136] .. (aloe and Fgl[403] or "")) end
    end
  end
  lampone = now
 end

function M.Croco()
  local f = IsFalling and B(IsFalling())
  if f and not aloe then
    local w = M.Where()
    aloe = { t0 = Now(), from = w, [Fgl[681]] = {}, renew = 0, zmax = w.wz, zmin = w.wz }
    for _, b in pairs(lampone) do if IsSlow(b.name, b.id) then aloe[Fgl[681]][b.name] = true end end
  elseif aloe then
    local w = M.Where()
    if w.wz and w.wz ~= 0 then aloe.zmax = max(aloe.zmax or w.wz, w.wz) aloe.zmin = min(aloe.zmin or w.wz, w.wz) end
    if not f then
      local dur = Now() - aloe.t0
      if dur >= 1.5 then
        local names = {}
        for n in pairs(aloe[Fgl[681]]) do names[#names + 1] = n end
        local ruta = UnitIsDeadOrGhost and B(UnitIsDeadOrGhost("player"))
        local s = R1(dur) .. Fgl[359] .. M.WhereText(aloe.from) .. Fgl[213] .. M.WhereText(w)
        local yd = Yards(aloe.from, w)
        if yd then s = s .. ", " .. floor(yd) .. Fgl[2274] end
        if aloe.zmax and aloe.zmin and aloe.zmax ~= aloe.zmin then s = s .. ", " .. R1(aloe.zmax - aloe.zmin) .. Fgl[1688] end
        if #names > 0 then s = s .. Fgl[1297] .. table.concat(names, " ") .. " (" .. aloe.renew .. Fgl[2243] end
        if ruta then s = s .. Fgl[1118] end
        M.Log(Fgl[1199], s)
      end
      aloe = nil
    end
  end
 end

local function Unit(u)
  local g = P(UnitGUID and UnitGUID(u), "string")
  if not g then return nil end
  local id, kind = M.NpcId(g)
  local t = { guid = g, id = id, kind = kind }
  t.name = P(UnitName and UnitName(u), "string")
  t.lv = P(UnitLevel and UnitLevel(u), "number")
  t.cl = P(UnitClassification and UnitClassification(u), "string")
  t.react = P(UnitReaction and UnitReaction(u, "player"), "number")
  if UnitIsDead then t[Fgl[591]] = B(UnitIsDead(u)) end
  if UnitAffectingCombat then t.fight = B(UnitAffectingCombat(u)) end
  t.hp = P(UnitHealth and UnitHealth(u), "number")

  if CheckInteractDistance and not (InCombatLockdown and InCombatLockdown()) then
    local ok, r = pcall(CheckInteractDistance, u, 3)
    if ok then t.near = B(r) end
  end
  if UnitDetailedThreatSituation then
    local ok, lilla, status = pcall(UnitDetailedThreatSituation, "player", u)
    if ok then t.aggro = B(lilla) t.threat = P(status, "number") end
  end
  return t
 end
 M.Unit = Unit
 local function UnitText(t)
  if not t then return Fgl[201] end
  local s = (t.name or "?") .. " (" .. tostring(t.kind or "?") .. " " .. tostring(t.id or "?") .. ")"
  if t.lv then s = s .. Fgl[303] .. t.lv end
  if t.cl and t.cl ~= Fgl[2055] then s = s .. " " .. t.cl end
  if t.react then s = s .. Fgl[82] .. t.react end
  s = s .. (t.hp and "" or Fgl[1583])
  if t.near ~= nil then s = s .. (t.near and Fgl[1530] or Fgl[1801]) end
  return s
 end

function M.OnTarget()
  local t = Unit("target")
  M.Log(Fgl[47], UnitText(t))
end
 function M.FightStart()
  local t = Unit("target")
  fight = { t0 = Now(), from = M.Where(), who = t and t.name, [Fgl[785]] = Now() }
  M.Log(Fgl[227], Fgl[2214] .. UnitText(t))
end
 function M.FightTick()
  if not fight or Now() - fight[Fgl[785]] < 10 then return end
  fight[Fgl[785]] = Now()
  local t = Unit("target")
  local yd = Yards(fight.from, M.Where())
  local s = R1(Now() - fight.t0) .. Fgl[770] .. (yd and (floor(yd) .. Fgl[1843]) or Fgl[1089]) .. Fgl[1856] .. UnitText(t)
  if t then
    s = s .. (t[Fgl[591]] == nil and Fgl[15] or (t[Fgl[591]] and Fgl[2232] or Fgl[178])) .. (t.fight == nil and Fgl[820] or (t.fight and Fgl[2241] or Fgl[1726]))
    if t.aggro ~= nil then s = s .. (t.aggro and Fgl[217] or Fgl[707]) end
  end
  M.Log(Fgl[1106], s)
end
 function M.FightEnd()
  if not fight then return end
  local yd = Yards(fight.from, M.Where())
  M.Log(Fgl[227], Fgl[105] .. R1(Now() - fight.t0) .. Fgl[1092] .. (yd and (", " .. floor(yd) .. Fgl[1843]) or "") .. Fgl[686] .. M.WhereText())
  fight = nil
 end

local rovo = Fgl[715]

local ASK = Fgl[959]
M.Cappero, M.ASK = rovo, ASK
 local function Red(t) t:SetVertexColor(1, 0.18, 0.12) end

local QART = { { Fgl[2019], 256, 256, 0, 0 }, { Fgl[1237], 128, 256, 256, 0 },
  { Fgl[1690], 256, 256, 0, 256 }, { Fgl[1469], 128, 256, 256, 256 } }

M.Limone = { 18, 74, 322, 407 }
M.RED = { 1, 0.74, 0.72 }

M.Tamerice = { file = Fgl[72], tc = { 4 / 256, 234 / 256, 37 / 512, 261 / 512 },
  w = 250, h = 243, x = 170, y = 262, color = { 0.45, 0.07, 0.05 }, alpha = 0.1 }

M.SLOTS = { [Fgl[1714]] = { 21, 80, 110 }, decline = { -46, 80, 90 }, h = 21, top = 411 }

M.BAR = { col = 70, y0 = 409, y1 = 435, x0 = 21, x1 = 338 }
function M.BarRail(f, x0, x1, atY, dx)
  local B, art = M.BAR, QART[3]
  local t = f:CreateTexture(nil, "BACKGROUND", nil, 3)
  t:SetTexture(art[1])
  t:SetTexCoord((B.col + 0.25) / art[2], (B.col + 0.75) / art[2], (B.y0 - art[5]) / art[3], (B.y1 - art[5]) / art[3])
  t:SetSize(x1 - x0, B.y1 - B.y0)
  t:SetPoint("TOPLEFT", x0 + (dx or 0), -atY)
  return t
 end
 local function HasArt(t, file)
  local ok, res = pcall(t.SetTexture, t, file)
  local found = ok and res ~= false
  if found and t.GetTextureFileID then
    local ok2, id = pcall(t.GetTextureFileID, t)
    if ok2 and (id == nil or id == 0) then found = false end
  end
  return found
 end

local function agrifoglio(f)
  local x0, y0, x1, y1 = M.Limone[1], M.Limone[2], M.Limone[3], M.Limone[4]
  local out = {}
  for _, a in ipairs(QART) do
    local ax0, ay0, ax1, ay1 = a[4], a[5], a[4] + a[2], a[5] + a[3]
    local ix0, iy0, ix1, iy1 = max(x0, ax0), max(y0, ay0), min(x1, ax1), min(y1, ay1)
    if ix1 > ix0 and iy1 > iy0 then
      local t = f:CreateTexture(nil, "BACKGROUND", nil, 1)
      t:SetTexture(a[1])
      t:SetTexCoord((ix0 - ax0) / a[2], (ix1 - ax0) / a[2], (iy0 - ay0) / a[3], (iy1 - ay0) / a[3])
      t:SetSize(ix1 - ix0, iy1 - iy0)
      t:SetPoint("TOPLEFT", ix0, -iy0)
      t:SetVertexColor(M.RED[1], M.RED[2], M.RED[3])
      out[#out + 1] = t
    end
  end
  return out
 end
 M.Palma = agrifoglio

local function ribes(f, a, b, atY, flip)
  local x0, x1 = M.Limone[1], M.Limone[3]
  local out = {}
  for _, art in ipairs(QART) do
    local ax0, ay0, ax1, ay1 = art[4], art[5], art[4] + art[2], art[5] + art[3]
    local ix0, iy0, ix1, iy1 = max(x0, ax0), max(a, ay0), min(x1, ax1), min(b, ay1)
    if ix1 > ix0 and iy1 > iy0 then
      local t = f:CreateTexture(nil, "BACKGROUND", nil, 1)
      t:SetTexture(art[1])
      local top, bot = (iy0 - ay0) / art[3], (iy1 - ay0) / art[3]
      if flip then top, bot = bot, top end
      t:SetTexCoord((ix0 - ax0) / art[2], (ix1 - ax0) / art[2], top, bot)
      t:SetSize(ix1 - ix0, iy1 - iy0)
      local y = flip and (atY + (b - iy1)) or (atY + (iy0 - a))
      t:SetPoint("TOPLEFT", ix0, -y)
      t:SetVertexColor(M.RED[1], M.RED[2], M.RED[3])
      out[#out + 1] = t
    end
  end
  return out
 end
 M.Mandorlo = ribes

local function ArtRows(f, x0, x1, a, b, atY, flip)
  local out = {}
  for _, art in ipairs(QART) do
    local ax0, ay0, ax1, ay1 = art[4], art[5], art[4] + art[2], art[5] + art[3]
    local ix0, iy0, ix1, iy1 = max(x0, ax0), max(a, ay0), min(x1, ax1), min(b, ay1)
    if ix1 > ix0 and iy1 > iy0 then
      local t = f:CreateTexture(nil, "BACKGROUND", nil, 0)
      t:SetTexture(art[1])
      local top, bot = (iy0 - ay0) / art[3], (iy1 - ay0) / art[3]
      if flip then top, bot = bot, top end
      t:SetTexCoord((ix0 - ax0) / art[2], (ix1 - ax0) / art[2], top, bot)
      t:SetSize(ix1 - ix0, iy1 - iy0)
      t:SetPoint("TOPLEFT", ix0, -(flip and (atY + (b - iy1)) or (atY + (iy0 - a))))
      out[#out + 1] = t
    end
  end
  return out
 end
 M.ArtRows = ArtRows
 local function Sound(kit, fallback)
  local id = (SOUNDKIT and SOUNDKIT[kit]) or fallback
  if not (id and PlaySound) then return false end
  local ok, will = pcall(PlaySound, id)
  return ok and will ~= false
 end
 M.Sound = Sound

M.Girasole = Fgl[2281]
function M.Iris()
  if PlaySoundFile then
    local ok, will = pcall(PlaySoundFile, M.Girasole, "SFX")
    if ok and will then M[Fgl[351]] = M.Girasole return true end
  end
  M[Fgl[351]] = Fgl[704]
  return Sound(Fgl[704], 877)
end
 local qw
 local function Font(name, fallback) return _G[name] and name or fallback end

M.SCALE = 1.15
 local function vite()
  local h = H()
  qw = CreateFrame("Frame", Fgl[380], UIParent)
  qw:SetSize(384, 512)
  qw:SetScale(M.SCALE)
  qw:SetClampedToScreen(true)
  qw:SetPoint("TOPLEFT", UIParent, "TOPLEFT", 16, -104)
  qw:SetFrameStrata("DIALOG")
  qw:EnableMouse(true)
  qw:SetMovable(true)
  qw:RegisterForDrag("LeftButton")
  qw:SetScript("OnDragStart", function(self) self:StartMoving() end)
  qw:SetScript("OnDragStop", function(self) self:StopMovingOrSizing() end)
  local ok = true
  local parts = {}
  for _, a in ipairs(QART) do
    local t = qw:CreateTexture(nil, "BACKGROUND")
    t:SetSize(a[2], a[3])
    t:SetPoint("TOPLEFT", a[4], -a[5])
    if not HasArt(t, a[1]) then ok = false end
    parts[#parts + 1] = t
  end
  qw.vanilla = ok
  local L, T, W
  if ok then
    if qw.SetHitRectInsets then qw:SetHitRectInsets(0, Fgl[62], 0, 70) end
    qw.red = agrifoglio(qw)
    local S = M.Tamerice
    qw[Fgl[1731]] = qw:CreateTexture(nil, "BACKGROUND", nil, 2)
    if HasArt(qw[Fgl[1731]], S.file) then
      qw[Fgl[1731]]:SetTexCoord(S.tc[1], S.tc[2], S.tc[3], S.tc[4])
      qw[Fgl[1731]]:SetSize(S.w, S.h)
      qw[Fgl[1731]]:SetPoint("CENTER", qw, "TOPLEFT", S.x, -S.y)
      if qw[Fgl[1731]].SetDesaturated then qw[Fgl[1731]]:SetDesaturated(true) end
      qw[Fgl[1731]]:SetVertexColor(S.color[1], S.color[2], S.color[3])
      qw[Fgl[1731]]:SetAlpha(S.alpha)
    else
      qw[Fgl[1731]]:Hide()
    end
    qw.portrait = qw:CreateTexture(nil, "BORDER")
    qw.portrait:SetSize(60, 60)
    qw.portrait:SetPoint("TOPLEFT", 7, -6)

    qw.again = CreateFrame("Button", nil, qw)
    qw.again:SetSize(60, 60)
    qw.again:SetPoint("TOPLEFT", 7, -6)
    qw.again:SetScript("OnClick", function() if M.cur and M.cur.voice then M.PlayVoice(M.cur) end end)
    qw.again:SetScript("OnEnter", function(self)
      if not (GameTooltip and M.cur and M.cur.voice) then return end
      GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
      GameTooltip:AddLine(Fgl[2043], 1, 0.82, 0)
      GameTooltip:Show()
    end)
    qw.again:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
    qw.npc = qw:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    qw.npc:SetPoint("TOP", 6, -18)
    L, T, W = 24, -82, 290
  else
    for _, t in ipairs(parts) do t:Hide() end
    qw:SetSize(350, 430)
    h.Chrome(qw)
    qw.npc = h.DialogHeader(qw, "", 160)
    qw.portrait = qw:CreateTexture(nil, "ARTWORK")
    qw.portrait:SetSize(48, 48)
    qw.portrait:SetPoint("TOPLEFT", 22, -28)
    L, T, W = 24, -84, 300
  end
  local ink = ok and Font(Fgl[1482], "GameFontNormal") or "GameFontNormal"

  qw.scroll = CreateFrame("ScrollFrame", Fgl[607], qw, "UIPanelScrollFrameTemplate")
  if h.VanillaScroll then h.VanillaScroll(qw.scroll) end
  qw.scroll:SetPoint("TOPLEFT", L - 4, T + 6)
  qw.scroll:SetSize(W + 10, ok and 334 or 290)
  local c = CreateFrame("Frame", nil, qw.scroll)
  c:SetSize(W + 10, 10)
  qw.scroll:SetScrollChild(c)
  qw.child = c
  L, T = 4, -6

  qw.mark = c:CreateTexture(nil, "OVERLAY")
  qw.mark:SetSize(18, 18)
  qw.mark:SetPoint("TOPLEFT", L - 4, T + 2)
  qw.mark:SetTexture(rovo)
  Red(qw.mark)
  qw.title = c:CreateFontString(nil, "OVERLAY", ink)
  qw.title:SetPoint("TOPLEFT", L + 14, T)
  qw.title:SetWidth(W - 14)
  qw.title:SetJustifyH("LEFT")
  qw.body = c:CreateFontString(nil, "OVERLAY", ok and Font("QuestFont", "GameFontHighlight") or "GameFontHighlight")
  qw.body:SetPoint("TOPLEFT", qw.title, "BOTTOMLEFT", -14, -8)
  qw.body:SetWidth(W)
  qw.body:SetJustifyH("LEFT")

  qw.small = c:CreateFontString(nil, "OVERLAY", ok and Font("QuestFontNormalSmall", "GameFontBlackSmall") or "GameFontHighlightSmall")
  qw.small:SetPoint("TOPLEFT", qw.body, "BOTTOMLEFT", 0, -10)
  qw.small:SetWidth(W)
  qw.small:SetJustifyH("LEFT")
  qw.goalHead = c:CreateFontString(nil, "OVERLAY", ink)
  qw.goalHead:SetPoint("TOPLEFT", qw.small, "BOTTOMLEFT", 0, -14)
  qw.goalHead:SetWidth(W)
  qw.goalHead:SetJustifyH("LEFT")
  qw.goal = c:CreateFontString(nil, "OVERLAY", ok and Font("QuestFont", "GameFontHighlight") or "GameFontHighlight")
  qw.goal:SetPoint("TOPLEFT", qw.goalHead, "BOTTOMLEFT", 0, -6)
  qw.goal:SetWidth(W)
  qw.goal:SetJustifyH("LEFT")

  qw.rewHead = c:CreateFontString(nil, "OVERLAY", ink)
  qw.rewHead:SetPoint("TOPLEFT", qw.goal, "BOTTOMLEFT", 0, -14)
  qw.rewHead:SetWidth(W)
  qw.rewHead:SetJustifyH("LEFT")
  qw.rew = c:CreateFontString(nil, "OVERLAY", ok and Font("QuestFont", "GameFontHighlight") or "GameFontHighlight")
  qw.rew:SetPoint("TOPLEFT", qw.rewHead, "BOTTOMLEFT", 0, -6)
  qw.rew:SetWidth(W)
  qw.rew:SetJustifyH("LEFT")
  local S = M.SLOTS
  if ok then qw.bar = M.BarRail(qw, M.BAR.x0, M.BAR.x1, M.BAR.y0, 0) end
  qw[Fgl[1714]] = h.Btn(qw, Fgl[697], ok and S[Fgl[1714]][3] or 90, function() M.Answer(true) end, ok and S.h or nil)
  qw.decline = h.Btn(qw, Fgl[2181], ok and S.decline[3] or 90, function() M.Answer(false) end, ok and S.h or nil)

  qw.replay = h.Btn(qw, Fgl[2326], ok and 100 or 90, function() if M.cur and M.cur.voice then M.PlayVoice(M.cur) end end, ok and S.h or nil)
  if ok then
    qw[Fgl[1714]]:SetPoint("BOTTOMLEFT", S[Fgl[1714]][1], S[Fgl[1714]][2])
    qw.decline:SetPoint("BOTTOMRIGHT", S.decline[1], S.decline[2])
    qw.replay:SetPoint("BOTTOMLEFT", 140, S[Fgl[1714]][2])
  else
    qw.replay:SetPoint("BOTTOM", 0, 18)
    qw[Fgl[1714]]:SetPoint("BOTTOMLEFT", 20, 18)
    qw.decline:SetPoint("BOTTOMRIGHT", -20, 18)
  end
  qw.x = h.CloseX(qw, function() M.CloseQuest() end)
  if ok then qw.x:ClearAllPoints() qw.x:SetPoint("CENTER", qw, "TOPLEFT", 337, -23) end
  qw:Hide()
  if UISpecialFrames then tinsert(UISpecialFrames, Fgl[380]) end

  qw:SetScript("OnHide", function()
    if M[Fgl[556]] then M[Fgl[556]] = nil qw:SetScript("OnUpdate", nil) end
    if not qw[Fgl[755]] then Sound(Fgl[1317], 876) end
    qw[Fgl[755]] = nil

    if M.voice and StopSound then pcall(StopSound, M.voice) end
    M.voice = nil
    if M.busy and U.mediaUntil == M.busy then U.mediaUntil = Now() end
    M.busy = nil
    M.BgBack()
    local q = M.cur
    M.cur = nil
    if q and q.onAnswer and not q.answered then pcall(q.onAnswer, nil) end
  end)
end

local function Fit()
  local function Ht(fs) local ok, v = pcall(fs.GetStringHeight, fs) return ok and type(v) == "number" and v or 0 end
  local hgt = 6 + Ht(qw.title) + 8 + Ht(qw.body) + 10 + Ht(qw.small) + 14 + Ht(qw.goalHead) + 6 + Ht(qw.goal) + 14 + Ht(qw.rewHead) + 6 + Ht(qw.rew) + 12
    + (qw.rewRows or 0) * M.REW_ROW + (qw.menuH or 0)
  qw.child:SetHeight(hgt)
  local fit = H() and H().FitScroll
  if fit then fit(qw.scroll, hgt, qw.scroll:GetHeight()) end
  if qw.scroll.SetVerticalScroll then pcall(qw.scroll.SetVerticalScroll, qw.scroll, 0) end
 end

M.CPS, M.EDGE = 70, Fgl[62]

local function Cut(text, n)
  while n > 0 and n < #text do
    local b = text:byte(n + 1)
    if b < 128 or b >= 192 then break end
    n = n - 1
  end
  return text:sub(1, n)
end
 M.Cut = Cut
 local function After(show)
  local a = show and 1 or 0
  qw.small:SetAlpha(a)
  qw.goalHead:SetAlpha(a)
  qw.goal:SetAlpha(a)
  qw.rewHead:SetAlpha(a)
  qw.rew:SetAlpha(a)
  for _, b in ipairs(qw.rewBtns or {}) do b:SetAlpha(a) end
  if show then qw[Fgl[1714]]:Enable() else qw[Fgl[1714]]:Disable() end
 end
 local function basilico(_, elapsed)
  local r = M[Fgl[556]]
  if not r then return end
  r.p = r.p + (elapsed or 0) * M.CPS
  Sound(Fgl[2128])
  local going
  if r.grad then
    local ok, more = pcall(r.fs.SetAlphaGradient, r.fs, r.p, M.EDGE)
    going = ok and more
  else
    local n = floor(r.p)
    r.fs:SetText(Cut(r[Fgl[1399]], n))
    going = n < #r[Fgl[1399]]
  end
  if not going then
    if not r.grad then r.fs:SetText(r[Fgl[1399]]) end
    M[Fgl[556]] = nil
    qw:SetScript("OnUpdate", nil)
    After(true)
  end
 end
 M.Croco2 = basilico
 local function primula(fs, text)
  fs:SetText(text)
  local instant = GetCVar and GetCVar(Fgl[1622]) ~= nil and GetCVar(Fgl[1622]) ~= "0"
  if instant then After(true) return end
  M[Fgl[556]] = { fs = fs, [Fgl[1399]] = text, p = 0, grad = fs.SetAlphaGradient and pcall(fs.SetAlphaGradient, fs, 0, M.EDGE) or false }
  if not M[Fgl[556]].grad then fs:SetText("") end
  After(false)
  qw:SetScript("OnUpdate", basilico)
end

M.MASK = Fgl[1804]
function M.FindUnit(name)
  if not name then return nil end
  if M.Avena and M.Eucalipto and name == M.Eucalipto() and M.Avena() then return "player" end
  local function Is(u) return UnitIs(u, name) end
  for _, u in ipairs({ "target", "mouseover", Fgl[2025], "npc" }) do if Is(u) then return u end end
  for i = 1, 4 do if Is("party" .. i) then return "party" .. i end end
  if IsInRaid and B(IsInRaid()) then for i = 1, 40 do if Is("raid" .. i) then return "raid" .. i end end end
  if C_NamePlate and C_NamePlate.GetNamePlates then
    for _, plate in ipairs(C_NamePlate.GetNamePlates() or {}) do
      local u = plate.namePlateUnitToken or (plate.UnitFrame and plate.UnitFrame.unit)
      if u and Is(u) then return u end
    end
  end
  return nil
 end
 function M.Face(tex, q)
  local unit = q.unit or M.FindUnit(q.npc)
  if unit and SetPortraitTexture and pcall(SetPortraitTexture, tex, unit) then return true end
  local list = type(q.icon) == "table" and q.icon or { q.icon }
  local file
  for _, f in ipairs(list) do
    if f and HasArt(tex, f) then file = f break end
  end
  if not file then return false end

  if not tex.erMask and tex.GetParent and tex:GetParent().CreateMaskTexture then
    local ok, mk = pcall(tex:GetParent().CreateMaskTexture, tex:GetParent())
    if ok and mk then
      mk:SetTexture(M.MASK, Fgl[729], Fgl[729])
      mk:SetAllPoints(tex)
      if tex.AddMaskTexture then pcall(tex.AddMaskTexture, tex, mk) end
      tex.erMask = mk
    end
  end
  if not tex.erMask and SetPortraitToTexture and pcall(SetPortraitToTexture, tex, file) then return true end
  tex:SetTexture(file)
  return true
 end

M.REW_ROW = 44
 local function RewardBtn(parent)
  local b = CreateFrame("Button", nil, parent)
  b:SetSize(147, 41)
  b.icon = b:CreateTexture(nil, "BORDER")
  b.icon:SetSize(39, 39)
  b.icon:SetPoint("TOPLEFT", 0, 0)
  b.plate = b:CreateTexture(nil, "BACKGROUND")
  b.plate:SetSize(128, 64)
  b.plate:SetPoint("LEFT", b.icon, "RIGHT", -10, 0)
  if not HasArt(b.plate, Fgl[723]) then b.plate:Hide() end
  b.name = b:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
  b.name:SetSize(100, 38)
  b.name:SetPoint("LEFT", b.icon, "RIGHT", 8, 0)
  b.name:SetJustifyH("LEFT")
  b.count = b:CreateFontString(nil, "OVERLAY", _G.NumberFontNormal and "NumberFontNormal" or "GameFontHighlight")
  b.count:SetPoint("BOTTOMRIGHT", b.icon, "BOTTOMRIGHT", -2, 2)
  b.count:SetJustifyH("RIGHT")
  b:SetScript("OnEnter", function(self) if self.it and M.ItemTip then M.ItemTip(self, self.it) end end)
  b:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
  b:SetScript("OnClick", function(self) if self.it and M.ReadItem then M.ReadItem(self.it) end end)
  return b
 end
 M.RewardBtn = RewardBtn

function M.Rewards(holder, parent, anchor, list)
  holder.rewBtns = holder.rewBtns or {}
  local pool = holder.rewBtns
  local n = 0
  for _, r in ipairs(list or {}) do
    local it = M.ITEM and M.ITEM[r[1]]
    if it then
      n = n + 1
      local b = pool[n] or RewardBtn(parent)
      pool[n] = b
      b.it = it
      b:ClearAllPoints()
      b:SetPoint("TOPLEFT", anchor, "BOTTOMLEFT", ((n - 1) % 2) * 147, -6 - floor((n - 1) / 2) * M.REW_ROW)
      b.icon:SetTexture(it.icon)
      if b.name.SetFontObject then b.name:SetFontObject(#it.name > 20 and "GameFontHighlightSmall" or "GameFontHighlight") end
      b.name:SetText(it.name)
      local cr, cg, cb = M.QColor(it.q or 1)
      b.name:SetTextColor(cr, cg, cb)
      b.count:SetText((r[2] or 1) > 1 and tostring(r[2]) or "")
      b:Show()
    end
  end
  for i = n + 1, #pool do pool[i]:Hide() pool[i].it = nil end
  return floor((n + 1) / 2)
end

M.MENU_ROW = 20
 function M.MenuRows(list, unit)
  qw.menuRows = qw.menuRows or {}
  local y = 14
  for i, r in ipairs(list or {}) do
    local b = qw.menuRows[i]
    if not b then
      b = CreateFrame("Button", nil, qw.child)
      b:SetSize(286, M.MENU_ROW)
      b.icon = b:CreateTexture(nil, "ARTWORK")
      b.icon:SetSize(16, 16)
      b.icon:SetPoint("LEFT", 2, 0)
      b.label = b:CreateFontString(nil, "OVERLAY", qw.vanilla and Font("QuestFont", "GameFontHighlight") or "GameFontHighlight")
      b.label:SetJustifyH("LEFT")
      b.title = b:CreateFontString(nil, "OVERLAY", qw.vanilla and Font(Fgl[1482], "GameFontNormal") or "GameFontNormal")
      b.title:SetPoint("LEFT", 0, 0)
      b.label:SetPoint("LEFT", 22, 0)
      b:SetHighlightTexture(Fgl[1841], "ADD")
      b:SetScript("OnClick", function(self) if self.onRow then Sound(Fgl[704], 877) self.onRow() end end)
      qw.menuRows[i] = b
    end
    if r.head then y = y + (i > 1 and 10 or 0) end
    b:ClearAllPoints()
    b:SetPoint("TOPLEFT", qw.body, "BOTTOMLEFT", 0, -y)
    b.title:SetText(r.head or "")
    b.label:SetText(r[Fgl[1399]] or "")
    b.icon:SetShown(r.head == nil)
    if not r.head then
      b.icon:SetTexture(r.st == "new" and rovo or ASK)
      if r.st == "on" then b.icon:SetVertexColor(0.55, 0.55, 0.55) else Red(b.icon) end
    end
    b.onRow = r.onClick
    b.key = r.key
    b:EnableMouse(r.onClick ~= nil)
    b:Show()
    y = y + M.MENU_ROW + (r.head and 4 or 0)
  end
  for i = #(list or {}) + 1, #qw.menuRows do qw.menuRows[i]:Hide() qw.menuRows[i].onRow = nil end
  qw.menuH = list and y or 0
 end

function M.Show(q)
  if not qw then vite() end
  if qw:IsShown() and M.cur ~= q then
    local old = M.cur
    M.cur = nil
    if old and old.onAnswer then pcall(old.onAnswer, nil) end
  end
  M.cur = q
  qw.npc:SetText(q.npc or "?")
  local face = M.Face(qw.portrait, q)
  qw:ClearAllPoints()
  if q.anchor then

    qw:SetPoint("CENTER", q.anchor, "CENTER", 16, -10)
    qw:SetFrameStrata("FULLSCREEN")
  else
    qw:SetPoint("TOPLEFT", UIParent, "TOPLEFT", 16, -104)
    qw:SetFrameStrata("DIALOG")
  end

  local mode = q.mode or (q[Fgl[1777]] and "read") or "offer"
  q.mode = mode
  qw.title:SetText(q.title or "")
  qw.small:SetText(q.small or "")
  qw.goalHead:SetText((q.goal and mode ~= "complete" and mode ~= Fgl[431]) and Fgl[2280] or "")
  qw.goal:SetText((mode ~= "complete" and mode ~= Fgl[431]) and q.goal or "")
  qw[Fgl[1714]]:SetShown(mode == "offer" or mode == "complete")
  qw[Fgl[1714]]:SetText(mode == "complete" and Fgl[1048] or Fgl[697])
  qw.decline:SetText(mode == "offer" and Fgl[2181] or Fgl[1303])
  qw.replay:SetShown(q.voice ~= nil)
  qw.mark:SetTexture(mode == "offer" and rovo or ASK)
  qw.mark:SetShown(not q.nomark)
  local rewards = type(q.rewards) == "table" and #q.rewards > 0 and q.rewards or nil
  qw.rewHead:SetText((q.reward or rewards) and Fgl[94] or "")
  qw.rew:SetText(rewards and Fgl[1377] or (q.reward or ""))
  qw.rewRows = M.Rewards(qw, qw.child, qw.rew, rewards)
  M.MenuRows(mode == Fgl[1892] and q.rows or nil)
  local was = qw:IsShown()
  qw:Show()
  if qw.Raise then qw:Raise() end
  primula(qw.body, q.body or "")
  Fit()
  local heard = was or Sound(Fgl[1496], 875)
  if M.voice and StopSound then pcall(StopSound, M.voice) end
  M.voice = nil
  local spoke = M.PlayVoice(q)
  M.Log(Fgl[694], Fgl[1448] .. (qw.vanilla and Fgl[725] or Fgl[1620]) .. (face and Fgl[2012] or "")
    .. ((M[Fgl[556]] and M[Fgl[556]].grad) and Fgl[618] or "") .. (heard and "" or Fgl[127])
    .. (q.voice and (spoke and Fgl[1519] or Fgl[630]) or "") .. ")")
  return true, spoke
 end

function M.Answer(yes)
  local m = M.cur and M.cur.mode
  if m == "read" or m == "progress" or m == Fgl[431] or m == Fgl[1892] or (m == "complete" and not yes) then M.CloseQuest() return end
  local heard
  if yes then heard = (m == "complete") and Sound(Fgl[2103], 878) or M.Iris()
  else heard = Sound(Fgl[1437]) end
  M.Log(Fgl[694], (yes and Fgl[231] or Fgl[1338]) .. (heard and "" or Fgl[127]))
  if qw then qw[Fgl[755]] = not yes end
  local q = M.cur
  if q then q.answered = true end
  if q and q[Fgl[1777]] then M.CloseQuest() return end
  M.CloseQuest()
  if q and q.onAnswer then
    local ok, err = pcall(q.onAnswer, yes and true or false)
    if not ok and U.Log then U.Log(Fgl[1552], Fgl[694], err) end
  end
 end
 function M.CloseQuest()
  if qw and qw:IsShown() then qw:Hide() else M[Fgl[556]] = nil end
 end

M.BG_CVAR = Fgl[1895]
local function BgBack()
  if M.bgWas ~= nil and SetCVar then pcall(SetCVar, M.BG_CVAR, M.bgWas) end
  M.bgWas = nil
 end
 M.BgBack = BgBack
 do

  local f = CreateFrame("Frame")
  f:RegisterEvent("PLAYER_LOGOUT")
  f:SetScript("OnEvent", BgBack)
end
 function M.PlayVoice(q)
  if M.voice and StopSound then pcall(StopSound, M.voice) end
  M.voice = nil
  if not (q and q.voice and PlaySoundFile) then BgBack() return false end
  if M.bgWas == nil and GetCVar and SetCVar then
    local was = GetCVar(M.BG_CVAR)
    if was ~= nil and was ~= "1" then M.bgWas = was pcall(SetCVar, M.BG_CVAR, "1") end
  end
  for _, f in ipairs(type(q.voice) == "table" and q.voice or { q.voice }) do
    local ok, will, hnd = pcall(PlaySoundFile, f, "Master")
    if ok and will then
      M.voice = hnd
      if U.Busy then

        local was = U.mediaUntil
        U.Busy(90)
        M.busy = U.mediaUntil ~= was and U.mediaUntil or nil
      end
      return true
    end
  end
  BgBack()
  return false
 end

local dumped = false
 function M.Cardo()
  if dumped or not QuestFrame then return end
  dumped = true
  local seen = 0
  local function look(f, depth)
    if not f or depth > 2 or seen >= 14 then return end
    for _, r in ipairs({ f:GetRegions() }) do
      if seen >= 14 then return end
      if r.IsObjectType and r:IsObjectType("Texture") then
        local tex = r.GetTexture and r:GetTexture()
        local atlas = r.GetAtlas and r:GetAtlas()
        if tex or atlas then
          seen = seen + 1
          M.Log(Fgl[221], tostring(atlas or tex) .. " " .. floor((r:GetWidth() or 0) + 0.5) .. "x" .. floor((r:GetHeight() or 0) + 0.5))
        end
      end
    end
    for _, c in ipairs({ f:GetChildren() }) do look(c, depth + 1) end
  end
  pcall(look, QuestFrame, 0)
end

function M.LogMerchant()
  local n = GetMerchantNumItems and P(GetMerchantNumItems(), "number") or 0
  local line = ""
  for i = 1, n do
    local name, _, price = GetMerchantItemInfo(i)
    local id = GetMerchantItemID and P(GetMerchantItemID(i), "number")
    local bit = tostring(P(name, "string") or "?") .. " (" .. tostring(id or "?") .. ", " .. tostring(P(price, "number") or "?") .. ")"
    if #line + #bit + 2 > 200 then M.Log(Fgl[1410], line) line = "" end
    line = line == "" and bit or (line .. ", " .. bit)
  end
  if line ~= "" then M.Log(Fgl[1410], line) end
 end
 function M.OnNpcDialog(ev)
  local g = P(UnitGUID and UnitGUID("npc"), "string")
  local id = M.NpcId(g)
  local name = P(UnitName and UnitName("npc"), "string")
  M.Log(Fgl[251], ev .. " " .. tostring(name) .. " (" .. tostring(id) .. ")")
  if ev == "MERCHANT_SHOW" then pcall(M.LogMerchant) end
 end

function M.OnLoot()
  local n = GetNumLootItems and P(GetNumLootItems(), "number") or 0
  local acero = IsFishingLoot and B(IsFishingLoot())
  for i = 1, min(n, 6) do
    local link = GetLootSlotLink and GetLootSlotLink(i)
    local item = (P(link, "string") or ""):match("%[(.-)%]") or (GetLootSlotInfo and P(select(2, GetLootSlotInfo(i)), "string")) or "?"
    local src = GetLootSourceInfo and P((GetLootSourceInfo(i)), "string")
    local id, kind = M.NpcId(src)
    M.Log(Fgl[1917], item .. Fgl[349] .. tostring(kind or "?") .. " " .. tostring(id or "?") .. (acero and Fgl[1136] or ""))
  end
 end
 local castAt = {}
function M.OnSpell(unit, _, spell)
  if unit ~= "player" then return end
  spell = P(spell, "number")
  local name = spell and ((C_Spell and C_Spell.GetSpellName and C_Spell.GetSpellName(spell)) or (GetSpellInfo and GetSpellInfo(spell)))
  name = P(name, "string")
  local abete = IsSlow(name, spell)
  if fight and not abete then return end
  local k = spell or name or "?"
  if not abete and castAt[k] and Now() - castAt[k] < Fgl[62] then return end
  castAt[k] = Now()
  local t = P(UnitName and UnitName("target"), "string")
  M.Log(Fgl[899], tostring(name or "?") .. " (" .. tostring(spell or Fgl[1364]) .. ")" .. (t and (Fgl[108] .. t) or "") .. (aloe and Fgl[403] or ""))
end
 function M.Origano(text, who)
  local me = P(UnitName and UnitName("player"), "string")
  who = P(who, "string")
  if who and me and who ~= me and not who:find(me, 1, true) then return end
  M.Log(Fgl[197], P(text, "string") or "?")
end

local ticker
 function M.On() return DB() and DB().on and true or false end
 function M.Refresh()
  local on = M.On()
  M.Listen(on)
  if on and not panel then BuildPanel() end
  if panel then panel:SetShown(on) end
  if on then
    if not ticker and C_Timer and C_Timer.NewTicker then
      local k = 0
      ticker = C_Timer.NewTicker(0.1, function()
        pcall(M.Croco)
        k = k + 1
        if k % 3 == 0 then pcall(M.Draw) pcall(M.FightTick) end
      end)
    end
  else
    if ticker then ticker:Cancel() ticker = nil end
    aloe, fight = nil, nil
  end
  pcall(M.Draw)
end
 function M.Start()
  local d = DB()
  if not d then return end
  d.on = true
  lampone = M.Zucca()
  M.Refresh()
  M.Log(Fgl[1384], Fgl[2064] .. M.WhereText())
  M.Cardo()
end
 function M.Stop()
  local d = DB()
  if not d then return end
  M.Log(Fgl[1384], Fgl[386])
  d.on = false
  M.Refresh()
end

local ev = CreateFrame("Frame")
M.ev = ev
 local EVENTS = { "PLAYER_TARGET_CHANGED", "PLAYER_REGEN_DISABLED", "PLAYER_REGEN_ENABLED", "UNIT_AURA", "GOSSIP_SHOW",
  "QUEST_GREETING", "QUEST_DETAIL", "MERCHANT_SHOW", "TRAINER_SHOW", Fgl[758], Fgl[674], "LOOT_OPENED",
  "UNIT_SPELLCAST_SUCCEEDED", "CHAT_MSG_TEXT_EMOTE", "ZONE_CHANGED", "ZONE_CHANGED_INDOORS", "ZONE_CHANGED_NEW_AREA",
  "PLAYER_DEAD", "ENCOUNTER_START", "ENCOUNTER_END", Fgl[1233] }
function M.Listen(on)
  for _, e in ipairs(EVENTS) do
    if on then
      if e == "UNIT_AURA" and ev.RegisterUnitEvent then pcall(ev.RegisterUnitEvent, ev, e, "player") else pcall(ev.RegisterEvent, ev, e) end
    else
      pcall(ev.UnregisterEvent, ev, e)
    end
  end
 end
 ev:SetScript("OnEvent", function(_, e, a, b, c, d, f)
  if not M.On() then return end
  local ok, err = pcall(function()
    if e == "PLAYER_TARGET_CHANGED" then M.OnTarget()
    elseif e == "PLAYER_REGEN_DISABLED" then M.FightStart()
    elseif e == "PLAYER_REGEN_ENABLED" then M.FightEnd()
    elseif e == "UNIT_AURA" then if a == "player" then M.OnAura() end
    elseif e == "LOOT_OPENED" then M.OnLoot()
    elseif e == "UNIT_SPELLCAST_SUCCEEDED" then M.OnSpell(a, b, c)
    elseif e == "CHAT_MSG_TEXT_EMOTE" then M.Origano(a, b)
    elseif e == "PLAYER_DEAD" then M.Log(Fgl[1346], M.WhereText())
    elseif e == "ENCOUNTER_START" or e == "ENCOUNTER_END" or e == Fgl[1233] then M.Edera(e, a, b, c, d, f)
    elseif e:match(Fgl[1192]) then M.Log(Fgl[985], M.WhereText())
    else M.OnNpcDialog(e) end
  end)
  if not ok then
    if U.Log then U.Log(Fgl[1552], Fgl[694], e, err) end
    M.Log(Fgl[109], e .. " " .. tostring(err))
  end
 end)
ns.On(Fgl[234], function() if M.On() and M.Testing() then lampone = M.Zucca() M.Refresh() end end)

function M.Edera(e, id, name, diff, size, won)
  local alone = not (IsInGroup and B(IsInGroup()))
  local s = tostring(P(name, "string") or "?") .. " (" .. tostring(P(id, "number") or "?") .. ")" .. (alone and Fgl[1802] or Fgl[1655])
  if e == "ENCOUNTER_START" then M.Log(Fgl[1964], Fgl[713] .. s)
  elseif e == "ENCOUNTER_END" then
    won = P(won, "number")
    M.Log(Fgl[1964], Fgl[687] .. s .. (won == 1 and Fgl[2334] or (won == 0 and Fgl[2079] or Fgl[1542])))
  else M.Log(Fgl[1964], Fgl[22] .. s) end
 end

function M.Slash(arg)
  if not M.Testing() then return false end
  arg = tostring(arg or ""):gsub(Fgl[970], ""):gsub("%s+$", "")
  local low = arg:lower()
  if low == "" then
    if M.On() then M.Stop() else M.Start() end
  else
    if not M.On() then M.Start() end
    if low:match(Fgl[2303]) then
      local note = arg:match(Fgl[420])
      local w = M.Where()
      M.Log(Fgl[212], M.WhereText(w) .. (w.wx and (Fgl[290] .. R1(w.wx) .. " " .. R1(w.wy) .. ")") or "") .. (note and (" - " .. note) or ""))
    elseif low == Fgl[2003] then DB().log = {} M.Log(Fgl[1384], Fgl[821])
    else M.Log(Fgl[1189], Fgl[301] .. arg)
    end
  end
  return true
 end
 do
  local orig = SlashCmdList and SlashCmdList.ERPATTO
  if orig then
    SlashCmdList.ERPATTO = function(raw)
      local rest = tostring(raw or ""):match(Fgl[941])
      if rest then M.Slash(rest) return end
      return orig(raw)
    end
  end
 end

local pero = Fgl[1829]

M.Corniolo = Fgl[675]

local quercia = { Fgl[2275], Fgl[1921] }
local trifoglio = { pero, Fgl[191] }
M.WHO = {
  [Fgl[530]] = { icon = quercia },
  [Fgl[1291]] = { name = Fgl[786], icon = Fgl[544] },
  [Fgl[1324]] = { name = M.Corniolo, icon = { Fgl[86], Fgl[63] }, names = { [M.Corniolo] = true } },
  [Fgl[1886]] = { name = Fgl[474], icon = trifoglio, names = { [Fgl[474]] = true } },
  [Fgl[372]] = { name = Fgl[174], icon = Fgl[446] },

  [Fgl[196]] = { name = Fgl[968], icon = { Fgl[1142], pero }, names = { [Fgl[968]] = true, [Fgl[1415]] = true, [Fgl[582]] = true,
    [Fgl[608]] = true, [Fgl[863]] = true, [Fgl[594]] = true }, ids = { [Fgl[1958]] = true } },
  [Fgl[736]] = { name = Fgl[968], icon = { Fgl[1142], pero }, names = { [Fgl[968]] = true } },
  [Fgl[1278]] = { name = Fgl[608], icon = trifoglio, names = { [Fgl[608]] = true } },
}
M.Pino2 = Fgl[1653]

M.Castagno2 = { name = Fgl[2187] }
M.Sesamo = Fgl[553]
M.Elleboro = { [Fgl[889]] = true, [Fgl[2151]] = true, [Fgl[1139]] = true }

M.Camelia = { ids = { Fgl[566] } }
M.Dalia = { ids = { Fgl[2230], Fgl[59], Fgl[2062] }, names = { [Fgl[1812]] = true, [Fgl[563]] = true } }
M.Quercia = { ids = { Fgl[1882] }, names = { [Fgl[2089]] = true } }
M.Aloe = Fgl[1778]
M.PLACE_ID = { [Fgl[948]] = Fgl[62], [Fgl[1778]] = Fgl[1391], [Fgl[587]] = Fgl[1359], [Fgl[1500]] = Fgl[153] }
M.Platano = { [Fgl[926]] = true, [Fgl[330]] = true, [Fgl[2069]] = true, [Fgl[1650]] = true }
M.Oleandro = Fgl[1633]
M.Mimosa = { ids = { Fgl[1322] } }

M.SPELL = {
  [Fgl[1284]] = { name = Fgl[1898], ids = { Fgl[88] } },
  [Fgl[75]] = { name = Fgl[1920], ids = { Fgl[977] } },
  [Fgl[1754]] = { name = Fgl[1401], ids = { Fgl[1862] } },
  [Fgl[450]] = { name = Fgl[545], ids = { Fgl[931], Fgl[1314] } },
  [Fgl[542]] = { name = Fgl[1618], ids = { Fgl[394], Fgl[1302], Fgl[1759] } },
  [Fgl[2104]] = { name = Fgl[649], ids = { Fgl[1322] } },

  [Fgl[624]] = { name = Fgl[635], ids = { Fgl[451], Fgl[1356], Fgl[752], Fgl[987], Fgl[1879], Fgl[1252], Fgl[2335], Fgl[1440] } },
}
function M.SpellIs(k, id)
  id = P(id, "number")
  local w = M.SPELL[k]
  if not (id and w) then return false end
  for _, x in ipairs(w.ids) do if x == id then return true end end
  local n = P((C_Spell and C_Spell.GetSpellName and C_Spell.GetSpellName(id)) or (GetSpellInfo and GetSpellInfo(id)), "string")
  return n == w.name
 end

M.CLASS = {
  WARRIOR = { kind = Fgl[1780], name = Fgl[2071],
    [Fgl[1399]] = Fgl[967],
    [Fgl[1396]] = Fgl[932],
    [Fgl[2302]] = { Fgl[1623], Fgl[503] } },
  PALADIN = { kind = Fgl[1754], name = Fgl[1578],
    [Fgl[1399]] = Fgl[1550],
    [Fgl[1396]] = Fgl[1006],
    [Fgl[2302]] = { Fgl[1638] } },
  PRIEST = { kind = "mc", name = Fgl[200],
    [Fgl[1399]] = Fgl[804],
    [Fgl[1396]] = Fgl[1646],
    [Fgl[2302]] = { Fgl[838], Fgl[1626] } },
  MAGE = { kind = Fgl[329], name = Fgl[886],
    [Fgl[1399]] = Fgl[2116],
    [Fgl[1396]] = Fgl[892],
    [Fgl[2302]] = { Fgl[133], Fgl[152], Fgl[322] } },
  WARLOCK = { kind = Fgl[619], name = Fgl[55],
    [Fgl[1399]] = Fgl[1689],
    [Fgl[1396]] = Fgl[65],
    [Fgl[2302]] = { Fgl[2183] } },
  ROGUE = { kind = Fgl[1702], name = Fgl[1922],
    [Fgl[1399]] = Fgl[1217],
    [Fgl[1396]] = Fgl[1625],
    [Fgl[2302]] = { Fgl[648], Fgl[1591], Fgl[322], Fgl[836] } },
  HUNTER = { kind = Fgl[1736], name = Fgl[1930],
    [Fgl[1399]] = Fgl[1062],
    [Fgl[1396]] = Fgl[1835],
    [Fgl[2302]] = { Fgl[730], Fgl[768], Fgl[322] } },
  DRUID = { kind = Fgl[2104], name = Fgl[779],
    [Fgl[1399]] = Fgl[2167],
    [Fgl[1396]] = Fgl[877],
    [Fgl[2302]] = { Fgl[341], Fgl[1374] } },
  SHAMAN = { kind = Fgl[450], name = Fgl[161],
    [Fgl[1399]] = Fgl[2175],
    [Fgl[1396]] = Fgl[2201],
    [Fgl[2302]] = { Fgl[2290], Fgl[759], Fgl[537] } },
}

M.PARTS = { Fgl[1125], Fgl[1363], Fgl[1814], Fgl[1627] }
M.PART = {
  [Fgl[1125]] = { [Fgl[2302]] = { Fgl[1082], Fgl[1465] } },
  [Fgl[1814]] = { [Fgl[2302]] = { Fgl[1069], Fgl[1897],
    Fgl[187] } },
  [Fgl[1363]] = { [Fgl[2302]] = { Fgl[2138], Fgl[491] } },
}

M.Elleboro2 = {
  [Fgl[1125]] = { title = Fgl[282],
    [Fgl[1399]] = Fgl[1245],
    [Fgl[1396]] = Fgl[137] },

  [Fgl[1814]] = { title = Fgl[2026],
    [Fgl[1399]] = Fgl[1990],
    [Fgl[1396]] = Fgl[2240] },
  [Fgl[1363]] = { title = Fgl[772],
    [Fgl[1399]] = Fgl[1756],
    [Fgl[1396]] = Fgl[1253] },

  [Fgl[1627]] = { title = Fgl[622] },
}
M.MENU_TEXT = Fgl[1615]
M.Genziana, M.Rovere = 10, 60

M.Gelso = { PRIEST = 14, PALADIN = 13, HUNTER = 12, WARLOCK = 11, SHAMAN = 11, MAGE = 10, DRUID = 10, WARRIOR = 9, ROGUE = 7 }

M.Mora2 = Fgl[948]
M.Agave, M.Arnica, M.Tiglio, M.Abete = 15, Fgl[62], 55, 90

M.Senape2, M.Lattuga2, M.Tasso = Fgl[98], Fgl[300], Fgl[587]

M.Rosmarino, M.Canapa, M.Rovo, M.Ciliegio = 120, Fgl[1526], Fgl[2120], 45
 M.Mirto = Fgl[1576]

M.Mimosa2, M.Iris2, M.Lattuga = Fgl[363], Fgl[461], 20
 M.Ortica = 60

M.Narciso = Fgl[1327]
M.Felce = {
  { key = Fgl[1903], who = Fgl[530], turnin = Fgl[939], [Fgl[975]] = true, zone = Fgl[1969], give = { { Fgl[524], 1 } }, obj = { kind = Fgl[197], words = { Fgl[1903] }, [Fgl[1598]] = true },
    doneVoice = Fgl[2036],
    [Fgl[1396]] = Fgl[735] },
  { key = Fgl[104], who = Fgl[530], turnin = Fgl[939], [Fgl[975]] = true, voice = Fgl[2126], after = Fgl[1300], zone = Fgl[1969],
    title = Fgl[2109],
    [Fgl[1399]] = Fgl[1679],
    small = Fgl[2330],
    goal = Fgl[1858],
    [Fgl[2302]] = { Fgl[2068], Fgl[916] }, take = { { Fgl[104], 1 } }, give = { { Fgl[1319], 1 } },

    obj = { kind = Fgl[197], words = { Fgl[2262], Fgl[110], Fgl[665], Fgl[1551] }, [Fgl[1598]] = true, item = Fgl[1435], noVoice = Fgl[974],
      noItem = Fgl[1018] },
    need = { Fgl[1435] },
    doneVoice = Fgl[664],
    [Fgl[1396]] = Fgl[1393] },
  { key = Fgl[615], who = Fgl[1291], turnin = Fgl[1324], [Fgl[2148]] = true, voice = Fgl[2222], doneVoice = Fgl[1833], zone = Fgl[184],
    title = Fgl[942],
    [Fgl[1399]] = Fgl[1274],
    goal = Fgl[476], give = { { Fgl[1064], 1 } },
    [Fgl[1396]] = Fgl[307] },
  { key = Fgl[955], who = Fgl[1324], turnin = Fgl[1324], voice = Fgl[2317], raceVoice = true, doneVoice = Fgl[1525], zone = Fgl[184], need = { Fgl[1834] },
    title = Fgl[562],
    [Fgl[1399]] = Fgl[28],
    goal = Fgl[693], give = { { Fgl[520], 1 } },
    obj = { kind = Fgl[26] },
    [Fgl[1396]] = Fgl[919] },
  { key = Fgl[2070], who = Fgl[1324], turnin = Fgl[1886], voice = Fgl[2048], doneVoice = Fgl[164], zone = Fgl[1546],
    title = Fgl[2056],
    [Fgl[1399]] = Fgl[314],
    goal = Fgl[1764],
    [Fgl[1396]] = Fgl[239] },
  { key = Fgl[1049], who = Fgl[1886], turnin = Fgl[1886], voice = Fgl[1937], doneVoice = Fgl[2253], after = Fgl[1216], zone = Fgl[1546], need = { M.Castagno2.name },
    title = Fgl[1995],
    [Fgl[1399]] = Fgl[1094],
    goal = Fgl[685], give = { { Fgl[989], 1 } },
    obj = { kind = Fgl[989], [Fgl[277]] = Fgl[1506], [Fgl[452]] = Fgl[748],
      empty = Fgl[1991], emptyVoice = Fgl[1884] },
    [Fgl[1396]] = Fgl[2] },
  { key = Fgl[1036], who = Fgl[1886], turnin = Fgl[939], voice = Fgl[1406], doneVoice = Fgl[5], zone = Fgl[1546],
    title = Fgl[2251],
    [Fgl[1399]] = Fgl[917],
    goal = Fgl[636],
    give = { { Fgl[372], 1 }, { Fgl[1420], 1 }, { Fgl[2141], 1 }, { Fgl[1545], 1 }, { Fgl[2225], 1 }, { Fgl[1121], 1 } },
    obj = { kind = Fgl[1557] },
    [Fgl[1396]] = Fgl[2097] },
  { key = Fgl[196], who = Fgl[372], turnin = Fgl[196], voice = Fgl[1597], doneVoice = Fgl[1433], zone = Fgl[777],
    title = Fgl[174],
    [Fgl[1399]] = Fgl[1612],
    goal = Fgl[448],
    [Fgl[1396]] = Fgl[1385] },
  { key = Fgl[1674], who = Fgl[736], turnin = Fgl[1278], voice = Fgl[2117], doneVoice = Fgl[2282], zone = Fgl[777], need = { Fgl[911] },
    title = Fgl[2058],
    [Fgl[1399]] = Fgl[1659],
    goal = Fgl[535],
    [Fgl[2302]] = { Fgl[655], Fgl[1931], Fgl[564] },
    goalReady = Fgl[749],
    obj = { kind = Fgl[361], [Fgl[1231]] = true },
    [Fgl[1396]] = Fgl[97] },

  { key = Fgl[1335], who = Fgl[1278], turnin = Fgl[1278], voice = Fgl[721], doneVoice = Fgl[44], [Fgl[896]] = true, zone = Fgl[777],
    title = Fgl[1463],
    [Fgl[1399]] = Fgl[1729],
    goal = Fgl[710],
    [Fgl[1396]] = Fgl[2124] },
  { key = Fgl[816], who = Fgl[1278], turnin = Fgl[1278], voice = Fgl[378], doneVoice = Fgl[1529], zone = Fgl[777],
    title = Fgl[1864],
    [Fgl[1399]] = Fgl[1206],
    goal = Fgl[2217],
    obj = { kind = "parts" },
    [Fgl[1396]] = Fgl[1832] },
  { key = Fgl[628], who = Fgl[1278], turnin = Fgl[1278], voice = Fgl[813], doneVoice = Fgl[814], [Fgl[1951]] = true, zone = Fgl[40],
    title = Fgl[195],
    [Fgl[1399]] = Fgl[844],
    goal = Fgl[626],
    [Fgl[2302]] = { Fgl[322], Fgl[2200] },
    found = { { Fgl[927], 1 }, { Fgl[475], 1 } }, keep = { { Fgl[475], 1 } },
    obj = { kind = Fgl[1964] },
    [Fgl[1396]] = Fgl[1768] },

  { key = Fgl[2131], who = Fgl[1278], turnin = Fgl[939], doneWho = Fgl[530], [Fgl[346]] = true, voice = Fgl[1992], doneVoice = Fgl[2314], [Fgl[2245]] = true, zone = Fgl[1969],
    title = Fgl[1573],
    [Fgl[1399]] = Fgl[1700],
    goal = Fgl[783],
    [Fgl[2302]] = { Fgl[1805], Fgl[922] },
    obj = { kind = Fgl[197], words = { Fgl[311], Fgl[720] }, [Fgl[1598]] = true },
    [Fgl[1396]] = Fgl[2063] },

  { key = Fgl[2057], who = Fgl[530], turnin = Fgl[939], [Fgl[975]] = true, voice = Fgl[2293], doneVoice = Fgl[2293], opens = true, final = true, zone = Fgl[1969],
    title = Fgl[400], [Fgl[1399]] = M.Narciso,
    goal = Fgl[1774], give = { { Fgl[885], 1 } },
    [Fgl[1396]] = M.Narciso },
}
M.Calla = Fgl[650]
M.BY = {}
for i, s in ipairs(M.Felce) do s.i = i M.BY[s.key] = s end

M.Girasole2 = { Fgl[320], Fgl[1413] }
M.Vite = Fgl[638]
for i, s in ipairs(M.Felce) do s[Fgl[800]] = i <= M.BY[Fgl[1036]].i and 1 or 2 end

M.ITEM = {
  [Fgl[524]] = { name = Fgl[514], icon = Fgl[198], q = 1, unique = true,
    flavor = Fgl[581] },
  [Fgl[104]] = { name = Fgl[1815], icon = Fgl[1167], q = 1, unique = true,
    flavor = Fgl[34],
    [Fgl[1777]] = Fgl[2177] },
  [Fgl[1319]] = { name = Fgl[425], icon = Fgl[1993], q = 1, unique = true,
    flavor = Fgl[1924],
    [Fgl[1777]] = Fgl[1242] },
  [Fgl[1064]] = { name = Fgl[266], icon = Fgl[862], q = 1, unique = true,
    flavor = Fgl[1457] },
  [Fgl[520]] = { name = Fgl[699], icon = Fgl[42], q = 1, unique = true,
    flavor = Fgl[1637],
    [Fgl[1777]] = Fgl[1043] },
  [Fgl[989]] = { name = Fgl[23], icon = Fgl[696], q = 1, unique = true,
    flavor = Fgl[397] },
  [Fgl[372]] = { name = Fgl[499], icon = Fgl[446], q = 1, unique = true,
    flavor = Fgl[2218] },
  [Fgl[1420]] = { name = Fgl[1349], icon = Fgl[427], q = 1, unique = true, [Fgl[975]] = true,
    flavor = Fgl[1566],
    [Fgl[1777]] = Fgl[529] },
  [Fgl[2141]] = { name = Fgl[2173], icon = Fgl[1671], q = 1, unique = true,
    flavor = Fgl[850],
    [Fgl[1777]] = Fgl[1453] },
  [Fgl[1545]] = { name = Fgl[1289], icon = Fgl[1993], q = 1, unique = true,
    flavor = Fgl[1135],
    [Fgl[1777]] = Fgl[1398] },
  [Fgl[2225]] = { name = Fgl[1318], icon = Fgl[1885], q = 1, unique = true, [Fgl[975]] = true,
    flavor = Fgl[519],
    [Fgl[1777]] = Fgl[2152] },
  [Fgl[1121]] = { name = Fgl[956], icon = Fgl[1880], q = 1, unique = true,
    flavor = Fgl[575] },
  [Fgl[927]] = { name = Fgl[1945], icon = Fgl[107], q = 4, unique = true,
    flavor = Fgl[746] },
  [Fgl[475]] = { name = Fgl[1152], icon = Fgl[360], q = 3, unique = true,
    flavor = Fgl[2269] },

  [Fgl[885]] = { name = Fgl[1828], icon = Fgl[1523], q = 4, unique = true, [Fgl[79]] = true,
    [Fgl[336]] = 1, flavor = Fgl[1426] },
}
for k, it in pairs(M.ITEM) do it.key = k end
 M.ORDER = { Fgl[524], Fgl[104], Fgl[1319], Fgl[1064], Fgl[520], Fgl[989], Fgl[372], Fgl[1420],
  Fgl[2141], Fgl[1545], Fgl[2225], Fgl[1121], Fgl[927], Fgl[475], Fgl[885] }

local function Counts()
  local t = {}
  for _, x in ipairs(M.Bag(true)) do t[x.it.key] = x.n end
  return t
 end
 function M.CheckGains()

  if not M.Betulla() then M.had = nil return end
  local now = Counts()
  local old = M.had
  M.had = now
  if not old then return end
  local got = {}
  for _, x in ipairs(M.Bag(true)) do
    local d = x.n - (old[x.it.key] or 0)
    if d > 0 then got[#got + 1] = { x.it.key, d } end
  end
  if #got > 0 then M.ShowGain(got) end
 end
 M.GAIN_SECS, M.GAIN_MAX = 6, 8
 local gain
 function M.ShowGain(list)
  local h = H()
  if not (h and list and #list > 0) then return end
  if not gain then
    gain = CreateFrame("Frame", Fgl[404], UIParent)
    gain:SetFrameStrata("DIALOG")
    gain:SetPoint("TOP", UIParent, "TOP", 0, -170)
    h.Chrome(gain)
    gain.head = h.DialogHeader(gain, Fgl[497], 160)
    gain.top = gain:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    gain.top:SetPoint("TOPLEFT", 22, -26)
    gain.foot = gain:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    gain.foot:SetText(Fgl[1936])
    gain:Hide()
    gain:SetScript("OnUpdate", function(self, el)
      self.left = (self.left or 0) - (el or 0)
      if self.left <= 0 then self:Hide() elseif self.left < 1 then self:SetAlpha(self.left) end
    end)
  end

  local items = {}
  for _, x in ipairs(gain:IsShown() and gain.items or {}) do items[#items + 1] = { x[1], x[2] } end
  for _, r in ipairs(list) do
    local merged = false
    for _, x in ipairs(items) do if x[1] == r[1] then x[2] = x[2] + r[2] merged = true end end
    if not merged then items[#items + 1] = { r[1], r[2] } end
  end
  if #items > M.GAIN_MAX then
    items = {}
    for i = math.max(1, #list - M.GAIN_MAX + 1), #list do items[#items + 1] = { list[i][1], list[i][2] } end
  end
  gain.items = items

  gain.rewBtns = gain.rewBtns or {}
  for i, r in ipairs(items) do
    local b = gain.rewBtns[i] or M.RewardBtn(gain)
    gain.rewBtns[i] = b
    local it = M.ITEM[r[1]]
    b.it = it
    b:ClearAllPoints()
    b:SetPoint("TOPLEFT", 22, -22 - (i - 1) * M.REW_ROW)
    b.icon:SetTexture(it.icon)
    if b.name.SetFontObject then b.name:SetFontObject(#it.name > 20 and "GameFontHighlightSmall" or "GameFontHighlight") end
    b.name:SetText(it.name)
    local cr, cg, cb = M.QColor(it.q or 1)
    b.name:SetTextColor(cr, cg, cb)
    b.count:SetText(r[2] > 1 and tostring(r[2]) or "")
    b:Show()
  end
  for i = #items + 1, #gain.rewBtns do gain.rewBtns[i]:Hide() end
  gain.foot:ClearAllPoints()
  gain.foot:SetPoint("TOPLEFT", 24, -26 - #items * M.REW_ROW)
  gain:SetSize(210, 52 + #items * M.REW_ROW)
  gain.left = M.GAIN_SECS
  gain:SetAlpha(1)
  gain:Show()
  M.GainSound(items)
end

function M.GainSound(items)
  local id = SOUNDKIT and (SOUNDKIT.UI_EPICLOOT_TOAST or SOUNDKIT.IG_BACKPACK_OPEN) or 862
  M.gainSound = id
  local function Play() if PlaySound then pcall(PlaySound, id, "SFX") end end
  if C_Timer and C_Timer.After then C_Timer.After(0.5, Play) else Play() end
 end
 M.SLOTS_N = 20

function M.Main() return not ns.alt and ns.recordGuid ~= nil and ns.me == ns.recordGuid end

local function rosmarino()
  local db = M.Main() and DB()
  if not db then return nil end
  if M.Testing() then
    local t = db[Fgl[1846]]
    return type(t) == "table" and t.who == ns.recordGuid and t or nil
  end
  local c = type(db[Fgl[609]]) == "table" and db[Fgl[609]] or nil
  if c and not c.who then c.who = ns.recordGuid end
  if not c or c.who ~= ns.recordGuid then
    local all = type(db.chains) == "table" and db.chains or nil
    local mine = all and type(all[ns.recordGuid]) == "table" and all[ns.recordGuid] or nil
    if c then
      db.chains = all or {}
      db.chains[c.who] = c
    end
    db[Fgl[609]] = mine
    if mine and db.chains then db.chains[ns.recordGuid] = nil end
    c = mine
  end
  return c
 end
 M.Betulla = rosmarino
 function M.Keep(c)
  local db = DB()
  if not db then return end
  if M.Testing() then
    if c then c[Fgl[1075]] = true end
    db[Fgl[1846]] = c
  else db[Fgl[609]] = c end
 end

function M.Apart()
  local db = M.Main() and DB()
  if not (db and M.Avena()) then return end
  local lv = U.Plain(UnitLevel and UnitLevel("player"), "number")
  local c = type(db[Fgl[609]]) == "table" and db[Fgl[609]] or nil
  if c and (c[Fgl[1075]] or (lv and lv < 60)) then
    c.who, c[Fgl[1075]] = c.who or ns.recordGuid, true
    if type(db[Fgl[1846]]) ~= "table" then db[Fgl[1846]] = c end
    db[Fgl[609]], c = nil, nil
  end
  if not (c and (c[Fgl[1396]] or c[Fgl[1951]])) and type(db.fame) == "table" then db.fame[ns.recordGuid] = nil end
 end
 local function Peers()
  local db = DB()
  if not db then return {} end
  db.peers = type(db.peers) == "table" and db.peers or {}
  return db.peers
 end

local function Fame()
  local db = DB()
  if not db then return {} end
  db.fame = type(db.fame) == "table" and db.fame or {}
  return db.fame
 end
 M.Fame = Fame
 local function Fem()
  local rec = ns.MyRecord and ns.MyRecord()
  return rec and rec.sex == 3 or false
 end
 local function issopo()
  local st = ns.state
  local g = st and st.admins and st.admins[Fgl[1598]]
  return g and st.members and st.members[g] or nil, g
 end
 local function edera() local r = issopo() return r and U.Short(r.name) or Fgl[792] end
 local function robinia() local _, g = issopo() return g ~= nil and g == ns.recordGuid end
 M.Eucalipto, M.Avena = edera, robinia

function M.Testing() return ns.db ~= nil and type(ns.db.opts) == "table" and ns.db.opts.testMode == true and robinia() end

local function MyName() return U.Short(U.FullName("player") or "") end

M.Cedro = { Fgl[482], "Horde", "Alliance", Fgl[348], Fgl[373], Fgl[1694], Fgl[1321], Fgl[70], Fgl[1675], Fgl[777] }
function M.Agrifoglio(s)
  s = tostring(s or "")
  local keep = {}
  for i, w in ipairs(M.Cedro) do
    s = s:gsub(w, function() keep[#keep + 1] = w return "\001" .. #keep .. "\002" end)
  end
  s = s:gsub("r", "v"):gsub("R", "V")
  return (s:gsub(Fgl[1647], function(n) return keep[tonumber(n)] end))
end

function M.Race()
  local name, tok = nil, nil
  if UnitRace then name, tok = UnitRace("player") end
  tok = P(tok, "string") or ""
  if tok == Fgl[679] or tok == Fgl[2202] then return Fgl[1107], Fgl[70] end

  return tok:lower(), P(name, "string") or (tok ~= "" and tok) or Fgl[1925]
end

function M.Say(s, tiglio)
  s = tostring(s or "")
  local _, rw = M.Race()
  s = s:gsub("%%R", function() return rw or "" end)
  local f = Fem()
  s = s:gsub("%[([^%]|]*)|([^%]|]*)%]", function(m, w) return f and w or m end)
  if tiglio then s = M.Agrifoglio(s) end
  s = s:gsub("%%C", edera())
  s = s:gsub("%%N", function()
    local rec = ns.MyRecord and ns.MyRecord()
    return (rec and rec.name and U.Short(rec.name)) or MyName()
  end)
  return s
 end
 local function WhoName(k)
  if k == Fgl[530] then return edera() end
  local w = M.WHO[k]
  return w and w.name or "?"
end
 local function Yellow(msg)
  if UIErrorsFrame and UIErrorsFrame.AddMessage then UIErrorsFrame:AddMessage(msg, 1, 0.82, 0) end
 end
 M.Yellow = Yellow
 local function MyClass()
  if not UnitClass then return "WARRIOR" end
  local _, c = UnitClass("player")
  return P(c, "string") or "WARRIOR"
end

local function assenzio() return M.Testing() and DB() and M.CLASS[DB()[Fgl[35]] or ""] and DB()[Fgl[35]] or MyClass() end
 M.Tulipano = assenzio
 function M.Orzo() return assenzio() ~= MyClass() end

M.SOGLIE = { [Fgl[329]] = { M.Agave, 3 }, [Fgl[2104]] = { M.Rosmarino, Fgl[62] }, [Fgl[1515]] = { M.Senape2, 1 }, [Fgl[1989]] = { 2, 6 },

  [Fgl[565]] = { 240, 90 } }
function M.Soglia(k) return M.SOGLIE[k][M.Orzo() and 2 or 1] end
 local function zinnia() return M.CLASS[assenzio()] or M.CLASS.WARRIOR end
 M.Zenzero = zinnia
 local function Solo() return not (IsInGroup and B(IsInGroup())) end
 local function Zone() return GetRealZoneText and P(GetRealZoneText(), "string") or nil end
 local function InBG() return U.InBattleground() or (UnitInBattleground ~= nil and P(UnitInBattleground("player"), "number") ~= nil) end
 local function limone() return UnitIsDeadOrGhost and B(UnitIsDeadOrGhost("player")) or false end

function M.AuraNow(w)
  local get = C_UnitAuras and C_UnitAuras.GetPlayerAuraBySpellID
  if not get then return false end
  for _, id in ipairs(w.ids) do
    local ok, a = pcall(get, id)
    if ok and type(a) == "table" then return true end
  end
  return false
 end

function M.Aura(w)
  if not w then return false end
  if w.ids and C_UnitAuras and C_UnitAuras.GetPlayerAuraBySpellID then
    for _, id in ipairs(w.ids) do
      local ok, a = pcall(C_UnitAuras.GetPlayerAuraBySpellID, id)
      if ok and type(a) == "table" then return true end
    end
  end
  local ids = {}
  for _, id in ipairs(w.ids or {}) do ids[id] = true end
  for i = 1, 40 do
    local name, sid
    if C_UnitAuras and C_UnitAuras.GetAuraDataByIndex then
      local ok, a = pcall(C_UnitAuras.GetAuraDataByIndex, "player", i, "HELPFUL")
      if not ok or type(a) ~= "table" then break end
      name, sid = P(a.name, "string"), P(a.spellId, "number")
    elseif UnitBuff then
      local ok, n, _, _, _, _, _, _, _, _, s = pcall(UnitBuff, "player", i)
      if not ok or n == nil then break end
      name, sid = P(n, "string"), P(s, "number")
    else
      break
    end
    if (sid and ids[sid]) or (name and w.names and w.names[name]) then return true end
  end
  return false
 end

function M.Agave2()
  local cls = MyClass()
  return (cls == "DRUID" or cls == "SHAMAN") and GetShapeshiftForm ~= nil and (P(GetShapeshiftForm(), "number") or 0) > 0
 end
 function M.Anice(w) return M.Aura(w) and not M.Agave2() end

function M.Around(w)
  local function Is(u)
    local name = P(UnitName and UnitName(u), "string")
    if name and w.names and w.names[name] then return true end
    local id = w.ids and M.NpcId(P(UnitGUID and UnitGUID(u), "string"))
    return id and w.ids[id] or false
  end
  if Is("target") then return true end
  for i = 1, 40 do
    local u = "nameplate" .. i
    if UnitExists and B(UnitExists(u)) and Is(u) then return true end
  end
  return false
 end

function M.PartState(prog, k)
  prog = type(prog) == "table" and prog or {}
  if prog[Fgl[484]] and prog[Fgl[484]][k] then return "given" end
  if prog[Fgl[1639]] and prog[Fgl[1639]][k] then return "done" end
  if prog.acc and prog.acc[k] then return "on" end
  return "new"
end

local function GoalText(goal, list)
  local t = M.Say(goal)
  if list and #list > 0 then
    t = t .. "\n"
    for _, x in ipairs(list) do t = t .. "\n- " .. M.Say(x) end
  end
  return t
 end

function M.PartTitle(k) return M.Say(M.Elleboro2[k].title) end
 function M.Crescione2() return M.Gelso[assenzio()] or 10 end
 function M.PartGoal(k)
  local d = k == Fgl[1627] and zinnia() or M.PART[k]

  if k == Fgl[1627] then return GoalText(d.name .. ":", d[Fgl[2302]]) end
  local t = {}
  for i, x in ipairs(d[Fgl[2302]]) do t[i] = "- " .. M.Say(x):gsub(Fgl[1923], tostring(M.Crescione2())) end
  return table.concat(t, "\n")
end

function M.Goal(s, prog, done)
  if not s then return "" end
  if s.key == Fgl[1903] then local V = ns.Quaderno return V and V.Corbezzolo and M.Say(V.Corbezzolo.goal) or "" end
  if not s.goal then return "" end

  local c = rosmarino()
  if s.goalReady and prog and c and c.step == s.key and c.state == "ready" then return M.Say(s.goalReady) end
  local lines = { GoalText(s.goal, s[Fgl[2302]]) }
  if s.obj and s.obj.kind == "parts" and (prog or done) then

    lines[2] = ""
    for _, k in ipairs(M.PARTS) do
      local st = done and "given" or M.PartState(prog, k)
      local t = "- " .. M.PartTitle(k) .. ": " .. (st == "new" and Fgl[30] or st == "on" and Fgl[173] or st == "done" and Fgl[667] or Fgl[1715])
      lines[#lines + 1] = (st == "done" or st == "given") and Fgl[326] .. t .. "|r" or t
    end
  elseif s.obj and s.obj.kind == Fgl[989] then
    lines[2] = ""
    local function Line(ok, t) lines[#lines + 1] = (ok and Fgl[326] or "") .. "- " .. t .. ": " .. (ok and 1 or 0) .. "/1" .. (ok and "|r" or "") end
    Line(done or M.Robinia(), Fgl[2137])
    Line(done or (prog ~= nil and M.Acero()), M.Say(Fgl[1773]))
  end
  return table.concat(lines, "\n")
end
 function M.Count(id)
  local n = (C_Item and C_Item.GetItemCount and C_Item.GetItemCount(id)) or (GetItemCount and GetItemCount(id)) or 0
  return P(n, "number") or 0
 end

function M.Voice(name)
  if not name then return nil end
  return { U.Nota(name .. (Fem() and Fgl[1948] or Fgl[588])), U.Nota(name) }
end

function M.Rosa(s, mode)
  local c = rosmarino()
  local prog = mode ~= "offer" and c and c.step == s.key and c.prog or nil
  local done = mode == "past"
  if s.key == Fgl[1903] then
    local V = ns.Quaderno
    local T = V and V.Corbezzolo or {}
    return { npc = edera(), icon = T.icon, title = T.title, body = mode == "complete" and M.Say(s[Fgl[1396]], true) or M.Say(T[Fgl[1399]]),
      goal = M.Goal(s, prog, done),
      rewards = T.rewards or s.give, voice = M.Voice((mode == "complete") and s.doneVoice or T.voice), mode = mode }
  end
  local who = mode == "complete" and (s.doneWho or (s.turnin ~= Fgl[939] and s.turnin) or s.who) or s.who
  local race = M.Race()
  local text = s[Fgl[1399]]
  local voice
  if mode == "complete" and s.doneVoice then
    voice = M.Voice(s.doneVoice)
  elseif mode ~= "complete" and s.voice then
    local g = Fem() and Fgl[1948] or Fgl[588]
    voice = {}
    if s.raceVoice then voice[#voice + 1] = U.Nota(s.voice .. "_" .. race .. g) voice[#voice + 1] = U.Nota(s.voice .. "_" .. race) end
    voice[#voice + 1] = U.Nota(s.voice .. g)
    voice[#voice + 1] = U.Nota(s.voice)
  end
  return { npc = WhoName(who), icon = (M.WHO[who] or {}).icon, title = s.title, mode = mode,
    body = M.Say(mode == "complete" and s[Fgl[1396]] or text, s[Fgl[975]] or (mode == "complete" and s[Fgl[346]])), small = mode ~= "complete" and s.small or nil,
    goal = M.Goal(s, prog, done), rewards = s.give, voice = voice }
end
 function M.Title(s)
  if not s then return "" end
  if s.key == Fgl[1903] then local V = ns.Quaderno return V and V.Corbezzolo and V.Corbezzolo.title or Fgl[243] end
  return s.title or ""
end

function M.Biancospino(c)
  local s = c and c[Fgl[364]] and M.BY[c[Fgl[364]]]
  return s and s[Fgl[2148]] and not c[Fgl[2252]] and true or false
 end
 function M.Waiting(c) return c ~= nil and c[Fgl[364]] ~= nil and (c[Fgl[306]] ~= nil or M.Biancospino(c)) end

function M.Passo(c)
  c = c or rosmarino()
  if not c then return nil end
  local key = not (M.Biancospino(c) and c.step) and c[Fgl[364]] or c.step
  local s = M.BY[key]
  if not s then return 1 end
  local n = 0
  for i = 1, s.i - 1 do n = n + ((M.Felce[i].obj and M.Felce[i].obj.kind == "parts") and #M.PARTS or 1) end
  if not c[Fgl[364]] and s.obj and s.obj.kind == "parts" then
    for _, k in ipairs(M.PARTS) do if c.prog and c.prog[Fgl[1639]] and c.prog[Fgl[1639]][k] then n = n + 1 end end
  end
  return n + 1
 end

function M.Mine()
  local c = rosmarino()
  if not c then return nil end

  return { s = M.Passo(c) or 1, d = (c[Fgl[1396]] or c[Fgl[1951]]) and true or nil, at = c.at, f = c[Fgl[1396]] and not c[Fgl[1075]] and not robinia() and c.doneAt or nil }
end
 local function Send(now)
  local me = M.Mine()
  if not (me and ns.C and ns.C.Send and ns.state) then return end

  if robinia() or rosmarino()[Fgl[1075]] then return end
  local guid = ns.recordGuid
  local function go() if ns.state then pcall(ns.C.Send, "X", { t = "ip", g = guid, s = me.s, d = me.d, f = me.f }) end end
  if now or not (C_Timer and C_Timer.After) then go() else C_Timer.After(M.SEND_MIN + math.random() * (M.SEND_MAX - M.SEND_MIN), go) end
 end
 M.SEND_MIN, M.SEND_MAX = 8, 60

function M.NotYet(s, text, voice)
  local who = s.who
  M.Show({ npc = WhoName(who), icon = (M.WHO[who] or {}).icon, title = M.Title(s), mode = "progress",
    body = M.Say(text, s[Fgl[975]]), voice = M.Voice(voice) })
end

M.GLOW_TEXT = Fgl[2298]

function M.Needed()
  local c = rosmarino()
  if not c or c[Fgl[1396]] or c[Fgl[364]] or (c.state ~= "active" and c.state ~= "ready") then return nil end
  local s = M.BY[c.step]
  if not (s and s.need) then return nil end
  local set = {}
  for _, id in ipairs(s.need) do set[id] = true end
  return set
 end

local function Wants(need, id)
  if not id then return false end
  if need[id] ~= nil then return need[id] end
  local get = (C_Item and C_Item.GetItemNameByID) or GetItemInfo
  local name = get and P(get(id), "string")
  return name ~= nil and need[name] or false
 end
 local glowing = {}
local function Glow(btn, on)
  if not btn then return end
  if on then
    if not btn[Fgl[1943]] then

      local t = btn:CreateTexture(nil, "OVERLAY")
      t:SetTexture(Fgl[479])
      t:SetBlendMode("ADD")
      t:SetVertexColor(1, 0.25, 0.15)
      t:SetAlpha(0.85)
      local w = (tonumber(btn:GetWidth()) or 37)
      t:SetSize(w * 1.8, w * 1.8)
      t:SetPoint("CENTER", btn, "CENTER", 0, 0)
      btn[Fgl[1943]] = t
    end
    btn[Fgl[1943]]:Show()
    glowing[btn] = true
  elseif btn[Fgl[1943]] then
    btn[Fgl[1943]]:Hide()
    glowing[btn] = nil
  end
 end
 local function SlotID(bag, slot)
  if C_Container and C_Container.GetContainerItemID then return P(C_Container.GetContainerItemID(bag, slot), "number") end
  if GetContainerItemID then return P(GetContainerItemID(bag, slot), "number") end
 end
 local function LinkID(link)
  link = P(link, "string")
  return link and tonumber(link:match(Fgl[512])) or nil
 end
 function M.Glow()
  local need = M.Needed()

  for btn in pairs(glowing) do
    if not need or not btn:IsShown() then Glow(btn, false) end
  end
  if not need then return end

  for i = 1, (NUM_CONTAINER_FRAMES or 13) do
    local f = _G[Fgl[1785] .. i]
    if f and f:IsShown() then
      local bag = f:GetID()
      local j = 1
      while _G[Fgl[1785] .. i .. Fgl[1988] .. j] do
        local b = _G[Fgl[1785] .. i .. Fgl[1988] .. j]
        local id = b:IsShown() and SlotID(b.GetBagID and b:GetBagID() or bag, b:GetID())
        Glow(b, Wants(need, id))
        j = j + 1
      end
    end
  end
  local cb = ContainerFrameCombinedBags
  if cb and cb:IsShown() and cb.EnumerateValidItems then
    for _, b in cb:EnumerateValidItems() do
      local id = b.GetBagID and SlotID(b:GetBagID(), b:GetID())
      Glow(b, Wants(need, id))
    end
  end

  local mf = MerchantFrame
  if mf and mf:IsShown() then
    local per = MERCHANT_ITEMS_PER_PAGE or 10
    for i = 1, per do
      local b = _G[Fgl[2021] .. i .. Fgl[1757]]
      local id
      if b and b:IsShown() and (mf.selectedTab or 1) == 1 and GetMerchantItemLink then
        id = LinkID(GetMerchantItemLink(((mf[Fgl[1031]] or 1) - 1) * per + i))
      end
      Glow(b, Wants(need, id))
    end
  end
 end

function M.ItemTipLine(tt, id)
  local need = M.Needed()
  if not (tt and need and Wants(need, id)) then return end
  tt:AddLine(M.GLOW_TEXT, 1, 0.3, 0.2)
end

local hooked = false
 function M.GlowHooks()
  if hooked then return end
  hooked = true
  local function Later() if C_Timer and C_Timer.After then C_Timer.After(0, function() pcall(M.Glow) end) else pcall(M.Glow) end end
  if hooksecurefunc then
    for _, fn in ipairs({ Fgl[1241], Fgl[1414], Fgl[629], Fgl[2226],
      Fgl[1418], Fgl[189], Fgl[2229], Fgl[539] }) do
      if type(_G[fn]) == "function" then pcall(hooksecurefunc, fn, Later) end
    end
  end
  for i = 1, (NUM_CONTAINER_FRAMES or 13) do
    local f = _G[Fgl[1785] .. i]
    if f and f.HookScript then pcall(f.HookScript, f, "OnShow", Later) end
  end
  if ContainerFrameCombinedBags and ContainerFrameCombinedBags.HookScript then
    pcall(ContainerFrameCombinedBags.HookScript, ContainerFrameCombinedBags, "OnShow", Later)
  end
  if TooltipDataProcessor and TooltipDataProcessor.AddTooltipPostCall and Enum and Enum.TooltipDataType then
    TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType[Fgl[1988]], function(tt, data)
      pcall(M.ItemTipLine, tt, data and P(data.id, "number"))
    end)
  elseif GameTooltip and GameTooltip.HookScript then
    pcall(GameTooltip.HookScript, GameTooltip, "OnTooltipSetItem", function(tt)
      local _, link = tt:GetItem()
      pcall(M.ItemTipLine, tt, LinkID(link))
    end)
  end
 end

local function Refresh()
  M.Arm()
  M.Marks()
  M.Nespolo()
  if M.tab and M.tab:IsShown() then M.TabRefresh(M.tab) end
  if M.CheckGains then M.CheckGains() end
  if M.Needed() then M.GlowHooks() end
  pcall(M.Glow)
  if M.Mango2 then pcall(M.Mango2) end
  if M.TestDraw then pcall(M.TestDraw) end
  if M.TrackDraw then pcall(M.TrackDraw) end
 end
 M.Betulla2 = Refresh
 function M.Riso(key, timo)
  local db = DB()
  if not db then return end
  if not M.Main() then return end
  local c = rosmarino() or { who = ns.recordGuid }
  M.Keep(c)
  c[Fgl[364]] = key
  if not timo then M.Rosmarino2() end
  Refresh()
end
 function M.Rosmarino2(unit, anchor)
  local c = rosmarino()
  local s = c and M.BY[c[Fgl[364]]]
  if not s then return false end
  if M.Biancospino(c) then c[Fgl[2252]] = U.Now() Refresh() end
  local q = M.Rosa(s, "offer")
  q.unit, q.anchor = unit, anchor
  q.onAnswer = function(yes) if yes then M.Sorbo(s.key) end end
  M.Show(q)
  return true
 end
 function M.Sorbo(key, timo)
  local db = DB()
  if not db then return end
  local old = rosmarino() or {}
  local s = M.BY[key]
  if not s or not M.Main() then return end
  M.Keep({ who = ns.recordGuid, step = key, at = U.Now(), state = s.obj and "active" or "ready", prog = {}, [Fgl[1300]] = old[Fgl[1300]],
    title = old.title, [Fgl[1396]] = nil, [Fgl[1075]] = old[Fgl[1075]],

    [Fgl[1951]] = (s.i > M.BY[Fgl[628]].i) and old[Fgl[1951]] or nil })
  Yellow(Fgl[1215] .. M.Title(s))
  Send(true)
  Refresh()
  M.Check()
  if s.obj and s.obj.kind == "parts" and not timo then M.OpenMenu() end

  if s[Fgl[896]] and not timo then M.OpenComplete("target") end
 end

function M.SetStep(key)
  local c = rosmarino()
  if c and (c.step or c[Fgl[364]] or c[Fgl[1396]]) then return end

  local lv = U.Plain(UnitLevel and UnitLevel("player"), "number")
  if lv and lv < 60 and not M.Testing() then return end
  M.Sorbo(key)
end

function M.Ready()
  local c = rosmarino()
  local s = c and M.BY[c.step]
  if not s or c.state ~= "active" then return end
  c.state = "ready"
  Yellow(s.goalReady and M.Say(s.goalReady) or (M.Title(s) .. Fgl[293]))

  if s.obj and s.turnin ~= Fgl[939] and M.Sound then M.Sound(Fgl[2103], 878) end
  if s.turnin == Fgl[939] and not (s[Fgl[2245]] and M.Aloe2()) then M.OpenComplete() end
  Refresh()
end
 function M.OpenComplete(unit)
  local c = rosmarino()
  local s = c and M.BY[c.step]
  if not (s and c.state == "ready") then return false end

  if M.cur and M.cur.ends == s.key and qw and qw:IsShown() then return true end
  local q = M.Rosa(s, "complete")
  if s.key == Fgl[1903] then q.title = M.Title(s) end
  q.unit = unit
  q.ends = s.key
  q.onAnswer = function(yes) if yes then M.Finish(s.key) elseif s.key == Fgl[1049] then M.Check() end end
  M.Show(q)
  return true
 end

local function V3() return ns.Quaderno and ns.Quaderno.Kit end

M.Tamerice2 = {
  tall = 0.58,
  gap = 0.5,
  dark = 0.88,

  walk = 4.4, voice = 4.2, back = 13, alone = 19.5, over = 32.4,
  leave = 0.9,
}
M.Salice = Fgl[1392]

local A = { [Fgl[1035]] = 0, [Fgl[170]] = 1, [Fgl[591]] = 6, retreat = 13, ask = 65, [Fgl[868]] = 74, [Fgl[311]] = 77, beg = 79, [Fgl[1052]] = 114, [Fgl[789]] = 115 }
M.HIM = {
  { 4.4, A.beg, 0.85 },
  { 8.3, A.ask, 1 },
  { 9.4, A[Fgl[311]], 0.9 },
  { 12.7, A[Fgl[868]], 0.85 },
  { 15.5, A[Fgl[170]], 0.8 }, { 17.5, A[Fgl[591]], 1 },
}
M.YOU = {
  { 4.4, A[Fgl[311]], 0.9 }, { 8.4, A[Fgl[1035]], 1 }, { 9.8, A[Fgl[311]], 0.9 },
  { 13, A.retreat, 0.6 }, { 14.4, A[Fgl[1035]], 1 },
  { 16.1, A[Fgl[1052]], 1 }, { 17.6, A[Fgl[789]], 1 },
}

M.BODY = {
  Orc2 = { [Fgl[311]] = 3.67, [Fgl[1551]] = 2.2, head = { 0.445, -0.024, 0.045, 0.35, 0.45 } },
  Orc3 = { [Fgl[311]] = 1.33, [Fgl[1551]] = 0.65, head = { 0.623, -0.037, 0.094, 0.6, 0.75 } },
  Scourge2 = { [Fgl[311]] = 0.53, [Fgl[1551]] = 1.25, head = { 0.218, 0.428, 0.061, 0.6, 0.75 } },
  Scourge3 = { [Fgl[311]] = 3, [Fgl[1551]] = 1.35, head = { 0.511, 0.017, 0.041, 0.6, 0.75 } },
  Menta = { [Fgl[311]] = 1, [Fgl[1551]] = 1.2, head = { 0.752, -0.124, 0.062, 0.15, 0.75 } },
  Lampone = { [Fgl[311]] = 0.8, [Fgl[1551]] = 1.3, head = { 0.667, -0.189, 0.06, -0.6, 0.75 } },
  Pero = { [Fgl[311]] = 3.67, [Fgl[1551]] = 1.85, head = { 0.062, 0.268, 0.083, -0.6, 0.75 } },
  Crescione = { [Fgl[311]] = 1.33, [Fgl[1551]] = 0.7, head = { 0.289, -0.055, 0.03, -0.6, 0.75 } },
}
function M.BodyOf(unit)
  local tok = UnitRace and P((select(2, UnitRace(unit))), "string")
  local sex = UnitSex and P(UnitSex(unit), "number")
  return M.BODY[(tok or "") .. (sex or "")] or M.BODY.Menta
 end

M.SHOTS = {
  { 0, 0, nil, 1, 0, 0 }, { 4.4, 0, nil, 1, 0, 0 },
  { 12.5, 0.25, nil, 0.88, -0.08, 0 },
  { 13.5, 0.35, 0.55, 0.78, -0.12, 0 },
  { 15.5, 0.3, 0.5, 0.8, -0.1, 0.02 },
  { 17.6, 0, 0.3, 0.8, -0.04, 0.14 },
  { 20, 0, 0, 0.6, 0.02, 0.3, head = true },
  { 27.7, 0, 0, 0.175, nil, nil, head = true },
  { 32.4, 0, 0, 0.16, nil, nil, head = true },
}
local ortica

local function Sees(unit)
  local function Yes(f) return not f or P(f(unit), "boolean") ~= false end
  return Yes(UnitExists) and Yes(UnitIsVisible)
end
 local function genziana()
  if robinia() then
    local other = UnitIsPlayer and P(UnitIsPlayer("target"), "boolean") == true and Sees("target")
    return "player", other and "target" or "player"
  end
  local r = issopo()
  local u = r and ns.Sfide and ns.Sfide.UnitFor and ns.Sfide.UnitFor(r.name)
  return "player", (u and Sees(u)) and u or nil
 end
 local function Anim(a, id, speed, from) pcall(a.SetAnimation, a, id, 0, speed or 1, from or 0) end
 local function Smooth(p) p = min(1, max(0, p)) return p * p * (3 - 2 * p) end
 local function Tall(a)
  local ok, _, _, z1, _, _, z2 = pcall(a.GetActiveBoundingBox, a)
  return ok and type(z1) == "number" and type(z2) == "number" and z2 - z1 or 0
 end

local function Look(sc, x, y, z, dist, turn, up)
  local flat = dist * cos(up)
  pcall(sc.SetCameraPosition, sc, x + flat * cos(turn), y + flat * sin(turn), z + dist * sin(up))
  pcall(sc.SetCameraOrientationByYawPitchRoll, sc, math.pi + turn, up, 0)
end
 local function avena(f)
  if f[Fgl[1145]] and StopSound then pcall(StopSound, f[Fgl[1145]], 700) end
  f[Fgl[1145]] = nil
 end

local function ginestra()
  local c = rosmarino()
  if not (c and c.step == Fgl[2131] and c.state == "ready") then return end
  Sound(Fgl[2103], 878)
  Yellow(M.Title(M.BY[Fgl[2131]]) .. Fgl[1350])
  M.Finish(Fgl[2131])
end

local function pioppo(broken)
  local f = ortica
  if not (f and f.at) or f.out then return end
  f.out = GetTime()
  if f.xb then f.xb:EnableMouse(false) end
  f:EnableMouse(false)
  avena(f)
  if broken == true then M.OpenComplete(f.unit) else ginestra() end
 end
 M.Segale = pioppo

local function Moves(f, a, list, key, t)
  local n, due = f[key] or 0, nil
  while list[n + 1] and t >= list[n + 1][1] do n = n + 1 due = list[n] end
  f[key] = n
  if due then
    Anim(a, due[2], due[3])
    f.again[key] = due[2] == A[Fgl[311]] and { due[1], f.body[key][Fgl[311]] / due[3], due[3] } or nil
  else

    local g = f.again[key]
    if g and t >= g[1] + g[2] then g[1] = t Anim(a, A[Fgl[311]], g[3]) end
  end
 end

local function Shot(f, sc, t)
  local S, n = M.SHOTS, 1
  while S[n + 1] and t >= S[n + 1][1] do n = n + 1 end
  local a, b = S[n], S[n + 1] or S[n]
  local k = b ~= a and (t - a[1]) / (b[1] - a[1]) or 0
  if b ~= S[#S] then k = Smooth(k) end
  local tall, h = f.tall, sc.tallest
  local function Mix(u, v) return u + (v - u) * k end
  local function At(s)
    if not s.head then return 0, M.Tamerice2.gap * h * s[2], s[3] and s[3] * tall or sc.cz, sc.d * s[4], s[5], s[6] end

    local e = f.body[Fgl[791]].head
    local c, n = cos(f.yaw or 0), sin(f.yaw or 0)
    return (e[1] * c - e[2] * n) * tall, M.Tamerice2.gap * h + (e[1] * n + e[2] * c) * tall, e[3] * tall,
      sc.d * tall / h * s[4], s[5] or e[4], s[6] or e[5]
  end
  local ax, ay, az, ad, aa, ae = At(a)
  local bx, by, bz, bd, ba, be = At(b)
  return Mix(ax, bx), Mix(ay, by), Mix(az, bz), ad * (bd / ad) ^ k, Mix(aa, ba), Mix(ae, be)
end
 function M.Tasso2()
  local f = ortica
  if not (f and f.at) then return end
  local now, m, sc = GetTime(), M.Tamerice2, f[Fgl[2245]]
  local you, him = sc.you, sc.him
  if f.out then

    local p = min(1, (now - f.out) / m.leave)
    f.veil:SetAlpha(f.dark * (1 - p))

    sc:SetAlpha(min(f.seen or 0, max(0, 1 - 4 * p)))
    if f.xb then f.xb:SetAlpha(1 - p) end
    if p >= 1 then f.at = nil f:SetScript("OnUpdate", nil) f:Hide() end
    return
  end
  local lit = min(1, (now - f.at) / 0.8)
  f.dark = m.dark * lit
  f.veil:SetAlpha(f.dark)
  if f.xb then f.xb:SetAlpha(lit) end
  if not f.framed then
    if you:IsLoaded() and him:IsLoaded() then

      f.tall = Tall(him)
      sc.actor = f.tall >= Tall(you) and him or you
      if not V3().Frame(sc, m.tall) then pioppo(true) return end
      f.framed = true
    elseif now - f.at > 2 then
      M.Log(Fgl[694], Fgl[1929])
      pioppo(true)
    end
    return
  end
  if not f.go then
    f.go = now
    Anim(you, 4, 0.55)
    Anim(him, 4, 0.5)
    if PlaySoundFile then
      local ok, will, h = pcall(PlaySoundFile, U.Nota(M.Salice), "Master")
      if ok and will then f[Fgl[1145]] = h end
    end
  end
  local t = now - f.go
  local h = sc.tallest

  local p = min(1, t / m.walk)
  local y = (sc.half + 0.6 * h) * (1 - p) + m.gap * h * p
  local yaw = 1.3 - 0.35 * min(1, max(0, (t - m.walk) / 0.6))
  pcall(you.SetPosition, you, 0, -y - 0.3 * h * Smooth((t - m.back) / 1.4), 0)
  pcall(him.SetPosition, him, 0, y, 0)
  pcall(you.SetYaw, you, yaw)
  pcall(him.SetYaw, him, -yaw)

  Moves(f, you, M.YOU, Fgl[1467], t)
  Moves(f, him, M.HIM, Fgl[791], t)
  f.yaw = -yaw
  if t >= m.voice and not f.spoke then
    f.spoke = true
    M.PlayVoice(M.Rosa(M.BY[Fgl[2131]], "complete"))
  end
  Look(sc, Shot(f, sc, t))
  local k = Smooth((t - m.alone) / 3)

  pcall(you.SetAlpha, you, 1 - k)
  f.dark = f.dark + (0.96 - m.dark) * k
  f.veil:SetAlpha(f.dark)
  f.seen = min(1, t / 0.8)
  sc:SetAlpha(f.seen)
  if t >= m.over then
    f[Fgl[1145]] = nil
    pioppo()
  end
 end
 local function verbena()
  local f = CreateFrame("Frame", Fgl[1177], UIParent)
  f:Hide()
  f:SetFrameStrata("FULLSCREEN_DIALOG")
  f:SetAllPoints(UIParent)
  f:EnableMouse(true)
  f.veil = f:CreateTexture(nil, "BACKGROUND")
  f.veil:SetAllPoints()
  f.veil:SetColorTexture(0, 0, 0, 1)
  f[Fgl[2245]] = V3().Viola2(f)
  if f[Fgl[2245]] then
    local ok, a = pcall(f[Fgl[2245]].CreateActor, f[Fgl[2245]])
    if ok and a and a.SetModelByUnit then f[Fgl[2245]].you, f[Fgl[2245]].him = f[Fgl[2245]].actor, a else f[Fgl[2245]]:Hide() f[Fgl[2245]] = nil end
  end
  if f[Fgl[2245]] then

    local op = Enum and Enum.ModelBlendOperation and Enum.ModelBlendOperation.Anim or 1
    for _, a in ipairs({ f[Fgl[2245]].you, f[Fgl[2245]].him }) do pcall(a.SetAnimationBlendOperation, a, op) end
  end
  local h = H()
  if h and h.CloseX then
    f.xb = h.CloseX(f, function() pioppo() end)
    f.xb:SetSize(44, 44)
    f.xb:ClearAllPoints()
    f.xb:SetPoint("TOPRIGHT", -14, -14)
    f.xb:SetFrameLevel(f:GetFrameLevel() + 20)
  end

  f:SetScript("OnHide", function()
    if not f.at then return end
    local go = not f.out
    f.at = nil
    f:SetScript("OnUpdate", nil)
    if go then
      avena(f)
      if C_Timer and C_Timer.After then C_Timer.After(0, ginestra) else ginestra() end
    end
  end)
  f:RegisterEvent("PLAYER_REGEN_DISABLED")
  f:SetScript("OnEvent", function() pioppo() end)
  if UISpecialFrames then table.insert(UISpecialFrames, Fgl[1177]) end
  return f
 end

function M.Aloe2()
  if not (V3() and GetTime) then return false end
  if ortica and ortica.at and not ortica.out then return true end
  local you, him = genziana()
  if not (you and him) then return false end
  ortica = ortica or verbena()
  local f = ortica
  local sc = f[Fgl[2245]]
  if not sc then return false end

  for a, u in pairs({ [sc.you] = you, [sc.him] = him }) do
    local ok, done = pcall(a.SetModelByUnit, a, u, true, true, true, true)
    if not ok or done == false then M.Log(Fgl[694], Fgl[1559] .. u) return false end
  end
  f.unit = him ~= "player" and him or nil
  f.again, f.body = {}, { [Fgl[1467]] = M.BodyOf(you), [Fgl[791]] = M.BodyOf(him) }
  f.framed, f.go, f.out, f.spoke, f[Fgl[1145]], f[Fgl[1467]], f[Fgl[791]], f.seen, f.dark = nil, nil, nil, nil, nil, nil, nil, 0, 0
  f.veil:SetAlpha(0)
  sc:SetAlpha(0)
  if f.xb then f.xb:SetAlpha(0) f.xb:EnableMouse(true) end
  f:EnableMouse(true)
  f.at = GetTime()
  f:Show()
  sc:Show()
  f:SetScript("OnUpdate", M.Tasso2)
  return true
 end

function M.Finish(key)
  local c = rosmarino()
  if not (c and c.step == key and c.state == "ready") then return end
  local s = M.BY[key]
  c.state = "done"
  if s.after == Fgl[1300] then M.Ginestra(true) elseif s.after == Fgl[1216] then M.Ginestra(false) end
  if s[Fgl[1951]] then
    c[Fgl[1951]] = U.Now()
    if ns.recordGuid and not c[Fgl[1075]] then Fame()[ns.recordGuid] = c[Fgl[1951]] end
    M.Larice()
  end
  if s.final then
    c[Fgl[1396]] = true
    c.doneAt = U.Now()
    if not c[Fgl[1075]] and not robinia() and ns.recordGuid then M.Finished()[ns.recordGuid] = c.doneAt end
    Send(true)
    Refresh()

    M.FinishQuery()
    pcall(M.Pero2)

    if C_Timer and C_Timer.After then C_Timer.After(5, function() pcall(M.Peonia) end) end
    return
  end
  local nxt = M.Felce[s.i + 1]
  if nxt then
    c[Fgl[364]], c[Fgl[2252]] = nxt.key, nil
    if nxt.key == Fgl[2131] then M.FinishQuery() end
    if nxt.opens then

      c[Fgl[364]] = nil
      M.Sorbo(nxt.key, true)
      M.OpenComplete()
      return
    elseif nxt[Fgl[2148]] then

    elseif nxt.delay then
      c[Fgl[306]] = U.Now() + nxt.delay
      if C_Timer and C_Timer.After then C_Timer.After(nxt.delay, function() local k = rosmarino() if k and k[Fgl[364]] == nxt.key then k[Fgl[306]] = nil M.Rosmarino2() Refresh() end end) end
    else
      M.Rosmarino2()
    end
  end
  Send(true)
  Refresh()
end

function M.Larice()
  local N = ns.News
  if N and N.Banner then
    pcall(N.Banner, Fgl[1320], Fgl[2115], { 1, 0.82, 0 }, nil,
      { head = Fgl[1388], icon = M.Calla })
  end
  if PlaySound then pcall(PlaySound, 888, "Master") end
 end

local function Cur()
  local c = rosmarino()
  if not c or c[Fgl[1396]] or c[Fgl[364]] or c.state ~= "active" then return nil end
  return M.BY[c.step], c
 end
 local function Prog(c) c.prog = type(c.prog) == "table" and c.prog or {} return c.prog end
 local function zenzero()
  local s, c = Cur()
  if not (s and s.obj.kind == "parts") then return nil end
  local p = Prog(c)
  if M.PartState(p, Fgl[1627]) ~= "on" then return nil end
  return zinnia(), p, c
 end
 M.CLASS_KEYS = { Fgl[1838], Fgl[2104], "mc", "br", Fgl[1114], "re", "grp", "guard", Fgl[450], Fgl[898], "dead" }

M.AGAIN = Fgl[1661]
function M.Again()
  local c = rosmarino()
  if not c or c.again or M.Testing() or ns.recordGuid ~= M.AGAIN then return end
  c.again = true
  local s, p = M.BY[c.step], Prog(c)
  if c[Fgl[1396]] or not (s and s.obj.kind == "parts" and p[Fgl[1639]] and p[Fgl[1639]][Fgl[1125]]) then return end
  p[Fgl[1639]][Fgl[1125]] = nil
  if p[Fgl[484]] then p[Fgl[484]][Fgl[1125]] = nil end
  if c.state == "ready" then c.state = "active" end
 end

function M.PartDone(k)
  local s, c = Cur()
  if not (s and s.obj.kind == "parts") then return end
  local p = Prog(c)

  if M.PartState(p, k) ~= "on" then return end
  p[Fgl[1639]] = p[Fgl[1639]] or {}
  p[Fgl[1639]][k] = true
  if k == Fgl[1627] then M.Prugno(Fgl[1643]) end
  M.Log(Fgl[1075], k .. (k == Fgl[1627] and " (" .. assenzio() .. ")" or "") .. Fgl[1299])
  Yellow(M.PartTitle(k) .. Fgl[560])
  if M.Sound then M.Sound(Fgl[2103], 878) end
  Send(true)
  Refresh()
end

function M.PartTake(k)
  local s, c = Cur()
  if not (s and s.obj.kind == "parts") or M.PartState(c.prog, k) ~= "new" then return end
  local p = Prog(c)
  p.acc = p.acc or {}
  p.acc[k] = true
  if k == Fgl[1627] then

    for _, x in ipairs(M.CLASS_KEYS) do p[x] = nil end
    if M.Testing() and not M[Fgl[158]] then M.Bosso(assenzio(), true) end
    M.Prugno("acc")
  end
  Yellow(Fgl[1215] .. M.PartTitle(k))
  Refresh()
end
 function M.PartGive(k)
  local s, c = Cur()
  if not (s and s.obj.kind == "parts") or M.PartState(c.prog, k) ~= "done" then return end
  local p = Prog(c)
  p[Fgl[484]] = p[Fgl[484]] or {}
  p[Fgl[484]][k] = true
  if k == Fgl[1627] then M.Prugno(Fgl[1478]) end
  local n = 0
  for _, x in ipairs(M.PARTS) do if p[Fgl[484]][x] then n = n + 1 end end
  Yellow(Fgl[1308] .. n .. "/" .. #M.PARTS)
  if n >= #M.PARTS then M.Ready() else Refresh() end
 end

function M.Melo2(k, mode)

  local T, v = M.Elleboro2[k], k
  if k == Fgl[1627] then T, v = zinnia(), assenzio():lower() end
  return { npc = WhoName(Fgl[1278]), icon = M.WHO[Fgl[1278]].icon, title = M.PartTitle(k), mode = mode,
    body = M.Say(mode == "complete" and T[Fgl[1396]] or T[Fgl[1399]]), goal = M.PartGoal(k),
    voice = M.Voice(Fgl[1086] .. v .. (mode == "complete" and Fgl[2038] or "")) }
end

function M.OpenPart(k, unit)
  local s, c = Cur()
  if not (s and s.obj.kind == "parts") then return false end
  local st = M.PartState(c.prog, k)
  local mode = st == "new" and "offer" or st == "done" and "complete" or "progress"
  local q = M.Melo2(k, mode)
  q.unit = unit
  q.onAnswer = function(yes)
    if yes == nil then return end
    if yes then if mode == "complete" then M.PartGive(k) else M.PartTake(k) end end
    local k2 = rosmarino()
    if k2 and k2.state == "ready" then M.OpenComplete(unit) else M.OpenMenu(unit) end
  end
  M.Show(q)
  return true
 end

function M.OpenMenu(unit)
  local s, c = Cur()
  if not (s and s.obj.kind == "parts") then return false end
  local on, new = {}, {}
  for _, k in ipairs(M.PARTS) do
    local st = M.PartState(c.prog, k)
    local row = { [Fgl[1399]] = M.PartTitle(k), st = st, key = k, onClick = function() M.OpenPart(k, unit) end }
    if st == "new" then new[#new + 1] = row elseif st ~= "given" then on[#on + 1] = row end
  end
  local rows = {}
  if #on > 0 then rows[#rows + 1] = { head = Fgl[2321] } for _, r in ipairs(on) do rows[#rows + 1] = r end end
  if #new > 0 then rows[#rows + 1] = { head = Fgl[960] } for _, r in ipairs(new) do rows[#rows + 1] = r end end
  M.Show({ npc = WhoName(Fgl[1278]), icon = M.WHO[Fgl[1278]].icon, unit = unit, title = s.title, mode = Fgl[1892], nomark = true,
    body = M.MENU_TEXT, rows = rows })
  return true
 end

function M.Robinia()
  if M[Fgl[269]] then return true end
  if M.Castagno2.id then return M.Count(M.Castagno2.id) > 0 end
  local C = C_Container
  if not (C and C.GetContainerNumSlots and C.GetContainerItemLink) then return false end
  local want = "[" .. M.Castagno2.name .. "]"
  for bag = 0, 4 do
    for slot = 1, P(C.GetContainerNumSlots(bag), "number") or 0 do
      local l = P(C.GetContainerItemLink(bag, slot), "string")
      if l and l:find(want, 1, true) then
        M.Castagno2.id = tonumber(l:match(Fgl[512]))
        return true
      end
    end
  end
  return false
 end

local sesamo = { Fgl[793], Fgl[1105], Fgl[2029], Fgl[781] }
function M.Biancospino2(msg)
  local low = msg:lower()
  for i = 4, 1, -1 do
    if msg == _G[Fgl[1221] .. i] or low:find(sesamo[i], 1, true) == 1 then return i end
    local a, b = tostring(_G[Fgl[284] .. i] or ""):match(Fgl[1202])
    if a and #a > 0 and msg:sub(1, #a) == a and (b == "" or msg:sub(-#b) == b) then return i end
  end
 end

M.Rabarbaro = 120
 function M.Acero()
  if M[Fgl[766]] then return true end
  if M[Fgl[957]] then return M[Fgl[957]] == 4 end
  local c = rosmarino()
  local at = c and type(c.prog) == "table" and tonumber(c.prog[Fgl[1111]])
  return at ~= nil and U.Now() - at < M.Rabarbaro
 end
 function M.Mango(level)
  if M[Fgl[957]] == level then return end
  M[Fgl[957]] = level
  local c = rosmarino()
  if not c or c[Fgl[1396]] or c[Fgl[364]] or c.step ~= Fgl[1049] or c.state == "done" then return end
  Prog(c)[Fgl[1111]] = level == 4 and U.Now() or nil
  M.Check()
  Refresh()

  local t = c.state == "ready" and P(UnitName and UnitName("target"), "string")
  if t and M.WHO[Fgl[1886]].names[t] then M.OpenComplete("target") end
 end

function M.Check()
  local k = rosmarino()
  if k and k.step == Fgl[1049] and k.state == "ready" and not k[Fgl[364]] and not k[Fgl[1396]] and not k.test
    and not (M.Robinia() and M.Acero())

    and not (M.cur and M.cur.ends == Fgl[1049] and qw and qw:IsShown()) then
    k.state = "active"
    Refresh()
  end
  local s, c = Cur()
  if not s then return end
  if not s.obj then M.Ready() return end
  if s.obj.kind == Fgl[989] then
    local p = Prog(c)
    local has = M.Robinia()
    if has and not p[Fgl[989]] then Yellow(Fgl[1348]) end
    if (has or nil) ~= p[Fgl[989]] then p[Fgl[989]] = has or nil Refresh() end
    if has and M.Acero() then M.Ready() end
  end
 end

local function Has(text, words)
  local low = text:lower()
  for _, w in ipairs(words) do if low:find(w, 1, true) then return true end end
  return false
 end
 function M.Finocchio(text)
  text = P(text, "string")
  if not text then return end
  local s, c = Cur()
  if not s then return end
  local o = s.obj
  if o.kind == Fgl[197] then
    if Has(text, o.words) and (robinia() or text:find(edera(), 1, true)) then
      if o.item and M.Count(o.item) < 1 then M.NotYet(s, o.noItem, o.noVoice) return end
      M.Ready()
    end
  elseif o.kind == Fgl[361] then
    if Has(text, { Fgl[1890] }) then
      local p = Prog(c)

      if not (M[Fgl[2273]] and Now() - M[Fgl[2273]] < 120) and not M.Around(M.WHO[Fgl[196]]) then Yellow(Fgl[983]) return end
      if o[Fgl[1231]] and not M.Anice(M.Dalia) then Yellow(M.Say(Fgl[2098])) return end
      p[Fgl[361]] = { at = Now(), pos = { M.Pos() } }
      Yellow(Fgl[1476] .. M.Rovere .. Fgl[412])
      M.Arm()
    end
  elseif o.kind == "parts" and Has(text, { Fgl[1890] }) then
    local p = Prog(c)
    if M.PartState(p, Fgl[1814]) == "on" then M.Lupino2(p) end
  end
 end

function M.OnSystem(msg)
  msg = P(msg, "string")
  if not msg then return end
  local level = M.Biancospino2(msg)
  if level then M.Mango(level) return end
  if msg:find(M.Aloe, 1, true) and msg:find(Fgl[177], 1, true) then
    local t, p = zenzero()
    if t and not msg:find(Fgl[1078], 1, true) then p[Fgl[295]], p[Fgl[1114]] = nil, nil end
  end
  local s = Cur()
  if s and s.obj.kind == Fgl[1557] then M.Lavanda(ns.T.DuelOf(msg)) end
 end

function M.Lavanda(won, lost, ko)
  if not won then return end
  local st = ns.state
  local rec = st and st.members and st.members[ns.recordGuid]
  won, lost = U.Short(won), U.Short(lost)
  if won ~= MyName() and not (rec and won == U.Short(rec.name)) then return end
  if not robinia() then
    if lost ~= edera() then return end

    local _, guid = issopo()
    local tg = P(UnitGUID and UnitGUID("target"), "string")
    if tg and guid and tg ~= guid and tg:find(Fgl[325]) and U.Short(U.FullName("target") or "") == lost then return end
  end
  if not ko then Yellow(lost .. Fgl[1789]) return end
  M.Log(Fgl[1075], Fgl[969] .. won .. Fgl[1836] .. lost)
  M.Ready()
end

local seen, seenN = {}, 0
 M.seen = seen
 function M.UnitInfo(u)
  local t = M.Unit and M.Unit(u)
  if t and t.guid then
    local x = seen[t.guid]
    if not x then
      x = {}
      seenN = seenN + 1
      if seenN >= 400 then
        seenN = 0
        for g, o in pairs(seen) do if Now() - (o.at or 0) > 600 then seen[g] = nil else seenN = seenN + 1 end end
        if seenN > 300 then seenN = 300 end
      end
    end
    x.id, x.name, x.lv, x.cl = t.id, t.name, t.lv or x.lv, t.cl or x.cl
    x.ctype = P(UnitCreatureType and UnitCreatureType(u), "string") or x.ctype
    x.at = Now()
    seen[t.guid] = x
    t.ctype = x.ctype
    if t.name == M.Corniolo then M[Fgl[733]] = Now() end
  end
  if UnitCanAttack and B(UnitCanAttack("player", u)) then M.foeLv = P(UnitLevel and UnitLevel(u), "number") or M.foeLv end
  return t
 end
 local function mirto(x) return x and (x.cl == Fgl[1951] or x.cl == Fgl[241] or x.cl == Fgl[2143]) or false end

local looted = {}
function M.Frassino2()
  local s, c = Cur()
  if not s then return end
  local n = GetNumLootItems and P(GetNumLootItems(), "number") or 0
  local acero = IsFishingLoot and B(IsFishingLoot())
  if acero then return end
  local srcs = {}
  for i = 1, max(1, n) do
    local g = GetLootSourceInfo and P((GetLootSourceInfo(i)), "string")
    if g then srcs[g] = true end
  end
  local t, p = zenzero()

  if t and t.kind == Fgl[1702] and p.br and Now() - (p.br[Fgl[708]] or 0) <= M.Soglia(Fgl[1989]) then p.br.win = true end

  if t and t.kind == Fgl[1736] and next(srcs) == nil and p[Fgl[1114]] and M.InPlaceOf(M.Aloe) then M.Ribes2(p) return end
  for g in pairs(srcs) do
    local id, kind = M.NpcId(g)
    local x = seen[g]
    if s.obj.kind == Fgl[1964] and id == M.Pino2 and kind ~= Fgl[281] and Solo() and not Prog(c)[Fgl[1628]] then M.Ready() return end
    if t then
      if t.kind == Fgl[1702] and p.br and not p.br.win and kind == Fgl[1950] then M.Tulipano2(Fgl[1200]) end
      if t.kind == Fgl[1736] and kind == Fgl[281] and id == M.Sesamo then M.Ribes2(p) end

      if t.kind == Fgl[329] and not M.sawKill and kind == Fgl[1950] and Solo() and (not x or not x.lv or x.lv >= M.Tiglio) then
        looted[g] = Now()
        local k = 0
        for gg, at in pairs(looted) do if Now() - at <= M.Abete then k = k + 1 else looted[gg] = nil end end
        if k >= M.Soglia(Fgl[329]) then M.PartDone(Fgl[1627]) end
      end
    end
  end
 end

function M.LootClosed()
  local t, p = zenzero()
  if t and t.kind == Fgl[1702] and p.br and p.br.win then p.br.win = nil p.br[Fgl[708]] = Now() end
 end

function M.InPlaceOf(want)
  if not GetInstanceInfo then return false end
  local ok, name, _, _, _, _, _, _, id = pcall(GetInstanceInfo)
  if not ok then return false end
  id = P(id, "number")
  return P(name, "string") == want or (id ~= nil and id == M.PLACE_ID[want])
end

function M.Ribes2(p)
  if not M.Orzo() and (p.grp or not Solo()) then Yellow(Fgl[1960] .. (Fem() and "a" or "o") .. ".") return end
  if p[Fgl[295]] then Yellow(Fgl[1171]) return end
  p[Fgl[1114]] = nil
  M.PartDone(Fgl[1627])
end

local mill = {}
function M.OnKill(who, faggio)
  M.sawKill = true
  local t, p = zenzero()
  if not t or not Solo() then return end
  who = P(who, "string")
  if who and who:find(Fgl[325]) and who ~= P(UnitGUID and UnitGUID("player"), "string") then return end
  if t.kind == Fgl[1702] then
    if p.br then M.Tulipano2(Fgl[1200]) end
  elseif t.kind == Fgl[329] then
    local g = P(faggio, "string")
    local x = g and seen[g]
    if g then
      local _, kind = M.NpcId(g)
      if kind ~= Fgl[1950] then return end

      if not x and M.plateAt and Now() - M.plateAt < 60 then return end
    end
    local lv = x and x.lv or not x and M.foeLv

    if lv and lv > 0 and lv < M.Tiglio then return end
    local k = {}
    for _, at in ipairs(mill) do if Now() - at <= M.Arnica then k[#k + 1] = at end end
    k[#k + 1] = Now()
    mill = k
    if #k >= M.Soglia(Fgl[329]) then
      mill = {}
      M.Log(Fgl[1075], Fgl[1195] .. #k .. Fgl[902] .. floor(Now() - k[1]) .. "s")
      M.PartDone(Fgl[1627])
    elseif #k % 5 == 0 then Yellow(Fgl[2113] .. #k .. "/" .. M.Agave) end
  end
 end

local ciliegio
 local function InPlace() return M.InPlaceOf(M.Tasso) end
 function M.Tulipano2(why)
  local s, c = Cur()
  local p = s and Prog(c)
  if not (p and p.br) then return end
  p.br = nil
  Yellow(Fgl[662] .. why)
end
 function M.Noce2(p)
  if not InPlace() then return end
  if not Solo() then M.Tulipano2(Fgl[1427]) return end
  local guid = P(UnitGUID and UnitGUID("target"), "string")
  local copy = guid and guid:match(Fgl[41])
  if p.br and copy and p.br.copy and p.br.copy ~= copy then p.br = nil end
  p.br = p.br or { got = {} }
  p.br.copy = p.br.copy or copy
  p.br[Fgl[708]] = Now()
  ciliegio = ciliegio or P(GetMoney and GetMoney(), "number")
end
 function M.OnMoney()
  local m = P(GetMoney and GetMoney(), "number")
  if not m then return end
  local d = ciliegio and m - ciliegio or 0
  ciliegio = m
  local t, p = zenzero()
  if not (t and t.kind == Fgl[1702] and p.br) or d <= 0 or not (p.br.win or Now() - (p.br[Fgl[708]] or 0) <= M.Soglia(Fgl[1989])) then return end
  if MerchantFrame and MerchantFrame.IsShown and MerchantFrame:IsShown() then return end
  local got, sum = {}, d
  for _, x in ipairs(p.br.got) do if Now() - x[1] <= M.Lattuga2 then got[#got + 1] = x sum = sum + x[2] end end
  got[#got + 1] = { Now(), d }
  p.br.got = got
  if sum >= M.Soglia(Fgl[1515]) then p.br = nil M.PartDone(Fgl[1627]) return end
  local g = floor(sum / Fgl[1425])
  if g ~= (p.br.said or 0) then
    p.br.said = g
    if g > 0 then Yellow(Fgl[803] .. g .. "/" .. floor(M.Senape2 / Fgl[1425]) .. Fgl[2144]) end
  end
 end

local function SubZone(name)
  for _, f in ipairs({ Fgl[1246], Fgl[1595] }) do
    if _G[f] and P(_G[f](), "string") == name then return true end
  end
  return false
 end
 function M.Mora()
  if not SubZone(M.Mimosa2) then return SubZone(M.Iris2) and Fgl[1507] or Fgl[1061] end
  for i = 1, 19 do
    if GetInventoryItemID and P(GetInventoryItemID("player", i), "number") then return M.Say(Fgl[1112]) end
  end
  if M.Agave2() then return Fgl[1329] end
  if limone() then return M.Say(Fgl[1011]) end
 end
 function M.Lilla(p, why)
  if not p[Fgl[1919]] then return end
  M.Log(Fgl[1075], Fgl[391] .. why)
  p[Fgl[1919]] = nil
  Yellow(Fgl[1784] .. why)
end

function M.Lupino2(p)
  local bad = M.Mora()
  if bad then
    if SubZone(M.Mimosa2) or SubZone(M.Iris2) then Yellow(Fgl[633] .. bad) end
    return
  end
  p[Fgl[1919]] = { at = Now(), pos = { M.Pos() } }
  M.Log(Fgl[1075], Fgl[2178])
  Yellow(Fgl[11])
end
 function M.Quercia2(p)
  local d = p[Fgl[1919]]
  if not d then return end
  local x, y = M.Pos()
  if x and d.pos[1] and ((x - d.pos[1]) ^ 2 + (y - d.pos[2]) ^ 2) > 1 then M.Lilla(p, M.Say(Fgl[156])) return end
  local bad = not SubZone(M.Mimosa2) and M.Say(Fgl[1629]) or M.Mora()
  if bad then M.Lilla(p, bad) return end
  if Now() - d.at >= M.Lattuga then p[Fgl[1919]] = nil M.PartDone(Fgl[1814]) end
 end

M.Lilla2, M.Assenzio2, M.Issopo, M.Sambuco = Fgl[252], Fgl[1588], 764.583, Fgl[1527]
local function ToWorld(m, pos)
  if m == M.Mirto and pos then
    local a, b = pos.x, pos.y
    if pos.GetXY then a, b = pos:GetXY() end
    a, b = P(a, "number"), P(b, "number")
    if a and b then return M.Lilla2 - b * M.Issopo, M.Assenzio2 - a * M.Sambuco end
    return nil
  end
  if not (m and pos and C_Map.GetWorldPosFromMapPos) then return nil end
  local ok, _, w = pcall(C_Map.GetWorldPosFromMapPos, m, pos)
  if not (ok and w) then return nil end
  local x, y = w.x, w.y
  if w.GetXY then x, y = w:GetXY() end
  x, y = P(x, "number"), P(y, "number")
  if x and y then return x, y end
 end
 local function OnMap(m)
  if not (m and C_Map and C_Map.GetPlayerMapPosition) then return nil end
  local ok, pos = pcall(C_Map.GetPlayerMapPosition, m, "player")
  if ok and pos then return ToWorld(m, pos) end
 end
 function M.MapPos(ways)
  local best = C_Map and C_Map.GetBestMapForUnit and P(C_Map.GetBestMapForUnit("player"), "number")
  local x, y = OnMap(best)
  if ways then ways[#ways + 1] = Fgl[2324] .. tostring(best) .. " " .. (x and floor(x) .. "," .. floor(y) or Fgl[388]) end
  if x and not ways then return x, y, Fgl[399] end
  local x2, y2 = OnMap(M.Mirto)
  if ways then ways[#ways + 1] = "1460 " .. (x2 and floor(x2) .. "," .. floor(y2) or Fgl[388]) end
  if x2 and not ways then return x2, y2, Fgl[1336] end

  local x3, y3
  if C_PvP and C_PvP.GetBattlefieldFlagPosition and CreateVector2D then
    local num = GetNumBattlefieldFlagPositions and P(GetNumBattlefieldFlagPositions(), "number") or 2
    local pic = GetFileIDFromPath and P(GetFileIDFromPath(Fgl[1481]), "number")
    local sure = false
    for i = 1, max(num, ways and 2 or 0) do
      local ok, fx, fy, tex = pcall(C_PvP.GetBattlefieldFlagPosition, i, M.Mirto)
      fx, fy, tex = ok and P(fx, "number"), ok and P(fy, "number"), ok and P(tex, "number")
      if ways then ways[#ways + 1] = Fgl[1842] .. i .. "/" .. num .. " " .. (fx and fy and string.format(Fgl[843], fx, fy) or Fgl[388]) .. Fgl[1957] .. tostring(tex) .. (pic and pic == tex and Fgl[1173] or "") end
      if fx and fy and (fx ~= 0 or fy ~= 0) and not sure then
        local mine = pic ~= nil and pic == tex
        if mine or not x3 then x3, y3 = ToWorld(M.Mirto, CreateVector2D(fx, fy)) sure = mine end
      end
    end
  end
  if x3 and not ways then return x3, y3, Fgl[1842] end
  local x4, y4
  if UnitPosition then local ok, a, b = pcall(UnitPosition, "player") if ok then x4, y4 = P(a, "number"), P(b, "number") end end
  if ways then ways[#ways + 1] = Fgl[1901] .. (x4 and y4 and floor(x4) .. "," .. floor(y4) or Fgl[388]) end
  if x or x2 or x3 or (x4 and y4) then return x or x2 or x3 or x4, y or y2 or y3 or y4 end
 end
 local tulipano = false
 local function Yards2(x, y) return ((x - M.Canapa) ^ 2 + (y - M.Rovo) ^ 2) ^ 0.5 end

function M.Leccio2()
  if type(tulipano) ~= "table" then return nil end
  if tulipano.at then return Fgl[784], floor(Now() - tulipano.at) .. "/" .. M.Soglia(Fgl[2104]) end
  if tulipano.yd then return Fgl[599], Fgl[747] .. tulipano.yd .. Fgl[1987] end
  return Fgl[599], Fgl[1640] .. floor(Now() - (tulipano.from or Now())) .. "/" .. M.Soglia(Fgl[565])
end
 function M.Malva()
  if not tulipano then return end
  if type(tulipano) ~= "table" then tulipano = {} end
  local x, y = M.MapPos()
  tulipano.yd = x and floor(Yards2(x, y)) or nil
  tulipano.from = tulipano.from or Now()
  if x then tulipano.known = true end

  if Now() - (tulipano.logAt or -99) >= 10 then
    tulipano.logAt = Now()
    local w = {}
    pcall(M.MapPos, w)
    M.Log(Fgl[1842], (tulipano.yd and tulipano.yd .. Fgl[527] or "") .. table.concat(w, "; ") .. "; " .. tostring(P(GetSubZoneText and GetSubZoneText(), "string")))
  end
  if M.Testing() and M.TestDraw and Now() - (tulipano.drawn or 0) >= 1 then tulipano.drawn = Now() M.TestDraw() end
  if not tulipano.known and not limone() and Now() - tulipano.from >= M.Soglia(Fgl[565]) then
    M.Log(Fgl[1842], Fgl[642] .. floor(Now() - tulipano.from) .. "s")
    tulipano = false
    M.PartDone(Fgl[1627])
    return
  end

  local mins = not tulipano.known and floor((Now() - tulipano.from) / 60) or 0
  if mins > (tulipano.mins or 0) then tulipano.mins = mins Yellow(Fgl[568] .. mins .. (mins == 1 and Fgl[1983] or Fgl[1771])) end
  local near = tulipano.yd and tulipano.yd <= M.Ciliegio
  if not near or limone() then
    if tulipano.at then Yellow(Fgl[1865] .. (Fem() and "a" or "o") .. Fgl[1510]) end
    tulipano.at, tulipano.said = nil, nil
    return
  end
  if not tulipano.at then
    tulipano.at = Now()
    M.Log(Fgl[1842], Fgl[653] .. floor(x) .. "," .. floor(y))
    Yellow(Fgl[199] .. (M.Soglia(Fgl[2104]) >= 60 and floor(M.Soglia(Fgl[2104]) / 60) .. Fgl[1771] or M.Soglia(Fgl[2104]) .. Fgl[598]))
  end
  local left = M.Soglia(Fgl[2104]) - (Now() - tulipano.at)
  if left <= 0 then tulipano = false M.PartDone(Fgl[1627]) return end
  local k = math.ceil(left / Fgl[62])
  if tulipano.said and k ~= tulipano.said then Yellow(Fgl[796] .. k * Fgl[62] .. Fgl[598]) end
  tulipano.said = k
 end

M.Zinnia = Fgl[1159]
function M.Ruta2()
  if M[Fgl[739]] and Now() - M[Fgl[739]] < M.Zinnia then return true end
  local ask = (C_InstanceEncounter and C_InstanceEncounter.IsEncounterInProgress) or IsEncounterInProgress
  if ask then
    local ok, x = pcall(ask)
    if ok and B(x) then return true end
  end
  for k = 1, 5 do if UnitExists and B(UnitExists(Fgl[1964] .. k)) then return true end end
  return false
 end
 M.Verbena = { PRIEST = true, DRUID = true, SHAMAN = true, PALADIN = true }
local sentTo, sentAt, papavero = nil, nil, -99
 function M.OnSent(who, spellID)
  local t = zenzero()
  if not (t and t.kind == Fgl[1754]) then return end
  if not M.SpellIs(Fgl[1754], spellID) then return end
  sentTo, sentAt = P(who, "string"), Now()
  if M.Ruta2() then papavero = Now() end
 end

local riso = -10
 function M.Valeriana()
  sentAt = nil
  if Now() - riso < 5 then return end
  riso = Now()
  local why = M.Grano()
  M.Log(Fgl[1075], Fgl[334] .. (why or Fgl[1157]))
  if why then Yellow(Fgl[633] .. why) else M.PartDone(Fgl[1627]) end
 end
 function M.Grano()
  local ok, _, kind = pcall(GetInstanceInfo)
  kind = ok and P(kind, "string")
  if (kind ~= "party" and kind ~= "raid") or Solo() then return Fgl[763] end
  if Now() - papavero > 5 and not M.Ruta2() then return Fgl[2288] end
  local unit
  if sentTo then
    for i = 1, 44 do
      local who = i <= 4 and ("party" .. i) or ("raid" .. (i - 4))
      if UnitIs(who, sentTo) then unit = who break end
    end
  end
  unit = unit or "target"
  local role = UnitGroupRolesAssigned and P(UnitGroupRolesAssigned(unit), "string")
  if role == "HEALER" then return nil end
  if role == "TANK" or role == "DAMAGER" then return Fgl[1547] end
  local _, cls = UnitClass(unit)
  cls = P(cls, "string")

  if cls and not M.Verbena[cls] then return Fgl[1547] end
 end

function M.OnMySpell(spellID)
  local t, p = zenzero()
  if not t then return end
  local senape = M.Orzo() and M.SpellIs(Fgl[624], spellID)
  if t.kind == "mc" and senape then
    p[Fgl[542]] = nil
    M.Zinnia2(p, "target")
    local m = p[Fgl[542]]
    if not m then Yellow(Fgl[362]) return end
    C_Timer.After(20, function() if p[Fgl[542]] == m and not m[Fgl[2277]] then m[Fgl[2277]] = Now() M.Zafferano(p) end end)
  elseif t.kind == Fgl[1702] and (senape or M.SpellIs("pick", spellID)) then M.Noce2(p)
  elseif t.kind == Fgl[619] and (senape or M.SpellIs(Fgl[75], spellID)) then
    M.Log(Fgl[1075], Fgl[799] .. tostring(Zone()))
    if M.Elleboro[Zone() or ""] then M.PartDone(Fgl[1627]) else Yellow(Fgl[1914]) end
  elseif t.kind == Fgl[1754] and (senape or M.SpellIs(Fgl[1754], spellID)) then
    if senape then sentTo = nil end
    M.Valeriana()
  elseif t.kind == Fgl[450] and (senape or M.SpellIs(Fgl[450], spellID)) then M.Papavero(p, Fgl[899])

  elseif t.kind == Fgl[2104] and not tulipano and M.SpellIs(Fgl[2104], spellID) then M.Orchidea(Fgl[899]) end
 end

function M.Primula()
  local get = C_DeathRecap and C_DeathRecap.GetRecapEvents
  if not get then return nil end
  local ok, ev = pcall(get)
  local x = ok and type(ev) == "table" and ev[1]
  if type(x) ~= "table" then return nil end
  return P(x.sourceName, "string"), P(x.sourceGUID, "string"), P(x.event, "string"), x
 end

local segale = {}
local function finocchio(guid)
  local name
  if GetPlayerInfoByGUID then local ok, _, _, _, _, _, n = pcall(GetPlayerInfoByGUID, guid) name = ok and P(n, "string") or nil end
  segale[#segale + 1] = { guid = guid, name = name, at = Now() }
  while #segale > 20 do table.remove(segale, 1) end
 end

function M.Ginepro(p)
  local k = p[Fgl[1838]]
  if type(k) ~= "table" or not (k.guid or k.name) then return nil end
  local other = false
  for _, f in ipairs(segale) do
    if Now() - f.at <= 8 then
      if (k.guid and f.guid == k.guid) or (k.name and f.name and (f.name == k.name or k.name:find(f.name .. " ", 1, true) == 1)) then return true end
      other = true
    end
  end
  if other then return false end
  return nil
 end

function M.Papavero(p, how)
  if not (p[Fgl[591]] and Now() - p[Fgl[591]] < 600) or p[Fgl[450]] then return end

  if not M.Orzo() and type(p[Fgl[1838]]) == "table" and p[Fgl[1838]].no then
    p[Fgl[591]], p[Fgl[898]] = nil, nil
    Yellow(Fgl[1132])
    return
  end
  p[Fgl[450]], p[Fgl[898]] = Now(), nil
  M.Log(Fgl[1075], Fgl[456] .. how .. ")")
  Yellow(Fgl[1537] .. (type(p[Fgl[1838]]) == "table" and p[Fgl[1838]].name and not p[Fgl[1838]].no and " " .. p[Fgl[1838]].name or "lo") .. Fgl[2164])
end
 function M.OnAlive()
  local t, p = zenzero()
  if not (t and t.kind == Fgl[450] and p[Fgl[591]] and p[Fgl[898]]) or limone() then return end
  local function look() if p[Fgl[898]] and M.Count(M.Oleandro) < p[Fgl[898]] then M.Papavero(p, Fgl[1214]) end end
  look()
  for _, s in ipairs({ 0.5, 1.5, 3 }) do C_Timer.After(s, look) end
 end

M.HORDE = { Orc = true, [Fgl[1321]] = true, [Fgl[373]] = true, [Fgl[679]] = true }
function M.Zinnia2(p, u)
  if not (UnitIsPlayer and B(UnitIsPlayer(u))) then return end

  local _, race = nil, nil
  if UnitRace then _, race = UnitRace(u) end
  if M.HORDE[P(race, "string") or ""] then return end
  local lv = UnitLevel and P(UnitLevel(u), "number")
  if lv and lv > 0 and lv < 60 then Yellow(Fgl[1904]) return end
  p[Fgl[542]] = { guid = P(UnitGUID and UnitGUID(u), "string"), name = U.Short(U.FullName(u) or "?"), at = Now() }
  M.Log(Fgl[1075], Fgl[1164] .. u .. "): " .. p[Fgl[542]].name)
end
 function M.OnPet()
  local t, p = zenzero()
  if not (t and t.kind == "mc") then return end
  if UnitIsPlayer and B(UnitIsPlayer("pet")) then M.Zinnia2(p, "pet")
  elseif p[Fgl[542]] and not p[Fgl[542]][Fgl[2277]] then
    p[Fgl[542]][Fgl[2277]] = Now()
    M.Zafferano(p)
  end
 end
 function M.OnChannel(e, spellID)
  local t, p = zenzero()
  if not (t and t.kind == "mc" and M.SpellIs("mc", spellID)) then return end
  if e == "UNIT_SPELLCAST_CHANNEL_START" then

    C_Timer.After(0.3, function() if not (p[Fgl[542]] and not p[Fgl[542]][Fgl[2277]]) and zenzero() then M.Zinnia2(p, "target") end end)
  elseif p[Fgl[542]] and not p[Fgl[542]][Fgl[2277]] then p[Fgl[542]][Fgl[2277]] = Now() M.Zafferano(p) end
 end

function M.Trifoglio(guid)
  local t, p = zenzero()
  if not t or (t.kind ~= "mc" and t.kind ~= Fgl[450]) then return end
  guid = P(guid, "string")
  if not guid then return end
  if t.kind == Fgl[450] then if p[Fgl[450]] and guid:find(Fgl[325]) then finocchio(guid) end return end
  if p[Fgl[542]] and guid == p[Fgl[542]].guid then M.PartDone(Fgl[1627]) end
 end

function M.Zafferano(p)
  local m = p and p[Fgl[542]]
  if not m then return end
  local tg = P(UnitGUID and UnitGUID("target"), "string")
  if tg and m.guid and tg == m.guid and UnitIsDeadOrGhost and B(UnitIsDeadOrGhost("target")) then M.PartDone(Fgl[1627]) end
 end
 function M.Basilico2()
  local s, c = Cur()
  if not s then return end
  local p = Prog(c)
  if s.obj.kind == Fgl[1964] and (p[Fgl[1964]] or Zone() == Fgl[2266]) then p[Fgl[1628]] = true end
  if s.obj.kind == "parts" then
    p[Fgl[591]] = Now()
    p[Fgl[450]] = nil
    local t = zenzero()
    if t and t.kind == Fgl[450] then
      p[Fgl[898]] = M.Count(M.Oleandro)
      p[Fgl[1838]] = nil
      C_Timer.After(0.7, function()
        local name, guid, how = M.Primula()
        if not (name or guid or how) then return end
        local no = how == Fgl[157] or (guid ~= nil and guid:find(Fgl[623]) ~= nil)

        if guid and guid:find(Fgl[1002]) then name, guid = nil, nil end
        p[Fgl[1838]] = { name = name, guid = guid, no = no or nil }
        M.Log(Fgl[1075], Fgl[576] .. tostring(name) .. " (" .. tostring(guid) .. ", " .. tostring(how) .. ")")
      end)
    end
    if t and t.kind == Fgl[1754] and sentAt and Now() - sentAt <= 3 then M.Valeriana() end
    M.Lilla(p, M.Say(Fgl[1011]))
    M.Tulipano2(M.Say(Fgl[1011]))
    tulipano = false
  end
 end

function M.Verbena2(msg)
  msg = P(msg, "string")
  if not msg then return nil end
  local function Pat(fmt)
    local s = fmt:gsub("([%(%)%.%+%-%*%?%[%]%^%$])", "%%%1")
    s = s:gsub("%%s", "(.-)", 1):gsub("%%s", ".-"):gsub("%%d", "%%d+")
    return "^" .. s
  end
  for _, fmt in ipairs({ COMBATLOG_HONORGAIN or false, COMBATLOG_HONORGAIN_NO_RANK or false }) do
    if fmt then local n = msg:match(Pat(fmt)) if n then return U.Short(n) end end
  end
  local n = msg:match(Fgl[1593])
  return n and U.Short(n) or nil
 end

function M.Muschio(msg)
  local t = zenzero()
  if not t then return end
  local who = M.Verbena2(msg)
  if who then M[Fgl[1090]] = Now() M.Salvia(who) end
 end

function M.Salvia(who)
  local t, p = zenzero()
  if not t then return end
  if t.kind == Fgl[1780] or t.kind == "mc" or t.kind == Fgl[450] then M.Log(Fgl[1075], Fgl[52] .. (who or "?") .. ", " .. tostring(Zone())) end
  if t.kind == Fgl[1780] and M.Elleboro[Zone() or ""] then M.PartDone(Fgl[1627])
  elseif t.kind == "mc" and p[Fgl[542]] and (not who or p[Fgl[542]].name == who) and Now() - (p[Fgl[542]][Fgl[2277]] or Now()) <= 6 then M.PartDone(Fgl[1627])
  elseif t.kind == Fgl[450] and p[Fgl[450]] and Now() - p[Fgl[450]] <= M.Ortica then
    if not M.Orzo() and M.Ginepro(p) == false then Yellow(Fgl[833] .. (p[Fgl[1838]].name and Fgl[2102] .. p[Fgl[1838]].name or "") .. ".")
    else M.PartDone(Fgl[1627]) end
  end
 end

local hkWas
 local function girasole()
  local ok, n = pcall(GetPVPSessionStats or error)
  return ok and P(n, "number") or nil
 end
 function M.OnPvpKill()
  local n = girasole()
  local up = n and hkWas and n > hkWas
  hkWas = n or hkWas
  if not up or not zenzero() then return end
  C_Timer.After(1, function() if not M[Fgl[1090]] then M.Salvia(nil) end end)
end
 function M.Orchidea(how)
  tulipano = {}
  M.Log(Fgl[1075], Fgl[455] .. how .. ")")
  M.Malva()
end

function M.OnBattleLine(msg)
  local t = zenzero()
  msg = P(msg, "string")
  if not (t and t.kind == Fgl[2104] and msg) then return end
  local me, low = MyName(), msg:lower()
  if me ~= "" and low:find(Fgl[2104], 1, true) and msg:find(me, 1, true) then M.Log(Fgl[1842], Fgl[1290] .. msg) end
  if me == "" or not msg:find(me, 1, true) or not low:find(Fgl[2074], 1, true) then return end
  if low:find(Fgl[1877], 1, true) or low:find(Fgl[328], 1, true) or low:find(Fgl[347], 1, true) then tulipano = false
  elseif low:find(Fgl[2104], 1, true) then M.Orchidea(Fgl[1709]) end
 end

function M.OnZone()
  local s, c = Cur()
  if not s then return end
  local p = Prog(c)
  if s.obj.kind == Fgl[1964] and Zone() == Fgl[2266] then p[Fgl[1628]] = nil end
  if p.br and not InPlace() then M.Tulipano2(M.Say(Fgl[1629])) end
  if not InBG() then
    if tulipano then M.Log(Fgl[1842], Fgl[1565]) end
    tulipano = false
    p[Fgl[224]] = nil
  end
  if not M.InPlaceOf(M.Aloe) then p[Fgl[1114]], p.grp = nil, nil

  elseif type(p[Fgl[295]]) == "number" and U.Now() - p[Fgl[295]] > Fgl[872] then p[Fgl[295]] = nil end
 end

function M.OnEncounter(e, id, name, diff, size, won)
  local s, c = Cur()
  name = P(name, "string")
  M[Fgl[739]] = e == "ENCOUNTER_START" and Now() or nil

  local t, tp = zenzero()
  if t and t.kind == Fgl[1736] and e == "ENCOUNTER_END" and P(won, "number") == 1 then
    M.Log(Fgl[1075], Fgl[1013] .. tostring(name))
    if name == Fgl[1985] then tp.re = true end
    if M.Platano[name or ""] then tp[Fgl[295]] = U.Now() Yellow(Fgl[93]) end
    return
  end
  if not (s and s.obj.kind == Fgl[1964]) then return end
  if name ~= Fgl[2294] then return end
  local p = Prog(c)
  if e == "ENCOUNTER_START" then p[Fgl[1964]], p[Fgl[1628]] = true, nil
  elseif e == "ENCOUNTER_END" then
    if P(won, "number") == 1 and Solo() and not p[Fgl[1628]] then M.Ready() end
    p[Fgl[1964]] = nil
  end
 end

local carota = {}
function M.Fresia(name)
  if not (GetStatistic and GetStatisticsCategoryList and GetCategoryNumAchievements and GetAchievementInfo) then return nil end
  if carota[name] == nil then
    carota[name] = false
    pcall(function()
      for _, cat in ipairs(GetStatisticsCategoryList()) do
        for i = 1, P((GetCategoryNumAchievements(cat)), "number") or 0 do
          local id, n = GetAchievementInfo(cat, i)
          if P(n, "string") == name then carota[name] = P(id, "number") or false return end
        end
      end
    end)
  end
  if not carota[name] then return nil end
  local ok, v = pcall(GetStatistic, carota[name])
  v = ok and P(v, "string")
  return v and (tonumber((v:gsub(Fgl[1380], ""))) or 0) or nil
 end
 M.Carota = Fgl[2174]

function M.Ribes(p)
  if M.InPlaceOf(M.Mora2) then p[Fgl[224]] = nil return end
  local n = M.Fresia(M.Carota)
  if not n then return end
  if not p[Fgl[224]] or n < p[Fgl[224]] then p[Fgl[224]] = n return end
  M[Fgl[2204]] = max(M[Fgl[2204]] or 0, n - p[Fgl[224]])
  if n - p[Fgl[224]] >= M.Crescione2() then
    M.Log(Fgl[1075], Fgl[1104] .. (n - p[Fgl[224]]) .. Fgl[1239])
    p[Fgl[224]] = nil
    M.PartDone(Fgl[1363])
  end
 end

function M.Score()
  local s = Cur()
  if not (s and s.obj.kind == "parts") or M.InPlaceOf(M.Mora2) then return end
  local me = MyName()
  local n = GetNumBattlefieldScores and P(GetNumBattlefieldScores(), "number") or 0
  for i = 1, n do
    local name, susino
    if C_PvP and C_PvP.GetScoreInfo then
      local ok, info = pcall(C_PvP.GetScoreInfo, i)
      if ok and type(info) == "table" then name, susino = P(info.name, "string"), P(info[Fgl[1083]], "number") end
    end
    if not name and GetBattlefieldScore then
      local ok, nm, k = pcall(GetBattlefieldScore, i)
      if ok then name, susino = P(nm, "string"), P(k, "number") end
    end
    if name and U.Short(name) == me then
      if susino and InBG() then M[Fgl[2204]] = susino end
      if (susino or 0) >= M.Crescione2() then M.PartDone(Fgl[1363]) end
      if susino and susino ~= M[Fgl[846]] then M[Fgl[846]] = susino M.Log(Fgl[1075], Fgl[1104] .. susino .. Fgl[1826]) end
      return susino
    end
  end
 end

M.Segale2 = {
  WARRIOR = { { Fgl[501], Fgl[1811] }, { Fgl[2258], Fgl[887] } },
  PALADIN = { { Fgl[501], Fgl[1020] }, { Fgl[824], Fgl[2193] },
    { Fgl[899], Fgl[2299], Fgl[910] } },
  PRIEST = { { Fgl[899], Fgl[728], Fgl[1389] },
    { Fgl[458], Fgl[33], Fgl[1087] } },
  MAGE = { { Fgl[1292], Fgl[1896] }, { Fgl[1223], Fgl[2166], Fgl[1749] } },
  WARLOCK = { { Fgl[501], Fgl[1811] }, { Fgl[899], Fgl[2265], Fgl[1495] } },
  ROGUE = { { Fgl[501], Fgl[87] },
    { Fgl[899], Fgl[78], Fgl[411] },
    { Fgl[1515], Fgl[402], Fgl[1165] } },
  HUNTER = { { Fgl[501], Fgl[2224], Fgl[2267] },
    { "re", Fgl[502] }, { Fgl[2107], Fgl[677] }, { Fgl[16], Fgl[768] } },
  DRUID = { { Fgl[501], Fgl[1786] }, { Fgl[670], Fgl[341] }, { Fgl[599], Fgl[1760] },
    { Fgl[784], Fgl[946], Fgl[91] } },
  SHAMAN = { { Fgl[458], Fgl[1096], Fgl[787] },
    { Fgl[899], Fgl[759], Fgl[1739] }, { Fgl[2258], Fgl[1480] } },
}

function M.Bosso(cl, new)
  local d = DB()
  if not d then return {} end
  d[Fgl[2086]] = type(d[Fgl[2086]]) == "table" and d[Fgl[2086]] or {}
  if new or type(d[Fgl[2086]][cl]) ~= "table" then d[Fgl[2086]][cl] = {} end
  return d[Fgl[2086]][cl]
end

function M.Prugno(...)
  if M[Fgl[158]] or not M.Testing() then return end
  local cl, new = assenzio(), false
  local t = M.Bosso(cl)
  for _, k in ipairs({ ... }) do if not t[k] then t[k] = true new = true M.Log(Fgl[1075], cl .. Fgl[920] .. k) end end

  if t[Fgl[1643]] then for _, x in ipairs(M.Segale2[cl]) do t[x[1]] = true end end
  if new then
    if PlaySound then pcall(PlaySound, (SOUNDKIT and SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON) or 856) end
    if M.TestDraw then M.TestDraw() end
  end
 end
 function M.Basilico()
  local t, p = zenzero()
  if not t then return end
  local k, z = t.kind, Zone() or ""
  if (k == Fgl[1780] or k == Fgl[619]) and M.Elleboro[z] then M.Prugno(Fgl[501])
  elseif k == Fgl[1754] then
    local ok, _, kind = pcall(GetInstanceInfo or error)
    kind = ok and P(kind, "string")
    if (kind == "party" or kind == "raid") and not Solo() then
      M.Prugno(Fgl[501])
      if M.Ruta2() then M.Prugno(Fgl[824]) end
    end
  elseif k == Fgl[1702] then
    if InPlace() and Solo() then M.Prugno(Fgl[501]) end
    if p.br then M.Prugno(Fgl[899]) end
  elseif k == Fgl[1736] then
    if M.InPlaceOf(M.Aloe) then M.Prugno(Fgl[501]) end
    if p.re then M.Prugno("re") end
    if p[Fgl[1114]] then M.Prugno("re", Fgl[2107]) end
  elseif k == Fgl[2104] then
    if M.InPlaceOf(Fgl[1500]) then M.Prugno(Fgl[501]) end
    if tulipano then M.Prugno(Fgl[670]) end
    if type(tulipano) == "table" and tulipano.at then M.Prugno(Fgl[599]) end
  elseif k == Fgl[329] then if #mill > 0 then M.Prugno(Fgl[1292]) end
  elseif k == "mc" then if p[Fgl[542]] then M.Prugno(Fgl[899]) end
  elseif k == Fgl[450] then
    if p[Fgl[591]] then M.Prugno(Fgl[458]) end
    if p[Fgl[450]] then M.Prugno(Fgl[899]) end
  end
 end

function M.Pos()
  local y, x = nil, nil
  if UnitPosition then y, x = UnitPosition("player") end
  return P(x, "number"), P(y, "number")
end

local nocciolo = { at = -9 }

function M.LookLog()
  if not nocciolo.model then
    local ok, m = pcall(CreateFrame, "PlayerModel", nil, UIParent)
    if not ok or not m then return end
    m:SetSize(2, 2)
    m:SetPoint("BOTTOMLEFT")
    m:SetAlpha(0)
    nocciolo.model = m
  end
  local m = nocciolo.model
  m:Show()
  C_Timer.After(1, function()
    pcall(m.SetUnit, m, "player")
    C_Timer.After(2, function()
      local function Get(f) local ok, x = pcall(function() return m[f](m) end) return ok and tostring(P(x, "number")) or "-" end
      M.Log(Fgl[1075], Fgl[209] .. Get(Fgl[2125]) .. Fgl[1685] .. Get(Fgl[1095]))
      m:Hide()
    end)
  end)
end
 function M.Trifoglio2()
  if Now() - nocciolo.at < 1 then return end
  nocciolo.at = Now()
  local now = M.Zucca()
  for k, b in pairs(now) do
    if nocciolo.had and not nocciolo.had[k] then
      local ok, a = pcall(C_UnitAuras.GetPlayerAuraBySpellID, b.id)
      local pts = {}
      for _, x in ipairs(ok and type(a) == "table" and type(a.points) == "table" and a.points or {}) do pts[#pts + 1] = tostring(P(x, "number")) end
      M.Log(Fgl[1075], Fgl[808] .. b.name .. " (" .. tostring(b.id or "?") .. ") " .. table.concat(pts, ","))
      if b.id == M.Dalia.ids[1] then M.LookLog() end
    end
  end
  nocciolo.had = now
  if M.TestDraw then M.TestDraw() end
 end

local tick, lastScore = nil, 0

function M.Air()
  local a = M.air
  if B(IsFalling()) and not (IsMounted and B(IsMounted())) then
    if not a[Fgl[681]] then for _, b in pairs(M.Zucca()) do a[Fgl[681]] = a[Fgl[681]] or IsSlow(b.name, b.id) end end
    return
  end
  a.tk:Cancel()
  M.air = nil
  local secs = Now() - a.at
  if secs < M.Genziana - 0.5 then return end
  M.Log(Fgl[1075], Fgl[2123] .. R1(secs) .. Fgl[1092] .. (a[Fgl[681]] and "" or Fgl[2237]))
  if a[Fgl[681]] then C_Timer.After(1.5, function() if not limone() then M.PartDone(Fgl[1125]) end end) end
 end
 function M.Tick()
  local s, c = Cur()
  if not s then return end
  local p = Prog(c)
  local o = s.obj
  if M.Testing() and (o.kind == Fgl[26] or o.kind == Fgl[361]) then M.Trifoglio2() end
  if o.kind == Fgl[26] then

    if M.Aura(M.Camelia) and ((M[Fgl[733]] and Now() - M[Fgl[733]] < 120) or M.Around(M.WHO[Fgl[1324]])) then
      if not M.Agave2() then M.Ready()
      elseif Now() - (M.shiftSaid or -999) > 15 then M.shiftSaid = Now() Yellow(Fgl[1575]) end
    end
  elseif o.kind == Fgl[361] and p[Fgl[361]] then
    local x, y = M.Pos()
    local d = p[Fgl[361]]
    local moved = x and d.pos[1] and ((x - d.pos[1]) ^ 2 + (y - d.pos[2]) ^ 2) > 1
    if moved then
      p[Fgl[361]] = nil
      Yellow(Fgl[1282])
    elseif o[Fgl[1231]] and not M.Anice(M.Dalia) then
      p[Fgl[361]] = nil
      Yellow(Fgl[706])
    elseif Now() - d.at >= M.Rovere then
      p[Fgl[361]] = nil
      M.Ready()
    end
  elseif o.kind == "parts" then

    local parts = {}
    for _, k in ipairs(M.PARTS) do parts[k] = M.PartState(p, k) ~= "on" end
    if not parts[Fgl[1125]] and not M.air and IsFalling and B(IsFalling()) then
      M.air = { at = Now() }
      M.air.tk = C_Timer.NewTicker(0.05, function() pcall(M.Air) end)
    end
    if not parts[Fgl[1814]] then M.Quercia2(p) end
    local t = M.UnitInfo("target")
    local tr = not parts[Fgl[1627]] and zinnia() or nil
    if tr and M.Testing() then M.Basilico() end
    if not hkWas then hkWas = girasole() end

    if tr and tr.kind == "mc" and p[Fgl[542]] then
      if not p[Fgl[542]][Fgl[2277]] and UnitIsDeadOrGhost and B(UnitIsDeadOrGhost("pet")) then M.PartDone(Fgl[1627])
      elseif p[Fgl[542]][Fgl[2277]] then
        M.Zafferano(p)
        if Now() - p[Fgl[542]][Fgl[2277]] > 6 then p[Fgl[542]] = nil end
      end
    end
    if tr and tr.kind == Fgl[2104] then

      if not M[Fgl[2308]] then
        M[Fgl[2308]] = true
        if not tulipano and InBG() and type(p[Fgl[2104]]) == "number" and U.Now() - p[Fgl[2104]] < 90 then M.Orchidea(Fgl[45]) end
      end

      if not tulipano and InBG() and M.AuraNow(M.Mimosa) then M.Orchidea(Fgl[147]) end
      M.Malva()
      p[Fgl[2104]] = tulipano and U.Now() or nil
    end
    if tr and tr.kind == Fgl[1702] and p.br then M.OnMoney() end
    if tr and tr.kind == Fgl[1754] and M.Ruta2() then papavero = Now() end

    if tr and tr.kind == Fgl[1702] and p.br and t then
      if t[Fgl[591]] then if p.br.foe and p.br.foe == t.guid then M.Tulipano2(Fgl[1200]) end
      elseif t.kind ~= Fgl[1088] and t.aggro then p.br.foe = t.guid end
    end

    if tr and tr.kind == Fgl[1736] and not p[Fgl[1114]] and M.InPlaceOf(M.Aloe) then

      if not Solo() and not M.Orzo() then p.grp = true end
      if not p.grp and M.Aura(M.Quercia) then
        p[Fgl[1114]] = true
        M.Log(Fgl[1075], Fgl[1120])
        Yellow(Fgl[2067])
      end
    end

    local inBG = InBG()
    if not inBG then p[Fgl[224]], M[Fgl[2204]] = nil, nil end
    if not parts[Fgl[1363]] and inBG and Now() - lastScore > 10 then
      lastScore = Now()
      M.Ribes(p)
      if RequestBattlefieldScoreData then pcall(RequestBattlefieldScoreData) end
    end
  end
 end

local cev = CreateFrame("Frame")
M.cev = cev
 local CEV = { "CHAT_MSG_TEXT_EMOTE", "CHAT_MSG_SYSTEM", "GOSSIP_SHOW", "QUEST_GREETING", "TRAINER_SHOW", "MERCHANT_SHOW",
  "PLAYER_TARGET_CHANGED", "NAME_PLATE_UNIT_ADDED", "NAME_PLATE_UNIT_REMOVED", "UPDATE_MOUSEOVER_UNIT", "BAG_UPDATE_DELAYED",
  "MERCHANT_UPDATE",
  "UPDATE_BATTLEFIELD_SCORE", "PVP_MATCH_COMPLETE", "ENCOUNTER_START", "ENCOUNTER_END", "PLAYER_DEAD", "LOOT_OPENED",
  "UNIT_SPELLCAST_SUCCEEDED", "UNIT_SPELLCAST_SENT", "UNIT_PET", "ZONE_CHANGED_NEW_AREA", "CHAT_MSG_COMBAT_HONOR_GAIN",
  "CHAT_MSG_BG_SYSTEM_HORDE", "CHAT_MSG_BG_SYSTEM_ALLIANCE", "CHAT_MSG_BG_SYSTEM_NEUTRAL", "PLAYER_MONEY",
  "PARTY_KILL", "UNIT_DIED", "LOOT_CLOSED", "PLAYER_ALIVE", "PLAYER_UNGHOST", "PLAYER_PVP_KILLS_CHANGED",
  "UNIT_SPELLCAST_CHANNEL_START", "UNIT_SPELLCAST_CHANNEL_STOP" }
M.CEV = CEV
 local armed = false
 function M.Arm()
  local c = rosmarino()
  local want = c ~= nil and not c[Fgl[1396]]
  if want ~= armed then
    armed = want
    for _, e in ipairs(CEV) do
      if want then
        if (e:find(Fgl[1934]) or e == "UNIT_PET") and cev.RegisterUnitEvent then pcall(cev.RegisterUnitEvent, cev, e, "player")
        else pcall(cev.RegisterEvent, cev, e) end
      else
        pcall(cev.UnregisterEvent, cev, e)
      end
    end
  end
  local s = Cur()
  local kind = s and s.obj.kind
  local need = kind == Fgl[361] or kind == "parts" or kind == Fgl[26]
  if need and not tick and C_Timer and C_Timer.NewTicker then tick = C_Timer.NewTicker(0.5, function() pcall(M.Tick) end)
  elseif not need and tick then tick:Cancel() tick = nil end
 end
 cev:SetScript("OnEvent", function(_, e, a, b, c, d, f, ...)
  local ok, err = pcall(function(...)
    if e == "CHAT_MSG_TEXT_EMOTE" then

      local g = P((select(7, ...)), "string")
      if g and g:find(Fgl[325]) then
        if g == P(UnitGUID and UnitGUID("player"), "string") then M.Finocchio(a) end
      elseif UnitIs("player", P(b, "string")) then M.Finocchio(a) end
    elseif e == "CHAT_MSG_SYSTEM" then M.OnSystem(a)
    elseif e == "GOSSIP_SHOW" or e == "QUEST_GREETING" or e == "TRAINER_SHOW" or e == "MERCHANT_SHOW" then
      M.Talk("npc", e)
      if e == "MERCHANT_SHOW" then M.GlowHooks() pcall(M.Glow) end
    elseif e == "MERCHANT_UPDATE" then pcall(M.Glow)
    elseif e == "PLAYER_TARGET_CHANGED" then M.UnitInfo("target") M.Marks() M.Talk("target")
    elseif e == "UPDATE_MOUSEOVER_UNIT" then M.UnitInfo("mouseover")
    elseif e == "NAME_PLATE_UNIT_ADDED" then M.plateAt = Now() M.UnitInfo(a) M.Plate(a, true)
    elseif e == "NAME_PLATE_UNIT_REMOVED" then M.Plate(a, false)
    elseif e == "BAG_UPDATE_DELAYED" then M.Check() pcall(M.Glow)
    elseif e == "UPDATE_BATTLEFIELD_SCORE" then M.Score()
    elseif e == "PVP_MATCH_COMPLETE" then

      M.Score()
      for _, s in ipairs({ 1, 4 }) do C_Timer.After(s, function() if RequestBattlefieldScoreData then pcall(RequestBattlefieldScoreData) end pcall(M.Score) end) end
    elseif e == "PARTY_KILL" then M.OnKill(a, b)
    elseif e == "UNIT_DIED" then M.Trifoglio(a)
    elseif e == "LOOT_CLOSED" then M.LootClosed()
    elseif e == "PLAYER_ALIVE" or e == "PLAYER_UNGHOST" then M.OnAlive()
    elseif e == "PLAYER_PVP_KILLS_CHANGED" then M.OnPvpKill()
    elseif e == "UNIT_SPELLCAST_CHANNEL_START" or e == "UNIT_SPELLCAST_CHANNEL_STOP" then if a == "player" then M.OnChannel(e, c) end
    elseif e == "ENCOUNTER_START" or e == "ENCOUNTER_END" then M.OnEncounter(e, a, b, c, d, f)
    elseif e == "PLAYER_DEAD" then M.Basilico2()
    elseif e == "ZONE_CHANGED_NEW_AREA" then

      M[Fgl[739]] = nil
      M.OnZone()
    elseif e == "LOOT_OPENED" then M.Frassino2()
    elseif e == "UNIT_SPELLCAST_SUCCEEDED" then if a == "player" then M.OnMySpell(c) end
    elseif e == "UNIT_SPELLCAST_SENT" then if a == "player" then M.OnSent(b, d) end
    elseif e == "PLAYER_MONEY" then M.OnMoney()
    elseif e == "UNIT_PET" then M.OnPet()
    elseif e == "CHAT_MSG_COMBAT_HONOR_GAIN" then M.Muschio(a)
    elseif e == "CHAT_MSG_BG_SYSTEM_HORDE" or e == "CHAT_MSG_BG_SYSTEM_ALLIANCE" or e == "CHAT_MSG_BG_SYSTEM_NEUTRAL" then M.OnBattleLine(a)
    end
  end, ...)
  if not ok and U.Log then U.Log(Fgl[1552], Fgl[1776], e, err) end
 end)

M.WATCH = { "PARTY_KILL", "UNIT_DIED", "CHAT_MSG_COMBAT_HONOR_GAIN", "PLAYER_PVP_KILLS_CHANGED", "CHAT_MSG_BG_SYSTEM_HORDE",
  "CHAT_MSG_BG_SYSTEM_ALLIANCE", "CHAT_MSG_BG_SYSTEM_NEUTRAL", "UNIT_SPELLCAST_SUCCEEDED", "UNIT_SPELLCAST_SENT",
  "UNIT_SPELLCAST_CHANNEL_START", "LOOT_OPENED", "LOOT_CLOSED", "PLAYER_MONEY", "PLAYER_DEAD", "PLAYER_ALIVE", "ENCOUNTER_END", "UNIT_PET" }
local wit = CreateFrame("Frame")
M.wit = wit
 local function Where3()
  local ok, _, kind = pcall(GetInstanceInfo or error)
  kind = ok and P(kind, "string")
  return kind == "pvp" and "bg" or (kind == "party" or kind == "raid") and Fgl[358] or Fgl[1548]
end
 local function Shown(v)
  if v == nil then return "-" end
  if U.IsSecret and U.IsSecret(v) then return Fgl[2180] end
  return (tostring(v):gsub("|", "!"):sub(1, 90))
end
 function M.Witness(e, ...)
  local d = DB()
  if not d then return end
  d.visti = type(d.visti) == "table" and d.visti or {}
  local a, b, c, x = ...
  local key = e .. "/" .. Where3()

  if e:find(Fgl[2168]) then
    local m = P(a, "string")
    if m and m:lower():find(Fgl[2104], 1, true) then key = Fgl[2023] end
  end

  if e == "PLAYER_DEAD" and type(d[Fgl[867]]) ~= "string" and C_Timer then
    C_Timer.After(1, function()
      local name, _, _, x1 = M.Primula()
      if type(x1) ~= "table" then return end
      local w = {}
      for kk, vv in pairs(x1) do w[#w + 1] = tostring(kk) .. "=" .. Shown(vv):sub(1, 40) end
      table.sort(w)
      d[Fgl[867]] = table.concat(w, " "):sub(1, 700)
      M.Log(Fgl[17], Fgl[576] .. tostring(name))
    end)
  end
  if d.visti[key] then return end
  local t = { Shown(a), Shown(b), Shown(c), Shown(x) }
  if e == "LOOT_OPENED" then t = { Fgl[952] .. Shown(GetLootSourceInfo and (GetLootSourceInfo(1))) } end
  if key == Fgl[2023] then
    local w = {}
    local px, py = M.MapPos(w)
    t = { Shown(a), px and (Fgl[1296] .. floor(px) .. "," .. floor(py)) or Fgl[534], table.concat(w, "; ") }
    d.posBG = px ~= nil or nil
  end
  if e == "CHAT_MSG_COMBAT_HONOR_GAIN" then t = { Shown(a), Fgl[1860] .. tostring(M.Verbena2(a)) } end
  if e == "PLAYER_PVP_KILLS_CHANGED" then t = { Fgl[2135] .. tostring(girasole()) } end
  d.visti[key] = table.concat(t, " / ")
  M.Log(Fgl[17], key .. ": " .. d.visti[key])
end
 wit:SetScript("OnEvent", function(_, e, ...) pcall(M.Witness, e, ...) end)

M.NEEDS = {
  WARRIOR = { ev = { "CHAT_MSG_COMBAT_HONOR_GAIN" }, seen = { { Fgl[264], Fgl[1077] } } },
  PALADIN = { sp = { Fgl[1754] }, ev = { "UNIT_SPELLCAST_SUCCEEDED", "UNIT_SPELLCAST_SENT", "ENCOUNTER_START", "ENCOUNTER_END" }, seen = { { Fgl[1016] }, { Fgl[2008] }, { Fgl[1541] } } },
  PRIEST = { sp = { "mc" }, ev = { "UNIT_PET", "UNIT_DIED", "UNIT_SPELLCAST_CHANNEL_START" }, seen = { { Fgl[1909], Fgl[657], Fgl[264] } } },
  MAGE = { ev = { "PARTY_KILL" }, seen = { { Fgl[1673] } } },
  WARLOCK = { sp = { Fgl[75] }, ev = { "UNIT_SPELLCAST_SUCCEEDED" }, seen = { { Fgl[832] } } },
  ROGUE = { sp = { "pick" }, ev = { "UNIT_SPELLCAST_SUCCEEDED", "PLAYER_MONEY", "PARTY_KILL" }, seen = { { Fgl[1016] }, { Fgl[433] }, { Fgl[117] } } },
  HUNTER = { au = M.Quercia, ev = { "LOOT_OPENED", "ENCOUNTER_END" }, seen = { { Fgl[1831] }, { Fgl[1541] } } },
  DRUID = { map = true, ev = { "CHAT_MSG_BG_SYSTEM_HORDE" }, seen = { { Fgl[2023] } } },
  SHAMAN = { sp = { Fgl[450] }, ev = { "PLAYER_ALIVE", "CHAT_MSG_COMBAT_HONOR_GAIN" }, seen = { { Fgl[423], Fgl[1966] }, { Fgl[264], Fgl[718] } } },
}
M.CLASSES = { "WARRIOR", "PALADIN", "PRIEST", "MAGE", "WARLOCK", "ROGUE", "HUNTER", "DRUID", "SHAMAN" }
local function SpellName(id)
  local ok, n = pcall(function() return (C_Spell and C_Spell.GetSpellName and C_Spell.GetSpellName(id)) or (GetSpellInfo and GetSpellInfo(id)) end)
  return ok and P(n, "string") or nil
 end
 local function EventThere(e)
  if C_EventUtils and C_EventUtils.IsEventValid then
    local ok, r = pcall(C_EventUtils.IsEventValid, e)
    if ok then return r == true end
  end
  return true
 end

function M.Genziana2()
  if not (C_Map and C_Map.GetWorldPosFromMapPos and CreateVector2D) then return false end
  local function at(a, b)
    local ok, _, w = pcall(C_Map.GetWorldPosFromMapPos, Fgl[1576], CreateVector2D(a, b))
    if ok and w then return P(w.x, "number"), P(w.y, "number") end
  end
  local x1, y1 = at(0, 0)
  local x2, y2 = at(1, 1)
  if not (x1 and x2) then return false end
  return M.Canapa > math.min(x1, x2) and M.Canapa < max(x1, x2) and M.Rovo > math.min(y1, y2) and M.Rovo < max(y1, y2)
end

function M.Controllo()
  local d = DB() or {}
  local seenAt = type(d.visti) == "table" and d.visti or {}
  local out = {}
  for _, cl in ipairs(M.CLASSES) do
    local n, miss = M.NEEDS[cl], {}
    for _, k in ipairs(n.sp or {}) do
      local there = false
      for _, id in ipairs(M.SPELL[k].ids) do if SpellName(id) == M.SPELL[k].name then there = true end end
      if not there then miss[#miss + 1] = M.SPELL[k].name end
    end
    if n.au and SpellName(n.au.ids[1]) ~= next(n.au.names) then miss[#miss + 1] = next(n.au.names) end
    for _, e in ipairs(n.ev or {}) do if not EventThere(e) then miss[#miss + 1] = e end end
    if n.map and not M.Genziana2() then miss[#miss + 1] = Fgl[2315] end
    local live = true
    for _, group in ipairs(n.seen) do
      local one = false
      for _, k in ipairs(group) do if seenAt[k] then one = true end end
      if not one then live = false end
    end
    if n.map and not d.posBG then live = false end
    out[#out + 1] = { cl = cl, miss = #miss > 0 and table.concat(miss, ", ") or nil, live = live, tried = M.Bosso(cl)[Fgl[1643]] }
  end
  return out
 end
 function M.ControlloLog()
  for _, r in ipairs(M.Controllo()) do
    M.Log(Fgl[593], r.cl .. ": " .. (r.miss and (Fgl[903] .. r.miss) or Fgl[1839]) .. (r.live and Fgl[2322] or Fgl[1109]) .. (r.tried and Fgl[1767] or ""))
  end
 end

function M.WatchOn()
  local want = M.Testing()
  if want == (M.watching or false) then return end
  M.watching = want
  if not want then
    for _, e in ipairs(M.WATCH) do pcall(wit.UnregisterEvent, wit, e) end
    return
  end
  for _, e in ipairs(M.WATCH) do
    if (e:find(Fgl[1934]) or e == "UNIT_PET") and wit.RegisterUnitEvent then pcall(wit.RegisterUnitEvent, wit, e, "player")
    else pcall(wit.RegisterEvent, wit, e) end
  end
  local d = DB()
  local build = "2 " .. (GetBuildInfo and tostring(select(2, GetBuildInfo())) or "?")
  if d and d[Fgl[593]] ~= build then d[Fgl[593]] = build M.ControlloLog() end
 end

function M.MarkOf(name, id)
  local c = rosmarino()
  if not c or c[Fgl[1396]] or not name then return nil end
  local function Is(k) local w = M.WHO[k] return w and ((w.names and w.names[name]) or (w.ids and id and w.ids[id])) end
  if c[Fgl[364]] and not M.Waiting(c) then
    local s = M.BY[c[Fgl[364]]]
    if s and Is(s.who) then return "!" end
  end
  local s = M.BY[c.step]
  if s and not c[Fgl[364]] and c.state ~= "done" and s.turnin ~= Fgl[939] and Is(s.turnin) then

    if c.state == "active" and s.obj and s.obj.kind == "parts" then
      local has = {}
      for _, k in ipairs(M.PARTS) do has[M.PartState(c.prog, k)] = true end
      return has[Fgl[1396]] and "?" or has.new and "!" or Fgl[370]
    end
    return c.state == "ready" and "?" or Fgl[370]
  end
  return nil
 end
 local function Mark(parent, size)
  local f = CreateFrame("Frame", nil, parent)
  f:SetSize(size, size)
  f.tex = f:CreateTexture(nil, "OVERLAY")
  f.tex:SetAllPoints()
  f:Hide()
  return f
 end
 local function Paint(f, kind)
  f.tex:SetTexture(kind == "!" and M.Cappero or M.ASK)
  if kind == Fgl[370] then f.tex:SetVertexColor(0.55, 0.55, 0.55) else f.tex:SetVertexColor(1, 0.18, 0.12) end
 end
 local cplates = {}
function M.Plate(unit, added)
  if not added then
    if cplates[unit] then cplates[unit]:Hide() cplates[unit] = nil end
    return
  end
  local name = P(UnitName and UnitName(unit), "string")
  local id = M.NpcId(P(UnitGUID and UnitGUID(unit), "string"))
  if name and M.WHO[Fgl[196]].names[name] or (id and M.WHO[Fgl[196]].ids[id]) then M[Fgl[2273]] = Now() end
  if name == M.Corniolo then M[Fgl[733]] = Now() end
  local kind = M.MarkOf(name, id)
  if not (kind and C_NamePlate) then return end
  local plate = C_NamePlate.GetNamePlateForUnit(unit)
  if not plate then return end
  local b = plate.erPattoAsk or Mark(plate, 28)
  plate.erPattoAsk = b
  Paint(b, kind)
  b:ClearAllPoints()
  b:SetPoint("BOTTOM", plate, "TOP", 0, 2)
  b:Show()
  cplates[unit] = b
 end
 local onT
 function M.Marks()

  local name = P(UnitName and UnitName("target"), "string")
  local id = M.NpcId(P(UnitGUID and UnitGUID("target"), "string"))
  if name and (M.WHO[Fgl[196]].names[name] or (id and M.WHO[Fgl[196]].ids[id])) then M[Fgl[2273]] = Now() end
  if name == M.Corniolo then M[Fgl[733]] = Now() end
  local kind = M.MarkOf(name, id)
  if kind and not onT and TargetFrame then
    onT = Mark(TargetFrame, Fgl[62])
    onT:SetFrameLevel((TargetFrame:GetFrameLevel() or 1) + 11)
    local box = TargetFrame.TargetFrameContainer
    local face = _G.TargetFramePortrait or (type(box) == "table" and box.Portrait) or nil
    onT:SetPoint("BOTTOM", face or TargetFrame, "TOP", 0, -8)
  end
  if onT then
    if kind then Paint(onT, kind) end
    onT:SetShown(kind ~= nil)
  end

  if C_NamePlate and C_NamePlate.GetNamePlates then
    for u, b in pairs(cplates) do b:Hide() cplates[u] = nil end
    for _, plate in ipairs(C_NamePlate.GetNamePlates() or {}) do
      local u = plate.namePlateUnitToken or (plate.UnitFrame and plate.UnitFrame.unit)
      if u then pcall(M.Plate, u, true) end
    end
  end
 end
 function M.Glicine(tip)
  if not (tip and tip.GetUnit) then return end
  local _, unit = tip:GetUnit()
  if not unit then return end
  local guid = P(UnitGUID and UnitGUID(unit), "string")
  if M.Leccio(guid) then tip:AddLine(Fgl[620], 1, 0.82, 0) tip:Show() return end
  local kind = M.MarkOf(P(UnitName and UnitName(unit), "string"), M.NpcId(guid))
  if kind == "!" then tip:AddLine(Fgl[1791], 1, 0.18, 0.12) tip:Show()
  elseif kind == "?" then tip:AddLine(Fgl[2155], 1, 0.18, 0.12) tip:Show() end
 end
 do
  if GameTooltip then
    if TooltipDataProcessor and TooltipDataProcessor.AddTooltipPostCall and Enum and Enum.TooltipDataType then
      TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Unit, function(tip) if tip == GameTooltip then pcall(M.Glicine, tip) end end)
    elseif GameTooltip.HookScript then
      pcall(GameTooltip.HookScript, GameTooltip, "OnTooltipSetUnit", function(tip) pcall(M.Glicine, tip) end)
    end
  end
 end

local lastTalk = {}

function M.Giglio(s, c, unit)
  M.Check()
  if c.state == "ready" then M.OpenComplete(unit) return true end
  if M.Robinia() then M.NotYet(s, s.obj[Fgl[277]], s.obj[Fgl[452]]) return true end
  if M.Acero() then M.NotYet(s, s.obj.empty, s.obj.emptyVoice) return true end
  return false
 end

local function CloseTo(t)
  local near
  if t then near = t.near end
  if near then return true end
  if UnitIsInInteractRange then
    local ok, r = pcall(UnitIsInInteractRange, "target")
    if ok and B(r) then return true end
  end
  return near
 end

local waiting
 local function WaitNear(name, id)
  if waiting or not (C_Timer and C_Timer.NewTicker) then return end
  local n = 0
  waiting = C_Timer.NewTicker(0.5, function()
    n = n + 1
    local here = n <= 240 and P(UnitName and UnitName("target"), "string") == name and M.MarkOf(name, id) ~= nil
    local close = here and CloseTo(M.UnitInfo("target"))
    if here and not close then return end
    if waiting then waiting:Cancel() waiting = nil end
    if close and not (qw and qw:IsShown()) then M.Talk("target", nil, true) end
  end)
end
 function M.IsWho(name)
  for _, w in pairs(M.WHO) do if w.names and w.names[name] then return true end end
  return false
 end
 function M.Talk(unit, ev, click)
  local name = P(UnitName and UnitName(unit), "string")
  local id = M.NpcId(P(UnitGUID and UnitGUID(unit), "string"))
  if name == M.Corniolo then M[Fgl[733]] = Now() end
  local kind = M.MarkOf(name, id)
  local c = rosmarino()

  if c and c[Fgl[1075]] and unit == "target" and name and (kind or M.IsWho(name)) then
    M.Log(Fgl[279], UnitText(M.UnitInfo("target")) .. Fgl[2027] .. tostring(kind) .. Fgl[920] .. tostring(c.step) .. " " .. tostring(c.state) .. (click and Fgl[880] or ""))
  end
  if not kind then return end
  if unit == "target" then
    local close = CloseTo(M.UnitInfo("target"))

    if close == nil and click then close = true end
    if not close then
      WaitNear(name, id)
      if click then Yellow(Fgl[71]) end
      return
    end
    if not click and lastTalk[name] and Now() - lastTalk[name] < 20 then return end
  end

  local again = lastTalk[name] and Now() - lastTalk[name] < 1.5 and qw and qw:IsShown()
  lastTalk[name] = Now()
  local listed = (function() local s, c = Cur() return s and s.obj.kind == "parts" and M.WHO[Fgl[1278]].names[name] end)()
  if again and (unit == "target" or kind == Fgl[370]) then return end
  if kind == Fgl[370] and listed then
    if unit == "target" then M.OpenMenu(unit) end
    return
  end
  if kind == Fgl[370] then
    if unit == "target" then
      local c = rosmarino()
      local s = M.BY[c.step]

      if s.obj and s.obj.kind == Fgl[989] then
        if M.Giglio(s, c, unit) then return end
      end
      local q = M.Rosa(s, "progress")
      q.unit = unit
      q.body = M.Say(s[Fgl[1399]], s[Fgl[975]])
      M.Show(q)
    end
    return
  end

  if ev == "GOSSIP_SHOW" then
    if C_GossipInfo and C_GossipInfo.CloseGossip then pcall(C_GossipInfo.CloseGossip) elseif CloseGossip then pcall(CloseGossip) end
  elseif ev == "QUEST_GREETING" and _G.CloseQuest then pcall(_G.CloseQuest)
  elseif ev == "TRAINER_SHOW" and _G.CloseTrainer then pcall(_G.CloseTrainer)
  elseif ev == "MERCHANT_SHOW" and _G.CloseMerchant then pcall(_G.CloseMerchant)
  end
  if again then return end
  if listed then M.OpenMenu(unit) elseif kind == "!" then M.Rosmarino2(unit) else M.Check() M.OpenComplete(unit) end
 end

function M.Gave(name, id)
  local c = rosmarino()
  local s = c and not c[Fgl[1396]] and not c[Fgl[364]] and c.state ~= "done" and M.BY[c.step]
  local w = s and M.WHO[s.who]
  if w and name and ((w.names and w.names[name]) or (w.ids and id and w.ids[id])) then return s end
 end

local down
 function M.Click(button, up)
  if button ~= "RightButton" and button ~= "LeftButton" then return end
  if not up then
    down = rosmarino() and { at = Now(), name = P(UnitName and UnitName("mouseover"), "string"), id = M.NpcId(P(UnitGUID and UnitGUID("mouseover"), "string")) } or nil
    return
  end
  local d = down
  down = nil
  if not d or Now() - d.at > 0.4 or not rosmarino() then return end
  local name, id = d.name, d.id
  if not name then
    name = P(UnitName and UnitName("mouseover"), "string")
    id = M.NpcId(P(UnitGUID and UnitGUID("mouseover"), "string"))
  end
  if not M.MarkOf(name, id) and not M.Gave(name, id) then return end

  C_Timer.After(0.1, function()
    if P(UnitName and UnitName("target"), "string") ~= name then return end
    if M.MarkOf(name, id) then return M.Talk("target", nil, true) end

    if button ~= "RightButton" then return end
    local s = M.Gave(name, id)
    if not (s and s[Fgl[1399]]) or CloseTo(M.UnitInfo("target")) == false or (qw and qw:IsShown()) then return end
    local q = M.Rosa(s, "progress")
    q.unit, q.body = "target", M.Say(s[Fgl[1399]], s[Fgl[975]])
    M.Show(q)
  end)
end
 if WorldFrame and WorldFrame.HookScript then
  pcall(WorldFrame.HookScript, WorldFrame, "OnMouseDown", function(_, b) M.Click(b, false) if M.Farro then M.Farro() end end)
  pcall(WorldFrame.HookScript, WorldFrame, "OnMouseUp", function(_, b) M.Click(b, true) end)
end

M.Eucalipto2 = Fgl[1204]
M.Pesco, M.Senape = 20, 10

M.Issopo2 = 60
 local deb
 local lino, betulla, mimosa = nil, nil, 0

local notes = 0
 local function Note(t)
  local c = rosmarino()
  if c and c[Fgl[1075]] and notes < 8 then notes = notes + 1 M.Log(Fgl[1075], Fgl[1402] .. t) end
 end
 local function mandorlo()
  local send = (C_ChatInfo and C_ChatInfo.SendChatMessage) or SendChatMessage
  local perform = (C_ChatInfo and C_ChatInfo.PerformEmote) or DoEmote
  local no = ns.Sfide and ns.Sfide.Refused and ns.Sfide.Refused(Fgl[197])

  if perform and not no and pcall(perform, Fgl[1558], "none") then Note(Fgl[1503]) return end
  if send then Note(Fgl[1905] .. tostring((pcall(send, Fgl[39], "EMOTE")))) end
 end

function M.Farro()
  local text = lino
  if not text then return end
  lino = nil
  if betulla then pcall(betulla.EnableKeyboard, betulla, false) end
  local send = (C_ChatInfo and C_ChatInfo.SendChatMessage) or SendChatMessage
  if send then Note(Fgl[1935] .. tostring((pcall(send, text, "SAY")))) end
 end

local tamerice, bosso = -999, nil
 function M.Pioppo()
  local c = rosmarino()
  local s = c and c[Fgl[364]] and M.BY[c[Fgl[364]]]
  if not (s and s[Fgl[2148]]) then return end
  local first = M.Biancospino(c)
  if first then c[Fgl[2252]] = U.Now() Refresh() end
  local function Open() local w = _G[Fgl[380]] return w and w:IsShown() end
  if bosso then return end
  if not first then
    if Open() then tamerice = Now() end
    if Now() - tamerice < M.Issopo2 - 1 then return end
  end
  local function Try()
    bosso = nil
    local k = rosmarino()
    if not (k and k[Fgl[364]] == s.key) then return end
    if Open() then
      bosso = true
      C_Timer.After(1, Try)
      return
    end
    tamerice = Now()
    M.Rosmarino2()
  end
  if C_Timer and C_Timer.After then
    bosso = true
    C_Timer.After(0.5, Try)
  else Try() end
 end

local function origano()
  if betulla then return betulla end
  if not CreateFrame or (InCombatLockdown and InCombatLockdown()) then return nil end
  local f = CreateFrame("Frame", Fgl[762], UIParent)
  if not (f.SetPropagateKeyboardInput and pcall(f.SetPropagateKeyboardInput, f, true)) then return nil end
  if f.GetPropagateKeyboardInput and not f:GetPropagateKeyboardInput() then return nil end
  pcall(f.EnableKeyboard, f, false)
  f:SetScript("OnKeyDown", function() M.Farro() end)
  betulla = f
  return f
 end
 function M.Timo()
  local c = rosmarino()
  if not (c and c[Fgl[1300]] and not c[Fgl[1396]]) or ns.alt then return end
  if Now() - mimosa < M.Pesco then return end
  if (UnitAffectingCombat and B(UnitAffectingCombat("player"))) or limone() or (UnitIsAFK and B(UnitIsAFK("player"))) then return end
  mimosa = Now()
  mandorlo()
  M.Pioppo()
  lino = M.Eucalipto2
  local k = origano()
  if k then pcall(k.EnableKeyboard, k, true) end
 end
 function M.Ginestra(on)
  local c = rosmarino()
  if not c then return end
  c[Fgl[1300]] = on and U.Now() or nil
  if on then
    mimosa = Now() - M.Pesco + M.Senape
  else
    lino = nil
    if betulla then pcall(betulla.EnableKeyboard, betulla, false) end
  end
  M.Nespolo()
end
 local glicine
 if C_Timer and C_Timer.NewTicker then C_Timer.NewTicker(2, function()
  local ok, err = pcall(M.Timo)
  if not ok and err ~= glicine then glicine = err M.Log(Fgl[1075], Fgl[802] .. tostring(err)) end
 end) end
 function M.Nespolo()
  local c = rosmarino()
  local on = c and c[Fgl[1300]] and not c[Fgl[1396]] and not M.Biancospino(c)
  if not on then if deb then deb:Hide() end return end
  if not deb then
    deb = CreateFrame("Button", Fgl[859], UIParent)
    deb:SetSize(Fgl[62], Fgl[62])
    deb:SetFrameStrata("MEDIUM")
    deb.icon = deb:CreateTexture(nil, "ARTWORK")
    deb.icon:SetAllPoints()
    deb.icon:SetTexture(Fgl[2316])

    deb.border = deb:CreateTexture(nil, "OVERLAY")
    deb.border:SetTexture(Fgl[1263])
    deb.border:SetTexCoord(0.296875, 0.5703125, 0, 0.515625)
    deb.border:SetPoint("TOPLEFT", -1, 1)
    deb.border:SetPoint("BOTTOMRIGHT", 1, -1)
    deb.border:SetVertexColor(0.8, 0, 0)

    deb[Fgl[2087]] = deb:CreateTexture(nil, "OVERLAY", nil, 2)
    deb[Fgl[2087]]:SetTexture(rovo)
    deb[Fgl[2087]]:SetSize(18, 18)
    deb[Fgl[2087]]:SetPoint("BOTTOMRIGHT", deb, "TOPRIGHT", 6, -8)
    deb:SetScript("OnEnter", function(self)
      if not GameTooltip then return end
      GameTooltip:SetOwner(self, "ANCHOR_BOTTOMLEFT")
      GameTooltip:AddLine(Fgl[286], 1, 0.18, 0.12)
      local k = rosmarino()
      local step = k and (k[Fgl[364]] or k.step)
      local where = (step == Fgl[615] or step == Fgl[104]) and Fgl[596]
        or ((step == Fgl[955]) and Fgl[2000]
        or (step == Fgl[2070] and Fgl[1518]
        or Fgl[586]))
      GameTooltip:AddLine(Fgl[144], 1, 1, 1, true)
      GameTooltip:AddLine(where, 1, 0.82, 0, true)
      local o = k and k[Fgl[364]] and M.BY[k[Fgl[364]]]
      if o and o[Fgl[2148]] then GameTooltip:AddLine(Fgl[993] .. M.Title(o) .. ".", 0.2, 1, 0.2, true) end
      GameTooltip:Show()
    end)
    deb:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
    deb:SetScript("OnClick", function()
      local k = rosmarino()
      if k and k[Fgl[364]] and not M.Waiting(k) then M.Rosmarino2() else M.ReadAgain() end
    end)
  end
  local o = c[Fgl[364]] and M.BY[c[Fgl[364]]]
  deb[Fgl[2087]]:SetShown(o and o[Fgl[2148]] and true or false)
  deb:ClearAllPoints()
  local hud = _G.ErPattoHUD
  if hud and hud:IsShown() then deb:SetPoint("LEFT", hud, "RIGHT", Fgl[62], 0) else deb:SetPoint("TOP", UIParent, "TOP", 0, -60) end
  deb:Show()
end

local function Mend(c)
  if c and c.step and not M.BY[c.step] then c.step, c.state, c[Fgl[1396]] = Fgl[2057], "done", true end
  if c then c.title = nil end
  if c and c[Fgl[364]] and not M.BY[c[Fgl[364]]] then c[Fgl[364]], c[Fgl[306]] = nil, nil end
 end
 function M.Told(guid, at)
  local f = Fame()
  if f[guid] then return false end
  f[guid] = at or U.Now()
  return true
 end
 ns.On(Fgl[234], function()
  pcall(M.Apart)
  pcall(M.Again)
  Send(false)
  local c = rosmarino()
  if c then
    Mend(c)

    local p = type(c.prog) == "table" and c.prog
    if p then
      local function T(t, k) return type(t) == "table" and tonumber(t[k]) or 0 end
      if max(T(p, "dead"), T(p, Fgl[450]), T(p[Fgl[542]], "at"), T(p[Fgl[542]], Fgl[2277]), T(p.br, "pp"), T(p[Fgl[1919]], "at"), T(p[Fgl[361]], "at")) > Now() then
        for _, x in ipairs(M.CLASS_KEYS) do p[x] = nil end
        p[Fgl[1919]], p[Fgl[361]] = nil, nil
      end
    end

    if c.step and not c.state then c.state = M.BY[c.step] and M.BY[c.step].obj and "active" or "ready" end
    if c[Fgl[306]] and U.Now() >= c[Fgl[306]] then c[Fgl[306]] = nil end
    if c[Fgl[306]] and C_Timer and C_Timer.After then
      local wait = c[Fgl[306]] - U.Now()
      C_Timer.After(max(1, wait), function() local k = rosmarino() if k and k[Fgl[306]] then k[Fgl[306]] = nil M.Rosmarino2() Refresh() end end)
    end
    if (c[Fgl[1396]] or c[Fgl[1951]]) and ns.recordGuid and not c[Fgl[1075]] then M.Told(ns.recordGuid, c[Fgl[1951]] or c.doneAt) end
  end
  Refresh()
  M.Check()
end)
local asked = false
 ns.On(Fgl[2213], function(from, data)
  if type(data) ~= "table" or type(from) ~= "string" then return end
  if data.t == "ip" and data.g == from and from ~= ns.recordGuid then
    local s = tonumber(data.s)

    local st = ns.state
    if st and st.admins and st.admins[Fgl[1598]] == from then return end
    if s and s >= 1 and s <= 99 then
      Peers()[from] = { s = math.floor(s), d = data.d == true or nil, at = U.Now() }

      if data.d == true and M.Told(from) then
        pcall(M.Mango2)
        local st = ns.state
        local rec = st and st.members and st.members[from]
        local N = ns.News
        if rec and rec.name and N and N.Banner then
          pcall(N.Banner, U.Short(rec.name) .. Fgl[1344], Fgl[950], { 1, 0.82, 0 }, nil,
            { head = Fgl[1388], icon = M.Calla })
        end
      end
      if M.tab and M.tab:IsShown() then M.TabRefresh(M.tab) end
    end
  elseif data.t == "ipq" and from ~= ns.recordGuid then
    Send(false)
  end
 end)

M.Fico, M.Pino = Fgl[1742], Fgl[395]
local function HasAtlas(a)
  local ok, info = pcall(function() return C_Texture and C_Texture.GetAtlasInfo and C_Texture.GetAtlasInfo(a) end)
  return ok and info ~= nil and info ~= false
 end

function M.Leccio(guid)
  if type(guid) ~= "string" then return false end
  if guid == ns.recordGuid then
    local c = rosmarino()
    if c and c.step then return (c[Fgl[1396]] or c[Fgl[1951]]) and true or false end
  end
  return Fame()[guid] ~= nil
 end
 local small
 local function Tag()
  small = small or HasAtlas(M.Pino) or nil

  return small and Fgl[1744] .. M.Pino .. Fgl[1032] or Fgl[780]
end
 ns.NameTag = function(rec) return rec and M.Leccio(rec.guid) and Tag() or "" end

local function grano(box, mine)
  if not (box and box.CreateTexture and HasAtlas(M.Fico)) then return nil end
  local t = box:CreateTexture(nil, "ARTWORK", nil, 2)
  if mine then t:SetTexCoord(1, 0, 0, 1) end
  t:SetAtlas(M.Fico, true)
  if mine then t:SetPoint("TOPLEFT", box, "TOPLEFT", -1, 0) else t:SetPoint("TOPRIGHT", box, "TOPRIGHT", 0, 1) end
  t:Hide()
  return t
 end
 local nespolo, erica
 local function dalia()
  local g = P(UnitGUID and UnitGUID("target"), "string")
  local on = g ~= nil and M.Leccio(g)
  if on and not erica then erica = grano(TargetFrame and TargetFrame.TargetFrameContainer) end
  if erica then erica:SetShown(on) end
 end
 local ePlates = {}
local function leccio(unit, added)
  if ePlates[unit] then ePlates[unit]:Hide() ePlates[unit] = nil end
  if not (added and C_NamePlate and HasAtlas(M.Pino)) then return end
  if not M.Leccio(P(UnitGUID and UnitGUID(unit), "string")) then return end
  local plate = C_NamePlate.GetNamePlateForUnit(unit)
  if not plate then return end
  local b = plate[Fgl[2127]]
  if not b then
    b = Mark(plate, 24)
    b.tex:SetAtlas(M.Pino)
    b:SetPoint("BOTTOM", plate, "TOP", 0, 0)
    plate[Fgl[2127]] = b
  end
  b:Show()
  ePlates[unit] = b
 end
 local eev = CreateFrame("Frame")
M.eev = eev
 eev:SetScript("OnEvent", function(_, e, unit)
  if e == "PLAYER_TARGET_CHANGED" then pcall(dalia) else pcall(leccio, unit, e == "NAME_PLATE_UNIT_ADDED") end
 end)
local listening = false
 function M.Mango2()
  local me = M.Main() and M.Leccio(ns.recordGuid)
  if me and not nespolo then nespolo = grano(PlayerFrame and PlayerFrame.PlayerFrameContainer, true) end
  if nespolo then nespolo:SetShown(me) end
  local want = me or next(Fame()) ~= nil
  if want ~= listening then
    listening = want
    for _, x in ipairs({ "PLAYER_TARGET_CHANGED", "NAME_PLATE_UNIT_ADDED", "NAME_PLATE_UNIT_REMOVED" }) do
      if want then pcall(eev.RegisterEvent, eev, x) else pcall(eev.UnregisterEvent, eev, x) end
    end
  end
  if want or erica then pcall(dalia) end
 end
 ns.On(Fgl[234], function() pcall(M.Mango2) end)

ns.On(Fgl[907], function() pcall(function() Refresh() end) end)
ns.On(Fgl[234], function() if C_Timer and C_Timer.After then C_Timer.After(20, function() pcall(M.WatchOn) end) end end)

local function Reached()
  local c = rosmarino()
  if not c then return 0, 0 end
  if c[Fgl[1396]] then return #M.Felce, 0 end
  local s = M.BY[c.step]
  local i = s and s.i or 0
  local past = (c.state == "done") and i or (i - 1)
  return past, (c.state ~= "done") and i or 0
 end
 M.Reached = Reached
 function M.Bag(real)
  local c = rosmarino()
  local out, at = {}, {}
  if M.preview and not real then
    for _, k in ipairs(M.ORDER) do out[#out + 1] = { it = M.ITEM[k], n = 1 } end
    return out
  end
  if not c then return out end
  local past, on = Reached()
  local function Add(key, n)
    local it = M.ITEM[key]
    if not (it and n > 0) then return end
    if at[key] then out[at[key]].n = out[at[key]].n + n
    else out[#out + 1] = { it = it, n = n } at[key] = #out end
  end
  for i, s in ipairs(M.Felce) do
    if i == on then for _, r in ipairs(s.take or {}) do Add(r[1], r[2]) end end
    if i <= past then
      for _, r in ipairs(s.take or {}) do Add(r[1], r[2]) end
      for _, r in ipairs(s.give or {}) do Add(r[1], r[2]) end

      if past < M.BY[Fgl[2131]].i then for _, r in ipairs(s.keep or {}) do Add(r[1], r[2]) end end
    end

    if i == on and c.state == "ready" then for _, r in ipairs(s.found or {}) do Add(r[1], r[2]) end end
  end
  return out
 end
 local QUALITY = { [0] = { 0.62, 0.62, 0.62 }, [1] = { 1, 1, 1 }, [2] = { 0.12, 1, 0 }, [3] = { 0, 0.44, 0.87 },
  [4] = { 0.64, 0.21, 0.93 }, [5] = { 1, 0.5, 0 } }
local function QColor(q)
  local c = ITEM_QUALITY_COLORS and ITEM_QUALITY_COLORS[q]
  if c and c.r then return c.r, c.g, c.b end
  local d = QUALITY[q] or QUALITY[1]
  return d[1], d[2], d[3]
end
 M.QColor = QColor

function M.ItemLines(it)
  local lines = {}
  local r, g, b = QColor(it.q or 1)
  lines[#lines + 1] = { it.name, r, g, b }
  lines[#lines + 1] = { ITEM_BIND_QUEST or Fgl[1250], 1, 1, 1 }
  if it.unique then lines[#lines + 1] = { ITEM_UNIQUE or Fgl[1376], 1, 1, 1 } end
  if it[Fgl[1777]] then lines[#lines + 1] = { ITEM_READABLE or Fgl[1869], 0, 1, 0 } end
  if it[Fgl[336]] then
    lines[#lines + 1] = { (INVTYPE_CHEST or Fgl[614]) .. Fgl[1911], 1, 1, 1 }
    lines[#lines + 1] = { it[Fgl[336]] .. Fgl[19], 1, 1, 1 }
  end
  if it[Fgl[79]] then lines[#lines + 1] = { Fgl[579], 0, 1, 0 } end
  if it.flavor then lines[#lines + 1] = { "\"" .. M.Say(it.flavor) .. "\"", 1, 0.82, 0, true } end
  if it[Fgl[79]] and M.Viola() then lines[#lines + 1] = { M.Viola(), 0.6, 0.8, 1, true } end
  return lines
 end
 function M.ItemTip(owner, it)
  if not (GameTooltip and it) then return end
  GameTooltip:SetOwner(owner, "ANCHOR_RIGHT")
  for i, l in ipairs(M.ItemLines(it)) do
    if i == 1 then GameTooltip:SetText(l[1], l[2], l[3], l[4]) else GameTooltip:AddLine(l[1], l[2], l[3], l[4], l[5]) end
  end
  GameTooltip:Show()
end

M.ORD = { Fgl[435], Fgl[945], Fgl[2220], Fgl[414], Fgl[1712], Fgl[175], Fgl[1341], Fgl[570], "non", Fgl[417], Fgl[1750], Fgl[1163],
  Fgl[1817], Fgl[1310], Fgl[2279], Fgl[600], Fgl[67], Fgl[724], Fgl[392], Fgl[1722] }
M.Lino = { id = 68, tall = 0.7 }
M.Anice2 = 18
 local function Finished()
  local db = DB()
  if not db then return {} end
  db.finish = type(db.finish) == "table" and db.finish or {}
  return db.finish
 end
 M.Finished = Finished

local function TimeOK(t) return type(t) == "number" and t > Fgl[1126] and t < U.Now() + 600 end
 function M.FinishQuery() if ns.C and ns.C.Send and ns.state and not ns.alt then pcall(ns.C.Send, "X", { t = "ifq", g = ns.recordGuid }) end end

function M.Finishers(me)
  local st, out = ns.state, {}
  local f = Finished()
  for guid, rec in pairs(st and st.members or {}) do
    local mine = guid == ns.recordGuid
    local at = f[guid] or (me and mine and U.Now()) or nil
    if type(rec) == "table" and rec.name and at then out[#out + 1] = { name = U.Short(rec.name), at = at, me = mine } end
  end
  table.sort(out, function(a, b) if a.at ~= b.at then return a.at < b.at end return a.name < b.name end)
  local place
  for i, x in ipairs(out) do if x.me then place = i end end
  return out, place
 end
 local lupino = { Fgl[272], Fgl[2122], Fgl[1256], Fgl[490], Fgl[2146], Fgl[2060], Fgl[2133], Fgl[216], Fgl[904], Fgl[1590], Fgl[1273], Fgl[2066] }
local function When(t)
  local p = U.RomeParts(t)
  return (Fgl[305]):format(p.day, lupino[p.month] or "?", p.hour, p.min)
end
 local chap
 function M.Noce()
  if not chap then return end
  local list, place = M.Finishers(true)
  local ord = place and M.ORD[place]
  chap.place:SetText(ord and M.Say(Fgl[906] .. ord .. Fgl[2130]) or Fgl[1228] .. (Fem() and "a" or "o") .. Fgl[1693])

  local from = math.max(0, min((place or 1) + 3, #list) - M.Anice2)
  for i, r in ipairs(chap.rows) do
    local x = list[from + i]
    r.n:SetText(x and (from + i) .. "." or "")
    r.name:SetText(x and x.name or "")
    r.at:SetText(x and When(x.at) or "")
    for _, fs in ipairs({ r.n, r.name, r.at }) do
      if x and x.me then fs:SetTextColor(1, 0.82, 0) else fs:SetTextColor(1, 1, 1) end
    end
  end
 end
 local function alloro()
  local f = chap
  local sc = f and f[Fgl[2245]]
  if not (sc and f.at) then return end
  local now = GetTime()
  if not f[Fgl[1551]] then
    if sc.actor:IsLoaded() and V3().Frame(sc, M.Lino.tall) then
      pcall(sc.actor.SetYaw, sc.actor, -0.2)
      Anim(sc.actor, M.Lino.id, 1)
      f[Fgl[1551]] = now
      sc:SetAlpha(1)
    elseif now - f.at > 4 then
      f.at = nil
      f[Fgl[1035]]:SetScript("OnUpdate", nil)
    end
  elseif now - f[Fgl[1551]] >= f.stop then

    if not pcall(sc.SetPaused, sc, true, false) then Anim(sc.actor, M.Lino.id, 0, f.stop) end
    f.at = nil
    f[Fgl[1035]]:SetScript("OnUpdate", nil)
  end
 end
 M.Dalia2 = alloro
 local function arnica()
  local h = H()
  local f = CreateFrame("Frame", Fgl[2182], UIParent)
  f:Hide()
  f:SetSize(620, 500)
  f:SetPoint("CENTER", 0, 20)
  f:SetFrameStrata("FULLSCREEN")
  f:EnableMouse(true)
  h.Chrome(f)
  f.head = h.DialogHeader(f, Fgl[1388], 140)
  f.title = h.Text(f, "GameFontNormalLarge", Fgl[1280], 560, "CENTER")
  f.title:SetPoint("TOP", 0, -34)
  f.place = h.Text(f, "GameFontHighlight", "", 560, "CENTER")
  f.place:SetPoint("TOP", 0, -58)

  local box = h.Box(f, 216, 300)
  box:SetPoint("TOPLEFT", 24, -82)
  f[Fgl[1035]] = CreateFrame("Frame", nil, box)
  f[Fgl[1035]]:SetPoint("TOPLEFT", 6, -6)
  f[Fgl[1035]]:SetPoint("BOTTOMRIGHT", -6, 6)
  f[Fgl[1035]]:SetSize(204, 288)
  f[Fgl[2245]] = V3() and V3().Viola2(f[Fgl[1035]]) or nil

  local list = h.Box(f, 350, 300)
  list:SetPoint("TOPLEFT", 246, -82)
  list.title = h.Text(list, "GameFontNormal", Fgl[2049], 320)
  list.title:SetPoint("TOPLEFT", 12, -10)
  f.rows = {}
  for i = 1, M.Anice2 do
    local y = -Fgl[62] - (i - 1) * 14.5
    local n = h.Text(list, "GameFontHighlightSmall", "", 22, "RIGHT")
    n:SetPoint("TOPLEFT", 10, y)
    local name = h.Text(list, "GameFontHighlightSmall", "", 160)
    name:SetPoint("TOPLEFT", 38, y)
    if name.SetWordWrap then name:SetWordWrap(false) end
    local at = h.Text(list, "GameFontHighlightSmall", "", 130, "RIGHT")
    at:SetPoint("TOPRIGHT", -12, y)
    f.rows[i] = { n = n, name = name, at = at }
  end

  f.thanks = h.Text(f, "GameFontHighlight", M.Say(Fgl[337]), 560, "CENTER")
  f.thanks:SetPoint("TOP", 0, -394)
  f.sign = h.Text(f, "GameFontNormal", Fgl[2052], 200, "RIGHT")
  f.sign:SetPoint("TOPRIGHT", -44, -430)
  f.ok = h.Btn(f, Fgl[1303], 110, function() f:Hide() end)
  f.ok:SetPoint("BOTTOM", 0, 18)
  f.x = h.CloseX(f, function() f:Hide() end)
  f:SetScript("OnHide", function()
    f.at = nil
    f[Fgl[1035]]:SetScript("OnUpdate", nil)
    local got = f.got
    f.got = nil
    if got then M.ShowGain(got) end
  end)
  if UISpecialFrames then table.insert(UISpecialFrames, Fgl[2182]) end
  return f
 end
 function M.Pero2()
  if not H() then return end
  chap = chap or arnica()
  local f = chap

  if gain and gain:IsShown() then f.got = gain.items gain:Hide() end
  M.Noce()
  local sc = f[Fgl[2245]]
  f[Fgl[1551]], f.at, f.stop = nil, nil, M.BodyOf("player")[Fgl[1551]]
  if sc then
    pcall(sc.SetPaused, sc, false, false)
    sc:SetAlpha(0)
    local ok, done = pcall(sc.actor.SetModelByUnit, sc.actor, "player", true, true, false, true)
    if ok and done ~= false then
      f.at = GetTime()
      f[Fgl[1035]]:SetScript("OnUpdate", alloro)
    end
  end
  f:Show()
  if f.Raise then f:Raise() end
  if PlaySound then pcall(PlaySound, 888, "Master") end
 end
 ns.On(Fgl[2213], function(from, data)
  if type(data) ~= "table" or type(from) ~= "string" or from == ns.recordGuid then return end
  local f, st = Finished(), ns.state
  if data.t == "ip" and data.g == from then

    if TimeOK(data.f) and f[from] ~= data.f then f[from] = data.f M.Noce() end
  elseif data.t == "ifq" and data.g == from then
    if next(f) and C_Timer and C_Timer.After then
      C_Timer.After(0.5 + math.random() * 3, function()
        local who = ns.C and ns.C.RouteOf and ns.C.RouteOf(from)
        if who and ns.state then pcall(ns.C.SendTo, "X", { t = "if", g = ns.recordGuid, l = Finished() }, who, true) end
      end)
    end
  elseif data.t == "if" and data.g == from and type(data.l) == "table" then
    local new = false
    for guid, t in pairs(data.l) do
      if type(guid) == "string" and guid ~= ns.recordGuid and not f[guid] and TimeOK(t) and st and st.members and st.members[guid] then f[guid], new = t, true end
    end
    if new then M.Noce() end
  end
 end)

M.Cipresso = Fgl[2221]
M.Alloro = 300

function M.Links()
  local db = robinia() and DB()
  if not db then return nil end
  if type(ns[Fgl[978]]) == "table" then
    db[Fgl[1973]] = type(db[Fgl[1973]]) == "table" and db[Fgl[1973]] or {}
    for g, u in pairs(ns[Fgl[978]]) do if type(u) == "string" and u:match(M.Cipresso) then db[Fgl[1973]][g] = u end end
  end
  return type(db[Fgl[1973]]) == "table" and db[Fgl[1973]] or nil
 end
 ns.On(Fgl[234], function() pcall(M.Links) if DB() then DB().npc = nil end end)
function M.Viola()
  local c = rosmarino()
  if c and type(c[Fgl[79]]) == "string" then return c[Fgl[79]] end
  local l = ns.recordGuid and M.Links()
  return l and l[ns.recordGuid] or nil
 end
 local palma
 function M.Peonia()
  local c = rosmarino()
  local want = c and c[Fgl[1396]] and not M.Viola() and not ns.alt
  if want and not palma and C_Timer and C_Timer.NewTicker then palma = C_Timer.NewTicker(M.Alloro, function() pcall(M.Peonia) end)
  elseif not want and palma then palma:Cancel() palma = nil end
  if not want then return end
  local _, g = issopo()
  local who = g and ns.C and ns.C.IsOnline and ns.C.IsOnline(g) and ns.C.RouteOf and ns.C.RouteOf(g)
  if not who then return end
  Send(true)

  C_Timer.After(5, function() if ns.state and not M.Viola() then pcall(ns.C.SendTo, "X", { t = "rgq", g = ns.recordGuid }, who, true) end end)
end
 ns.On(Fgl[2213], function(from, data)
  if type(data) ~= "table" or type(from) ~= "string" or from == ns.recordGuid then return end
  if data.t == "rgq" and data.g == from then

    local l = M.Links()
    local link = l and l[from]
    local peer = Peers()[from]
    local who = link and peer and peer.d and ns.C.RouteOf and ns.C.RouteOf(from)
    if who then pcall(ns.C.SendTo, "X", { t = "rg", g = from, u = link }, who, true) end
  elseif data.t == "rg" and data.g == ns.recordGuid then
    local _, g = issopo()
    local c = rosmarino()
    if from == g and c and c[Fgl[1396]] and type(data.u) == "string" and #data.u < 200 and data.u:match(M.Cipresso) then
      c[Fgl[79]] = data.u
      M.Peonia()
      M.Betulla2()
    end
  end
 end)
ns.On(Fgl[234], function() if C_Timer and C_Timer.After then C_Timer.After(45, function() pcall(M.Peonia) end) end end)

local gd
 function M.Geranio(it)
  local link = M.Viola()
  local h = ns.UI and ns.UI.H
  if not h then return end
  if not link then Yellow(Fgl[1963] .. edera() .. Fgl[1535]) pcall(M.Peonia) return end
  if not gd then
    gd = CreateFrame("Frame", Fgl[1965], UIParent)
    M[Fgl[1411]] = gd
    gd:SetSize(500, 140)
    gd:SetPoint("CENTER", 0, 60)
    gd:SetFrameStrata("DIALOG")
    gd:SetToplevel(true)
    gd:EnableMouse(true)
    h.Chrome(gd)
    gd.title = h.DialogHeader(gd, "", 330)
    gd.hint = h.Text(gd, "GameFontNormal", "", 452, "CENTER")
    gd.hint:SetPoint("TOP", 0, -36)
    local e = CreateFrame("EditBox", nil, gd, "InputBoxTemplate")
    e:SetSize(440, 20)
    e:SetPoint("TOP", 2, -60)
    e:SetAutoFocus(false)
    e:SetFontObject("GameFontHighlightSmall")
    e:SetScript("OnEscapePressed", function() gd:Hide() end)
    e:SetScript("OnTextChanged", function(self, user) if user then self:SetText(gd.link or "") self:HighlightText() end end)
    e:SetScript("OnEditFocusGained", function(self) self:HighlightText() end)
    e:SetScript("OnKeyDown", function(_, key)
      if key == "C" and IsControlKeyDown and IsControlKeyDown() then
        gd.hint:SetText(Fgl[1534])
        gd.hint:SetTextColor(0.1, 1, 0.1)
        C_Timer.After(1.5, function() gd:Hide() end)
      end
    end)
    gd.edit = e
    gd.quit = h.Btn(gd, Fgl[1303], 110, function() gd:Hide() end, 22)
    gd.quit:SetPoint("BOTTOM", 0, 16)
    if UISpecialFrames then table.insert(UISpecialFrames, Fgl[1965]) end
  end
  gd.link = link
  gd.title:SetText(it.name)
  gd.hint:SetText(Fgl[2160])
  gd.hint:SetTextColor(1, 0.82, 0)
  gd.edit:SetText(link)
  gd:Show()
  gd.edit:SetFocus()
  gd.edit:HighlightText()
end

function M.ReadItem(it)
  if not it then return end
  if it[Fgl[79]] then M.Geranio(it) return end
  if not it[Fgl[1777]] then return end
  M.Show({ npc = it.name, icon = it.icon, title = it.name, body = M.Say(it[Fgl[1777]], it[Fgl[975]]), mode = Fgl[431], nomark = true })
end

local function Hs() return ns.UI and ns.UI.H end
 M.LOG_ROWS, M.ROW_H = 24, 16
 M.PEER_ROWS, M.PEER_H = 9, 14

M.COL = { header = { 0.7, 0.7, 0.7 }, [Fgl[800]] = { 1, 0.82, 0 }, idle = { 0.42, 0.42, 0.42 }, on = { 1, 1, 0 }, [Fgl[292]] = { 0.5, 0.5, 0.5 }, hidden = { 0.32, 0.32, 0.32 } }
M.closed = {}
local function LogRow(parent, i)
  local h = Hs()
  local b = CreateFrame("Button", nil, parent)
  b:SetSize(190, M.ROW_H)
  b:SetPoint("TOPLEFT", 8, -28 - (i - 1) * M.ROW_H)

  b.sel = b:CreateTexture(nil, "BACKGROUND")
  b.sel:SetAllPoints()
  if not HasArt(b.sel, Fgl[2165]) then b.sel:SetTexture(Fgl[1234]) end
  b.sel:SetBlendMode("ADD")
  b.sel:Hide()
  b:SetHighlightTexture(Fgl[439], "ADD")
  b.sign = b:CreateTexture(nil, "ARTWORK")
  b.sign:SetSize(14, 14)
  b.sign:SetPoint("LEFT", 2, 0)
  b.sign:SetTexture(Fgl[2035])

  b.fs = b:CreateFontString(nil, "OVERLAY", "GameFontNormal")
  b.fs:SetWidth(168)
  b.fs:SetJustifyH("LEFT")
  b.fs:SetPoint("LEFT", 20, 0)
  if b.fs.SetWordWrap then b.fs:SetWordWrap(false) end
  b:SetScript("OnClick", function(self)
    if self[Fgl[800]] then
      M.closed[self[Fgl[800]]] = not M.closed[self[Fgl[800]]]
      M.TabRefresh(M.tab)
      return
    end
    if not self.key then return end
    M[Fgl[1284]] = self.key
    if PlaySound then pcall(PlaySound, (SOUNDKIT and SOUNDKIT.IG_QUEST_LOG_OPEN) or 844) end
    M.TabRefresh(M.tab)
  end)
  return b
 end
 local function Slot(parent, i)
  local b = CreateFrame("Button", nil, parent)
  b:SetSize(37, 37)
  local col, row = (i - 1) % 4, floor((i - 1) / 4)
  b:SetPoint("TOPLEFT", 13 + col * 42, -Fgl[62] - row * 42)
  b.bg = b:CreateTexture(nil, "BACKGROUND")
  b.bg:SetAllPoints()
  b.bg:SetTexture(Fgl[617])
  b.icon = b:CreateTexture(nil, "BORDER")
  b.icon:SetAllPoints()
  b.icon:Hide()

  b:SetNormalTexture(Fgl[1540])
  local nt = b.GetNormalTexture and b:GetNormalTexture()
  if nt then nt:SetSize(64, 64) nt:ClearAllPoints() nt:SetPoint("CENTER", 0, -1) end
  b:SetPushedTexture(Fgl[83])
  b:SetHighlightTexture(Fgl[1037], "ADD")
  b.count = b:CreateFontString(nil, "OVERLAY", _G.NumberFontNormal and "NumberFontNormal" or "GameFontHighlight")
  b.count:SetPoint("BOTTOMRIGHT", -5, 2)
  b.count:SetJustifyH("RIGHT")
  if b.RegisterForClicks then b:RegisterForClicks("LeftButtonUp", "RightButtonUp") end
  b:SetScript("OnEnter", function(self) if self.it then M.ItemTip(self, self.it) end end)
  b:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
  b:SetScript("OnClick", function(self) if self.it then M.ReadItem(self.it) end end)
  return b
 end
 function M.TabBuild()
  local h = Hs()
  local v = h.NewView(Fgl[1776])
  M.tab = v
  v.secret = h.Text(v, "GameFontHighlightSmall", "", 720, "CENTER")
  v.secret:SetPoint("TOP", 0, -2)

  local L = h.Box(v, 206, 420)
  L:SetPoint("TOPLEFT", 0, -22)
  L.title = h.Text(L, "GameFontNormal", Fgl[1213], 182)
  L.title:SetPoint("TOPLEFT", 10, -8)

  L.track = CreateFrame("CheckButton", nil, L, "UICheckButtonTemplate")
  L.track:SetSize(22, 22)
  L.track:SetPoint("TOPLEFT", 98, -4)
  L.track.label = h.Text(L, "GameFontHighlightSmall", Fgl[831])
  L.track.label:SetPoint("LEFT", L.track, "RIGHT", 0, 1)
  L.track:SetScript("OnClick", function(self)
    ns.db.opts[Fgl[1776]] = self:GetChecked() and true or false

    if ns.db.ui then ns.db.ui[Fgl[1776]] = nil end
    M.TrackDraw()
  end)
  L.track:SetScript("OnEnter", function(self) h.Tip(self, { Fgl[531], Fgl[2009] }) end)
  L.track:SetScript("OnLeave", h.HideTip)
  L.rows = {}
  for i = 1, M.LOG_ROWS do L.rows[i] = LogRow(L, i) end
  L.none = h.Text(L, "GameFontDisableSmall", Fgl[2285], 190, "CENTER")
  L.none:SetPoint("CENTER", 0, 0)
  v.log = L

  local Q = CreateFrame("Frame", nil, v)
  Q:SetSize(337, 420)
  Q:SetPoint("TOPLEFT", 209, -22)
  local art = CreateFrame("Frame", nil, Q)
  Q.art = art
  art:SetSize(1, 1)
  local P = M.Limone
  local top, bottom, lid = 72, 437, 5

  art:SetPoint("TOPLEFT", -12, top - lid)
  local k = 420 - lid - (bottom - top)
  Q.k = k
  Q[Fgl[631]], Q.frame = {}, {}
  local function Lay(to, list) for _, t in ipairs(list) do to[#to + 1] = t end end
  Lay(Q.frame, ArtRows(art, 12, 349, 431, 431 + lid, top - lid, true))

  local half = k / 2
  for _, c in ipairs({ { 12, P[3], P[4] - 17 }, { P[3], 349, P[4] - 27 } }) do
    Lay(Q.frame, ArtRows(art, c[1], c[2], top, c[3], top, false))
    Lay(Q.frame, ArtRows(art, c[1], c[2], c[3] - half, c[3], c[3], true))
    Lay(Q.frame, ArtRows(art, c[1], c[2], c[3] - half, bottom, c[3] + half, false))
  end
  local cut = P[4] - 17
  Lay(Q[Fgl[631]], M.Mandorlo(art, P[2], cut, P[2], false))
  Lay(Q[Fgl[631]], M.Mandorlo(art, cut - half, cut, cut, true))
  Lay(Q[Fgl[631]], M.Mandorlo(art, cut - half, P[4], cut + half, false))
  Q.rail = M.BarRail(art, M.BAR.x0, M.BAR.x1, M.BAR.y0 + k, 0)
  local S = M.Tamerice
  Q[Fgl[1731]] = art:CreateTexture(nil, "BACKGROUND", nil, 2)
  if HasArt(Q[Fgl[1731]], S.file) then
    Q[Fgl[1731]]:SetTexCoord(S.tc[1], S.tc[2], S.tc[3], S.tc[4])
    Q[Fgl[1731]]:SetSize(S.w, S.h)
    Q[Fgl[1731]]:SetPoint("CENTER", art, "TOPLEFT", S.x, -S.y)
    if Q[Fgl[1731]].SetDesaturated then Q[Fgl[1731]]:SetDesaturated(true) end
    Q[Fgl[1731]]:SetVertexColor(S.color[1], S.color[2], S.color[3])
    Q[Fgl[1731]]:SetAlpha(S.alpha)
  else
    Q[Fgl[1731]]:Hide()
  end
  local sc = CreateFrame("ScrollFrame", Fgl[2238], Q, "UIPanelScrollFrameTemplate")
  if h.VanillaScroll then h.VanillaScroll(sc) end

  sc:SetPoint("TOPLEFT", art, "TOPLEFT", 20, -76)
  sc:SetSize(300, 334 + k)
  local c = CreateFrame("Frame", nil, sc)
  c:SetSize(300, 10)
  sc:SetScrollChild(c)
  Q.scroll, Q.child = sc, c
  local function F(name, fallback) return _G[name] and name or fallback end
  local ink, pen = F(Fgl[1482], "GameFontNormal"), F("QuestFont", "GameFontHighlight")
  Q.title = c:CreateFontString(nil, "OVERLAY", ink)
  Q.title:SetPoint("TOPLEFT", 4, -6)
  Q.title:SetWidth(288)
  Q.title:SetJustifyH("LEFT")
  Q.goal = c:CreateFontString(nil, "OVERLAY", pen)
  Q.goal:SetPoint("TOPLEFT", Q.title, "BOTTOMLEFT", 0, -8)
  Q.goal:SetWidth(288)
  Q.goal:SetJustifyH("LEFT")
  Q.descHead = c:CreateFontString(nil, "OVERLAY", ink)
  Q.descHead:SetPoint("TOPLEFT", Q.goal, "BOTTOMLEFT", 0, -14)
  Q.descHead:SetWidth(288)
  Q.descHead:SetJustifyH("LEFT")
  Q.descHead:SetText(Fgl[1648])
  Q.body = c:CreateFontString(nil, "OVERLAY", pen)
  Q.body:SetPoint("TOPLEFT", Q.descHead, "BOTTOMLEFT", 0, -6)
  Q.body:SetWidth(288)
  Q.body:SetJustifyH("LEFT")
  Q.rewHead = c:CreateFontString(nil, "OVERLAY", ink)
  Q.rewHead:SetPoint("TOPLEFT", Q.body, "BOTTOMLEFT", 0, -14)
  Q.rewHead:SetWidth(288)
  Q.rewHead:SetJustifyH("LEFT")
  Q.rew = c:CreateFontString(nil, "OVERLAY", pen)
  Q.rew:SetPoint("TOPLEFT", Q.rewHead, "BOTTOMLEFT", 0, -6)
  Q.rew:SetWidth(288)
  Q.rew:SetJustifyH("LEFT")
  Q[Fgl[1777]] = h.Btn(Q, Fgl[2326], M.SLOTS.decline[3], function() M.TabRead() end, M.SLOTS.h)

  Q[Fgl[1777]]:SetPoint("TOPLEFT", art, "TOPLEFT", 248, -(M.SLOTS.top + k))

  Q[Fgl[1777]]:SetFrameLevel(art:GetFrameLevel() + 3)
  v.quest = Q

  local Bg = h.Box(v, 190, 243)
  Bg:SetPoint("TOPLEFT", 550, -22)
  Bg.title = h.Text(Bg, "GameFontNormal", Fgl[1621], 170)
  Bg.title:SetPoint("TOPLEFT", 10, -8)
  Bg.slots = {}
  for i = 1, M.SLOTS_N do Bg.slots[i] = Slot(Bg, i) end
  v.bag = Bg

  local p = h.Box(v, 190, 171)
  p:SetPoint("TOPLEFT", 550, -271)
  p.title = h.Text(p, "GameFontNormal", Fgl[1969], 170)
  p.title:SetPoint("TOPLEFT", 10, -8)
  p.rows = {}
  for i = 1, M.PEER_ROWS do
    local y = -Fgl[62] - (i - 1) * M.PEER_H
    local n = h.Text(p, "GameFontHighlightSmall", "", 104)
    n:SetPoint("TOPLEFT", 12, y)
    if n.SetWordWrap then n:SetWordWrap(false) end
    local s = h.Text(p, "GameFontHighlightSmall", "", 70, "RIGHT")
    s:SetPoint("TOPRIGHT", -12, y)
    p.rows[i] = { n = n, s = s }
  end
  p.more = CreateFrame("Frame", nil, p)
  p.more:SetSize(166, M.PEER_H)
  p.more:SetPoint("TOPLEFT", 12, -Fgl[62] - (M.PEER_ROWS - 1) * M.PEER_H)
  p.more:EnableMouse(true)
  p.more:SetScript("OnEnter", function(self)
    if not (GameTooltip and self.rest) then return end
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    GameTooltip:SetText(Fgl[1969], 1, 0.82, 0)
    for _, x in ipairs(self.rest) do GameTooltip:AddDoubleLine(x[1], x[2], 1, 1, 1, 1, 1, 1) end
    GameTooltip:Show()
  end)
  p.more:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
  p.more:Hide()
  v.peers = p

  v[Fgl[1075]] = h.Btn(p, Fgl[1339], 64, function() M.Prova() end, 20)
  v[Fgl[1075]]:SetPoint("TOPRIGHT", -8, -5)
end

function M.LogLines(all)
  local c = rosmarino()
  local out = {}
  if not c then return out end
  local past, on = Reached()
  local salvia = c[Fgl[364]] and not M.Waiting(c) and M.BY[c[Fgl[364]]]
  local last = (on > 0 and on) or (salvia and salvia.i) or past
  local cur = c[Fgl[1396]] and 0 or ((M.Felce[last] or M.Felce[1])[Fgl[800]])
  local whole = all or not M.closed.cap
  out[1] = { header = M.Vite, [Fgl[800]] = "cap", top = true, lit = true, open = whole }
  if not whole then return out end
  for a, name in ipairs(M.Girasole2) do
    local open = all or not M.closed[a]
    out[#out + 1] = { header = name, [Fgl[800]] = a, lit = c[Fgl[1396]] or a == cur, open = open }
    if open then
      local more = false
      for i, s in ipairs(M.Felce) do
        if s[Fgl[800]] == a then
          if i <= last then
            local st = i <= past and "past" or (salvia and salvia.i == i and "offer") or (c.state == "ready" and "ready") or "on"
            out[#out + 1] = { s = s, st = st, [Fgl[800]] = a, id = s.key }

            if s.obj and s.obj.kind == "parts" and (st == "on" or st == "ready") then
              for _, k in ipairs(M.PARTS) do
                local ps = M.PartState(c.prog, k)
                if ps ~= "new" then
                  out[#out + 1] = { s = s, part = k, id = s.key .. ":" .. k, [Fgl[800]] = a, st = ps == "given" and "past" or ps == "done" and "ready" or "on" }
                end
              end
            end
          else
            more = true
          end
        end
      end
      if more and not c[Fgl[1396]] then out[#out + 1] = { hidden = true, [Fgl[800]] = a } end
    end
  end
  return out
 end

function M.Shown()
  local lines = M.LogLines(true)
  local pick, cur
  for _, l in ipairs(lines) do
    if l.s then
      if l.id == M[Fgl[1284]] then pick = l end
      if l.st ~= "past" and not l.part then cur = l end
    end
  end
  if not pick then M[Fgl[1284]] = nil end
  return pick or cur or (function() for i = #lines, 1, -1 do if lines[i].s then return lines[i] end end end)(), M.LogLines()
end
 function M.LastWord()
  local q = M.Rosa(M.Felce[#M.Felce], "complete")
  q.mode, q.goal = "read", nil
  M.Show(q)
end

function M.TabRead()
  local l = M.Shown()
  if not (l and l.s) then return end
  local c = rosmarino()
  if l.part then
    local q = M.Melo2(l.part, "read")
    M.Show(q)
    return
  end
  if l.st == "offer" then M.Rosmarino2() return end
  if l.st == "ready" and l.s.turnin == Fgl[939] then M.OpenComplete() return end

  if c and c[Fgl[1396]] and l.s.final then M.LastWord() return end
  local q = M.Rosa(l.s, l.st == "past" and "past" or "read")
  q.mode = "read"
  M.Show(q)
end
 function M.ReadAgain()
  local c = rosmarino()
  if c and c[Fgl[1396]] then M.LastWord() return end
  if c and c[Fgl[364]] and not M.Waiting(c) then M.Rosmarino2() return end
  if c and c.state == "ready" and M.BY[c.step] and M.BY[c.step].turnin == Fgl[939] then M.OpenComplete() return end
  local s = c and M.BY[c.step]
  if s then local q = M.Rosa(s, "read") q.mode = "read" M.Show(q) end
 end
 function M.TabRefresh(v)
  v = v or M.tab
  if not v then return end
  v.secret:SetText(Fgl[1670])
  if v[Fgl[1075]] then v[Fgl[1075]]:SetShown(M.Testing()) end
  v.log.track:SetChecked(not (ns.db and ns.db.opts[Fgl[1776]] == false))
  local h = Hs()
  local shown, lines = M.Shown()

  local L = v.log
  L.none:SetShown(#lines == 0)
  for i, row in ipairs(L.rows) do
    local l = lines[i]
    row.key, row[Fgl[800]] = nil, nil
    row.sel:Hide()
    if not l then
      row:Hide()
    else
      row:Show()
      local col
      if l.header then
        row[Fgl[800]] = l[Fgl[800]]
        row.sign:SetTexture(l.open and Fgl[2035] or Fgl[313])
        row.sign:SetDesaturated(not l.lit)
        row.sign:Show()
        local x = l.top and 2 or 12
        row.sign:ClearAllPoints() row.sign:SetPoint("LEFT", x, 0)
        row.fs:ClearAllPoints() row.fs:SetPoint("LEFT", x + 18, 0)
        row.fs:SetWidth(170 - x)
        row.fs:SetText(l.header)
        col = l.lit and M.COL[Fgl[800]] or M.COL.idle
      else
        row.sign:Hide()
        row.fs:ClearAllPoints() row.fs:SetPoint("LEFT", 36, 0)
        row.fs:SetWidth(152)
        if l.hidden then
          row.fs:SetText("? ? ? ? ?")
          col = M.COL.hidden
        else
          row.key = l.id
          if l.part then
            row.fs:ClearAllPoints() row.fs:SetPoint("LEFT", 48, 0)
            row.fs:SetWidth(140)
          end
          local tag = l.st == "ready" and Fgl[1915] or (l.st == "offer" and Fgl[837] or "")
          row.fs:SetText((l.part and M.PartTitle(l.part) or M.Title(l.s)) .. tag)
          col = l.st == "past" and M.COL[Fgl[292]] or M.COL.on
          if shown and shown.id == l.id then row.sel:SetVertexColor(col[1], col[2], col[3]) row.sel:Show() end
        end
      end
      row.fs:SetTextColor(col[1], col[2], col[3])
    end
  end

  local Q = v.quest
  Q.scroll:SetShown(shown ~= nil and shown.s ~= nil)
  Q[Fgl[1777]]:SetShown(shown ~= nil and shown.s ~= nil)
  if shown and shown.s then
    local c = rosmarino()
    local s = shown.s
    local q = shown.part and M.Melo2(shown.part, "read") or M.Rosa(s, shown.st == "past" and "past" or (shown.st == "offer" and "offer" or "read"))
    Q.title:SetText(q.title or "")
    Q.goal:SetText(q.goal or "")
    Q.body:SetText(q.body or "")
    local rw = type(q.rewards) == "table" and #q.rewards > 0 and q.rewards or nil
    Q.rewHead:SetText(rw and Fgl[94] or "")
    Q.rew:SetText(rw and Fgl[1377] or "")
    Q.rewRows = M.Rewards(Q, Q.child, Q.rew, rw)
    Q[Fgl[1777]]:SetText(shown.st == "offer" and Fgl[2203] or ((shown.st == "ready" and s.turnin == Fgl[939] and not shown.part) and Fgl[1048] or Fgl[2326]))
    local function Ht(fs) local ok, x = pcall(fs.GetStringHeight, fs) return ok and type(x) == "number" and x or 0 end
    local hgt = 6 + Ht(Q.title) + 8 + Ht(Q.goal) + 14 + Ht(Q.descHead) + 6 + Ht(Q.body) + 14 + Ht(Q.rewHead) + 6 + Ht(Q.rew) + 8
      + (Q.rewRows or 0) * M.REW_ROW
    Q.child:SetHeight(hgt)
    local fit = h.FitScroll
    if fit then fit(Q.scroll, hgt, Q.scroll:GetHeight()) end
  end

  local bag = M.Bag()
  for i, slot in ipairs(v.bag.slots) do
    local x = bag[i]
    slot.it = x and x.it or nil
    if x then
      slot.icon:SetTexture(x.it.icon)
      slot.icon:Show()
      slot.count:SetText(x.n > 1 and tostring(x.n) or "")
    else
      slot.icon:Hide()
      slot.count:SetText("")
    end
  end

  local st = ns.state
  local list = {}
  local peers = Peers()
  local me = M.Mine()
  local fame = Fame()
  for guid, rec in pairs(st and st.members or {}) do
    if type(rec) == "table" and rec.name then
      local x = guid == ns.recordGuid and me or peers[guid]
      list[#list + 1] = { rec = rec, s = x and x.s or 0, d = x and x.d and 1 or 0, at = fame[guid] or (x and guid == ns.recordGuid and x.at) or 0, name = U.Short(rec.name) }
    end
  end
  table.sort(list, function(a, b)
    if a.d ~= b.d then return a.d > b.d end
    if a.d == 1 and a.at ~= b.at then return a.at < b.at end
    if a.s ~= b.s then return a.s > b.s end
    return a.name < b.name
  end)
  local function State(x)
    if x.d == 1 then return Fgl[703] end
    if x.s > 0 then return Fgl[606] .. x.s .. Fgl[179] end
    return Fgl[928]
  end
  local rows = v.peers.rows
  local cut = #list > #rows and #rows - 1 or #rows
  local more = v.peers.more
  more.rest = nil
  for i, row in ipairs(rows) do
    local x = list[i]
    if i == #rows and #list > #rows then
      more.rest = {}
      for j = cut + 1, #list do more.rest[#more.rest + 1] = { list[j].name, State(list[j]) } end
      row.n:SetText(Fgl[1708] .. (#list - cut) .. Fgl[1788])
      row.s:SetText("")
    elseif x then
      row.n:SetText((h.Colored and h.Colored(x.rec, true)) or x.name)
      row.s:SetText(State(x))
    else
      row.n:SetText("") row.s:SetText("")
    end
  end
  more:SetShown(more.rest ~= nil)

  if not asked and next(peers) == nil and ns.C and ns.C.Send and ns.state then
    asked = true
    pcall(ns.C.Send, "X", { t = "ipq", g = ns.recordGuid })
  end
 end

function M.TrackInit()
  local tr, tick, was, placed
  local W, HEAD, ROW = 250, 14, 12
  local function Line(t, ok, count)
    return { t = "- " .. M.Say(t) .. ": " .. (count or ((ok and 1 or 0) .. "/1")), ok = ok and true or false }
  end

  M.TRACK = {
    [Fgl[1903]] = Fgl[138],
    [Fgl[104]] = function(ready)
      return { Line(Fgl[998], ready or M.Count(Fgl[1435]) >= 1), Line(Fgl[1271], ready) }
    end,
    [Fgl[615]] = Fgl[2154],
    [Fgl[955]] = Fgl[1560],
    [Fgl[2070]] = Fgl[1210],
    [Fgl[1049]] = function() return { Line(Fgl[2137], M.Robinia()), Line(Fgl[1773], M.Acero()) } end,
    [Fgl[1036]] = Fgl[1209],
    [Fgl[196]] = Fgl[1854],
    [Fgl[1674]] = function(ready, p)
      local n = ready and M.Rovere or p[Fgl[361]] and max(0, min(M.Rovere, floor(Now() - p[Fgl[361]].at))) or 0
      return { Line(Fgl[1641], ready or M.Anice(M.Dalia)),
        Line(Fgl[1353], ready, n .. "/" .. M.Rovere .. Fgl[1473]), Line(Fgl[2061], ready) }
    end,
    [Fgl[1335]] = Fgl[705],
    [Fgl[816]] = function(ready, p)
      local out = {}
      for _, k in ipairs(M.PARTS) do
        local st = ready and "given" or M.PartState(p, k)
        local t = M.PartTitle(k)
        if st == "new" then out[#out + 1] = { t = "- " .. t .. Fgl[1366], ok = false, dim = true }
        elseif st == "on" then out[#out + 1] = Line(t, false, k == Fgl[1363] and M[Fgl[2204]] and (M[Fgl[2204]] .. "/" .. M.Crescione2())
          or k == Fgl[1814] and p[Fgl[1919]] and (max(0, min(M.Lattuga, floor(Now() - p[Fgl[1919]].at))) .. "/" .. M.Lattuga) or nil)
        else out[#out + 1] = Line(t, true, st == "done" and Fgl[1491] or nil) end
      end
      return out
    end,
    [Fgl[628]] = Fgl[375],
    [Fgl[2131]] = function(ready) return { Line(Fgl[1129], true), Line(Fgl[1362], ready) } end,
    [Fgl[2057]] = Fgl[1026],
  }

  function M.TrackLines()
    local c = M.Main() and rosmarino()
    if not c or c[Fgl[1396]] or M.Waiting(c) then return nil end
    if c[Fgl[364]] then
      local s = M.BY[c[Fgl[364]]]
      if not s then return nil end
      local w = M.WHO[s.who]
      return M.Title(s), { { t = Fgl[248] .. (w and w.names and (Fgl[349] .. WhoName(s.who)) or ""), ok = false } }
    end
    local s = M.BY[c.step]
    if not s or (c.state ~= "active" and c.state ~= "ready") then return nil end

    local ready = c.state == "ready" and s.obj ~= nil
    local x = M.TRACK[s.key]
    local out = type(x) == "function" and x(ready, type(c.prog) == "table" and c.prog or {}) or { Line(x or s.goal or "", ready) }
    if ready then out[#out + 1] = { t = s.turnin == Fgl[939] and Fgl[541] or (Fgl[2296] .. WhoName(s.turnin)), ok = false, now = true } end
    return M.Title(s), out
  end
  local function Num(x) return type(x) == "number" and x or nil end
  local function Get(f, k) return f and f[k] and Num(f[k](f)) or nil end

  local function Place()
    local pt = ns.db.ui and ns.db.ui[Fgl[1776]]
    local key, set
    local hud = _G.ErPattoHUD
    if type(pt) == "table" and pt[1] and Num(pt[3]) and Num(pt[4]) then
      key, set = "mio", function() tr:SetPoint(pt[1], UIParent, pt[2] or pt[1], pt[3], pt[4]) end
    elseif not (hud and hud.IsShown and hud:IsShown()) then
      key, set = Fgl[1029], function() tr:SetPoint("TOPRIGHT", UIParent, "TOPRIGHT", -40, -240) end
    else
      local line = hud.cac and hud.cac.IsShown and hud.cac:IsShown()
      local strip = _G.ErPattoStato
      local y = line and -24 or -14
      if strip and strip.IsShown and strip:IsShown() then y = (line and -Fgl[62] or -16) - 44 end
      local b, l, r, w = Get(hud, Fgl[66]), Get(hud, Fgl[415]), Get(hud, Fgl[1325]), Get(UIParent, Fgl[2082])
      local mid = l and r and w and w > 0 and (l + r) / 2 / w or 0.5
      local floorY = (mid > 0.25 and mid < 0.75) and 100 or 2
      if not b or b + y - (tr.high or 0) >= floorY then
        key, set = Fgl[1848] .. y, function() tr:SetPoint("TOPLEFT", hud, "BOTTOMLEFT", 0, y) end
        tr.deep = -y + (tr.high or 0)
      elseif mid > 0.6 then key, set = Fgl[1928], function() tr:SetPoint("BOTTOMRIGHT", hud, "BOTTOMLEFT", -24, -28) end
      else key, set = Fgl[979], function() tr:SetPoint("BOTTOMLEFT", hud, "BOTTOMRIGHT", 70, -28) end end
      if key:sub(1, 5) ~= Fgl[1848] then tr.deep = nil end
    end
    if key == "mio" or key == Fgl[1029] then tr.deep = nil end
    if key ~= placed and not tr.moving then
      placed = key
      tr:ClearAllPoints()
      set()
    end
  end

  function M.TrackDepth() return tr and tr:IsShown() and tr.deep or 0 end
  local function Build()
    tr = CreateFrame("Button", Fgl[1181], UIParent)
    tr:SetSize(W, HEAD)
    tr:SetFrameStrata("LOW")
    tr:SetMovable(true)
    tr:SetClampedToScreen(true)
    tr.title = tr:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    tr.title:SetPoint("TOPLEFT", 0, 0)
    tr.title:SetJustifyH("LEFT")
    tr.rows = {}
    tr:RegisterForDrag("LeftButton")
    tr:SetScript("OnDragStart", function(self) self.moving = true self:StartMoving() end)
    tr:SetScript("OnDragStop", function(self)
      self:StopMovingOrSizing()
      self.moving = nil
      local p, _, rp, x, y = self:GetPoint()
      ns.db.ui = ns.db.ui or {}
      ns.db.ui[Fgl[1776]] = { p, rp, x, y }
      placed = "mio"
    end)
    tr:SetScript("OnClick", function() M.ReadAgain() end)
    tr:SetScript("OnEnter", function(self)
      local h = Hs()
      local c = rosmarino()
      local s = c and M.BY[c[Fgl[364]] or c.step]
      if not (h and s) then return end
      h.Tip(self, { M.Title(s), not c[Fgl[364]] and M.Goal(s, c.prog) or nil })
    end)
    tr:SetScript("OnLeave", function() local h = Hs() if h then h.HideTip() end end)
  end
  local function High(fs, least)
    local ok, x = pcall(fs.GetStringHeight, fs)
    return max(least, ok and Num(x) and floor(x + 0.5) or least)
  end
  local function Wide(fs)
    local ok, x = pcall(fs.GetStringWidth, fs)
    return ok and Num(x) or W
  end
  function M.TrackFrame() return tr end
  function M.TrackDraw()
    local title, lines
    if ns.db and ns.db.opts and ns.db.opts[Fgl[1776]] ~= false then title, lines = M.TrackLines() end
    if not title then
      if tick then tick:Cancel() tick = nil end
      if tr then tr:Hide() end
      was = nil
      return
    end
    if not tr then Build() end
    local sig = title
    for _, l in ipairs(lines) do sig = sig .. "\n" .. (l.ok and "+" or l.now and "!" or l.dim and "." or "") .. l.t end
    if sig ~= was then
      was = sig
      tr.title:SetText(title)
      local y, wide = -HEAD, Wide(tr.title)
      for i, l in ipairs(lines) do
        local fs = tr.rows[i]
        if not fs then
          fs = tr:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
          fs:SetJustifyH("LEFT")
          fs:SetWidth(W)
          tr.rows[i] = fs
        end
        fs:SetText(l.t)
        if l.ok then fs:SetTextColor(0.125, 1, 0.125)
        elseif l.dim then fs:SetTextColor(0.6, 0.6, 0.6)
        else fs:SetTextColor(1, 1, 1) end
        fs:ClearAllPoints()
        fs:SetPoint("TOPLEFT", 4, y)
        y = y - High(fs, ROW)
        wide = max(wide, min(W, Wide(fs)) + 4)
        fs:Show()
      end
      for i = #lines + 1, #tr.rows do tr.rows[i]:Hide() end
      tr.high = -y
      tr:SetSize(wide, tr.high)
    end
    Place()
    tr:Show()
    if not tick and C_Timer and C_Timer.NewTicker then
      tick = C_Timer.NewTicker(1, function()

        local c = rosmarino()
        if c and c.step == Fgl[1049] and c.state == "ready" and not c.test and not (M.Robinia() and M.Acero()) then pcall(M.Check) end
        pcall(M.TrackDraw)
      end)
    end
  end
 end
 M.TrackInit()

function M.TabLocked()
  local lv = U.Plain(UnitLevel and UnitLevel("player"), "number")
  if lv and lv >= 60 then return false end
  return not M.Testing()
end

local salice
 local STATE = { [Fgl[444]] = Fgl[123], [Fgl[1309]] = Fgl[2212], [Fgl[1396]] = Fgl[1553] }
local function StepIndex()
  local c = rosmarino()
  if not c then return 0 end
  local s = M.BY[c[Fgl[364]] or c.step]
  return s and s.i or 0, s, c
 end

function M.TestGo(i)
  local s = M.Felce[i]
  if not s then return end
  M[Fgl[269]], M[Fgl[766]] = nil, nil

  M.had = nil
  M.Sorbo(s.key, true)
  local c = rosmarino()
  if c then c[Fgl[1075]] = true end
  local fresia = i > M.BY[Fgl[104]].i and i <= M.BY[Fgl[1049]].i
  if c and (c[Fgl[1300]] ~= nil) ~= fresia then M.Ginestra(fresia) end
  M.TestDraw()
end
 function M.PartsFake(give)
  M[Fgl[158]] = true
  pcall(function() for _, k in ipairs(M.PARTS) do M.PartTake(k) M.PartDone(k) if give then M.PartGive(k) end end end)
  M[Fgl[158]] = nil
 end
 function M.Erica(what)
  local i, s, c = StepIndex()
  if c and (what == Fgl[1305] or what == Fgl[1940]) then c[Fgl[1075]] = true end
  if what == Fgl[471] then
    if s and c then c[Fgl[364]] = s.key M.Rosmarino2() end
  elseif what == Fgl[1305] then
    if s and c[Fgl[364]] then M.Sorbo(s.key) c = rosmarino() end
    if s and s.obj and s.obj.kind == "parts" then M.PartsFake(false)
    elseif s and c and c.state == "active" then c.test = true M.Ready() end
  elseif what == Fgl[1940] then
    if s and c[Fgl[364]] then M.Sorbo(s.key) c = rosmarino() end
    if s and c and c.state == "active" then
      if s.obj and s.obj.kind == "parts" then M.PartsFake(true) else c.test = true c.state = "ready" end
    end
    M.OpenComplete()
  elseif what == Fgl[891] then

    mimosa = -999
    M.Timo()
    M.Farro()
  elseif what == Fgl[1609] then
    M.NotYet(M.BY[Fgl[104]], M.BY[Fgl[104]].obj.noItem, M.BY[Fgl[104]].obj.noVoice)
  elseif what == Fgl[961] or what == Fgl[2205] or what == Fgl[1886] then

    if not (s and s.key == Fgl[1049] and not c[Fgl[364]] and c.state ~= "done") then M.TestGo(M.BY[Fgl[1049]].i) end
    c = rosmarino()
    c.test = nil
    if what == Fgl[961] then M[Fgl[269]] = not M[Fgl[269]] or nil
    elseif what == Fgl[2205] then M[Fgl[766]] = not M[Fgl[766]] or nil end
    M.Check()
    if what == Fgl[1886] and not M.Giglio(M.BY[Fgl[1049]], c) then
      local q = M.Rosa(M.BY[Fgl[1049]], "progress")
      q.body = M.Say(M.BY[Fgl[1049]][Fgl[1399]])
      M.Show(q)
    end
  elseif what == Fgl[2289] then

    if not (s and s.key == Fgl[816] and not c[Fgl[364]] and c.state == "active") then M.TestGo(M.BY[Fgl[816]].i) end
    M.OpenMenu()
  elseif what == Fgl[1627] then

    local db, at = DB(), 0
    for n, cl in ipairs(M.CLASSES) do if cl == assenzio() then at = n end end
    local nx = M.CLASSES[at % #M.CLASSES + 1]
    db[Fgl[35]] = nx ~= MyClass() and nx or nil
    local p = c and s and s.key == Fgl[816] and type(c.prog) == "table" and c.prog
    if p then for _, k in ipairs({ "acc", "parts", "given" }) do if type(p[k]) == "table" then p[k][Fgl[1627]] = nil end end end

    if not M.Bosso(nx)[Fgl[1643]] then M.Bosso(nx, true) end
  elseif what == Fgl[593] then
    M.ControlloLog()
    M.ControlloShow()
  elseif what == Fgl[668] then
    M.preview = not M.preview
    if ns.UI and ns.UI.Show then ns.UI.Show(Fgl[1776]) end
    if M.tab and M.tab:IsShown() then M.TabRefresh(M.tab) end
  elseif what == Fgl[151] then
    M.TestGo(M.BY[Fgl[2131]].i)
    c = rosmarino()
    c.test = true
    M.Ready()
  elseif what == Fgl[1951] then
    M.Larice()
  elseif what == Fgl[2196] then
    M.Pero2()
  elseif what == Fgl[244] then
    local V = ns.Quaderno
    if V and V.Preview then V.Preview("") end
  elseif what == Fgl[90] then
    if ns.UI and ns.UI.Show then ns.UI.Show(Fgl[1776]) end
  elseif what == "via" then
    local db = DB()
    if db then db[Fgl[35]], db[Fgl[2086]] = nil, nil end
    M.Keep(nil)
    M.preview, M[Fgl[269]], M[Fgl[766]] = nil, nil, nil
    M.Riso(M.Felce[1].key, true)
  end
  Refresh()
  M.TestDraw()
end
 local function Arrow(parent, dir, onClick)
  local b = CreateFrame("Button", nil, parent)
  b:SetSize(32, 32)
  local base = Fgl[930] .. dir .. Fgl[1343]
  b:SetNormalTexture(base .. "Up")
  b:SetPushedTexture(base .. Fgl[2157])
  b:SetDisabledTexture(base .. Fgl[1281])
  b:SetHighlightTexture(Fgl[2106], "ADD")
  b:SetScript("OnClick", function()
    if PlaySound then pcall(PlaySound, (SOUNDKIT and SOUNDKIT.IG_ABILITY_PAGE_TURN) or 836) end
    onClick()
  end)
  return b
 end

M.Robinia2 = {
  { Fgl[339], Fgl[471], Fgl[1994] },
  { Fgl[2112], Fgl[1305], Fgl[29] },
  { Fgl[621], Fgl[1940], Fgl[2010] },
  { Fgl[1361], Fgl[244], Fgl[96], { [Fgl[1903]] = true } },
  { Fgl[559], Fgl[1609], Fgl[1298], { [Fgl[104]] = true } },
  { Fgl[113], Fgl[891], Fgl[61], { [Fgl[615]] = true, [Fgl[955]] = true, [Fgl[2070]] = true } },
  { Fgl[603], Fgl[961], Fgl[20], { [Fgl[1049]] = true } },
  { Fgl[323], Fgl[2205], Fgl[235], { [Fgl[1049]] = true } },
  { Fgl[1464], Fgl[1886], Fgl[2088], { [Fgl[1049]] = true } },
  { Fgl[1959], Fgl[2289], Fgl[80], { [Fgl[816]] = true } },
  { Fgl[250], Fgl[1627], Fgl[143], { [Fgl[816]] = true } },
  { Fgl[826], Fgl[593], Fgl[381], { [Fgl[816]] = true } },
  { Fgl[1517], Fgl[1951], Fgl[1743], { [Fgl[628]] = true } },
  { Fgl[1417], Fgl[151], Fgl[1818], { [Fgl[2131]] = true } },
  { Fgl[613], Fgl[2196], Fgl[853], { [Fgl[2057]] = true } },
  { Fgl[1752], Fgl[668], Fgl[1277] },
  { Fgl[204], Fgl[90], Fgl[809] },
  { Fgl[129], "via", Fgl[935] },
}

local ctl
 function M.ControlloShow()
  local h = H()
  if not ctl then
    ctl = CreateFrame("Frame", Fgl[1741], UIParent)
    ctl:SetSize(330, 40 + #M.CLASSES * 17 + 22)
    ctl:SetFrameStrata("DIALOG")
    h.Chrome(ctl)
    ctl.head = h.DialogHeader(ctl, Fgl[826], 130)
    ctl:SetPoint("CENTER", 0, 60)
    ctl:EnableMouse(true)
    ctl.x = h.CloseX(ctl, function() ctl:Hide() end)
    ctl.rows = {}
    for i in ipairs(M.CLASSES) do
      local a = ctl:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
      a:SetPoint("TOPLEFT", 22, -34 - (i - 1) * 17)
      local b = ctl:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
      b:SetPoint("TOPLEFT", 92, -34 - (i - 1) * 17)
      b:SetWidth(216)
      b:SetJustifyH("LEFT")
      ctl.rows[i] = { a = a, b = b }
    end
    if UISpecialFrames then table.insert(UISpecialFrames, Fgl[1741]) end
  end
  for i, r in ipairs(M.Controllo()) do
    local row = ctl.rows[i]
    row.a:SetText(r.cl:sub(1, 1) .. r.cl:sub(2):lower())
    row.b:SetText(r.miss and (Fgl[1861] .. r.miss .. "|r") or r.tried and Fgl[1475] or r.live and Fgl[790] or Fgl[1447])
  end
  ctl:Show()
end
 local function peonia()
  local h = H()
  local f = CreateFrame("Frame", Fgl[1272], UIParent)
  f:SetSize(318, 330)
  f:SetFrameStrata("DIALOG")
  h.Chrome(f)
  f.head = h.DialogHeader(f, Fgl[1403], 170)
  f:SetPoint("TOPRIGHT", UIParent, "TOPRIGHT", -40, -160)
  f:SetMovable(true)
  f:EnableMouse(true)
  f:RegisterForDrag("LeftButton")
  f:SetScript("OnDragStart", function(self) self:StartMoving() end)
  f:SetScript("OnDragStop", function(self) self:StopMovingOrSizing() end)
  f.x = h.CloseX(f, function() f:Hide() end)
  f.prev = Arrow(f, Fgl[1244], function() local i = StepIndex() M.TestGo(math.max(1, i - 1)) end)
  f.prev:SetPoint("TOPLEFT", 18, -Fgl[62])
  f.next = Arrow(f, Fgl[1704], function() local i = StepIndex() M.TestGo(math.min(#M.Felce, i + 1)) end)
  f.next:SetPoint("TOPRIGHT", -18, -Fgl[62])
  f.step = f:CreateFontString(nil, "OVERLAY", "GameFontNormal")
  f.step:SetPoint("TOP", 0, -Fgl[62])
  f.step:SetWidth(200)
  f.title = f:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
  f.title:SetPoint("TOP", f.step, "BOTTOM", 0, -3)
  f.title:SetWidth(200)
  f.state = f:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  f.state:SetPoint("TOP", f.title, "BOTTOM", 0, -3)
  f.state:SetWidth(270)
  f.btns = {}
  for n, b in ipairs(M.Robinia2) do
    local btn = h.Btn(f, b[1], 88, function() M.Erica(b[2]) end)
    btn:HookScript("OnEnter", function(self)
      if not GameTooltip then return end
      GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
      GameTooltip:AddLine(b[3], 1, 1, 1, true)
      GameTooltip:Show()
    end)
    btn:HookScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
    f.btns[b[2]] = btn
  end

  f.cl = f:CreateFontString(nil, "OVERLAY", "GameFontNormal")
  f.rows = {}
  f.foot = f:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
  f.foot:SetPoint("BOTTOM", 0, 16)
  f.foot:SetWidth(280)
  if UISpecialFrames then table.insert(UISpecialFrames, Fgl[1272]) end
  f:Hide()
  salice = f
  return f
 end
 function M.TestDraw()
  if not (salice and salice:IsShown()) then return end
  local i, s, c = StepIndex()
  if c and c[Fgl[1396]] then
    salice.step:SetText(Fgl[2007])
    salice.title:SetText(Fgl[443])
    salice.state:SetText(Fgl[225])
  elseif s then
    salice.step:SetText(Fgl[606] .. i .. Fgl[182] .. #M.Felce .. Fgl[825] .. ((M.BY[Fgl[1036]] and i > M.BY[Fgl[1036]].i) and 2 or 1) .. ")")
    salice.title:SetText(M.Title(s))
    salice.state:SetText(M.Biancospino(c) and Fgl[1456] or c[Fgl[364]] and Fgl[509] or (STATE[c.state] or "?"))
  else
    salice.step:SetText(Fgl[1334])
    salice.title:SetText("")
    salice.state:SetText(Fgl[805])
  end
  salice.prev:SetEnabled(i > 1)
  salice.next:SetEnabled(i < #M.Felce)
  local bits = {}
  if c and c[Fgl[1300]] then bits[#bits + 1] = Fgl[1636] .. (Fem() and "a" or "o") end
  if s and c.state == "active" and not c[Fgl[364]] and s.obj then
    if s.obj.kind == Fgl[26] then
      bits[#bits + 1] = M.Anice(M.Camelia) and Fgl[2150] or Fgl[1809]
      bits[#bits + 1] = M.Around(M.WHO[Fgl[1324]]) and Fgl[1980] or Fgl[1128]
    elseif s.obj.kind == Fgl[361] then bits[#bits + 1] = M.Anice(M.Dalia) and Fgl[2185] or Fgl[1431] end
  end
  if M.preview then bits[#bits + 1] = Fgl[1492] end
  if M[Fgl[269]] then bits[#bits + 1] = Fgl[1613] end
  if M[Fgl[766]] then bits[#bits + 1] = Fgl[2059] .. (Fem() and "a" or "o") end
  salice.foot:SetText(#bits > 0 and table.concat(bits, ", ") or "")

  local x, y0 = 0, 96
  local key = s and s.key
  local group
  for _, b in ipairs(M.Robinia2) do
    local btn = salice.btns[b[2]]
    local on = not b[4] or (key ~= nil and b[4][key] == true)
    btn:SetShown(on)
    if on then
      local g = b[4] and 2 or (b[2] == Fgl[471] or b[2] == Fgl[1305] or b[2] == Fgl[1940]) and 1 or 3
      if group and (g ~= group or x == 3) then x, y0 = 0, y0 + 26 end
      group = g
      btn:ClearAllPoints()
      btn:SetPoint("TOPLEFT", 18 + x * 94, -y0)
      x = x + 1
    end
  end

  local cl = assenzio()
  local list, t = {}, M.Bosso(cl)
  local y = y0 + 34
  local cicoria = key == Fgl[816]
  salice.cl:SetShown(cicoria)
  if cicoria then
    salice.cl:ClearAllPoints()
    salice.cl:SetPoint("TOPLEFT", 20, -y)
    salice.cl:SetText(M.PartTitle(Fgl[1627]) .. ": " .. cl:sub(1, 1) .. cl:sub(2):lower() .. (t[Fgl[1643]] and Fgl[1127] or ""))
    list[1] = { "acc", Fgl[1382] }
    for _, l in ipairs(M.Segale2[cl]) do list[#list + 1] = { l[1], M.Orzo() and l[3] or l[2] } end
    list[#list + 1] = { Fgl[1478], Fgl[1810] }
    y = y + 18
  end
  local liveKey, live = M.Leccio2()
  for n = 1, max(#list, #salice.rows) do
    local x, r = list[n], salice.rows[n]
    if x and not r then
      r = CreateFrame("Frame", nil, salice)
      r.box = r:CreateTexture(nil, "ARTWORK")
      r.box:SetTexture(Fgl[1582])
      r.box:SetSize(20, 20)
      r.box:SetPoint("TOPLEFT", 0, 3)
      r.tick = r:CreateTexture(nil, "OVERLAY")
      r.tick:SetTexture(Fgl[857])
      r.tick:SetAllPoints(r.box)
      r[Fgl[1399]] = r:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
      r[Fgl[1399]]:SetPoint("TOPLEFT", 23, -2)
      r[Fgl[1399]]:SetWidth(254)
      r[Fgl[1399]]:SetJustifyH("LEFT")
      salice.rows[n] = r
    end
    if r then r:SetShown(x ~= nil) end
    if x then
      local done = t[x[1]] == true
      r.key, r[Fgl[1396]] = x[1], done
      r[Fgl[1399]]:SetText(x[2] .. (x[1] == liveKey and not done and Fgl[573] .. live .. "|r" or ""))
      r[Fgl[1399]]:SetTextColor(done and 0.5 or 1, done and 0.5 or 1, done and 0.5 or 1)
      r.tick:SetShown(done)
      local h = max(18, (tonumber(r[Fgl[1399]]:GetStringHeight()) or 10) + 7)
      r:SetSize(280, h)
      r:ClearAllPoints()
      r:SetPoint("TOPLEFT", 20, -y)
      y = y + h
    end
  end
  salice:SetHeight(y + 34)
end
 M[Fgl[1339]] = function()
  if not M.Testing() then return false end
  local f = salice or peonia()
  if f:IsShown() then f:Hide() else f:Show() M.TestDraw() end
  return true
 end

ns.On(Fgl[1979], function(on)
  M.preview, M[Fgl[269]], M[Fgl[766]], M.had = nil, nil, nil, nil
  lino = nil
  if betulla then pcall(betulla.EnableKeyboard, betulla, false) end
  if M.Main() then pcall(M.CloseQuest) end
  if not on then
    if salice then salice:Hide() end
    if ctl then ctl:Hide() end
    if M.On() then M.Stop() end
  end
  pcall(M.WatchOn)
  Refresh()
  M.Check()
end)

function M.Cmd(arg)
  arg = tostring(arg or ""):gsub(Fgl[970], ""):gsub("%s+$", "")
  local w, rest = arg:match(Fgl[434])
  w = (w or ""):lower()
  if w == "" then if ns.UI and ns.UI.Show then ns.UI.Show(Fgl[1776]) end return end
  if not robinia() then U.Say(Fgl[714]) return end
  if not M.Testing() then U.Say(Fgl[2246]) return end
  if w == Fgl[1651] then
    local key = M.BY[rest] and rest or (M.Felce[tonumber(rest) or 0] and M.Felce[tonumber(rest)].key)
    if not key then U.Say(Fgl[169] .. table.concat((function() local t = {} for _, s in ipairs(M.Felce) do t[#t + 1] = s.key end return t end)(), ", ")) return end
    M.Sorbo(key)
    if rosmarino() then rosmarino()[Fgl[1075]] = true end
    U.Say(Fgl[1326] .. key .. ".")
  elseif w == Fgl[1305] then
    local s, c = Cur()
    if s and s.obj and s.obj.kind == "parts" then M.PartsFake(true)
    elseif s then c.test, c[Fgl[1075]] = true, true c.state = "active" M.Ready() end
  elseif w == Fgl[471] then
    if M.BY[rest] then M.Riso(rest) end
  elseif w == Fgl[668] then
    M.preview = not M.preview
    U.Say(Fgl[145] .. (M.preview and Fgl[1304] or Fgl[1101]))
    if ns.UI and ns.UI.Show then ns.UI.Show(Fgl[1776]) end
    if M.tab and M.tab:IsShown() then M.TabRefresh(M.tab) end
  elseif w == "via" then
    M.Keep(nil)
    Refresh()
    U.Say(Fgl[115])
  elseif w == Fgl[1075] then
    M.Prova()
  end
 end
 do
  local orig = SlashCmdList and SlashCmdList.ERPATTO
  if orig then
    SlashCmdList.ERPATTO = function(raw)
      local s = tostring(raw or "")
      local rest = s:match(Fgl[1412])
      if rest then M.Cmd(rest) return end
      return orig(raw)
    end
  end
 end
 do
  local X = ns.Extras
  if X and type(X.INFO) == "table" then
    X.INFO[Fgl[1776]] = { Fgl[1388], Fgl[1521],
      Fgl[526],
      Fgl[1668] }
  end
  if ns.UI and ns.UI.AddView then ns.UI.AddView(Fgl[1776], Fgl[1388], M.TabBuild, M.TabRefresh, Fgl[218], M.TabLocked) end
 end
