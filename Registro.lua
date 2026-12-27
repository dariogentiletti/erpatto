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
 local function Clock() return (date and date(Fgl[165])) or "" end
 local function R1(x) return x and floor(x * 10 + 0.5) / 10 or nil end
 local function R2(x) return x and floor(x * Fgl[1188] + 0.5) / 10 or nil end

function M.NpcId(guid)
  guid = P(guid, "string")
  if not guid then return nil end
  local kind, id = guid:match(Fgl[23])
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
  if w.x and w.y then s = s .. " " .. R2(w.x) .. " " .. R2(w.y) else s = s .. Fgl[799] end
  if w.wz and w.wz ~= 0 then s = s .. Fgl[1783] .. R1(w.wz) end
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
  panel.title:SetText(Fgl[2041])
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
  if aloe then head = head .. Fgl[580] .. R1(Now() - aloe.t0) .. Fgl[1656] .. (aloe.renew > 0 and (Fgl[356] .. aloe.renew) or "") end
  panel.head:SetText(head)
  local log = (DB() or {}).log or {}
  for i = 1, LINES do
    local x = log[#log - LINES + i]
    panel.lines[i]:SetText(x or "")
  end
 end

local ciliegio = { [130] = true, [Fgl[631]] = true, [Fgl[1272]] = true, [Fgl[1285]] = true }
local function IsSlow(name, id)
  if id and ciliegio[id] then return true end
  name = name and name:lower() or ""
  return name:find(Fgl[1604], 1, true) or name:find(Fgl[1109], 1, true) or name:find(Fgl[1190], 1, true) or name:find(Fgl[2045], 1, true) or name:find(Fgl[435], 1, true)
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
      if aloe and abete then aloe.renew = aloe.renew + 1 aloe[Fgl[408]][b.name] = true end
      if (abete or not fight) and (not lattuga[k] or Now() - lattuga[k] > 10) then
        lattuga[k] = Now()
        M.Log(Fgl[107], b.name .. " (" .. tostring(b.id or "?") .. ")" .. (aloe and Fgl[510] or ""))
      end
    elseif b.exp > (old.exp or 0) + 1 then
      if aloe and abete then aloe.renew = aloe.renew + 1 aloe[Fgl[408]][b.name] = true end
      if abete or aloe then M.Log(Fgl[107], b.name .. Fgl[2131] .. (aloe and Fgl[510] or "")) end
    end
  end
  lampone = now
 end

function M.Croco()
  local f = IsFalling and B(IsFalling())
  if f and not aloe then
    local w = M.Where()
    aloe = { t0 = Now(), from = w, [Fgl[408]] = {}, renew = 0, zmax = w.wz, zmin = w.wz }
    for _, b in pairs(lampone) do if IsSlow(b.name, b.id) then aloe[Fgl[408]][b.name] = true end end
  elseif aloe then
    local w = M.Where()
    if w.wz and w.wz ~= 0 then aloe.zmax = max(aloe.zmax or w.wz, w.wz) aloe.zmin = min(aloe.zmin or w.wz, w.wz) end
    if not f then
      local dur = Now() - aloe.t0
      if dur >= 1.5 then
        local names = {}
        for n in pairs(aloe[Fgl[408]]) do names[#names + 1] = n end
        local ruta = UnitIsDeadOrGhost and B(UnitIsDeadOrGhost("player"))
        local s = R1(dur) .. Fgl[1060] .. M.WhereText(aloe.from) .. Fgl[117] .. M.WhereText(w)
        local yd = Yards(aloe.from, w)
        if yd then s = s .. ", " .. floor(yd) .. Fgl[2269] end
        if aloe.zmax and aloe.zmin and aloe.zmax ~= aloe.zmin then s = s .. ", " .. R1(aloe.zmax - aloe.zmin) .. Fgl[1675] end
        if #names > 0 then s = s .. Fgl[194] .. table.concat(names, " ") .. " (" .. aloe.renew .. Fgl[2238] end
        if ruta then s = s .. Fgl[570] end
        M.Log(Fgl[1190], s)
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
  if UnitIsDead then t[Fgl[268]] = B(UnitIsDead(u)) end
  if UnitAffectingCombat then t.fight = B(UnitAffectingCombat(u)) end
  t.hp = P(UnitHealth and UnitHealth(u), "number")

  if CheckInteractDistance and not (InCombatLockdown and InCombatLockdown()) then
    local ok, r = pcall(CheckInteractDistance, u, 3)
    if ok then t.near = B(r) end
  end
  if UnitDetailedThreatSituation then
    local ok, fresia, status = pcall(UnitDetailedThreatSituation, "player", u)
    if ok then t.aggro = B(fresia) t.threat = P(status, "number") end
  end
  return t
 end
 M.Unit = Unit
 local function UnitText(t)
  if not t then return Fgl[783] end
  local s = (t.name or "?") .. " (" .. tostring(t.kind or "?") .. " " .. tostring(t.id or "?") .. ")"
  if t.lv then s = s .. Fgl[1080] .. t.lv end
  if t.cl and t.cl ~= Fgl[2051] then s = s .. " " .. t.cl end
  if t.react then s = s .. Fgl[271] .. t.react end
  s = s .. (t.hp and "" or Fgl[1570])
  if t.near ~= nil then s = s .. (t.near and Fgl[1517] or Fgl[1788]) end
  return s
 end

function M.OnTarget()
  local t = Unit("target")
  M.Log(Fgl[628], UnitText(t))
end
 function M.FightStart()
  local t = Unit("target")
  fight = { t0 = Now(), from = M.Where(), who = t and t.name, [Fgl[575]] = Now() }
  M.Log(Fgl[669], Fgl[2209] .. UnitText(t))
end
 function M.FightTick()
  if not fight or Now() - fight[Fgl[575]] < 10 then return end
  fight[Fgl[575]] = Now()
  local t = Unit("target")
  local yd = Yards(fight.from, M.Where())
  local s = R1(Now() - fight.t0) .. Fgl[977] .. (yd and (floor(yd) .. Fgl[1830]) or Fgl[682]) .. Fgl[1842] .. UnitText(t)
  if t then
    s = s .. (t[Fgl[268]] == nil and Fgl[263] or (t[Fgl[268]] and Fgl[2227] or Fgl[917])) .. (t.fight == nil and Fgl[590] or (t.fight and Fgl[2236] or Fgl[1713]))
    if t.aggro ~= nil then s = s .. (t.aggro and Fgl[345] or Fgl[700]) end
  end
  M.Log(Fgl[492], s)
end
 function M.FightEnd()
  if not fight then return end
  local yd = Yards(fight.from, M.Where())
  M.Log(Fgl[669], Fgl[912] .. R1(Now() - fight.t0) .. Fgl[1656] .. (yd and (", " .. floor(yd) .. Fgl[1830]) or "") .. Fgl[582] .. M.WhereText())
  fight = nil
 end

local rovo = Fgl[232]

local ASK = Fgl[603]
M.Cappero, M.ASK = rovo, ASK
 local function Red(t) t:SetVertexColor(1, 0.18, 0.12) end

local QART = { { Fgl[2003], 256, 256, 0, 0 }, { Fgl[285], 128, 256, 256, 0 },
  { Fgl[1677], 256, 256, 0, 256 }, { Fgl[1457], 128, 256, 256, 256 } }

M.Limone = { 18, 74, 322, 407 }
M.RED = { 1, 0.74, 0.72 }

M.Tamerice = { file = Fgl[1305], tc = { 4 / 256, 234 / 256, 37 / 512, 261 / 512 },
  w = 250, h = 243, x = 170, y = 262, color = { 0.45, 0.07, 0.05 }, alpha = 0.1 }

M.SLOTS = { [Fgl[1701]] = { 21, 80, 110 }, decline = { -46, 80, 90 }, h = 21, top = 411 }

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

local function cipresso(f)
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
 M.Palma = cipresso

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

M.Girasole = Fgl[2276]
function M.Iris()
  if PlaySoundFile then
    local ok, will = pcall(PlaySoundFile, M.Girasole, "SFX")
    if ok and will then M[Fgl[660]] = M.Girasole return true end
  end
  M[Fgl[660]] = Fgl[160]
  return Sound(Fgl[160], 877)
end
 local qw
 local function Font(name, fallback) return _G[name] and name or fallback end

M.SCALE = 1.15
 local function vite()
  local h = H()
  qw = CreateFrame("Frame", Fgl[317], UIParent)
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
    if qw.SetHitRectInsets then qw:SetHitRectInsets(0, Fgl[100], 0, 70) end
    qw.red = cipresso(qw)
    local S = M.Tamerice
    qw[Fgl[1718]] = qw:CreateTexture(nil, "BACKGROUND", nil, 2)
    if HasArt(qw[Fgl[1718]], S.file) then
      qw[Fgl[1718]]:SetTexCoord(S.tc[1], S.tc[2], S.tc[3], S.tc[4])
      qw[Fgl[1718]]:SetSize(S.w, S.h)
      qw[Fgl[1718]]:SetPoint("CENTER", qw, "TOPLEFT", S.x, -S.y)
      if qw[Fgl[1718]].SetDesaturated then qw[Fgl[1718]]:SetDesaturated(true) end
      qw[Fgl[1718]]:SetVertexColor(S.color[1], S.color[2], S.color[3])
      qw[Fgl[1718]]:SetAlpha(S.alpha)
    else
      qw[Fgl[1718]]:Hide()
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
      GameTooltip:AddLine(Fgl[2027], 1, 0.82, 0)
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
  local ink = ok and Font(Fgl[1470], "GameFontNormal") or "GameFontNormal"

  qw.scroll = CreateFrame("ScrollFrame", Fgl[426], qw, "UIPanelScrollFrameTemplate")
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
  qw[Fgl[1701]] = h.Btn(qw, Fgl[1165], ok and S[Fgl[1701]][3] or 90, function() M.Answer(true) end, ok and S.h or nil)
  qw.decline = h.Btn(qw, Fgl[2176], ok and S.decline[3] or 90, function() M.Answer(false) end, ok and S.h or nil)

  qw.replay = h.Btn(qw, Fgl[2321], ok and 100 or 90, function() if M.cur and M.cur.voice then M.PlayVoice(M.cur) end end, ok and S.h or nil)
  if ok then
    qw[Fgl[1701]]:SetPoint("BOTTOMLEFT", S[Fgl[1701]][1], S[Fgl[1701]][2])
    qw.decline:SetPoint("BOTTOMRIGHT", S.decline[1], S.decline[2])
    qw.replay:SetPoint("BOTTOMLEFT", 140, S[Fgl[1701]][2])
  else
    qw.replay:SetPoint("BOTTOM", 0, 18)
    qw[Fgl[1701]]:SetPoint("BOTTOMLEFT", 20, 18)
    qw.decline:SetPoint("BOTTOMRIGHT", -20, 18)
  end
  qw.x = h.CloseX(qw, function() M.CloseQuest() end)
  if ok then qw.x:ClearAllPoints() qw.x:SetPoint("CENTER", qw, "TOPLEFT", 337, -23) end
  qw:Hide()
  if UISpecialFrames then tinsert(UISpecialFrames, Fgl[317]) end

  qw:SetScript("OnHide", function()
    if M[Fgl[391]] then M[Fgl[391]] = nil qw:SetScript("OnUpdate", nil) end
    if not qw[Fgl[1365]] then Sound(Fgl[729], 876) end
    qw[Fgl[1365]] = nil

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

M.CPS, M.EDGE = 70, Fgl[100]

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
  if show then qw[Fgl[1701]]:Enable() else qw[Fgl[1701]]:Disable() end
 end
 local function mirto(_, elapsed)
  local r = M[Fgl[391]]
  if not r then return end
  r.p = r.p + (elapsed or 0) * M.CPS
  Sound(Fgl[2123])
  local going
  if r.grad then
    local ok, more = pcall(r.fs.SetAlphaGradient, r.fs, r.p, M.EDGE)
    going = ok and more
  else
    local n = floor(r.p)
    r.fs:SetText(Cut(r[Fgl[1387]], n))
    going = n < #r[Fgl[1387]]
  end
  if not going then
    if not r.grad then r.fs:SetText(r[Fgl[1387]]) end
    M[Fgl[391]] = nil
    qw:SetScript("OnUpdate", nil)
    After(true)
  end
 end
 M.Croco2 = mirto
 local function primula(fs, text)
  fs:SetText(text)
  local instant = GetCVar and GetCVar(Fgl[1609]) ~= nil and GetCVar(Fgl[1609]) ~= "0"
  if instant then After(true) return end
  M[Fgl[391]] = { fs = fs, [Fgl[1387]] = text, p = 0, grad = fs.SetAlphaGradient and pcall(fs.SetAlphaGradient, fs, 0, M.EDGE) or false }
  if not M[Fgl[391]].grad then fs:SetText("") end
  After(false)
  qw:SetScript("OnUpdate", mirto)
end

M.MASK = Fgl[1791]
function M.FindUnit(name)
  if not name then return nil end
  if M.Avena and M.Eucalipto and name == M.Eucalipto() and M.Avena() then return "player" end
  local function Is(u) return UnitIs(u, name) end
  for _, u in ipairs({ "target", "mouseover", Fgl[2009], "npc" }) do if Is(u) then return u end end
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
      mk:SetTexture(M.MASK, Fgl[962], Fgl[962])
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
  if not HasArt(b.plate, Fgl[265]) then b.plate:Hide() end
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
      b.title = b:CreateFontString(nil, "OVERLAY", qw.vanilla and Font(Fgl[1470], "GameFontNormal") or "GameFontNormal")
      b.title:SetPoint("LEFT", 0, 0)
      b.label:SetPoint("LEFT", 22, 0)
      b:SetHighlightTexture(Fgl[1828], "ADD")
      b:SetScript("OnClick", function(self) if self.onRow then Sound(Fgl[160], 877) self.onRow() end end)
      qw.menuRows[i] = b
    end
    if r.head then y = y + (i > 1 and 10 or 0) end
    b:ClearAllPoints()
    b:SetPoint("TOPLEFT", qw.body, "BOTTOMLEFT", 0, -y)
    b.title:SetText(r.head or "")
    b.label:SetText(r[Fgl[1387]] or "")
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

  local mode = q.mode or (q[Fgl[1764]] and "read") or "offer"
  q.mode = mode
  qw.title:SetText(q.title or "")
  qw.small:SetText(q.small or "")
  qw.goalHead:SetText((q.goal and mode ~= "complete" and mode ~= Fgl[83]) and Fgl[2275] or "")
  qw.goal:SetText((mode ~= "complete" and mode ~= Fgl[83]) and q.goal or "")
  qw[Fgl[1701]]:SetShown(mode == "offer" or mode == "complete")
  qw[Fgl[1701]]:SetText(mode == "complete" and Fgl[957] or Fgl[1165])
  qw.decline:SetText(mode == "offer" and Fgl[2176] or Fgl[1291])
  qw.replay:SetShown(q.voice ~= nil)
  qw.mark:SetTexture(mode == "offer" and rovo or ASK)
  qw.mark:SetShown(not q.nomark)
  local rewards = type(q.rewards) == "table" and #q.rewards > 0 and q.rewards or nil
  qw.rewHead:SetText((q.reward or rewards) and Fgl[626] or "")
  qw.rew:SetText(rewards and Fgl[1296] or (q.reward or ""))
  qw.rewRows = M.Rewards(qw, qw.child, qw.rew, rewards)
  M.MenuRows(mode == Fgl[1877] and q.rows or nil)
  local was = qw:IsShown()
  qw:Show()
  if qw.Raise then qw:Raise() end
  primula(qw.body, q.body or "")
  Fit()
  local heard = was or Sound(Fgl[1484], 875)
  if M.voice and StopSound then pcall(StopSound, M.voice) end
  M.voice = nil
  local spoke = M.PlayVoice(q)
  M.Log(Fgl[1326], Fgl[1436] .. (qw.vanilla and Fgl[226] or Fgl[1607]) .. (face and Fgl[1996] or "")
    .. ((M[Fgl[391]] and M[Fgl[391]].grad) and Fgl[798] or "") .. (heard and "" or Fgl[170])
    .. (q.voice and (spoke and Fgl[1506] or Fgl[890]) or "") .. ")")
  return true, spoke
 end

function M.Answer(yes)
  local m = M.cur and M.cur.mode
  if m == "read" or m == "progress" or m == Fgl[83] or m == Fgl[1877] or (m == "complete" and not yes) then M.CloseQuest() return end
  local heard
  if yes then heard = (m == "complete") and Sound(Fgl[2099], 878) or M.Iris()
  else heard = Sound(Fgl[1425]) end
  M.Log(Fgl[1326], (yes and Fgl[1372] or Fgl[516]) .. (heard and "" or Fgl[170]))
  if qw then qw[Fgl[1365]] = not yes end
  local q = M.cur
  if q then q.answered = true end
  if q and q[Fgl[1764]] then M.CloseQuest() return end
  M.CloseQuest()
  if q and q.onAnswer then
    local ok, err = pcall(q.onAnswer, yes and true or false)
    if not ok and U.Log then U.Log(Fgl[1539], Fgl[1326], err) end
  end
 end
 function M.CloseQuest()
  if qw and qw:IsShown() then qw:Hide() else M[Fgl[391]] = nil end
 end

M.BG_CVAR = Fgl[1880]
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
          M.Log(Fgl[752], tostring(atlas or tex) .. " " .. floor((r:GetWidth() or 0) + 0.5) .. "x" .. floor((r:GetHeight() or 0) + 0.5))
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
    if #line + #bit + 2 > 200 then M.Log(Fgl[191], line) line = "" end
    line = line == "" and bit or (line .. ", " .. bit)
  end
  if line ~= "" then M.Log(Fgl[191], line) end
 end
 function M.OnNpcDialog(ev)
  local g = P(UnitGUID and UnitGUID("npc"), "string")
  local id = M.NpcId(g)
  local name = P(UnitName and UnitName("npc"), "string")
  M.Log(Fgl[1222], ev .. " " .. tostring(name) .. " (" .. tostring(id) .. ")")
  if ev == "MERCHANT_SHOW" then pcall(M.LogMerchant) end
 end

function M.OnLoot()
  local n = GetNumLootItems and P(GetNumLootItems(), "number") or 0
  local tulipano = IsFishingLoot and B(IsFishingLoot())
  for i = 1, min(n, 6) do
    local link = GetLootSlotLink and GetLootSlotLink(i)
    local item = (P(link, "string") or ""):match("%[(.-)%]") or (GetLootSlotInfo and P(select(2, GetLootSlotInfo(i)), "string")) or "?"
    local src = GetLootSourceInfo and P((GetLootSourceInfo(i)), "string")
    local id, kind = M.NpcId(src)
    M.Log(Fgl[1902], item .. Fgl[602] .. tostring(kind or "?") .. " " .. tostring(id or "?") .. (tulipano and Fgl[743] or ""))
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
  if not abete and castAt[k] and Now() - castAt[k] < Fgl[100] then return end
  castAt[k] = Now()
  local t = P(UnitName and UnitName("target"), "string")
  M.Log(Fgl[1206], tostring(name or "?") .. " (" .. tostring(spell or Fgl[709]) .. ")" .. (t and (Fgl[1113] .. t) or "") .. (aloe and Fgl[510] or ""))
end
 function M.Origano(text, who)
  local me = P(UnitName and UnitName("player"), "string")
  who = P(who, "string")
  if who and me and who ~= me and not who:find(me, 1, true) then return end
  M.Log(Fgl[166], P(text, "string") or "?")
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
  M.Log(Fgl[201], Fgl[2060] .. M.WhereText())
  M.Cardo()
end
 function M.Stop()
  local d = DB()
  if not d then return end
  M.Log(Fgl[201], Fgl[87])
  d.on = false
  M.Refresh()
end

local ev = CreateFrame("Frame")
M.ev = ev
 local EVENTS = { "PLAYER_TARGET_CHANGED", "PLAYER_REGEN_DISABLED", "PLAYER_REGEN_ENABLED", "UNIT_AURA", "GOSSIP_SHOW",
  "QUEST_GREETING", "QUEST_DETAIL", "MERCHANT_SHOW", "TRAINER_SHOW", Fgl[720], Fgl[95], "LOOT_OPENED",
  "UNIT_SPELLCAST_SUCCEEDED", "CHAT_MSG_TEXT_EMOTE", "ZONE_CHANGED", "ZONE_CHANGED_INDOORS", "ZONE_CHANGED_NEW_AREA",
  "PLAYER_DEAD", "ENCOUNTER_START", "ENCOUNTER_END", Fgl[724] }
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
    elseif e == "PLAYER_DEAD" then M.Log(Fgl[1334], M.WhereText())
    elseif e == "ENCOUNTER_START" or e == "ENCOUNTER_END" or e == Fgl[724] then M.Edera(e, a, b, c, d, f)
    elseif e:match(Fgl[141]) then M.Log(Fgl[973], M.WhereText())
    else M.OnNpcDialog(e) end
  end)
  if not ok then
    if U.Log then U.Log(Fgl[1539], Fgl[1326], e, err) end
    M.Log(Fgl[284], e .. " " .. tostring(err))
  end
 end)
ns.On(Fgl[1063], function() if M.On() and M.Avena() then lampone = M.Zucca() M.Refresh() end end)

function M.Edera(e, id, name, diff, size, won)
  local alone = not (IsInGroup and B(IsInGroup()))
  local s = tostring(P(name, "string") or "?") .. " (" .. tostring(P(id, "number") or "?") .. ")" .. (alone and Fgl[1789] or Fgl[1642])
  if e == "ENCOUNTER_START" then M.Log(Fgl[1948], Fgl[1180] .. s)
  elseif e == "ENCOUNTER_END" then
    won = P(won, "number")
    M.Log(Fgl[1948], Fgl[295] .. s .. (won == 1 and Fgl[2329] or (won == 0 and Fgl[2075] or Fgl[1529])))
  else M.Log(Fgl[1948], Fgl[554] .. s) end
 end

function M.Slash(arg)
  if not M.Avena() then return false end
  arg = tostring(arg or ""):gsub(Fgl[531], ""):gsub("%s+$", "")
  local low = arg:lower()
  if low == "" then
    if M.On() then M.Stop() else M.Start() end
  else
    if not M.On() then M.Start() end
    if low:match(Fgl[2298]) then
      local note = arg:match(Fgl[1279])
      local w = M.Where()
      M.Log(Fgl[321], M.WhereText(w) .. (w.wx and (Fgl[301] .. R1(w.wx) .. " " .. R1(w.wy) .. ")") or "") .. (note and (" - " .. note) or ""))
    elseif low == Fgl[1987] then DB().log = {} M.Log(Fgl[201], Fgl[55])
    else M.Log(Fgl[526], Fgl[1069] .. arg)
    end
  end
  return true
 end
 do
  local orig = SlashCmdList and SlashCmdList.ERPATTO
  if orig then
    SlashCmdList.ERPATTO = function(raw)
      local rest = tostring(raw or ""):match(Fgl[573])
      if rest then M.Slash(rest) return end
      return orig(raw)
    end
  end
 end

local pero = Fgl[1816]

M.Corniolo = Fgl[291]

local corniolo = { Fgl[2270], Fgl[1905] }
local trifoglio = { pero, Fgl[438] }
M.WHO = {
  [Fgl[904]] = { icon = corniolo },
  [Fgl[1132]] = { name = Fgl[1133], icon = Fgl[1403] },
  [Fgl[693]] = { name = M.Corniolo, icon = { Fgl[604], Fgl[489] }, names = { [M.Corniolo] = true } },
  [Fgl[1872]] = { name = Fgl[186], icon = trifoglio, names = { [Fgl[186]] = true } },
  [Fgl[731]] = { name = Fgl[1266], icon = Fgl[741] },

  [Fgl[1293]] = { name = Fgl[549], icon = { Fgl[307], pero }, names = { [Fgl[549]] = true, [Fgl[382]] = true, [Fgl[48]] = true,
    [Fgl[184]] = true, [Fgl[503]] = true, [Fgl[802]] = true }, ids = { [Fgl[1942]] = true } },
  [Fgl[569]] = { name = Fgl[549], icon = { Fgl[307], pero }, names = { [Fgl[549]] = true } },
  [Fgl[707]] = { name = Fgl[184], icon = trifoglio, names = { [Fgl[184]] = true } },
}
M.Pino2 = Fgl[1640]

M.Castagno2 = { name = Fgl[2182] }
M.Sesamo = Fgl[311]
M.Elleboro = { [Fgl[880]] = true, [Fgl[2146]] = true, [Fgl[1130]] = true }

M.Camelia = { ids = { Fgl[965] } }
M.Dalia = { ids = { Fgl[2225], Fgl[939], Fgl[2058] }, names = { [Fgl[1799]] = true, [Fgl[304]] = true } }
M.Quercia = { ids = { Fgl[1868] }, names = { [Fgl[2085]] = true } }
M.Aloe = Fgl[1765]
M.PLACE_ID = { [Fgl[605]] = Fgl[100], [Fgl[1765]] = Fgl[96], [Fgl[1087]] = Fgl[1347], [Fgl[774]] = Fgl[1389] }
M.Platano = { [Fgl[1352]] = true, [Fgl[374]] = true, [Fgl[2065]] = true, [Fgl[1637]] = true }
M.Oleandro = Fgl[1620]
M.Mimosa = { ids = { Fgl[274] } }

M.SPELL = {
  [Fgl[113]] = { name = Fgl[1883], ids = { Fgl[1290] } },
  [Fgl[289]] = { name = Fgl[1904], ids = { Fgl[703] } },
  [Fgl[1741]] = { name = Fgl[443], ids = { Fgl[1848] } },
  [Fgl[746]] = { name = Fgl[657], ids = { Fgl[600], Fgl[1241] } },
  [Fgl[2]] = { name = Fgl[1605], ids = { Fgl[1428], Fgl[236], Fgl[1746] } },
  [Fgl[2100]] = { name = Fgl[921], ids = { Fgl[274] } },

  [Fgl[564]] = { name = Fgl[818], ids = { Fgl[1381], Fgl[624], Fgl[536], Fgl[9], Fgl[1865], Fgl[248], Fgl[2330], Fgl[152] } },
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
  WARRIOR = { kind = Fgl[1767], name = Fgl[2067],
    [Fgl[1387]] = Fgl[6],
    [Fgl[1384]] = Fgl[877],
    [Fgl[2297]] = { Fgl[1610], Fgl[704] } },
  PALADIN = { kind = Fgl[1741], name = Fgl[1565],
    [Fgl[1387]] = Fgl[1537],
    [Fgl[1384]] = Fgl[333],
    [Fgl[2297]] = { Fgl[1625] } },
  PRIEST = { kind = "mc", name = Fgl[553],
    [Fgl[1387]] = Fgl[1054],
    [Fgl[1384]] = Fgl[1633],
    [Fgl[2297]] = { Fgl[824], Fgl[1613] } },
  MAGE = { kind = Fgl[41], name = Fgl[1207],
    [Fgl[1387]] = Fgl[2112],
    [Fgl[1384]] = Fgl[169],
    [Fgl[2297]] = { Fgl[1242], Fgl[322], Fgl[394] } },
  WARLOCK = { kind = Fgl[1469], name = Fgl[1053],
    [Fgl[1387]] = Fgl[1676],
    [Fgl[1384]] = Fgl[765],
    [Fgl[2297]] = { Fgl[2178] } },
  ROGUE = { kind = Fgl[1689], name = Fgl[1906],
    [Fgl[1387]] = Fgl[868],
    [Fgl[1384]] = Fgl[1612],
    [Fgl[2297]] = { Fgl[1362], Fgl[1578], Fgl[394], Fgl[606] } },
  HUNTER = { kind = Fgl[1723], name = Fgl[1914],
    [Fgl[1387]] = Fgl[687],
    [Fgl[1384]] = Fgl[1822],
    [Fgl[2297]] = { Fgl[1351], Fgl[931], Fgl[394] } },
  DRUID = { kind = Fgl[2100], name = Fgl[190],
    [Fgl[1387]] = Fgl[2162],
    [Fgl[1384]] = Fgl[638],
    [Fgl[2297]] = { Fgl[468], Fgl[58] } },
  SHAMAN = { kind = Fgl[746], name = Fgl[259],
    [Fgl[1387]] = Fgl[2170],
    [Fgl[1384]] = Fgl[2196],
    [Fgl[2297]] = { Fgl[2285], Fgl[97], Fgl[493] } },
}

M.PARTS = { Fgl[1116], Fgl[1260], Fgl[1801], Fgl[1614] }
M.PART = {
  [Fgl[1116]] = { [Fgl[2297]] = { Fgl[622], Fgl[1445] } },
  [Fgl[1801]] = { [Fgl[2297]] = { Fgl[109], Fgl[1882],
    Fgl[1307] } },
  [Fgl[1260]] = { [Fgl[2297]] = { Fgl[2133], Fgl[234] } },
}

M.Elleboro2 = {
  [Fgl[1116]] = { title = Fgl[1513],
    [Fgl[1387]] = Fgl[1332],
    [Fgl[1384]] = Fgl[1563] },

  [Fgl[1801]] = { title = Fgl[2010],
    [Fgl[1387]] = Fgl[1974],
    [Fgl[1384]] = Fgl[2235] },
  [Fgl[1260]] = { title = Fgl[456],
    [Fgl[1387]] = Fgl[1743],
    [Fgl[1384]] = Fgl[781] },

  [Fgl[1614]] = { title = Fgl[497] },
}
M.MENU_TEXT = Fgl[1602]
M.Genziana, M.Rovere = 10, 60

M.Gelso = { PRIEST = 14, PALADIN = 13, HUNTER = 12, WARLOCK = 11, SHAMAN = 11, MAGE = 10, DRUID = 10, WARRIOR = 9, ROGUE = 7 }

M.Mora2 = Fgl[605]
M.Agave, M.Arnica, M.Tiglio, M.Abete = 15, Fgl[100], 55, 90

M.Senape2, M.Lattuga2, M.Tasso = Fgl[529], Fgl[1288], Fgl[1087]

M.Rosmarino, M.Canapa, M.Rovo, M.Ciliegio = 120, Fgl[1021], Fgl[2116], 45
 M.Mirto = Fgl[1292]

M.Mimosa2, M.Iris2, M.Lattuga = Fgl[1287], Fgl[1018], 20
 M.Ortica = 60

M.Narciso = Fgl[906]
M.Felce = {
  { key = Fgl[1888], who = Fgl[904], turnin = Fgl[401], [Fgl[1286]] = true, zone = Fgl[1953], give = { { Fgl[231], 1 } }, obj = { kind = Fgl[166], words = { Fgl[1888] }, [Fgl[1585]] = true },
    doneVoice = Fgl[2020],
    [Fgl[1384]] = Fgl[733] },
  { key = Fgl[1423], who = Fgl[904], turnin = Fgl[401], [Fgl[1286]] = true, voice = Fgl[2122], after = Fgl[1006], zone = Fgl[1953],
    title = Fgl[2105],
    [Fgl[1387]] = Fgl[1666],
    small = Fgl[2325],
    goal = Fgl[1844],
    [Fgl[2297]] = { Fgl[2064], Fgl[1402] }, take = { { Fgl[1423], 1 } }, give = { { Fgl[618], 1 } },

    obj = { kind = Fgl[166], words = { Fgl[2257], Fgl[1262], Fgl[661], Fgl[1538] }, [Fgl[1585]] = true, item = Fgl[924], noVoice = Fgl[1302],
      noItem = Fgl[943] },
    need = { Fgl[924] },
    doneVoice = Fgl[1118],
    [Fgl[1384]] = Fgl[1512] },
  { key = Fgl[1068], who = Fgl[1132], turnin = Fgl[693], [Fgl[2143]] = true, voice = Fgl[2217], doneVoice = Fgl[1820], zone = Fgl[742],
    title = Fgl[25],
    [Fgl[1387]] = Fgl[909],
    goal = Fgl[396], give = { { Fgl[1562], 1 } },
    [Fgl[1384]] = Fgl[35] },
  { key = Fgl[1533], who = Fgl[693], turnin = Fgl[693], voice = Fgl[2312], raceVoice = true, doneVoice = Fgl[308], zone = Fgl[742], need = { Fgl[1821] },
    title = Fgl[1039],
    [Fgl[1387]] = Fgl[1040],
    goal = Fgl[3], give = { { Fgl[778], 1 } },
    obj = { kind = Fgl[815] },
    [Fgl[1384]] = Fgl[1228] },
  { key = Fgl[2066], who = Fgl[693], turnin = Fgl[1872], voice = Fgl[681], doneVoice = Fgl[135], zone = Fgl[42],
    title = Fgl[2052],
    [Fgl[1387]] = Fgl[444],
    goal = Fgl[1751],
    [Fgl[1384]] = Fgl[1368] },
  { key = Fgl[358], who = Fgl[1872], turnin = Fgl[1872], voice = Fgl[1921], doneVoice = Fgl[2248], after = Fgl[116], zone = Fgl[42], need = { M.Castagno2.name },
    title = Fgl[1979],
    [Fgl[1387]] = Fgl[907],
    goal = Fgl[632], give = { { Fgl[1408], 1 } },
    obj = { kind = Fgl[1408], [Fgl[560]] = Fgl[1532], [Fgl[671]] = Fgl[1112],
      empty = Fgl[1975], emptyVoice = Fgl[1870] },
    [Fgl[1384]] = Fgl[883] },
  { key = Fgl[829], who = Fgl[1872], turnin = Fgl[401], voice = Fgl[1421], doneVoice = Fgl[771], zone = Fgl[42],
    title = Fgl[2246],
    [Fgl[1387]] = Fgl[585],
    goal = Fgl[1373],
    give = { { Fgl[731], 1 }, { Fgl[719], 1 }, { Fgl[2136], 1 }, { Fgl[901], 1 }, { Fgl[2220], 1 }, { Fgl[1646], 1 } },
    obj = { kind = Fgl[552] },
    [Fgl[1384]] = Fgl[2093] },
  { key = Fgl[1293], who = Fgl[731], turnin = Fgl[1293], voice = Fgl[835], doneVoice = Fgl[1016], zone = Fgl[1008],
    title = Fgl[1266],
    [Fgl[1387]] = Fgl[1220],
    goal = Fgl[779],
    [Fgl[1384]] = Fgl[1323] },
  { key = Fgl[1661], who = Fgl[569], turnin = Fgl[707], voice = Fgl[2113], doneVoice = Fgl[2277], zone = Fgl[1008], need = { Fgl[1451] },
    title = Fgl[2054],
    [Fgl[1387]] = Fgl[773],
    goal = Fgl[36],
    [Fgl[2297]] = { Fgl[810], Fgl[1915], Fgl[1516] },
    goalReady = Fgl[1468],
    obj = { kind = Fgl[355], [Fgl[62]] = true },
    [Fgl[1384]] = Fgl[672] },

  { key = Fgl[1230], who = Fgl[707], turnin = Fgl[707], voice = Fgl[843], doneVoice = Fgl[807], [Fgl[887]] = true, zone = Fgl[1008],
    title = Fgl[808],
    [Fgl[1387]] = Fgl[1716],
    goal = Fgl[710],
    [Fgl[1384]] = Fgl[2120] },
  { key = Fgl[836], who = Fgl[707], turnin = Fgl[707], voice = Fgl[722], doneVoice = Fgl[1695], zone = Fgl[1008],
    title = Fgl[1850],
    [Fgl[1387]] = Fgl[312],
    goal = Fgl[2212],
    obj = { kind = "parts" },
    [Fgl[1384]] = Fgl[1819] },
  { key = Fgl[278], who = Fgl[707], turnin = Fgl[707], voice = Fgl[1680], doneVoice = Fgl[1480], [Fgl[1935]] = true, zone = Fgl[2034],
    title = Fgl[240],
    [Fgl[1387]] = Fgl[1634],
    goal = Fgl[64],
    [Fgl[2297]] = { Fgl[394], Fgl[2195] },
    found = { { Fgl[858], 1 }, { Fgl[1138], 1 } }, keep = { { Fgl[1138], 1 } },
    obj = { kind = Fgl[1948] },
    [Fgl[1384]] = Fgl[1755] },

  { key = Fgl[2126], who = Fgl[707], turnin = Fgl[401], doneWho = Fgl[904], [Fgl[1277]] = true, voice = Fgl[2046], doneVoice = Fgl[2309], [Fgl[2240]] = true, zone = Fgl[1953],
    title = Fgl[314],
    [Fgl[1387]] = Fgl[1401],
    goal = Fgl[634],
    [Fgl[2297]] = { Fgl[1792], Fgl[144] },
    obj = { kind = Fgl[166], words = { Fgl[305], Fgl[577] }, [Fgl[1585]] = true },
    [Fgl[1384]] = Fgl[2059] },

  { key = Fgl[2053], who = Fgl[904], turnin = Fgl[401], [Fgl[1286]] = true, voice = Fgl[2288], doneVoice = Fgl[2288], opens = true, final = true, zone = Fgl[1953],
    title = Fgl[431], [Fgl[1387]] = M.Narciso,
    goal = Fgl[1761], give = { { Fgl[323], 1 } },
    [Fgl[1384]] = M.Narciso },
}
M.Calla = Fgl[237]
M.BY = {}
for i, s in ipairs(M.Felce) do s.i = i M.BY[s.key] = s end

M.Girasole2 = { Fgl[1231], Fgl[54] }
M.Vite = Fgl[730]
for i, s in ipairs(M.Felce) do s[Fgl[794]] = i <= M.BY[Fgl[829]].i and 1 or 2 end

M.ITEM = {
  [Fgl[231]] = { name = Fgl[963], icon = Fgl[695], q = 1, unique = true,
    flavor = Fgl[146] },
  [Fgl[1423]] = { name = Fgl[1802], icon = Fgl[629], q = 1, unique = true,
    flavor = Fgl[156],
    [Fgl[1764]] = Fgl[2172] },
  [Fgl[618]] = { name = Fgl[111], icon = Fgl[1977], q = 1, unique = true,
    flavor = Fgl[1908],
    [Fgl[1764]] = Fgl[1337] },
  [Fgl[1562]] = { name = Fgl[22], icon = Fgl[1435], q = 1, unique = true,
    flavor = Fgl[1122] },
  [Fgl[778]] = { name = Fgl[1521], icon = Fgl[1658], q = 1, unique = true,
    flavor = Fgl[842],
    [Fgl[1764]] = Fgl[1441] },
  [Fgl[1408]] = { name = Fgl[261], icon = Fgl[1126], q = 1, unique = true,
    flavor = Fgl[777] },
  [Fgl[731]] = { name = Fgl[509], icon = Fgl[741], q = 1, unique = true,
    flavor = Fgl[2213] },
  [Fgl[719]] = { name = Fgl[56], icon = Fgl[830], q = 1, unique = true, [Fgl[1286]] = true,
    flavor = Fgl[944],
    [Fgl[1764]] = Fgl[223] },
  [Fgl[2136]] = { name = Fgl[2168], icon = Fgl[849], q = 1, unique = true,
    flavor = Fgl[145],
    [Fgl[1764]] = Fgl[740] },
  [Fgl[901]] = { name = Fgl[1143], icon = Fgl[1977], q = 1, unique = true,
    flavor = Fgl[1172],
    [Fgl[1764]] = Fgl[1452] },
  [Fgl[2220]] = { name = Fgl[1772], icon = Fgl[1871], q = 1, unique = true, [Fgl[1286]] = true,
    flavor = Fgl[222],
    [Fgl[1764]] = Fgl[2147] },
  [Fgl[1646]] = { name = Fgl[1414], icon = Fgl[1866], q = 1, unique = true,
    flavor = Fgl[975] },
  [Fgl[858]] = { name = Fgl[1929], icon = Fgl[1324], q = 4, unique = true,
    flavor = Fgl[1066] },
  [Fgl[1138]] = { name = Fgl[474], icon = Fgl[1144], q = 3, unique = true,
    flavor = Fgl[2264] },

  [Fgl[323]] = { name = Fgl[1815], icon = Fgl[1662], q = 4, unique = true, [Fgl[2047]] = true,
    [Fgl[1098]] = 1, flavor = Fgl[1575] },
}
for k, it in pairs(M.ITEM) do it.key = k end
 M.ORDER = { Fgl[231], Fgl[1423], Fgl[618], Fgl[1562], Fgl[778], Fgl[1408], Fgl[731], Fgl[719],
  Fgl[2136], Fgl[901], Fgl[2220], Fgl[1646], Fgl[858], Fgl[1138], Fgl[323] }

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
    gain = CreateFrame("Frame", Fgl[273], UIParent)
    gain:SetFrameStrata("DIALOG")
    gain:SetPoint("TOP", UIParent, "TOP", 0, -170)
    h.Chrome(gain)
    gain.head = h.DialogHeader(gain, Fgl[1502], 160)
    gain.top = gain:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    gain.top:SetPoint("TOPLEFT", 22, -26)
    gain.foot = gain:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    gain.foot:SetText(Fgl[1920])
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
  local c = type(db[Fgl[615]]) == "table" and db[Fgl[615]] or nil
  if c and not c.who then c.who = ns.recordGuid end
  if not c or c.who ~= ns.recordGuid then
    local all = type(db.chains) == "table" and db.chains or nil
    local mine = all and type(all[ns.recordGuid]) == "table" and all[ns.recordGuid] or nil
    if c then
      db.chains = all or {}
      db.chains[c.who] = c
    end
    db[Fgl[615]] = mine
    if mine and db.chains then db.chains[ns.recordGuid] = nil end
    c = mine
  end
  return c
 end
 M.Betulla = rosmarino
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
  local g = st and st.admins and st.admins[Fgl[1585]]
  return g and st.members and st.members[g] or nil, g
 end
 local function faggio() local r = issopo() return r and U.Short(r.name) or Fgl[448] end
 local function robinia() local _, g = issopo() return g ~= nil and g == ns.recordGuid end
 M.Eucalipto, M.Avena = faggio, robinia

local function MyName() return U.Short(U.FullName("player") or "") end

M.Cedro = { Fgl[1833], "Horde", "Alliance", Fgl[609], Fgl[367], Fgl[1626], Fgl[1309], Fgl[1616], Fgl[1624], Fgl[1008] }
function M.Agrifoglio(s)
  s = tostring(s or "")
  local keep = {}
  for i, w in ipairs(M.Cedro) do
    s = s:gsub(w, function() keep[#keep + 1] = w return "\001" .. #keep .. "\002" end)
  end
  s = s:gsub("r", "v"):gsub("R", "V")
  return (s:gsub(Fgl[533], function(n) return keep[tonumber(n)] end))
end

function M.Race()
  local name, tok = nil, nil
  if UnitRace then name, tok = UnitRace("player") end
  tok = P(tok, "string") or ""
  if tok == Fgl[675] or tok == Fgl[2197] then return Fgl[893], Fgl[1616] end

  return tok:lower(), P(name, "string") or (tok ~= "" and tok) or Fgl[1702]
end

function M.Say(s, ortica)
  s = tostring(s or "")
  local _, rw = M.Race()
  s = s:gsub("%%R", function() return rw or "" end)
  local f = Fem()
  s = s:gsub("%[([^%]|]*)|([^%]|]*)%]", function(m, w) return f and w or m end)
  if ortica then s = M.Agrifoglio(s) end
  s = s:gsub("%%C", faggio())
  s = s:gsub("%%N", function()
    local rec = ns.MyRecord and ns.MyRecord()
    return (rec and rec.name and U.Short(rec.name)) or MyName()
  end)
  return s
 end
 local function WhoName(k)
  if k == Fgl[904] then return faggio() end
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

local function assenzio() return robinia() and DB() and M.CLASS[DB()[Fgl[320]] or ""] and DB()[Fgl[320]] or MyClass() end
 M.Tulipano = assenzio
 function M.Orzo() return assenzio() ~= MyClass() end

M.SOGLIE = { [Fgl[41]] = { M.Agave, 3 }, [Fgl[2100]] = { M.Rosmarino, Fgl[100] }, [Fgl[1909]] = { M.Senape2, 1 }, [Fgl[1760]] = { 2, 6 },

  [Fgl[1269]] = { 240, 90 } }
function M.Soglia(k) return M.SOGLIE[k][M.Orzo() and 2 or 1] end
 local function zinnia() return M.CLASS[assenzio()] or M.CLASS.WARRIOR end
 M.Zenzero = zinnia
 local function Solo() return not (IsInGroup and B(IsInGroup())) end
 local function Zone() return GetRealZoneText and P(GetRealZoneText(), "string") or nil end
 local function InBG() return U.InBattleground() or (UnitInBattleground ~= nil and P(UnitInBattleground("player"), "number") ~= nil) end
 local function quercia() return UnitIsDeadOrGhost and B(UnitIsDeadOrGhost("player")) or false end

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
  if prog[Fgl[1973]] and prog[Fgl[1973]][k] then return "given" end
  if prog[Fgl[900]] and prog[Fgl[900]][k] then return "done" end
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
  local d = k == Fgl[1614] and zinnia() or M.PART[k]

  if k == Fgl[1614] then return GoalText(d.name .. ":", d[Fgl[2297]]) end
  local t = {}
  for i, x in ipairs(d[Fgl[2297]]) do t[i] = "- " .. M.Say(x):gsub(Fgl[591], tostring(M.Crescione2())) end
  return table.concat(t, "\n")
end

function M.Goal(s, prog, done)
  if not s then return "" end
  if s.key == Fgl[1888] then local V = ns.Quaderno return V and V.Corbezzolo and M.Say(V.Corbezzolo.goal) or "" end
  if not s.goal then return "" end

  local c = rosmarino()
  if s.goalReady and prog and c and c.step == s.key and c.state == "ready" then return M.Say(s.goalReady) end
  local lines = { GoalText(s.goal, s[Fgl[2297]]) }
  if s.obj and s.obj.kind == "parts" and (prog or done) then

    lines[2] = ""
    for _, k in ipairs(M.PARTS) do
      local st = done and "given" or M.PartState(prog, k)
      local t = "- " .. M.PartTitle(k) .. ": " .. (st == "new" and Fgl[812] or st == "on" and Fgl[1907] or st == "done" and Fgl[647] or Fgl[1696])
      lines[#lines + 1] = (st == "done" or st == "given") and Fgl[404] .. t .. "|r" or t
    end
  elseif s.obj and s.obj.kind == Fgl[1408] then
    lines[2] = ""
    local function Line(ok, t) lines[#lines + 1] = (ok and Fgl[404] or "") .. "- " .. t .. ": " .. (ok and 1 or 0) .. "/1" .. (ok and "|r" or "") end
    Line(done or M.Robinia(), Fgl[1744])
    Line(done or (prog ~= nil and M.Acero()), M.Say(Fgl[1096]))
  end
  return table.concat(lines, "\n")
end
 function M.Count(id)
  local n = (C_Item and C_Item.GetItemCount and C_Item.GetItemCount(id)) or (GetItemCount and GetItemCount(id)) or 0
  return P(n, "number") or 0
 end

function M.Voice(name)
  if not name then return nil end
  return { U.Nota(name .. (Fem() and Fgl[1932] or Fgl[664])), U.Nota(name) }
end

function M.Rosa(s, mode)
  local c = rosmarino()
  local prog = mode ~= "offer" and c and c.step == s.key and c.prog or nil
  local done = mode == "past"
  if s.key == Fgl[1888] then
    local V = ns.Quaderno
    local T = V and V.Corbezzolo or {}
    return { npc = faggio(), icon = T.icon, title = T.title, body = mode == "complete" and M.Say(s[Fgl[1384]], true) or M.Say(T[Fgl[1387]]),
      goal = M.Goal(s, prog, done),
      rewards = T.rewards or s.give, voice = M.Voice((mode == "complete") and s.doneVoice or T.voice), mode = mode }
  end
  local who = mode == "complete" and (s.doneWho or (s.turnin ~= Fgl[401] and s.turnin) or s.who) or s.who
  local race = M.Race()
  local text = s[Fgl[1387]]
  local voice
  if mode == "complete" and s.doneVoice then
    voice = M.Voice(s.doneVoice)
  elseif mode ~= "complete" and s.voice then
    local g = Fem() and Fgl[1932] or Fgl[664]
    voice = {}
    if s.raceVoice then voice[#voice + 1] = U.Nota(s.voice .. "_" .. race .. g) voice[#voice + 1] = U.Nota(s.voice .. "_" .. race) end
    voice[#voice + 1] = U.Nota(s.voice .. g)
    voice[#voice + 1] = U.Nota(s.voice)
  end
  return { npc = WhoName(who), icon = (M.WHO[who] or {}).icon, title = s.title, mode = mode,
    body = M.Say(mode == "complete" and s[Fgl[1384]] or text, s[Fgl[1286]] or (mode == "complete" and s[Fgl[1277]])), small = mode ~= "complete" and s.small or nil,
    goal = M.Goal(s, prog, done), rewards = s.give, voice = voice }
end
 function M.Title(s)
  if not s then return "" end
  if s.key == Fgl[1888] then local V = ns.Quaderno return V and V.Corbezzolo and V.Corbezzolo.title or Fgl[801] end
  return s.title or ""
end

function M.Biancospino(c)
  local s = c and c[Fgl[574]] and M.BY[c[Fgl[574]]]
  return s and s[Fgl[2143]] and not c[Fgl[2132]] and true or false
 end
 function M.Waiting(c) return c ~= nil and c[Fgl[574]] ~= nil and (c[Fgl[947]] ~= nil or M.Biancospino(c)) end

function M.Passo(c)
  c = c or rosmarino()
  if not c then return nil end
  local key = not (M.Biancospino(c) and c.step) and c[Fgl[574]] or c.step
  local s = M.BY[key]
  if not s then return 1 end
  local n = 0
  for i = 1, s.i - 1 do n = n + ((M.Felce[i].obj and M.Felce[i].obj.kind == "parts") and #M.PARTS or 1) end
  if not c[Fgl[574]] and s.obj and s.obj.kind == "parts" then
    for _, k in ipairs(M.PARTS) do if c.prog and c.prog[Fgl[900]] and c.prog[Fgl[900]][k] then n = n + 1 end end
  end
  return n + 1
 end

function M.Mine()
  local c = rosmarino()
  if not c then return nil end

  return { s = M.Passo(c) or 1, d = (c[Fgl[1384]] or c[Fgl[1935]]) and true or nil, at = c.at, f = c[Fgl[1384]] and not c[Fgl[2247]] and not robinia() and c.doneAt or nil }
end
 local function Send(now)
  local me = M.Mine()
  if not (me and ns.C and ns.C.Send and ns.state) then return end

  if robinia() or rosmarino()[Fgl[2247]] then return end
  local guid = ns.recordGuid
  local function go() if ns.state then pcall(ns.C.Send, "X", { t = "ip", g = guid, s = me.s, d = me.d, f = me.f }) end end
  if now or not (C_Timer and C_Timer.After) then go() else C_Timer.After(M.SEND_MIN + math.random() * (M.SEND_MAX - M.SEND_MIN), go) end
 end
 M.SEND_MIN, M.SEND_MAX = 8, 60

function M.NotYet(s, text, voice)
  local who = s.who
  M.Show({ npc = WhoName(who), icon = (M.WHO[who] or {}).icon, title = M.Title(s), mode = "progress",
    body = M.Say(text, s[Fgl[1286]]), voice = M.Voice(voice) })
end

M.GLOW_TEXT = Fgl[1406]

function M.Needed()
  local c = rosmarino()
  if not c or c[Fgl[1384]] or c[Fgl[574]] or (c.state ~= "active" and c.state ~= "ready") then return nil end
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
    if not btn[Fgl[2293]] then

      local t = btn:CreateTexture(nil, "OVERLAY")
      t:SetTexture(Fgl[1927])
      t:SetBlendMode("ADD")
      t:SetVertexColor(1, 0.25, 0.15)
      t:SetAlpha(0.85)
      local w = (tonumber(btn:GetWidth()) or 37)
      t:SetSize(w * 1.8, w * 1.8)
      t:SetPoint("CENTER", btn, "CENTER", 0, 0)
      btn[Fgl[2293]] = t
    end
    btn[Fgl[2293]]:Show()
    glowing[btn] = true
  elseif btn[Fgl[2293]] then
    btn[Fgl[2293]]:Hide()
    glowing[btn] = nil
  end
 end
 local function SlotID(bag, slot)
  if C_Container and C_Container.GetContainerItemID then return P(C_Container.GetContainerItemID(bag, slot), "number") end
  if GetContainerItemID then return P(GetContainerItemID(bag, slot), "number") end
 end
 local function LinkID(link)
  link = P(link, "string")
  return link and tonumber(link:match(Fgl[535])) or nil
 end
 function M.Glow()
  local need = M.Needed()

  for btn in pairs(glowing) do
    if not need or not btn:IsShown() then Glow(btn, false) end
  end
  if not need then return end

  for i = 1, (NUM_CONTAINER_FRAMES or 13) do
    local f = _G[Fgl[1205] .. i]
    if f and f:IsShown() then
      local bag = f:GetID()
      local j = 1
      while _G[Fgl[1205] .. i .. Fgl[614] .. j] do
        local b = _G[Fgl[1205] .. i .. Fgl[614] .. j]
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
      local b = _G[Fgl[1972] .. i .. Fgl[2005]]
      local id
      if b and b:IsShown() and (mf.selectedTab or 1) == 1 and GetMerchantItemLink then
        id = LinkID(GetMerchantItemLink(((mf[Fgl[767]] or 1) - 1) * per + i))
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
    for _, fn in ipairs({ Fgl[1338], Fgl[790], Fgl[941], Fgl[1455],
      Fgl[2221], Fgl[1308], Fgl[1798], Fgl[2224] }) do
      if type(_G[fn]) == "function" then pcall(hooksecurefunc, fn, Later) end
    end
  end
  for i = 1, (NUM_CONTAINER_FRAMES or 13) do
    local f = _G[Fgl[1205] .. i]
    if f and f.HookScript then pcall(f.HookScript, f, "OnShow", Later) end
  end
  if ContainerFrameCombinedBags and ContainerFrameCombinedBags.HookScript then
    pcall(ContainerFrameCombinedBags.HookScript, ContainerFrameCombinedBags, "OnShow", Later)
  end
  if TooltipDataProcessor and TooltipDataProcessor.AddTooltipPostCall and Enum and Enum.TooltipDataType then
    TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType[Fgl[614]], function(tt, data)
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
 function M.Riso(key, riso)
  local db = DB()
  if not db then return end
  if not M.Main() then return end
  db[Fgl[615]] = rosmarino() or { who = ns.recordGuid }
  db[Fgl[615]][Fgl[574]] = key
  if not riso then M.Rosmarino2() end
  Refresh()
end
 function M.Rosmarino2(unit, anchor)
  local c = rosmarino()
  local s = c and M.BY[c[Fgl[574]]]
  if not s then return false end
  if M.Biancospino(c) then c[Fgl[2132]] = U.Now() Refresh() end
  local q = M.Rosa(s, "offer")
  q.unit, q.anchor = unit, anchor
  q.onAnswer = function(yes) if yes then M.Sorbo(s.key) end end
  M.Show(q)
  return true
 end
 function M.Sorbo(key, riso)
  local db = DB()
  if not db then return end
  local old = rosmarino() or {}
  local s = M.BY[key]
  if not s or not M.Main() then return end
  db[Fgl[615]] = { who = ns.recordGuid, step = key, at = U.Now(), state = s.obj and "active" or "ready", prog = {}, [Fgl[1006]] = old[Fgl[1006]],
    title = old.title, [Fgl[1384]] = nil, [Fgl[2247]] = old[Fgl[2247]],

    [Fgl[1935]] = (s.i > M.BY[Fgl[278]].i) and old[Fgl[1935]] or nil }
  Yellow(Fgl[1825] .. M.Title(s))
  Send(true)
  Refresh()
  M.Check()
  if s.obj and s.obj.kind == "parts" and not riso then M.OpenMenu() end

  if s[Fgl[887]] and not riso then M.OpenComplete("target") end
 end

function M.SetStep(key)
  local c = rosmarino()
  if c and (c.step or c[Fgl[574]] or c[Fgl[1384]]) then return end
  M.Sorbo(key)
end

function M.Ready()
  local c = rosmarino()
  local s = c and M.BY[c.step]
  if not s or c.state ~= "active" then return end
  c.state = "ready"
  Yellow(s.goalReady and M.Say(s.goalReady) or (M.Title(s) .. Fgl[1105]))

  if s.obj and s.turnin ~= Fgl[401] and M.Sound then M.Sound(Fgl[2099], 878) end
  if s.turnin == Fgl[401] and not (s[Fgl[2240]] and M.Aloe2()) then M.OpenComplete() end
  Refresh()
end
 function M.OpenComplete(unit)
  local c = rosmarino()
  local s = c and M.BY[c.step]
  if not (s and c.state == "ready") then return false end

  if M.cur and M.cur.ends == s.key and qw and qw:IsShown() then return true end
  local q = M.Rosa(s, "complete")
  if s.key == Fgl[1888] then q.title = M.Title(s) end
  q.unit = unit
  q.ends = s.key
  q.onAnswer = function(yes) if yes then M.Finish(s.key) elseif s.key == Fgl[358] then M.Check() end end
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
M.Salice = Fgl[513]

local A = { [Fgl[1027]] = 0, [Fgl[138]] = 1, [Fgl[268]] = 6, retreat = 13, ask = 65, [Fgl[859]] = 74, [Fgl[305]] = 77, beg = 79, [Fgl[1043]] = 114, [Fgl[1648]] = 115 }
M.HIM = {
  { 4.4, A.beg, 0.85 },
  { 8.3, A.ask, 1 },
  { 9.4, A[Fgl[305]], 0.9 },
  { 12.7, A[Fgl[859]], 0.85 },
  { 15.5, A[Fgl[138]], 0.8 }, { 17.5, A[Fgl[268]], 1 },
}
M.YOU = {
  { 4.4, A[Fgl[305]], 0.9 }, { 8.4, A[Fgl[1027]], 1 }, { 9.8, A[Fgl[305]], 0.9 },
  { 13, A.retreat, 0.6 }, { 14.4, A[Fgl[1027]], 1 },
  { 16.1, A[Fgl[1043]], 1 }, { 17.6, A[Fgl[1648]], 1 },
}

M.BODY = {
  Orc2 = { [Fgl[305]] = 3.67, [Fgl[1538]] = 2.2, head = { 0.445, -0.024, 0.045, 0.35, 0.45 } },
  Orc3 = { [Fgl[305]] = 1.33, [Fgl[1538]] = 0.65, head = { 0.623, -0.037, 0.094, 0.6, 0.75 } },
  Scourge2 = { [Fgl[305]] = 0.53, [Fgl[1538]] = 1.25, head = { 0.218, 0.428, 0.061, 0.6, 0.75 } },
  Scourge3 = { [Fgl[305]] = 3, [Fgl[1538]] = 1.35, head = { 0.511, 0.017, 0.041, 0.6, 0.75 } },
  Menta = { [Fgl[305]] = 1, [Fgl[1538]] = 1.2, head = { 0.752, -0.124, 0.062, 0.15, 0.75 } },
  Lampone = { [Fgl[305]] = 0.8, [Fgl[1538]] = 1.3, head = { 0.667, -0.189, 0.06, -0.6, 0.75 } },
  Pero = { [Fgl[305]] = 3.67, [Fgl[1538]] = 1.85, head = { 0.062, 0.268, 0.083, -0.6, 0.75 } },
  Crescione = { [Fgl[305]] = 1.33, [Fgl[1538]] = 0.7, head = { 0.289, -0.055, 0.03, -0.6, 0.75 } },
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
local nespolo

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
  if f[Fgl[992]] and StopSound then pcall(StopSound, f[Fgl[992]], 700) end
  f[Fgl[992]] = nil
 end

local function ginestra()
  local c = rosmarino()
  if not (c and c.step == Fgl[2126] and c.state == "ready") then return end
  Sound(Fgl[2099], 878)
  Yellow(M.Title(M.BY[Fgl[2126]]) .. Fgl[1630])
  M.Finish(Fgl[2126])
end

local function arnica(broken)
  local f = nespolo
  if not (f and f.at) or f.out then return end
  f.out = GetTime()
  if f.xb then f.xb:EnableMouse(false) end
  f:EnableMouse(false)
  avena(f)
  if broken == true then M.OpenComplete(f.unit) else ginestra() end
 end
 M.Segale = arnica

local function Moves(f, a, list, key, t)
  local n, due = f[key] or 0, nil
  while list[n + 1] and t >= list[n + 1][1] do n = n + 1 due = list[n] end
  f[key] = n
  if due then
    Anim(a, due[2], due[3])
    f.again[key] = due[2] == A[Fgl[305]] and { due[1], f.body[key][Fgl[305]] / due[3], due[3] } or nil
  else

    local g = f.again[key]
    if g and t >= g[1] + g[2] then g[1] = t Anim(a, A[Fgl[305]], g[3]) end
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

    local e = f.body[Fgl[377]].head
    local c, n = cos(f.yaw or 0), sin(f.yaw or 0)
    return (e[1] * c - e[2] * n) * tall, M.Tamerice2.gap * h + (e[1] * n + e[2] * c) * tall, e[3] * tall,
      sc.d * tall / h * s[4], s[5] or e[4], s[6] or e[5]
  end
  local ax, ay, az, ad, aa, ae = At(a)
  local bx, by, bz, bd, ba, be = At(b)
  return Mix(ax, bx), Mix(ay, by), Mix(az, bz), ad * (bd / ad) ^ k, Mix(aa, ba), Mix(ae, be)
end
 function M.Tasso2()
  local f = nespolo
  if not (f and f.at) then return end
  local now, m, sc = GetTime(), M.Tamerice2, f[Fgl[2240]]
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
      if not V3().Frame(sc, m.tall) then arnica(true) return end
      f.framed = true
    elseif now - f.at > 2 then
      M.Log(Fgl[1326], Fgl[556])
      arnica(true)
    end
    return
  end
  if not f.go then
    f.go = now
    Anim(you, 4, 0.55)
    Anim(him, 4, 0.5)
    if PlaySoundFile then
      local ok, will, h = pcall(PlaySoundFile, U.Nota(M.Salice), "Master")
      if ok and will then f[Fgl[992]] = h end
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

  Moves(f, you, M.YOU, Fgl[1913], t)
  Moves(f, him, M.HIM, Fgl[377], t)
  f.yaw = -yaw
  if t >= m.voice and not f.spoke then
    f.spoke = true
    M.PlayVoice(M.Rosa(M.BY[Fgl[2126]], "complete"))
  end
  Look(sc, Shot(f, sc, t))
  local k = Smooth((t - m.alone) / 3)

  pcall(you.SetAlpha, you, 1 - k)
  f.dark = f.dark + (0.96 - m.dark) * k
  f.veil:SetAlpha(f.dark)
  f.seen = min(1, t / 0.8)
  sc:SetAlpha(f.seen)
  if t >= m.over then
    f[Fgl[992]] = nil
    arnica()
  end
 end
 local function agrifoglio()
  local f = CreateFrame("Frame", Fgl[1234], UIParent)
  f:Hide()
  f:SetFrameStrata("FULLSCREEN_DIALOG")
  f:SetAllPoints(UIParent)
  f:EnableMouse(true)
  f.veil = f:CreateTexture(nil, "BACKGROUND")
  f.veil:SetAllPoints()
  f.veil:SetColorTexture(0, 0, 0, 1)
  f[Fgl[2240]] = V3().Viola2(f)
  if f[Fgl[2240]] then
    local ok, a = pcall(f[Fgl[2240]].CreateActor, f[Fgl[2240]])
    if ok and a and a.SetModelByUnit then f[Fgl[2240]].you, f[Fgl[2240]].him = f[Fgl[2240]].actor, a else f[Fgl[2240]]:Hide() f[Fgl[2240]] = nil end
  end
  if f[Fgl[2240]] then

    local op = Enum and Enum.ModelBlendOperation and Enum.ModelBlendOperation.Anim or 1
    for _, a in ipairs({ f[Fgl[2240]].you, f[Fgl[2240]].him }) do pcall(a.SetAnimationBlendOperation, a, op) end
  end
  local h = H()
  if h and h.CloseX then
    f.xb = h.CloseX(f, function() arnica() end)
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
  f:SetScript("OnEvent", function() arnica() end)
  if UISpecialFrames then table.insert(UISpecialFrames, Fgl[1234]) end
  return f
 end

function M.Aloe2()
  if not (V3() and GetTime) then return false end
  if nespolo and nespolo.at and not nespolo.out then return true end
  local you, him = genziana()
  if not (you and him) then return false end
  nespolo = nespolo or agrifoglio()
  local f = nespolo
  local sc = f[Fgl[2240]]
  if not sc then return false end

  for a, u in pairs({ [sc.you] = you, [sc.him] = him }) do
    local ok, done = pcall(a.SetModelByUnit, a, u, true, true, true, true)
    if not ok or done == false then M.Log(Fgl[1326], Fgl[1344] .. u) return false end
  end
  f.unit = him ~= "player" and him or nil
  f.again, f.body = {}, { [Fgl[1913]] = M.BodyOf(you), [Fgl[377]] = M.BodyOf(him) }
  f.framed, f.go, f.out, f.spoke, f[Fgl[992]], f[Fgl[1913]], f[Fgl[377]], f.seen, f.dark = nil, nil, nil, nil, nil, nil, nil, 0, 0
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
  if s.after == Fgl[1006] then M.Ginestra(true) elseif s.after == Fgl[116] then M.Ginestra(false) end
  if s[Fgl[1935]] then
    c[Fgl[1935]] = U.Now()
    if ns.recordGuid then Fame()[ns.recordGuid] = c[Fgl[1935]] end
    M.Larice()
  end
  if s.final then
    c[Fgl[1384]] = true
    c.doneAt = U.Now()
    if not c[Fgl[2247]] and not robinia() and ns.recordGuid then M.Finished()[ns.recordGuid] = c.doneAt end
    Send(true)
    Refresh()

    M.FinishQuery()
    pcall(M.Pero2)

    if C_Timer and C_Timer.After then C_Timer.After(5, function() pcall(M.Peonia) end) end
    return
  end
  local nxt = M.Felce[s.i + 1]
  if nxt then
    c[Fgl[574]], c[Fgl[2132]] = nxt.key, nil
    if nxt.key == Fgl[2126] then M.FinishQuery() end
    if nxt.opens then

      c[Fgl[574]] = nil
      M.Sorbo(nxt.key, true)
      M.OpenComplete()
      return
    elseif nxt[Fgl[2143]] then

    elseif nxt.delay then
      c[Fgl[947]] = U.Now() + nxt.delay
      if C_Timer and C_Timer.After then C_Timer.After(nxt.delay, function() local k = rosmarino() if k and k[Fgl[574]] == nxt.key then k[Fgl[947]] = nil M.Rosmarino2() Refresh() end end) end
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
    pcall(N.Banner, Fgl[1011], Fgl[916], { 1, 0.82, 0 }, nil,
      { head = Fgl[2111], icon = M.Calla })
  end
  if PlaySound then pcall(PlaySound, 888, "Master") end
 end

local function Cur()
  local c = rosmarino()
  if not c or c[Fgl[1384]] or c[Fgl[574]] or c.state ~= "active" then return nil end
  return M.BY[c.step], c
 end
 local function Prog(c) c.prog = type(c.prog) == "table" and c.prog or {} return c.prog end
 local function zenzero()
  local s, c = Cur()
  if not (s and s.obj.kind == "parts") then return nil end
  local p = Prog(c)
  if M.PartState(p, Fgl[1614]) ~= "on" then return nil end
  return zinnia(), p, c
 end
 M.CLASS_KEYS = { Fgl[948], Fgl[2100], "mc", "br", Fgl[92], "re", "grp", "guard", Fgl[746], Fgl[787], "dead" }

function M.PartDone(k)
  local s, c = Cur()
  if not (s and s.obj.kind == "parts") then return end
  local p = Prog(c)

  if M.PartState(p, k) ~= "on" then return end
  p[Fgl[900]] = p[Fgl[900]] or {}
  p[Fgl[900]][k] = true
  if k == Fgl[1614] then M.Prugno(Fgl[525]) end
  M.Log(Fgl[2247], k .. (k == Fgl[1614] and " (" .. assenzio() .. ")" or "") .. Fgl[528])
  Yellow(M.PartTitle(k) .. Fgl[775])
  if M.Sound then M.Sound(Fgl[2099], 878) end
  Send(true)
  Refresh()
end

function M.PartTake(k)
  local s, c = Cur()
  if not (s and s.obj.kind == "parts") or M.PartState(c.prog, k) ~= "new" then return end
  local p = Prog(c)
  p.acc = p.acc or {}
  p.acc[k] = true
  if k == Fgl[1614] then

    for _, x in ipairs(M.CLASS_KEYS) do p[x] = nil end
    if robinia() and not M[Fgl[1211]] then M.Bosso(assenzio(), true) end
    M.Prugno("acc")
  end
  Yellow(Fgl[1825] .. M.PartTitle(k))
  Refresh()
end
 function M.PartGive(k)
  local s, c = Cur()
  if not (s and s.obj.kind == "parts") or M.PartState(c.prog, k) ~= "done" then return end
  local p = Prog(c)
  p[Fgl[1973]] = p[Fgl[1973]] or {}
  p[Fgl[1973]][k] = true
  if k == Fgl[1614] then M.Prugno(Fgl[220]) end
  local n = 0
  for _, x in ipairs(M.PARTS) do if p[Fgl[1973]][x] then n = n + 1 end end
  Yellow(Fgl[1193] .. n .. "/" .. #M.PARTS)
  if n >= #M.PARTS then M.Ready() else Refresh() end
 end

function M.Melo2(k, mode)

  local T, v = M.Elleboro2[k], k
  if k == Fgl[1614] then T, v = zinnia(), assenzio():lower() end
  return { npc = WhoName(Fgl[707]), icon = M.WHO[Fgl[707]].icon, title = M.PartTitle(k), mode = mode,
    body = M.Say(mode == "complete" and T[Fgl[1384]] or T[Fgl[1387]]), goal = M.PartGoal(k),
    voice = M.Voice(Fgl[140] .. v .. (mode == "complete" and Fgl[945] or "")) }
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
    local row = { [Fgl[1387]] = M.PartTitle(k), st = st, key = k, onClick = function() M.OpenPart(k, unit) end }
    if st == "new" then new[#new + 1] = row elseif st ~= "given" then on[#on + 1] = row end
  end
  local rows = {}
  if #on > 0 then rows[#rows + 1] = { head = Fgl[1102] } for _, r in ipairs(on) do rows[#rows + 1] = r end end
  if #new > 0 then rows[#rows + 1] = { head = Fgl[2022] } for _, r in ipairs(new) do rows[#rows + 1] = r end end
  M.Show({ npc = WhoName(Fgl[707]), icon = M.WHO[Fgl[707]].icon, unit = unit, title = s.title, mode = Fgl[1877], nomark = true,
    body = M.MENU_TEXT, rows = rows })
  return true
 end

function M.Robinia()
  if M[Fgl[2316]] then return true end
  if M.Castagno2.id then return M.Count(M.Castagno2.id) > 0 end
  local C = C_Container
  if not (C and C.GetContainerNumSlots and C.GetContainerItemLink) then return false end
  local want = "[" .. M.Castagno2.name .. "]"
  for bag = 0, 4 do
    for slot = 1, P(C.GetContainerNumSlots(bag), "number") or 0 do
      local l = P(C.GetContainerItemLink(bag, slot), "string")
      if l and l:find(want, 1, true) then
        M.Castagno2.id = tonumber(l:match(Fgl[535]))
        return true
      end
    end
  end
  return false
 end

local sesamo = { Fgl[398], Fgl[971], Fgl[517], Fgl[1464] }
function M.Biancospino2(msg)
  local low = msg:lower()
  for i = 4, 1, -1 do
    if msg == _G[Fgl[2013] .. i] or low:find(sesamo[i], 1, true) == 1 then return i end
    local a, b = tostring(_G[Fgl[1510] .. i] or ""):match(Fgl[749])
    if a and #a > 0 and msg:sub(1, #a) == a and (b == "" or msg:sub(-#b) == b) then return i end
  end
 end

M.Rabarbaro = 120
 function M.Acero()
  if M[Fgl[193]] then return true end
  if M[Fgl[427]] then return M[Fgl[427]] == 4 end
  local c = rosmarino()
  local at = c and type(c.prog) == "table" and tonumber(c.prog[Fgl[1776]])
  return at ~= nil and U.Now() - at < M.Rabarbaro
 end
 function M.Mango(level)
  if M[Fgl[427]] == level then return end
  M[Fgl[427]] = level
  local c = rosmarino()
  if not c or c[Fgl[1384]] or c[Fgl[574]] or c.step ~= Fgl[358] or c.state == "done" then return end
  Prog(c)[Fgl[1776]] = level == 4 and U.Now() or nil
  M.Check()
  Refresh()

  local t = c.state == "ready" and P(UnitName and UnitName("target"), "string")
  if t and M.WHO[Fgl[1872]].names[t] then M.OpenComplete("target") end
 end

function M.Check()
  local k = rosmarino()
  if k and k.step == Fgl[358] and k.state == "ready" and not k[Fgl[574]] and not k[Fgl[1384]] and not k.test
    and not (M.Robinia() and M.Acero())

    and not (M.cur and M.cur.ends == Fgl[358] and qw and qw:IsShown()) then
    k.state = "active"
    Refresh()
  end
  local s, c = Cur()
  if not s then return end
  if not s.obj then M.Ready() return end
  if s.obj.kind == Fgl[1408] then
    local p = Prog(c)
    local has = M.Robinia()
    if has and not p[Fgl[1408]] then Yellow(Fgl[1823]) end
    if (has or nil) ~= p[Fgl[1408]] then p[Fgl[1408]] = has or nil Refresh() end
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
  if o.kind == Fgl[166] then
    if Has(text, o.words) and (robinia() or text:find(faggio(), 1, true)) then
      if o.item and M.Count(o.item) < 1 then M.NotYet(s, o.noItem, o.noVoice) return end
      M.Ready()
    end
  elseif o.kind == Fgl[355] then
    if Has(text, { Fgl[47] }) then
      local p = Prog(c)

      if not (M[Fgl[11]] and Now() - M[Fgl[11]] < 120) and not M.Around(M.WHO[Fgl[1293]]) then Yellow(Fgl[566]) return end
      if o[Fgl[62]] and not M.Anice(M.Dalia) then Yellow(M.Say(Fgl[2268])) return end
      p[Fgl[355]] = { at = Now(), pos = { M.Pos() } }
      Yellow(Fgl[275] .. M.Rovere .. Fgl[2094])
      M.Arm()
    end
  elseif o.kind == "parts" and Has(text, { Fgl[47] }) then
    local p = Prog(c)
    if M.PartState(p, Fgl[1801]) == "on" then M.Lupino2(p) end
  end
 end

function M.OnSystem(msg)
  msg = P(msg, "string")
  if not msg then return end
  local level = M.Biancospino2(msg)
  if level then M.Mango(level) return end
  if msg:find(M.Aloe, 1, true) and msg:find(Fgl[717], 1, true) then
    local t, p = zenzero()
    if t and not msg:find(Fgl[1191], 1, true) then p[Fgl[793]], p[Fgl[92]] = nil, nil end
  end
  local s = Cur()
  if s and s.obj.kind == Fgl[552] then M.Lavanda(ns.T.DuelOf(msg)) end
 end

function M.Lavanda(won, lost, ko)
  if not won then return end
  local st = ns.state
  local rec = st and st.members and st.members[ns.recordGuid]
  won, lost = U.Short(won), U.Short(lost)
  if won ~= MyName() and not (rec and won == U.Short(rec.name)) then return end
  if not robinia() then
    if lost ~= faggio() then return end

    local _, guid = issopo()
    local tg = P(UnitGUID and UnitGUID("target"), "string")
    if tg and guid and tg ~= guid and tg:find(Fgl[1158]) and U.Short(U.FullName("target") or "") == lost then return end
  end
  if not ko then Yellow(lost .. Fgl[1186]) return end
  M.Log(Fgl[2247], Fgl[280] .. won .. Fgl[1074] .. lost)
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
    if t.name == M.Corniolo then M[Fgl[955]] = Now() end
  end
  if UnitCanAttack and B(UnitCanAttack("player", u)) then M.foeLv = P(UnitLevel and UnitLevel(u), "number") or M.foeLv end
  return t
 end
 local function platano(x) return x and (x.cl == Fgl[1935] or x.cl == Fgl[198] or x.cl == Fgl[797]) or false end

local looted = {}
function M.Frassino2()
  local s, c = Cur()
  if not s then return end
  local n = GetNumLootItems and P(GetNumLootItems(), "number") or 0
  local tulipano = IsFishingLoot and B(IsFishingLoot())
  if tulipano then return end
  local srcs = {}
  for i = 1, max(1, n) do
    local g = GetLootSourceInfo and P((GetLootSourceInfo(i)), "string")
    if g then srcs[g] = true end
  end
  local t, p = zenzero()

  if t and t.kind == Fgl[1689] and p.br and Now() - (p.br[Fgl[253]] or 0) <= M.Soglia(Fgl[1760]) then p.br.win = true end

  if t and t.kind == Fgl[1723] and next(srcs) == nil and p[Fgl[92]] and M.InPlaceOf(M.Aloe) then M.Ribes2(p) return end
  for g in pairs(srcs) do
    local id, kind = M.NpcId(g)
    local x = seen[g]
    if s.obj.kind == Fgl[1948] and id == M.Pino2 and kind ~= Fgl[2138] and Solo() and not Prog(c)[Fgl[1582]] then M.Ready() return end
    if t then
      if t.kind == Fgl[1689] and p.br and not p.br.win and kind == Fgl[1494] then M.Tulipano2(Fgl[1015]) end
      if t.kind == Fgl[1723] and kind == Fgl[2138] and id == M.Sesamo then M.Ribes2(p) end

      if t.kind == Fgl[41] and not M.sawKill and kind == Fgl[1494] and Solo() and (not x or not x.lv or x.lv >= M.Tiglio) then
        looted[g] = Now()
        local k = 0
        for gg, at in pairs(looted) do if Now() - at <= M.Abete then k = k + 1 else looted[gg] = nil end end
        if k >= M.Soglia(Fgl[41]) then M.PartDone(Fgl[1614]) end
      end
    end
  end
 end

function M.LootClosed()
  local t, p = zenzero()
  if t and t.kind == Fgl[1689] and p.br and p.br.win then p.br.win = nil p.br[Fgl[253]] = Now() end
 end

function M.InPlaceOf(want)
  if not GetInstanceInfo then return false end
  local ok, name, _, _, _, _, _, _, id = pcall(GetInstanceInfo)
  if not ok then return false end
  id = P(id, "number")
  return P(name, "string") == want or (id ~= nil and id == M.PLACE_ID[want])
end

function M.Ribes2(p)
  if not M.Orzo() and (p.grp or not Solo()) then Yellow(Fgl[1934] .. (Fem() and "a" or "o") .. ".") return end
  if p[Fgl[793]] then Yellow(Fgl[1317]) return end
  p[Fgl[92]] = nil
  M.PartDone(Fgl[1614])
end

local mill = {}
function M.OnKill(who, farro)
  M.sawKill = true
  local t, p = zenzero()
  if not t or not Solo() then return end
  who = P(who, "string")
  if who and who:find(Fgl[1158]) and who ~= P(UnitGUID and UnitGUID("player"), "string") then return end
  if t.kind == Fgl[1689] then
    if p.br then M.Tulipano2(Fgl[1015]) end
  elseif t.kind == Fgl[41] then
    local g = P(farro, "string")
    local x = g and seen[g]
    if g then
      local _, kind = M.NpcId(g)
      if kind ~= Fgl[1494] then return end

      if not x and M.plateAt and Now() - M.plateAt < 60 then return end
    end
    local lv = x and x.lv or not x and M.foeLv

    if lv and lv > 0 and lv < M.Tiglio then return end
    local k = {}
    for _, at in ipairs(mill) do if Now() - at <= M.Arnica then k[#k + 1] = at end end
    k[#k + 1] = Now()
    mill = k
    if #k >= M.Soglia(Fgl[41]) then
      mill = {}
      M.Log(Fgl[2247], Fgl[1944] .. #k .. Fgl[325] .. floor(Now() - k[1]) .. "s")
      M.PartDone(Fgl[1614])
    elseif #k % 5 == 0 then Yellow(Fgl[66] .. #k .. "/" .. M.Agave) end
  end
 end

local bosso
 local function InPlace() return M.InPlaceOf(M.Tasso) end
 function M.Tulipano2(why)
  local s, c = Cur()
  local p = s and Prog(c)
  if not (p and p.br) then return end
  p.br = nil
  Yellow(Fgl[1183] .. why)
end
 function M.Noce2(p)
  if not InPlace() then return end
  if not Solo() then M.Tulipano2(Fgl[2109]) return end
  local guid = P(UnitGUID and UnitGUID("target"), "string")
  local copy = guid and guid:match(Fgl[1415])
  if p.br and copy and p.br.copy and p.br.copy ~= copy then p.br = nil end
  p.br = p.br or { got = {} }
  p.br.copy = p.br.copy or copy
  p.br[Fgl[253]] = Now()
  bosso = bosso or P(GetMoney and GetMoney(), "number")
end
 function M.OnMoney()
  local m = P(GetMoney and GetMoney(), "number")
  if not m then return end
  local d = bosso and m - bosso or 0
  bosso = m
  local t, p = zenzero()
  if not (t and t.kind == Fgl[1689] and p.br) or d <= 0 or not (p.br.win or Now() - (p.br[Fgl[253]] or 0) <= M.Soglia(Fgl[1760])) then return end
  if MerchantFrame and MerchantFrame.IsShown and MerchantFrame:IsShown() then return end
  local got, sum = {}, d
  for _, x in ipairs(p.br.got) do if Now() - x[1] <= M.Lattuga2 then got[#got + 1] = x sum = sum + x[2] end end
  got[#got + 1] = { Now(), d }
  p.br.got = got
  if sum >= M.Soglia(Fgl[1909]) then p.br = nil M.PartDone(Fgl[1614]) return end
  local g = floor(sum / Fgl[1413])
  if g ~= (p.br.said or 0) then
    p.br.said = g
    if g > 0 then Yellow(Fgl[277] .. g .. "/" .. floor(M.Senape2 / Fgl[1413]) .. Fgl[966]) end
  end
 end

local function SubZone(name)
  for _, f in ipairs({ Fgl[81], Fgl[2139] }) do
    if _G[f] and P(_G[f](), "string") == name then return true end
  end
  return false
 end
 function M.Mora()
  if not SubZone(M.Mimosa2) then return SubZone(M.Iris2) and Fgl[934] or Fgl[1514] end
  for i = 1, 19 do
    if GetInventoryItemID and P(GetInventoryItemID("player", i), "number") then return M.Say(Fgl[959]) end
  end
  if M.Agave2() then return Fgl[149] end
  if quercia() then return M.Say(Fgl[383]) end
 end
 function M.Lilla(p, why)
  if not p[Fgl[1466]] then return end
  M.Log(Fgl[2247], Fgl[372] .. why)
  p[Fgl[1466]] = nil
  Yellow(Fgl[1534] .. why)
end

function M.Lupino2(p)
  local bad = M.Mora()
  if bad then
    if SubZone(M.Mimosa2) or SubZone(M.Iris2) then Yellow(Fgl[1164] .. bad) end
    return
  end
  p[Fgl[1466]] = { at = Now(), pos = { M.Pos() } }
  M.Log(Fgl[2247], Fgl[1886])
  Yellow(Fgl[1394])
end
 function M.Quercia2(p)
  local d = p[Fgl[1466]]
  if not d then return end
  local x, y = M.Pos()
  if x and d.pos[1] and ((x - d.pos[1]) ^ 2 + (y - d.pos[2]) ^ 2) > 1 then M.Lilla(p, M.Say(Fgl[2173])) return end
  local bad = not SubZone(M.Mimosa2) and M.Say(Fgl[49]) or M.Mora()
  if bad then M.Lilla(p, bad) return end
  if Now() - d.at >= M.Lattuga then p[Fgl[1466]] = nil M.PartDone(Fgl[1801]) end
 end

M.Lilla2, M.Assenzio2, M.Issopo, M.Sambuco = Fgl[1001], Fgl[1627], 764.583, Fgl[524]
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
  if ways then ways[#ways + 1] = Fgl[1078] .. tostring(best) .. " " .. (x and floor(x) .. "," .. floor(y) or Fgl[46]) end
  if x and not ways then return x, y, Fgl[506] end
  local x2, y2 = OnMap(M.Mirto)
  if ways then ways[#ways + 1] = "1460 " .. (x2 and floor(x2) .. "," .. floor(y2) or Fgl[46]) end
  if x2 and not ways then return x2, y2, Fgl[2319] end

  local x3, y3
  if C_PvP and C_PvP.GetBattlefieldFlagPosition and CreateVector2D then
    local num = GetNumBattlefieldFlagPositions and P(GetNumBattlefieldFlagPositions(), "number") or 2
    local pic = GetFileIDFromPath and P(GetFileIDFromPath(Fgl[1758]), "number")
    local sure = false
    for i = 1, max(num, ways and 2 or 0) do
      local ok, fx, fy, tex = pcall(C_PvP.GetBattlefieldFlagPosition, i, M.Mirto)
      fx, fy, tex = ok and P(fx, "number"), ok and P(fy, "number"), ok and P(tex, "number")
      if ways then ways[#ways + 1] = Fgl[1829] .. i .. "/" .. num .. " " .. (fx and fy and string.format(Fgl[1851], fx, fy) or Fgl[46]) .. Fgl[1497] .. tostring(tex) .. (pic and pic == tex and Fgl[649] or "") end
      if fx and fy and (fx ~= 0 or fy ~= 0) and not sure then
        local mine = pic ~= nil and pic == tex
        if mine or not x3 then x3, y3 = ToWorld(M.Mirto, CreateVector2D(fx, fy)) sure = mine end
      end
    end
  end
  if x3 and not ways then return x3, y3, Fgl[1829] end
  local x4, y4
  if UnitPosition then local ok, a, b = pcall(UnitPosition, "player") if ok then x4, y4 = P(a, "number"), P(b, "number") end end
  if ways then ways[#ways + 1] = Fgl[1941] .. (x4 and y4 and floor(x4) .. "," .. floor(y4) or Fgl[46]) end
  if x or x2 or x3 or (x4 and y4) then return x or x2 or x3 or x4, y or y2 or y3 or y4 end
 end
 local palma = false
 local function Yards2(x, y) return ((x - M.Canapa) ^ 2 + (y - M.Rovo) ^ 2) ^ 0.5 end

function M.Leccio2()
  if type(palma) ~= "table" then return nil end
  if palma.at then return Fgl[17], floor(Now() - palma.at) .. "/" .. M.Soglia(Fgl[2100]) end
  if palma.yd then return Fgl[1103], Fgl[1560] .. palma.yd .. Fgl[734] end
  return Fgl[1103], Fgl[143] .. floor(Now() - (palma.from or Now())) .. "/" .. M.Soglia(Fgl[1269])
end
 function M.Malva()
  if not palma then return end
  if type(palma) ~= "table" then palma = {} end
  local x, y = M.MapPos()
  palma.yd = x and floor(Yards2(x, y)) or nil
  palma.from = palma.from or Now()
  if x then palma.known = true end

  if Now() - (palma.logAt or -99) >= 10 then
    palma.logAt = Now()
    local w = {}
    pcall(M.MapPos, w)
    M.Log(Fgl[1829], (palma.yd and palma.yd .. Fgl[1971] or "") .. table.concat(w, "; ") .. "; " .. tostring(P(GetSubZoneText and GetSubZoneText(), "string")))
  end
  if robinia() and M.TestDraw and Now() - (palma.drawn or 0) >= 1 then palma.drawn = Now() M.TestDraw() end
  if not palma.known and not quercia() and Now() - palma.from >= M.Soglia(Fgl[1269]) then
    M.Log(Fgl[1829], Fgl[757] .. floor(Now() - palma.from) .. "s")
    palma = false
    M.PartDone(Fgl[1614])
    return
  end

  local mins = not palma.known and floor((Now() - palma.from) / 60) or 0
  if mins > (palma.mins or 0) then palma.mins = mins Yellow(Fgl[71] .. mins .. (mins == 1 and Fgl[854] or Fgl[653])) end
  local near = palma.yd and palma.yd <= M.Ciliegio
  if not near or quercia() then
    if palma.at then Yellow(Fgl[1967] .. (Fem() and "a" or "o") .. Fgl[999]) end
    palma.at, palma.said = nil, nil
    return
  end
  if not palma.at then
    palma.at = Now()
    M.Log(Fgl[1829], Fgl[1899] .. floor(x) .. "," .. floor(y))
    Yellow(Fgl[1123] .. (M.Soglia(Fgl[2100]) >= 60 and floor(M.Soglia(Fgl[2100]) / 60) .. Fgl[653] or M.Soglia(Fgl[2100]) .. Fgl[1072]))
  end
  local left = M.Soglia(Fgl[2100]) - (Now() - palma.at)
  if left <= 0 then palma = false M.PartDone(Fgl[1614]) return end
  local k = math.ceil(left / Fgl[100])
  if palma.said and k ~= palma.said then Yellow(Fgl[2044] .. k * Fgl[100] .. Fgl[1072]) end
  palma.said = k
 end

M.Zinnia = Fgl[331]
function M.Ruta2()
  if M[Fgl[1012]] and Now() - M[Fgl[1012]] < M.Zinnia then return true end
  local ask = (C_InstanceEncounter and C_InstanceEncounter.IsEncounterInProgress) or IsEncounterInProgress
  if ask then
    local ok, x = pcall(ask)
    if ok and B(x) then return true end
  end
  for k = 1, 5 do if UnitExists and B(UnitExists(Fgl[1948] .. k)) then return true end end
  return false
 end
 M.Verbena = { PRIEST = true, DRUID = true, SHAMAN = true, PALADIN = true }
local sentTo, sentAt, papavero = nil, nil, -99
 function M.OnSent(who, spellID)
  local t = zenzero()
  if not (t and t.kind == Fgl[1741]) then return end
  if not M.SpellIs(Fgl[1741], spellID) then return end
  sentTo, sentAt = P(who, "string"), Now()
  if M.Ruta2() then papavero = Now() end
 end

local tiglio = -10
 function M.Valeriana()
  sentAt = nil
  if Now() - tiglio < 5 then return end
  tiglio = Now()
  local why = M.Grano()
  M.Log(Fgl[2247], Fgl[1889] .. (why or Fgl[1155]))
  if why then Yellow(Fgl[1164] .. why) else M.PartDone(Fgl[1614]) end
 end
 function M.Grano()
  local ok, _, kind = pcall(GetInstanceInfo)
  kind = ok and P(kind, "string")
  if (kind ~= "party" and kind ~= "raid") or Solo() then return Fgl[1037] end
  if Now() - papavero > 5 and not M.Ruta2() then return Fgl[196] end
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
  if role == "TANK" or role == "DAMAGER" then return Fgl[619] end
  local _, cls = UnitClass(unit)
  cls = P(cls, "string")

  if cls and not M.Verbena[cls] then return Fgl[619] end
 end

function M.OnMySpell(spellID)
  local t, p = zenzero()
  if not t then return end
  local acero = M.Orzo() and M.SpellIs(Fgl[564], spellID)
  if t.kind == "mc" and acero then
    p[Fgl[2]] = nil
    M.Zinnia2(p, "target")
    local m = p[Fgl[2]]
    if not m then Yellow(Fgl[2283]) return end
    C_Timer.After(20, function() if p[Fgl[2]] == m and not m[Fgl[1083]] then m[Fgl[1083]] = Now() M.Zafferano(p) end end)
  elseif t.kind == Fgl[1689] and (acero or M.SpellIs("pick", spellID)) then M.Noce2(p)
  elseif t.kind == Fgl[1469] and (acero or M.SpellIs(Fgl[289], spellID)) then
    M.Log(Fgl[2247], Fgl[1580] .. tostring(Zone()))
    if M.Elleboro[Zone() or ""] then M.PartDone(Fgl[1614]) else Yellow(Fgl[2272]) end
  elseif t.kind == Fgl[1741] and (acero or M.SpellIs(Fgl[1741], spellID)) then
    if acero then sentTo = nil end
    M.Valeriana()
  elseif t.kind == Fgl[746] and (acero or M.SpellIs(Fgl[746], spellID)) then M.Papavero(p, Fgl[1206])

  elseif t.kind == Fgl[2100] and not palma and M.SpellIs(Fgl[2100], spellID) then M.Orchidea(Fgl[1206]) end
 end

function M.Primula()
  local get = C_DeathRecap and C_DeathRecap.GetRecapEvents
  if not get then return nil end
  local ok, ev = pcall(get)
  local x = ok and type(ev) == "table" and ev[1]
  if type(x) ~= "table" then return nil end
  return P(x.sourceName, "string"), P(x.sourceGUID, "string"), P(x.event, "string"), x
 end

local senape = {}
local function finocchio(guid)
  local name
  if GetPlayerInfoByGUID then local ok, _, _, _, _, _, n = pcall(GetPlayerInfoByGUID, guid) name = ok and P(n, "string") or nil end
  senape[#senape + 1] = { guid = guid, name = name, at = Now() }
  while #senape > 20 do table.remove(senape, 1) end
 end

function M.Ginepro(p)
  local k = p[Fgl[948]]
  if type(k) ~= "table" or not (k.guid or k.name) then return nil end
  local other = false
  for _, f in ipairs(senape) do
    if Now() - f.at <= 8 then
      if (k.guid and f.guid == k.guid) or (k.name and f.name and (f.name == k.name or k.name:find(f.name .. " ", 1, true) == 1)) then return true end
      other = true
    end
  end
  if other then return false end
  return nil
 end

function M.Papavero(p, how)
  if not (p[Fgl[268]] and Now() - p[Fgl[268]] < 600) or p[Fgl[746]] then return end

  if not M.Orzo() and type(p[Fgl[948]]) == "table" and p[Fgl[948]].no then
    p[Fgl[268]], p[Fgl[787]] = nil, nil
    Yellow(Fgl[283])
    return
  end
  p[Fgl[746]], p[Fgl[787]] = Now(), nil
  M.Log(Fgl[2247], Fgl[2040] .. how .. ")")
  Yellow(Fgl[1545] .. (type(p[Fgl[948]]) == "table" and p[Fgl[948]].name and not p[Fgl[948]].no and " " .. p[Fgl[948]].name or "lo") .. Fgl[897])
end
 function M.OnAlive()
  local t, p = zenzero()
  if not (t and t.kind == Fgl[746] and p[Fgl[268]] and p[Fgl[787]]) or quercia() then return end
  local function look() if p[Fgl[787]] and M.Count(M.Oleandro) < p[Fgl[787]] then M.Papavero(p, Fgl[1278]) end end
  look()
  for _, s in ipairs({ 0.5, 1.5, 3 }) do C_Timer.After(s, look) end
 end

M.HORDE = { Orc = true, [Fgl[1309]] = true, [Fgl[367]] = true, [Fgl[675]] = true }
function M.Zinnia2(p, u)
  if not (UnitIsPlayer and B(UnitIsPlayer(u))) then return end

  local _, race = nil, nil
  if UnitRace then _, race = UnitRace(u) end
  if M.HORDE[P(race, "string") or ""] then return end
  local lv = UnitLevel and P(UnitLevel(u), "number")
  if lv and lv > 0 and lv < 60 then Yellow(Fgl[2159]) return end
  p[Fgl[2]] = { guid = P(UnitGUID and UnitGUID(u), "string"), name = U.Short(U.FullName(u) or "?"), at = Now() }
  M.Log(Fgl[2247], Fgl[1863] .. u .. "): " .. p[Fgl[2]].name)
end
 function M.OnPet()
  local t, p = zenzero()
  if not (t and t.kind == "mc") then return end
  if UnitIsPlayer and B(UnitIsPlayer("pet")) then M.Zinnia2(p, "pet")
  elseif p[Fgl[2]] and not p[Fgl[2]][Fgl[1083]] then
    p[Fgl[2]][Fgl[1083]] = Now()
    M.Zafferano(p)
  end
 end
 function M.OnChannel(e, spellID)
  local t, p = zenzero()
  if not (t and t.kind == "mc" and M.SpellIs("mc", spellID)) then return end
  if e == "UNIT_SPELLCAST_CHANNEL_START" then

    C_Timer.After(0.3, function() if not (p[Fgl[2]] and not p[Fgl[2]][Fgl[1083]]) and zenzero() then M.Zinnia2(p, "target") end end)
  elseif p[Fgl[2]] and not p[Fgl[2]][Fgl[1083]] then p[Fgl[2]][Fgl[1083]] = Now() M.Zafferano(p) end
 end

function M.Trifoglio(guid)
  local t, p = zenzero()
  if not t or (t.kind ~= "mc" and t.kind ~= Fgl[746]) then return end
  guid = P(guid, "string")
  if not guid then return end
  if t.kind == Fgl[746] then if p[Fgl[746]] and guid:find(Fgl[1158]) then finocchio(guid) end return end
  if p[Fgl[2]] and guid == p[Fgl[2]].guid then M.PartDone(Fgl[1614]) end
 end

function M.Zafferano(p)
  local m = p and p[Fgl[2]]
  if not m then return end
  local tg = P(UnitGUID and UnitGUID("target"), "string")
  if tg and m.guid and tg == m.guid and UnitIsDeadOrGhost and B(UnitIsDeadOrGhost("target")) then M.PartDone(Fgl[1614]) end
 end
 function M.Basilico2()
  local s, c = Cur()
  if not s then return end
  local p = Prog(c)
  if s.obj.kind == Fgl[1948] and (p[Fgl[1948]] or Zone() == Fgl[1504]) then p[Fgl[1582]] = true end
  if s.obj.kind == "parts" then
    p[Fgl[268]] = Now()
    p[Fgl[746]] = nil
    local t = zenzero()
    if t and t.kind == Fgl[746] then
      p[Fgl[787]] = M.Count(M.Oleandro)
      p[Fgl[948]] = nil
      C_Timer.After(0.7, function()
        local name, guid, how = M.Primula()
        if not (name or guid or how) then return end
        local no = how == Fgl[486] or (guid ~= nil and guid:find(Fgl[2261]) ~= nil)

        if guid and guid:find(Fgl[1552]) then name, guid = nil, nil end
        p[Fgl[948]] = { name = name, guid = guid, no = no or nil }
        M.Log(Fgl[2247], Fgl[1148] .. tostring(name) .. " (" .. tostring(guid) .. ", " .. tostring(how) .. ")")
      end)
    end
    if t and t.kind == Fgl[1741] and sentAt and Now() - sentAt <= 3 then M.Valeriana() end
    M.Lilla(p, M.Say(Fgl[383]))
    M.Tulipano2(M.Say(Fgl[383]))
    palma = false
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
  local n = msg:match(Fgl[1969])
  return n and U.Short(n) or nil
 end

function M.Muschio(msg)
  local t = zenzero()
  if not t then return end
  local who = M.Verbena2(msg)
  if who then M[Fgl[300]] = Now() M.Salvia(who) end
 end

function M.Salvia(who)
  local t, p = zenzero()
  if not t then return end
  if t.kind == Fgl[1767] or t.kind == "mc" or t.kind == Fgl[746] then M.Log(Fgl[2247], Fgl[133] .. (who or "?") .. ", " .. tostring(Zone())) end
  if t.kind == Fgl[1767] and M.Elleboro[Zone() or ""] then M.PartDone(Fgl[1614])
  elseif t.kind == "mc" and p[Fgl[2]] and (not who or p[Fgl[2]].name == who) and Now() - (p[Fgl[2]][Fgl[1083]] or Now()) <= 6 then M.PartDone(Fgl[1614])
  elseif t.kind == Fgl[746] and p[Fgl[746]] and Now() - p[Fgl[746]] <= M.Ortica then
    if not M.Orzo() and M.Ginepro(p) == false then Yellow(Fgl[1544] .. (p[Fgl[948]].name and Fgl[876] .. p[Fgl[948]].name or "") .. ".")
    else M.PartDone(Fgl[1614]) end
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
  C_Timer.After(1, function() if not M[Fgl[300]] then M.Salvia(nil) end end)
end
 function M.Orchidea(how)
  palma = {}
  M.Log(Fgl[2247], Fgl[192] .. how .. ")")
  M.Malva()
end

function M.OnBattleLine(msg)
  local t = zenzero()
  msg = P(msg, "string")
  if not (t and t.kind == Fgl[2100] and msg) then return end
  local me, low = MyName(), msg:lower()
  if me ~= "" and low:find(Fgl[2100], 1, true) and msg:find(me, 1, true) then M.Log(Fgl[1829], Fgl[2098] .. msg) end
  if me == "" or not msg:find(me, 1, true) or not low:find(Fgl[766], 1, true) then return end
  if low:find(Fgl[853], 1, true) or low:find(Fgl[2070], 1, true) or low:find(Fgl[1813], 1, true) then palma = false
  elseif low:find(Fgl[2100], 1, true) then M.Orchidea(Fgl[768]) end
 end

function M.OnZone()
  local s, c = Cur()
  if not s then return end
  local p = Prog(c)
  if s.obj.kind == Fgl[1948] and Zone() == Fgl[1504] then p[Fgl[1582]] = nil end
  if p.br and not InPlace() then M.Tulipano2(M.Say(Fgl[49])) end
  if not InBG() then
    if palma then M.Log(Fgl[1829], Fgl[595]) end
    palma = false
    p[Fgl[819]] = nil
  end
  if not M.InPlaceOf(M.Aloe) then p[Fgl[92]], p.grp = nil, nil

  elseif type(p[Fgl[793]]) == "number" and U.Now() - p[Fgl[793]] > Fgl[863] then p[Fgl[793]] = nil end
 end

function M.OnEncounter(e, id, name, diff, size, won)
  local s, c = Cur()
  name = P(name, "string")
  M[Fgl[1012]] = e == "ENCOUNTER_START" and Now() or nil

  local t, tp = zenzero()
  if t and t.kind == Fgl[1723] and e == "ENCOUNTER_END" and P(won, "number") == 1 then
    M.Log(Fgl[2247], Fgl[617] .. tostring(name))
    if name == Fgl[567] then tp.re = true end
    if M.Platano[name or ""] then tp[Fgl[793]] = U.Now() Yellow(Fgl[1312]) end
    return
  end
  if not (s and s.obj.kind == Fgl[1948]) then return end
  if name ~= Fgl[817] then return end
  local p = Prog(c)
  if e == "ENCOUNTER_START" then p[Fgl[1948]], p[Fgl[1582]] = true, nil
  elseif e == "ENCOUNTER_END" then
    if P(won, "number") == 1 and Solo() and not p[Fgl[1582]] then M.Ready() end
    p[Fgl[1948]] = nil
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
  return v and (tonumber((v:gsub(Fgl[1900], ""))) or 0) or nil
 end
 M.Carota = Fgl[2289]

function M.Ribes(p)
  if M.InPlaceOf(M.Mora2) then p[Fgl[819]] = nil return end
  local n = M.Fresia(M.Carota)
  if not n then return end
  if not p[Fgl[819]] or n < p[Fgl[819]] then p[Fgl[819]] = n return end
  M[Fgl[701]] = max(M[Fgl[701]] or 0, n - p[Fgl[819]])
  if n - p[Fgl[819]] >= M.Crescione2() then
    M.Log(Fgl[2247], Fgl[2169] .. (n - p[Fgl[819]]) .. Fgl[2199])
    p[Fgl[819]] = nil
    M.PartDone(Fgl[1260])
  end
 end

function M.Score()
  local s = Cur()
  if not (s and s.obj.kind == "parts") or M.InPlaceOf(M.Mora2) then return end
  local me = MyName()
  local n = GetNumBattlefieldScores and P(GetNumBattlefieldScores(), "number") or 0
  for i = 1, n do
    local name, canapa
    if C_PvP and C_PvP.GetScoreInfo then
      local ok, info = pcall(C_PvP.GetScoreInfo, i)
      if ok and type(info) == "table" then name, canapa = P(info.name, "string"), P(info[Fgl[373]], "number") end
    end
    if not name and GetBattlefieldScore then
      local ok, nm, k = pcall(GetBattlefieldScore, i)
      if ok then name, canapa = P(nm, "string"), P(k, "number") end
    end
    if name and U.Short(name) == me then
      if canapa and InBG() then M[Fgl[701]] = canapa end
      if (canapa or 0) >= M.Crescione2() then M.PartDone(Fgl[1260]) end
      if canapa and canapa ~= M[Fgl[310]] then M[Fgl[310]] = canapa M.Log(Fgl[2247], Fgl[2169] .. canapa .. Fgl[74]) end
      return canapa
    end
  end
 end

M.Segale2 = {
  WARRIOR = { { Fgl[1881], Fgl[542] }, { Fgl[30], Fgl[1736] } },
  PALADIN = { { Fgl[1881], Fgl[2253] }, { Fgl[1483], Fgl[121] },
    { Fgl[1206], Fgl[157], Fgl[2188] } },
  PRIEST = { { Fgl[1206], Fgl[2294], Fgl[440] },
    { Fgl[527], Fgl[827], Fgl[293] } },
  MAGE = { { Fgl[1280], Fgl[651] }, { Fgl[928], Fgl[399], Fgl[1773] } },
  WARLOCK = { { Fgl[1881], Fgl[542] }, { Fgl[1206], Fgl[2161], Fgl[1747] } },
  ROGUE = { { Fgl[1881], Fgl[2260] },
    { Fgl[1206], Fgl[646], Fgl[257] },
    { Fgl[1909], Fgl[949], Fgl[1726] } },
  HUNTER = { { Fgl[1881], Fgl[1336], Fgl[589] },
    { "re", Fgl[2219] }, { Fgl[2262], Fgl[1024] }, { Fgl[2103], Fgl[931] } },
  DRUID = { { Fgl[1881], Fgl[1086] }, { Fgl[688], Fgl[468] }, { Fgl[1103], Fgl[389] },
    { Fgl[17], Fgl[1540], Fgl[2029] } },
  SHAMAN = { { Fgl[527], Fgl[292], Fgl[1687] },
    { Fgl[1206], Fgl[97], Fgl[1369] }, { Fgl[30], Fgl[1426] } },
}

function M.Bosso(cl, new)
  local d = DB()
  if not d then return {} end
  d[Fgl[1247]] = type(d[Fgl[1247]]) == "table" and d[Fgl[1247]] or {}
  if new or type(d[Fgl[1247]][cl]) ~= "table" then d[Fgl[1247]][cl] = {} end
  return d[Fgl[1247]][cl]
end

function M.Prugno(...)
  if M[Fgl[1211]] or not robinia() then return end
  local cl, new = assenzio(), false
  local t = M.Bosso(cl)
  for _, k in ipairs({ ... }) do if not t[k] then t[k] = true new = true M.Log(Fgl[2247], cl .. Fgl[357] .. k) end end

  if t[Fgl[525]] then for _, x in ipairs(M.Segale2[cl]) do t[x[1]] = true end end
  if new then
    if PlaySound then pcall(PlaySound, (SOUNDKIT and SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON) or 856) end
    if M.TestDraw then M.TestDraw() end
  end
 end
 function M.Basilico()
  local t, p = zenzero()
  if not t then return end
  local k, z = t.kind, Zone() or ""
  if (k == Fgl[1767] or k == Fgl[1469]) and M.Elleboro[z] then M.Prugno(Fgl[1881])
  elseif k == Fgl[1741] then
    local ok, _, kind = pcall(GetInstanceInfo or error)
    kind = ok and P(kind, "string")
    if (kind == "party" or kind == "raid") and not Solo() then
      M.Prugno(Fgl[1881])
      if M.Ruta2() then M.Prugno(Fgl[1483]) end
    end
  elseif k == Fgl[1689] then
    if InPlace() and Solo() then M.Prugno(Fgl[1881]) end
    if p.br then M.Prugno(Fgl[1206]) end
  elseif k == Fgl[1723] then
    if M.InPlaceOf(M.Aloe) then M.Prugno(Fgl[1881]) end
    if p.re then M.Prugno("re") end
    if p[Fgl[92]] then M.Prugno("re", Fgl[2262]) end
  elseif k == Fgl[2100] then
    if M.InPlaceOf(Fgl[774]) then M.Prugno(Fgl[1881]) end
    if palma then M.Prugno(Fgl[688]) end
    if type(palma) == "table" and palma.at then M.Prugno(Fgl[1103]) end
  elseif k == Fgl[41] then if #mill > 0 then M.Prugno(Fgl[1280]) end
  elseif k == "mc" then if p[Fgl[2]] then M.Prugno(Fgl[1206]) end
  elseif k == Fgl[746] then
    if p[Fgl[268]] then M.Prugno(Fgl[527]) end
    if p[Fgl[746]] then M.Prugno(Fgl[1206]) end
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
      M.Log(Fgl[2247], Fgl[2082] .. Get(Fgl[826]) .. Fgl[298] .. Get(Fgl[2121]))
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
      M.Log(Fgl[2247], Fgl[472] .. b.name .. " (" .. tostring(b.id or "?") .. ") " .. table.concat(pts, ","))
      if b.id == M.Dalia.ids[1] then M.LookLog() end
    end
  end
  nocciolo.had = now
  if M.TestDraw then M.TestDraw() end
 end

local tick, segale, lastScore = nil, nil, 0
 function M.Tick()
  local s, c = Cur()
  if not s then return end
  local p = Prog(c)
  local o = s.obj
  if robinia() and (o.kind == Fgl[815] or o.kind == Fgl[355]) then M.Trifoglio2() end
  if o.kind == Fgl[815] then

    if M.Aura(M.Camelia) and ((M[Fgl[955]] and Now() - M[Fgl[955]] < 120) or M.Around(M.WHO[Fgl[693]])) then
      if not M.Agave2() then M.Ready()
      elseif Now() - (M.shiftSaid or -999) > 15 then M.shiftSaid = Now() Yellow(Fgl[1524]) end
    end
  elseif o.kind == Fgl[355] and p[Fgl[355]] then
    local x, y = M.Pos()
    local d = p[Fgl[355]]
    local moved = x and d.pos[1] and ((x - d.pos[1]) ^ 2 + (y - d.pos[2]) ^ 2) > 1
    if moved then
      p[Fgl[355]] = nil
      Yellow(Fgl[587])
    elseif o[Fgl[62]] and not M.Anice(M.Dalia) then
      p[Fgl[355]] = nil
      Yellow(Fgl[2119])
    elseif Now() - d.at >= M.Rovere then
      p[Fgl[355]] = nil
      M.Ready()
    end
  elseif o.kind == "parts" then

    local parts = {}
    for _, k in ipairs(M.PARTS) do parts[k] = M.PartState(p, k) ~= "on" end
    if parts[Fgl[1116]] then segale = nil end

    if not parts[Fgl[1116]] and IsFalling then
      local f = B(IsFalling())
      if f and not segale then segale = Now() end
      if not f and segale then
        local secs = Now() - segale
        segale = nil
        if secs >= M.Genziana then
          C_Timer.After(1.5, function() if not quercia() then M.PartDone(Fgl[1116]) end end)
        end
      end
    end
    if not parts[Fgl[1801]] then M.Quercia2(p) end
    local t = M.UnitInfo("target")
    local tr = not parts[Fgl[1614]] and zinnia() or nil
    if tr and robinia() then M.Basilico() end
    if not hkWas then hkWas = girasole() end

    if tr and tr.kind == "mc" and p[Fgl[2]] then
      if not p[Fgl[2]][Fgl[1083]] and UnitIsDeadOrGhost and B(UnitIsDeadOrGhost("pet")) then M.PartDone(Fgl[1614])
      elseif p[Fgl[2]][Fgl[1083]] then
        M.Zafferano(p)
        if Now() - p[Fgl[2]][Fgl[1083]] > 6 then p[Fgl[2]] = nil end
      end
    end
    if tr and tr.kind == Fgl[2100] then

      if not M[Fgl[2232]] then
        M[Fgl[2232]] = true
        if not palma and InBG() and type(p[Fgl[2100]]) == "number" and U.Now() - p[Fgl[2100]] < 90 then M.Orchidea(Fgl[249]) end
      end

      if not palma and InBG() and M.AuraNow(M.Mimosa) then M.Orchidea(Fgl[93]) end
      M.Malva()
      p[Fgl[2100]] = palma and U.Now() or nil
    end
    if tr and tr.kind == Fgl[1689] and p.br then M.OnMoney() end
    if tr and tr.kind == Fgl[1741] and M.Ruta2() then papavero = Now() end

    if tr and tr.kind == Fgl[1689] and p.br and t then
      if t[Fgl[268]] then if p.br.foe and p.br.foe == t.guid then M.Tulipano2(Fgl[1015]) end
      elseif t.kind ~= Fgl[1079] and t.aggro then p.br.foe = t.guid end
    end

    if tr and tr.kind == Fgl[1723] and not p[Fgl[92]] and M.InPlaceOf(M.Aloe) then

      if not Solo() and not M.Orzo() then p.grp = true end
      if not p.grp and M.Aura(M.Quercia) then
        p[Fgl[92]] = true
        M.Log(Fgl[2247], Fgl[2303])
        Yellow(Fgl[1493])
      end
    end

    local inBG = InBG()
    if not inBG then p[Fgl[819]], M[Fgl[701]] = nil, nil end
    if not parts[Fgl[1260]] and inBG and Now() - lastScore > 10 then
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
  local want = c ~= nil and not c[Fgl[1384]]
  if want ~= armed then
    armed = want
    for _, e in ipairs(CEV) do
      if want then
        if (e:find(Fgl[1918]) or e == "UNIT_PET") and cev.RegisterUnitEvent then pcall(cev.RegisterUnitEvent, cev, e, "player")
        else pcall(cev.RegisterEvent, cev, e) end
      else
        pcall(cev.UnregisterEvent, cev, e)
      end
    end
  end
  local s = Cur()
  local kind = s and s.obj.kind
  local need = kind == Fgl[355] or kind == "parts" or kind == Fgl[815]
  if need and not tick and C_Timer and C_Timer.NewTicker then tick = C_Timer.NewTicker(0.5, function() pcall(M.Tick) end)
  elseif not need and tick then tick:Cancel() tick = nil end
 end
 cev:SetScript("OnEvent", function(_, e, a, b, c, d, f, ...)
  local ok, err = pcall(function(...)
    if e == "CHAT_MSG_TEXT_EMOTE" then

      local g = P((select(7, ...)), "string")
      if g and g:find(Fgl[1158]) then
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

      M[Fgl[1012]] = nil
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
  if not ok and U.Log then U.Log(Fgl[1539], Fgl[1763], e, err) end
 end)

M.WATCH = { "PARTY_KILL", "UNIT_DIED", "CHAT_MSG_COMBAT_HONOR_GAIN", "PLAYER_PVP_KILLS_CHANGED", "CHAT_MSG_BG_SYSTEM_HORDE",
  "CHAT_MSG_BG_SYSTEM_ALLIANCE", "CHAT_MSG_BG_SYSTEM_NEUTRAL", "UNIT_SPELLCAST_SUCCEEDED", "UNIT_SPELLCAST_SENT",
  "UNIT_SPELLCAST_CHANNEL_START", "LOOT_OPENED", "LOOT_CLOSED", "PLAYER_MONEY", "PLAYER_DEAD", "PLAYER_ALIVE", "ENCOUNTER_END", "UNIT_PET" }
local wit = CreateFrame("Frame")
M.wit = wit
 local function Where3()
  local ok, _, kind = pcall(GetInstanceInfo or error)
  kind = ok and P(kind, "string")
  return kind == "pvp" and "bg" or (kind == "party" or kind == "raid") and Fgl[352] or Fgl[1535]
end
 local function Shown(v)
  if v == nil then return "-" end
  if U.IsSecret and U.IsSecret(v) then return Fgl[2063] end
  return (tostring(v):gsub("|", "!"):sub(1, 90))
end
 function M.Witness(e, ...)
  local d = DB()
  if not d then return end
  d.visti = type(d.visti) == "table" and d.visti or {}
  local a, b, c, x = ...
  local key = e .. "/" .. Where3()

  if e:find(Fgl[1957]) then
    local m = P(a, "string")
    if m and m:lower():find(Fgl[2100], 1, true) then key = Fgl[2007] end
  end

  if e == "PLAYER_DEAD" and type(d[Fgl[1017]]) ~= "string" and C_Timer then
    C_Timer.After(1, function()
      local name, _, _, x1 = M.Primula()
      if type(x1) ~= "table" then return end
      local w = {}
      for kk, vv in pairs(x1) do w[#w + 1] = tostring(kk) .. "=" .. Shown(vv):sub(1, 40) end
      table.sort(w)
      d[Fgl[1017]] = table.concat(w, " "):sub(1, 700)
      M.Log(Fgl[2175], Fgl[1148] .. tostring(name))
    end)
  end
  if d.visti[key] then return end
  local t = { Shown(a), Shown(b), Shown(c), Shown(x) }
  if e == "LOOT_OPENED" then t = { Fgl[2163] .. Shown(GetLootSourceInfo and (GetLootSourceInfo(1))) } end
  if key == Fgl[2007] then
    local w = {}
    local px, py = M.MapPos(w)
    t = { Shown(a), px and (Fgl[1284] .. floor(px) .. "," .. floor(py)) or Fgl[1023], table.concat(w, "; ") }
    d.posBG = px ~= nil or nil
  end
  if e == "CHAT_MSG_COMBAT_HONOR_GAIN" then t = { Shown(a), Fgl[1846] .. tostring(M.Verbena2(a)) } end
  if e == "PLAYER_PVP_KILLS_CHANGED" then t = { Fgl[882] .. tostring(girasole()) } end
  d.visti[key] = table.concat(t, " / ")
  M.Log(Fgl[2175], key .. ": " .. d.visti[key])
end
 wit:SetScript("OnEvent", function(_, e, ...) pcall(M.Witness, e, ...) end)

M.NEEDS = {
  WARRIOR = { ev = { "CHAT_MSG_COMBAT_HONOR_GAIN" }, seen = { { Fgl[1085], Fgl[537] } } },
  PALADIN = { sp = { Fgl[1741] }, ev = { "UNIT_SPELLCAST_SUCCEEDED", "UNIT_SPELLCAST_SENT", "ENCOUNTER_START", "ENCOUNTER_END" }, seen = { { Fgl[1004] }, { Fgl[2130] }, { Fgl[838] } } },
  PRIEST = { sp = { "mc" }, ev = { "UNIT_PET", "UNIT_DIED", "UNIT_SPELLCAST_CHANNEL_START" }, seen = { { Fgl[1894], Fgl[177], Fgl[1085] } } },
  MAGE = { ev = { "PARTY_KILL" }, seen = { { Fgl[1660] } } },
  WARLOCK = { sp = { Fgl[289] }, ev = { "UNIT_SPELLCAST_SUCCEEDED" }, seen = { { Fgl[825] } } },
  ROGUE = { sp = { "pick" }, ev = { "UNIT_SPELLCAST_SUCCEEDED", "PLAYER_MONEY", "PARTY_KILL" }, seen = { { Fgl[1004] }, { Fgl[1162] }, { Fgl[88] } } },
  HUNTER = { au = M.Quercia, ev = { "LOOT_OPENED", "ENCOUNTER_END" }, seen = { { Fgl[1818] }, { Fgl[838] } } },
  DRUID = { map = true, ev = { "CHAT_MSG_BG_SYSTEM_HORDE" }, seen = { { Fgl[2007] } } },
  SHAMAN = { sp = { Fgl[746] }, ev = { "PLAYER_ALIVE", "CHAT_MSG_COMBAT_HONOR_GAIN" }, seen = { { Fgl[416], Fgl[1950] }, { Fgl[1085], Fgl[413] } } },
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
    local ok, _, w = pcall(C_Map.GetWorldPosFromMapPos, Fgl[1292], CreateVector2D(a, b))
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
    if n.map and not M.Genziana2() then miss[#miss + 1] = Fgl[1600] end
    local live = true
    for _, group in ipairs(n.seen) do
      local one = false
      for _, k in ipairs(group) do if seenAt[k] then one = true end end
      if not one then live = false end
    end
    if n.map and not d.posBG then live = false end
    out[#out + 1] = { cl = cl, miss = #miss > 0 and table.concat(miss, ", ") or nil, live = live, tried = M.Bosso(cl)[Fgl[525]] }
  end
  return out
 end
 function M.ControlloLog()
  for _, r in ipairs(M.Controllo()) do
    M.Log(Fgl[964], r.cl .. ": " .. (r.miss and (Fgl[894] .. r.miss) or Fgl[1826]) .. (r.live and Fgl[2310] or Fgl[613]) .. (r.tried and Fgl[1754] or ""))
  end
 end

function M.WatchOn()
  if not robinia() or M.watching then return end
  M.watching = true
  for _, e in ipairs(M.WATCH) do
    if (e:find(Fgl[1918]) or e == "UNIT_PET") and wit.RegisterUnitEvent then pcall(wit.RegisterUnitEvent, wit, e, "player")
    else pcall(wit.RegisterEvent, wit, e) end
  end
  local d = DB()
  local build = "2 " .. (GetBuildInfo and tostring(select(2, GetBuildInfo())) or "?")
  if d and d[Fgl[964]] ~= build then d[Fgl[964]] = build M.ControlloLog() end
 end

function M.MarkOf(name, id)
  local c = rosmarino()
  if not c or c[Fgl[1384]] or not name then return nil end
  local function Is(k) local w = M.WHO[k] return w and ((w.names and w.names[name]) or (w.ids and id and w.ids[id])) end
  if c[Fgl[574]] and not M.Waiting(c) then
    local s = M.BY[c[Fgl[574]]]
    if s and Is(s.who) then return "!" end
  end
  local s = M.BY[c.step]
  if s and not c[Fgl[574]] and c.state ~= "done" and s.turnin ~= Fgl[401] and Is(s.turnin) then

    if c.state == "active" and s.obj and s.obj.kind == "parts" then
      local has = {}
      for _, k in ipairs(M.PARTS) do has[M.PartState(c.prog, k)] = true end
      return has[Fgl[1384]] and "?" or has.new and "!" or Fgl[433]
    end
    return c.state == "ready" and "?" or Fgl[433]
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
  if kind == Fgl[433] then f.tex:SetVertexColor(0.55, 0.55, 0.55) else f.tex:SetVertexColor(1, 0.18, 0.12) end
 end
 local cplates = {}
function M.Plate(unit, added)
  if not added then
    if cplates[unit] then cplates[unit]:Hide() cplates[unit] = nil end
    return
  end
  local name = P(UnitName and UnitName(unit), "string")
  local id = M.NpcId(P(UnitGUID and UnitGUID(unit), "string"))
  if name and M.WHO[Fgl[1293]].names[name] or (id and M.WHO[Fgl[1293]].ids[id]) then M[Fgl[11]] = Now() end
  if name == M.Corniolo then M[Fgl[955]] = Now() end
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
  if name and (M.WHO[Fgl[1293]].names[name] or (id and M.WHO[Fgl[1293]].ids[id])) then M[Fgl[11]] = Now() end
  if name == M.Corniolo then M[Fgl[955]] = Now() end
  local kind = M.MarkOf(name, id)
  if kind and not onT and TargetFrame then
    onT = Mark(TargetFrame, Fgl[100])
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
  if M.Leccio(guid) then tip:AddLine(Fgl[2317], 1, 0.82, 0) tip:Show() return end
  local kind = M.MarkOf(P(UnitName and UnitName(unit), "string"), M.NpcId(guid))
  if kind == "!" then tip:AddLine(Fgl[1778], 1, 0.18, 0.12) tip:Show()
  elseif kind == "?" then tip:AddLine(Fgl[1117], 1, 0.18, 0.12) tip:Show() end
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
  if M.Robinia() then M.NotYet(s, s.obj[Fgl[560]], s.obj[Fgl[671]]) return true end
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
  if name == M.Corniolo then M[Fgl[955]] = Now() end
  local kind = M.MarkOf(name, id)
  local c = rosmarino()

  if c and c[Fgl[2247]] and unit == "target" and name and (kind or M.IsWho(name)) then
    M.Log(Fgl[832], UnitText(M.UnitInfo("target")) .. Fgl[2011] .. tostring(kind) .. Fgl[357] .. tostring(c.step) .. " " .. tostring(c.state) .. (click and Fgl[1615] or ""))
  end
  if not kind then return end
  if unit == "target" then
    local close = CloseTo(M.UnitInfo("target"))

    if close == nil and click then close = true end
    if not close then
      WaitNear(name, id)
      if click then Yellow(Fgl[2150]) end
      return
    end
    if not click and lastTalk[name] and Now() - lastTalk[name] < 20 then return end
  end

  local again = lastTalk[name] and Now() - lastTalk[name] < 1.5 and qw and qw:IsShown()
  lastTalk[name] = Now()
  local listed = (function() local s, c = Cur() return s and s.obj.kind == "parts" and M.WHO[Fgl[707]].names[name] end)()
  if again and (unit == "target" or kind == Fgl[433]) then return end
  if kind == Fgl[433] and listed then
    if unit == "target" then M.OpenMenu(unit) end
    return
  end
  if kind == Fgl[433] then
    if unit == "target" then
      local c = rosmarino()
      local s = M.BY[c.step]

      if s.obj and s.obj.kind == Fgl[1408] then
        if M.Giglio(s, c, unit) then return end
      end
      local q = M.Rosa(s, "progress")
      q.unit = unit
      q.body = M.Say(s[Fgl[1387]], s[Fgl[1286]])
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
  local s = c and not c[Fgl[1384]] and not c[Fgl[574]] and c.state ~= "done" and M.BY[c.step]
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
    if not (s and s[Fgl[1387]]) or CloseTo(M.UnitInfo("target")) == false or (qw and qw:IsShown()) then return end
    local q = M.Rosa(s, "progress")
    q.unit, q.body = "target", M.Say(s[Fgl[1387]], s[Fgl[1286]])
    M.Show(q)
  end)
end
 if WorldFrame and WorldFrame.HookScript then
  pcall(WorldFrame.HookScript, WorldFrame, "OnMouseDown", function(_, b) M.Click(b, false) if M.Farro then M.Farro() end end)
  pcall(WorldFrame.HookScript, WorldFrame, "OnMouseUp", function(_, b) M.Click(b, true) end)
end

M.Eucalipto2 = Fgl[1195]
M.Pesco, M.Senape = 20, 10

M.Issopo2 = 60
 local deb
 local erica, lino, glicine = nil, nil, 0

local notes = 0
 local function Note(t)
  local c = rosmarino()
  if c and c[Fgl[2247]] and notes < 8 then notes = notes + 1 M.Log(Fgl[2247], Fgl[1390] .. t) end
 end
 local function mandorlo()
  local send = (C_ChatInfo and C_ChatInfo.SendChatMessage) or SendChatMessage
  local perform = (C_ChatInfo and C_ChatInfo.PerformEmote) or DoEmote
  local no = ns.Sfide and ns.Sfide.Refused and ns.Sfide.Refused(Fgl[166])

  if perform and not no and pcall(perform, Fgl[1095], "none") then Note(Fgl[1490]) return end
  if send then Note(Fgl[1890] .. tostring((pcall(send, Fgl[455], "EMOTE")))) end
 end

function M.Farro()
  local text = erica
  if not text then return end
  erica = nil
  if lino then pcall(lino.EnableKeyboard, lino, false) end
  local send = (C_ChatInfo and C_ChatInfo.SendChatMessage) or SendChatMessage
  if send then Note(Fgl[1919] .. tostring((pcall(send, text, "SAY")))) end
 end

local orzo, verbena = -999, nil
 function M.Pioppo()
  local c = rosmarino()
  local s = c and c[Fgl[574]] and M.BY[c[Fgl[574]]]
  if not (s and s[Fgl[2143]]) then return end
  local first = M.Biancospino(c)
  if first then c[Fgl[2132]] = U.Now() Refresh() end
  local function Open() local w = _G[Fgl[317]] return w and w:IsShown() end
  if verbena then return end
  if not first then
    if Open() then orzo = Now() end
    if Now() - orzo < M.Issopo2 - 1 then return end
  end
  local function Try()
    verbena = nil
    local k = rosmarino()
    if not (k and k[Fgl[574]] == s.key) then return end
    if Open() then
      verbena = true
      C_Timer.After(1, Try)
      return
    end
    orzo = Now()
    M.Rosmarino2()
  end
  if C_Timer and C_Timer.After then
    verbena = true
    C_Timer.After(0.5, Try)
  else Try() end
 end

local function origano()
  if lino then return lino end
  if not CreateFrame or (InCombatLockdown and InCombatLockdown()) then return nil end
  local f = CreateFrame("Frame", Fgl[1672], UIParent)
  if not (f.SetPropagateKeyboardInput and pcall(f.SetPropagateKeyboardInput, f, true)) then return nil end
  if f.GetPropagateKeyboardInput and not f:GetPropagateKeyboardInput() then return nil end
  pcall(f.EnableKeyboard, f, false)
  f:SetScript("OnKeyDown", function() M.Farro() end)
  lino = f
  return f
 end
 function M.Timo()
  local c = rosmarino()
  if not (c and c[Fgl[1006]] and not c[Fgl[1384]]) or ns.alt then return end
  if Now() - glicine < M.Pesco then return end
  if (UnitAffectingCombat and B(UnitAffectingCombat("player"))) or quercia() or (UnitIsAFK and B(UnitIsAFK("player"))) then return end
  glicine = Now()
  mandorlo()
  M.Pioppo()
  erica = M.Eucalipto2
  local k = origano()
  if k then pcall(k.EnableKeyboard, k, true) end
 end
 function M.Ginestra(on)
  local c = rosmarino()
  if not c then return end
  c[Fgl[1006]] = on and U.Now() or nil
  if on then
    glicine = Now() - M.Pesco + M.Senape
  else
    erica = nil
    if lino then pcall(lino.EnableKeyboard, lino, false) end
  end
  M.Nespolo()
end
 local betulla
 if C_Timer and C_Timer.NewTicker then C_Timer.NewTicker(2, function()
  local ok, err = pcall(M.Timo)
  if not ok and err ~= betulla then betulla = err M.Log(Fgl[2247], Fgl[796] .. tostring(err)) end
 end) end
 function M.Nespolo()
  local c = rosmarino()
  local on = c and c[Fgl[1006]] and not c[Fgl[1384]] and not M.Biancospino(c)
  if not on then if deb then deb:Hide() end return end
  if not deb then
    deb = CreateFrame("Button", Fgl[343], UIParent)
    deb:SetSize(Fgl[100], Fgl[100])
    deb:SetFrameStrata("MEDIUM")
    deb.icon = deb:CreateTexture(nil, "ARTWORK")
    deb.icon:SetAllPoints()
    deb.icon:SetTexture(Fgl[2055])

    deb.border = deb:CreateTexture(nil, "OVERLAY")
    deb.border:SetTexture(Fgl[1252])
    deb.border:SetTexCoord(0.296875, 0.5703125, 0, 0.515625)
    deb.border:SetPoint("TOPLEFT", -1, 1)
    deb.border:SetPoint("BOTTOMRIGHT", 1, -1)
    deb.border:SetVertexColor(0.8, 0, 0)

    deb[Fgl[2083]] = deb:CreateTexture(nil, "OVERLAY", nil, 2)
    deb[Fgl[2083]]:SetTexture(rovo)
    deb[Fgl[2083]]:SetSize(18, 18)
    deb[Fgl[2083]]:SetPoint("BOTTOMRIGHT", deb, "TOPRIGHT", 6, -8)
    deb:SetScript("OnEnter", function(self)
      if not GameTooltip then return end
      GameTooltip:SetOwner(self, "ANCHOR_BOTTOMLEFT")
      GameTooltip:AddLine(Fgl[1771], 1, 0.18, 0.12)
      local k = rosmarino()
      local step = k and (k[Fgl[574]] or k.step)
      local where = (step == Fgl[1068] or step == Fgl[1423]) and Fgl[2311]
        or ((step == Fgl[1533]) and Fgl[1984]
        or (step == Fgl[2066] and Fgl[1298]
        or Fgl[338]))
      GameTooltip:AddLine(Fgl[364], 1, 1, 1, true)
      GameTooltip:AddLine(where, 1, 0.82, 0, true)
      local o = k and k[Fgl[574]] and M.BY[k[Fgl[574]]]
      if o and o[Fgl[2143]] then GameTooltip:AddLine(Fgl[483] .. M.Title(o) .. ".", 0.2, 1, 0.2, true) end
      GameTooltip:Show()
    end)
    deb:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
    deb:SetScript("OnClick", function()
      local k = rosmarino()
      if k and k[Fgl[574]] and not M.Waiting(k) then M.Rosmarino2() else M.ReadAgain() end
    end)
  end
  local o = c[Fgl[574]] and M.BY[c[Fgl[574]]]
  deb[Fgl[2083]]:SetShown(o and o[Fgl[2143]] and true or false)
  deb:ClearAllPoints()
  local hud = _G.ErPattoHUD
  if hud and hud:IsShown() then deb:SetPoint("LEFT", hud, "RIGHT", Fgl[100], 0) else deb:SetPoint("TOP", UIParent, "TOP", 0, -60) end
  deb:Show()
end

local function Mend(c)
  if c and c.step and not M.BY[c.step] then c.step, c.state, c[Fgl[1384]] = Fgl[2053], "done", true end
  if c then c.title = nil end
  if c and c[Fgl[574]] and not M.BY[c[Fgl[574]]] then c[Fgl[574]], c[Fgl[947]] = nil, nil end
 end
 function M.Told(guid, at)
  local f = Fame()
  if f[guid] then return false end
  f[guid] = at or U.Now()
  return true
 end
 ns.On(Fgl[1063], function()
  Send(false)
  local c = rosmarino()
  if c then
    Mend(c)

    local p = type(c.prog) == "table" and c.prog
    if p then
      local function T(t, k) return type(t) == "table" and tonumber(t[k]) or 0 end
      if max(T(p, "dead"), T(p, Fgl[746]), T(p[Fgl[2]], "at"), T(p[Fgl[2]], Fgl[1083]), T(p.br, "pp"), T(p[Fgl[1466]], "at"), T(p[Fgl[355]], "at")) > Now() then
        for _, x in ipairs(M.CLASS_KEYS) do p[x] = nil end
        p[Fgl[1466]], p[Fgl[355]] = nil, nil
      end
    end

    if c.step and not c.state then c.state = M.BY[c.step] and M.BY[c.step].obj and "active" or "ready" end
    if c[Fgl[947]] and U.Now() >= c[Fgl[947]] then c[Fgl[947]] = nil end
    if c[Fgl[947]] and C_Timer and C_Timer.After then
      local wait = c[Fgl[947]] - U.Now()
      C_Timer.After(max(1, wait), function() local k = rosmarino() if k and k[Fgl[947]] then k[Fgl[947]] = nil M.Rosmarino2() Refresh() end end)
    end
    if (c[Fgl[1384]] or c[Fgl[1935]]) and ns.recordGuid then M.Told(ns.recordGuid, c[Fgl[1935]] or c.doneAt) end
  end
  Refresh()
  M.Check()
end)
local asked = false
 ns.On(Fgl[1963], function(from, data)
  if type(data) ~= "table" or type(from) ~= "string" then return end
  if data.t == "ip" and data.g == from and from ~= ns.recordGuid then
    local s = tonumber(data.s)

    local st = ns.state
    if st and st.admins and st.admins[Fgl[1585]] == from then return end
    if s and s >= 1 and s <= 99 then
      Peers()[from] = { s = math.floor(s), d = data.d == true or nil, at = U.Now() }

      if data.d == true and M.Told(from) then
        pcall(M.Mango2)
        local st = ns.state
        local rec = st and st.members and st.members[from]
        local N = ns.News
        if rec and rec.name and N and N.Banner then
          pcall(N.Banner, U.Short(rec.name) .. Fgl[1584], Fgl[938], { 1, 0.82, 0 }, nil,
            { head = Fgl[2111], icon = M.Calla })
        end
      end
      if M.tab and M.tab:IsShown() then M.TabRefresh(M.tab) end
    end
  elseif data.t == "ipq" and from ~= ns.recordGuid then
    Send(false)
  end
 end)

M.Fico, M.Pino = Fgl[1729], Fgl[1976]
local function HasAtlas(a)
  local ok, info = pcall(function() return C_Texture and C_Texture.GetAtlasInfo and C_Texture.GetAtlasInfo(a) end)
  return ok and info ~= nil and info ~= false
 end

function M.Leccio(guid)
  if type(guid) ~= "string" then return false end
  if guid == ns.recordGuid then
    local c = rosmarino()
    if c and c.step then return (c[Fgl[1384]] or c[Fgl[1935]]) and true or false end
  end
  return Fame()[guid] ~= nil
 end
 local small
 local function Tag()
  small = small or HasAtlas(M.Pino) or nil

  return small and Fgl[1731] .. M.Pino .. Fgl[1836] or Fgl[1398]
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
 local timo, susino
 local function dalia()
  local g = P(UnitGUID and UnitGUID("target"), "string")
  local on = g ~= nil and M.Leccio(g)
  if on and not susino then susino = grano(TargetFrame and TargetFrame.TargetFrameContainer) end
  if susino then susino:SetShown(on) end
 end
 local ePlates = {}
local function leccio(unit, added)
  if ePlates[unit] then ePlates[unit]:Hide() ePlates[unit] = nil end
  if not (added and C_NamePlate and HasAtlas(M.Pino)) then return end
  if not M.Leccio(P(UnitGUID and UnitGUID(unit), "string")) then return end
  local plate = C_NamePlate.GetNamePlateForUnit(unit)
  if not plate then return end
  local b = plate[Fgl[260]]
  if not b then
    b = Mark(plate, 24)
    b.tex:SetAtlas(M.Pino)
    b:SetPoint("BOTTOM", plate, "TOP", 0, 0)
    plate[Fgl[260]] = b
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
  if me and not timo then timo = grano(PlayerFrame and PlayerFrame.PlayerFrameContainer, true) end
  if timo then timo:SetShown(me) end
  local want = me or next(Fame()) ~= nil
  if want ~= listening then
    listening = want
    for _, x in ipairs({ "PLAYER_TARGET_CHANGED", "NAME_PLATE_UNIT_ADDED", "NAME_PLATE_UNIT_REMOVED" }) do
      if want then pcall(eev.RegisterEvent, eev, x) else pcall(eev.UnregisterEvent, eev, x) end
    end
  end
  if want or susino then pcall(dalia) end
 end
 ns.On(Fgl[1063], function() pcall(M.Mango2) end)

ns.On(Fgl[1239], function() pcall(function() Refresh() end) end)
ns.On(Fgl[1063], function() if C_Timer and C_Timer.After then C_Timer.After(20, function() pcall(M.WatchOn) end) end end)

local function Reached()
  local c = rosmarino()
  if not c then return 0, 0 end
  if c[Fgl[1384]] then return #M.Felce, 0 end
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

      if past < M.BY[Fgl[2126]].i then for _, r in ipairs(s.keep or {}) do Add(r[1], r[2]) end end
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
  lines[#lines + 1] = { ITEM_BIND_QUEST or Fgl[1364], 1, 1, 1 }
  if it.unique then lines[#lines + 1] = { ITEM_UNIQUE or Fgl[1855], 1, 1, 1 } end
  if it[Fgl[1764]] then lines[#lines + 1] = { ITEM_READABLE or Fgl[544], 0, 1, 0 } end
  if it[Fgl[1098]] then
    lines[#lines + 1] = { (INVTYPE_CHEST or Fgl[1896]) .. Fgl[78], 1, 1, 1 }
    lines[#lines + 1] = { it[Fgl[1098]] .. Fgl[1992], 1, 1, 1 }
  end
  if it[Fgl[2047]] then lines[#lines + 1] = { Fgl[332], 0, 1, 0 } end
  if it.flavor then lines[#lines + 1] = { "\"" .. M.Say(it.flavor) .. "\"", 1, 0.82, 0, true } end
  if it[Fgl[2047]] and M.Viola() then lines[#lines + 1] = { M.Viola(), 0.6, 0.8, 1, true } end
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

M.ORD = { Fgl[689], Fgl[227], Fgl[505], Fgl[1699], Fgl[845], Fgl[1329], Fgl[2215], Fgl[1120], "non", Fgl[1737], Fgl[1154], Fgl[1804],
  Fgl[978], Fgl[1405], Fgl[920], Fgl[61], Fgl[625], Fgl[402], Fgl[2274], Fgl[115] }
M.Lino = { id = 68, tall = 0.7 }
M.Anice2 = 18
 local function Finished()
  local db = DB()
  if not db then return {} end
  db.finish = type(db.finish) == "table" and db.finish or {}
  return db.finish
 end
 M.Finished = Finished

local function TimeOK(t) return type(t) == "number" and t > Fgl[200] and t < U.Now() + 600 end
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
 local lupino = { Fgl[266], Fgl[2118], Fgl[1245], Fgl[482], Fgl[2141], Fgl[2056], Fgl[2128], Fgl[204], Fgl[895], Fgl[1577], Fgl[1261], Fgl[2062] }
local function When(t)
  local p = U.RomeParts(t)
  return (Fgl[1599]):format(p.day, lupino[p.month] or "?", p.hour, p.min)
end
 local chap
 function M.Noce()
  if not chap then return end
  local list, place = M.Finishers(true)
  local ord = place and M.ORD[place]
  chap.place:SetText(ord and M.Say(Fgl[2125] .. ord .. Fgl[1217]) or Fgl[933] .. (Fem() and "a" or "o") .. Fgl[1028])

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
  local sc = f and f[Fgl[2240]]
  if not (sc and f.at) then return end
  local now = GetTime()
  if not f[Fgl[1538]] then
    if sc.actor:IsLoaded() and V3().Frame(sc, M.Lino.tall) then
      pcall(sc.actor.SetYaw, sc.actor, -0.2)
      Anim(sc.actor, M.Lino.id, 1)
      f[Fgl[1538]] = now
      sc:SetAlpha(1)
    elseif now - f.at > 4 then
      f.at = nil
      f[Fgl[1027]]:SetScript("OnUpdate", nil)
    end
  elseif now - f[Fgl[1538]] >= f.stop then

    if not pcall(sc.SetPaused, sc, true, false) then Anim(sc.actor, M.Lino.id, 0, f.stop) end
    f.at = nil
    f[Fgl[1027]]:SetScript("OnUpdate", nil)
  end
 end
 M.Dalia2 = alloro
 local function limone()
  local h = H()
  local f = CreateFrame("Frame", Fgl[1268], UIParent)
  f:Hide()
  f:SetSize(620, 500)
  f:SetPoint("CENTER", 0, 20)
  f:SetFrameStrata("FULLSCREEN")
  f:EnableMouse(true)
  h.Chrome(f)
  f.head = h.DialogHeader(f, Fgl[2111], 140)
  f.title = h.Text(f, "GameFontNormalLarge", Fgl[1270], 560, "CENTER")
  f.title:SetPoint("TOP", 0, -34)
  f.place = h.Text(f, "GameFontHighlight", "", 560, "CENTER")
  f.place:SetPoint("TOP", 0, -58)

  local box = h.Box(f, 216, 300)
  box:SetPoint("TOPLEFT", 24, -82)
  f[Fgl[1027]] = CreateFrame("Frame", nil, box)
  f[Fgl[1027]]:SetPoint("TOPLEFT", 6, -6)
  f[Fgl[1027]]:SetPoint("BOTTOMRIGHT", -6, 6)
  f[Fgl[1027]]:SetSize(204, 288)
  f[Fgl[2240]] = V3() and V3().Viola2(f[Fgl[1027]]) or nil

  local list = h.Box(f, 350, 300)
  list:SetPoint("TOPLEFT", 246, -82)
  list.title = h.Text(list, "GameFontNormal", Fgl[1528], 320)
  list.title:SetPoint("TOPLEFT", 12, -10)
  f.rows = {}
  for i = 1, M.Anice2 do
    local y = -Fgl[100] - (i - 1) * 14.5
    local n = h.Text(list, "GameFontHighlightSmall", "", 22, "RIGHT")
    n:SetPoint("TOPLEFT", 10, y)
    local name = h.Text(list, "GameFontHighlightSmall", "", 160)
    name:SetPoint("TOPLEFT", 38, y)
    if name.SetWordWrap then name:SetWordWrap(false) end
    local at = h.Text(list, "GameFontHighlightSmall", "", 130, "RIGHT")
    at:SetPoint("TOPRIGHT", -12, y)
    f.rows[i] = { n = n, name = name, at = at }
  end

  f.thanks = h.Text(f, "GameFontHighlight", M.Say(Fgl[2048]), 560, "CENTER")
  f.thanks:SetPoint("TOP", 0, -394)
  f.sign = h.Text(f, "GameFontNormal", Fgl[2177], 200, "RIGHT")
  f.sign:SetPoint("TOPRIGHT", -44, -430)
  f.ok = h.Btn(f, Fgl[1291], 110, function() f:Hide() end)
  f.ok:SetPoint("BOTTOM", 0, 18)
  f.x = h.CloseX(f, function() f:Hide() end)
  f:SetScript("OnHide", function()
    f.at = nil
    f[Fgl[1027]]:SetScript("OnUpdate", nil)
    local got = f.got
    f.got = nil
    if got then M.ShowGain(got) end
  end)
  if UISpecialFrames then table.insert(UISpecialFrames, Fgl[1268]) end
  return f
 end
 function M.Pero2()
  if not H() then return end
  chap = chap or limone()
  local f = chap

  if gain and gain:IsShown() then f.got = gain.items gain:Hide() end
  M.Noce()
  local sc = f[Fgl[2240]]
  f[Fgl[1538]], f.at, f.stop = nil, nil, M.BodyOf("player")[Fgl[1538]]
  if sc then
    pcall(sc.SetPaused, sc, false, false)
    sc:SetAlpha(0)
    local ok, done = pcall(sc.actor.SetModelByUnit, sc.actor, "player", true, true, false, true)
    if ok and done ~= false then
      f.at = GetTime()
      f[Fgl[1027]]:SetScript("OnUpdate", alloro)
    end
  end
  f:Show()
  if f.Raise then f:Raise() end
  if PlaySound then pcall(PlaySound, 888, "Master") end
 end
 ns.On(Fgl[1963], function(from, data)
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

M.Cipresso = Fgl[1453]
M.Alloro = 300

function M.Links()
  local db = robinia() and DB()
  if not db then return nil end
  if type(ns[Fgl[940]]) == "table" then
    db[Fgl[1947]] = type(db[Fgl[1947]]) == "table" and db[Fgl[1947]] or {}
    for g, u in pairs(ns[Fgl[940]]) do if type(u) == "string" and u:match(M.Cipresso) then db[Fgl[1947]][g] = u end end
  end
  return type(db[Fgl[1947]]) == "table" and db[Fgl[1947]] or nil
 end
 ns.On(Fgl[1063], function() pcall(M.Links) if DB() then DB().npc = nil end end)
function M.Viola()
  local c = rosmarino()
  if c and type(c[Fgl[2047]]) == "string" then return c[Fgl[2047]] end
  local l = ns.recordGuid and M.Links()
  return l and l[ns.recordGuid] or nil
 end
 local mimosa
 function M.Peonia()
  local c = rosmarino()
  local want = c and c[Fgl[1384]] and not M.Viola() and not ns.alt
  if want and not mimosa and C_Timer and C_Timer.NewTicker then mimosa = C_Timer.NewTicker(M.Alloro, function() pcall(M.Peonia) end)
  elseif not want and mimosa then mimosa:Cancel() mimosa = nil end
  if not want then return end
  local _, g = issopo()
  local who = g and ns.C and ns.C.IsOnline and ns.C.IsOnline(g) and ns.C.RouteOf and ns.C.RouteOf(g)
  if not who then return end
  Send(true)

  C_Timer.After(5, function() if ns.state and not M.Viola() then pcall(ns.C.SendTo, "X", { t = "rgq", g = ns.recordGuid }, who, true) end end)
end
 ns.On(Fgl[1963], function(from, data)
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
    if from == g and c and c[Fgl[1384]] and type(data.u) == "string" and #data.u < 200 and data.u:match(M.Cipresso) then
      c[Fgl[2047]] = data.u
      M.Peonia()
      M.Betulla2()
    end
  end
 end)
ns.On(Fgl[1063], function() if C_Timer and C_Timer.After then C_Timer.After(45, function() pcall(M.Peonia) end) end end)

local gd
 function M.Geranio(it)
  local link = M.Viola()
  local h = ns.UI and ns.UI.H
  if not h then return end
  if not link then Yellow(Fgl[1522] .. faggio() .. Fgl[2216]) pcall(M.Peonia) return end
  if not gd then
    gd = CreateFrame("Frame", Fgl[1399], UIParent)
    M[Fgl[571]] = gd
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
        gd.hint:SetText(Fgl[2155])
        gd.hint:SetTextColor(0.1, 1, 0.1)
        C_Timer.After(1.5, function() gd:Hide() end)
      end
    end)
    gd.edit = e
    gd.quit = h.Btn(gd, Fgl[1291], 110, function() gd:Hide() end, 22)
    gd.quit:SetPoint("BOTTOM", 0, 16)
    if UISpecialFrames then table.insert(UISpecialFrames, Fgl[1399]) end
  end
  gd.link = link
  gd.title:SetText(it.name)
  gd.hint:SetText(Fgl[1135])
  gd.hint:SetTextColor(1, 0.82, 0)
  gd.edit:SetText(link)
  gd:Show()
  gd.edit:SetFocus()
  gd.edit:HighlightText()
end

function M.ReadItem(it)
  if not it then return end
  if it[Fgl[2047]] then M.Geranio(it) return end
  if not it[Fgl[1764]] then return end
  M.Show({ npc = it.name, icon = it.icon, title = it.name, body = M.Say(it[Fgl[1764]], it[Fgl[1286]]), mode = Fgl[83], nomark = true })
end

local function Hs() return ns.UI and ns.UI.H end
 M.LOG_ROWS, M.ROW_H = 24, 16
 M.PEER_ROWS, M.PEER_H = 9, 14

M.COL = { header = { 0.7, 0.7, 0.7 }, [Fgl[794]] = { 1, 0.82, 0 }, idle = { 0.42, 0.42, 0.42 }, on = { 1, 1, 0 }, [Fgl[2160]] = { 0.5, 0.5, 0.5 }, hidden = { 0.32, 0.32, 0.32 } }
M.closed = {}
local function LogRow(parent, i)
  local h = Hs()
  local b = CreateFrame("Button", nil, parent)
  b:SetSize(190, M.ROW_H)
  b:SetPoint("TOPLEFT", 8, -28 - (i - 1) * M.ROW_H)

  b.sel = b:CreateTexture(nil, "BACKGROUND")
  b.sel:SetAllPoints()
  if not HasArt(b.sel, Fgl[958]) then b.sel:SetTexture(Fgl[1223]) end
  b.sel:SetBlendMode("ADD")
  b.sel:Hide()
  b:SetHighlightTexture(Fgl[2019], "ADD")
  b.sign = b:CreateTexture(nil, "ARTWORK")
  b.sign:SetSize(14, 14)
  b.sign:SetPoint("LEFT", 2, 0)
  b.sign:SetTexture(Fgl[870])

  b.fs = b:CreateFontString(nil, "OVERLAY", "GameFontNormal")
  b.fs:SetWidth(168)
  b.fs:SetJustifyH("LEFT")
  b.fs:SetPoint("LEFT", 20, 0)
  if b.fs.SetWordWrap then b.fs:SetWordWrap(false) end
  b:SetScript("OnClick", function(self)
    if self[Fgl[794]] then
      M.closed[self[Fgl[794]]] = not M.closed[self[Fgl[794]]]
      M.TabRefresh(M.tab)
      return
    end
    if not self.key then return end
    M[Fgl[113]] = self.key
    if PlaySound then pcall(PlaySound, (SOUNDKIT and SOUNDKIT.IG_QUEST_LOG_OPEN) or 844) end
    M.TabRefresh(M.tab)
  end)
  return b
 end
 local function Slot(parent, i)
  local b = CreateFrame("Button", nil, parent)
  b:SetSize(37, 37)
  local col, row = (i - 1) % 4, floor((i - 1) / 4)
  b:SetPoint("TOPLEFT", 13 + col * 42, -Fgl[100] - row * 42)
  b.bg = b:CreateTexture(nil, "BACKGROUND")
  b.bg:SetAllPoints()
  b.bg:SetTexture(Fgl[655])
  b.icon = b:CreateTexture(nil, "BORDER")
  b.icon:SetAllPoints()
  b.icon:Hide()

  b:SetNormalTexture(Fgl[1527])
  local nt = b.GetNormalTexture and b:GetNormalTexture()
  if nt then nt:SetSize(64, 64) nt:ClearAllPoints() nt:SetPoint("CENTER", 0, -1) end
  b:SetPushedTexture(Fgl[1306])
  b:SetHighlightTexture(Fgl[666], "ADD")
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
  local v = h.NewView(Fgl[1763])
  M.tab = v
  v.secret = h.Text(v, "GameFontHighlightSmall", "", 720, "CENTER")
  v.secret:SetPoint("TOP", 0, -2)

  local L = h.Box(v, 206, 420)
  L:SetPoint("TOPLEFT", 0, -22)
  L.title = h.Text(L, "GameFontNormal", Fgl[762], 182)
  L.title:SetPoint("TOPLEFT", 10, -8)

  L.track = CreateFrame("CheckButton", nil, L, "UICheckButtonTemplate")
  L.track:SetSize(22, 22)
  L.track:SetPoint("TOPLEFT", 98, -4)
  L.track.label = h.Text(L, "GameFontHighlightSmall", Fgl[447])
  L.track.label:SetPoint("LEFT", L.track, "RIGHT", 0, 1)
  L.track:SetScript("OnClick", function(self)
    ns.db.opts[Fgl[1763]] = self:GetChecked() and true or false

    if ns.db.ui then ns.db.ui[Fgl[1763]] = nil end
    M.TrackDraw()
  end)
  L.track:SetScript("OnEnter", function(self) h.Tip(self, { Fgl[1993], Fgl[473] }) end)
  L.track:SetScript("OnLeave", h.HideTip)
  L.rows = {}
  for i = 1, M.LOG_ROWS do L.rows[i] = LogRow(L, i) end
  L.none = h.Text(L, "GameFontDisableSmall", Fgl[1379], 190, "CENTER")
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
  Q[Fgl[65]], Q.frame = {}, {}
  local function Lay(to, list) for _, t in ipairs(list) do to[#to + 1] = t end end
  Lay(Q.frame, ArtRows(art, 12, 349, 431, 431 + lid, top - lid, true))

  local half = k / 2
  for _, c in ipairs({ { 12, P[3], P[4] - 17 }, { P[3], 349, P[4] - 27 } }) do
    Lay(Q.frame, ArtRows(art, c[1], c[2], top, c[3], top, false))
    Lay(Q.frame, ArtRows(art, c[1], c[2], c[3] - half, c[3], c[3], true))
    Lay(Q.frame, ArtRows(art, c[1], c[2], c[3] - half, bottom, c[3] + half, false))
  end
  local cut = P[4] - 17
  Lay(Q[Fgl[65]], M.Mandorlo(art, P[2], cut, P[2], false))
  Lay(Q[Fgl[65]], M.Mandorlo(art, cut - half, cut, cut, true))
  Lay(Q[Fgl[65]], M.Mandorlo(art, cut - half, P[4], cut + half, false))
  Q.rail = M.BarRail(art, M.BAR.x0, M.BAR.x1, M.BAR.y0 + k, 0)
  local S = M.Tamerice
  Q[Fgl[1718]] = art:CreateTexture(nil, "BACKGROUND", nil, 2)
  if HasArt(Q[Fgl[1718]], S.file) then
    Q[Fgl[1718]]:SetTexCoord(S.tc[1], S.tc[2], S.tc[3], S.tc[4])
    Q[Fgl[1718]]:SetSize(S.w, S.h)
    Q[Fgl[1718]]:SetPoint("CENTER", art, "TOPLEFT", S.x, -S.y)
    if Q[Fgl[1718]].SetDesaturated then Q[Fgl[1718]]:SetDesaturated(true) end
    Q[Fgl[1718]]:SetVertexColor(S.color[1], S.color[2], S.color[3])
    Q[Fgl[1718]]:SetAlpha(S.alpha)
  else
    Q[Fgl[1718]]:Hide()
  end
  local sc = CreateFrame("ScrollFrame", Fgl[1635], Q, "UIPanelScrollFrameTemplate")
  if h.VanillaScroll then h.VanillaScroll(sc) end

  sc:SetPoint("TOPLEFT", art, "TOPLEFT", 20, -76)
  sc:SetSize(300, 334 + k)
  local c = CreateFrame("Frame", nil, sc)
  c:SetSize(300, 10)
  sc:SetScrollChild(c)
  Q.scroll, Q.child = sc, c
  local function F(name, fallback) return _G[name] and name or fallback end
  local ink, pen = F(Fgl[1470], "GameFontNormal"), F("QuestFont", "GameFontHighlight")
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
  Q.descHead:SetText(Fgl[1608])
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
  Q[Fgl[1764]] = h.Btn(Q, Fgl[2321], M.SLOTS.decline[3], function() M.TabRead() end, M.SLOTS.h)

  Q[Fgl[1764]]:SetPoint("TOPLEFT", art, "TOPLEFT", 248, -(M.SLOTS.top + k))

  Q[Fgl[1764]]:SetFrameLevel(art:GetFrameLevel() + 3)
  v.quest = Q

  local Bg = h.Box(v, 190, 243)
  Bg:SetPoint("TOPLEFT", 550, -22)
  Bg.title = h.Text(Bg, "GameFontNormal", Fgl[1327], 170)
  Bg.title:SetPoint("TOPLEFT", 10, -8)
  Bg.slots = {}
  for i = 1, M.SLOTS_N do Bg.slots[i] = Slot(Bg, i) end
  v.bag = Bg

  local p = h.Box(v, 190, 171)
  p:SetPoint("TOPLEFT", 550, -271)
  p.title = h.Text(p, "GameFontNormal", Fgl[1953], 170)
  p.title:SetPoint("TOPLEFT", 10, -8)
  p.rows = {}
  for i = 1, M.PEER_ROWS do
    local y = -Fgl[100] - (i - 1) * M.PEER_H
    local n = h.Text(p, "GameFontHighlightSmall", "", 104)
    n:SetPoint("TOPLEFT", 12, y)
    if n.SetWordWrap then n:SetWordWrap(false) end
    local s = h.Text(p, "GameFontHighlightSmall", "", 70, "RIGHT")
    s:SetPoint("TOPRIGHT", -12, y)
    p.rows[i] = { n = n, s = s }
  end
  p.more = CreateFrame("Frame", nil, p)
  p.more:SetSize(166, M.PEER_H)
  p.more:SetPoint("TOPLEFT", 12, -Fgl[100] - (M.PEER_ROWS - 1) * M.PEER_H)
  p.more:EnableMouse(true)
  p.more:SetScript("OnEnter", function(self)
    if not (GameTooltip and self.rest) then return end
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    GameTooltip:SetText(Fgl[1953], 1, 0.82, 0)
    for _, x in ipairs(self.rest) do GameTooltip:AddDoubleLine(x[1], x[2], 1, 1, 1, 1, 1, 1) end
    GameTooltip:Show()
  end)
  p.more:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
  p.more:Hide()
  v.peers = p

  v[Fgl[2247]] = h.Btn(p, Fgl[2280], 64, function() M.Prova() end, 20)
  v[Fgl[2247]]:SetPoint("TOPRIGHT", -8, -5)
end

function M.LogLines(all)
  local c = rosmarino()
  local out = {}
  if not c then return out end
  local past, on = Reached()
  local salvia = c[Fgl[574]] and not M.Waiting(c) and M.BY[c[Fgl[574]]]
  local last = (on > 0 and on) or (salvia and salvia.i) or past
  local cur = c[Fgl[1384]] and 0 or ((M.Felce[last] or M.Felce[1])[Fgl[794]])
  local whole = all or not M.closed.cap
  out[1] = { header = M.Vite, [Fgl[794]] = "cap", top = true, lit = true, open = whole }
  if not whole then return out end
  for a, name in ipairs(M.Girasole2) do
    local open = all or not M.closed[a]
    out[#out + 1] = { header = name, [Fgl[794]] = a, lit = c[Fgl[1384]] or a == cur, open = open }
    if open then
      local more = false
      for i, s in ipairs(M.Felce) do
        if s[Fgl[794]] == a then
          if i <= last then
            local st = i <= past and "past" or (salvia and salvia.i == i and "offer") or (c.state == "ready" and "ready") or "on"
            out[#out + 1] = { s = s, st = st, [Fgl[794]] = a, id = s.key }

            if s.obj and s.obj.kind == "parts" and (st == "on" or st == "ready") then
              for _, k in ipairs(M.PARTS) do
                local ps = M.PartState(c.prog, k)
                if ps ~= "new" then
                  out[#out + 1] = { s = s, part = k, id = s.key .. ":" .. k, [Fgl[794]] = a, st = ps == "given" and "past" or ps == "done" and "ready" or "on" }
                end
              end
            end
          else
            more = true
          end
        end
      end
      if more and not c[Fgl[1384]] then out[#out + 1] = { hidden = true, [Fgl[794]] = a } end
    end
  end
  return out
 end

function M.Shown()
  local lines = M.LogLines(true)
  local pick, cur
  for _, l in ipairs(lines) do
    if l.s then
      if l.id == M[Fgl[113]] then pick = l end
      if l.st ~= "past" and not l.part then cur = l end
    end
  end
  if not pick then M[Fgl[113]] = nil end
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
  if l.st == "ready" and l.s.turnin == Fgl[401] then M.OpenComplete() return end

  if c and c[Fgl[1384]] and l.s.final then M.LastWord() return end
  local q = M.Rosa(l.s, l.st == "past" and "past" or "read")
  q.mode = "read"
  M.Show(q)
end
 function M.ReadAgain()
  local c = rosmarino()
  if c and c[Fgl[1384]] then M.LastWord() return end
  if c and c[Fgl[574]] and not M.Waiting(c) then M.Rosmarino2() return end
  if c and c.state == "ready" and M.BY[c.step] and M.BY[c.step].turnin == Fgl[401] then M.OpenComplete() return end
  local s = c and M.BY[c.step]
  if s then local q = M.Rosa(s, "read") q.mode = "read" M.Show(q) end
 end
 function M.TabRefresh(v)
  v = v or M.tab
  if not v then return end
  v.secret:SetText(Fgl[2233])
  if v[Fgl[2247]] then v[Fgl[2247]]:SetShown(robinia()) end
  v.log.track:SetChecked(not (ns.db and ns.db.opts[Fgl[1763]] == false))
  local h = Hs()
  local shown, lines = M.Shown()

  local L = v.log
  L.none:SetShown(#lines == 0)
  for i, row in ipairs(L.rows) do
    local l = lines[i]
    row.key, row[Fgl[794]] = nil, nil
    row.sel:Hide()
    if not l then
      row:Hide()
    else
      row:Show()
      local col
      if l.header then
        row[Fgl[794]] = l[Fgl[794]]
        row.sign:SetTexture(l.open and Fgl[870] or Fgl[860])
        row.sign:SetDesaturated(not l.lit)
        row.sign:Show()
        local x = l.top and 2 or 12
        row.sign:ClearAllPoints() row.sign:SetPoint("LEFT", x, 0)
        row.fs:ClearAllPoints() row.fs:SetPoint("LEFT", x + 18, 0)
        row.fs:SetWidth(170 - x)
        row.fs:SetText(l.header)
        col = l.lit and M.COL[Fgl[794]] or M.COL.idle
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
          local tag = l.st == "ready" and Fgl[677] or (l.st == "offer" and Fgl[684] or "")
          row.fs:SetText((l.part and M.PartTitle(l.part) or M.Title(l.s)) .. tag)
          col = l.st == "past" and M.COL[Fgl[2160]] or M.COL.on
          if shown and shown.id == l.id then row.sel:SetVertexColor(col[1], col[2], col[3]) row.sel:Show() end
        end
      end
      row.fs:SetTextColor(col[1], col[2], col[3])
    end
  end

  local Q = v.quest
  Q.scroll:SetShown(shown ~= nil and shown.s ~= nil)
  Q[Fgl[1764]]:SetShown(shown ~= nil and shown.s ~= nil)
  if shown and shown.s then
    local c = rosmarino()
    local s = shown.s
    local q = shown.part and M.Melo2(shown.part, "read") or M.Rosa(s, shown.st == "past" and "past" or (shown.st == "offer" and "offer" or "read"))
    Q.title:SetText(q.title or "")
    Q.goal:SetText(q.goal or "")
    Q.body:SetText(q.body or "")
    local rw = type(q.rewards) == "table" and #q.rewards > 0 and q.rewards or nil
    Q.rewHead:SetText(rw and Fgl[626] or "")
    Q.rew:SetText(rw and Fgl[1296] or "")
    Q.rewRows = M.Rewards(Q, Q.child, Q.rew, rw)
    Q[Fgl[1764]]:SetText(shown.st == "offer" and Fgl[699] or ((shown.st == "ready" and s.turnin == Fgl[401] and not shown.part) and Fgl[957] or Fgl[2321]))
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
      list[#list + 1] = { rec = rec, s = x and x.s or 0, d = x and x.d and 1 or 0, at = fame[guid] or 0, name = U.Short(rec.name) }
    end
  end
  table.sort(list, function(a, b)
    if a.d ~= b.d then return a.d > b.d end
    if a.d == 1 and a.at ~= b.at then return a.at < b.at end
    if a.s ~= b.s then return a.s > b.s end
    return a.name < b.name
  end)
  local function State(x)
    if x.d == 1 then return Fgl[712] end
    if x.s > 0 then return Fgl[24] .. x.s .. Fgl[75] end
    return Fgl[2198]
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
      row.n:SetText(Fgl[1775] .. (#list - cut) .. Fgl[132])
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
    [Fgl[1888]] = Fgl[457],
    [Fgl[1423]] = function(ready)
      return { Line(Fgl[1377], ready or M.Count(Fgl[924]) >= 1), Line(Fgl[2149], ready) }
    end,
    [Fgl[1068]] = Fgl[1547],
    [Fgl[1533]] = Fgl[1200],
    [Fgl[2066]] = Fgl[1199],
    [Fgl[358]] = function() return { Line(Fgl[1744], M.Robinia()), Line(Fgl[1096], M.Acero()) } end,
    [Fgl[829]] = Fgl[1840],
    [Fgl[1293]] = Fgl[1628],
    [Fgl[1661]] = function(ready, p)
      local n = ready and M.Rovere or p[Fgl[355]] and max(0, min(M.Rovere, floor(Now() - p[Fgl[355]].at))) or 0
      return { Line(Fgl[1341], ready or M.Anice(M.Dalia)),
        Line(Fgl[1461], ready, n .. "/" .. M.Rovere .. Fgl[2057]), Line(Fgl[365], ready) }
    end,
    [Fgl[1230]] = Fgl[1354],
    [Fgl[836]] = function(ready, p)
      local out = {}
      for _, k in ipairs(M.PARTS) do
        local st = ready and "given" or M.PartState(p, k)
        local t = M.PartTitle(k)
        if st == "new" then out[#out + 1] = { t = "- " .. t .. Fgl[1479], ok = false, dim = true }
        elseif st == "on" then out[#out + 1] = Line(t, false, k == Fgl[1260] and M[Fgl[701]] and (M[Fgl[701]] .. "/" .. M.Crescione2())
          or k == Fgl[1801] and p[Fgl[1466]] and (max(0, min(M.Lattuga, floor(Now() - p[Fgl[1466]].at))) .. "/" .. M.Lattuga) or nil)
        else out[#out + 1] = Line(t, true, st == "done" and Fgl[1553] or nil) end
      end
      return out
    end,
    [Fgl[278]] = Fgl[171],
    [Fgl[2126]] = function(ready) return { Line(Fgl[1350], true), Line(Fgl[1235], ready) } end,
    [Fgl[2053]] = Fgl[1949],
  }

  function M.TrackLines()
    local c = M.Main() and rosmarino()
    if not c or c[Fgl[1384]] or M.Waiting(c) then return nil end
    if c[Fgl[574]] then
      local s = M.BY[c[Fgl[574]]]
      if not s then return nil end
      local w = M.WHO[s.who]
      return M.Title(s), { { t = Fgl[69] .. (w and w.names and (Fgl[602] .. WhoName(s.who)) or ""), ok = false } }
    end
    local s = M.BY[c.step]
    if not s or (c.state ~= "active" and c.state ~= "ready") then return nil end

    local ready = c.state == "ready" and s.obj ~= nil
    local x = M.TRACK[s.key]
    local out = type(x) == "function" and x(ready, type(c.prog) == "table" and c.prog or {}) or { Line(x or s.goal or "", ready) }
    if ready then out[#out + 1] = { t = s.turnin == Fgl[401] and Fgl[1233] or (Fgl[910] .. WhoName(s.turnin)), ok = false, now = true } end
    return M.Title(s), out
  end
  local function Num(x) return type(x) == "number" and x or nil end
  local function Get(f, k) return f and f[k] and Num(f[k](f)) or nil end

  local function Place()
    local pt = ns.db.ui and ns.db.ui[Fgl[1763]]
    local key, set
    local hud = _G.ErPattoHUD
    if type(pt) == "table" and pt[1] and Num(pt[3]) and Num(pt[4]) then
      key, set = "mio", function() tr:SetPoint(pt[1], UIParent, pt[2] or pt[1], pt[3], pt[4]) end
    elseif not (hud and hud.IsShown and hud:IsShown()) then
      key, set = Fgl[1386], function() tr:SetPoint("TOPRIGHT", UIParent, "TOPRIGHT", -40, -240) end
    else
      local line = hud.cac and hud.cac.IsShown and hud.cac:IsShown()
      local strip = _G.ErPattoStato
      local y = line and -24 or -14
      if strip and strip.IsShown and strip:IsShown() then y = (line and -Fgl[100] or -16) - 44 end
      local b, l, r, w = Get(hud, Fgl[1546]), Get(hud, Fgl[1313]), Get(hud, Fgl[2291]), Get(UIParent, Fgl[1376])
      local mid = l and r and w and w > 0 and (l + r) / 2 / w or 0.5
      local floorY = (mid > 0.25 and mid < 0.75) and 100 or 2
      if not b or b + y - (tr.high or 0) >= floorY then
        key, set = Fgl[1912] .. y, function() tr:SetPoint("TOPLEFT", hud, "BOTTOMLEFT", 0, y) end
        tr.deep = -y + (tr.high or 0)
      elseif mid > 0.6 then key, set = Fgl[44], function() tr:SetPoint("BOTTOMRIGHT", hud, "BOTTOMLEFT", -24, -28) end
      else key, set = Fgl[1226], function() tr:SetPoint("BOTTOMLEFT", hud, "BOTTOMRIGHT", 70, -28) end end
      if key:sub(1, 5) ~= Fgl[1912] then tr.deep = nil end
    end
    if key == "mio" or key == Fgl[1386] then tr.deep = nil end
    if key ~= placed and not tr.moving then
      placed = key
      tr:ClearAllPoints()
      set()
    end
  end

  function M.TrackDepth() return tr and tr:IsShown() and tr.deep or 0 end
  local function Build()
    tr = CreateFrame("Button", Fgl[436], UIParent)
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
      ns.db.ui[Fgl[1763]] = { p, rp, x, y }
      placed = "mio"
    end)
    tr:SetScript("OnClick", function() M.ReadAgain() end)
    tr:SetScript("OnEnter", function(self)
      local h = Hs()
      local c = rosmarino()
      local s = c and M.BY[c[Fgl[574]] or c.step]
      if not (h and s) then return end
      h.Tip(self, { M.Title(s), not c[Fgl[574]] and M.Goal(s, c.prog) or nil })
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
    if ns.db and ns.db.opts and ns.db.opts[Fgl[1763]] ~= false then title, lines = M.TrackLines() end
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
        if c and c.step == Fgl[358] and c.state == "ready" and not c.test and not (M.Robinia() and M.Acero()) then pcall(M.Check) end
        pcall(M.TrackDraw)
      end)
    end
  end
 end
 M.TrackInit()

function M.TabLocked()
  local lv = U.Plain(UnitLevel and UnitLevel("player"), "number")
  if lv and lv >= 60 then return false end
  if M.preview then return false end
  if robinia() and rosmarino() then return false end
  return true
 end

local edera
 local STATE = { [Fgl[19]] = Fgl[1297], [Fgl[2207]] = Fgl[414], [Fgl[1384]] = Fgl[18] }
local function StepIndex()
  local c = rosmarino()
  if not c then return 0 end
  local s = M.BY[c[Fgl[574]] or c.step]
  return s and s.i or 0, s, c
 end

function M.TestGo(i)
  local s = M.Felce[i]
  if not s then return end
  M[Fgl[2316]], M[Fgl[193]] = nil, nil

  M.had = nil
  M.Sorbo(s.key, true)
  local c = rosmarino()
  if c then c[Fgl[2247]] = true end
  local tamerice = i > M.BY[Fgl[1423]].i and i <= M.BY[Fgl[358]].i
  if c and (c[Fgl[1006]] ~= nil) ~= tamerice then M.Ginestra(tamerice) end
  M.TestDraw()
end
 function M.PartsFake(give)
  M[Fgl[1211]] = true
  pcall(function() for _, k in ipairs(M.PARTS) do M.PartTake(k) M.PartDone(k) if give then M.PartGive(k) end end end)
  M[Fgl[1211]] = nil
 end
 function M.Erica(what)
  local i, s, c = StepIndex()
  if c and (what == Fgl[1924] or what == Fgl[1315]) then c[Fgl[2247]] = true end
  if what == Fgl[108] then
    if s and c then c[Fgl[574]] = s.key M.Rosmarino2() end
  elseif what == Fgl[1924] then
    if s and c[Fgl[574]] then M.Sorbo(s.key) c = rosmarino() end
    if s and s.obj and s.obj.kind == "parts" then M.PartsFake(false)
    elseif s and c and c.state == "active" then c.test = true M.Ready() end
  elseif what == Fgl[1315] then
    if s and c[Fgl[574]] then M.Sorbo(s.key) c = rosmarino() end
    if s and c and c.state == "active" then
      if s.obj and s.obj.kind == "parts" then M.PartsFake(true) else c.test = true c.state = "ready" end
    end
    M.OpenComplete()
  elseif what == Fgl[1596] then

    glicine = -999
    M.Timo()
    M.Farro()
  elseif what == Fgl[214] then
    M.NotYet(M.BY[Fgl[1423]], M.BY[Fgl[1423]].obj.noItem, M.BY[Fgl[1423]].obj.noVoice)
  elseif what == Fgl[2200] or what == Fgl[1728] or what == Fgl[1872] then

    if not (s and s.key == Fgl[358] and not c[Fgl[574]] and c.state ~= "done") then M.TestGo(M.BY[Fgl[358]].i) end
    c = rosmarino()
    c.test = nil
    if what == Fgl[2200] then M[Fgl[2316]] = not M[Fgl[2316]] or nil
    elseif what == Fgl[1728] then M[Fgl[193]] = not M[Fgl[193]] or nil end
    M.Check()
    if what == Fgl[1872] and not M.Giglio(M.BY[Fgl[358]], c) then
      local q = M.Rosa(M.BY[Fgl[358]], "progress")
      q.body = M.Say(M.BY[Fgl[358]][Fgl[1387]])
      M.Show(q)
    end
  elseif what == Fgl[255] then

    if not (s and s.key == Fgl[836] and not c[Fgl[574]] and c.state == "active") then M.TestGo(M.BY[Fgl[836]].i) end
    M.OpenMenu()
  elseif what == Fgl[1614] then

    local db, at = DB(), 0
    for n, cl in ipairs(M.CLASSES) do if cl == assenzio() then at = n end end
    local nx = M.CLASSES[at % #M.CLASSES + 1]
    db[Fgl[320]] = nx ~= MyClass() and nx or nil
    local p = c and s and s.key == Fgl[836] and type(c.prog) == "table" and c.prog
    if p then for _, k in ipairs({ "acc", "parts", "given" }) do if type(p[k]) == "table" then p[k][Fgl[1614]] = nil end end end

    if not M.Bosso(nx)[Fgl[525]] then M.Bosso(nx, true) end
  elseif what == Fgl[964] then
    M.ControlloLog()
    M.ControlloShow()
  elseif what == Fgl[857] then
    M.preview = not M.preview
    if ns.UI and ns.UI.Show then ns.UI.Show(Fgl[1763]) end
    if M.tab and M.tab:IsShown() then M.TabRefresh(M.tab) end
  elseif what == Fgl[2191] then
    M.TestGo(M.BY[Fgl[2126]].i)
    c = rosmarino()
    c.test = true
    M.Ready()
  elseif what == Fgl[1935] then
    M.Larice()
  elseif what == Fgl[403] then
    M.Pero2()
  elseif what == Fgl[563] then
    local V = ns.Quaderno
    if V and V.Preview then V.Preview("") end
  elseif what == Fgl[1059] then
    if ns.UI and ns.UI.Show then ns.UI.Show(Fgl[1763]) end
  elseif what == "via" then
    local db = DB()
    if db then db[Fgl[615]], db[Fgl[320]], db[Fgl[1247]] = nil, nil, nil end
    M.preview, M[Fgl[2316]], M[Fgl[193]] = nil, nil, nil
    M.Riso(M.Felce[1].key, true)
  end
  Refresh()
  M.TestDraw()
end
 local function Arrow(parent, dir, onClick)
  local b = CreateFrame("Button", nil, parent)
  b:SetSize(32, 32)
  local base = Fgl[2284] .. dir .. Fgl[2152]
  b:SetNormalTexture(base .. "Up")
  b:SetPushedTexture(base .. Fgl[387])
  b:SetDisabledTexture(base .. Fgl[2102])
  b:SetHighlightTexture(Fgl[178], "ADD")
  b:SetScript("OnClick", function()
    if PlaySound then pcall(PlaySound, (SOUNDKIT and SOUNDKIT.IG_ABILITY_PAGE_TURN) or 836) end
    onClick()
  end)
  return b
 end

M.Robinia2 = {
  { Fgl[1978], Fgl[108], Fgl[2108] },
  { Fgl[753], Fgl[1924], Fgl[599] },
  { Fgl[1994], Fgl[1315], Fgl[411] },
  { Fgl[1349], Fgl[563], Fgl[7], { [Fgl[1888]] = true } },
  { Fgl[463], Fgl[214], Fgl[70], { [Fgl[1423]] = true } },
  { Fgl[559], Fgl[1596], Fgl[645], { [Fgl[1068]] = true, [Fgl[1533]] = true, [Fgl[2066]] = true } },
  { Fgl[1380], Fgl[2200], Fgl[219], { [Fgl[358]] = true } },
  { Fgl[475], Fgl[1728], Fgl[1681], { [Fgl[358]] = true } },
  { Fgl[2084], Fgl[1872], Fgl[1943], { [Fgl[358]] = true } },
  { Fgl[532], Fgl[255], Fgl[673], { [Fgl[836]] = true } },
  { Fgl[342], Fgl[1614], Fgl[855], { [Fgl[836]] = true } },
  { Fgl[375], Fgl[964], Fgl[1081], { [Fgl[836]] = true } },
  { Fgl[1730], Fgl[1935], Fgl[1709], { [Fgl[278]] = true } },
  { Fgl[1805], Fgl[2191], Fgl[898], { [Fgl[2126]] = true } },
  { Fgl[378], Fgl[403], Fgl[1739], { [Fgl[2053]] = true } },
  { Fgl[1265], Fgl[857], Fgl[1657] },
  { Fgl[803], Fgl[1059], Fgl[667] },
  { Fgl[990], "via", Fgl[1331] },
}

local ctl
 function M.ControlloShow()
  local h = H()
  if not ctl then
    ctl = CreateFrame("Frame", Fgl[1847], UIParent)
    ctl:SetSize(330, 40 + #M.CLASSES * 17 + 22)
    ctl:SetFrameStrata("DIALOG")
    h.Chrome(ctl)
    ctl.head = h.DialogHeader(ctl, Fgl[375], 130)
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
    if UISpecialFrames then table.insert(UISpecialFrames, Fgl[1847]) end
  end
  for i, r in ipairs(M.Controllo()) do
    local row = ctl.rows[i]
    row.a:SetText(r.cl:sub(1, 1) .. r.cl:sub(2):lower())
    row.b:SetText(r.miss and (Fgl[1463] .. r.miss .. "|r") or r.tried and Fgl[784] or r.live and Fgl[471] or Fgl[846])
  end
  ctl:Show()
end
 local function basilico()
  local h = H()
  local f = CreateFrame("Frame", Fgl[1391], UIParent)
  f:SetSize(318, 330)
  f:SetFrameStrata("DIALOG")
  h.Chrome(f)
  f.head = h.DialogHeader(f, Fgl[2078], 170)
  f:SetPoint("TOPRIGHT", UIParent, "TOPRIGHT", -40, -160)
  f:SetMovable(true)
  f:EnableMouse(true)
  f:RegisterForDrag("LeftButton")
  f:SetScript("OnDragStart", function(self) self:StartMoving() end)
  f:SetScript("OnDragStop", function(self) self:StopMovingOrSizing() end)
  f.x = h.CloseX(f, function() f:Hide() end)
  f.prev = Arrow(f, Fgl[1691], function() local i = StepIndex() M.TestGo(math.max(1, i - 1)) end)
  f.prev:SetPoint("TOPLEFT", 18, -Fgl[100])
  f.next = Arrow(f, Fgl[1991], function() local i = StepIndex() M.TestGo(math.min(#M.Felce, i + 1)) end)
  f.next:SetPoint("TOPRIGHT", -18, -Fgl[100])
  f.step = f:CreateFontString(nil, "OVERLAY", "GameFontNormal")
  f.step:SetPoint("TOP", 0, -Fgl[100])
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
  if UISpecialFrames then table.insert(UISpecialFrames, Fgl[1391]) end
  f:Hide()
  edera = f
  return f
 end
 function M.TestDraw()
  if not (edera and edera:IsShown()) then return end
  local i, s, c = StepIndex()
  if c and c[Fgl[1384]] then
    edera.step:SetText(Fgl[755])
    edera.title:SetText(Fgl[212])
    edera.state:SetText(Fgl[106])
  elseif s then
    edera.step:SetText(Fgl[24] .. i .. Fgl[1505] .. #M.Felce .. Fgl[1444] .. ((M.BY[Fgl[829]] and i > M.BY[Fgl[829]].i) and 2 or 1) .. ")")
    edera.title:SetText(M.Title(s))
    edera.state:SetText(M.Biancospino(c) and Fgl[500] or c[Fgl[574]] and Fgl[1322] or (STATE[c.state] or "?"))
  else
    edera.step:SetText(Fgl[1020])
    edera.title:SetText("")
    edera.state:SetText(Fgl[1623])
  end
  edera.prev:SetEnabled(i > 1)
  edera.next:SetEnabled(i < #M.Felce)
  local bits = {}
  if c and c[Fgl[1006]] then bits[#bits + 1] = Fgl[2145] .. (Fem() and "a" or "o") end
  if s and c.state == "active" and not c[Fgl[574]] and s.obj then
    if s.obj.kind == Fgl[815] then
      bits[#bits + 1] = M.Anice(M.Camelia) and Fgl[1796] or Fgl[1964]
      bits[#bits + 1] = M.Around(M.WHO[Fgl[693]]) and Fgl[1119] or Fgl[2180]
    elseif s.obj.kind == Fgl[355] then bits[#bits + 1] = M.Anice(M.Dalia) and Fgl[1419] or Fgl[174] end
  end
  if M.preview then bits[#bits + 1] = Fgl[1310] end
  if M[Fgl[2316]] then bits[#bits + 1] = Fgl[592] end
  if M[Fgl[193]] then bits[#bits + 1] = Fgl[530] .. (Fem() and "a" or "o") end
  edera.foot:SetText(#bits > 0 and table.concat(bits, ", ") or "")

  local x, y0 = 0, 96
  local key = s and s.key
  local group
  for _, b in ipairs(M.Robinia2) do
    local btn = edera.btns[b[2]]
    local on = not b[4] or (key ~= nil and b[4][key] == true)
    btn:SetShown(on)
    if on then
      local g = b[4] and 2 or (b[2] == Fgl[108] or b[2] == Fgl[1924] or b[2] == Fgl[1315]) and 1 or 3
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
  local cicoria = key == Fgl[836]
  edera.cl:SetShown(cicoria)
  if cicoria then
    edera.cl:ClearAllPoints()
    edera.cl:SetPoint("TOPLEFT", 20, -y)
    edera.cl:SetText(M.PartTitle(Fgl[1614]) .. ": " .. cl:sub(1, 1) .. cl:sub(2):lower() .. (t[Fgl[525]] and Fgl[1370] or ""))
    list[1] = { "acc", Fgl[1797] }
    for _, l in ipairs(M.Segale2[cl]) do list[#list + 1] = { l[1], M.Orzo() and l[3] or l[2] } end
    list[#list + 1] = { Fgl[220], Fgl[1569] }
    y = y + 18
  end
  local liveKey, live = M.Leccio2()
  for n = 1, max(#list, #edera.rows) do
    local x, r = list[n], edera.rows[n]
    if x and not r then
      r = CreateFrame("Frame", nil, edera)
      r.box = r:CreateTexture(nil, "ARTWORK")
      r.box:SetTexture(Fgl[994])
      r.box:SetSize(20, 20)
      r.box:SetPoint("TOPLEFT", 0, 3)
      r.tick = r:CreateTexture(nil, "OVERLAY")
      r.tick:SetTexture(Fgl[616])
      r.tick:SetAllPoints(r.box)
      r[Fgl[1387]] = r:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
      r[Fgl[1387]]:SetPoint("TOPLEFT", 23, -2)
      r[Fgl[1387]]:SetWidth(254)
      r[Fgl[1387]]:SetJustifyH("LEFT")
      edera.rows[n] = r
    end
    if r then r:SetShown(x ~= nil) end
    if x then
      local done = t[x[1]] == true
      r.key, r[Fgl[1384]] = x[1], done
      r[Fgl[1387]]:SetText(x[2] .. (x[1] == liveKey and not done and Fgl[871] .. live .. "|r" or ""))
      r[Fgl[1387]]:SetTextColor(done and 0.5 or 1, done and 0.5 or 1, done and 0.5 or 1)
      r.tick:SetShown(done)
      local h = max(18, (tonumber(r[Fgl[1387]]:GetStringHeight()) or 10) + 7)
      r:SetSize(280, h)
      r:ClearAllPoints()
      r:SetPoint("TOPLEFT", 20, -y)
      y = y + h
    end
  end
  edera:SetHeight(y + 34)
end
 M[Fgl[2280]] = function()
  if not robinia() then return false end
  local f = edera or basilico()
  if f:IsShown() then f:Hide() else f:Show() M.TestDraw() end
  return true
 end

function M.Cmd(arg)
  arg = tostring(arg or ""):gsub(Fgl[531], ""):gsub("%s+$", "")
  local w, rest = arg:match(Fgl[1168])
  w = (w or ""):lower()
  if w == "" then if ns.UI and ns.UI.Show then ns.UI.Show(Fgl[1763]) end return end
  if not robinia() then U.Say(Fgl[2241]) return end
  local db = DB()
  if w == Fgl[1638] then
    local key = M.BY[rest] and rest or (M.Felce[tonumber(rest) or 0] and M.Felce[tonumber(rest)].key)
    if not key then U.Say(Fgl[334] .. table.concat((function() local t = {} for _, s in ipairs(M.Felce) do t[#t + 1] = s.key end return t end)(), ", ")) return end
    M.Sorbo(key)
    if rosmarino() then rosmarino()[Fgl[2247]] = true end
    U.Say(Fgl[1314] .. key .. ".")
  elseif w == Fgl[1924] then
    local s, c = Cur()
    if s and s.obj and s.obj.kind == "parts" then M.PartsFake(true)
    elseif s then c.test, c[Fgl[2247]] = true, true c.state = "active" M.Ready() end
  elseif w == Fgl[108] then
    if M.BY[rest] then M.Riso(rest) end
  elseif w == Fgl[857] then
    M.preview = not M.preview
    U.Say(Fgl[496] .. (M.preview and Fgl[611] or Fgl[1092]))
    if ns.UI and ns.UI.Show then ns.UI.Show(Fgl[1763]) end
    if M.tab and M.tab:IsShown() then M.TabRefresh(M.tab) end
  elseif w == "via" then
    if db then db[Fgl[615]] = nil end
    Refresh()
    U.Say(Fgl[131])
  elseif w == Fgl[2247] then
    M.Prova()
  end
 end
 do
  local orig = SlashCmdList and SlashCmdList.ERPATTO
  if orig then
    SlashCmdList.ERPATTO = function(raw)
      local s = tostring(raw or "")
      local rest = s:match(Fgl[1400])
      if rest then M.Cmd(rest) return end
      return orig(raw)
    end
  end
 end
 do
  local X = ns.Extras
  if X and type(X.INFO) == "table" then
    X.INFO[Fgl[1763]] = { Fgl[2111], Fgl[1508],
      Fgl[8],
      Fgl[1655] }
  end
  if ns.UI and ns.UI.AddView then ns.UI.AddView(Fgl[1763], Fgl[2111], M.TabBuild, M.TabRefresh, Fgl[206], M.TabLocked) end
 end
