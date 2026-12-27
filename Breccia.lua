-- Er Patto: la breccia (Cap, "La breccia"): the patto dings 60 all together at the end, going into Stormwind. Er
-- finale: the first Stormwind City Guard the raid kills at the gate; its XP is split among the raid, so each one
-- comes with less than his share still missing to 60, and dings when the guard falls.
--   - how much XP each one still lacks to 60, his rest, where he stands against the finale, and what to kill next
--   - the guard's level (anyone who targets one, or the game's data: 55, elite) and the raid's XP penalty (read in
--     the chat line of a kill in raid: "(-N raid penalty)"; a half until someone measures it)
--   - the high areas near Stormwind he never discovered: at 59 an area gives XP the first time (a low one a tenth of
--     its base: 8 to 27), so the way there can make him ding early
--   - er conto de l'XP (/patto xp): every XP taken, what gave it and where, summed over a trip
--   - the discoveries of the patto, with the XP the game gave: Forever's real numbers
--   - er piano: at 59 up to 199.800 as one likes, then the count (how many mobs of which two levels, alone) that
--     lands BR.STOP (500) XP from 60: room for what the way there gives the first time, the rest from the guards; on the page and on the screen, by the cap bar (a checklist, like the quest tracker,
--     in plain Italian as the user asked)
-- The XP is the classic one (the curve is the same on Forever); a lower mob gives its own level's base (measured),
-- and what each level really gives at 59 is learned from my kills alone.
-- Cost: a scan of five zone maps (30 x 20 points each, the game's own map lookup) at the login, after a discovery
-- and when the page opens, at most once in 30 seconds; a match on the system lines and the XP lines; a check of the
-- creature id on a new target or mouseover; the page is drawn only when shown.
local ADDON, ns = ...
local U, UI = ns.U, ns.UI
local H = UI.H
local BR = {}
ns.Breccia = BR

local GREY, GOLD, GREEN, RED, WHITE = "|cff9d9d9d", "|cffffd100", "|cff40ff40", "|cffff4040", "|cffffffff"

-- the classic base XP of a level (exploration, kills), and the XP from each level to the next
BR.BASE = { 5, 15, 25, 35, 45, 55, 65, 70, 80, 85, 90, 90, 90, 100, 105, 115, 125, 135, 145, 155, 165, 175, 185, 195,
  200, 210, 220, 230, 240, 245, 250, 255, 265, 270, 275, 280, 285, 285, 300, 315, 330, 345, 360, 375, 390, 405, 420,
  440, 455, 470, 490, 510, 530, 540, 560, 580, 600, 620, 640, 660 }
BR.LEVEL = { 400, 900, 1400, 2100, 2800, 3600, 4500, 5400, 6500, 7600, 8800, 10100, 11400, 12900, 14400, 16000, 17700,
  19400, 21300, 23200, 25200, 27300, 29400, 31700, 34000, 36400, 38900, 41400, 44300, 47400, 50800, 54500, 58600,
  62800, 67100, 71600, 76100, 80800, 85700, 90700, 95800, 101000, 106300, 111800, 117500, 123200, 129100, 135100,
  141200, 147500, 153900, 160400, 167100, 173900, 180800, 187900, 195000, 202300, 209800 }

-- the zones round Stormwind with areas of level 34 or more (their map, the game's id), and those areas: id, map,
-- level, name (the game's own name is used when it has one). Elwynn, Westfall, Duskwood, Redridge: all below 34
BR.MAPS = { { 1430, "Deadwind Pass" }, { 1428, "Burning Steppes" }, { 1435, "Swamp of Sorrows" }, { 1419, "Blasted Lands" },
  { 1434, "Stranglethorn Vale" } }
BR.AREAS = {
  { 2697, 1430, 50, "Deadman's Crossing" }, { 2938, 1430, 50, "Sleeping Gorge" }, { 2561, 1430, 57, "The Vice" },
  { 2562, 1430, 60, "Karazhan" },
  { 249, 1428, 50, "Dreadmaul Rock" }, { 2420, 1428, 52, "Terror Wing Path" }, { 250, 1428, 54, "Ruins of Thaurissan" },
  { 2417, 1428, 54, "Blackrock Pass" }, { 2421, 1428, 54, "Draco'dar" }, { 254, 1428, 55, "Blackrock Mountain" },
  { 2418, 1428, 55, "Morgan's Vigil" }, { 253, 1428, 56, "The Pillar of Ash" }, { 252, 1428, 57, "Blackrock Stronghold" },
  { 255, 1428, 59, "Altar of Storms" },
  { 1777, 1435, 36, "Itharius's Cave" }, { 1780, 1435, 36, "Splinterspear Junction" }, { 1798, 1435, 36, "The Shifting Mire" },
  { 75, 1435, 37, "Stonard" }, { 76, 1435, 37, "Fallow Sanctuary" }, { 657, 1435, 37, "The Harborage" },
  { 116, 1435, 39, "Misty Valley" }, { 300, 1435, 41, "Misty Reed Strand" }, { 1778, 1435, 41, "Sorrowmurk" },
  { 1797, 1435, 41, "Stagalbog" }, { 1978, 1435, 41, "Misty Reed Post" }, { 74, 1435, 43, "Pool of Tears" },
  { 2517, 1419, 46, "Rise of the Defiler" }, { 1437, 1419, 47, "Dreadmaul Hold" }, { 1457, 1419, 47, "Garrison Armory" },
  { 73, 1419, 50, "The Tainted Scar" }, { 1438, 1419, 50, "Nethergarde Keep" }, { 1440, 1419, 51, "Serpent's Coil" },
  { 1441, 1419, 54, "Altar of Storms" }, { 1439, 1419, 55, "Dreadmaul Post" }, { 72, 1419, 63, "The Dark Portal" },
  { 123, 1434, 34, "Bal'lal Ruins" }, { 117, 1434, 35, "Grom'gol Base Camp" }, { 125, 1434, 35, "Kal'ai Ruins" },
  { 37, 1434, 36, "Lake Nazferiti" }, { 128, 1434, 36, "Ziata'jai Ruins" }, { 1740, 1434, 36, "Venture Co. Base Camp" },
  { 104, 1434, 37, "The Vile Reef" }, { 122, 1434, 37, "Zuuldaia Ruins" }, { 129, 1434, 37, "Mizjah Ruins" },
  { 19, 1434, 40, "Zul'Gurub" }, { 103, 1434, 40, "Ruins of Zul'Mamwe" }, { 127, 1434, 40, "Balia'mah Ruins" },
  { 1737, 1434, 40, "Mistvale Valley" }, { 102, 1434, 41, "Ruins of Zul'Kunda" }, { 310, 1434, 41, "Crystalvein Mine" },
  { 35, 1434, 42, "Booty Bay" }, { 43, 1434, 42, "Wild Shore" }, { 105, 1434, 42, "Mosh'Ogg Ogre Mound" },
  { 1739, 1434, 42, "Bloodsail Compound" }, { 477, 1434, 43, "Ruins of Jubuwal" }, { 1738, 1434, 43, "Nek'mani Wellspring" },
  { 1741, 1434, 43, "Gurubashi Arena" }, { 311, 1434, 44, "Ruins of Aboraz" }, { 297, 1434, 50, "Jaguero Isle" },
}
BR.STORMWIND = { 1519, 10 }
local AREA = {}
for _, a in ipairs(BR.AREAS) do AREA[a[1]] = a end
BR.AREA = AREA

----------------------------------------------------------------------
-- the numbers
----------------------------------------------------------------------
-- what discovering an area of level alv gives at level plv (nothing at 60, nothing for an area without a level)
function BR.ExploreXP(plv, alv)
  if not plv or not alv or alv <= 0 or plv >= 60 or plv < 1 then return 0 end
  local d = plv - alv
  if d < -5 then return BR.BASE[math.min(60, plv + 5)] or 0 end
  if d > 5 then
    -- never less than a tenth (Forever, measured at 58 and 59: Raven Hill 19, Raven Hill Cemetery 21, Bashal'Aran 9)
    local pct = math.max(10, math.min(100, 100 - (d - 5) * 5))
    return math.floor((BR.BASE[alv] or 0) * pct / 100)
  end
  return BR.BASE[alv] or 0
end

-- a kill, alone, without rest: the classic formula (grey mobs nothing; elites twice)
local function Gray(pl)
  if pl <= 5 then return 0 elseif pl <= 39 then return pl - 5 - math.floor(pl / 10) elseif pl <= 59 then return pl - 1 - math.floor(pl / 5) end
  return pl - 9
end
local function ZeroDiff(pl)
  if pl < 8 then return 5 elseif pl < 10 then return 6 elseif pl < 12 then return 7 elseif pl < 16 then return 8
  elseif pl < 20 then return 9 elseif pl < 30 then return 11 elseif pl < 40 then return 12 elseif pl < 45 then return 13
  elseif pl < 50 then return 14 elseif pl < 55 then return 15 elseif pl < 60 then return 16 end
  return 17
end
function BR.KillXP(pl, ml, elite)
  if not pl or not ml or pl >= 60 then return 0 end
  local base = pl * 5 + 45
  local xp
  if ml >= pl then
    xp = math.floor((math.floor(base * (20 + math.min(4, ml - pl)) / 10) + 1) / 2)
  elseif ml > Gray(pl) then
    -- a lower mob: its own level's base (Forever, measured: a 52 gave 190 and a 54 gave 236 at 58, alone)
    local zd = ZeroDiff(pl)
    xp = math.floor((ml * 5 + 45) * (zd + ml - pl) / zd)
  else
    return 0
  end
  return elite and xp * 2 or xp
end
BR.Gray = Gray

-- the XP still missing to 60 (the bar of this level, then the levels after)
function BR.ToSixty(rec)
  if not rec or not rec.lv then return nil end
  if rec.lv >= 60 then return 0 end
  local lv = math.floor(rec.lv)
  local cur = (rec.xpm and rec.xpm > 0 and rec.xp) and (rec.xpm - rec.xp) or BR.LEVEL[lv]
  if not cur then return nil end
  for l = lv + 1, 59 do cur = cur + BR.LEVEL[l] end
  return cur
end

----------------------------------------------------------------------
-- the finale: the first guard of Stormwind, killed by the raid at the gate
----------------------------------------------------------------------
-- Stormwind City Guard, Stormwind City Patroller (creature ids); the level and elite from the game's data until
-- somebody of the patto sees one
BR.GUARD_IDS = { [68] = true, [1976] = true }
BR.GUARD = { l = 55, e = true }
-- the raid's XP penalty: what a member keeps of his share. A guess until a kill in raid shows it
BR.RAID_F = 0.5
BR.PARTY_RATE = { 1, 1, 1.166, 1.3, 1.4 }

-- the newest of a field among my record, my own note and the patto's records
local function Newest(field, mine)
  local best = mine
  if ns.state then
    for _, r in pairs(ns.state.members) do
      local x = r[field]
      if type(x) == "table" and x.at and (not best or x.at > (best.at or 0)) then best = x end
    end
  end
  return best
end

-- who goes: in a raid, the raid; otherwise the patto's mains at 58 or more (at least 6: it's a raid)
function BR.RaidSize()
  if IsInRaid and IsInRaid() and GetNumGroupMembers then
    local n = U.Plain(GetNumGroupMembers(), "number")
    if n and n > 0 then return n, true end
  end
  local n = 0
  if ns.state then for _, r in pairs(ns.state.members) do if (r.lv or 0) >= 58 then n = n + 1 end end end
  return math.max(6, n), false
end

function BR.Finale()
  if BR.TEST_FIN then return BR.TEST_FIN end
  local b = ns.db and ns.db.breccia or {}
  local gd = Newest("gu", b.guard)
  local rp = Newest("rp", b.raid)
  local n, live = BR.RaidSize()
  return { k = "guardia", l = gd and gd.l or BR.GUARD.l, e = gd and (gd.e == 1 or gd.e == true) or (not gd and BR.GUARD.e),
    f = rp and rp.f and rp.f / 1000 or BR.RAID_F, n = n, live = live, seenL = gd ~= nil, seenF = rp ~= nil, rpN = rp and rp.n,
    t = "le guardie de Stormwind" }
end

-- one member's share of the finale (without his rest): the kill split among the raid, less the raid's penalty
function BR.Share(fin)
  fin = fin or BR.Finale()
  if not fin then return nil end
  if fin.x then return fin.x end
  if fin.a then
    local a = AREA[fin.a] or (fin.a == BR.STORMWIND[1] and { fin.a, 0, BR.STORMWIND[2] })
    return a and BR.ExploreXP(59, a[3]) or nil
  end
  if fin.k == "guardia" then
    local xp = BR.KillXP(59, fin.l, fin.e)
    local n = math.max(1, fin.n or 1)
    if n <= 5 then return math.floor(xp * BR.PARTY_RATE[n] / n) end
    return math.floor(xp / n * (fin.f or BR.RAID_F))
  end
  return nil
end

-- what the finale gives to rec: his share, twice while his rest lasts (a kill; an area takes no rest)
function BR.FinaleXP(rec, fin, rest)
  fin = fin or BR.Finale()
  if not fin or not rec then return nil end
  local sh = BR.Share(fin)
  if not sh then return nil end
  if fin.k == "guardia" then sh = sh + math.min(rest or rec.rest or 0, sh) end
  return sh
end

-- where rec stands: "sixty", "low" (not 59 yet), "far" (more than the finale gives), "ready", "open" (no finale);
-- and how much he lacks to 60
function BR.Stand(rec, fx)
  local miss = BR.ToSixty(rec)
  if not miss then return nil end
  if rec.lv >= 60 then return "sixty", 0 end
  if rec.lv < 59 then return "low", miss end
  if not fx then return "open", miss end
  if miss <= BR.STOP + 5 then return "ready", miss end
  return "far", miss
end

-- what to do next, at 59: one or two kills (with my rest: a kill takes from it what it doubles) or undiscovered areas
-- that leave the XP between "ready" and the ding. share: the finale's share without rest (a kill finale: it doubles
-- with what rest is left; nil: an area or a fixed amount, fx as it is)
function BR.NextStep(miss, fx, rest, open, share)
  if not miss or not fx or fx <= 0 or miss <= fx then return nil end
  local opts = {}
  -- normal mobs, up to 60 (above: bosses and elites)
  for ml = Gray(59) + 1, 60 do opts[#opts + 1] = { k = "mob", l = ml, base = BR.KillXP(59, ml) } end
  for _, id in ipairs(open or {}) do
    local a = AREA[id]
    local g = a and BR.ExploreXP(59, a[3]) or 0
    if g > 0 then opts[#opts + 1] = { k = "area", id = id, g = g } end
  end
  local function Apply(o, m, r)
    if o.k == "mob" then local b = math.min(r, o.base) return o.base + b, m - o.base - b, r - b end
    return o.g, m - o.g, r
  end
  local function Fin(r) return share and (share + math.min(r, share)) or fx end
  local best
  local function Consider(steps, m, r, n)
    local f = Fin(r)
    if m < 1 or m > f then return end
    local score = math.abs(m - (f + 1) / 2) + (n - 1) * 1000
    if not best or score < best.score then best = { steps = steps, left = m, score = score } end
  end
  for _, o in ipairs(opts) do
    local g, m, r = Apply(o, miss, rest or 0)
    if m >= 1 then
      Consider({ { what = o, g = g } }, m, r, 1)
      if m > Fin(r) then
        for _, o2 in ipairs(opts) do
          if o2 ~= o then
            local g2, m2, r2 = Apply(o2, m, r)
            Consider({ { what = o, g = g }, { what = o2, g = g2 } }, m2, r2, 2)
          end
        end
      end
    end
  end
  if not best then return nil end
  best.g, best.what = best.steps[1].g, best.steps[1].what
  return best
end

----------------------------------------------------------------------
-- the areas I never discovered: the game's own map lookup, on a grid over each zone
----------------------------------------------------------------------
local GX, GY = 30, 20
local lastScan = 0
function BR.Explored()
  local api = C_MapExplorationInfo and C_MapExplorationInfo.GetExploredAreaIDsAtPosition
  if type(api) ~= "function" then return nil end
  local vec = CreateVector2D and CreateVector2D(0, 0) or { x = 0, y = 0 }
  local seen, any = {}, false
  for _, m in ipairs(BR.MAPS) do
    for i = 0, GX - 1 do
      for j = 0, GY - 1 do
        vec.x, vec.y = (i + 0.5) / GX, (j + 0.5) / GY
        local ok, ids = pcall(api, m[1], vec)
        if ok and type(ids) == "table" then
          for _, id in ipairs(ids) do
            id = U.Plain(id, "number")
            if id then seen[id] = true any = true end
          end
        end
      end
    end
  end
  -- nothing at all in five zones a 50 has crossed: the lookup doesn't answer here
  if not any then return nil end
  -- and what the chat said I discovered (an area with no piece of map of its own)
  local mine = ns.db and ns.db.breccia and ns.db.breccia.seen
  if mine then for id in pairs(mine) do seen[id] = true end end
  return seen
end

-- my undiscovered areas into my record (bz), when they change
function BR.Scan(force)
  local now = U.Now()
  if not force and now - lastScan < 30 then return end
  lastScan = now
  if not ns.state or ns.alt then return end
  local rec = ns.MyRecord and ns.MyRecord()
  if not rec then return end
  local seen = BR.Explored()
  if not seen then return end
  local open = {}
  for _, a in ipairs(BR.AREAS) do if not seen[a[1]] then open[#open + 1] = a[1] end end
  local before = type(rec.bz) == "table" and table.concat(rec.bz, ",") or nil
  if before ~= table.concat(open, ",") then
    rec.bz = open
    rec.up = now
    ns.Fire("SelfChanged", ns.state, "xp")
  end
end

----------------------------------------------------------------------
-- the discoveries: "Discovered %s: %d experience gained" (or without XP), in my record (sc, the last three)
----------------------------------------------------------------------
local function Pat(fmt)
  if type(fmt) ~= "string" or U.IsSecret(fmt) then return nil end
  local order, n = {}, 0
  local s = fmt:gsub("%%(%d*)%$?([sd])", function(pos, kind)
    n = n + 1
    order[n] = tonumber(pos) or n
    return kind == "d" and "\001" or "\002"
  end)
  s = s:gsub("([%(%)%.%%%+%-%*%?%[%]%^%$])", "%%%1")
  s = s:gsub("\001", "(%%d+)"):gsub("\002", "(.+)")
  return { p = "^" .. s .. "$", order = order }
end
local function Match(msg, pat)
  if not pat then return nil end
  local caps = { msg:match(pat.p) }
  if #caps == 0 then return nil end
  local out = {}
  for i, pos in ipairs(pat.order) do out[pos] = caps[i] end
  return out
end
local patXP, patNo
-- the area of a name, among the ones I know (the game's name first)
local function AreaByName(name)
  for _, a in ipairs(BR.AREAS) do
    local gn = C_Map and C_Map.GetAreaInfo and U.Plain(C_Map.GetAreaInfo(a[1]), "string")
    if name == gn or name == a[4] then return a end
  end
  if name == "Stormwind City" or (C_Map and C_Map.GetAreaInfo and name == U.Plain(C_Map.GetAreaInfo(BR.STORMWIND[1]), "string")) then
    return { BR.STORMWIND[1], 1453, BR.STORMWIND[2], "Stormwind City" }
  end
end

function BR.OnSystem(msg)
  msg = U.Plain(msg, "string")
  if not msg then return end
  patXP = patXP or Pat(ERR_ZONE_EXPLORED_XP or "Discovered %s: %d experience gained")
  patNo = patNo or Pat(ERR_ZONE_EXPLORED or "Discovered %s")
  local a = Match(msg, patXP)
  local name, xp = a and a[1], a and tonumber(a[2])
  if not a then
    a = Match(msg, patNo)
    name, xp = a and a[1], 0
  end
  if not name then return end
  local lv = U.Plain(UnitLevel and UnitLevel("player"), "number")
  local area = AreaByName(name)
  ns.db.breccia = ns.db.breccia or {}
  local b = ns.db.breccia
  if area then b.seen = b.seen or {} b.seen[area[1]] = true end
  local e = { n = name:sub(1, 40), x = xp, l = lv, a = area and area[1] or nil, at = U.Now() }
  b.log = b.log or {}
  table.insert(b.log, 1, e)
  while #b.log > 20 do table.remove(b.log) end
  if ns.state and not ns.alt and ns.MyRecord and ns.MyRecord() then
    local rec = ns.MyRecord()
    local sc = { e }
    for i = 1, 2 do if type(rec.sc) == "table" and rec.sc[i] then sc[#sc + 1] = rec.sc[i] end end
    rec.sc = sc
    rec.up = U.Now()
    ns.Fire("SelfChanged", ns.state, "xp")
  end
  BR.Scan(true)
end

-- a note of mine (the guard, the raid's penalty) into my record too, for the patto
local function Share(field, note)
  if not (ns.state and not ns.alt and ns.MyRecord and ns.MyRecord()) then return end
  local rec = ns.MyRecord()
  local c = {}
  for k, v in pairs(note) do c[k] = v end
  rec[field] = c
  rec.up = U.Now()
  ns.Fire("SelfChanged", ns.state, "xp")
end

-- a Stormwind guard on my target or under the mouse: his level and whether he's elite
local function NpcId(guid)
  guid = U.Plain(guid, "string")
  return guid and tonumber(guid:match("^%a+%-%d+%-%d+%-%d+%-%d+%-(%d+)%-")) or nil
end
-- la prova: the creatures seen round Stormwind (id, name, level, elite), and every XP line with what was round
-- it (my level and XP, the rest, the group: raid or not, how many, how many near, their levels; the target), for
-- er capo to read in his saved file and check the numbers before the day
local seenMob = {}   -- this session: the level and kind of the creatures seen, by name
BR.seenMob = seenMob
local NEAR_ZONES = { ["Stormwind City"] = true, ["Elwynn Forest"] = true }
local function NoteNpc(unit, id)
  local z = U.Plain(GetRealZoneText and GetRealZoneText(), "string")
  if not (BR.GUARD_IDS[id] or (z and NEAR_ZONES[z])) then return end
  local b = ns.db.breccia
  b.npcs = b.npcs or {}
  if b.npcs[id] or (function() local n = 0 for _ in pairs(b.npcs) do n = n + 1 end return n >= 60 end)() then return end
  b.npcs[id] = { n = U.Plain(UnitName and UnitName(unit), "string"), l = U.Plain(UnitLevel and UnitLevel(unit), "number"),
    c = U.Plain(UnitClassification and UnitClassification(unit), "string"), z = z, at = U.Now() }
end
local function GroupNow()
  local raid = IsInRaid and IsInRaid() and true or false
  local n = U.Plain(GetNumGroupMembers and GetNumGroupMembers(), "number") or 0
  local lvs, near = {}, 0
  for i = 1, n do
    local u = raid and ("raid" .. i) or (i == n and "player" or ("party" .. i))
    local l = U.Plain(UnitLevel and UnitLevel(u), "number")
    if l then lvs[#lvs + 1] = l end
    local inR = u == "player" or (UnitInRange and U.Plain(UnitInRange(u), "boolean"))
    if inR then near = near + 1 end
  end
  return raid, n, near, table.concat(lvs, " ")
end
function BR.LogXP(msg)
  ns.db.breccia = ns.db.breccia or {}
  local b = ns.db.breccia
  b.xlog = b.xlog or {}
  local raid, n, near, lvs = GroupNow()
  local e = { at = U.Now(), m = msg:sub(1, 160), lv = U.Plain(UnitLevel and UnitLevel("player"), "number"),
    xp = U.Plain(UnitXP and UnitXP("player"), "number"), xpm = U.Plain(UnitXPMax and UnitXPMax("player"), "number"),
    rest = U.Plain(GetXPExhaustion and GetXPExhaustion(), "number") or 0, raid = raid, n = n, near = near, lvs = lvs,
    z = U.Plain(GetRealZoneText and GetRealZoneText(), "string") }
  local tn = U.Plain(UnitName and UnitName("target"), "string")
  if tn and msg:find(tn, 1, true) then
    e.tn, e.tl, e.tc = tn, U.Plain(UnitLevel("target"), "number"), U.Plain(UnitClassification and UnitClassification("target"), "string")
  end
  local victim = msg:match("^(.-) dies, you gain")
  if not e.tl and victim and seenMob[victim] then e.tn, e.tl, e.tc = victim, seenMob[victim].l, seenMob[victim].c end
  -- alone, a normal mob: what a mob of that level gives at my level, measured (the count uses it)
  local gained = tonumber(msg:match("[Gg]ain (%d+) experience"))
  if gained and e.tl and e.lv and n == 0 and not msg:find("penalty", 1, true) and not msg:find("group bonus", 1, true)
    and (e.tc == nil or e.tc == "normal" or e.tc == "trivial" or e.tc == "minus") then
    local base = gained - (tonumber(msg:match("%+(%d+) exp [^,%)]- bonus")) or 0)
    b.kxp = b.kxp or {}
    b.kxp[e.lv] = b.kxp[e.lv] or {}
    if b.kxp[e.lv][e.tl] ~= base then b.kxp[e.lv][e.tl] = base BR.kxpV = (BR.kxpV or 0) + 1 end
  end
  table.insert(b.xlog, 1, e)
  while #b.xlog > 300 do table.remove(b.xlog) end
end

function BR.SeeUnit(unit)
  if not UnitGUID then return end
  local id = NpcId(UnitGUID(unit))
  if not id then return end
  local nm = U.Plain(UnitName and UnitName(unit), "string")
  local ml = U.Plain(UnitLevel and UnitLevel(unit), "number")
  if nm and ml and ml > 0 then seenMob[nm] = { l = ml, c = U.Plain(UnitClassification and UnitClassification(unit), "string") } end
  ns.db.breccia = ns.db.breccia or {}
  pcall(NoteNpc, unit, id)
  if not BR.GUARD_IDS[id] then return end
  local lv = U.Plain(UnitLevel and UnitLevel(unit), "number")
  if not lv or lv < 1 then return end
  local cls = U.Plain(UnitClassification and UnitClassification(unit), "string")
  local e = (cls == "elite" or cls == "rareelite" or cls == "worldboss") and 1 or 0
  ns.db.breccia = ns.db.breccia or {}
  local old = ns.db.breccia.guard
  -- the same as known, seen in the last day: nothing new
  if old and old.l == lv and old.e == e and U.Now() - (old.at or 0) < 86400 then return end
  ns.db.breccia.guard = { l = lv, e = e, at = U.Now() }
  Share("gu", ns.db.breccia.guard)
end

-- a kill in raid: "X dies, you gain N experience. (+R exp Rested bonus, -P raid penalty)": what a member keeps
function BR.OnXP(msg)
  msg = U.Plain(msg, "string")
  if not msg then return end
  pcall(BR.LogXP, msg)
  local pen = tonumber(msg:match("%-(%d+) raid penalty"))
  local gained = tonumber(msg:match("[Gg]ain (%d+) experience"))
  if not (pen and gained) then return end
  local bonus = tonumber(msg:match("%+(%d+) exp [^,%)]- bonus")) or 0
  local base = gained - bonus
  if base < 0 or base + pen <= 0 then return end
  local f = math.max(1, math.min(1000, math.floor(base / (base + pen) * 1000 + 0.5)))
  local n = U.Plain(GetNumGroupMembers and GetNumGroupMembers(), "number")
  ns.db.breccia = ns.db.breccia or {}
  local old = ns.db.breccia.raid
  if old and old.f == f and old.n == n and U.Now() - (old.at or 0) < 3600 then return end
  ns.db.breccia.raid = { f = f, n = n, at = U.Now() }
  Share("rp", ns.db.breccia.raid)
end

local ev = CreateFrame("Frame")
-- er sacco: the Stormwind guards killed (by me, by my group: the game tells the kills of the group)
BR.SACK_IDS = { [68] = true, [1976] = true, [1756] = true }
function BR.OnKill(attacker, target)
  attacker, target = U.Plain(attacker, "string"), U.Plain(target, "string")
  local id = target and NpcId(target)
  if not (id and BR.SACK_IDS[id]) then return end
  ns.db.breccia = ns.db.breccia or {}
  local b = ns.db.breccia
  b.sack = b.sack or { m = 0, a = 0 }
  b.sack.a = b.sack.a + 1
  if attacker and attacker == ns.me then b.sack.m = b.sack.m + 1 end
  Share("bk", { m = b.sack.m, a = b.sack.a, at = U.Now() })
end

for _, e in ipairs({ "CHAT_MSG_SYSTEM", "CHAT_MSG_COMBAT_XP_GAIN", "PLAYER_TARGET_CHANGED", "UPDATE_MOUSEOVER_UNIT", "PARTY_KILL", "PLAYER_XP_UPDATE", "UPDATE_EXHAUSTION", "PLAYER_LEVEL_UP", "QUEST_LOG_UPDATE" }) do
  pcall(ev.RegisterEvent, ev, e)
end
ev:SetScript("OnEvent", function(_, e, a, ...)
  if e == "CHAT_MSG_SYSTEM" then pcall(BR.OnSystem, a)
  elseif e == "CHAT_MSG_COMBAT_XP_GAIN" then pcall(BR.OnXP, a)
  elseif e == "PLAYER_TARGET_CHANGED" then pcall(BR.SeeUnit, "target")
  elseif e == "UPDATE_MOUSEOVER_UNIT" then pcall(BR.SeeUnit, "mouseover")
  elseif e == "PARTY_KILL" then pcall(BR.OnKill, a, select(1, ...))
  elseif e == "PLAYER_XP_UPDATE" or e == "UPDATE_EXHAUSTION" or e == "PLAYER_LEVEL_UP" or e == "QUEST_LOG_UPDATE" then
    -- the page open on la breccia: the count follows each mob (the quest log only on the screen)
    local v = UI._views and UI._views.cap
    if e ~= "QUEST_LOG_UPDATE" and v and v.breccia and v.breccia:IsShown() and v:IsShown() then pcall(BR.Refresh, v) end
    BR.OverlaySoon()
  end
end)
ns.On("Login", function()
  if C_Timer and C_Timer.After then C_Timer.After(15, function() pcall(BR.Scan, true) end) end
end)

----------------------------------------------------------------------
-- the page (Cap, "La breccia")
----------------------------------------------------------------------
local function AreaName(id)
  local gn = C_Map and C_Map.GetAreaInfo and U.Plain(C_Map.GetAreaInfo(id), "string")
  return gn or (AREA[id] and AREA[id][4]) or tostring(id)
end
local function MapName(map)
  local info = C_Map and C_Map.GetMapInfo and C_Map.GetMapInfo(map)
  local n = info and U.Plain(info.name, "string")
  if n then return n end
  for _, m in ipairs(BR.MAPS) do if m[1] == map then return m[2] end end
  return tostring(map)
end
BR.AreaName, BR.MapName = AreaName, MapName

-- rec's undiscovered areas that still give XP at his level, by zone: { map, list of { id, xp } }, and the total
function BR.OpenByZone(rec)
  if not rec or type(rec.bz) ~= "table" then return nil end
  local lv = math.floor(rec.lv or 0)
  local by, total = {}, 0
  for _, id in ipairs(rec.bz) do
    local a = AREA[id]
    local xp = a and BR.ExploreXP(lv, a[3]) or 0
    if xp > 0 then
      by[a[2]] = by[a[2]] or {}
      table.insert(by[a[2]], { id = id, xp = xp })
      total = total + xp
    end
  end
  for _, l in pairs(by) do table.sort(l, function(x, y) return x.xp > y.xp end) end
  return by, total
end

local function N(n) return U.Thousands(n) end

local function StandText(st, miss, fx)
  if st == "sixty" then return GREY .. "ar 60|r" end
  if st == "low" then return GOLD .. "ancora sotto|r" end
  if st == "open" then return WHITE .. "ar 59|r" end
  if st == "ready" then return GREEN .. "pronto|r" end
  if st == "far" then return GOLD .. "fà ancora " .. N(miss - BR.STOP) .. "|r" end
  return GREY .. "?|r"
end
BR.StandText = StandText

----------------------------------------------------------------------
-- the ways to Stormwind for the Horde, and the areas of level 34 or more on each (the ones that can give XP at 59)
----------------------------------------------------------------------
BR.ROUTES = {
  { n = "Evocato da 'n warlock a Elwynn", short = "Evocazione", areas = {} },
  { n = "Zeppelin pe' Grom'gol, poi Duskwood e Elwynn", short = "Grom'gol", areas = { 117, 123 } },
  { n = "Volo a Stonard, poi Deadwind Pass e Duskwood", short = "Stonard", areas = { 75, 1780, 2697, 2938 } },
  { n = "Volo a Flame Crest, poi Redridge", short = "Flame Crest", areas = { 249, 2418 } },
}
-- the way the patto takes: the zeppelin to Grom'gol, then on foot through Duskwood and Elwynn (the areas of level
-- 34 or more on it: Grom'gol Base Camp, Lake Nazferiti; everything after is too low to give XP at 59)
BR.ROUTE = { n = "zeppelin pe' Grom'gol, poi a piedi pe' Duskwood e Elwynn fino ar cancello de Stormwind", areas = { 117, 37 } }
-- what each way would give rec (the areas he never discovered on it, at 59)
function BR.RouteXP(rec, route)
  if not rec or type(rec.bz) ~= "table" then return nil end
  local open = {}
  for _, id in ipairs(rec.bz) do open[id] = true end
  local sum, list = 0, {}
  for _, id in ipairs(route.areas) do
    local a = AREA[id]
    if a and open[id] then
      local xp = BR.ExploreXP(59, a[3])
      if xp > 0 then sum = sum + xp list[#list + 1] = { id = id, xp = xp } end
    end
  end
  return sum, list
end

-- the quests in my log, with the XP they give when the game says it (nil: it doesn't)
function BR.MyQuests()
  local out = {}
  local n
  if C_QuestLog and C_QuestLog.GetNumQuestLogEntries then n = select(1, pcall(C_QuestLog.GetNumQuestLogEntries)) and C_QuestLog.GetNumQuestLogEntries() end
  if not n and GetNumQuestLogEntries then n = GetNumQuestLogEntries() end
  n = U.Plain(n, "number") or 0
  for i = 1, n do
    local title, isHeader, id, done
    if GetQuestLogTitle then
      local t, _, _, hdr, _, comp, _, qid = GetQuestLogTitle(i)
      title, isHeader, id, done = t, hdr, qid, comp
    elseif C_QuestLog and C_QuestLog.GetInfo then
      local info = C_QuestLog.GetInfo(i)
      if info then title, isHeader, id = info.title, info.isHeader, info.questID end
    end
    title, id = U.Plain(title, "string"), U.Plain(id, "number")
    if title and not isHeader then
      local xp
      local fn = (C_QuestLog and C_QuestLog.GetQuestLogRewardXP) or GetQuestLogRewardXP
      if fn and id then local ok, x = pcall(fn, id) xp = ok and U.Plain(x, "number") or nil end
      out[#out + 1] = { t = title, id = id, xp = (xp and xp > 0) and xp or nil, done = (U.Plain(done, "number") or 0) > 0 }
    end
  end
  table.sort(out, function(a, b) return (a.xp or 0) > (b.xp or 0) end)
  return out
end

----------------------------------------------------------------------
-- landing on the exact point: kills give an exact XP (level of the mob against 59, alone, no group), and the rest
-- adds to them the same as it goes (in all: the kills' XP plus the rest, as long as it lasts, whatever the order).
-- So from a few thousand XP away, a count of mobs of two levels lands exactly with 1 to `r` XP left.
----------------------------------------------------------------------
BR.STOP = 500            -- where everyone stops: this far from the 60 (the way there gives XP the first time)
BR.CLOSE = 100           -- nearer than this he could ding on the way
-- how many guards from miss XP away, with this rest
function BR.Guards(miss, share, rest)
  if not (miss and share) or share <= 0 or miss <= 0 then return nil end
  local n = 0
  rest = rest or 0
  while miss > 0 and n < 999 do
    local b = math.min(rest, share)
    miss, rest, n = miss - share - b, rest - b, n + 1
  end
  return n
end
BR.PARK = 10000          -- from this far from the 60, the counting; before, as one likes
BR.LEVELS = { 60, 59, 58, 57, 56, 55, 54, 53, 52, 51, 50, 49, 48 }
local exactCache = {}
-- the base XP needed (without the rest) for a gain of t with rest r: nil when it can't be exact
local function BaseFor(t, rest)
  if t <= 0 then return nil end
  if t >= 2 * rest then return t - rest end
  if t % 2 == 0 then return t / 2 end
  return nil
end
-- what a mob of level l gives at 59, alone: measured on my kills when there are, else the formula
function BR.Kill59(l)
  local m = ns.db and ns.db.breccia and ns.db.breccia.kxp and ns.db.breccia.kxp[59]
  return (m and m[l]) or BR.KillXP(59, l), m and m[l] ~= nil
end
-- two levels (l1 >= l2) and how many of each, for exactly s of base XP: the fewest kills, then levels close together
local function Two(s)
  local best
  for i, l1 in ipairs(BR.LEVELS) do
    local x1 = BR.Kill59(l1)
    for j = i, #BR.LEVELS do
      local l2 = BR.LEVELS[j]
      if l1 - l2 <= 12 then
        local x2 = BR.Kill59(l2)
        local a = math.floor(s / x1)
        local tries = 0
        while a >= 0 and tries <= x2 do
          local rem = s - a * x1
          if rem % x2 == 0 then
            local b = rem / x2
            if l1 == l2 then a, b = a + b, 0 end
            local score = (a + b) * 100 + (l1 - l2)
            if not best or score < best.score then best = { score = score, { l = l1, n = a, x = x1 }, { l = l2, n = b, x = x2 } } end
            break
          end
          a, tries = a - 1, tries + 1
        end
      end
    end
  end
  return best
end
-- the count from miss XP away, with rest: { r = XP left at the end, { l, n, x }, { l, n, x } } (nil: none)
function BR.Exact(miss, rest, rmax)
  rest = rest or 0
  local key = miss .. ":" .. rest .. ":" .. rmax .. ":" .. (BR.kxpV or 0)
  if exactCache[key] ~= nil then return exactCache[key] or nil end
  local found
  for r = 1, math.max(1, rmax) do
    local s = BaseFor(miss - r, rest)
    local two = s and Two(s)
    if two then
      found = { r = r }
      for _, k in ipairs(two) do if k.n > 0 then found[#found + 1] = k end end
      break
    end
  end
  exactCache[key] = found or false
  return found
end

-- the plan, step by step, for rec (mine: with my quest log): { { t = text, tip = lines, done = bool, now = bool } }
-- the count I'm following, kept from one mob to the next: the same levels as before while they still add up (a mob
-- of the list killed is one less of it), else a new count. n0: how many at the start (the "3/11")
function BR.Count(miss, rest, rmax)
  ns.db.breccia = ns.db.breccia or {}
  local b = ns.db.breccia
  local old = b.conta
  rmax = math.max(1, rmax)
  if type(old) == "table" and old.g == ns.me and type(old[1]) == "table" then
    local tries = { old.r }
    for r = 1, rmax do if r ~= old.r then tries[#tries + 1] = r end end
    local k1, k2 = old[1], old[2]
    local x1 = BR.Kill59(k1.l)
    local x2 = k2 and BR.Kill59(k2.l)
    for _, r in ipairs(tries) do
      local s = type(r) == "number" and r <= rmax and BaseFor(miss - r, rest)
      if s then
        for a = math.min(k1.n, math.floor(s / x1)), 0, -1 do
          local rem = s - a * x1
          local bn = rem == 0 and 0 or (x2 and rem % x2 == 0 and rem / x2) or nil
          if bn and bn <= (k2 and k2.n or 0) then
            old.r, k1.n, k1.x = r, a, x1
            if k2 then k2.n, k2.x = bn, x2 end
            return old
          end
        end
      end
    end
  end
  local fresh = BR.Exact(miss, rest, rmax)
  if not fresh then b.conta = nil return nil end
  local c = { g = ns.me, r = fresh.r }
  for i, k in ipairs(fresh) do c[i] = { l = k.l, n = k.n, n0 = k.n, x = k.x } end
  b.conta = c
  return c
end

-- the plan, step by step. Each step: t (the page's line), tip (its tooltip), and for the list on the screen, in plain
-- Italian as the user asked: s (the line), sub (the lines under it: { t, done, count }), otip (its tooltip); done, red.
-- mine: it's my plan (the count is kept from mob to mob)
function BR.Plan(rec, fin, quests, mine)
  local steps = {}
  local function add(x) steps[#steps + 1] = x return x end
  if not rec or not rec.lv then return steps end
  local lv = math.floor(rec.lv)
  local share = BR.Share(fin) or 0
  local fx = BR.FinaleXP(rec, fin) or share
  local top = BR.LEVEL[59]
  local park = top - BR.PARK
  local lo, hi = top - BR.STOP - 5, top - BR.CLOSE
  quests = quests or {}
  local qxp = 0
  for _, q in ipairs(quests) do qxp = qxp + (q.xp or 0) end
  -- 1. to 59
  if lv < 59 then
    local to59 = (rec.xpm and rec.xp) and (rec.xpm - rec.xp) or BR.LEVEL[lv]
    for l = lv + 1, 58 do to59 = to59 + BR.LEVEL[l] end
    local how
    if qxp > 0 then
      how = qxp >= to59 and " Le quest che c'hai bastano." or (" Le quest che c'hai ne danno " .. N(qxp) .. ", er resto co' li mob.")
    end
    local tip = { "Arriva ar 59", "Te mancano " .. N(to59) .. " XP." }
    local otip = { "Arriva al livello 59", "Ti mancano " .. N(to59) .. " XP." }
    if qxp > 0 then otip[#otip + 1] = qxp >= to59 and "Le quest che hai nel log bastano." or ("Le quest che hai nel log ne danno " .. N(qxp) .. ", il resto con i mob.") end
    for i, q in ipairs(quests) do
      if i <= 12 and q.xp then tip[#tip + 1] = q.t .. ": +" .. N(q.xp) otip[#otip + 1] = q.t .. ": +" .. N(q.xp) .. " XP" end
    end
    add({ t = "Arriva ar 59: te mancano " .. WHITE .. N(to59) .. "|r XP." .. (how or ""), tip = tip,
      s = "Arriva al livello 59 (mancano " .. N(to59) .. " XP)", otip = otip, done = false })
  else
    add({ t = "Arriva ar 59.", s = "Livello 59 raggiunto", done = true })
  end
  if lv >= 60 then
    add({ t = "Sei già ar 60.", s = "Sei al 60", done = true })
    return steps
  end
  -- 2. the areas on the way he never discovered: before stopping the bar, or they'd ding him on the way
  local rx, rlist = BR.RouteXP(rec, BR.ROUTE)
  if rx and rx > 0 then
    local names, sub = {}, {}
    for _, z in ipairs(rlist) do
      names[#names + 1] = AreaName(z.id) .. " (+" .. z.xp .. ")"
      sub[#sub + 1] = { t = AreaName(z.id) .. " (+" .. N(z.xp) .. " XP)" }
    end
    add({ t = "Prima de fermà la barra, vai a scoprì: " .. table.concat(names, ", ") .. ".",
      tip = { "Su la strada pe' Stormwind", "Nun l'hai mai scoperte: la prima vorta te danno XP, e er giorno te farebbero dingà pe' strada." },
      s = "Prima scopri queste zone sulla strada per Stormwind:", sub = sub,
      otip = { "Zone da scoprire", "Non le hai mai scoperte: la prima volta danno XP.", "Scoprile adesso, prima di fermare la barra: altrimenti il giorno della breccia ti fanno salire al 60 per strada." }, done = false })
  elseif rx then
    add({ t = "Su la strada pe' Stormwind nun c'hai gnente da scoprì.", s = "Nessuna zona da scoprire sulla strada", done = true })
  end
  -- 3. at 59: up to the parking point as one likes
  local otip3 = { "Fino a " .. N(park) .. " XP", "Al livello 59 la barra va da 0 a " .. N(top) .. " XP.", "Fino a " .. N(park) .. " fai come vuoi: quest, mob, dungeon." }
  if lv < 59 or not rec.xp then
    add({ t = "Ar 59: fino a " .. WHITE .. N(park) .. "|r fai come te pare.", tip = { "Come se fa", "Ar 59, fino a " .. N(park) .. " su " .. N(top) .. ": quest, mob, come te pare." },
      s = "Al 59, sali fino a " .. N(park) .. " XP come vuoi (quest e mob)", otip = otip3, done = false })
  elseif rec.xp < park then
    add({ t = "Mo': fino a " .. WHITE .. N(park) .. "|r fai come te pare (te ne mancano " .. N(park - rec.xp) .. ").",
      tip = { "Come se fa", "Quest, mob, come te pare, fino a " .. N(park) .. " su " .. N(top) .. ".", "Poi la conta: mob de du' livelli, da solo." },
      s = "Sali fino a " .. N(park) .. " XP come vuoi, con quest e mob (mancano " .. N(park - rec.xp) .. ")", otip = otip3, done = false })
  else
    add({ t = "Fino a " .. N(park) .. ": fatto.", s = "Arrivato a " .. N(park) .. " XP", done = true })
  end
  -- 4. then the count of mobs, then still
  local ready = lv == 59 and rec.xp and rec.xp >= lo and rec.xp <= hi
  local rmax = 5
  if lv < 59 or not rec.xp or rec.xp < park then
    add({ t = "Quanno arrivi a " .. N(park) .. ", qui esce la lista de li mob da ammazzà: quanti e de che livello, uno pe' uno.",
      tip = { "La conta", "Da " .. N(park) .. " l'addon te dice quanti mob ammazzà e de che livello, da solo, e li aggiorna a ogni mob.", "Finisci a " .. N(BR.STOP) .. " XP dar 60: la strada te ne dà quarcuno, er resto le guardie." },
      s = "Arrivato a " .. N(park) .. " XP, qui comparirà la lista dei mob da uccidere",
      otip = { "La lista dei mob", "Quando arrivi a " .. N(park) .. " XP, qui compare la lista esatta: quanti mob uccidere e di che livello, da solo.",
        "Si aggiorna a ogni mob ucciso. Alla fine ti mancheranno " .. N(BR.STOP) .. " XP al 60: le zone nuove sulla strada ne danno qualcuno, il resto le guardie uccise in raid." }, done = false })
  elseif ready then
    local left = top - rec.xp
    local g = BR.Guards(left, share, rec.rest)
    add({ t = GREEN .. "Pronto.|r Te ne mancano " .. N(left) .. (g and (": so' " .. g .. " guardie.") or ".") .. " Da mo' gnente mob, gnente quest.",
      tip = { "La parte de le guardie", "Ogni guardia te dà " .. N(fx) .. " XP" .. (rec.rest and rec.rest > 0 and " (cor riposo)" or "") .. (fin.n and ", in " .. fin.n .. " ner raid." or "."),
        "Quello che scopri pe' strada te leva quarche guardia." },
      s = "Pronto: fermati qui. Non uccidere più niente e non consegnare quest (ti mancano " .. N(left) .. " XP al 60)",
      otip = { "Pronto", "Ogni guardia ti dà " .. N(fx) .. " XP" .. (rec.rest and rec.rest > 0 and " (con il riposo)" or "") .. (fin.n and ", in " .. fin.n .. " nel raid" or "") .. (g and (": te ne servono " .. g .. ".") or "."),
        "Le zone nuove che scopri sulla strada danno XP: è per questo che ti fermi prima." }, done = true })
  elseif rec.xp > hi then
    add({ t = RED .. "Troppo vicino: " .. N(top - rec.xp) .. " XP e dinghi. Gnente mob, gnente quest.|r",
      s = "Troppo vicino al 60 (mancano " .. N(top - rec.xp) .. " XP): non uccidere più niente", red = true, done = false })
  else
    local miss = top - rec.xp
    local plan = mine and BR.Count(miss - BR.STOP, rec.rest or 0, rmax) or BR.Exact(miss - BR.STOP, rec.rest or 0, rmax)
    if plan then
      local left, sub = {}, {}
      for _, k in ipairs(plan) do
        if k.n > 0 then left[#left + 1] = WHITE .. k.n .. "|r de livello " .. k.l .. " (+" .. k.x .. " l'uno)" end
        local n0 = k.n0 or k.n
        sub[#sub + 1] = { t = "Mob di livello " .. k.l .. " (" .. k.x .. " XP l'uno): uccisi " .. (n0 - k.n) .. " su " .. n0, done = k.n == 0, count = true }
      end
      sub[#sub + 1] = { t = "Poi fermati: " .. ("ti mancheranno " .. N(BR.STOP + plan.r) .. " XP") .. " al 60" }
      add({ t = "Mo', da solo e senza gruppo, ammazza " .. table.concat(left, " e ") .. ". Poi fermo: te ne mancheno " .. N(BR.STOP + plan.r) .. ".",
        tip = { "La conta", "Solo mob normali (no élite) de quer livello, da solo: in gruppo l'XP se divide.",
          (rec.rest and rec.rest > 0) and ("Cor riposo (" .. N(rec.rest) .. ") li primi valgono de più: già contato.") or "Senza riposo: ogni mob vale esatto quanto scritto.",
          "Alla fine te ne mancheno " .. N(BR.STOP + plan.r) .. ": er resto lo danno le guardie.",
          "Si ne ammazzi uno de 'n antro livello, la conta se rifà.",
          "Li primi mob: guarda in chat quanto te danno. Si nun torna, l'addon impara er numero vero e rifà la conta." },
        s = "Uccidi da solo questi mob (niente gruppo, niente élite):", sub = sub,
        otip = { "La lista dei mob", "Solo mob normali di quel livello, da solo: in gruppo l'XP si divide.",
          (rec.rest and rec.rest > 0) and ("Con il riposo (" .. N(rec.rest) .. " XP) i primi mob valgono il doppio: è già calcolato.") or "Senza riposo: ogni mob vale esattamente quanto scritto.",
          "Si aggiorna a ogni mob ucciso. Se ne uccidi uno di un altro livello, la lista si rifà.",
          "Ai primi mob guarda in chat quanta XP ti danno: se è diversa, l'addon impara il numero giusto e rifà la lista." }, done = false })
    else
      -- none exact from here: one more mob, then the count
      local one
      for _, l in ipairs(BR.LEVELS) do
        local x = BR.Kill59(l)
        local g = x + math.min(rec.rest or 0, x)
        if miss - g > BR.STOP + rmax and BR.Exact(miss - BR.STOP - g, math.max(0, (rec.rest or 0) - math.min(rec.rest or 0, x)), rmax) then one = { l = l, x = g } break end
      end
      if one then
        add({ t = "Mo': ammazza " .. WHITE .. "1|r mob de livello " .. one.l .. " (+" .. one.x .. "), poi te do la conta.",
          s = "Uccidi 1 mob di livello " .. one.l .. " (" .. one.x .. " XP), poi compare la lista",
          sub = { { t = "Mob di livello " .. one.l .. ": uccisi 0 su 1", count = true } }, done = false })
      else
        add({ t = "Mo': da qui la conta nun torna esatta. Fai 'na quest piccola o 'n par de mob, poi riguarda qui.",
          s = "Da qui la lista non torna esatta: fai una quest piccola o qualche mob, poi ricontrolla qui", done = false })
      end
    end
  end
  -- 5. the quests that would ding him early, once at 59
  if lv == 59 and rec.xp then
    local bad, sub = {}, {}
    for _, q in ipairs(quests) do
      if q.xp and rec.xp + q.xp >= top then bad[#bad + 1] = q.t sub[#sub + 1] = { t = q.t .. " (+" .. N(q.xp) .. " XP)" } end
    end
    if #bad > 0 then
      add({ t = "Nun consegnà: " .. table.concat(bad, ", ", 1, math.min(3, #bad)) .. (#bad > 3 and "..." or "") .. " (te fanno dingà).", tip = { "Tienile pe' dopo", unpack(bad) },
        s = "Non consegnare queste quest (ti porterebbero al 60):", sub = sub, red = true,
        otip = { "Tienile per dopo", "Ti farebbero salire al 60 prima della breccia: consegnale dopo." }, done = false })
    end
  end
  -- 6. the day
  add({ t = "Er giorno: " .. BR.ROUTE.n .. ". Lì, tutti in raid, le guardie.",
    tip = { "Er giorno", BR.ROUTE.n .. ".", "Er raid ammazza le guardie finché dingano tutti.", "Gnente sessanta ner raid: se pijano 'na parte de l'XP." },
    s = "Il giorno della breccia: in raid, uccidete le guardie di Stormwind",
    otip = { "Il giorno della breccia", "Zeppelin per Grom'gol, poi a piedi per Duskwood ed Elwynn Forest fino al cancello di Stormwind.",
      "Il raid uccide le guardie finché tutti salgono al 60.", "Niente personaggi al 60 nel raid: si prendono una parte dell'XP." }, done = false })
  return steps
end

-- my record with my numbers straight from the game: the count moves at each mob, not at each minute
function BR.Mine(rec)
  rec = rec or (ns.MyRecord and ns.MyRecord())
  local lv0, xp0, xpm0 = U.Plain(UnitLevel and UnitLevel("player"), "number"), U.Plain(UnitXP and UnitXP("player"), "number"), U.Plain(UnitXPMax and UnitXPMax("player"), "number")
  if rec and lv0 and xp0 and xpm0 and xpm0 > 0 and not ns.alt then
    return setmetatable({ lv = lv0, xp = xp0, xpm = xpm0, rest = U.Plain(GetXPExhaustion and GetXPExhaustion(), "number") or 0 }, { __index = rec })
  end
  return rec
end

local COLS = { { "Nome", 170 }, { "Liv.", 40, "RIGHT" }, { "Je manca ar 60", 110, "RIGHT" }, { "Riposo", 80, "RIGHT" }, { "Da scoprì", 90, "RIGHT" }, { "", 200 } }

function BR.Build(v)
  local f = CreateFrame("Frame", nil, v)
  f:SetPoint("TOPLEFT", 0, -28)
  f:SetSize(744, 424)
  v.breccia = f

  -- er piano tuo: what to do, step by step
  local me = H.Box(f, 744, 238)
  me:SetPoint("TOPLEFT", 0, 0)
  f.title = H.Text(me, "GameFontNormal", "Er piano tuo", 200)
  f.title:SetPoint("TOPLEFT", 14, -10)
  -- er piano on the screen too (the checklist by the cap bar)
  f.onScreen = CreateFrame("CheckButton", nil, me, "UICheckButtonTemplate")
  f.onScreen:SetSize(24, 24)
  f.onScreen:SetPoint("TOPLEFT", 112, -5)
  f.onScreen.label = H.Text(me, "GameFontHighlightSmall", "Su lo schermo")
  f.onScreen.label:SetPoint("LEFT", f.onScreen, "RIGHT", 0, 1)
  f.onScreen:SetScript("OnClick", function(self)
    ns.db.opts.breccia = self:GetChecked() and true or false
    BR.RefreshOverlay()
  end)
  f.onScreen:SetScript("OnEnter", function(self) H.Tip(self, { "Er piano su lo schermo", "Accanto a la barretta der cap, sempre davanti mentre giochi: se trascina." }) end)
  f.onScreen:SetScript("OnLeave", H.HideTip)
  f.finBtn = CreateFrame("Button", nil, me)
  f.finBtn:SetSize(400, 16)
  f.finBtn:SetPoint("TOPRIGHT", -14, -10)
  f.fin = H.Text(f.finBtn, "GameFontHighlightSmall", "", 400, "RIGHT")
  f.fin:SetPoint("RIGHT", 0, 0)
  f.finBtn:SetScript("OnEnter", function(self) if self.tip then H.Tip(self, self.tip) end end)
  f.finBtn:SetScript("OnLeave", H.HideTip)
  f.steps = {}
  for i = 1, 6 do
    local b = CreateFrame("Button", nil, me)
    b:SetSize(716, 32)
    b:SetPoint("TOPLEFT", 14, -32 - (i - 1) * 34)
    b.num = H.Text(b, "GameFontNormal", i .. ".", 22)
    b.num:SetPoint("TOPLEFT", 0, 0)
    b.text = H.Text(b, "GameFontHighlight", "", 690)
    b.text:SetPoint("TOPLEFT", 24, 0)
    b:SetScript("OnEnter", function(self) if self.tip then H.Tip(self, self.tip) end end)
    b:SetScript("OnLeave", H.HideTip)
    f.steps[i] = b
  end

  -- everyone: who's ready
  local tb = H.Box(f, 744, 178)
  tb:SetPoint("TOPLEFT", 0, -246)
  f.tb = tb
  local t = H.Text(tb, "GameFontNormal", "Er patto")
  t:SetPoint("TOPLEFT", 14, -10)
  local x = 14
  f.head = {}
  for i, c in ipairs(COLS) do
    local h = H.Text(tb, "GameFontNormalSmall", c[1], c[2] - 6, c[3])
    h:SetPoint("TOPLEFT", x, -30)
    f.head[i] = h
    x = x + c[2]
  end
  local scroll = CreateFrame("ScrollFrame", "ErPattoBrecciaScroll", tb, "UIPanelScrollFrameTemplate")
  H.VanillaScroll(scroll)
  scroll:SetPoint("TOPLEFT", 10, -46)
  scroll:SetPoint("BOTTOMRIGHT", -30, 8)
  local body = CreateFrame("Frame", nil, scroll)
  body:SetSize(704, 10)
  scroll:SetScrollChild(body)
  f.body, f.rows = body, {}
end

local function RowTip(rec, fx)
  local lines = { H.Colored(rec, true) }
  local st, miss = BR.Stand(rec, fx)
  if rec.lv then lines[#lines + 1] = "Livello " .. math.floor(rec.lv) .. (rec.xp and rec.xpm and rec.lv < 60 and (", " .. N(rec.xp) .. " / " .. N(rec.xpm)) or "") end
  if miss and miss > 0 then lines[#lines + 1] = "Je mancano " .. N(miss) .. " XP ar 60." end
  if fx and st == "far" then lines[#lines + 1] = "Prima de fermasse: ancora " .. N(miss - BR.STOP) .. " XP." end
  if fx and st == "ready" then lines[#lines + 1] = "È pronto: fermo così, er resto lo fanno le guardie." end
  if rec.rest and rec.rest > 0 and (rec.lv or 60) < 60 then lines[#lines + 1] = "Riposo: " .. N(rec.rest) .. " (li mob je danno er doppio)." end
  local by = BR.OpenByZone(rec)
  if by then
    for _, m in ipairs(BR.MAPS) do
      local l = by[m[1]]
      if l then
        local parts = {}
        for _, x in ipairs(l) do parts[#parts + 1] = AreaName(x.id) .. " +" .. x.xp end
        lines[#lines + 1] = GOLD .. MapName(m[1]) .. ":|r " .. table.concat(parts, ", ")
      end
    end
  elseif (rec.lv or 0) >= 50 then
    lines[#lines + 1] = GREY .. "Le aree che nun ha scoperto nun se sanno (addon vecchio).|r"
  end
  if rec.zone then lines[#lines + 1] = GREY .. "Sta a " .. rec.zone .. ".|r" end
  return lines
end

local function Row(f, i)
  local r = f.rows[i]
  if r then return r end
  r = CreateFrame("Button", nil, f.body)
  r:SetSize(704, 18)
  r:SetPoint("TOPLEFT", 0, -(i - 1) * 18)
  r.hl = r:CreateTexture(nil, "HIGHLIGHT")
  r.hl:SetAllPoints()
  r.hl:SetTexture("Interface\\Buttons\\UI-Listbox-Highlight2")
  r.hl:SetBlendMode("ADD")
  r.me = r:CreateTexture(nil, "BACKGROUND")
  r.me:SetAllPoints()
  r.me:SetTexture("Interface\\FriendsFrame\\UI-FriendsFrame-HighlightBar-Blue")
  r.me:SetBlendMode("ADD")
  r.cells = {}
  local x = 4
  for k, c in ipairs(COLS) do
    local cell = H.Text(r, "GameFontHighlightSmall", "", c[2] - 6, c[3])
    cell:SetPoint("LEFT", x, 0)
    r.cells[k] = cell
    x = x + c[2]
  end
  r:SetScript("OnEnter", function(self) if self.tip then H.Tip(self, self.tip) end end)
  r:SetScript("OnLeave", H.HideTip)
  f.rows[i] = r
  return r
end

function BR.Refresh(v)
  local f = v.breccia
  if not f then return end
  pcall(BR.Scan)
  f.onScreen:SetChecked(ns.db.opts.breccia ~= false)
  local fin = BR.Finale()
  local rec = ns.MyRecord and ns.MyRecord()
  local share = BR.Share(fin)
  local myFx = BR.FinaleXP(rec, fin)
  local guess = fin and fin.k == "guardia" and not (fin.seenL and fin.seenF)
  if fin and fin.k == "guardia" then
    f.fin:SetText(GREY .. "Er finale:|r " .. fin.t .. " " .. GOLD .. "+" .. N(share) .. "|r" .. (guess and (GREY .. " (stimato)|r") or ""))
    f.finBtn.tip = {
      "Er finale: " .. fin.t,
      "Guardia: livello " .. fin.l .. (fin.e and ", élite" or "") .. (fin.seenL and "." or (GREY .. " (dai dati der gioco: nun l'ha ancora vista nessuno).|r")),
      "Raid: " .. fin.n .. (fin.live and " (er raid de mo')." or (GREY .. " (quelli der patto ar 58 o più).|r")),
      "Penale der raid: se tiene er " .. math.floor(fin.f * 100 + 0.5) .. "%" .. (fin.seenF and (fin.rpN and (" (misurata in " .. fin.rpN .. ").") or " (misurata).") or (GREY .. " (stimata: 'n mob ammazzato in raid la misura).|r")),
      "A testa: " .. N(share) .. " XP, er doppio cor riposo.",
    }
  else
    f.fin:SetText(fin and (GREY .. "Er finale:|r " .. (fin.t or "") .. (myFx and (" " .. GOLD .. "+" .. N(myFx) .. "|r") or "")) or "")
    f.finBtn.tip = nil
  end

  -- me: the plan, step by step (the next one to do in white, the ones done in grey)
  local steps = BR.Plan(BR.Mine(rec), fin, BR.MyQuests(), true)
  local cur
  for i, b in ipairs(f.steps) do
    local x = steps[i]
    if x then
      if not x.done and not cur then cur = i end
      b.text:SetText(x.done and (GREY .. x.t:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "") .. "|r") or x.t)
      b.num:SetTextColor(x.done and 0.6 or 1, x.done and 0.6 or 0.82, x.done and 0.6 or 0)
      b.tip = x.tip
      b:Show()
    else
      b:Hide()
    end
  end
  if not rec or not rec.lv then
    f.steps[1].text:SetText(GREY .. "Livello nun ancora noto.|r")
    f.steps[1]:Show()
  end

  -- everyone: the ones nearest to 60 first
  local list = UI.Members()
  table.sort(list, function(a, b)
    local ma, mb = BR.ToSixty(a), BR.ToSixty(b)
    if (ma or 1e9) ~= (mb or 1e9) then return (ma or 1e9) < (mb or 1e9) end
    return tostring(a.name) < tostring(b.name)
  end)
  for _, r in ipairs(f.rows) do r:Hide() end
  local myGuid = rec and rec.guid
  for i, m in ipairs(list) do
    local r = Row(f, i)
    local fx = BR.FinaleXP(m, fin)
    local mst, mmiss = BR.Stand(m, fx)
    local openBy, openTot = BR.OpenByZone(m)
    local nOpen = 0
    if openBy then for _, l in pairs(openBy) do nOpen = nOpen + #l end end
    r.cells[1]:SetText(H.Colored(m, true))
    r.cells[2]:SetText(m.lv and tostring(math.floor(m.lv)) or "?")
    r.cells[3]:SetText(mmiss and (mmiss > 0 and N(mmiss) or GREY .. "0|r") or GREY .. "?|r")
    r.cells[4]:SetText(m.rest and m.rest > 0 and (m.lv or 60) < 60 and N(m.rest) or GREY .. "0|r")
    local wx = BR.RouteXP(m, BR.ROUTE)
    r.cells[5]:SetText(wx and (wx > 0 and (GOLD .. "+" .. N(wx) .. "|r") or (GREY .. "gnente|r")) or (GREY .. "?|r"))
    r.cells[6]:SetText(StandText(mst, mmiss, fx))
    r.me:SetShown(m.guid == myGuid)
    r.tip = RowTip(m, fx)
    r:Show()
  end
  f.body:SetHeight(math.max(10, #list * 18))
  UI.FitScroll(_G.ErPattoBrecciaScroll, #list * 18, 178 - 54)
end

----------------------------------------------------------------------
-- er piano on the screen, to keep while playing: like the game's quest tracker (the title in gold, the steps with
-- their check under it, the mobs to kill as objectives "- Mob de livello 60: 3/11", grey until done). By the cap
-- bar, dragged where one likes; a click opens the page; the X takes it away (the page's check puts it back).
-- Only for a main of the patto from 50 to 59.
-- Cost: drawn again at most once in 0.3 seconds, after an XP change, a level, the quest log or the patto changing:
-- the plan (the quest log read, the count from its cache); nothing while it's hidden.
----------------------------------------------------------------------
local ov
local OV_W = 280
local function OvSave()
  local p, _, rp, x, y = ov:GetPoint()
  if ns.db then ns.db.ui.breccia = { p, rp, x, y } end
end
local function OvDrag() ov.moved = true ov:StartMoving() end
local function OvDrop() ov:StopMovingOrSizing() OvSave() end
local function OvClick()
  if ov.moved then ov.moved = false return end
  if UI.ShowCap then UI.ShowCap("breccia") end
end
local function OvTip(self) if self.tip then H.Tip(self, self.tip) end end
local function OvMouse(b)
  b:RegisterForDrag("LeftButton")
  b:SetScript("OnDragStart", OvDrag)
  b:SetScript("OnDragStop", OvDrop)
  b:SetScript("OnClick", OvClick)
  b:SetScript("OnEnter", OvTip)
  b:SetScript("OnLeave", H.HideTip)
end
local function OvPlace()
  ov:ClearAllPoints()
  local pt = ns.db and ns.db.ui and ns.db.ui.breccia
  if type(pt) == "table" and pt[1] then ov:SetPoint(pt[1], UIParent, pt[2], pt[3], pt[4]) return end
  -- by the cap bar, on its right, growing upwards
  local hud = _G.ErPattoHUD
  if hud then ov:SetPoint("BOTTOMLEFT", hud, "BOTTOMRIGHT", 70, -28) else ov:SetPoint("BOTTOMLEFT", UIParent, "BOTTOM", 170, 122) end
end
local function BuildOverlay()
  ov = CreateFrame("Frame", "ErPattoBreccia", UIParent)
  ov:SetSize(OV_W, 40)
  ov:SetFrameStrata("LOW")
  ov:SetMovable(true)
  ov:SetClampedToScreen(true)
  OvPlace()
  ov.head = CreateFrame("Button", nil, ov)
  ov.head:SetSize(OV_W - 20, 16)
  ov.head:SetPoint("TOPLEFT", 0, 0)
  ov.title = ov.head:CreateFontString(nil, "OVERLAY", "GameFontNormal")
  ov.title:SetPoint("LEFT", 0, 0)
  ov.title:SetText("La breccia de Stormwind")
  ov.head.tip = { "La breccia de Stormwind", "Il tuo piano per salire al 60 tutti insieme, entrando a Stormwind.", "Trascinala per spostarla; un click apre la pagina con tutto il patto." }
  OvMouse(ov.head)
  ov.x = H.CloseX(ov, function()
    ns.db.opts.breccia = false
    ov:Hide()
    ns.Fire("Refresh")
  end)
  ov.x:SetSize(22, 22)
  ov.x:ClearAllPoints()
  ov.x:SetPoint("TOPRIGHT", 4, 4)
  ov.lines = {}
end
function BR.Overlay() return ov end
local function OvLine(i)
  local l = ov.lines[i]
  if l then return l end
  l = CreateFrame("Button", nil, ov)
  l:SetSize(OV_W, 14)
  l.check = CreateFrame("CheckButton", nil, l, "UICheckButtonTemplate")
  l.check:SetSize(18, 18)
  l.check:SetPoint("TOPLEFT", -3, 2)
  l.check:EnableMouse(false)
  l.text = l:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  l.text:SetJustifyH("LEFT")
  if l.text.SetJustifyV then l.text:SetJustifyV("TOP") end
  OvMouse(l)
  ov.lines[i] = l
  return l
end

-- what goes on the screen: { kind = "step"/"obj", t, done, now, red, tip }; the lines under a step only for the
-- step to do (and the red ones)
function BR.OverlayLines(steps)
  local out, cur = {}, false
  for _, x in ipairs(steps) do
    local now = not x.done and not x.red and not cur
    if now then cur = true end
    local tip = x.otip or { x.s or x.t }
    out[#out + 1] = { kind = "step", t = x.s or x.t, done = x.done, now = now, red = x.red, tip = tip }
    if x.sub and (now or x.red) then
      for _, o in ipairs(x.sub) do
        out[#out + 1] = { kind = "obj", t = (o.count and "- " or (x.red and "- " or "")) .. o.t, done = o.done, red = x.red, tip = tip }
      end
    end
  end
  return out
end

function BR.RefreshOverlay()
  local rec = ns.state and not ns.alt and ns.MyRecord and ns.MyRecord()
  local lv = U.Plain(UnitLevel and UnitLevel("player"), "number")
  local show = rec and ns.db and ns.db.opts.breccia ~= false and lv and lv >= 50 and lv < 60
  if not show then
    if ov then ov:Hide() end
    return
  end
  if not ov then BuildOverlay() end
  local lines = BR.OverlayLines(BR.Plan(BR.Mine(rec), BR.Finale(), BR.MyQuests(), true))
  local y = -19
  for i, x in ipairs(lines) do
    local l = OvLine(i)
    l.text:ClearAllPoints()
    local indent = x.kind == "step" and 16 or 22
    if x.kind == "step" then
      l.check:SetShown(not x.red)
      l.check:SetChecked(x.done and true or false)
    else
      l.check:Hide()
    end
    l.text:SetPoint("TOPLEFT", indent, 0)
    l.text:SetWidth(OV_W - indent)
    l.text:SetText(x.t)
    -- the quest tracker's colours: the step to do white, the others grey; a mob grey until it's done
    local r, g, b = 0.6, 0.6, 0.6
    if x.red then r, g, b = 1, 0.25, 0.25
    elseif x.kind == "obj" then
      if x.done then r, g, b = 1, 1, 1 else r, g, b = 0.8, 0.8, 0.8 end
    elseif x.now then r, g, b = 1, 1, 1
    elseif not x.done then r, g, b = 0.75, 0.75, 0.75 end
    l.text:SetTextColor(r, g, b)
    -- a long line wraps: the next one goes under it
    local ok, th = pcall(l.text.GetStringHeight, l.text)
    local hgt = math.max(13, (ok and type(th) == "number") and th or 13) + (x.kind == "step" and 4 or 2)
    l:ClearAllPoints()
    l:SetPoint("TOPLEFT", 0, y)
    l:SetHeight(hgt)
    y = y - hgt
    l.tip = x.tip
    l:Show()
  end
  for i = #lines + 1, #ov.lines do ov.lines[i]:Hide() end
  ov:SetHeight(-y + 2)
  ov:Show()
end

local ovSoon = false
function BR.OverlaySoon()
  if ovSoon then return end
  ovSoon = true
  local function go() ovSoon = false pcall(BR.RefreshOverlay) end
  if C_Timer and C_Timer.After then C_Timer.After(0.3, go) else go() end
end
ns.On("Refresh", BR.OverlaySoon)
ns.On("SelfChanged", BR.OverlaySoon)
ns.On("Login", function()
  if C_Timer and C_Timer.After then C_Timer.After(3, BR.OverlaySoon) else BR.OverlaySoon() end
end)

----------------------------------------------------------------------
-- er Giampaolo a la consegna: at 58 or 59, a quest whose XP takes him past the guide's limit (199.800 at 59, where
-- the count starts) or to the 60 brings up the Giampaolo's face on the whole screen before he hands it in: the quest
-- window stays under it, untouched, till he says. "Consegnala lo stesso" takes the face away (he hands it in
-- himself, as always); "Lascia sta'" (or Esc) closes the quest. Cost: a look at the level, the XP and the reward
-- when the game opens a quest's reward window; the two halves of the photo are read only the first time it shows.
----------------------------------------------------------------------
BR.GUARD_ALPHA = 0.6
local guard
-- the XP he'd have at 59 after the quest, and the reward (nil: nothing to say)
function BR.GuardXP(lv, xp, xpm, reward)
  if not (lv and xp and xpm and reward) or reward <= 0 then return nil end
  local park = BR.LEVEL[59] - BR.PARK
  local after
  if lv == 59 then after = xp + reward
  elseif lv == 58 then
    after = reward - (xpm - xp)
    if after <= 0 then return nil end
  else return nil end
  if after <= park then return nil end
  return after, park
end
local function GuardCover(f)
  local w, h = tonumber(f:GetWidth()) or 0, tonumber(f:GetHeight()) or 0
  if w <= 0 or h <= 0 then w, h = 16, 9 end
  local a = w / h
  if a <= 2 then
    local u = a / 2
    f.l:SetTexCoord(1 - u, 1, 0, 1)
    f.r:SetTexCoord(0, u, 0, 1)
  else
    local v = (1 - 2 / a) / 2
    f.l:SetTexCoord(0, 1, v, 1 - v)
    f.r:SetTexCoord(0, 1, v, 1 - v)
  end
  local tw = math.floor(w * 0.8)
  f.big:SetWidth(tw) f.sub:SetWidth(tw) f.small:SetWidth(tw)
end
local function GuardFrame()
  if guard then return guard end
  local f = CreateFrame("Frame", "ErPattoBrecciaGiampaolo", UIParent)
  f:SetFrameStrata("FULLSCREEN_DIALOG")
  f:SetAllPoints(UIParent)
  -- over everything, and it takes the clicks: the quest's button under it waits
  f:EnableMouse(true)
  local media = "Interface\\AddOns\\" .. ADDON .. "\\Media\\linguaccia\\"
  f.l = f:CreateTexture(nil, "BACKGROUND")
  f.l:SetTexture(media .. "giampaolo1.tga")
  f.l:SetPoint("TOPLEFT", f, "TOPLEFT")
  f.l:SetPoint("BOTTOMRIGHT", f, "BOTTOM")
  f.r = f:CreateTexture(nil, "BACKGROUND")
  f.r:SetTexture(media .. "giampaolo2.tga")
  f.r:SetPoint("TOPLEFT", f, "TOP")
  f.r:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT")
  f.l:SetAlpha(BR.GUARD_ALPHA)
  f.r:SetAlpha(BR.GUARD_ALPHA)
  f.big = f:CreateFontString(nil, "OVERLAY")
  f.big:SetFont("Fonts\\FRIZQT__.TTF", 40, "THICKOUTLINE")
  f.big:SetTextColor(1, 0.25, 0.2)
  f.big:SetJustifyH("CENTER")
  f.big:SetPoint("TOP", f, "TOP", 0, -48)
  f.sub = f:CreateFontString(nil, "OVERLAY")
  f.sub:SetFont("Fonts\\FRIZQT__.TTF", 24, "THICKOUTLINE")
  f.sub:SetTextColor(1, 0.82, 0)
  f.sub:SetJustifyH("CENTER")
  f.sub:SetPoint("TOP", f.big, "BOTTOM", 0, -10)
  f.small = f:CreateFontString(nil, "OVERLAY")
  f.small:SetFont("Fonts\\FRIZQT__.TTF", 15, "OUTLINE")
  f.small:SetTextColor(1, 1, 1)
  f.small:SetJustifyH("CENTER")
  f.small:SetPoint("TOP", f.sub, "BOTTOM", 0, -10)
  f.yes = H.Btn(f, "Consegnala lo stesso", 170, function() BR.GuardAnswer(true) end)
  f.no = H.Btn(f, "Lascia sta'", 170, function() BR.GuardAnswer(false) end)
  f.yes:SetPoint("TOPRIGHT", f.small, "BOTTOM", -6, -14)
  f.no:SetPoint("TOPLEFT", f.small, "BOTTOM", 6, -14)
  -- Esc: as "Lascia sta'"
  if UISpecialFrames then table.insert(UISpecialFrames, "ErPattoBrecciaGiampaolo") end
  f:SetScript("OnHide", function(self)
    if self.waiting then
      self.waiting = nil
      if not self.try and CloseQuest then pcall(CloseQuest) end
    end
  end)
  f:Hide()
  guard = f
  return f
end
function BR.Guard() return guard end
function BR.ShowGuard(after, park, reward, try)
  local f = GuardFrame()
  GuardCover(f)
  local ding = after >= BR.LEVEL[59]
  f.big:SetText("FERMO LÌ, FURBETTO!")
  f.sub:SetText(ding and "Co' 'sta quest fai ding ar 60 e rovini la breccia de Stormwind."
    or "Co' 'sta quest passi er limite de la guida e rovini la breccia de Stormwind.")
  f.small:SetText("'Sta quest te dà " .. N(reward) .. " XP: arriveresti a " .. N(math.min(after, BR.LEVEL[59])) .. " su "
    .. N(BR.LEVEL[59]) .. ", e la guida dice de fermasse a " .. N(park) .. ". La vòi consegnà lo stesso?"
    .. (try and "\n(De prova: la vedi solo te, e la quest nun se tocca.)" or ""))
  f.try = try
  f.waiting = true
  if not f:IsShown() then
    f:Show()
    if PlaySoundFile then pcall(PlaySoundFile, H.MEDIA .. "giampy\\basta.ogg", "Master") end
  end
end
function BR.GuardAnswer(hand)
  if not guard then return end
  local close = not hand and guard.waiting and not guard.try
  guard.waiting = nil
  guard:Hide()
  if close and CloseQuest then pcall(CloseQuest) end
end
function BR.OnQuestComplete()
  if not (ns.state and not ns.alt and ns.db and ns.db.opts.breccia ~= false) then return end
  local lv = U.Plain(UnitLevel and UnitLevel("player"), "number")
  local xp = U.Plain(UnitXP and UnitXP("player"), "number")
  local xpm = U.Plain(UnitXPMax and UnitXPMax("player"), "number")
  local reward = GetRewardXP and U.Plain(GetRewardXP(), "number")
  local after, park = BR.GuardXP(lv, xp, xpm, reward)
  if after then BR.ShowGuard(after, park, reward) end
end
-- the quest window closed some other way: the face goes, nothing to close
function BR.OnQuestFinished()
  if guard and guard:IsShown() then
    guard.waiting = nil
    guard:Hide()
  end
end
-- er capo's try (/patto giampaolo): the face as a quest worth 6.000 at 59 and 196.000 would bring it
function BR.TryGuard()
  if not (ns.IsCapo and ns.IsCapo()) then return false, "la prova la pò fà solo er capo." end
  local park = BR.LEVEL[59] - BR.PARK
  BR.ShowGuard(196000 + 6000, park, 6000, true)
  return true
end
for _, e in ipairs({ "QUEST_COMPLETE", "QUEST_FINISHED" }) do pcall(ev.RegisterEvent, ev, e) end
local prevOnEvent = ev:GetScript("OnEvent")
ev:SetScript("OnEvent", function(self, e, ...)
  if e == "QUEST_COMPLETE" then pcall(BR.OnQuestComplete) return end
  if e == "QUEST_FINISHED" then pcall(BR.OnQuestFinished) return end
  if prevOnEvent then return prevOnEvent(self, e, ...) end
end)

----------------------------------------------------------------------
-- er conto de l'XP (/patto xp): every change of the XP bar with what gave it (a discovery, a kill, a quest: read in the
-- chat) and where. "Da zero" starts a trip. Cost: one line of table for each XP gain, nothing in between
----------------------------------------------------------------------
local X = { MAX = 300, ROWS = 14 }
BR.X = X
X.KIND = { area = "zone scoperte", mob = "mob", quest = "quest", altro = "altro" }
local xLast            -- { lv, xp, xpm } at the last change
local xSaid = {}       -- what the chat said and no change has taken yet: { x, k, n, at }
local function Clock() return GetTime and GetTime() or 0 end
-- the list; the first time it starts with the discoveries already noted, so an old trip is there too
function X.List()
  ns.db.breccia = ns.db.breccia or {}
  local b = ns.db.breccia
  if not b.conto then
    b.conto = {}
    for _, e in ipairs(b.log or {}) do
      if (e.x or 0) > 0 then b.conto[#b.conto + 1] = { x = e.x, k = "area", n = e.n, lv = e.l, at = e.at } end
    end
  end
  return b.conto
end
function X.Add(x)
  local list = X.List()
  local e = { x = x, at = U.Now(), t = Clock(), lv = U.Plain(UnitLevel and UnitLevel("player"), "number"),
    xp = U.Plain(UnitXP and UnitXP("player"), "number"), z = U.Plain(GetRealZoneText and GetRealZoneText(), "string"),
    sz = U.Plain(GetSubZoneText and GetSubZoneText(), "string") }
  for i, w in ipairs(xSaid) do
    if w.x == x and Clock() - w.at < 5 then e.k, e.n = w.k, w.n table.remove(xSaid, i) break end
  end
  table.insert(list, 1, e)
  while #list > X.MAX do table.remove(list) end
  X.Draw()
end
-- the chat: before or after the bar moves
function X.Said(x, k, n)
  if not x or x <= 0 then return end
  for i, e in ipairs(X.List()) do
    if i > 10 then break end
    if not e.k and e.x == x and e.t and Clock() - e.t < 5 and Clock() >= e.t then e.k, e.n = k, n X.Draw() return end
  end
  table.insert(xSaid, { x = x, k = k, n = n, at = Clock() })
  while #xSaid > 10 do table.remove(xSaid, 1) end
end
local patQuest
function X.OnChat(e, msg)
  msg = U.Plain(msg, "string")
  if not msg then return end
  if e == "CHAT_MSG_COMBAT_XP_GAIN" then
    X.Said(tonumber(msg:match("[Gg]ain (%d+) experience")), "mob", msg:match("^(.-) dies, you gain"))
    return
  end
  local a = Match(msg, Pat(ERR_ZONE_EXPLORED_XP or "Discovered %s: %d experience gained"))
  if a then X.Said(tonumber(a[2]), "area", a[1]) return end
  patQuest = patQuest or Pat(ERR_QUEST_REWARD_EXP_I or "Experience gained: %d.")
  a = Match(msg, patQuest)
  if a then X.Said(tonumber(a[1]), "quest") end
end
function X.OnBar()
  local lv, xp, xpm = U.Plain(UnitLevel and UnitLevel("player"), "number"), U.Plain(UnitXP and UnitXP("player"), "number"),
    U.Plain(UnitXPMax and UnitXPMax("player"), "number")
  if not (lv and xp and xpm) then return end
  local was = xLast
  xLast = { lv = lv, xp = xp, xpm = xpm }
  if not was then return end
  local x = xp - was.xp
  -- a ding: what was missing, then the new bar
  if xpm ~= was.xpm then x = was.xpm - was.xp + xp end
  if x > 0 then X.Add(x) end
end
-- the sums of the trip: in all, and by kind { n, x }
function X.Sums()
  local tot, by, n = 0, {}, 0
  for _, e in ipairs(X.List()) do
    local k = e.k or "altro"
    by[k] = by[k] or { n = 0, x = 0 }
    by[k].n, by[k].x = by[k].n + 1, by[k].x + e.x
    tot, n = tot + e.x, n + 1
  end
  return tot, by, n
end
local xf
function X.Zero()
  X.List()
  ns.db.breccia.conto = {}
  if xf then xf.off = 0 end
  X.Draw()
end
function X.Draw()
  if not (xf and xf:IsShown()) then return end
  local list = X.List()
  local tot, by, n = X.Sums()
  xf.off = math.max(0, math.min(xf.off or 0, n - X.ROWS))
  xf.tot:SetText("Presi in tutto: " .. WHITE .. N(tot) .. " XP|r")
  local bits = {}
  for _, k in ipairs({ "area", "mob", "quest", "altro" }) do
    if by[k] then bits[#bits + 1] = X.KIND[k] .. " " .. WHITE .. N(by[k].x) .. "|r (" .. by[k].n .. ")" end
  end
  xf.by:SetText(#bits > 0 and table.concat(bits, ", ") or "Gnente ancora.")
  for i, r in ipairs(xf.rows) do
    local e = list[i + xf.off]
    r.when:SetText(e and date("%d/%m %H:%M", e.at) or "")
    r.what:SetText(e and ((e.k == "area" and GREEN .. (e.n or "?") .. "|r") or e.n or X.KIND[e.k or "altro"]) or "")
    local where = e and ((e.sz and e.sz ~= "" and e.sz ~= e.n and e.sz) or e.z) or ""
    r.where:SetText(where)
    r.x:SetText(e and ("+" .. N(e.x)) or "")
  end
  xf.up:SetEnabled(xf.off > 0)
  xf.down:SetEnabled(xf.off + X.ROWS < n)
end
local function XFrame()
  if xf then return xf end
  local f = CreateFrame("Frame", "ErPattoContoXP", UIParent)
  f:SetSize(480, 348)
  f:SetFrameStrata("DIALOG")
  H.Chrome(f)
  f.head = H.DialogHeader(f, "Er conto de l'XP", 170)
  f:SetPoint("CENTER")
  f:SetMovable(true)
  f:EnableMouse(true)
  f:RegisterForDrag("LeftButton")
  f:SetScript("OnDragStart", function(self) self:StartMoving() end)
  f:SetScript("OnDragStop", function(self) self:StopMovingOrSizing() end)
  f.x = H.CloseX(f, function() f:Hide() end)
  f.tot = f:CreateFontString(nil, "OVERLAY", "GameFontNormal")
  f.tot:SetPoint("TOPLEFT", 24, -32)
  f.by = f:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
  f.by:SetPoint("TOPLEFT", f.tot, "BOTTOMLEFT", 0, -5)
  f.by:SetWidth(430)
  f.by:SetJustifyH("LEFT")
  f.rows = {}
  local cols = { { "when", 24, 76, "LEFT" }, { "what", 104, 170, "LEFT" }, { "where", 280, 120, "LEFT" }, { "x", 402, 54, "RIGHT" } }
  for i = 1, X.ROWS do
    local r = {}
    for _, c in ipairs(cols) do
      local fs = f:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
      fs:SetPoint("TOPLEFT", c[2], -72 - (i - 1) * 16)
      fs:SetSize(c[3], 14)
      fs:SetJustifyH(c[4])
      r[c[1]] = fs
    end
    f.rows[i] = r
  end
  local function Move(d) f.off = (f.off or 0) + d X.Draw() end
  f.zero = H.Btn(f, "Da zero", 100, function() X.Zero() end)
  f.zero:SetPoint("BOTTOMLEFT", 22, 20)
  f.down = H.Btn(f, "Più vecchi", 100, function() Move(X.ROWS) end)
  f.down:SetPoint("BOTTOMRIGHT", -22, 20)
  f.up = H.Btn(f, "Più novi", 100, function() Move(-X.ROWS) end)
  f.up:SetPoint("RIGHT", f.down, "LEFT", -6, 0)
  f:EnableMouseWheel(true)
  f:SetScript("OnMouseWheel", function(_, d) Move(d > 0 and -3 or 3) end)
  if UISpecialFrames then table.insert(UISpecialFrames, "ErPattoContoXP") end
  f:Hide()
  xf = f
  return f
end
function X.Toggle()
  local f = XFrame()
  if f:IsShown() then f:Hide() else f.off = 0 f:Show() X.Draw() end
end
local xev = CreateFrame("Frame")
for _, e in ipairs({ "PLAYER_ENTERING_WORLD", "PLAYER_XP_UPDATE", "CHAT_MSG_SYSTEM", "CHAT_MSG_COMBAT_XP_GAIN" }) do pcall(xev.RegisterEvent, xev, e) end
xev:SetScript("OnEvent", function(_, e, msg)
  if not ns.db then return end
  if e == "CHAT_MSG_SYSTEM" or e == "CHAT_MSG_COMBAT_XP_GAIN" then pcall(X.OnChat, e, msg)
  elseif e == "PLAYER_ENTERING_WORLD" then if not xLast then pcall(X.OnBar) end
  else pcall(X.OnBar) end
end)
