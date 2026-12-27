-- Er Patto (li testi e li dati de 'sto file stanno in Fogli.lua)
local Fgl, ns = ...
Fgl = ns.Fogli
local U = ns.U
 local V = {}
ns.Quaderno = V

V.PEER_LV = 40
V.MIN_DYN, V.MAX_DYN = 6, 12
 V.MAX_PLAIN = 6
V.Ontano = 4
V.GOOD = 50
V.CUT, V.MIN_KEEP = 2, 4

local floor, max, min = math.floor, math.max, math.min
 local function N(x) return tonumber(x) or 0 end
 local function St(rec, k) return rec and rec[Fgl[63]] and rec[Fgl[63]].t and N(rec[Fgl[63]].t[k]) or 0 end
 local function Short(n) return U.Short(n) end
 local function Th(n) return U.Thousands(n) end

local MONTHS = { Fgl[266], Fgl[2118], Fgl[1245], Fgl[482], Fgl[2141], Fgl[2056], Fgl[2128], Fgl[204], Fgl[895], Fgl[1577],
  Fgl[1261], Fgl[2062] }

function V.Der(name)
  local n = Short(name)
  local rest = n:match(Fgl[1887])
  return rest and (Fgl[2326] .. rest) or (Fgl[1045] .. n)
end

function V.Bare(name)
  local n = Short(name)
  return n:match(Fgl[1887]) or n
 end

local function Fmt(x)
  if type(x) == "number" then return Th(x) end
  return x ~= nil and tostring(x) or ""
end

function V.Say(s, view, d)
  if not s then return nil end
  d = d or {}
  s = s:gsub(Fgl[1784], function(k)
    if k == "N" then return view.name or "" end
    if k == "V" then return Fmt(d.v) end
    if k == "A" then return Fmt(d.a) end
    if k == "B" then return Fmt(d.b) end
    if k == "C" then return Fmt(d.c) end
    if k == "D" then return Fmt(d.d) end
    if k == "E" then return Fmt(d.e) end
    if k == "F" then return view.horde == false and Fgl[1141] or Fgl[1047] end
    return "%" .. k
  end)
  s = s:gsub("%[([^%]|]*)|([^%]|]*)%]", function(m, f) return view.fem and f or m end)
  s = s:gsub("<([^>|]*)|([^>|]*)>", function(h, a) return view.horde == false and a or h end)
  s = s:gsub("{([^}|]*)|([^}|]*)}", function(a, b) return view.you and a or b end)
  return s
 end

local DAYS = { Fgl[2002], Fgl[481], Fgl[1694], Fgl[224], Fgl[1682], Fgl[782], Fgl[2106] }

function V.Date(t, noDay)
  local p = U.RomeParts(t)
  return (noDay and "" or (DAYS[p.wday + 1] .. " ")) .. p.day .. " " .. MONTHS[p.month]
end

function V.LDate(t)
  local p = V.LocalParts(t)
  return DAYS[p.wday + 1] .. " " .. p.day .. " " .. MONTHS[p.month]
end

local HORDE = { Orc = true, [Fgl[1309]] = true, [Fgl[367]] = true, [Fgl[675]] = true, [Fgl[2197]] = true, BloodElf = true, Goblin = true }

V.MIN_COVER = 0.85
 V.SAMPLE_H = 50
V.SINCE = { ga = Fgl[2000], ap = Fgl[804], gv = Fgl[485], db = Fgl[1864], qt = Fgl[1864], dv = Fgl[2117],
  qp = Fgl[1056], cu = Fgl[1056] }
V.Ruta = { q = true, hk = true, pt = true }
V.CAP = { sessions = 200, [Fgl[1862]] = 300, [Fgl[1042]] = 400, dungeons = 300, bgs = 300, [Fgl[238]] = 300, levels = 70 }
V.SRC = {
  tr = { Fgl[866] }, fl = { Fgl[199] }, [Fgl[1558]] = { Fgl[1629] }, zq = { Fgl[568] }, q = { Fgl[515] }, hs = { Fgl[1367] },
  lc = { Fgl[415] }, mob = { Fgl[1363] }, cr = { Fgl[557] }, rk = { Fgl[1985] }, nk = { Fgl[2307] }, dg = { Fgl[968] },
  sp = { Fgl[2292] }, hk = { Fgl[953] }, bw = { Fgl[498] }, pk = { Fgl[557] }, dw = { Fgl[421] }, dl = { Fgl[1588] },
  rv = { Fgl[1089] }, re = { Fgl[1611] }, dt = { Fgl[751] }, imm = { Fgl[751] }, ne = { Fgl[359] }, em = { Fgl[59] },
  lw = { "last" }, res = { Fgl[557] }, fi = { Fgl[1460] }, he = { Fgl[1189] }, mi = { Fgl[68] }, sk = { Fgl[2089] },
  pr = { "now" }, mg = { Fgl[557] }, ah = { Fgl[557] }, g = { Fgl[281] }, [Fgl[1152]] = { Fgl[1724] }, gv = { Fgl[207] },
  pi = { Fgl[1611] }, nt = { Fgl[1800] }, nn = { Fgl[1800] }, lol = { Fgl[557] }, ab = { Fgl[557] },
  qt = { Fgl[896] }, pr1 = { Fgl[1892] }, fr = { Fgl[2071] }, [Fgl[1554]] = { Fgl[1629] },
}
local LEVEL_XP = { 400, 900, Fgl[1010], Fgl[51], Fgl[2295], Fgl[863], Fgl[1787], Fgl[791], Fgl[662], Fgl[875], Fgl[1091], Fgl[1649], Fgl[1026], Fgl[1854], Fgl[612], Fgl[1740],
  Fgl[2306], Fgl[1093], Fgl[129], Fgl[679], Fgl[831], Fgl[1860], Fgl[1770], Fgl[195], Fgl[2242], Fgl[586], Fgl[1733], Fgl[850], Fgl[2278], Fgl[985], Fgl[770], Fgl[1124], Fgl[2036],
  Fgl[823], Fgl[1663], Fgl[1099], Fgl[1163], Fgl[269], Fgl[1248], Fgl[1275], Fgl[685], Fgl[2107], Fgl[2050], Fgl[2166], Fgl[1129], Fgl[94], Fgl[250], Fgl[914],
  Fgl[469], Fgl[1429], Fgl[1574], Fgl[1794], Fgl[1236], Fgl[1263], Fgl[1443], Fgl[1274], Fgl[1465], Fgl[2171], Fgl[1281] }
local CUM = { 0 }
for l = 1, 59 do CUM[l + 1] = CUM[l] + LEVEL_XP[l] end
 V.CUM = CUM

function V.LevelAt(rec, j, t)
  local best, after, known = 1, nil, false
  for _, x in ipairs(j and j.levels or {}) do
    local at, lv = N(x.at), N(x.lv)
    if at > 0 and at <= t then if lv > best then best = lv end known = true
    elseif at > t and (not after or lv < after) then after = lv end
  end
  if best == 1 and after then best = after - 1 known = true end

  local below, bt, above, att
  for lv, at in pairs(rec and rec.ms or {}) do
    lv, at = N(lv), N(at)
    if at > 0 and at <= t and (not below or lv > below) then below, bt = lv, at end
    if at > t and (not above or lv < above) then above, att = lv, at end
  end
  if not above and rec and N(rec.up) > t and N(rec.lv) > 0 then above, att = min(60, N(rec.lv)), N(rec.up) end
  if below and below > best then best = below end
  if not known and below and above and above > below and att > bt then
    local xp = CUM[below] + (CUM[above] - CUM[below]) * (t - bt) / (att - bt)
    local guess = below
    while guess < above and CUM[guess + 1] <= xp do guess = guess + 1 end
    if guess > best then best = guess end
  end
  return max(1, min(60, best))
end

local function RecStart(rec)
  local first
  for lv in pairs(rec and rec.ms or {}) do lv = N(lv) if lv > 0 and (not first or lv < first) then first = lv end end
  return first
 end

function V.Cover(c, src, rec)
  rec = rec or c.rec
  local mine = rec == c.rec
  local kind, key = tostring(src):match(Fgl[522])

  if kind == "gs" then return (type(rec.gs) == "table" and next(rec.gs) ~= nil) and 1 or 0 end
  if kind == Fgl[557] or kind == "now" or kind == Fgl[1611] or kind == "last" then return mine and 1 or 0 end
  local j = mine and c.j or nil
  local lv

  if kind == Fgl[547] then
    if not (j and type(j[key]) == "table") then return 0 end
    local s = 0
    for _, x in ipairs(j[key]) do
      local d = N(x.out) - N(x.at)
      if d > 0 and d < Fgl[1852] then s = s + d end
    end
    return s >= V.SAMPLE_H * Fgl[863] and 1 or 0
  end
  if kind == "rec" then
    if V.Ruta[key] then return 1 end

    local P = ns.P
    if type(rec.abt) == "table" and P and P.STAT_DOWN and P.STAT_DOWN[key] then return 0 end
    lv = RecStart(rec) or (j and j.since and V.LevelAt(rec, j, N(j.since)))
    if not lv then return 0 end
    if V.SINCE[key] then lv = max(lv, V.LevelAt(rec, j, V.SINCE[key])) end
  elseif kind == "j" or kind == "list" then
    if not (j and j.since) then return 0 end
    lv = V.LevelAt(rec, j, N(j.since))
    local l = kind == "list" and j[key]
    if type(l) == "table" and #l >= (V.CAP[key] or Fgl[1845]) then
      local salice
      for _, x in ipairs(l) do if N(x.at) > 0 and (not salice or N(x.at) < salice) then salice = N(x.at) end end
      lv = max(lv, salice and V.LevelAt(rec, j, salice) or 60)
    end
  else
    return 0
  end
  return 1 - CUM[lv] / CUM[60]
end
 local function Covered(c, srcs, rec)
  for _, s in ipairs(srcs or {}) do if V.Cover(c, s, rec) < V.MIN_COVER then return false end end
  return true
 end
 V.Covered = Covered

local function PeerOK(c, p)
  for _, s in ipairs(c.curSrc or {}) do
    if (s:find(Fgl[1438]) or s == "gs") and V.Cover(c, s, p) < V.MIN_COVER then return false end
  end
  return true
 end

local function Ranked(c, fn, low)
  local mine = fn(c.rec) or 0
  local rows = { { n = c.name, v = mine, me = 1 } }
  local others = {}
  for _, p in ipairs(c.peers) do
    local v = PeerOK(c, p) and fn(p) or nil
    if v == nil then
    else
    rows[#rows + 1] = { n = Short(p.name), v = v }
    others[#others + 1] = v
    end
  end
  table.sort(rows, function(a, b)
    if a.v ~= b.v then if low then return a.v < b.v end return a.v > b.v end
    return (a.me or 0) > (b.me or 0)
  end)
  local rank = 1
  for i, r in ipairs(rows) do if r.me then rank = i end end

  local best, bestN, nz, tot, same = nil, nil, 0, mine, 0
  for _, r in ipairs(rows) do
    if not r.me then
      if not best then best, bestN = r.v, r.n end
      if r.v > 0 then nz = nz + 1 end
      if r.v == mine then same = same + 1 end
      tot = tot + r.v
    end
  end
  table.sort(others)
  local med = others[floor((#others + 1) / 2)] or 0
  local shown, pos = {}, 0
  for i, r in ipairs(rows) do

    if i == 1 or rows[i - 1].v ~= r.v then pos = i end
    if i <= 3 or r.me then shown[#shown + 1] = { n = r.n, v = r.v, me = r.me, i = pos } end
  end
  return mine, rank, #rows, med, shown, best, bestN, nz, tot, same
 end

local function Standout(v, rank, n, med, least, low)
  if n < 3 or (not low and v < least) then return 0 end
  local s = ({ 100, 72, 55 })[rank] or max(0, 40 * (1 - (rank - 1) / max(1, n - 1)))
  if not low and med > 0 then s = s + min(25, 8 * max(0, v / med - 1)) end
  if low and med > 0 then s = s + min(20, 20 * max(0, 1 - v / med)) end
  return s
 end

local function cappero(c, fn, least, low)
  local v, rank, n, med, rows, best, bestN, nz, tot, same = Ranked(c, fn, low)
  if (not low and v < least) or (low and v > least) then return nil end
  local d = { v = v, r = rows, rk = rank, pn = n, sc = Standout(v, rank, n, med, least, low) }

  if rank == 1 and same > 0 and n >= 3 then
    d.y, d.yn, d.yv, d.sc = "tie", bestN, same, Standout(v, 2, n, med, least, low)
    return d
  end

  if d.sc > 0 and not low and n >= 3 and rank == 1 and v > 0 then
    if nz == 0 then d.y, d.sc = Fgl[1459], d.sc + Fgl[100]
    elseif best and best > 0 and v >= 2 * best then d.y, d.yn, d.yv, d.sc = Fgl[1997], bestN, floor(v / best), d.sc + 15
    elseif n >= 5 and tot > 0 and v / tot >= 0.4 then d.y, d.yv, d.sc = Fgl[547], floor(v / tot * 100 + 0.5), d.sc + 10 end
  end
  return d
 end

local function Against(c, d, fn)
  local save = c.curSrc
  c.curSrc = {}
  local v, rank, n, med, rows, best, bestN, nz, tot, same = Ranked(c, fn)
  c.curSrc = save
  if n < 3 then return d end
  d.r, d.rk, d.pn = rows, rank, n
  if rank == 1 and same > 0 then d.y, d.yn, d.yv = "tie", bestN, same
  elseif rank == 1 and v > 0 then
    d.sc = d.sc + 10
    if nz == 0 then d.y = Fgl[1459]
    elseif best and best > 0 and v >= 2 * best then d.y, d.yn, d.yv = Fgl[1997], bestN, floor(v / best)
    elseif n >= 5 and tot > 0 and v / tot >= 0.4 then d.y, d.yv = Fgl[547], floor(v / tot * 100 + 0.5) end
  elseif rank > 3 then d.sc = d.sc - 10 end
  return d
 end
 V.Against = Against

local function JD(r)
  local jd = r and r.jd
  if type(jd) ~= "table" or not jd.l then return nil end
  if 1 - CUM[max(1, min(60, N(jd.l)))] / CUM[60] < V.MIN_COVER then return nil end
  return jd
 end
 V.JD = JD
 local function rabarbaro(k, div) return function(rec) return floor(St(rec, k) / (div or 1)) end end

local function Top(t)
  local best, bk
  for k, v in pairs(t or {}) do
    if type(v) == "number" and (not best or v > best or (v == best and tostring(k) < tostring(bk))) then best, bk = v, k end
  end
  return bk, best
 end

local narciso = { Orgrimmar = true, [Fgl[1178]] = true, Undercity = true, Stormwind = true, [Fgl[880]] = true,
  [Fgl[2146]] = true, [Fgl[1130]] = true, [Fgl[1782]] = true }

local function G(c, name) return c.g and N(c.g[name]) or 0 end

local function Casts(c, names)
  local n, by = 0, {}
  for _, s in pairs(c.j and c.j.spells or {}) do
    local nm = type(s) == "table" and s.n
    if type(nm) == "string" then
      for _, p in ipairs(names) do
        local hit
        if p:find("[%^%$]") then hit = nm:find(p) ~= nil else hit = nm == p end
        if hit then n = n + N(s.c) by[nm] = (by[nm] or 0) + N(s.c) break end
      end
    end
  end
  return n, by
 end
 V.Casts = Casts

function V.Frassino(c)
  local game = N(c.rec.gs and c.rec.gs.kc)
  if game == 0 then game = G(c, Fgl[979]) end
  local mine = c.j and c.j.counters and N(c.j.counters[Fgl[1249]]) or 0
  return game > 0 and mine >= V.MIN_COVER * game
 end

local function Every(c, n)
  local pt = St(c.rec, "pt")
  if N(n) <= 0 or pt < 10 * Fgl[863] then return nil end
  local m = floor(pt / 60 / n + 0.5)
  return m >= 1 and m or nil
 end

local NUM = { "uno", Fgl[1636], "tre", Fgl[1806], Fgl[514], "sei", Fgl[1065], Fgl[1745], Fgl[2223], Fgl[1107], Fgl[1727], Fgl[1137] }

function V.Days(h)
  h = N(h)
  local d = floor(h / 24)
  if d < 1 then return nil end
  local w = d == 1 and Fgl[1777] or ((NUM[d] or tostring(d)) .. Fgl[80])
  if h - d * 24 >= 2 then w = Fgl[1923] .. w end
  return w
 end

function V.Times(x)
  x = floor(N(x))
  if x == 2 then return Fgl[2228] elseif x == 3 then return Fgl[2183] elseif x == 4 then return Fgl[2332] end
  return (NUM[x] or tostring(x)) .. Fgl[1678]
end

V.Melo = { [Fgl[2320]] = Fgl[1295], [Fgl[676]] = Fgl[754], [Fgl[458]] = Fgl[1208],
  [Fgl[2186]] = Fgl[1838], [Fgl[67]] = Fgl[1311], [Fgl[72]] = Fgl[2185] }
function V.Olmo(ids)
  local out = {}
  for id in tostring(ids or ""):gmatch("[^,]+") do if V.Melo[id] then out[#out + 1] = V.Melo[id] end end
  if #out == 0 then return nil end
  local s = #out == 1 and out[1] or (table.concat(out, ", ", 1, #out - 1) .. Fgl[1928] .. out[#out])
  return (s:gsub("^%l", string.upper))
end

local function LocalParts(t)
  if type(date) == "function" then
    local ok, p = pcall(date, "*t", floor(t))
    if ok and type(p) == "table" and p.hour then
      return { hour = p.hour, min = p.min or 0, sec = p.sec or 0, wday = (p.wday or 1) - 1, day = p.day, month = p.month, year = p.year or 0 }
    end
  end
  return U.RomeParts(t)
end
 V.LocalParts = LocalParts

local function Clock(c)
  if c.clock ~= nil then return c.clock or nil end
  c.clock = false
  local hours, tot, office, lunch, first, last = {}, 0, 0, {}, nil, nil
  for _, s in ipairs(c.j and c.j.sessions or {}) do
    local a, b = N(s.at), N(s.out)
    if a > 0 and b > a and b - a < Fgl[1852] then
      if not first or a < first then first = a end
      if not last or b > last then last = b end
      local t = a
      while t < b do
        local p = LocalParts(t)
        local step = Fgl[863] - N(p.min) * 60 - N(p.sec)
        if step <= 0 then step = 60 end
        step = min(step, b - t)
        hours[p.hour] = (hours[p.hour] or 0) + step
        tot = tot + step
        if p.wday >= 1 and p.wday <= 5 and p.hour >= 9 and p.hour < 18 then office = office + step end
        if p.wday == 0 and p.hour >= 13 and p.hour < 15 then lunch[p.year * Fgl[1413] + p.month * 100 + p.day] = true end
        t = t + step
      end
    end
  end
  if tot <= 0 then return nil end

  local p0 = LocalParts(first)
  local mora, t = 0, first - N(p0.hour) * Fgl[863] - N(p0.min) * 60 - N(p0.sec) + 12 * Fgl[863]
  while t <= last + 12 * Fgl[863] do
    if LocalParts(t).wday == 0 then mora = mora + 1 end
    t = t + Fgl[1852]
  end
  local nl = 0
  for _ in pairs(lunch) do nl = nl + 1 end
  c.clock = { hours = hours, tot = tot, office = office, lunch = nl, [Fgl[180]] = max(mora, nl) }
  return c.clock
 end
 V.Clock = Clock

local gelso = { { Fgl[430], Fgl[2296] }, { Fgl[1651], Fgl[1036] }, { Fgl[588], Fgl[1356] }, { Fgl[1300], Fgl[2214] }, { 575, Fgl[2327] },
  { 275, Fgl[1339] }, { 225, Fgl[208] } }

local sorbo = { cascato = Fgl[1471], affogato = Fgl[593], pischello = Fgl[1160] }

local function NoMove(name)
  if type(name) ~= "string" then return true end
  for _, p in ipairs({ Fgl[656], Fgl[1879], Fgl[499], Fgl[974], Fgl[1179], Fgl[1572], Fgl[153], Fgl[2204], Fgl[452],
    Fgl[1125], Fgl[841], Fgl[400], Fgl[461], Fgl[392], Fgl[1810], Fgl[1692], Fgl[697], Fgl[1664], Fgl[702],
    Fgl[242], Fgl[961], Fgl[2153], Fgl[1002], Fgl[640], Fgl[1194], Fgl[597], Fgl[484], Fgl[2031],
    Fgl[1834], Fgl[758], Fgl[1555], Fgl[1214], Fgl[1793] }) do
    if name:find(p) then return true end
  end
  return false
 end

V.ANIM = { [Fgl[1027]] = 0, [Fgl[138]] = 1, [Fgl[887]] = 60, [Fgl[1246]] = 78, [Fgl[1550]] = 67, [Fgl[1538]] = 68, [Fgl[355]] = 69, [Fgl[665]] = 70, [Fgl[305]] = 77, [Fgl[76]] = 82, [Fgl[1888]] = 66,
  [Fgl[147]] = 113, [Fgl[859]] = 74, [Fgl[1043]] = 75, eat = 61, [Fgl[1410]] = 84 }

V.Gelso2 = {

  { id = "tr", [Fgl[794]] = 3, tag = Fgl[437], [Fgl[460]] = Fgl[1564], icon = Fgl[1752], anim = "stand", unit = "km",
    line = Fgl[363], extra = Fgl[1641],
    get = function(c)
      local d = cappero(c, function(r) return floor(St(r, "tr") * 0.9144 / Fgl[1188]) end, 300)
      if not d then return nil end
      for _, x in ipairs(gelso) do if d.v >= x[1] then d.a = x[2] break end end
      return d
    end },
  { id = "fl", w = 0.85, [Fgl[794]] = 3, tag = Fgl[1116], [Fgl[460]] = Fgl[576], icon = Fgl[639], anim = Fgl[1550], unit = Fgl[1477],
    line = Fgl[1703], extra = Fgl[1299],
    get = function(c)
      local d = cappero(c, rabarbaro("fl"), 60)
      if not d then return nil end
      local mango = c.j and c.j.money and N(c.j.money[Fgl[2271]]) or 0
      if mango >= Fgl[1413] then d.a = floor(mango / Fgl[1413]) end
      return d
    end },
  { id = Fgl[1558], [Fgl[794]] = 3, tag = Fgl[973], [Fgl[460]] = Fgl[1523], icon = Fgl[161], anim = "talk", unit = "ore",
    line = Fgl[579], extra = Fgl[1644],
    get = function(c)
      if not (c.j and c.j.zones) then return nil end
      local best, bz = 0, nil
      for z, x in pairs(c.j.zones) do
        local s = type(x) == "table" and N(x.sec) or 0
        if not narciso[z] and s > best then best, bz = s, z end
      end
      if not bz or best < 5 * Fgl[863] then return nil end
      return { v = floor(best / Fgl[863]), a = bz, sc = 52 + min(18, best / Fgl[863] / 3) }
    end },

  { id = Fgl[1554], [Fgl[794]] = 3, tag = Fgl[262], [Fgl[460]] = Fgl[1671], icon = Fgl[161], anim = "talk", unit = Fgl[888],
    rt = Fgl[867], line = Fgl[652], extra = Fgl[89],
    more = function(o) return { d = V.Days(o.v), e = o.b and V.Times(o.b) } end,
    get = function(c)
      if not (c.j and c.j.zones) then return nil end
      local all, city, cz, best, bz = 0, 0, nil, 0, nil
      local rows = {}
      for z, x in pairs(c.j.zones) do
        local s = type(x) == "table" and N(x.sec) or 0
        all = all + s
        if narciso[z] then if s > city then city, cz = s, z end
        elseif s > best then best, bz = s, z end
        if s >= Fgl[863] then rows[#rows + 1] = { n = z, v = floor(s / Fgl[863]) } end
      end
      local h = floor(city / Fgl[863])
      if not cz or h < 24 or all <= 0 or city / all < 0.12 then return nil end
      table.sort(rows, function(a, b) if a.v ~= b.v then return a.v > b.v end return a.n < b.n end)
      local d = { v = h, a = cz, sc = 60 + min(Fgl[100], 100 * city / all), r = {} }
      for i = 1, min(4, #rows) do d.r[i] = { n = rows[i].n, v = rows[i].v, i = i, me = rows[i].n == cz or nil } end
      if bz and best > 0 and city / best >= 2 then d.b, d.c = floor(city / best), bz end
      return d
    end },
  { id = "zq", w = 0.95, [Fgl[794]] = 3, tag = Fgl[973], [Fgl[460]] = Fgl[1523], icon = Fgl[161], anim = "talk", unit = Fgl[2234],
    line = Fgl[1019], extra = Fgl[182],
    get = function(c)
      local z, n = Top(c.rec.zq)
      if not z or n < 80 then return nil end
      return { v = n, a = z, sc = 45 + min(35, (n - 80) / 8) }
    end },
  { id = "q", w = 0.85, [Fgl[794]] = 3, tag = Fgl[2234], [Fgl[460]] = Fgl[315], icon = Fgl[1149], anim = "talk", unit = Fgl[2234],
    line = Fgl[1581], extra = Fgl[1082],
    alt = Fgl[1333],
    get = function(c)
      local d = cappero(c, rabarbaro("q"), 200)
      if d then d.a = Every(c, d.v) end
      return d
    end },
  { id = "hs", [Fgl[209]] = true, w = 0.7, [Fgl[794]] = 3, tag = Fgl[1558], [Fgl[460]] = Fgl[879], icon = Fgl[1388], anim = Fgl[1550], unit = Fgl[903],
    line = Fgl[1146], extra = Fgl[1256],
    get = function(c) local d = cappero(c, rabarbaro("hs"), 40) if d then d.sc = d.sc * 0.85 end return d end },
  { id = "lc", [Fgl[209]] = true, [Fgl[794]] = 3, tag = Fgl[262], [Fgl[460]] = Fgl[2096], icon = Fgl[1965], anim = Fgl[659], unit = Fgl[2095],
    line = Fgl[1433], extra = Fgl[2110],
    alt = Fgl[368],
    get = function(c)
      local s = c.j and c.j.counters and N(c.j.counters.restingSec) or 0
      local h = floor(s / Fgl[863])
      if h < Fgl[100] then return nil end
      local all = 0
      for _, x in pairs(c.j.zones or {}) do all = all + (type(x) == "table" and N(x.sec) or 0) end
      local d = { v = h, sc = 45 + min(Fgl[100], (h - Fgl[100]) / 3) }
      if all > s then d.a = floor(100 * s / all + 0.5) .. "%" end
      return d
    end },

  { id = "mob", [Fgl[794]] = 4, tag = "mob", [Fgl[460]] = Fgl[1185], icon = Fgl[1779], anim = Fgl[76], unit = "%A",
    rt = Fgl[1393], line = Fgl[648], extra = Fgl[1931],
    get = function(c)
      if not (c.j and c.j[Fgl[1249]]) or not V.Frassino(c) then return nil end
      local list = {}
      for _, k in pairs(c.j[Fgl[1249]]) do
        if type(k) == "table" and type(k.n) == "string" and k.n ~= Fgl[2157] then list[#list + 1] = k end
      end
      table.sort(list, function(a, b) if N(a.c) ~= N(b.c) then return N(a.c) > N(b.c) end return a.n < b.n end)
      local best = list[1]
      if not best or N(best.c) < 25 then return nil end
      local d = { v = N(best.c), a = best.n, b = best.z or Fgl[1591], sc = 48 + min(Fgl[100], N(best.c) / 4), r = {} }
      for i = 1, min(4, #list) do d.r[i] = { n = list[i].n, v = N(list[i].c), i = i } end
      return d
    end },
  { id = "cr", [Fgl[209]] = true, [Fgl[794]] = 4, tag = "mob", [Fgl[460]] = Fgl[495], icon = Fgl[244], anim = Fgl[665], unit = Fgl[1142],
    line = Fgl[2299], extra = Fgl[126],
    get = function(c)
      local v = G(c, Fgl[488])
      if v < 40 then return nil end
      return { v = v, sc = 50 + min(32, (v - 40) / 4) }
    end },
  { id = "rk", [Fgl[794]] = 4, tag = Fgl[847], [Fgl[460]] = Fgl[351], icon = Fgl[2308], anim = "point", unit = Fgl[501],
    line = Fgl[73], extra = Fgl[892],
    get = function(c)
      local d = cappero(c, rabarbaro("rk"), 8)
      if not d then return nil end
      local l = c.rec.rl and c.rec.rl[1]
      if l then d.a, d.b = l.n, l.z or Fgl[1591] end
      return d
    end },
  { id = "nk", [Fgl[794]] = 4, tag = Fgl[1948], [Fgl[460]] = Fgl[2154], icon = Fgl[313], anim = Fgl[859], unit = Fgl[1948],
    line = Fgl[1009], extra = Fgl[1134],
    get = function(c)
      local d = cappero(c, rabarbaro("nk"), 60)
      if not d then return nil end
      local t = c.rec.nkl and c.rec.nkl[1]
      if t and N(t.c) >= 3 then d.a, d.b = t.n, N(t.c) end
      return d
    end },
  { id = "dg", [Fgl[794]] = 4, tag = Fgl[352], [Fgl[460]] = Fgl[608], icon = Fgl[1795], anim = Fgl[147], unit = Fgl[352],
    line = Fgl[2030], extra = Fgl[267],
    get = function(c)
      local d = cappero(c, rabarbaro("dg"), 20)
      if not d then return nil end
      local z, n = Top(c.rec.dgl)
      if z and n >= 3 then d.a, d.b = z, n end
      return d
    end },
  { id = "sp", [Fgl[794]] = 4, tag = Fgl[642], [Fgl[460]] = Fgl[203], icon = Fgl[2304], anim = Fgl[76], unit = Fgl[2202],
    rt = Fgl[1807], line = Fgl[390], extra = Fgl[1382],
    get = function(c)
      if not (c.j and c.j.spells) then return nil end
      local sum = {}
      for id, s in pairs(c.j.spells) do
        if type(s) == "table" and not NoMove(s.n) then
          local known = true
          if IsPlayerSpell then local ok, yes = pcall(IsPlayerSpell, tonumber(id)) if ok and yes == false then known = sum[s.n] ~= nil end end
          if known or sum[s.n] then sum[s.n] = (sum[s.n] or 0) + N(s.c) end
        end
      end
      local n, v = Top(sum)
      if not n or v < 300 then return nil end
      local d = { v = v, a = n, sc = 50 + min(Fgl[100], v / 250), r = {} }

      local list = {}
      for k, x in pairs(sum) do list[#list + 1] = { n = k, v = x } end
      table.sort(list, function(a, b) if a.v ~= b.v then return a.v > b.v end return a.n < b.n end)
      for i = 1, min(4, #list) do d.r[i] = { n = list[i].n, v = list[i].v, i = i } end
      return d
    end },

  { id = "hk", [Fgl[794]] = 5, tag = "pvp", fam = "pvp", [Fgl[460]] = Fgl[1936], icon = Fgl[2049], anim = Fgl[859], unit = Fgl[1346],
    line = Fgl[2328], extra = Fgl[1903],
    get = function(c)
      local d = cappero(c, rabarbaro("hk"), 150)
      if not d then return nil end
      if St(c.rec, "hw") > 0 then d.a = St(c.rec, "hw") end
      return d
    end },
  { id = "bw", [Fgl[794]] = 5, tag = "pvp", fam = "pvp", [Fgl[460]] = Fgl[2165], icon = Fgl[329], anim = Fgl[147], unit = Fgl[20],
    line = Fgl[1022], extra = Fgl[1237],
    get = function(c)
      local d = cappero(c, rabarbaro("bw"), 8)
      if d then d.a = St(c.rec, "bl") end
      return d
    end },
  { id = "pk", [Fgl[209]] = true, [Fgl[794]] = 5, tag = "pvp", fam = "pvp", [Fgl[460]] = Fgl[2039], icon = Fgl[1573], anim = Fgl[138], unit = Fgl[2202],
    line = Fgl[1579], extra = Fgl[809],
    get = function(c)
      local v = G(c, Fgl[1674])
      if v < 60 then return nil end
      return { v = v, a = St(c.rec, "hk"), sc = 48 + min(Fgl[100], (v - 60) / 8) }
    end },
  { id = "dw", [Fgl[794]] = 5, tag = Fgl[2076], fam = "pvp", [Fgl[460]] = Fgl[650], icon = Fgl[1196], anim = Fgl[76], unit = Fgl[1064],
    line = Fgl[1371], extra = Fgl[2135],
    get = function(c)
      local d = cappero(c, rabarbaro("dw"), 20)
      if not d then return nil end
      local best
      for name, x in pairs(c.rec.h2h or {}) do if not best or N(x.w) > best.w then best = { n = name, w = N(x.w) } end end
      if best and best.w >= 3 then d.a, d.b = Short(best.n), best.w end
      return d
    end },
  { id = "dl", [Fgl[209]] = true, [Fgl[794]] = 5, tag = Fgl[2076], fam = "pvp", [Fgl[460]] = Fgl[680], icon = Fgl[534], anim = Fgl[305], unit = Fgl[1710],
    line = Fgl[1487], extra = Fgl[951],
    get = function(c)
      local d = cappero(c, rabarbaro("dl"), 20)
      if not d then return nil end
      local best
      for name, x in pairs(c.rec.h2h or {}) do if not best or N(x.l) > best.l then best = { n = name, l = N(x.l) } end end
      if best and best.l >= 3 then d.a, d.b = Short(best.n), best.l end
      return d
    end },
  { id = "rv", [Fgl[794]] = 5, tag = Fgl[2076], fam = "pvp", [Fgl[460]] = Fgl[1049], icon = Fgl[1817], anim = "point", unit = "",
    kind = Fgl[309], line = Fgl[1131], extra = Fgl[732],
    alt = Fgl[1995],
    get = function(c)
      local best
      for name, x in pairs(c.rec.h2h or {}) do
        local t = N(x.w) + N(x.l)
        if t >= 8 and (not best or t > best.t) then best = { n = name, w = N(x.w), l = N(x.l), t = t } end
      end
      if not best then return nil end
      local d = { v = best.w .. Fgl[117] .. best.l, a = Short(best.n), sc = 48 + min(Fgl[100], best.t / 2) }
      if best.w == 0 then d.c = best.t else d.b = best.t end
      return d
    end },
  { id = "re", [Fgl[794]] = 5, tag = Fgl[2265], [Fgl[460]] = Fgl[1567], icon = Fgl[172], anim = Fgl[76], unit = Fgl[1345],
    line = Fgl[822], extra = Fgl[1251],
    get = function(c)
      local S = ns.Sfide
      local list = S and S.Reigns and S.Reigns()
      if type(list) ~= "table" then return nil end
      local n, defs = 0, 0
      for _, r in ipairs(list) do if r.g == c.guid then n = n + 1 defs = defs + #(r.defs or {}) end end
      if n == 0 then return nil end
      return { v = defs, a = n, sc = 55 + min(Fgl[100], 6 * n + 2 * defs) }
    end },

  { id = "dt", [Fgl[209]] = true, [Fgl[794]] = 6, tag = Fgl[1334], [Fgl[460]] = Fgl[976], icon = Fgl[856], anim = Fgl[138], unit = Fgl[1647],
    line = Fgl[470], extra = Fgl[2137],
    get = function(c)
      local d = cappero(c, rabarbaro("dt"), 60)
      if not d then return nil end
      d.c = Every(c, d.v)
      if not d.c then return nil end
      if c.j and c.j[Fgl[1862]] and V.Cover(c, Fgl[1375]) >= V.MIN_COVER then
        local zs = {}
        for _, x in ipairs(c.j[Fgl[1862]]) do if x.z then zs[x.z] = (zs[x.z] or 0) + 1 end end
        local z, n = Top(zs)
        if z and n >= 5 then d.a, d.b = z, n end
      end
      return d
    end },
  { id = "imm", [Fgl[794]] = 6, tag = Fgl[1334], [Fgl[460]] = Fgl[891], icon = Fgl[1590], anim = Fgl[76], unit = Fgl[1762],
    line = Fgl[1449], extra = Fgl[239],
    get = function(c)
      local d = cappero(c, rabarbaro("dt"), Fgl[1845], true)
      if d and d.rk > 2 then return nil end
      return d
    end },
  { id = "ne", [Fgl[209]] = true, [Fgl[794]] = 6, tag = Fgl[1041], [Fgl[460]] = Fgl[1956], icon = Fgl[969], anim = Fgl[305], unit = Fgl[2202],
    line = Fgl[102], extra = Fgl[344],
    alt = Fgl[32],
    get = function(c)
      local ne = c.rec.ne
      if type(ne) ~= "table" or not ne.n then return nil end

      local same = {}
      for _, p in ipairs(c.peers) do
        if type(p.ne) == "table" and p.ne.n == ne.n and N(p.ne.c) >= 3 then same[#same + 1] = V.Der(p.name) end
      end
      table.sort(same)
      local n = N(ne.c)
      if n < 6 and not (n >= 3 and #same >= 2) then return nil end
      local d = { v = n, a = ne.n, sc = 42 + min(36, 4 * n) + (#same > 0 and 10 or 0) }
      if #same > 0 then
        d.b = #same == 1 and same[1] or (table.concat(same, ", ", 1, #same - 1) .. Fgl[1928] .. same[#same])
      end
      return d
    end },
  { id = "em", [Fgl[209]] = true, [Fgl[794]] = 6, tag = Fgl[406], [Fgl[460]] = Fgl[162], icon = Fgl[328], anim = Fgl[665], unit = Fgl[942],
    line = Fgl[698], extra = Fgl[1857],
    get = function(c)
      local d = cappero(c, rabarbaro("em"), 6)
      if not d then return nil end
      local ed = c.rec.ed
      if type(ed) == "table" and sorbo[ed.k] then d.a, d.b = sorbo[ed.k], ed.z or Fgl[1591] end
      return d
    end },
  { id = "lw", [Fgl[794]] = 6, tag = Fgl[406], [Fgl[460]] = Fgl[1139], icon = Fgl[1961], anim = "talk", kind = "quote",
    line = Fgl[739], extra = Fgl[130],
    get = function(c)
      local best
      for _, x in ipairs(c.rec.rip or {}) do
        if type(x.w) == "string" and #x.w >= 4 and (not best or #x.w > #best.w) then best = x end
      end
      local lr = c.rec.lr
      if not best and type(lr) == "table" and type(lr.w) == "string" and #lr.w >= 4 then best = lr end
      if not best then return nil end
      return { v = "\"" .. best.w .. "\"", b = best.z or Fgl[1591], c = best.lv or "?", sc = 58 }
    end },
  { id = "res", [Fgl[794]] = 6, tag = Fgl[1334], [Fgl[460]] = Fgl[2249], icon = Fgl[546], anim = Fgl[1043], unit = Fgl[1033],
    line = Fgl[1062], extra = Fgl[478],
    get = function(c)
      local v = G(c, Fgl[1827]) + G(c, Fgl[446]) + G(c, Fgl[1243]) + G(c, Fgl[828])
        + G(c, Fgl[1361]) + G(c, Fgl[33])
      if v < 10 then return nil end
      return { v = v, sc = 45 + min(Fgl[100], (v - 10) * 1.5) }
    end },

  { id = "fi", [Fgl[794]] = 7, tag = Fgl[85], fam = Fgl[800], [Fgl[460]] = Fgl[507], icon = Fgl[1496], anim = "stand", unit = Fgl[2001],
    line = Fgl[993], extra = Fgl[148],
    get = function(c) return cappero(c, rabarbaro("fi"), 300) end },
  { id = "he", [Fgl[794]] = 7, tag = Fgl[504], fam = Fgl[800], [Fgl[460]] = Fgl[1014], icon = Fgl[1707], anim = Fgl[1043], unit = Fgl[504],
    line = Fgl[1416], extra = Fgl[2015],
    get = function(c) return cappero(c, rabarbaro("he"), 300) end },
  { id = "mi", [Fgl[794]] = 7, tag = Fgl[727], fam = Fgl[800], [Fgl[460]] = Fgl[980], icon = Fgl[4], anim = Fgl[76], unit = Fgl[641],
    line = Fgl[340], extra = Fgl[1013],
    get = function(c) return cappero(c, rabarbaro("mi"), 300) end },
  { id = "sk", [Fgl[794]] = 7, tag = Fgl[988], fam = Fgl[800], [Fgl[460]] = Fgl[929], icon = Fgl[545], anim = Fgl[1043], unit = Fgl[988],
    line = Fgl[1110], extra = Fgl[2322],
    get = function(c) return cappero(c, rabarbaro("sk"), 300) end },
  { id = "pr", [Fgl[794]] = 7, tag = Fgl[1711], [Fgl[460]] = Fgl[16], icon = Fgl[28], anim = Fgl[147], unit = Fgl[1358],
    line = Fgl[10], extra = "%A.",
    get = function(c)
      local names = {}
      for _, p in ipairs(c.rec.pr or {}) do if N(p.l) >= 300 then names[#names + 1] = p.n end end
      if #names < 3 then return nil end
      return { v = #names, a = table.concat(names, ", "), sc = Fgl[100] + 10 * #names }
    end },
  { id = "mg", [Fgl[209]] = true, [Fgl[794]] = 7, tag = Fgl[918], [Fgl[460]] = Fgl[2231], icon = Fgl[1859], anim = Fgl[659], unit = Fgl[2140],
    line = Fgl[1342], extra = Fgl[2331],
    get = function(c)
      local v = G(c, Fgl[462])
      if v < 150 then return nil end
      return { v = v, sc = 45 + min(Fgl[100], (v - 150) / 12) }
    end },
  { id = "ah", [Fgl[794]] = 8, tag = Fgl[2074], [Fgl[460]] = Fgl[1989], icon = Fgl[1289], anim = "talk", unit = Fgl[1175],
    line = Fgl[1551], extra = Fgl[1509],
    get = function(c)
      local v = G(c, Fgl[694])
      if v < 200 then return nil end
      return { v = v, a = G(c, Fgl[1720]), sc = 48 + min(32, (v - 200) / Fgl[100]) }
    end },

  { id = "g", w = 0.9, [Fgl[794]] = 8, tag = "oro", [Fgl[460]] = Fgl[316], icon = Fgl[1952], anim = Fgl[76], unit = Fgl[636],
    line = Fgl[769], extra = Fgl[319],
    alt = Fgl[821],
    get = function(c)
      local d = cappero(c, rabarbaro("g", Fgl[1413]), 200)
      local h = St(c.rec, "pt") / Fgl[863]
      if d and h >= 10 and d.v / h >= 1 then d.a = (string.format("%.1f", d.v / h):gsub("%.0$", ""):gsub("%.", ",")) end
      return d
    end },
  { id = Fgl[1152], [Fgl[794]] = 8, tag = "oro", [Fgl[460]] = Fgl[480], icon = Fgl[1988], anim = Fgl[665], unit = Fgl[1531],
    line = Fgl[1652], extra = Fgl[1486],
    get = function(c)
      local p = c.j and c.j.money and N(c.j.money[Fgl[1152]]) or 0
      local v = floor(p / Fgl[1413])
      if v < 100 then return nil end
      return { v = v, sc = 45 + min(28, (v - 100) / 10) }
    end },
  { id = "gv", w = 0.85, [Fgl[794]] = 8, tag = Fgl[27], [Fgl[460]] = Fgl[1215], icon = Fgl[1786], anim = Fgl[1888], unit = Fgl[1201],
    line = Fgl[128], extra = Fgl[1357],
    get = function(c) return cappero(c, rabarbaro("gv", Fgl[1413]), 10) end },
  { id = "pi", w = 0.8, [Fgl[794]] = 8, tag = Fgl[1835], [Fgl[460]] = Fgl[1474], icon = Fgl[98], anim = Fgl[665], unit = Fgl[1835],
    line = Fgl[1003], extra = Fgl[1839],
    get = function(c) return cappero(c, function(r) return type(r.pts) == "table" and N(r.pts.t) or 0 end, 300) end },

  { id = "nt", [Fgl[794]] = 9, tag = Fgl[243], fam = Fgl[805], [Fgl[460]] = Fgl[1853], icon = Fgl[1303], anim = "stand", kind = "text", unit = "",
    line = Fgl[490], extra = Fgl[1366],
    get = function(c)
      local best
      for _, s in ipairs(c.j and c.j.sessions or {}) do
        local len = N(s.out) - N(s.at)
        if len > 0 and len < Fgl[1852] and (not best or len > best.len) then best = { len = len, at = s.at } end
      end
      if not best or best.len < 5 * Fgl[863] then return nil end
      local h, m = floor(best.len / Fgl[863]), floor((best.len % Fgl[863]) / 60)
      return { v = h .. Fgl[1167] .. (m > 0 and (Fgl[1928] .. m) or ""), a = V.LDate(best.at), sc = 45 + min(Fgl[100], (best.len / Fgl[863] - 5) * 5) }
    end },

  { id = "nn", [Fgl[794]] = 9, tag = Fgl[243], fam = Fgl[805], [Fgl[460]] = Fgl[1240], icon = Fgl[1108], anim = Fgl[665], kind = "text", unit = "",
    line = Fgl[1858], extra = Fgl[715],
    get = function(c)
      local best
      for _, s in ipairs(c.j and c.j.sessions or {}) do
        local out = N(s.out)
        if out > N(s.at) then
          local p = LocalParts(out)
          local mins = p.hour * 60 + p.min
          if p.hour >= 2 and p.hour < 6 and (not best or mins > best.mins) then best = { mins = mins, at = out, h = p.hour, m = p.min } end
        end
      end
      if not best then return nil end
      return { v = string.format(Fgl[366], best.h, best.m), a = V.LDate(best.at), sc = 52 + min(26, (best.mins - 120) / 6) }
    end },
  { id = "lol", [Fgl[794]] = 9, tag = "lol", [Fgl[460]] = Fgl[1106], icon = Fgl[150], anim = Fgl[665], unit = Fgl[1044],
    line = Fgl[1396], extra = Fgl[1301],
    alt = Fgl[256],
    get = function(c)
      local v = G(c, Fgl[1442])
      if v < 200 then return nil end
      return { v = v, sc = 50 + min(32, (v - 200) / 40) }
    end },
  { id = "ab", [Fgl[209]] = true, [Fgl[794]] = 9, tag = Fgl[2234], [Fgl[460]] = Fgl[623], icon = Fgl[539], anim = Fgl[305], unit = Fgl[1038],
    line = Fgl[450], extra = Fgl[272],
    alt = Fgl[2250],
    get = function(c)
      local v = G(c, Fgl[60])
      if v < 50 then return nil end
      return { v = v, sc = 42 + min(28, (v - 50) / 3) }
    end },

  { id = "qt", [Fgl[794]] = 10, tag = Fgl[598], [Fgl[460]] = Fgl[1732], icon = Fgl[2286], anim = Fgl[1550], unit = Fgl[1397],
    line = Fgl[1431], extra = Fgl[86],
    get = function(c) return cappero(c, rabarbaro("qt"), 40) end },

  { id = "pr1", [Fgl[794]] = 10, tag = Fgl[1280], [Fgl[460]] = Fgl[1536], icon = Fgl[2237], anim = "point", unit = Fgl[306],
    line = Fgl[869], extra = "%D.",
    more = function(o) return { d = V.Olmo(o.a) } end,
    get = function(c)
      local got = {}
      for key, at in pairs(c.rec.tt or {}) do
        if V.Melo[key] then
          local first = true
          for _, p in ipairs(c.peers) do if p.tt and p.tt[key] and p.tt[key] <= at then first = false break end end
          if first then got[#got + 1] = key end
        end
      end
      if #got < 2 then return nil end
      table.sort(got, function(a, b) return c.rec.tt[a] < c.rec.tt[b] end)
      return { v = #got, a = table.concat(got, ","), sc = 40 + 10 * #got }
    end },

  { id = "fr", always = true, [Fgl[794]] = 11, tag = Fgl[53], [Fgl[460]] = Fgl[1811], icon = Fgl[251], anim = Fgl[1550], kind = Fgl[1094], unit = Fgl[449],
    line = Fgl[1151], extra = Fgl[230], alt = Fgl[168],
    more = function(o) local w = V.Days(o.v) return { d = w and (w:gsub("^%l", string.upper)) } end,
    get = function(c)
      if not (c.j and c.j.together) then return nil end
      local rows = {}
      for g, s in pairs(c.j.together) do
        local r = c.all[g]
        if r and g ~= c.guid and N(s) >= Fgl[863] then rows[#rows + 1] = { n = Short(r.name), v = floor(N(s) / Fgl[863]) } end
      end
      table.sort(rows, function(a, b) if a.v ~= b.v then return a.v > b.v end return a.n < b.n end)
      if not rows[1] then return nil end
      local d = { v = rows[1].v, a = rows[1].n, b = rows[2] and rows[2].n, c = rows[3] and rows[3].n, sc = 85, r = {} }
      for i = 1, min(4, #rows) do d.r[i] = { n = rows[i].n, v = rows[i].v, i = i } end
      return d
    end },
}

local function GSv(c, code, name)
  return function(r)
    if r and type(r.gs) == "table" and r.gs[code] then return N(r.gs[code]) end
    if r == c.rec and name then return G(c, name) end
    return nil
  end
 end

local function lilla(c, code, name, least, abs, low, div)
  local fn = GSv(c, code, name)
  if div then local f0 = fn fn = function(r) local v = f0(r) return v and floor(v / div) end end
  local d = cappero(c, fn, least, low)
  if d and N(d.pn) < 3 then
    if not abs then return nil end

    d.sc, d.r, d.rk, d.y = abs(d.v), nil, nil, nil
  end
  return d
 end
 V.Assenzio = lilla

local function Ratio(c, a, b, base, least, low)
  local fn = function(r)
    local g = r and r.gs
    if type(g) ~= "table" or N(g[b]) < base then return nil end
    return floor(N(g[a]) / N(g[b]) * 100 + 0.5)
  end
  local d = cappero(c, fn, least, low)
  if d then d.pct = true end
  return d
 end

local OLD_LIFE = {
  cr = { "kr", Fgl[488], 40, function(v) return 50 + min(32, (v - 40) / 4) end },
  mg = { "fe", Fgl[462], 150, function(v) return 45 + min(Fgl[100], (v - 150) / 12) end },
  ah = { "ap", Fgl[694], 200, function(v) return 48 + min(32, (v - 200) / Fgl[100]) end },
  lol = { "lol", Fgl[1442], 200, function(v) return 50 + min(32, (v - 200) / 40) end },
  ab = { "qa", Fgl[60], 50, function(v) return 42 + min(28, (v - 50) / 3) end },
}
for _, m in ipairs(V.Gelso2) do
  local x = OLD_LIFE[m.id]
  if x then
    local get0 = m.get
    m.get = function(c)
      local d = lilla(c, x[1], x[2], x[3], x[4])
      if not d then return nil end
      if m.id == "ah" then d.a = N(c.rec.gs and c.rec.gs.as) > 0 and N(c.rec.gs.as) or G(c, Fgl[1720]) end

      if m.id == "lol" then d.a = Every(c, d.v) end
      if m.id == "ab" then
        local qc = N(c.rec.gs and c.rec.gs.qc) > 0 and N(c.rec.gs.qc) or G(c, Fgl[1392])
        if qc > 0 and d.v > 0 then d.a = floor((qc + d.v) / d.v + 0.5) end
      end
      return d
    end
    V.SRC[m.id] = { Fgl[557] }
  end
 end

local function L(id, code, least, cedro, tag, oleandro, icon, anim, unit, line, extra, o)
  local m = { id = id, [Fgl[794]] = cedro, tag = tag, [Fgl[460]] = oleandro, icon = icon, anim = anim, unit = unit, line = line, extra = extra }
  for k, v in pairs(o or {}) do m[k] = v end
  m.get = function(c) return lilla(c, code, nil, least, nil, m.low, m.div) end
  V.SRC[id] = { "gs" }
  V.Gelso2[#V.Gelso2 + 1] = m
 end
 local SH = { [Fgl[209]] = true }

local PLAIN = { w = 0.8 }
L("kb", "kb", 500, 4, Fgl[15], Fgl[970], Fgl[330], Fgl[76], Fgl[197],
  Fgl[228], Fgl[2014], PLAIN)
L("wk", "wk", 50, 5, Fgl[2025], Fgl[1878], Fgl[1355], Fgl[859], Fgl[1704],
  Fgl[668], Fgl[761], { fam = "pvp" })
L("fc", "fc", 1, 5, Fgl[1829], Fgl[1476], Fgl[329], Fgl[147], Fgl[952],
  Fgl[1244], nil, { fam = "pvp" })
L("frt", "fr", 3, 5, Fgl[1829], Fgl[1511], Fgl[2049], "point", Fgl[816],
  Fgl[2033], Fgl[543], { fam = "pvp" })
L("df", "df", 3, 6, Fgl[1190], Fgl[26], Fgl[583], Fgl[138], Fgl[1420],
  Fgl[299], Fgl[581], SH)
L("dd", "dd", 1, 6, Fgl[1981], Fgl[380], Fgl[1224], Fgl[138], Fgl[441],
  Fgl[410], Fgl[750], SH)
L("dlv", "dl", 1, 6, Fgl[927], Fgl[2287], Fgl[324], Fgl[138], Fgl[864],
  Fgl[935], nil, SH)
L("dn", "dn", 20, 6, Fgl[1051], Fgl[2211], Fgl[1360], Fgl[138], Fgl[1910],
  Fgl[127], Fgl[1583], SH)
L("bd", "bd", Fgl[100], 7, Fgl[1114], Fgl[1549], Fgl[1], Fgl[659], Fgl[1225],
  Fgl[1383], Fgl[718], { fam = Fgl[918] })
L("hp", "hp", Fgl[100], 7, Fgl[1922], Fgl[1343], Fgl[1750], Fgl[659], Fgl[2229],
  Fgl[795], nil, { fam = Fgl[918], w = 0.8 })
L("bu", "bu", Fgl[100], 7, Fgl[1774], Fgl[763], Fgl[1395], Fgl[1043], Fgl[1774],
  Fgl[747], nil, { fam = Fgl[918], w = 0.8 })
L("el", "el", 20, 7, Fgl[465], Fgl[1814], Fgl[601], Fgl[659], Fgl[465],
  Fgl[1121], nil, { fam = Fgl[918], w = 0.8 })
L("hst", "hs", 5, 7, Fgl[1276], Fgl[1748], Fgl[1050], Fgl[659], Fgl[1282],
  Fgl[991], nil, { fam = Fgl[918], w = 0.8 })
L("pt", "pt", 5, 3, Fgl[2263], Fgl[723], Fgl[2023], Fgl[1550], Fgl[276],
  Fgl[1598], nil)
L("sa", "sa", 5, 3, Fgl[1955], Fgl[834], Fgl[370], Fgl[1550], Fgl[1697],
  Fgl[1202], Fgl[120], SH)
L("ca", "ca", 20, 3, Fgl[353], Fgl[1159], Fgl[1542], Fgl[1043], Fgl[40],
  Fgl[167], Fgl[708])
L("mx", "mx", 50, 3, Fgl[506], Fgl[1515], Fgl[1448], "point", Fgl[2222],
  Fgl[418], Fgl[104])
L("mgo", "mg", 50, 8, "oro", Fgl[480], Fgl[1988], Fgl[665], Fgl[1653],
  Fgl[806], nil, { div = Fgl[1413] })
L("post", "gp", 10, 8, Fgl[1631], Fgl[38], Fgl[395], "talk", Fgl[2193],
  Fgl[820], Fgl[37], { div = 100, w = 0.8 })
L("as", "as", 200, 8, Fgl[2074], Fgl[954], Fgl[1289], "talk", Fgl[1385],
  Fgl[1499], nil, PLAIN)
L("ep", "ep", 1, 8, Fgl[1430], Fgl[1294], Fgl[1075], Fgl[1538], Fgl[459],
  Fgl[218], nil)
L("wv", "wv", 20, 9, Fgl[1617], Fgl[1966], Fgl[362], Fgl[1550], Fgl[1617],
  Fgl[349], Fgl[686], { fam = Fgl[166] })
L("hg", "hg", 1, 9, Fgl[1503], Fgl[258], Fgl[215], Fgl[1888], Fgl[1503],
  Fgl[1939], Fgl[1157], { fam = Fgl[166] })
L("ch", "ch", 5, 9, Fgl[417], Fgl[839], Fgl[1759], Fgl[1538], Fgl[360],
  Fgl[745], nil, { fam = Fgl[166] })
L("fp", "fp", 2, 9, Fgl[621], Fgl[213], Fgl[335], Fgl[305], Fgl[621],
  Fgl[2077], Fgl[852], { fam = Fgl[166] })
L("vn", "vn", 2, 9, Fgl[1271], Fgl[2239], Fgl[1586], Fgl[665], Fgl[294],
  Fgl[1734], Fgl[792], { fam = Fgl[166] })
L(Fgl[1895], "lol", 20, 9, "lol", Fgl[412], Fgl[969], "stand", Fgl[1044],
  Fgl[2026], Fgl[1264], { [Fgl[209]] = true, low = true, fam = Fgl[166] })
L("mo", "mo", 2, 10, Fgl[336], Fgl[1867], Fgl[1712], Fgl[147], Fgl[1525],
  Fgl[1330], nil, PLAIN)
L("ex", "ex", 3, 10, Fgl[155], Fgl[691], Fgl[1780], Fgl[1888], Fgl[2251],
  Fgl[558], nil, PLAIN)
L("ck", "ck", 150, 7, Fgl[1785], Fgl[1498], Fgl[1859], Fgl[659], Fgl[1171],
  Fgl[1645], nil, { fam = Fgl[918], w = 0.8 })
L("fa", "fa", 225, 6, Fgl[788], Fgl[1873], Fgl[1700], Fgl[1043], Fgl[1790],
  Fgl[630], nil, PLAIN)
L("rd", "re", 3, 4, "raid", Fgl[1101], Fgl[2230], Fgl[859], "raid",
  Fgl[369], nil, PLAIN)
L(Fgl[439], "fs", 1, 7, Fgl[85], Fgl[1407], Fgl[1496], Fgl[305], Fgl[1259],
  Fgl[1032], nil, { [Fgl[209]] = true, low = true, fam = Fgl[800] })

V.Gelso2[#V.Gelso2 + 1] = { id = "pkp", [Fgl[209]] = true, [Fgl[794]] = 5, tag = "pvp", fam = "pvp", [Fgl[460]] = Fgl[2039],
  icon = Fgl[1573], anim = Fgl[138], unit = Fgl[1843],
  line = Fgl[326], extra = Fgl[1481],
  get = function(c) return Ratio(c, "dp", "dt", 50, 40) end }
V.SRC.pkp = { "gs" }
V.Gelso2[#V.Gelso2 + 1] = { id = "bgw", [Fgl[794]] = 5, tag = Fgl[2148], fam = "pvp", [Fgl[460]] = Fgl[432],
  icon = Fgl[339], anim = Fgl[1538], unit = Fgl[451],
  line = Fgl[1945], get = function(c) return Ratio(c, "bw", "bp", 10, 55) end }
V.SRC.bgw = { "gs" }
V.Gelso2[#V.Gelso2 + 1] = { id = "bgl", [Fgl[209]] = true, [Fgl[794]] = 5, tag = Fgl[2148], fam = "pvp", [Fgl[460]] = Fgl[125],
  icon = Fgl[856], anim = Fgl[305], unit = Fgl[451],
  line = Fgl[1432], extra = Fgl[2266],
  get = function(c) return Ratio(c, "bw", "bp", 10, 35, true) end }
V.SRC.bgl = { "gs" }

V.Gelso2[#V.Gelso2 + 1] = { id = Fgl[2201], [Fgl[794]] = 7, tag = Fgl[1922], fam = Fgl[918], [Fgl[460]] = Fgl[1485],
  icon = Fgl[848], anim = Fgl[665], unit = Fgl[245],
  line = Fgl[1875], extra = Fgl[1809],
  get = function(c)
    local cls = c.rec.cls
    if cls ~= "WARRIOR" and cls ~= "ROGUE" then return nil end
    local v = N(c.rec.gs and c.rec.gs.mp)
    if v < 1 then return nil end
    return { v = v, sc = 74 + min(16, v * 4) }
  end }
V.SRC[Fgl[2201]] = { "gs" }

local function Spell(m, who, names, least, lot, more)
  m.flavour = who ~= nil or nil
  m.get = function(c)
    if who and not (who[c.rec.cls or ""] or who[c.rec.race or ""]) then return nil end
    local v, by = Casts(c, names)
    if v < least then return nil end
    local d = { v = v, sc = 60 + min(Fgl[100], Fgl[100] * (v - least) / max(1, lot - least)) }
    if more then more(c, d, by) end

    Against(c, d, function(r)
      if r == c.rec then return v end
      local jd = JD(r)
      if not (jd and type(jd.s) == "table") then return nil end
      if who and not (who[r.cls or ""] or who[r.race or ""]) then return nil end
      local n = 0
      for nm, x in pairs(jd.s) do
        for _, p in ipairs(names) do
          local hit
          if p:find("[%^%$]") then hit = nm:find(p) ~= nil else hit = nm == p end
          if hit then n = n + N(x) break end
        end
      end
      return n
    end)
    return d
  end
  V.SRC[m.id] = { Fgl[2292] }
  V.Gelso2[#V.Gelso2 + 1] = m
 end

local function malva(c)
  if V.Cover(c, Fgl[751]) < V.MIN_COVER then return nil end
  local n = St(c.rec, "dt")
  return n > 0 and n or nil
 end
 local function Top1(by)
  local k = Top(by)
  return k
 end
 local WARRIOR, MAGE, PRIEST, ROGUE = { WARRIOR = true }, { MAGE = true }, { PRIEST = true }, { ROGUE = true }
local HUNTER, WARLOCK, PALADIN = { HUNTER = true }, { WARLOCK = true }, { PALADIN = true }
local DRUID, SHAMAN = { DRUID = true }, { SHAMAN = true }

Spell({ id = Fgl[1970], [Fgl[794]] = 4, tag = Fgl[1970], fam = Fgl[1614], [Fgl[460]] = Fgl[1177], icon = Fgl[1946], anim = Fgl[859],
  unit = Fgl[1885], line = Fgl[2282], extra = Fgl[1418] },
  WARRIOR, { Fgl[1176], Fgl[654] }, 500, Fgl[154])
Spell({ id = Fgl[1140], [Fgl[794]] = 4, tag = Fgl[1140], fam = Fgl[1614], [Fgl[460]] = Fgl[179], icon = Fgl[491], anim = Fgl[859],
  unit = Fgl[2202], line = Fgl[635],
  extra = Fgl[1753], alt = Fgl[425] },
  WARRIOR, { Fgl[1999], Fgl[1768], Fgl[2302] }, 300, Fgl[79],
  function(c, d) local sb = Casts(c, { Fgl[1893] }) if sb >= 100 then d.a = sb end end)

Spell({ id = Fgl[555], [Fgl[794]] = 7, tag = Fgl[555], fam = Fgl[1614], [Fgl[460]] = Fgl[960], icon = Fgl[1283], anim = Fgl[1550],
  unit = Fgl[2202], line = Fgl[270],
  extra = Fgl[2256],
  alt = Fgl[282] },
  MAGE, { Fgl[1708] }, 100, Fgl[1566],
  function(c, d)

    local n = 0
    for _, id in ipairs({ Fgl[211], Fgl[1255], Fgl[1412], Fgl[1618], Fgl[2129], Fgl[923], Fgl[984] }) do
      local it = c.j and c.j.items and c.j.items[id]
      if type(it) == "table" then n = n + N(it.made) end
    end
    if n > d.v then d.a = n end
  end)
Spell({ id = Fgl[1688], [Fgl[794]] = 4, tag = Fgl[1688], fam = Fgl[1614], [Fgl[460]] = Fgl[837], icon = Fgl[874], anim = Fgl[665],
  unit = Fgl[2028], line = Fgl[2151], extra = Fgl[422] },
  MAGE, { Fgl[551] }, 50, 800)
Spell({ id = Fgl[2184], [Fgl[794]] = 3, tag = Fgl[2184], fam = Fgl[1614], [Fgl[460]] = Fgl[789], icon = Fgl[2023], anim = Fgl[1550],
  unit = Fgl[2263], line = Fgl[2258],
  extra = Fgl[1067], alt = Fgl[932] },
  MAGE, { Fgl[1654] }, 10, 200,
  function(c, d) local t = Casts(c, { Fgl[2097] }) if t >= 5 then d.a = t end end)
Spell({ id = Fgl[913], [Fgl[794]] = 9, tag = Fgl[913], fam = Fgl[1614], [Fgl[460]] = Fgl[2004], icon = Fgl[1937], anim = "talk",
  unit = Fgl[2202], line = Fgl[997], extra = Fgl[1668] },
  MAGE, { Fgl[1705], Fgl[221] }, 300, Fgl[1088])

Spell({ id = Fgl[1250], [Fgl[794]] = 3, tag = Fgl[1250], fam = Fgl[1614], [Fgl[460]] = Fgl[1639], icon = Fgl[370], anim = Fgl[1550],
  unit = Fgl[1725], line = Fgl[1328], extra = Fgl[2114] },
  WARLOCK, { Fgl[2090] }, 10, 150)
Spell({ id = Fgl[2018], [Fgl[794]] = 7, tag = Fgl[2018], fam = Fgl[1614], [Fgl[460]] = Fgl[2281], icon = Fgl[1029], anim = Fgl[1043],
  unit = Fgl[1104], line = Fgl[2088], extra = Fgl[1769] },
  WARLOCK, { Fgl[776] }, 300, Fgl[1650])
Spell({ id = Fgl[1959], [Fgl[794]] = 9, tag = Fgl[1959], fam = Fgl[1614], [Fgl[460]] = Fgl[925], icon = Fgl[813], anim = "point",
  unit = Fgl[2202], line = Fgl[2181], extra = Fgl[1735] },
  WARLOCK, { Fgl[205] }, 20, 200)

Spell({ id = Fgl[1128], [Fgl[794]] = 4, tag = Fgl[1128], fam = Fgl[1614], [Fgl[460]] = Fgl[1187], icon = Fgl[1518], anim = Fgl[147],
  unit = Fgl[518], line = Fgl[946], extra = Fgl[905] },
  PRIEST, { Fgl[996] }, 500, Fgl[154])
Spell({ id = Fgl[861], [Fgl[794]] = 5, tag = Fgl[861], fam = Fgl[1614], [Fgl[460]] = Fgl[553], icon = Fgl[1198], anim = Fgl[665],
  unit = Fgl[2202], line = Fgl[1500], extra = Fgl[911] },
  PRIEST, { Fgl[1605] }, 15, 200)

Spell({ id = Fgl[1519], [Fgl[794]] = 6, tag = Fgl[1519], fam = Fgl[1614], [Fgl[460]] = Fgl[512], icon = Fgl[546], anim = Fgl[1043],
  unit = Fgl[354], line = Fgl[1659], extra = Fgl[596] },
  { PRIEST = true, PALADIN = true, SHAMAN = true, DRUID = true }, { Fgl[494], Fgl[1526], Fgl[1601], Fgl[39] }, 15, 250)

Spell({ id = Fgl[637], [Fgl[209]] = true, [Fgl[794]] = 6, tag = Fgl[637], fam = Fgl[1614], [Fgl[460]] = Fgl[1501], icon = Fgl[2203], anim = Fgl[76],
  unit = Fgl[2104], line = Fgl[1482], extra = Fgl[1632] },
  PALADIN, { Fgl[2273], Fgl[453] }, Fgl[100], 300)
Spell({ id = Fgl[1603], [Fgl[794]] = 9, tag = Fgl[1603], fam = Fgl[1614], [Fgl[460]] = Fgl[902], icon = Fgl[2205], anim = Fgl[147],
  unit = Fgl[50], line = Fgl[1520], extra = Fgl[1587] },
  PALADIN, { Fgl[151], Fgl[1891] }, 300, Fgl[1650])

Spell({ id = Fgl[983], [Fgl[794]] = 4, tag = Fgl[983], fam = Fgl[1614], [Fgl[460]] = Fgl[2259], icon = Fgl[1679], anim = "point",
  unit = Fgl[1669], line = Fgl[2068], extra = Fgl[759] },
  ROGUE, { Fgl[1883] }, 100, Fgl[1566])
Spell({ id = Fgl[1962], [Fgl[794]] = 6, tag = Fgl[1962], fam = Fgl[1614], [Fgl[460]] = Fgl[764], icon = Fgl[1221], anim = "stand",
  unit = Fgl[1568], line = Fgl[210], extra = Fgl[1685],
  alt = Fgl[2134] },
  ROGUE, { Fgl[2032] }, Fgl[100], 400, function(c, d) d.a = malva(c) end)

Spell({ id = Fgl[1673], [Fgl[209]] = true, [Fgl[794]] = 6, tag = Fgl[1673], fam = Fgl[1614], [Fgl[460]] = Fgl[620], icon = Fgl[523], anim = Fgl[1043],
  unit = Fgl[2202], line = Fgl[2006],
  extra = Fgl[885],
  alt = Fgl[183] },
  HUNTER, { Fgl[45] }, 20, 300, function(c, d) local f = Casts(c, { Fgl[1543] }) if f >= 20 then d.a = f end end)
Spell({ id = Fgl[564], [Fgl[794]] = 6, tag = Fgl[564], fam = Fgl[1614], [Fgl[460]] = Fgl[1422], icon = Fgl[1573], anim = Fgl[138],
  unit = Fgl[670], line = Fgl[520], extra = Fgl[287],
  alt = Fgl[1557] },
  HUNTER, { Fgl[565] }, 100, Fgl[1566], function(c, d) d.a = malva(c) end)

Spell({ id = Fgl[1812], [Fgl[794]] = 4, tag = Fgl[1812], fam = Fgl[1614], [Fgl[460]] = Fgl[1926], icon = Fgl[1238], anim = Fgl[76],
  unit = Fgl[1781], line = Fgl[1316], extra = Fgl[407],
  alt = Fgl[1917] },
  DRUID, { Fgl[998], Fgl[2092], Fgl[337], Fgl[1374], Fgl[982], Fgl[1030] }, 500, Fgl[225],
  function(c, d, by) d.a = Top1(by) end)

Spell({ id = Fgl[1930], [Fgl[794]] = 3, tag = Fgl[1930], fam = Fgl[1614], [Fgl[460]] = Fgl[381], icon = Fgl[385], anim = Fgl[859],
  unit = Fgl[2202], line = Fgl[721], extra = Fgl[1169] },
  SHAMAN, { Fgl[1621] }, 300, Fgl[1650])
Spell({ id = Fgl[185], [Fgl[794]] = 4, tag = Fgl[185], fam = Fgl[1614], [Fgl[460]] = Fgl[578], icon = Fgl[725], anim = Fgl[1043],
  unit = Fgl[185], line = Fgl[1898], extra = Fgl[922] },
  SHAMAN, { Fgl[445] }, Fgl[1188], Fgl[1413])
Spell({ id = Fgl[1489], [Fgl[794]] = 3, tag = Fgl[1489], fam = Fgl[1614], [Fgl[460]] = Fgl[1714], icon = Fgl[1005], anim = Fgl[1550],
  unit = Fgl[176], line = Fgl[1257], extra = Fgl[1861] },
  SHAMAN, { Fgl[744] }, 10, 150)

Spell({ id = Fgl[2324], [Fgl[794]] = 4, tag = Fgl[2324], fam = Fgl[1614], [Fgl[460]] = Fgl[118], icon = Fgl[1173], anim = Fgl[859],
  unit = Fgl[2202], line = Fgl[2024], extra = Fgl[302] },
  { WARRIOR = true, PRIEST = true, WARLOCK = true }, { Fgl[728], Fgl[1458], Fgl[674], Fgl[346] }, 100, Fgl[1188])

Spell({ id = Fgl[233], [Fgl[794]] = 4, tag = Fgl[1960], [Fgl[460]] = Fgl[1061], icon = Fgl[5], anim = Fgl[859],
  unit = Fgl[388], line = Fgl[508], extra = Fgl[1057] },
  { [Fgl[367]] = true }, { Fgl[134] }, 100, Fgl[1566])
Spell({ id = Fgl[1938], [Fgl[794]] = 7, tag = Fgl[1960], [Fgl[460]] = Fgl[1404], icon = Fgl[424], anim = Fgl[659],
  unit = Fgl[1321], line = Fgl[899], extra = Fgl[1031] },
  { [Fgl[675]] = true, [Fgl[2197]] = true }, { Fgl[1495] }, Fgl[100], 400)
Spell({ id = Fgl[1046], [Fgl[794]] = 6, tag = Fgl[1960], [Fgl[460]] = Fgl[540], icon = Fgl[384], anim = Fgl[76],
  unit = Fgl[2202], line = Fgl[1757],
  extra = Fgl[2124] },
  { [Fgl[675]] = true, [Fgl[2197]] = true }, { Fgl[1507] }, 50, 600)
Spell({ id = Fgl[811], [Fgl[794]] = 4, tag = Fgl[1960], [Fgl[460]] = Fgl[692], icon = Fgl[926], anim = Fgl[859],
  unit = Fgl[2202], line = Fgl[318], extra = Fgl[1808] },
  { [Fgl[1309]] = true }, { Fgl[1556] }, 100, Fgl[1566])
Spell({ id = Fgl[1273], [Fgl[794]] = 4, tag = Fgl[1960], [Fgl[460]] = Fgl[1990], icon = Fgl[1472], anim = Fgl[859],
  unit = Fgl[2202], line = Fgl[738], extra = Fgl[937] },
  { Orc = true }, { Fgl[1439] }, 100, Fgl[1566])

Spell({ id = Fgl[434], [Fgl[794]] = 7, tag = Fgl[1561], fam = Fgl[290], [Fgl[460]] = Fgl[164], icon = Fgl[466], anim = Fgl[1043],
  unit = Fgl[756], line = Fgl[644],
  extra = Fgl[2021], alt = Fgl[2061] },
  nil, { Fgl[1693] }, 500, Fgl[1413],
  function(c, d, by)
    local menta = N(c.rec.gs and c.rec.gs.kc)
    if menta == 0 then menta = G(c, Fgl[979]) end
    if menta > 0 and d.v > menta then d.a, d.sc = menta, max(d.sc, 92) end
    local k = Top1(by)
    if k then d.b = k:gsub(Fgl[1693], "") end
  end)
V.SRC[Fgl[434]] = { Fgl[2292], Fgl[557] }
Spell({ id = Fgl[1219], [Fgl[794]] = 7, tag = Fgl[1219], fam = Fgl[290], [Fgl[460]] = Fgl[1174], icon = Fgl[2072], anim = "talk",
  unit = Fgl[1276], line = Fgl[1213], extra = Fgl[1192] },
  nil, { Fgl[1446], Fgl[1665], Fgl[1541] }, 200, Fgl[1218])
Spell({ id = Fgl[2267], [Fgl[794]] = 7, tag = Fgl[2267], fam = Fgl[290], [Fgl[460]] = Fgl[972], icon = Fgl[2144], anim = Fgl[1043],
  unit = Fgl[1593], line = Fgl[90], extra = Fgl[1874] },
  nil, { Fgl[841] }, 100, Fgl[1218])

V.AGES = {
  { from = 6, age = 72, [Fgl[460]] = Fgl[173], who = Fgl[139] },
  { from = 12, age = 13, [Fgl[460]] = Fgl[840], who = Fgl[502] },
  { from = 17, age = 45, [Fgl[460]] = Fgl[1048], who = Fgl[479] },
  { from = 20, age = 38, [Fgl[460]] = Fgl[873], who = Fgl[2017] },
  { from = 23, age = 22, [Fgl[460]] = Fgl[1325], who = Fgl[1210] },
  { from = 26, age = 300, [Fgl[460]] = Fgl[1595], who = Fgl[2300] },
}
V.Gelso2[#V.Gelso2 + 1] = { id = "eta", [Fgl[794]] = 9, tag = "eta", fam = Fgl[805], [Fgl[460]] = "%D", icon = Fgl[1197], anim = "talk",
  unit = Fgl[1166], line = Fgl[1070], extra = Fgl[14],
  more = function(o) local x = V.AGES[N(o.b)] return x and { d = x[Fgl[460]], e = x.who } or {} end,
  get = function(c)
    local k = Clock(c)
    if not k then return nil end
    local acc, mid, muschio, ph = 0, nil, 0, nil
    for i = 0, 23 do
      local h = (6 + i) % 24
      local s = k.hours[h] or 0
      acc = acc + s
      if not mid and acc >= k.tot / 2 then mid = 6 + i end
      if s > muschio then muschio, ph = s, h end
    end
    local idx = 1
    for i, x in ipairs(V.AGES) do if mid >= x.from then idx = i end end
    local hour = ph == 0 and Fgl[1115] or ph == 12 and Fgl[1335] or (ph == 1 or ph == 13) and Fgl[1318] or (Fgl[1982] .. ph)
    return { v = V.AGES[idx].age, a = hour, b = idx, sc = 84 }
  end }
V.SRC.eta = { Fgl[34] }

V.Gelso2[#V.Gelso2 + 1] = { id = Fgl[726], [Fgl[209]] = true, [Fgl[794]] = 9, tag = Fgl[726], fam = Fgl[805], [Fgl[460]] = Fgl[1683],
  icon = Fgl[1576], anim = Fgl[665], unit = Fgl[1035],
  line = Fgl[1643], extra = Fgl[884],
  get = function(c)
    local k = Clock(c)
    if not k then return nil end
    local p = floor(100 * k.office / k.tot + 0.5)
    if p < 25 then return nil end
    return { v = p, pct = true, sc = 60 + min(Fgl[100], (p - 25) * 1.2) }
  end }
V.SRC[Fgl[726]] = { Fgl[34] }

V.Gelso2[#V.Gelso2 + 1] = { id = Fgl[989], [Fgl[209]] = true, [Fgl[794]] = 9, tag = Fgl[989], fam = Fgl[805], [Fgl[460]] = Fgl[1488],
  icon = Fgl[1216], anim = Fgl[659], unit = Fgl[2301],
  line = Fgl[2206], extra = Fgl[785],
  get = function(c)
    local k = Clock(c)
    if not k or k.lunch < 3 or k.lunch < 0.6 * k[Fgl[180]] then return nil end
    return { v = k.lunch, a = k[Fgl[180]], sc = 66 + min(20, 20 * k.lunch / max(1, k[Fgl[180]])) }
  end }
V.SRC[Fgl[989]] = { Fgl[34] }

local function To50(r) local s = r and r.mp and N(r.mp[50]) or 0 return s > 0 and floor(s / Fgl[863]) or nil end
 V.Gelso2[#V.Gelso2 + 1] = { id = Fgl[1548], [Fgl[794]] = 2, tag = Fgl[1548], [Fgl[460]] = Fgl[1831], icon = Fgl[737], anim = Fgl[1538],
  unit = Fgl[541], top = Fgl[1007], line = Fgl[548],
  extra = Fgl[1417],
  get = function(c)
    if not To50(c.rec) then return nil end
    local d = cappero(c, To50, Fgl[1845], true)
    if not d or d.rk ~= 1 or d.y == "tie" or N(d.pn) < 4 then return nil end
    return d
  end }
V.SRC[Fgl[1548]] = { Fgl[1594] }
V.Gelso2[#V.Gelso2 + 1] = { id = Fgl[2101], [Fgl[209]] = true, [Fgl[794]] = 2, tag = Fgl[1548], [Fgl[460]] = Fgl[428], icon = Fgl[1170], anim = "stand",
  unit = Fgl[541], top = Fgl[1832], line = Fgl[1161],
  extra = Fgl[1424],
  get = function(c)
    if not To50(c.rec) then return nil end
    local d = cappero(c, To50, 1)
    if not d or d.rk ~= 1 or d.y == "tie" or N(d.pn) < 4 then return nil end
    d.y = nil
    d.sc = 70
    return d
  end }
V.SRC[Fgl[2101]] = { Fgl[1594] }

local function Months(days)
  local m = N(days) / 21.7
  if m < 1 then return nil end
  local n, f = floor(m), m - floor(m)
  if f >= 0.7 then return Fgl[716] .. (n + 1 == 1 and Fgl[1184] or ((NUM[n + 1] or tostring(n + 1)) .. Fgl[1717])) end
  return Fgl[279] .. (n == 1 and Fgl[1184] or ((NUM[n] or tostring(n)) .. Fgl[1717]))
end
 V.Gelso2[#V.Gelso2 + 1] = { id = Fgl[2192], [Fgl[794]] = 2, tag = Fgl[1548], [Fgl[460]] = Fgl[114], icon = Fgl[31], anim = Fgl[76],
  unit = Fgl[21], line = Fgl[1968], extra = Fgl[736],
  more = function(o) return { d = Months(o.v) } end,
  get = function(c)
    local d = cappero(c, function(r) return floor(St(r, "pt") / Fgl[863] / 8) end, 20)
    if not d or d.rk ~= 1 or d.y == "tie" then return nil end
    d.sc = min(68, d.sc)
    return d
  end }
V.SRC[Fgl[2192]] = { Fgl[1594] }

V.Gelso2[#V.Gelso2 + 1] = { id = Fgl[2012], [Fgl[209]] = true, [Fgl[794]] = 6, tag = Fgl[2012], [Fgl[460]] = Fgl[915], icon = Fgl[1719], anim = Fgl[305],
  unit = Fgl[1647], rt = Fgl[1940], line = Fgl[1058], extra = Fgl[2008],
  get = function(c)
    local by, zs, n = {}, {}, 0
    for _, x in ipairs(c.j and c.j[Fgl[1862]] or {}) do
      local lv = N(x.lv)
      if lv > 0 then
        by[lv] = (by[lv] or 0) + 1
        n = n + 1
        if x.z then zs[lv] = zs[lv] or {} zs[lv][x.z] = (zs[lv][x.z] or 0) + 1 end
      end
    end
    local list = {}
    for lv, k in pairs(by) do list[#list + 1] = { lv = lv, k = k } end
    table.sort(list, function(a, b) if a.k ~= b.k then return a.k > b.k end return a.lv < b.lv end)
    local w = list[1]
    if not w or w.k < 12 or w.k < 2.5 * n / max(1, #list) then return nil end
    local d = { v = w.k, a = w.lv, sc = 55 + min(Fgl[100], w.k), r = {} }
    local z, zn = Top(zs[w.lv])
    if z and zn >= 0.5 * w.k then d.b = z end
    for i = 1, min(4, #list) do d.r[i] = { n = Fgl[889] .. list[i].lv, v = list[i].k, i = i, me = i == 1 or nil } end
    return d
  end }
V.SRC[Fgl[2012]] = { Fgl[1375] }

V.Gelso2[#V.Gelso2 + 1] = { id = Fgl[584], [Fgl[209]] = true, [Fgl[794]] = 10, tag = Fgl[706], [Fgl[460]] = Fgl[477], icon = Fgl[1378], anim = "point",
  unit = Fgl[2167], line = Fgl[1589], extra = Fgl[1478],
  get = function(c)
    local tg = c.j and c.j.together
    if type(tg) ~= "table" then return nil end
    local most = 0
    for _, s in pairs(tg) do if N(s) > most then most = N(s) end end
    if most < 20 * Fgl[863] then return nil end
    local low
    for _, p in ipairs(c.peers) do
      local s = N(p.guid and tg[p.guid])
      if p.guid and p.ms and N(p.ms[10]) > 0 and N(p.ms[50]) > 0 and s < 2 * Fgl[863] and (not low or s < low.s) then low = { s = s, n = Short(p.name) } end
    end
    if not low then return nil end
    return { v = floor(low.s / 60), a = low.n, sc = 62 }
  end }
V.SRC[Fgl[584]] = { Fgl[2071] }

V.Gelso2[#V.Gelso2 + 1] = { id = Fgl[77], [Fgl[794]] = 4, tag = Fgl[77], [Fgl[460]] = Fgl[2323], icon = Fgl[2252], anim = Fgl[147],
  unit = Fgl[1686], line = Fgl[1841], extra = Fgl[1267],
  get = function(c)
    if not (c.j and c.j.dungeons and c.j.together) then return nil end
    local with = {}
    for _, x in ipairs(c.j.dungeons) do
      if x.counted then for _, n in ipairs(x.with or {}) do with[n] = (with[n] or 0) + 1 end end
    end
    local mate, k = Top(with)
    if not mate or k < 15 then return nil end
    local best, bs = nil, 0
    for g, s in pairs(c.j.together) do
      local r = c.all[g]
      if r and g ~= c.guid and N(s) > bs then best, bs = r.name, N(s) end
    end
    if not best or Short(best) == Short(mate) then return nil end
    return { v = k, a = Short(mate), b = Short(best), sc = 64 }
  end }
V.SRC[Fgl[77]] = { Fgl[189], Fgl[2071] }

V.Gelso2[#V.Gelso2 + 1] = { id = Fgl[2087], [Fgl[209]] = true, [Fgl[794]] = 5, tag = Fgl[2069], fam = "pvp", [Fgl[460]] = Fgl[99], icon = Fgl[1817], anim = "point",
  unit = Fgl[872], line = Fgl[851], extra = Fgl[296],
  get = function(c)
    local v = Casts(c, { Fgl[2194] })
    if v < Fgl[100] then return nil end
    local gs = c.rec.gs or {}
    local lost = N(gs.ul) > 0 and N(gs.ul) or G(c, Fgl[2073])
    local won = N(gs.uw) > 0 and N(gs.uw) or G(c, Fgl[82])
    if lost <= won or lost < 20 then return nil end
    return { v = v, a = lost, sc = 66 + min(20, 20 * (lost - won) / lost) }
  end }
V.SRC[Fgl[2087]] = { Fgl[2292], Fgl[557] }

local GUARDS = { Fgl[216], Fgl[124], Fgl[1475], Fgl[1025], Fgl[91], Fgl[158], Fgl[386], Fgl[908], Fgl[187],
  Fgl[2035], Fgl[57], Fgl[1076], Fgl[84], Fgl[1229], Fgl[327], Fgl[1181], Fgl[112], Fgl[1690],
  Fgl[1983], Fgl[1824] }
V.Gelso2[#V.Gelso2 + 1] = { id = Fgl[159], [Fgl[794]] = 5, tag = Fgl[1622], [Fgl[460]] = Fgl[110], icon = Fgl[2091], anim = Fgl[859],
  unit = Fgl[1622], rt = Fgl[1684], line = Fgl[519], extra = Fgl[521],
  get = function(c)
    if not c.horde or not (c.j and c.j[Fgl[1249]]) or not V.Frassino(c) then return nil end
    local v, rows = 0, {}
    for _, k in pairs(c.j[Fgl[1249]]) do
      local n = type(k) == "table" and k.n
      if type(n) == "string" and (n:find(Fgl[420]) or n:find(Fgl[1340]) or n:find(Fgl[1227]) or n:find(Fgl[1411]) or n:find(Fgl[1182])) then
        local ours = false
        for _, p in ipairs(GUARDS) do if n:find(p) then ours = true break end end
        if ours then v = v + N(k.c) rows[#rows + 1] = { n = n, v = N(k.c) } end
      end
    end
    if v < 10 then return nil end
    table.sort(rows, function(a, b) if a.v ~= b.v then return a.v > b.v end return a.n < b.n end)
    local d = { v = v, sc = 60 + min(Fgl[100], v / 5), r = {} }
    for i = 1, min(4, #rows) do d.r[i] = { n = rows[i].n, v = rows[i].v, i = i } end
    return d
  end }
V.SRC[Fgl[159]] = { Fgl[1363] }

V.Gelso2[#V.Gelso2 + 1] = { id = Fgl[1258], [Fgl[794]] = 8, tag = Fgl[1430], [Fgl[460]] = Fgl[1803], icon = Fgl[1090], anim = Fgl[1538],
  unit = Fgl[397], line = Fgl[2158], extra = Fgl[610],
  get = function(c)
    local fe = c.rec.fe
    if type(fe) ~= "table" or N(fe.at) <= 0 or not fe.n then return nil end
    local second, sn, others = nil, nil, 0
    for _, p in ipairs(c.peers) do
      local at = type(p.fe) == "table" and N(p.fe.at) or 0
      if at > 0 then
        others = others + 1
        if at <= N(fe.at) then return nil end
        if not second or at < second then second, sn = at, Short(p.name) end
      end
    end
    if others < 2 then return nil end
    local days = floor((second - N(fe.at)) / Fgl[1852])
    if days < 1 then return nil end
    return { v = days, a = fe.n, b = V.LDate(fe.at), c = sn, sc = 80 + min(15, days) }
  end }
V.SRC[Fgl[1258]] = { Fgl[690] }

V.Gelso2[#V.Gelso2 + 1] = { id = Fgl[1766], [Fgl[794]] = 8, tag = Fgl[175], [Fgl[460]] = Fgl[1071], icon = Fgl[1742], anim = Fgl[76],
  unit = Fgl[986], line = Fgl[1698], extra = Fgl[1869],
  get = function(c)
    local d = cappero(c, function(r) local il = N(r.il) return il > 0 and floor(il + 0.5) or nil end, 1)
    if not d or d.rk ~= 1 or d.y == "tie" or N(d.pn) < 4 then return nil end
    d.y, d.sc = nil, 66
    return d
  end }
V.SRC[Fgl[1766]] = { "now" }

local function GsOr(c, code, name)
  local v = N(c.rec.gs and c.rec.gs[code])
  if v == 0 then v = G(c, name) end
  return v
 end
 local function ginepro(o)
  local n = N(o.a)
  return { d = n == 0 and "mai" or n == 1 and Fgl[2127] or (Fgl[1153] .. Th(n) .. Fgl[1678]) }
end
 V.Gelso2[#V.Gelso2 + 1] = { id = Fgl[1409], [Fgl[794]] = 7, tag = Fgl[350], fam = Fgl[918], [Fgl[460]] = Fgl[511], icon = Fgl[1859], anim = Fgl[659],
  unit = Fgl[2140], line = Fgl[1592], extra = Fgl[2190], more = ginepro,
  get = function(c)
    local fe, bd = GsOr(c, "fe", Fgl[462]), GsOr(c, "bd", Fgl[658])
    if fe < 100 or bd * 20 > fe then return nil end
    return { v = fe, a = bd, sc = 70 }
  end }
V.SRC[Fgl[1409]] = { Fgl[557] }
V.Gelso2[#V.Gelso2 + 1] = { id = Fgl[886], [Fgl[794]] = 7, tag = Fgl[350], fam = Fgl[918], [Fgl[460]] = Fgl[1320], icon = Fgl[1], anim = Fgl[659],
  unit = Fgl[1225], line = Fgl[2254], extra = Fgl[862],
  more = ginepro,
  get = function(c)
    local fe, bd = GsOr(c, "fe", Fgl[462]), GsOr(c, "bd", Fgl[658])
    if bd < 300 or fe * 10 > bd then return nil end
    return { v = bd, a = fe, sc = 70 }
  end }
V.SRC[Fgl[886]] = { Fgl[557] }

V.Gelso2[#V.Gelso2 + 1] = { id = "dws", [Fgl[209]] = true, [Fgl[794]] = 5, tag = Fgl[393], fam = "pvp", [Fgl[460]] = Fgl[136], icon = Fgl[1573], anim = Fgl[138],
  unit = Fgl[13], line = Fgl[561],
  extra = Fgl[1951],
  get = function(c)
    local d = lilla(c, "dw", Fgl[814], 20)
    if not d then return nil end
    local b = G(c, Fgl[2243])
    if b > 0 and d.v / b >= 2 then d.a = floor(d.v / b + 0.5) end
    return d
  end }
V.SRC.dws = { "gs" }

V.Gelso2[#V.Gelso2 + 1] = { id = Fgl[780], [Fgl[794]] = 11, tag = Fgl[780], fam = Fgl[706], [Fgl[460]] = Fgl[487],
  icon = Fgl[142], anim = Fgl[1538], unit = Fgl[706],
  line = Fgl[1304], extra = Fgl[786],
  get = function(c)
    local function In(g)
      local n = 0
      for _, p in pairs(c.all) do
        local jd = p.guid ~= g and JD(p)
        for _, x in ipairs(jd and jd.t or {}) do if x.g == g then n = n + 1 break end end
      end
      return n
    end
    local v = In(c.guid)
    if v < 3 then return nil end
    local d = { v = v, sc = 62 + min(20, v * 3) }
    Against(c, d, function(r) if r == c.rec then return v end return JD(r) and In(r.guid) or nil end)
    if d.rk and d.rk > 1 then return nil end
    return d
  end }
V.SRC[Fgl[780]] = { "now" }

V.Gelso2[#V.Gelso2 + 1] = { id = Fgl[243], [Fgl[794]] = 9, tag = Fgl[243], fam = Fgl[805], [Fgl[460]] = Fgl[1837],
  icon = Fgl[370], anim = Fgl[665], unit = Fgl[1980],
  line = Fgl[1145], extra = Fgl[181],
  get = function(c)
    local jd = c.rec.jd
    local v = type(jd) == "table" and type(jd.o) == "table" and N(jd.o.n)
    if not v or v < 15 then return nil end
    local d = { v = v, pct = true, sc = 60 + min(25, v - 15) }
    Against(c, d, function(r) if r == c.rec then return v end local x = JD(r) return x and x.o and N(x.o.n) or nil end)
    if not d.rk or d.rk > 1 then return nil end
    return d
  end }
V.SRC[Fgl[243]] = { "now" }

V.Gelso2[#V.Gelso2 + 1] = { id = Fgl[1440], [Fgl[794]] = 9, tag = Fgl[1440], fam = Fgl[805], [Fgl[460]] = Fgl[1232],
  icon = Fgl[1303], anim = Fgl[1550], unit = Fgl[936],
  line = Fgl[371], extra = Fgl[1571],
  get = function(c)
    local jd = c.rec.jd
    local m = type(jd) == "table" and type(jd.o) == "table" and N(jd.o.m)
    if not m or m <= 0 or m >= 20 then return nil end
    local d = { v = m % 24, a = (m % 24) == 12 and Fgl[1335] or (Fgl[1982] .. (m % 24)), sc = 66 }
    Against(c, d, function(r) if r == c.rec then return Fgl[100] - m end local x = JD(r) return x and x.o and (Fgl[100] - N(x.o.m)) or nil end)
    if not d.rk or d.rk > 1 or not d.pn or d.pn < 4 then return nil end
    d.r, d.y = nil, nil
    return d
  end }
V.SRC[Fgl[1440]] = { "now" }

V.Gelso2[#V.Gelso2 + 1] = { id = Fgl[865], [Fgl[209]] = true, [Fgl[794]] = 3, tag = Fgl[865], [Fgl[460]] = Fgl[714],
  icon = Fgl[735], anim = Fgl[305], unit = Fgl[1437], rt = Fgl[1940],
  line = Fgl[52], extra = Fgl[12],
  get = function(c)
    local at = {}
    for _, x in ipairs(c.j and c.j.levels or {}) do
      local l, pt = N(x.lv), N(x.pt)
      if l > 1 and pt > 0 then at[l] = { pt = pt, z = x.z } end
    end
    local early = false
    for l = 2, 12 do if at[l] then early = true break end end
    if not early then return nil end
    local list, sum = {}, 0
    for l, x in pairs(at) do
      local p = at[l - 1]
      if p and x.pt > p.pt then
        local hrs = (x.pt - p.pt) / Fgl[863]
        list[#list + 1] = { lv = l, h = hrs, z = x.z }
        sum = sum + hrs
      end
    end
    if #list < 15 then return nil end
    table.sort(list, function(a, b) if a.h ~= b.h then return a.h > b.h end return a.lv < b.lv end)
    local w = list[1]
    local avg = (sum - w.h) / (#list - 1)
    if w.h < 4 or w.h < 3 * avg then return nil end
    local hr = function(x) local r = floor(x + 0.5) return r == 1 and Fgl[1473] or (r < 1 and Fgl[594] or (r .. Fgl[1167])) end
    local d = { v = floor(w.h + 0.5), a = w.lv, b = w.z or Fgl[1111], c = hr(avg), sc = 56 + min(28, (w.h / max(avg, 0.1)) * 2), r = {} }
    for i = 1, min(4, #list) do d.r[i] = { n = Fgl[889] .. list[i].lv, v = floor(list[i].h + 0.5), i = i, me = i == 1 or nil } end
    return d
  end }
V.SRC[Fgl[865]] = { Fgl[2218] }

V.Gelso2[#V.Gelso2 + 1] = { id = Fgl[2080], [Fgl[794]] = 3, tag = Fgl[2080], [Fgl[460]] = Fgl[1097], icon = Fgl[737],
  anim = Fgl[76], kind = "text", unit = "", line = Fgl[833],
  extra = Fgl[29],
  get = function(c)
    local days, best = {}, nil
    for _, x in ipairs(c.j and c.j.levels or {}) do
      local l, t = N(x.lv), N(x.at)
      if l >= 21 and t > 0 then
        local p = LocalParts(t)
        local k = p.year * Fgl[1413] + p.month * 100 + p.day
        local d = days[k] or { n = 0, lo = l, hi = l, at = t }
        d.n = d.n + 1
        d.lo, d.hi = min(d.lo, l), max(d.hi, l)
        days[k] = d
        if not best or d.n > best.n then best = d end
      end
    end
    if not best or best.n < 4 then return nil end
    return { v = best.n, a = V.LDate(best.at), b = best.lo - 1, c = best.hi, sc = 52 + min(Fgl[100], (best.n - 4) * 7) }
  end }
V.SRC[Fgl[2080]] = { Fgl[2218] }

V.Cicoria = { ca = true, [Fgl[2314]] = true, as = true, ah = true, bu = true, hst = true, el = true, hp = true, pt = true,
  wv = true, ch = true, bd = true, mg = true, mo = true, ck = true, fa = true, rd = true, [Fgl[819]] = true, mx = true,
  ex = true, mgo = true, hs = true, lc = true, he = true, mi = true, sk = true, [Fgl[1219]] = true }
do
  local keep = {}
  for _, m in ipairs(V.Gelso2) do if not V.Cicoria[m.id] then keep[#keep + 1] = m end end
  V.Gelso2 = keep
 end

V.BY = {}
for _, m in ipairs(V.Gelso2) do
  if V.BY[m.id] and U.Log then U.Log(Fgl[1539], Fgl[1597] .. m.id) end
  V.BY[m.id] = m
 end

V.Susino = {}
V.Arnica2 = Fgl[1530]

local function Time(c)
  local d = { lv = N(c.rec.lv) }
  local mp, ms = c.rec.mp or {}, c.rec.ms or {}
  d.h = floor(N(mp[60]) > 0 and N(mp[60]) / Fgl[863] or St(c.rec, "pt") / Fgl[863])
  local start = c.start or 0
  local at = N(ms[60]) > 0 and N(ms[60]) or (U.Now and U.Now()) or 0
  if start > 0 and at > start then d.days = floor((at - start) / Fgl[1852]) + 1 end

  d.bars = {}
  local prev, from = 0, 1
  for lv = 10, 60, 10 do
    local s = N(mp[lv])
    if s > 0 and s >= prev then d.bars[#d.bars + 1] = { from = from, lv = lv, h = floor((s - prev) / Fgl[863] + 0.5) } prev, from = s, lv end
  end

  if c.j and c.j.levels and V.Cover(c, Fgl[1077]) >= V.MIN_COVER then
    local by = {}
    for _, x in ipairs(c.j.levels) do if x.lv and x.pt then by[x.lv] = x end end
    local best
    for lv, x in pairs(by) do
      local p = by[lv - 1]
      if p and N(x.pt) > N(p.pt) then
        local s = N(x.pt) - N(p.pt)
        if not best or s > best.s then best = { lv = lv - 1, s = s, z = x.z } end
      end
    end
    if best then d.hard = { lv = best.lv, h = floor(best.s / Fgl[863] + 0.5), z = best.z } end
  end

  if N(ms[60]) > 0 then
    local rank = 1
    for _, p in pairs(c.all) do if p ~= c.rec and p.ms and N(p.ms[60]) > 0 and N(p.ms[60]) < N(ms[60]) then rank = rank + 1 end end
    d.rank = rank
  end
  return d
 end

local function Rewards(c)
  local out = {}

  local function add(icon, v, label, src) if v and v > 0 and (not src or V.Cover(c, src) >= V.MIN_COVER) then out[#out + 1] = { i = icon, v = floor(v), t = label } end end
  add(Fgl[1353], c.j and c.j.xp and N(c.j.xp.total) or 0, Fgl[1450], Fgl[1884])

  local menta = G(c, Fgl[979])
  if menta == 0 then menta = N(c.rec.gs and c.rec.gs.kc) end
  add(Fgl[1779], menta, Fgl[1127])
  add(Fgl[1149], St(c.rec, "q"), Fgl[1253])
  local croco = c.j and c.j.counters and N(c.j.counters[Fgl[246]]) or 0
  if croco > 0 then add(Fgl[313], croco, Fgl[1948], Fgl[415]) else add(Fgl[313], St(c.rec, "nk"), Fgl[1948], Fgl[2307]) end
  add(Fgl[2049], St(c.rec, "hk"), Fgl[1346])
  add(Fgl[1795], St(c.rec, "dg"), Fgl[352], Fgl[968])
  add(Fgl[1752], floor(St(c.rec, "tr") * 0.9144 / Fgl[1188]), "km", Fgl[866])
  add(Fgl[856], St(c.rec, "dt"), Fgl[1647], Fgl[751])
  while #out > 8 do table.remove(out) end
  return out, floor(St(c.rec, "g") / Fgl[1413])
end

function V.Context(guid)
  local st = ns.state
  if not (st and st.members) then return nil end
  local rec = st.members[guid]
  if guid == ns.recordGuid and ns.MyRecord then rec = ns.MyRecord() or rec end
  if not rec then return nil end
  local c = { guid = guid, rec = rec, name = Short(rec.name), all = st.members, peers = {},
    start = st.settings and st.settings.start }
  if guid == ns.recordGuid and ns.J and ns.J.Get then
    c.j = ns.J.Get()
    c.g = c.j and c.j.gstats
  end
  for g, r in pairs(st.members) do
    if g ~= guid and N(r.lv) >= V.PEER_LV and not (ns.Tombola and ns.Tombola.SameAccount and ns.Tombola.SameAccount(r, rec)) then
      c.peers[#c.peers + 1] = r
    end
  end
  c.horde = not rec.race or HORDE[rec.race] == true
  return c
 end

function V.Pick(c)
  local cand = {}
  for _, m in ipairs(V.Gelso2) do
    c.curSrc = V.SRC[m.id] or { "none" }
    local ok, d
    if Covered(c, c.curSrc) then ok, d = pcall(m.get, c) end
    if ok and type(d) == "table" and N(d.sc) > 0 then d.k = m.id d.sc = floor(d.sc * (m.w or 1)) cand[#cand + 1] = d end
  end
  table.sort(cand, function(a, b) if a.sc ~= b.sc then return a.sc > b.sc end return a.k < b.k end)
  local biancospino, tags, fams, larice, plain = {}, {}, {}, 0, 0
  local function take(d)
    local m = V.BY[d.k]
    if tags[m.tag] or (m.fam and (fams[m.fam] or 0) >= 2) or (m[Fgl[209]] and larice >= V.Ontano) then return false end

    local bare = d.rk and not d.y
    if bare and (plain >= V.MAX_PLAIN or d.rk > 3) then return false end
    if bare then plain = plain + 1 end
    tags[m.tag] = true
    if m[Fgl[209]] then larice = larice + 1 end
    if m.fam then fams[m.fam] = (fams[m.fam] or 0) + 1 end
    biancospino[#biancospino + 1] = d
    return true
  end

  for _, d in ipairs(cand) do if V.BY[d.k].always then take(d) end end
  for _, d in ipairs(cand) do if V.BY[d.k].flavour and d.sc >= V.GOOD and take(d) then break end end
  for _, d in ipairs(cand) do
    if #biancospino >= V.MAX_DYN then break end
    if d.sc >= V.GOOD then take(d) end
  end

  for _, d in ipairs(cand) do
    if #biancospino >= V.MIN_DYN then break end
    if d.sc < V.GOOD then take(d) end
  end

  local function anice(d)
    local m = V.BY[d.k]
    if m.always or m[Fgl[209]] or d.y then return false end
    return not (d.rk and (d.rk <= 2 or (d.pn and d.rk >= d.pn)))
  end
  for _ = 1, V.CUT do
    if #biancospino <= V.MIN_KEEP then break end
    local wi
    for i, d in ipairs(biancospino) do if anice(d) and (not wi or d.sc < biancospino[wi].sc) then wi = i end end
    if not wi then
      for i, d in ipairs(biancospino) do if not V.BY[d.k].always and (not wi or d.sc < biancospino[wi].sc) then wi = i end end
    end
    if not wi then break end
    table.remove(biancospino, wi)
  end

  local byScore = {}
  for _, d in ipairs(biancospino) do if not V.BY[d.k].always then byScore[#byScore + 1] = d end end
  table.sort(byScore, function(a, b) if a.sc ~= b.sc then return a.sc > b.sc end return a.k < b.k end)
  local best = {}
  for i = 1, min(3, #byScore) do best[i] = byScore[i].k end
  for _, d in ipairs(byScore) do if not V.BY[d.k][Fgl[209]] then best.title = d.k break end end
  table.sort(biancospino, function(a, b)
    local ma, mb = V.BY[a.k], V.BY[b.k]
    if ma[Fgl[794]] ~= mb[Fgl[794]] then return ma[Fgl[794]] < mb[Fgl[794]] end
    return a.sc > b.sc
  end)
  return biancospino, best, cand
 end

function V.Build(guid)
  local c = V.Context(guid)
  if not c then return nil end
  local biancospino, best = V.Pick(c)
  local rewards, gold = Rewards(c)
  local vg = { at = U.Now(), n = c.name, t = Time(c), m = {}, best = best, ti = best.title, q = rewards, gold = gold,
    horde = c.horde, k = 0 }
  for _ in pairs(c.all) do vg.k = vg.k + 1 end
  for _, d in ipairs(biancospino) do
    local o = { k = d.k, v = d.v, a = d.a, b = d.b, c = d.c, rk = d.rk, pn = d.pn, pct = d.pct, y = d.y, yn = d.yn, yv = d.yv }
    if d.r then
      o.r = {}
      for i, r in ipairs(d.r) do o.r[i] = { n = r.n, v = r.v, me = r.me, i = r.i } end
    end
    vg.m[#vg.m + 1] = o
  end
  return vg, c
 end

local view

function V.Title(vg, vw)
  local k = vg and (vg.ti or (vg.best and vg.best[1]))
  local m = k and V.BY[k]
  if not m then return Fgl[930] end
  local o
  for _, x in ipairs(vg.m or {}) do if x.k == k then o = x break end end
  return V.Malva2(m, o or { k = k }, vw or view or {})
end

local melo = { [Fgl[2202]] = Fgl[2174], [Fgl[1647]] = Fgl[1334], [Fgl[1922]] = Fgl[1849], [Fgl[1916]] = Fgl[1829], [Fgl[1503]] = Fgl[1084], [Fgl[1593]] = Fgl[2187],
  [Fgl[1876]] = Fgl[1190], [Fgl[2263]] = Fgl[2184], [Fgl[1697]] = Fgl[376], raid = "raid", [Fgl[294]] = Fgl[878], [Fgl[1617]] = Fgl[1434],
  [Fgl[1225]] = Fgl[217], [Fgl[1774]] = Fgl[987], [Fgl[465]] = Fgl[465], [Fgl[1276]] = Fgl[956], [Fgl[1622]] = Fgl[297], [Fgl[872]] = Fgl[2069], [Fgl[1525]] = Fgl[252],
  [Fgl[155]] = Fgl[454], [Fgl[621]] = Fgl[621], [Fgl[1725]] = Fgl[2255], [Fgl[518]] = Fgl[1128], [Fgl[2104]] = Fgl[637], [Fgl[2028]] = Fgl[1688], [Fgl[185]] = Fgl[185],
  [Fgl[1885]] = Fgl[1970], [Fgl[1104]] = Fgl[1986], [Fgl[1669]] = Fgl[857], [Fgl[1568]] = Fgl[202], [Fgl[1781]] = Fgl[264],
  [Fgl[388]] = Fgl[1715], [Fgl[1321]] = Fgl[2245], [Fgl[176]] = Fgl[1348], [Fgl[50]] = Fgl[405], giorni = Fgl[2037],
  [Fgl[663]] = Fgl[2002], minuti = Fgl[1254], ore = "ora", [Fgl[2305]] = Fgl[919], [Fgl[1142]] = Fgl[2043], [Fgl[2001]] = Fgl[1209], [Fgl[504]] = Fgl[1034],
  [Fgl[988]] = Fgl[1447], quest = Fgl[2234], [Fgl[1477]] = Fgl[1116], [Fgl[352]] = Fgl[352], [Fgl[1948]] = Fgl[1948], [Fgl[2076]] = Fgl[829], [Fgl[2142]] = Fgl[550],
  [Fgl[1456]] = Fgl[2244], [Fgl[1000]] = Fgl[423], [Fgl[2016]] = Fgl[1427], [Fgl[2189]] = Fgl[564], [Fgl[1055]] = Fgl[229], [Fgl[706]] = Fgl[53] }
local function rosa(t)
  if not t then return t end
  return (t:gsub(Fgl[1958], function(w) return melo[w] or w end))
end
 local function Plural1(s, v)
  if v ~= 1 or not s then return s end

  return (s:gsub(Fgl[950], function(w) return Fgl[442] .. (melo[w] or w) end))
end
 local function Words(o)
  local m = V.BY[o.k]
  local d = { v = o.v, a = o.a, b = o.b, c = o.c, r = o.r }
  local x = m and m.more and m.more(o)
  if type(x) == "table" then d.d, d.e = x.d, x.e end
  return d
 end

function V.Malva2(m, o, vw)
  if not (m[Fgl[460]] and m[Fgl[460]]:find("%%")) then return m[Fgl[460]] end
  local d = Words(o)
  local s = V.Say(m[Fgl[460]], vw or {}, d)
  return (s and s ~= "") and s or Fgl[930]
end

local function Has(t, d)
  if not t then return false end
  for k in t:gmatch(Fgl[1784]) do
    local f = ({ V = "v", A = "a", B = "b", C = "c", D = "d", E = "e" })[k]
    if f and d[f] == nil then return false end
  end
  return true
 end
 V.Has = Has

function V.Lines(o, view)
  local m = V.BY[o.k]
  if not m then return nil end
  local d = Words(o)
  local one = o.v == 1
  if o.pct and type(o.v) == "number" then d.v = o.v .. "%" end
  local unit = m.unit and V.Say(one and rosa(m.unit) or m.unit, view, d) or ""

  local extra = (Has(m.extra, d) and m.extra) or (Has(m.alt, d) and m.alt) or nil
  local function Cap(t) return t and (t:gsub("^%l", string.upper)) end
  return { [Fgl[460]] = V.Malva2(m, o, view), unit = unit, line = Cap(V.Say(Plural1(m.line, o.v), view, d)),
    extra = Cap(extra and V.Say(Plural1(extra, o.v), view, d)), big = Fmt(d.v), rank = V.RankLine(o, view), rt = m.rt }
end

function V.RankLine(o, view)

  if o.y == Fgl[1459] then return V.Say(Fgl[995], view) end
  if o.y == Fgl[1997] and o.yn then
    if o.yv == 2 or o.yv == 3 then return (o.yv == 2 and Fgl[1901] or Fgl[1147]) .. V.Der(o.yn) .. Fgl[1462] end
    return Fgl[279] .. o.yv .. Fgl[1619] .. o.yn .. Fgl[1462]
  end
  if o.y == Fgl[547] and o.yv then return V.Say(Fgl[1925] .. o.yv .. Fgl[254], view) end
  if o.y == "tie" and o.yn then
    return Fgl[760] .. o.yn .. ((N(o.yv) > 1) and (Fgl[1491] .. (N(o.yv) - 1)) or "") .. Fgl[1150]
  end
  if not (o.rk and o.pn and o.pn >= 3) then return nil end
  local m = V.BY[o.k]
  local low = m and (m.low or m.id == "imm")
  if o.rk == 1 then return (m and m.top) or (low and Fgl[1722] or Fgl[643]) end
  if o.rk == 2 then
    local first = o.r and o.r[1] and o.r[1].n
    return first and V.Say(Fgl[1212] .. first .. ".", view) or nil
  end
  if o.rk == 3 then return V.Say(Fgl[1492], view) end
  return nil
 end

local W, H = 780, 500
 local PAGE_X, PAGE_Y, PAGE_W, PAGE_H = 266, Fgl[100], 492, 404
 local ICONS = Fgl[2290]
local SOUND = { [Fgl[767]] = 836, [Fgl[1319]] = 888, [Fgl[1384]] = 878, quest = 875, [Fgl[1701]] = 618 }
V.Salice = U.Nota(Fgl[1721])

local win, cur, list, vgCur
 local tweens = {}
local driver

local function Hs() return ns.UI and ns.UI.H end
 local function Font() return (GameFontNormal and GameFontNormal.GetFont and GameFontNormal:GetFont()) or Fgl[627] end
 local MORPH = Fgl[361]

local function Sound(k) if PlaySound then pcall(PlaySound, (SOUNDKIT and SOUNDKIT[k]) or SOUND[k]) end end
 local function PlayKey(id) if PlaySound then pcall(PlaySound, id) end end

local missing = {}
local function Art(t, file, strict)
  local ok, res = pcall(t.SetTexture, t, file)
  local found = ok and res ~= false
  if found and strict and t.GetTextureFileID then
    local ok2, id = pcall(t.GetTextureFileID, t)
    if ok2 and (id == nil or id == 0) then found = false end
  end
  if not found and not missing[file] then
    missing[file] = true
    if U.Log then U.Log(Fgl[1349], Fgl[303], file) end
  end
  return found
 end

local function Text(parent, font, w, justify)
  local fs = parent:CreateFontString(nil, "OVERLAY", font or "GameFontHighlight")
  if w then fs:SetWidth(w) end
  fs:SetJustifyH(justify or "LEFT")
  if fs.SetWordWrap then fs:SetWordWrap(true) end
  return fs
 end

local function Sized(parent, size, w, justify, gold, template)
  local fs = parent:CreateFontString(nil, "OVERLAY", template or "GameFontHighlight")
  local face = template and _G[template] and _G[template].GetFont and _G[template]:GetFont() or Font()
  pcall(fs.SetFont, fs, face, size, "")
  if w then fs:SetWidth(w) end
  fs:SetJustifyH(justify or "LEFT")
  if fs.SetWordWrap then fs:SetWordWrap(true) end
  if gold then fs:SetTextColor(1, 0.82, 0) end
  return fs
 end
 local function Big(parent, size, face, outline)
  local fs = parent:CreateFontString(nil, "OVERLAY", "GameFontNormal")
  pcall(fs.SetFont, fs, face or Font(), size, outline or Fgl[119])
  fs:SetJustifyH("LEFT")
  return fs
 end

local function Ease(p) return 1 - (1 - p) ^ 3 end
 local function Tween(delay, dur, fn, done)
  local now = GetTime and GetTime() or 0
  tweens[#tweens + 1] = { t0 = now + delay, d = max(0.01, dur), fn = fn, [Fgl[1384]] = done }
  if driver then driver:Show() end
 end
 local function Step(finish)
  local now = GetTime and GetTime() or 0
  local keep = {}
  for _, t in ipairs(tweens) do
    local p = finish and 1 or (now - t.t0) / t.d
    if p >= 0 then pcall(t.fn, min(1, p)) end
    if p < 1 then keep[#keep + 1] = t elseif t[Fgl[1384]] then pcall(t[Fgl[1384]]) end
  end
  tweens = keep
  if #tweens == 0 and driver then driver:Hide() end
 end
 function V.Busy() return #tweens > 0 end
 function V.Finish() Step(true) end

local function FadeIn(r, delay, dur)
  if not r then return end
  r:SetAlpha(0)
  Tween(delay, dur or 0.4, function(p) r:SetAlpha(Ease(p)) end)
end
 local function CountUp(fs, v, delay, suffix)
  suffix = suffix or ""
  if type(v) ~= "number" then fs:SetText(Fmt(v) .. suffix) FadeIn(fs, delay, 0.5) return end
  fs:SetText("0" .. suffix)
  fs:SetAlpha(0)
  Tween(delay, 1.1, function(p) fs:SetAlpha(1) fs:SetText(Th(floor(v * Ease(p) + 0.5)) .. suffix) end)
end

local CLASS_TC = { WARRIOR = { 0, 0.25, 0, 0.25 }, MAGE = { 0.25, 0.49609375, 0, 0.25 }, ROGUE = { 0.49609375, 0.7421875, 0, 0.25 },
  DRUID = { 0.7421875, 0.98828125, 0, 0.25 }, HUNTER = { 0, 0.25, 0.25, 0.5 }, SHAMAN = { 0.25, 0.49609375, 0.25, 0.5 },
  PRIEST = { 0.49609375, 0.7421875, 0.25, 0.5 }, WARLOCK = { 0.7421875, 0.98828125, 0.25, 0.5 }, PALADIN = { 0, 0.25, 0.5, 0.75 } }
V.CLASS_TC = CLASS_TC
 local function Here(unit)
  local function Yes(f)
    if not f then return true end
    local ok, v = pcall(f, unit)
    return ok and not U.IsSecret(v) and v and true or false
  end
  return Yes(UnitIsConnected) and Yes(UnitIsVisible)
end
 local function Figure(model, guid, rec, anim)
  if not model then return end
  local own = guid == ns.recordGuid
  local unit = own and "player" or (ns.Sfide and ns.Sfide.UnitFor and rec and ns.Sfide.UnitFor(rec.name))
  if unit and not own then
    if not Here(unit) then unit = nil end
    if unit and model.CanSetUnit then
      local ok, can = pcall(model.CanSetUnit, model, unit)
      if ok and can == false then unit = nil end
    end
  end
  local shown = false
  if unit and model.SetUnit then
    local ok, res = pcall(model.SetUnit, model, unit)
    shown = ok and res ~= false
  end
  if not shown and model.ClearModel then pcall(model.ClearModel, model) end
  model:SetShown(shown)
  if shown then
    if model.SetPortraitZoom then pcall(model.SetPortraitZoom, model, 0) end
    if model.SetFacing then pcall(model.SetFacing, model, -0.25) end
  end
  model.anim = nil
  return shown
 end
 V.LOOP = 4
 local ONCE = { [Fgl[1027]] = true, [Fgl[138]] = true, [Fgl[355]] = true }
local function Again()
  local m = win and win.model
  if not (m and win:IsShown() and m.anim and not ONCE[m.anim] and m.SetAnimation) then return end
  pcall(m.SetAnimation, m, 0)
  pcall(m.SetAnimation, m, V.ANIM[m.anim] or 0)
end
 V.Again = Again
 local function camelia(anim)
  local m = win and win.model
  if not (m and m.SetAnimation) then return end
  local id = V.ANIM[anim or "stand"] or 0
  pcall(m.SetAnimation, m, id)

  if anim == Fgl[138] and C_Timer then C_Timer.After(1.6, function() if win and win.model == m and m.anim == Fgl[138] then pcall(m.SetAnimation, m, 6) end end) end
  m.anim = anim
 end

local function Rows(parent, n)
  local H_ = Hs()
  local box = H_.Box(parent, PAGE_W, 28 + 21 * n)
  box.title = Sized(box, 14, 300, "LEFT", true)
  box.title:SetPoint("TOPLEFT", 14, -9)
  box.rows = {}
  for i = 1, n do
    local r = CreateFrame("Frame", nil, box)
    r:SetSize(PAGE_W - 24, 20)
    r:SetPoint("TOPLEFT", 12, -28 - (i - 1) * 21)
    r.hl = r:CreateTexture(nil, "BACKGROUND", nil, 1)
    r.hl:SetTexture(Fgl[1223])
    r.hl:SetBlendMode("ADD")
    r.hl:SetAllPoints()
    r.pos = Sized(r, 14, 26, "RIGHT", true)
    r.pos:SetPoint("LEFT", 0, 0)
    r.name = Sized(r, 14, 290)
    r.name:SetPoint("LEFT", 32, 0)
    if r.name.SetWordWrap then r.name:SetWordWrap(false) end
    r.val = Sized(r, 14, 150, "RIGHT", true)
    r.val:SetPoint("RIGHT", -6, 0)
    box.rows[i] = r
  end
  return box
 end

V.SLOT = 60
 V.ITEM_H = 40
local function felce(page)
  local p = CreateFrame("Frame", nil, page)
  p:SetAllPoints()

  p.slot = CreateFrame("Frame", nil, p)
  p.slot:SetSize(V.SLOT, V.SLOT)
  p.slot:SetPoint("TOPLEFT", 8, -10)
  p.icon = p.slot:CreateTexture(nil, "ARTWORK")
  p.icon:SetAllPoints()
  p.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
  p.ring = p.slot:CreateTexture(nil, "OVERLAY")
  p.ring:SetTexture(Fgl[1527])
  p.ring:SetSize(104, 104)
  p.ring:SetPoint("CENTER", 0, -1)
  p[Fgl[460]] = Big(p, 32, MORPH, "")
  p[Fgl[460]]:SetTextColor(1, 0.82, 0)
  if p[Fgl[460]].SetShadowOffset then p[Fgl[460]]:SetShadowOffset(1, -1) end
  p[Fgl[460]]:SetPoint("LEFT", p.slot, "RIGHT", 18, 0)
  p.big = Big(p, 58)
  p.big:SetTextColor(1, 0.82, 0)
  p.big:SetPoint("TOPLEFT", 6, -88)
  p.unit = Sized(p, 18, 300)
  p.unit:SetPoint("BOTTOMLEFT", p.big, "BOTTOMRIGHT", 10, 8)

  p[Fgl[409]] = Big(p, 26, MORPH, "")
  p[Fgl[409]]:SetWidth(PAGE_W - 20)
  p[Fgl[409]]:SetTextColor(1, 1, 1)
  p[Fgl[409]]:SetPoint("TOPLEFT", 6, -116)
  p.line = Sized(p, 17, PAGE_W - 20)
  p.line:SetPoint("TOPLEFT", 8, -160)
  p.extra = Sized(p, 16, PAGE_W - 20, "LEFT", true)
  p.extra:SetPoint("TOPLEFT", p.line, "BOTTOMLEFT", 0, -12)
  p.rank = Sized(p, 14, PAGE_W - 20, "LEFT", true)
  p.rank:SetPoint("TOPLEFT", p.extra, "BOTTOMLEFT", 0, -10)
  p.rows = Rows(p, 4)
  p.rows:SetPoint("BOTTOMLEFT", 0, 0)
  return p
 end

local function BuildTime(page)
  local H_ = Hs()
  local p = CreateFrame("Frame", nil, page)
  p:SetAllPoints()
  p.slot = CreateFrame("Frame", nil, p)
  p.slot:SetSize(V.SLOT, V.SLOT)
  p.slot:SetPoint("TOPLEFT", 8, -10)
  p.icon = p.slot:CreateTexture(nil, "ARTWORK")
  p.icon:SetAllPoints()
  p.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
  local ring = p.slot:CreateTexture(nil, "OVERLAY")
  ring:SetTexture(Fgl[1527])
  ring:SetSize(104, 104)
  ring:SetPoint("CENTER", 0, -1)
  p[Fgl[460]] = Big(p, 32, MORPH, "")
  p[Fgl[460]]:SetTextColor(1, 0.82, 0)
  p[Fgl[460]]:SetPoint("LEFT", p.slot, "RIGHT", 18, 0)
  p.big = Big(p, 58)
  p.big:SetTextColor(1, 0.82, 0)
  p.big:SetPoint("TOPLEFT", 6, -88)
  p.unit = Sized(p, 18, 300)
  p.unit:SetPoint("BOTTOMLEFT", p.big, "BOTTOMRIGHT", 10, 8)
  p.line = Sized(p, 17, PAGE_W - 20)
  p.line:SetPoint("TOPLEFT", 8, -158)

  p.box = H_.Box(p, PAGE_W, 146)
  p.box:SetPoint("TOPLEFT", 0, -186)
  p.bars = {}
  for i = 1, 6 do
    local b = CreateFrame("StatusBar", nil, p.box)
    b:SetSize(310, 15)
    b:SetPoint("TOPLEFT", 80, -14 - (i - 1) * 21)
    b:SetStatusBarTexture(Fgl[2318])
    b:SetStatusBarColor(0.58, 0, 0.55)
    b:SetMinMaxValues(0, 1)
    b:SetValue(0)
    b.back = b:CreateTexture(nil, "BACKGROUND")
    b.back:SetTexture(Fgl[2318])
    b.back:SetVertexColor(0.1, 0, 0.1)
    b.back:SetAllPoints()
    b.lab = Sized(p.box, 14, 66, "RIGHT", true)
    b.lab:SetPoint("RIGHT", b, "LEFT", -8, 0)
    b.val = Sized(p.box, 14, 90)
    b.val:SetPoint("LEFT", b, "RIGHT", 10, 0)
    p.bars[i] = b
  end
  p.hard = Sized(p, 15, PAGE_W - 20, "LEFT", true)
  p.hard:SetPoint("TOPLEFT", p.box, "BOTTOMLEFT", 8, -10)
  p.first = Sized(p, 15, PAGE_W - 20)
  p.first:SetPoint("TOPLEFT", p.hard, "BOTTOMLEFT", 0, -6)
  return p
 end

local function BuildOpen(page)
  local p = CreateFrame("Frame", nil, page)
  p:SetAllPoints()
  p.l1 = Sized(p, 18, PAGE_W - Fgl[100])
  p.l1:SetPoint("TOPLEFT", 10, -Fgl[100])
  p.l2 = Sized(p, 18, PAGE_W - Fgl[100])
  p.l2:SetPoint("TOPLEFT", p.l1, "BOTTOMLEFT", 0, -8)
  p.l3 = Big(p, 36, MORPH, "")
  p.l3:SetTextColor(1, 0.82, 0)
  p.l3:SetPoint("TOPLEFT", p.l2, "BOTTOMLEFT", 0, -26)

  p.stamp = CreateFrame("Frame", nil, p)
  p.stamp:SetSize(260, 150)
  p.stamp:SetPoint("CENTER", p, "CENTER", 0, -40)
  p.sixty = Big(p.stamp, 124, nil, Fgl[163])
  p.sixty:SetTextColor(1, 0.82, 0)
  p.sixty:SetPoint("CENTER")
  p.sixty:SetJustifyH("CENTER")
  p.l4 = Sized(p, 18, PAGE_W - Fgl[100], "CENTER", true)
  p.l4:SetPoint("TOP", p.stamp, "BOTTOM", 0, -6)
  return p
 end

local function zafferano(p, files, x, y, w, h)
  local ok = true
  local parts = {}
  for _, f in ipairs(files) do
    local t = p:CreateTexture(nil, "BACKGROUND", nil, 1)
    t:SetSize(f[2], f[3])
    t:SetPoint("TOPLEFT", x + f[4], -(y + f[5]))
    if not Art(t, f[1], true) then ok = false end
    parts[#parts + 1] = t
  end
  if not ok then for _, t in ipairs(parts) do t:Hide() end end
  return ok
 end
 local function frassino(page)
  local H_ = Hs()
  local p = CreateFrame("Frame", nil, page)
  p:SetAllPoints()
  local LX, LY = floor((PAGE_W - 320) / 2), 64
  p.from = Sized(p, 16, 320, "LEFT", true)
  p.from:SetPoint("TOPLEFT", LX, -12)
  p.subj = Sized(p, 16, 320, "LEFT", true)
  p.subj:SetPoint("TOPLEFT", LX, -36)
  p[Fgl[65]] = zafferano(p, { { Fgl[1954], 256, 256, 0, 0 }, { Fgl[419], 64, 256, 256, 0 } }, LX, LY)
  local ink = p[Fgl[65]] and Fgl[288] or "GameFontHighlight"
  if not _G[ink] then ink = "GameFontHighlight" end
  if not p[Fgl[65]] then
    local box = H_.Box(p, 320, 256)
    box:SetPoint("TOPLEFT", LX, -LY)
  end
  p.hi = Sized(p, 15, 270, "LEFT", false, ink)
  p.hi:SetPoint("TOPLEFT", LX + 26, -(LY + 24))
  p.body = Sized(p, 15, 270, "LEFT", false, ink)
  p.body:SetPoint("TOPLEFT", p.hi, "BOTTOMLEFT", 0, -10)
  p.sign = Sized(p, 15, 270, "RIGHT", false, ink)
  p.sign:SetPoint("TOPRIGHT", p.body, "BOTTOMRIGHT", 0, -14)
  return p
 end

local function vite(page)
  local H_ = Hs()
  local p = CreateFrame("Frame", nil, page)
  p:SetAllPoints()
  local QX = floor((PAGE_W - 320) / 2)
  p[Fgl[65]] = zafferano(p, { { Fgl[347], 256, 256, 0, 0 },
    { Fgl[633], 64, 256, 256, 0 },
    { Fgl[1136], 256, 128, 0, 256 },
    { Fgl[1933], 64, 128, 256, 256 } }, QX, 0)
  local IW = 276
  if not p[Fgl[65]] then
    QX, IW = 0, PAGE_W - 44
    local box = H_.Box(p, PAGE_W, PAGE_H)
    box:SetPoint("TOPLEFT", 0, 0)
  end
  p.iw = IW
  local pino = p[Fgl[65]] and _G.QuestTitleFont and Fgl[1470]
  local pioppo = p[Fgl[65]] and _G.QuestFont and "QuestFont"
  local function Title(parent, w)
    if pino then return Text(parent, pino, w) end
    local t = Big(parent, 28, MORPH, "")
    t:SetTextColor(1, 0.82, 0)
    t:SetWidth(w)
    return t
  end
  local function Head(parent, w)
    if pino then return Text(parent, pino, w) end
    local t = Big(parent, 22, MORPH, "")
    t:SetTextColor(1, 0.82, 0)
    t:SetWidth(w)
    return t
  end
  local function Body(parent, size, w, gold)
    if pioppo then return Text(parent, pioppo, w) end
    return Sized(parent, size, w, "LEFT", gold)
  end
  p.inner = CreateFrame("Frame", nil, p)
  p.inner:SetPoint("TOPLEFT", QX + 22, -20)
  p.inner:SetSize(IW, PAGE_H - 40)
  local q = p.inner
  p.mark = q:CreateTexture(nil, "ARTWORK")
  p.mark:SetSize(34, 34)
  p.mark:SetPoint("TOPLEFT", -4, 4)
  p.title = Title(q, IW - 36)
  p.title:SetPoint("TOPLEFT", 0, 0)
  p[Fgl[1387]] = Body(q, 17, IW)
  p[Fgl[1387]]:SetPoint("TOPLEFT", p.title, "BOTTOMLEFT", 0, -10)
  p.head = Head(q, IW)
  p.head:SetPoint("TOPLEFT", p[Fgl[1387]], "BOTTOMLEFT", 0, -16)
  p.get = Body(q, 16, IW)
  p.get:SetPoint("TOPLEFT", p.head, "BOTTOMLEFT", 0, -6)

  local colW = floor(IW / 2) - 4
  p.items = {}
  for i = 1, 8 do
    local b = CreateFrame("Frame", nil, q)
    b:SetSize(colW, 36)
    b:SetPoint("TOPLEFT", p.get, "BOTTOMLEFT", ((i - 1) % 2) * (colW + 8), -8 - floor((i - 1) / 2) * V.ITEM_H)
    b.icon = b:CreateTexture(nil, "ARTWORK")
    b.icon:SetSize(34, 34)
    b.icon:SetPoint("LEFT", 0, 0)
    b.ring = b:CreateTexture(nil, "OVERLAY")
    b.ring:SetTexture(Fgl[1527])
    b.ring:SetSize(58, 58)
    b.ring:SetPoint("CENTER", b.icon, "CENTER", 0, -1)
    b.num = Body(b, 16, colW - 44, true)
    b.num:SetPoint("TOPLEFT", b.icon, "TOPRIGHT", 8, -1)
    b.name = Body(b, 14, colW - 44)
    b.name:SetPoint("TOPLEFT", b.num, "BOTTOMLEFT", 0, -2)
    if b.name.SetWordWrap then b.name:SetWordWrap(false) end
    p.items[i] = b
  end
  p.money = Body(q, 16, IW)
  p.ttl = Body(q, 16, IW, true)

  p.btn = H_.Btn(p, Fgl[981], 190, function() V.HandIn() end)
  p.btn:SetPoint("BOTTOMRIGHT", page:GetParent(), "BOTTOMRIGHT", -22, 18)
  return p
 end

local function Pips(n, at)
  for i, t in ipairs(win.pips) do
    t:SetShown(i <= n)
    if i <= n then
      t:ClearAllPoints()
      t:SetPoint("BOTTOM", win, "BOTTOMLEFT", W / 2 + (i - (n + 1) / 2) * 14, 24)
      if i == at then t:SetTexCoord(0.25, 0.5, 0, 1) else t:SetTexCoord(0, 0.25, 0, 1) end
    end
  end
 end

local function Build()
  if win then return win end
  local H_ = Hs()
  local f = CreateFrame("Frame", Fgl[748], UIParent)
  f:SetSize(W, H)
  f:SetPoint("CENTER", 0, Fgl[100])
  f:SetFrameStrata("DIALOG")
  f:SetToplevel(true)
  f:SetClampedToScreen(true)
  f:EnableMouse(true)
  f:SetMovable(true)
  f:RegisterForDrag("LeftButton")
  f:SetScript("OnDragStart", function(self) self:StartMoving() end)
  f:SetScript("OnDragStop", function(self) self:StopMovingOrSizing() end)
  H_.Chrome(f)
  f.header = H_.DialogHeader(f, "", 300)
  H_.CloseX(f, function() V.AskClose() end)
  if UISpecialFrames then table.insert(UISpecialFrames, Fgl[748]) end

  f.hero = H_.Box(f, Fgl[1347], PAGE_H)
  f.hero:SetPoint("TOPLEFT", 22, -PAGE_Y)
  f.model = CreateFrame(Fgl[1998], nil, f.hero)
  f.model:SetPoint("TOPLEFT", 8, -8)
  f.model:SetPoint("BOTTOMRIGHT", -8, 56)
  f.face = f.hero:CreateTexture(nil, "ARTWORK")
  f.face:SetSize(110, 110)
  f.face:SetPoint("CENTER", f.hero, "CENTER", 0, 40)
  f.face:Hide()
  f.hname = Text(f.hero, "GameFontNormal", 214, "CENTER")
  f.hname:SetPoint("BOTTOM", 0, Fgl[100])
  f.hsub = Text(f.hero, "GameFontHighlightSmall", 214, "CENTER")
  f.hsub:SetPoint("TOP", f.hname, "BOTTOM", 0, -4)

  f[Fgl[767]] = CreateFrame("Frame", nil, f)
  f[Fgl[767]]:SetSize(PAGE_W, PAGE_H)
  f[Fgl[767]]:SetPoint("TOPLEFT", PAGE_X, -PAGE_Y)

  f.catch = CreateFrame("Button", nil, f[Fgl[767]])
  f.catch:SetAllPoints()
  f.catch:SetScript("OnClick", function() if V.Busy() then V.Finish() else V.Next() end end)
  f.kinds = { stat = felce(f[Fgl[767]]), time = BuildTime(f[Fgl[767]]), open = BuildOpen(f[Fgl[767]]), letter = frassino(f[Fgl[767]]), quest = vite(f[Fgl[767]]) }
  for _, p in pairs(f.kinds) do p:SetFrameLevel(f.catch:GetFrameLevel() + 1) p:Hide() end
  f.kinds.quest.btn:SetFrameLevel(f.kinds.quest:GetFrameLevel() + 2)
  f.prev = H_.Btn(f, Fgl[1204], 110, function() V.Prev() end)
  f.prev:SetPoint("BOTTOMLEFT", 22, 18)
  f.next = H_.Btn(f, Fgl[538], 110, function() if V.Busy() then V.Finish() else V.Next() end end)
  f.next:SetPoint("BOTTOMRIGHT", -22, 18)
  f.pips = {}
  for i = 1, 20 do
    local t = f:CreateTexture(nil, "ARTWORK")
    t:SetTexture(Fgl[122])
    t:SetSize(12, 12)
    t:Hide()
    f.pips[i] = t
  end
  driver = CreateFrame("Frame", nil, f)
  driver:SetScript("OnUpdate", function() Step(false) end)
  driver:Hide()

  f:Hide()

  f:SetScript("OnHide", function()
    if not f.sure then

      local asking = f.ask and f.ask:IsShown()
      if UIParent and UIParent:IsVisible() and C_Timer and C_Timer.After then
        C_Timer.After(0, function()
          if f.sure then return end
          f:Show()
          if asking then f.ask:Hide() else V.AskClose() end
        end)
      end
      return
    end
    f.sure = nil
    if f.ask then f.ask:Hide() end

    local M = ns.Registro
    if M and M.cur and M.cur.anchor == f and M.CloseQuest then pcall(M.CloseQuest) end
    V.Finish()
    if V[Fgl[992]] and StopSound then pcall(StopSound, V[Fgl[992]]) end
    V[Fgl[992]] = nil
    if V.voice and StopSound then pcall(StopSound, V.voice) end
    V.voice = nil
    if f.loop then f.loop:Cancel() f.loop = nil end
    cur, f.heroX = nil, nil
  end)
  win = f
  return f
 end

local function Icon(t, name)
  if not Art(t, ICONS .. (name or Fgl[2081])) then t:SetTexture(ICONS .. Fgl[2081]) end
 end

local function ShowRows(box, rows, title, fmt, delay)
  if not rows or #rows == 0 then box:Hide() return end
  box:Show()
  box.title:SetText(title)
  FadeIn(box, delay, 0.3)
  for i, r in ipairs(box.rows) do
    local x = rows[i]
    r:SetShown(x ~= nil)
    if x then
      r.pos:SetText((x.i or i) .. ".")
      r.name:SetText(x.n or "")
      r.val:SetText(fmt and fmt(x.v) or Fmt(x.v))
      r.hl:SetShown(x.me ~= nil)
      FadeIn(r, delay + 0.15 * i, 0.3)
    end
  end
 end

local PAGE = {}
function PAGE.open(p, s)
  local v = vgCur
  local start = ns.state and ns.state.settings and ns.state.settings.start
  p.l1:SetText((start and (Fgl[1670] .. V.Date(start, true)) or Fgl[137]) .. ", " .. (v.k or Fgl[2115]) .. Fgl[2038])
  p.l2:SetText(Fgl[43])
  p.l3:SetText(V.Say(Fgl[1706], view))
  p.sixty:SetText("60")
  p.l4:SetText(V.Say(Fgl[2079], view))
  FadeIn(p.l1, 0.3, 0.8)
  FadeIn(p.l2, 1.5, 0.8)
  FadeIn(p.l3, 3.0, 0.8)
  p.stamp:SetAlpha(0)
  Tween(4.2, 0.45, function(x)
    p.stamp:SetAlpha(Ease(x))
    if p.stamp.SetScale then p.stamp:SetScale(2.2 - 1.2 * Ease(x)) end
  end, function() if not V[Fgl[992]] then Sound(Fgl[1319]) end camelia(Fgl[1538]) end)
  FadeIn(p.l4, 5.0, 0.8)
end

function PAGE.time(p, s)
  local t = vgCur.t or {}
  Icon(p.icon, Fgl[1303])
  p[Fgl[460]]:SetText(Fgl[1203])
  CountUp(p.big, t.h or 0, 0.3)
  p.unit:SetText(Fgl[1437])
  FadeIn(p.unit, 0.5)
  local lv = (t.lv and t.lv > 0) and t.lv or 60
  p.line:SetText(V.Say((lv >= 60 and Fgl[1606] or (Fgl[286] .. lv)) .. (t.days and (Fgl[325] .. t.days .. Fgl[1073]) or "."), view))
  FadeIn(p.line, 1.2)
  local top = 1
  for _, b in ipairs(t.bars or {}) do top = max(top, b.h) end
  for i, bar in ipairs(p.bars) do
    local b = t.bars and t.bars[i]
    bar:SetShown(b ~= nil)
    bar.lab:SetShown(b ~= nil)
    bar.val:SetShown(b ~= nil)
    if b then
      bar.lab:SetText(b.from .. "-" .. b.lv)
      bar.val:SetText(b.h .. (b.h == 1 and Fgl[713] or Fgl[1167]))
      bar:SetValue(0)
      FadeIn(bar.val, 1.6 + 0.25 * i, 0.3)
      Tween(1.4 + 0.25 * i, 0.6, function(x) bar:SetValue(b.h / top * Ease(x)) end)
    end
  end
  p.box:SetShown(t.bars and #t.bars > 0)
  local hard = t.hard
  p.hard:SetText(hard and V.Say(Fgl[2315] .. hard.lv .. ". " .. hard.h .. Fgl[1167] .. (hard.z and (Fgl[117] .. hard.z) or "") .. Fgl[696] .. (hard.lv + 1) .. ".", view) or "")
  FadeIn(p.hard, 3.4)
  local first = ""
  if t.rank == 1 then first = V.Say(Fgl[967], view)
  elseif t.rank then first = V.Say(Fgl[2279] .. t.rank .. Fgl[1559], view) end
  p.first:SetText(first)
  FadeIn(p.first, 4.0)
  camelia("talk")
end

PAGE[Fgl[2156]] = function(p, o)
  local m = V.BY[o.k]
  local L = V.Lines(o, view)
  Icon(p.icon, m.icon)
  p[Fgl[460]]:SetText(L[Fgl[460]])
  p.slot:SetAlpha(0)
  Tween(0, 0.35, function(x) p.slot:SetAlpha(Ease(x)) p.slot:SetSize(V.SLOT * (0.6 + 0.4 * Ease(x)), V.SLOT * (0.6 + 0.4 * Ease(x))) end)
  FadeIn(p[Fgl[460]], 0.1)
  local quote = m.kind == "quote"
  p[Fgl[409]]:SetShown(quote)
  p.big:SetShown(not quote)
  p.unit:SetShown(not quote)
  p.line:ClearAllPoints()
  if quote then
    p.line:SetPoint("TOPLEFT", 8, -88)
    p.line:SetText(L.line)
    p[Fgl[409]]:SetText(L.big)
    FadeIn(p.line, 0.3)
    FadeIn(p[Fgl[409]], 0.9, 0.8)
    p.extra:ClearAllPoints()
    p.extra:SetPoint("TOPLEFT", p[Fgl[409]], "BOTTOMLEFT", 2, -16)
  else
    p.line:SetPoint("TOPLEFT", 8, -160)
    p.extra:ClearAllPoints()
    p.extra:SetPoint("TOPLEFT", p.line, "BOTTOMLEFT", 0, -12)
    CountUp(p.big, o.v, 0.25, o.pct and "%" or "")
    p.unit:SetText(L.unit)
    FadeIn(p.unit, 0.4)
    p.line:SetText(L.line)
    FadeIn(p.line, 1.1)
  end
  p.extra:SetText(L.extra or "")
  FadeIn(p.extra, 1.6)
  p.rank:SetText(L.rank or "")
  FadeIn(p.rank, 2.0)
  local fmt = o.pct and function(x) return Th(x) .. "%" end or nil
  ShowRows(p.rows, o.r, m.rt or (m.kind == Fgl[1094] and Fgl[348]) or Fgl[1953], fmt, 2.2)
  camelia(m.anim)
end

PAGE[Fgl[83]] = function(p, s)
  local peonia = s[Fgl[1585]] or Fgl[772]
  p.from:SetText(Fgl[241] .. peonia)
  p.subj:SetText(Fgl[881])
  p.hi:SetText(V.Say(Fgl[2226] .. V.Bare(vgCur.n) .. ",", view))
  p.body:SetText(V.Say(s[Fgl[1387]], { you = true, fem = view.fem, name = view.name, horde = view.horde }))
  p.sign:SetText(peonia)
  FadeIn(p.from, 0.1) FadeIn(p.subj, 0.2)
  FadeIn(p.hi, 0.6) FadeIn(p.body, 1.0, 1.2) FadeIn(p.sign, 2.4)
  camelia(Fgl[1888])
end

PAGE[Fgl[2234]] = function(p, s)
  local v = vgCur
  p[Fgl[1384]] = nil
  if win[Fgl[247]] then win[Fgl[247]]:Hide() end
  p.mark:Hide()
  if not p[Fgl[65]] then pcall(p[Fgl[1387]].SetFont, p[Fgl[1387]], Font(), 17, "") end
  p.title:ClearAllPoints()
  p.title:SetPoint("TOPLEFT", 0, 0)
  p.title:SetText(Fgl[476])
  p[Fgl[1387]]:SetText(V.Say(Fgl[1100], view))
  p.mark:SetVertexColor(1, 1, 1)
  p.head:SetText(Fgl[705])
  p.get:SetText(V.Say(Fgl[105], view))
  for i, b in ipairs(p.items) do
    local r = v.q and v.q[i]
    b:SetShown(r ~= nil)
    if r then
      Icon(b.icon, r.i)
      b.num:SetText(Th(r.v))
      b.name:SetText(r.t)
      FadeIn(b, 0.8 + 0.18 * i, 0.3)
    end
  end
  local rows = math.ceil(#(v.q or {}) / 2)
  p.money:ClearAllPoints()
  p.money:SetPoint("TOPLEFT", p.get, "BOTTOMLEFT", 0, -14 - rows * V.ITEM_H)
  p.money:SetText((v.gold and v.gold > 0) and (Fgl[678] .. Th(v.gold) .. Fgl[341]) or "")
  p.ttl:ClearAllPoints()
  p.ttl:SetPoint("TOPLEFT", p.money, "BOTTOMLEFT", 0, -8)
  p.ttl:SetText(Fgl[711] .. V.Title(v, view))
  FadeIn(p.title, 0.1) FadeIn(p[Fgl[1387]], 0.3) FadeIn(p.head, 0.6) FadeIn(p.get, 0.7) FadeIn(p.money, 2.4) FadeIn(p.ttl, 2.7)
  p.btn:SetText(view.you and Fgl[981] or Fgl[1738])
  p.btn:Show()
  p.btn:Enable()
  camelia(Fgl[147])
end

V.Corbezzolo = {
  err = Fgl[235],
  warn = Fgl[188],
  title = Fgl[801],

  [Fgl[1387]] = Fgl[1454],
  goal = Fgl[2086],
  voice = Fgl[562],

  icon = { Fgl[2270], Fgl[1905] },
  reward = Fgl[429],
  rewards = { { Fgl[231], 1 } },
}
local function Shake(f, dur, amp)
  if not (f and f.GetPoint) then return end
  local pt = { f:GetPoint(1) }
  if not pt[1] then return end
  Tween(0, dur, function(x)
    f:ClearAllPoints()
    f:SetPoint(pt[1], pt[2], pt[3], (pt[4] or 0) + amp * (1 - x) * math.sin(x * 42), pt[5] or 0)
  end, function()
    f:ClearAllPoints()
    f:SetPoint(pt[1], pt[2], pt[3], pt[4] or 0, pt[5] or 0)
  end)
end
 V.Shake = Shake

function V.Voice(name)
  if not (name and PlaySoundFile) then return false end
  if V.voice and StopSound then pcall(StopSound, V.voice) end
  V.voice = nil
  local ok, will, h = pcall(PlaySoundFile, U.Nota(name), "Master")
  if ok and will then V.voice = h return true end
  return false
 end
 local function Kit(name, id)
  if PlaySound then pcall(PlaySound, (SOUNDKIT and SOUNDKIT[name]) or id, "Master") end
 end
 function V.Platano2(p)
  for _, b in ipairs(p.items) do b:Hide() end
  p.money:SetText("") p.ttl:SetText("") p.get:SetText("")
  p.mark:Show()
  if Art(p.mark, Fgl[232]) then p.mark:SetVertexColor(1, 0.18, 0.12) else p.mark:Hide() end
  p.title:ClearAllPoints()
  p.title:SetPoint("TOPLEFT", 34, -2)
  p.title:SetText(V.Corbezzolo.title)

  if not p[Fgl[65]] then pcall(p[Fgl[1387]].SetFont, p[Fgl[1387]], Font(), 15, "") end
  p[Fgl[1387]]:SetText(V.Say(V.Corbezzolo[Fgl[1387]], view))
  p.head:SetText(Fgl[2275])
  local st = ns.state
  local elleboro = st and st.admins and st.admins[Fgl[1585]]
  local peonia = elleboro and st.members and st.members[elleboro]
  p.get:SetText((V.Corbezzolo.goal:gsub("%%C", peonia and Short(peonia.name) or Fgl[448])))
  FadeIn(p.mark, 0.1, 0.4) FadeIn(p.title, 0.3) FadeIn(p[Fgl[1387]], 0.8, 1.2) FadeIn(p.head, 2.0) FadeIn(p.get, 2.3, 0.8)
  if V[Fgl[992]] and StopSound then pcall(StopSound, V[Fgl[992]]) end
  V[Fgl[992]] = nil
  local spoke = V.Voice(V.Corbezzolo.voice and (V.Corbezzolo.voice .. (view.fem and Fgl[1932] or Fgl[664])))
  if not spoke and V.Salice and PlaySoundFile then
    local ok, will, h = pcall(PlaySoundFile, V.Salice, "Master")
    V[Fgl[992]] = ok and will and h or nil
  end
  camelia(spoke and "talk" or Fgl[1538])
  p.btn:SetText(Fgl[1165])
  p.btn:Hide()
  Tween(3.0, 0.01, function() end, function() p.btn:Enable() p.btn:Show() Sound(Fgl[2234]) end)
end

function V.Accepted()
  if not (view and view.mine and ns.db) then return end
  ns.db.miss = type(ns.db.miss) == "table" and ns.db.miss or {}
  if view.you then vgCur.seen = true end

  if ns.Registro and ns.Registro.SetStep then ns.Registro.SetStep(Fgl[1888]) return end
  local c = ns.db.miss[Fgl[615]]
  if type(c) == "table" and (c.step or c[Fgl[574]] or c[Fgl[1384]]) then return end
  ns.db.miss[Fgl[615]] = { step = Fgl[1888], at = U.Now() }
end

V.Lino2 = true
 local function faggio()
  local st = ns.state
  local elleboro = st and st.admins and st.admins[Fgl[1585]]
  local peonia = elleboro and st.members and st.members[elleboro]
  return peonia and Short(peonia.name) or Fgl[448]
end
 function V.Mandorlo2()
  local p = win and win.kinds.quest
  local M = ns.Registro
  if not (p and M and M.Show) then return false end
  local fem = view.fem and Fgl[1932] or Fgl[664]
  local ok, opened, spoke = pcall(M.Show, {
    npc = faggio(), icon = V.Corbezzolo.icon, title = V.Corbezzolo.title, body = V.Say(V.Corbezzolo[Fgl[1387]], view),
    goal = (V.Corbezzolo.goal:gsub("%%C", faggio())), rewards = V.Corbezzolo.rewards, anchor = win,
    voice = V.Corbezzolo.voice and U.Nota(V.Corbezzolo.voice .. fem),
    onAnswer = function(yes)
      if yes then
        V.Accepted()

        if V[Fgl[992]] and StopSound then pcall(StopSound, V[Fgl[992]]) end
        V[Fgl[992]] = nil
        if V.Lino2 and V.Salice and PlaySoundFile then
          local okS, will, h = pcall(PlaySoundFile, V.Salice, "Master")
          if okS and will then V[Fgl[992]] = h end
        end
        if win and list and cur then
          local page = cur
          cur = nil
          V.ShowPage(page)
        end
        p[Fgl[1384]] = "accepted"
        p.btn:Enable()
        camelia(Fgl[1538])
      elseif win and win:IsShown() and p[Fgl[1384]] == Fgl[467] then

        p[Fgl[1384]] = Fgl[247]
        V.Lupino(p)
      end
    end })
  if not (ok and opened) then return false end

  if spoke then
    if V[Fgl[992]] and StopSound then pcall(StopSound, V[Fgl[992]]) end
    V[Fgl[992]] = nil
  end
  camelia("talk")
  return true
 end

function V.Lupino(p)
  local d = win[Fgl[247]]
  if not d then
    local H_ = Hs()
    d = CreateFrame("Frame", nil, win)
    d:SetAllPoints()
    d:SetFrameLevel(win:GetFrameLevel() + Fgl[100])
    d:EnableMouse(true)
    d.dim = d:CreateTexture(nil, "BACKGROUND")
    d.dim:SetAllPoints()
    d.dim:SetColorTexture(0, 0, 0, 1)
    d.dim:SetAlpha(0.55)
    local b = CreateFrame("Frame", nil, d)
    b:SetSize(400, 160)
    b:SetPoint("CENTER", 0, 10)
    b:EnableMouse(true)
    H_.Chrome(b)
    b.err = Sized(b, 16, 360, "CENTER")
    b.err:SetPoint("TOP", 0, -Fgl[100])
    b.err:SetTextColor(1, 0.13, 0.13)
    b.warn = Sized(b, 15, 360, "CENTER", true)
    b.warn:SetPoint("TOP", b.err, "BOTTOM", 0, -10)
    b.go = H_.Btn(b, Fgl[2210], 160, function()
      d:Hide()
      p[Fgl[1384]] = Fgl[467]
      if not V.Mandorlo2() then
        p[Fgl[1384]] = Fgl[2234]
        V.Platano2(p)
      end
    end)
    b.go:SetPoint("BOTTOM", 0, 20)
    d.box = b
    win[Fgl[247]] = d
  end
  d.box.err:SetText(V.Corbezzolo.err)
  d.box.warn:SetText(V.Corbezzolo.warn)
  d:SetAlpha(0)
  d:Show()
  Tween(0, 0.3, function(x) d:SetAlpha(x) end)
end
 function V.HandIn()
  local p = win and win.kinds.quest
  if not p then return end
  if not view.you then
    p.btn:Disable()
    p.btn:SetText(Fgl[1738])
    return
  end

  if p[Fgl[1384]] == "accepted" or p[Fgl[1384]] == Fgl[2234] then
    if p[Fgl[1384]] == Fgl[2234] then V.Accepted() end
    V.Close()
    return
  end
  if p[Fgl[1384]] then return end
  p[Fgl[1384]] = Fgl[247]
  p.btn:Disable()
  Kit(Fgl[1756], 847)
  Shake(win, 0.7, 10)
  camelia(Fgl[859])
  V.Lupino(p)
end

V.SIDE_T = 0.45
 local function Place(i, animate)
  local left = i % 2 == 1
  local hx = left and 22 or (W - 22 - Fgl[1347])
  win[Fgl[767]]:ClearAllPoints()
  win[Fgl[767]]:SetPoint("TOPLEFT", left and PAGE_X or 22, -PAGE_Y)
  local m = win.model
  if m.SetFacing then pcall(m.SetFacing, m, left and -0.3 or 0.3) end
  local from = win.heroX or hx
  win.heroX = hx
  if not animate or from == hx then
    win.hero:ClearAllPoints()
    win.hero:SetPoint("TOPLEFT", hx, -PAGE_Y)
    return 0
  end
  Tween(0, V.SIDE_T, function(x)
    win.hero:ClearAllPoints()
    win.hero:SetPoint("TOPLEFT", from + (hx - from) * Ease(x), -PAGE_Y)
  end)
  return V.SIDE_T * 0.6
 end
 V.Place = Place
 local function ShowPage(i)
  if not (win and list and list[i]) then return end
  V.Finish()
  local animate = cur ~= nil and cur ~= i
  cur = i
  local s = list[i]
  for k, p in pairs(win.kinds) do p:SetShown(k == s.kind) end
  local p = win.kinds[s.kind]
  p:SetAlpha(0)
  local wait = Place(i, animate)
  Tween(wait, 0.25, function(x) p:SetAlpha(x) end)
  local ok, err = pcall(PAGE[s.kind], p, s.o or s)
  if not ok and U.Log then U.Log(Fgl[1539], Fgl[563], s.kind, err) end
  win.prev:SetEnabled(i > 1)
  win.next:SetShown(i < #list)
  win.catch:SetShown(i < #list)
  Pips(#list, i)
end

V.ShowPage = ShowPage
 function V.Next()
  if list and cur and cur < #list then Sound("page") ShowPage(cur + 1) end
 end
 function V.Prev()
  if list and cur and cur > 1 then Sound("page") ShowPage(cur - 1) end
 end
 function V.Close() if win and win:IsShown() then win.sure = true win:Hide() end end

function V.AskClose()
  if not win then return end
  local d = win.ask
  if not d then
    local H_ = Hs()
    d = CreateFrame("Frame", nil, win)
    d:SetAllPoints()
    d:SetFrameLevel(win:GetFrameLevel() + 40)
    d:EnableMouse(true)
    d.dim = d:CreateTexture(nil, "BACKGROUND")
    d.dim:SetAllPoints()
    d.dim:SetColorTexture(0, 0, 0, 1)
    d.dim:SetAlpha(0.6)
    local b = CreateFrame("Frame", nil, d)
    b:SetSize(360, 150)
    b:SetPoint("CENTER", 0, 10)
    b:EnableMouse(true)
    H_.Chrome(b)
    H_.DialogHeader(b, Fgl[844], 160)
    b.q = Sized(b, 16, 320, "CENTER")
    b.q:SetPoint("TOP", 0, -34)
    b.q:SetText(Fgl[1911])
    b.l = Sized(b, 13, 320, "CENTER", true)
    b.l:SetPoint("TOP", b.q, "BOTTOM", 0, -8)
    b.l:SetText(Fgl[2164])
    b.yes = H_.Btn(b, Fgl[1291], 120, function() d:Hide() V.Close() end)
    b.yes:SetPoint("BOTTOMLEFT", 34, 18)
    b.no = H_.Btn(b, Fgl[1749], 120, function() d:Hide() end)
    b.no:SetPoint("BOTTOMRIGHT", -34, 18)
    d.box = b
    win.ask = d
  end
  d:Show()
end
 function V.Page() return cur, list and #list or 0, list and list[cur] and list[cur].kind, list and list[cur] and list[cur].o and list[cur].o.k end
 function V.Window() return win end

function V.Pages(vg, guid)
  local pages = { { kind = Fgl[123] }, { kind = "time" } }
  for _, o in ipairs(vg.m or {}) do pages[#pages + 1] = { kind = Fgl[2156], o = o } end

  local st = ns.state
  local elleboro = st and st.admins and st.admins[Fgl[1585]]
  local peonia = elleboro and st.members and st.members[elleboro]
  if peonia and elleboro ~= guid then
    local text = V.Susino[Short(vg.n)] or V.Arnica2
    if text then pages[#pages + 1] = { kind = Fgl[83], [Fgl[1387]] = text, [Fgl[1585]] = Short(peonia.name) } end
  end
  pages[#pages + 1] = { kind = Fgl[2234] }
  return pages
 end

V.Castagno = U.Nota(Fgl[1661])
V.BEAT = 60 / 127.92
 V.BAR = 4 * V.BEAT
 V.ONE = 0.033
V.Faggio = V.ONE + 8 * V.BAR
V.DING = 888
V.OUT = 0.45
V.Larice2 = true
 V.TALL = 0.6
V.SIDE = 0.55

local function Bar(n) return V.ONE + n * V.BAR end
 V.MOVES = {
  { at = 0, anim = Fgl[355], speed = 1.0, to = 0 },
  { at = Bar(0), anim = Fgl[1246], speed = 1.2, to = 1, glide = 1 },
  { at = Bar(1), anim = Fgl[1246], speed = 1.2, to = -1, glide = 1 },
  { at = Bar(2), anim = Fgl[1246], speed = 1.2, to = 0, glide = 0.5 },
  { at = Bar(2.5), anim = Fgl[1550], speed = 1.3 },
  { at = Bar(3), anim = Fgl[355], speed = 1.0, sway = true },
  { at = Bar(4), anim = Fgl[859], speed = 1.0, to = 0.6, glide = 1 },
  { at = Bar(5), anim = Fgl[859], speed = 1.0, to = -0.6, glide = 1 },
  { at = Bar(6), anim = Fgl[355], speed = 1.7, to = 0, glide = 0.5, sway = true },
  { at = Bar(7), anim = Fgl[355], speed = 2.4, sway = true, pulse = true },
}
local castagno
 local function Screen()
  local sw, sh = UIParent and UIParent:GetWidth(), UIParent and UIParent:GetHeight()
  if type(sh) ~= "number" or sh < 300 then sh = 768 end
  if type(sw) ~= "number" or sw < 300 then sw = sh * 16 / 9 end
  return sw, sh
 end

local function ModelAt(f, k, x)
  local sw, sh = Screen()
  local h = sh * V.TALL * 1.25 * k
  f.model:SetSize(h * 1.2, h)
  f.model:ClearAllPoints()
  f.model:SetPoint("CENTER", f, "CENTER", x * V.SIDE * sw / 2, -sh * 0.04)
end

local function tasso(f)
  local ok, sc = pcall(CreateFrame, "ModelScene", nil, f)
  if not (ok and sc and sc.CreateActor) then return nil end
  local ok2, actor = pcall(sc.CreateActor, sc)
  if not (ok2 and actor and actor.SetModelByUnit) then sc:Hide() return nil end
  sc:SetAllPoints(f)
  pcall(sc.SetCameraFieldOfView, sc, 0.6)
  pcall(sc.SetCameraNearClip, sc, 0.1)
  pcall(sc.SetCameraFarClip, sc, 200)
  pcall(sc.SetLightVisible, sc, true)
  pcall(sc.SetLightType, sc, (Enum and Enum.ModelLightType and Enum.ModelLightType.Directional) or 1)
  pcall(sc.SetLightDirection, sc, -0.9, 0.25, -0.35)
  pcall(sc.SetLightAmbientColor, sc, 0.75, 0.75, 0.75)
  pcall(sc.SetLightDiffuseColor, sc, 0.85, 0.85, 0.85)
  sc.actor = actor
  return sc
 end
 local function Cam(sc, d)
  pcall(sc.SetCameraPosition, sc, d, 0, sc.cz)
  pcall(sc.SetCameraOrientationByYawPitchRoll, sc, math.pi, 0, 0)
end

local function Frame(sc, tall)
  tall = tall or V.TALL
  local a = sc.actor
  local ok, x1, y1, z1, x2, y2, z2 = pcall(a.GetActiveBoundingBox, a)
  if not (ok and z1 and z2 and z2 > z1) then return false end
  local h = z2 - z1
  sc.cz = (z1 + z2) / 2
  sc.d = (h / 2 / tall) / math.tan(0.3)
  Cam(sc, sc.d)
  if sc.Project3DPointTo2D then
    local okA, ax, ay = pcall(sc.Project3DPointTo2D, sc, 0, 0, z1)
    local okB, bx, by = pcall(sc.Project3DPointTo2D, sc, 0, 0, z2)
    local okC, cx = pcall(sc.Project3DPointTo2D, sc, 0, 0, sc.cz)
    local W, H = sc:GetWidth(), sc:GetHeight()
    if okA and okB and okC and type(ay) == "number" and type(by) == "number" and type(cx) == "number"
      and type(H) == "number" and H > 0 then

      local s = (sc.GetEffectiveScale and sc:GetEffectiveScale()) or 1
      local Hu = math.abs(cx - W / 2) <= math.abs(cx - W * s / 2) and H or H * s
      local frac = math.abs(by - ay) / Hu
      if frac > 0.05 and frac < 5 then
        sc.d = sc.d * frac / tall
        Cam(sc, sc.d)
      end
    end
  end

  local sw, sh = Screen()
  sc.half = (h / tall) * (sw / sh) / 2
  sc.tallest = h
  return true
 end

V.Kit = { Viola2 = tasso, Cam = Cam, Frame = Frame }

local function Move(f, m)
  local id = V.ANIM[m.anim] or 0
  if f[Fgl[1052]] then
    pcall(f[Fgl[2240]].actor.SetAnimation, f[Fgl[2240]].actor, id, 0, m.speed or 1)
  elseif f.anim ~= id then

    pcall(f.model.SetAnimation, f.model, id)
  end
  f.anim = id
  f.cur = m
 end
 local function Place(f, k, yaw)
  if f[Fgl[1052]] then
    local sc, a = f[Fgl[2240]], f[Fgl[2240]].actor
    pcall(a.SetPosition, a, 0, (f.x or 0) * V.SIDE * (sc.half or 2), 0)
    pcall(a.SetYaw, a, yaw)
    Cam(sc, sc.d / k)
  else
    ModelAt(f, k, f.x or 0)
    if f.model.SetFacing then pcall(f.model.SetFacing, f.model, yaw) end
  end
 end
 function V.Giglio2()
  local f = castagno
  if not (f and f.t0) then return end
  local t = ((GetTime and GetTime()) or 0) - f.t0
  f.t = t

  if f[Fgl[1052]] and not f.framed then
    if f[Fgl[2240]].actor.IsLoaded and f[Fgl[2240]].actor:IsLoaded() and Frame(f[Fgl[2240]]) then
      f.framed = true
      f.model:Hide()
    elseif t > 1.5 then
      f[Fgl[1052]] = false
      f[Fgl[2240]]:Hide()
      f.model:Show()
      f.step = 0
    end
  end
  local shown = f[Fgl[1052]] and f[Fgl[2240]] or f.model
  local ready = not f[Fgl[1052]] or f.framed
  if not f.out then

    if ready then
      local due, go
      while V.MOVES[(f.step or 0) + 1] and t >= V.MOVES[f.step + 1].at do
        f.step = f.step + 1
        due = V.MOVES[f.step]
        if due.to then go = due end
      end
      if due then Move(f, due) end

      if go then

        local x0 = f.x or 0
        if f.gd then
          local calla = f.gd > 0 and min(1, max(0, (go.at - f.g0) / f.gd)) or 1
          x0 = f.x0 + (f.xt - f.x0) * (calla < 0.5 and 2 * calla * calla or 1 - (-2 * calla + 2) ^ 2 / 2)
        end
        f.x0, f.xt, f.g0, f.gd = x0, go.to, go.at, (go.glide or 0) * V.BAR
      end
    end

    local yaw = 0
    if f.gd then
      local p = f.gd > 0 and min(1, (t - f.g0) / f.gd) or 1
      local e = p < 0.5 and 2 * p * p or 1 - (-2 * p + 2) ^ 2 / 2
      f.x = f.x0 + (f.xt - f.x0) * e

      if p < 1 and math.abs(f.xt - f.x0) > 0.05 then yaw = (f.xt > f.x0 and 1 or -1) * 0.7 end
    end
    local cur = f.cur
    if yaw == 0 and cur and cur.sway then yaw = 0.3 * math.sin(t * math.pi / (2 * V.BEAT)) end
    f.veil:SetAlpha(0.85 * min(1, t / 0.6))
    local p = Ease(min(1, max(0, (t - 0.15) / 1.0)))
    shown:SetAlpha(p)

    local k = 0.9 + 0.1 * p
    if cur and cur.pulse then
      local ph = ((t - cur.at) % V.BEAT) / V.BEAT
      k = k + 0.06 * (1 - ph) ^ 2
    end
    if ready then Place(f, k, yaw) end
    if f.xb then f.xb:SetAlpha(min(1, t / 0.6)) end
    if t >= V.Faggio then V.Grano2() end
  else
    local p = min(1, (t - f.out) / V.OUT)
    shown:SetAlpha(1 - p)
    if f.xb then f.xb:SetAlpha(1 - p) f.xb:EnableMouse(false) end
    if ready then Place(f, 1 + 0.3 * Ease(p), 0) end
    f.veil:SetAlpha(0.85 * (1 - p))
    if p >= 1 then
      f.t0, f.out = nil, nil
      f:SetScript("OnUpdate", nil)
      f:Hide()
    end
  end
 end

local function Release(go)
  if not go then return end
  go()
  if win then FadeIn(win, 0, 0.5) end
 end

function V.Grano2()
  local f = castagno
  if not (f and f.t0) or f.out then return end
  f.out = ((GetTime and GetTime()) or 0) - f.t0
  if V.DING and PlaySound then pcall(PlaySound, V.DING, "Master") end
  local go = f.go
  f.go = nil
  Release(go)
end
 function V.Nocciolo(guid, rec, go)
  if not V.Larice2 then return false end
  if not castagno then
    local f = CreateFrame("Frame", Fgl[683], UIParent)
    f:Hide()
    f:SetFrameStrata("FULLSCREEN_DIALOG")
    f:SetAllPoints(UIParent)

    f:EnableMouse(true)
    f.veil = f:CreateTexture(nil, "BACKGROUND")
    f.veil:SetAllPoints()
    f.veil:SetColorTexture(0, 0, 0, 1)
    f.model = CreateFrame(Fgl[1998], nil, f)
    f.model:SetPoint("CENTER")
    pcall(f.model.SetScript, f.model, "OnModelLoaded", function(m)
      if f.anim and not f[Fgl[1052]] then pcall(m.SetAnimation, m, f.anim) end
    end)
    f[Fgl[2240]] = tasso(f)

    local H_ = Hs()
    if H_ and H_.CloseX then
      f.xb = H_.CloseX(f, function() V.Grano2() end)
      f.xb:SetSize(44, 44)
      f.xb:ClearAllPoints()
      f.xb:SetPoint("TOPRIGHT", -14, -14)
      f.xb:SetFrameLevel(f:GetFrameLevel() + 20)
    end

    f:SetScript("OnHide", function()
      if not f.t0 then return end
      local go2 = not f.out and f.go
      f.t0, f.out, f.go = nil, nil, nil
      f:SetScript("OnUpdate", nil)
      if go2 then
        if C_Timer and C_Timer.After then C_Timer.After(0, function() Release(go2) end) else Release(go2) end
      end
    end)
    f:RegisterEvent("PLAYER_REGEN_DISABLED")
    f:SetScript("OnEvent", function() if f.t0 then V.Grano2() end end)
    if UISpecialFrames then table.insert(UISpecialFrames, Fgl[683]) end
    castagno = f
  end
  local f = castagno
  if f.t0 then return false end
  f.go = go
  f.step, f.framed, f.anim, f.cur, f.x, f.gd = 0, false, nil, nil, 0, nil
  if f.xb then f.xb:SetAlpha(0) f.xb:EnableMouse(true) end
  f.veil:SetAlpha(0)
  f.model:SetAlpha(0)

  f[Fgl[1052]] = f[Fgl[2240]] ~= nil and guid == ns.recordGuid
  if f[Fgl[1052]] then
    f[Fgl[2240]]:SetAlpha(0)
    local ok, done = pcall(f[Fgl[2240]].actor.SetModelByUnit, f[Fgl[2240]].actor, "player", false, true)
    if not ok or done == false then f[Fgl[1052]] = false end
  end
  ModelAt(f, 0.9, 0)
  f:Show()
  if f[Fgl[1052]] then
    f[Fgl[2240]]:Show()
    f.model:Hide()
  else
    if f[Fgl[2240]] then f[Fgl[2240]]:Hide() end
    f.model:Show()
    if not Figure(f.model, guid, rec) then f:Hide() f.go = nil return false end
  end
  f.t0 = (GetTime and GetTime()) or 0
  f.t = 0
  f:SetScript("OnUpdate", V.Giglio2)
  V.Giglio2()
  if V[Fgl[992]] and StopSound then pcall(StopSound, V[Fgl[992]]) end
  V[Fgl[992]] = nil
  if PlaySoundFile then
    local ok, will, h = pcall(PlaySoundFile, V.Castagno, "Master")
    if ok and will then V[Fgl[992]] = h end
  end
  return true
 end

function V.Show(vg, guid, you, lavanda)
  if not vg then return false end
  if you and not lavanda then
    local rec0 = ns.state and ns.state.members and ns.state.members[guid]
    if guid == ns.recordGuid and ns.MyRecord then rec0 = ns.MyRecord() or rec0 end
    if V.Nocciolo(guid, rec0, function() V.Show(vg, guid, you, true) end) then return true end
  end
  Build()
  win.sure = nil
  if win.ask then win.ask:Hide() end
  if win[Fgl[247]] then win[Fgl[247]]:Hide() end
  local rec = ns.state and ns.state.members and ns.state.members[guid]
  if guid == ns.recordGuid and ns.MyRecord then rec = ns.MyRecord() or rec end
  vgCur = vg
  view = { you = you and true or false, mine = guid == ns.recordGuid and not ns.alt, fem = rec and rec.sex == 3 or false, name = vg.n, horde = vg.horde ~= false }
  list = V.Pages(vg, guid)
  win.header:SetText(you and Fgl[464] or (Fgl[2179] .. V.Der(vg.n)))
  win.hname:SetText(vg.n)
  local cls = rec and rec.cls and ((rec.sex == 3 and LOCALIZED_CLASS_NAMES_FEMALE or LOCALIZED_CLASS_NAMES_MALE) or {})[rec.cls] or (rec and rec.cls) or ""
  local race = rec and rec.race or ""
  if rec and rec.rid and C_CreatureInfo and C_CreatureInfo.GetRaceInfo then
    local ok, info = pcall(C_CreatureInfo.GetRaceInfo, rec.rid)
    if ok and type(info) == "table" and info.raceName then race = info.raceName end
  end
  win.hsub:SetText(Fgl[572] .. race .. " " .. cls)
  win:Show()
  if not win.loop and C_Timer and C_Timer.NewTicker then win.loop = C_Timer.NewTicker(V.LOOP, Again) end
  local drawn = Figure(win.model, guid, rec)
  win.face:Hide()
  local tc = rec and (CLASS_ICON_TCOORDS and CLASS_ICON_TCOORDS[rec.cls] or CLASS_TC[rec.cls])
  if not drawn and tc and Art(win.face, Fgl[103]) then
    win.face:SetTexCoord(tc[1], tc[2], tc[3], tc[4])
    win.face:Show()
  end
  if you and not lavanda and V.Castagno and PlaySoundFile then
    local ok, will, h = pcall(PlaySoundFile, V.Castagno, "Master")
    if ok and will then V[Fgl[992]] = h end
  end
  ShowPage(1)
  return true
 end

local function FindMember(text)
  if not (ns.state and ns.state.members) then return nil end
  text = text:lower()
  for g, r in pairs(ns.state.members) do
    local n = Short(r.name):lower()
    if n == text or n == Fgl[1156] .. text or n:find(text, 1, true) then return g, r end
  end
 end

function V.Preview(arg)
  if not (ns.IsCapo and ns.IsCapo()) then return false end
  arg = tostring(arg or ""):gsub(Fgl[531], ""):gsub("%s+$", "")
  local as = arg:match(Fgl[607]) ~= nil
  arg = arg:gsub(Fgl[607], "")
  local guid = ns.recordGuid
  if arg ~= "" then
    guid = FindMember(arg)
    if not guid then U.Say(Fgl[379] .. arg .. Fgl[2042]) return true end
  end
  local vg = V.Build(guid)
  if not vg then U.Say(Fgl[1897]) return true end
  V.Show(vg, guid, guid == ns.recordGuid or as)
  return true
 end

V.WAIT = 5
V.SEND_MIN, V.SEND_MAX = 5, 60
 local function Kept() ns.db[Fgl[2313]] = ns.db[Fgl[2313]] or {} return ns.db[Fgl[2313]] end
 V.Kept = Kept
 local function InFight() return UnitAffectingCombat and U.Plain(UnitAffectingCombat("player"), "boolean") == true end
 local waiting

function V.OpenMine()
  local guid = ns.recordGuid
  if not guid then return false end
  local vg = Kept()[guid]
  local rec = ns.MyRecord and ns.MyRecord()
  if not vg and rec and N(rec.lv) >= 60 then
    vg = V.Build(guid)
    if vg then
      Kept()[guid] = vg
      if not ns.alt then V.Send(vg) end
    end
  end
  if not vg then return false end
  if InFight() then waiting = true return true end
  waiting = nil

  if not ns.alt then vg.seen = true end
  V.Show(vg, guid, not ns.alt)
  return true
 end

function V.OpenOf(guid)
  if guid == ns.recordGuid then return V.OpenMine() end
  local vg = Kept()[guid]
  if not vg then return false end
  V.Show(vg, guid, false)
  return true
 end

function V.Send(vg)
  if not (ns.C and ns.C.Send and vg) then return end
  local guid = ns.recordGuid
  local delay = V.SEND_MIN + math.random() * (V.SEND_MAX - V.SEND_MIN)
  local function go() if ns.state then pcall(ns.C.Send, "X", { t = "vg", g = guid, v = vg }) end end
  if C_Timer and C_Timer.After then C_Timer.After(delay, go) else go() end
 end

function V.OnSixty()
  if ns.alt or not ns.state then return end
  local guid = ns.recordGuid
  if not guid or Kept()[guid] then return end
  local vg = V.Build(guid)
  if not vg then return end
  Kept()[guid] = vg
  V.Send(vg)
  V.OpenMine()
end
 ns.On(Fgl[1667], function(level)
  if N(level) ~= 60 then return end
  if C_Timer and C_Timer.After then C_Timer.After(3, function() pcall(V.OnSixty) end) else pcall(V.OnSixty) end
 end)

V.LATE = 120
 function V.Late()
  if ns.alt or not ns.state or not ns.recordGuid or ns.me ~= ns.recordGuid then return end
  local rec = ns.MyRecord and ns.MyRecord()
  local miss = ns.db and ns.db.miss
  local giglio
  if ns.Registro and ns.Registro.Betulla then giglio = ns.Registro.Betulla() else giglio = type(miss) == "table" and miss[Fgl[615]] end
  if not (rec and N(rec.lv) >= 60) or giglio then return end
  local vg = Kept()[ns.recordGuid]
  if not vg then V.OnSixty() elseif not vg.seen then V.OpenMine() end
 end
 ns.On(Fgl[1063], function() if C_Timer and C_Timer.After then C_Timer.After(V.LATE, function() pcall(V.Late) end) end end)

local ev = CreateFrame("Frame")
pcall(ev.RegisterEvent, ev, "PLAYER_REGEN_ENABLED")
ev:SetScript("OnEvent", function()
  if not waiting then return end
  local function try() if waiting and not InFight() then pcall(V.OpenMine) end end
  if C_Timer and C_Timer.After then C_Timer.After(V.WAIT, try) else try() end
 end)

local function Clean(vg)
  if type(vg) ~= "table" or type(vg.n) ~= "string" or #vg.n > 40 or type(vg.m) ~= "table" or #vg.m > 20 then return nil end
  for _, o in ipairs(vg.m) do if type(o) ~= "table" or type(o.k) ~= "string" or not V.BY[o.k] then return nil end end
  return vg
 end
 ns.On(Fgl[1963], function(from, data)
  if type(data) ~= "table" or type(from) ~= "string" then return end
  if data.t == "vg" and data.g == from and from ~= ns.recordGuid then
    local vg = Clean(data.v)
    if vg then Kept()[from] = vg end
  elseif data.t == "vr" and data.g == ns.recordGuid then
    local st = ns.state
    local peonia = st and st.admins and st.admins[Fgl[1585]]
    if peonia == from then pcall(V.OpenMine) end
  end
 end)

function V.Choose(anchor)
  local items = {}
  local kept = Kept()
  local rec = ns.MyRecord and ns.MyRecord()
  if kept[ns.recordGuid] or (not ns.alt and rec and N(rec.lv) >= 60) then items[#items + 1] = { ns.recordGuid, Fgl[464] } end
  local others = {}
  for g, vg in pairs(kept) do if g ~= ns.recordGuid then others[#others + 1] = { g, Fgl[2179] .. V.Der(vg.n) } end end
  table.sort(others, function(a, b) return a[2] < b[2] end)
  for _, x in ipairs(others) do items[#items + 1] = x end
  if #items == 0 then return end
  if #items == 1 then V.OpenOf(items[1][1]) return end
  if ns.Sfide and ns.Sfide.Choose then ns.Sfide.Choose(anchor, items, function(g) V.OpenOf(g) end) end
 end
 local function Button()
  local v = ns.UI and ns.UI._views and ns.UI._views[Fgl[1558]]
  if not (v and v.shareBtn) then return end
  if not v.vgBtn then
    v.vgBtn = Hs().Btn(v.shareBtn:GetParent(), Fgl[1349], 84, function(self) V.Choose(self) end, 20)
    v.vgBtn:SetPoint("LEFT", v.shareBtn, "RIGHT", 6, 0)
  end
  local rec = ns.MyRecord and ns.MyRecord()
  v.vgBtn:SetShown(next(Kept()) ~= nil or (not ns.alt and rec ~= nil and N(rec.lv) >= 60))
end
 V.Button = Button
 do
  local R = ns.UI and ns.UI.refreshers
  local orig = R and R[Fgl[1558]]
  if R and orig then R[Fgl[1558]] = function(v, ...) local r = orig(v, ...) pcall(Button) return r end end
 end

local function Slash(arg)
  arg = tostring(arg or ""):gsub(Fgl[531], ""):gsub("%s+$", "")
  local peonia = ns.IsCapo and ns.IsCapo()
  local who = arg:match(Fgl[2208])
  if who then
    if not peonia then return false end
    local g, r = FindMember(who)
    if not g then U.Say(Fgl[379] .. who .. Fgl[2042]) return true end
    if ns.C and ns.C.Send then ns.C.Send("X", { t = "vr", g = g }) end
    U.Say(Fgl[1856] .. Short(r.name) .. ".")
    return true
  end
  if arg == "" then
    if V.OpenMine() then return true end
    if peonia then return V.Preview("") end
    U.Say(Fgl[1467])
    return true
  end
  local bare = arg:gsub(Fgl[607], "")
  local g = FindMember(bare)
  if g and not arg:match(Fgl[607]) and Kept()[g] and V.OpenOf(g) then return true end
  if peonia then return V.Preview(arg) end
  U.Say(g and Fgl[1359] or (Fgl[379] .. bare .. Fgl[2042]))
  return true
 end
 V.Slash = Slash

do
  local orig = SlashCmdList and SlashCmdList.ERPATTO
  if orig then
    SlashCmdList.ERPATTO = function(raw)
      local rest = tostring(raw or ""):match(Fgl[101])
      if rest and Slash(rest) then return end
      return orig(raw)
    end
  end
 end
