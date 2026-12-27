-- Er Patto: the logic of Er Botteghino (the betting shop of the patto). The money is the piotta: play money of the
-- patto, never the game's gold (its own icon, a red sack).
--
-- La Tombola: every week one 3x3 card of nine challenges, the same for everybody. Nobody picks it: it comes out of
-- the "sacchetto", a draw seeded with the patto code and the week number, so every computer gets the same card
-- without sending anything. Never two squares on the same thing. Each square is checked against what the member did
-- that week (the shared weekly stats).
--   1 piotta a square, +2 a full line ("terno"), +10 the whole card ("tombola").
--
-- La Schedina: three questions each week, new every week (drawn like the card, from TB.QPOOL: who levels most,
-- who fishes most, who dies most...). Until the week closes you
-- pick a member and stake as many piotte as you like, at the odds ("quota") shown at that moment, which stay yours:
-- if your pick wins you get stake x quota. The odds come from how the patto is betting (the more piotte on someone,
-- the less they pay) mixed with the form: at the reset what each one usually does (last week and his weekly average),
-- then more and more what he did this week so far and last week; with a small house edge.
-- Ties all win. If nobody did anything (all zero), stakes go back.
-- The closed week is shown in its own window (Botteghino.lua), not in the chat.
--
-- Everybody starts with 20 piotte, and gets one more for every hour played in a group with someone of the patto.
-- Piotte buy "sfottò" (a banner on a friend's screen) and make the ranking of
-- the richest. Each player keeps their own book (per week: tombola, winnings, stakes) and shares the balance.
-- The bets travel in the record: this week's (vt) and last week's (vp), so the pots can be counted by everyone.
local ADDON, ns = ...
local U, M, P, T, UI = ns.U, ns.M, ns.P, ns.T, ns.UI
local H = UI.H
local TB = {}
ns.Tombola = TB

TB.START = 20          -- piotte everyone starts with
TB.MAX_STAKE = 25      -- at most per question of the schedina: a deal between two friends can't empty the bank
TB.TEST_PIOTTE = 500   -- in test mode, piotte to try everything with (in the test book only)
TB.SFOTTO = 3          -- the price of a sfottò
TB.ICON = "Interface\\Icons\\INV_Misc_Bag_10_Red"
TB.HEX = "|cffffffff"   -- piotte are white, as the vanilla counters; the red sack tells them from gold

-- "1 piotta", "20 piotte"; Money adds the colour, Coin the little icon in front
function TB.Piotte(n) n = n or 0 return (n == 1 or n == -1) and (n .. " piotta") or (n .. " piotte") end
function TB.Coin(size) return "|T" .. TB.ICON .. ":" .. (size or 0) .. "|t" end
function TB.Money(n, noIcon) return (noIcon and "" or (TB.Coin() .. " ")) .. TB.HEX .. TB.Piotte(n) .. "|r" end
local YD_KM = 0.0009144 -- yards to km

-- the squares; k is a weekly stat (or a list summed), n the target. Meant to take a real week of play; wk: not
-- before that week (gold, bosses, flights need some levels first). The capo can swap a square of this week
-- (TB.Swap): the swaps travel in the settings, so every card stays the same for everybody.
TB.POOL = {
  { id = "q40", t = "Fai 40 quest", k = "q", n = 40 },
  { id = "q80", t = "Fai 80 quest", k = "q", n = 80, wk = 2 },
  { id = "dg3", t = "Fai 3 dungeon", k = "dg", n = 3 },
  { id = "dg6", t = "Fai 6 dungeon", k = "dg", n = 6, wk = 2 },
  { id = "ding5", t = "Sali 5 livelli", k = "ding", n = 5 },
  { id = "dw5", t = "Vinci 3 duelli cor patto", k = "dv", n = 3 },
  { id = "rk2", t = "Ammazza 2 rari", k = "rk", n = 2 },
  { id = "nk8", t = "Ammazza 8 boss", k = "nk", n = 8, wk = 2 },
  { id = "fi50", t = "Pesca 50 pesci", k = "fi", n = 50 },
  { id = "ga80", t = "Raccoji 80 erbe, minerali o pelli", k = { "he", "mi", "sk" }, n = 80 },
  { id = "lb3", t = "Trova 3 blu o viola", k = { "lb", "le" }, n = 3, wk = 2 },
  { id = "pt12", t = "Gioca 12 ore", k = "pt", n = 43200 },
  { id = "pt20", t = "Gioca 20 ore", k = "pt", n = 72000 },
  { id = "g25", t = "Fai 25 monete d'oro", k = "g", n = 250000, wk = 4 },
  { id = "g5", t = "Fai 5 monete d'oro", k = "g", n = 50000 },
  { id = "tr50", t = "Cammina 50 km", k = "tr", n = 54681 },
  { id = "tr100", t = "Cammina 100 km", k = "tr", n = 109362, wk = 2 },
  { id = "fl10", t = "Prendi 10 voli", k = "fl", n = 10, wk = 2 },
  { id = "em2", t = "More 2 vorte da scemo", k = "em", n = 2 },
  { id = "dt0", t = "Nun more mai (armeno 10 ore)", zero = "dt", min = { "pt", 36000 } },
}
-- what a square is about: a card never has two squares on the same thing
local function Group(sq)
  if sq.zero then return "0" .. sq.zero end
  return type(sq.k) == "table" and table.concat(sq.k, "+") or sq.k
end
local LINES = { { 1, 2, 3 }, { 4, 5, 6 }, { 7, 8, 9 }, { 1, 4, 7 }, { 2, 5, 8 }, { 3, 6, 9 }, { 1, 5, 9 }, { 3, 5, 7 } }
TB.LINES = LINES

-- the six slots of the schedina; what each one asks changes every week (TB.Questions)
TB.QUESTIONS = { { key = "a" }, { key = "b" }, { key = "c" }, { key = "d" }, { key = "e" }, { key = "f" } }
-- six questions from the week that was still to be played on 3 December 2026; the weeks before kept their three
TB.SIX_AT = 1796300000
-- the questions, drawn six a week; rare: often nobody does it, at most one of those a week
TB.QPOOL = {
  { id = "ding", stat = "ding", text = "Chi sale più livelli?" },
  { id = "q", stat = "q", text = "Chi fa più quest?" },
  { id = "dt", stat = "dt", text = "Chi more de più?" },
  { id = "dg", stat = "dg", text = "Chi fa più dungeon?" },
  { id = "fi", stat = "fi", text = "Chi pesca de più?" },
  { id = "g", stat = "g", text = "Chi fa più sordi?" },
  { id = "tr", stat = "tr", text = "Chi cammina de più?" },
  { id = "pt", stat = "pt", text = "Chi gioca de più?" },
  { id = "ga", stat = { "he", "mi", "sk" }, text = "Chi raccoje de più?" },
  { id = "nk", stat = "nk", text = "Chi ammazza più boss?", wk = 2 },
  { id = "lb", stat = { "lb", "le" }, text = "Chi trova più blu o viola?", wk = 2 },
  { id = "dw", stat = "dv", text = "Chi vince più duelli?", rare = true },
  { id = "em", stat = "em", text = "Chi more più da scemo?", rare = true },
  { id = "rk", stat = "rk", text = "Chi ammazza più rari?", rare = true },
  { id = "fl", stat = "fl", text = "Chi prende più voli?", rare = true, wk = 2 },
}
TB.VOTE_WINDOW = 2 * 86400

----------------------------------------------------------------------
-- weeks, and the test mode
----------------------------------------------------------------------
local function RealWeek()
  if not (ns.state and P.HasSettings(ns.state)) then return nil end
  return M.WeekIndex(ns.state.settings, U.Now())
end
TB.RealWeek = RealWeek

-- test mode (/patto prova, capo only): the card works on what you do now, the schedina is always open, bets stay
-- on this computer and nothing is written in the real book
function TB.Testing()
  return ns.state ~= nil and ns.db and ns.db.opts.testMode and ns.IsCapo and ns.IsCapo() and P.HasSettings(ns.state) and true or false
end

-- the week the Botteghino plays on: before the start it's already week 1 (the card to look at, the bets to place)
local function Week()
  local wk = RealWeek()
  if wk and wk < 1 then return 1 end
  return wk
end
TB.Week = Week

local function Weekly(rec, wk)
  local w = rec and rec.stats and rec.stats.w and rec.stats.w[wk]
  if type(w) ~= "table" and TB.Testing() then
    local real = RealWeek()
    w = rec and rec.stats and rec.stats.w and rec.stats.w[real]
  end
  return type(w) == "table" and w or {}
end
TB.Weekly = Weekly

function TB.WeekStart(wk)
  return ns.state.settings.start + (wk - 1) * M.WEEK
end

----------------------------------------------------------------------
-- the card
----------------------------------------------------------------------
local function Seeded(seed)
  local h = 2166136261
  for i = 1, #seed do h = (h * 16777619 + seed:byte(i)) % 4294967296 end
  return function(n)
    h = (h * 1103515245 + 12345) % 2147483648
    return (h % n) + 1
  end
end
-- that one multiplied past what a Lua number holds exactly: the week's digit got lost, and the same questions and
-- card came back week after week. This one stays exact (every product under 2^53). The weeks from 7 December 2026
-- draw with it; the ones before keep what they had (bets and cards on them)
TB.SEED_AT = 1796500000
local function Mul32(a, b)
  local hi, lo = math.floor(a / 65536), a % 65536
  return ((hi * b) % 4294967296 * 65536 + lo * b) % 4294967296
end
local function Seeded2(seed)
  local h = 2166136261
  for i = 1, #seed do h = Mul32((h + seed:byte(i)) % 4294967296, 16777619) end
  -- (stirred, so the last letter, the week, moves every bit)
  h = (h + math.floor(h / 65536)) % 4294967296
  h = Mul32(h, 2246822507)
  h = (h + math.floor(h / 8192)) % 4294967296
  h = Mul32(h, 3266489909)
  h = (h + math.floor(h / 65536)) % 4294967296
  local x = h % 2147483646 + 1
  return function(n)
    x = (x * 48271) % 2147483647
    return math.floor(x / 2147483647 * n) + 1
  end
end
local function SeededFor(wk, seed)
  local new = ns.state and P.HasSettings(ns.state) and TB.WeekStart(wk) >= TB.SEED_AT
  return (new and Seeded2 or Seeded)(seed)
end
TB.SeededFor = SeededFor

local function PoolById(id) for _, sq in ipairs(TB.POOL) do if sq.id == id then return sq end end end

-- the capo's swaps of a week, in order: { { i = square 1..9, id = new square } }
local function Swaps(wk)
  local out = {}
  local list = ns.state and ns.state.settings and ns.state.settings.tc
  for _, x in ipairs(type(list) == "table" and list or {}) do
    if x.wk == wk then out[#out + 1] = x end
  end
  return out
end
TB.Swaps = Swaps

local cards = {}
-- the card as drawn from the sacchetto, before any swap
local function Drawn(wk)
  local key = ns.state.code .. ":" .. wk
  local rnd = SeededFor(wk, key)
  local pool = {}
  for _, c in ipairs(TB.POOL) do if (c.wk or 1) <= wk then pool[#pool + 1] = c end end
  local card, used = {}, {}
  while #card < 9 and #pool > 0 do
    local sq = table.remove(pool, rnd(#pool))
    if not used[Group(sq)] then
      used[Group(sq)] = true
      card[#card + 1] = sq
    end
  end
  return card
end
function TB.Card(wk)
  wk = wk or Week()
  if not wk or wk < 1 or not ns.state then return nil end
  local swaps = Swaps(wk)
  local sig = ""
  for _, x in ipairs(swaps) do sig = sig .. x.i .. x.id .. ";" end
  local key = ns.state.code .. ":" .. wk .. ":" .. sig
  if cards[key] then return cards[key] end
  local card = Drawn(wk)
  -- a swap counts only if its square exists and doesn't repeat what another square is about
  for _, x in ipairs(swaps) do
    local sq = PoolById(x.id)
    if sq and card[x.i] then
      local clash = false
      for j, other in ipairs(card) do if j ~= x.i and Group(other) == Group(sq) then clash = true end end
      if not clash then card[x.i] = sq end
    end
  end
  cards[key] = card
  return card
end

-- the capo swaps square i of this week for another one (not about what the other eight are about)
TB.MAX_SWAPS = 3
function TB.CanSwap()
  if not (ns.state and P.HasSettings(ns.state) and ns.CanAdmin and ns.CanAdmin()) or ns.alt then return false end
  local wk = math.max(1, RealWeek() or 1)
  return #Swaps(wk) < TB.MAX_SWAPS, wk
end
function TB.Swap(i)
  local ok, wk = TB.CanSwap()
  if not wk then return false, "Solo er capo pò cambià le caselle." end
  if not ok then return false, "'Sta settimana hai già cambiato " .. TB.MAX_SWAPS .. " caselle." end
  local card = TB.Card(wk)
  local cur = card and card[i]
  if not cur then return false end
  local choices = {}
  for _, sq in ipairs(TB.POOL) do
    if sq.id ~= cur.id and (sq.wk or 1) <= wk then
      local clash = false
      for j, other in ipairs(card) do if j ~= i and Group(other) == Group(sq) then clash = true end end
      if not clash then choices[#choices + 1] = sq end
    end
  end
  if #choices == 0 then return false, "Nun c'è 'n'antra casella da mette." end
  local new = choices[math.random(#choices)]
  local ok2, e = P.EditSettings(ns.state, ns.recordGuid, function(st)
    local kept = {}
    for _, x in ipairs(type(st.tc) == "table" and st.tc or {}) do
      if x.wk >= wk - 1 and not (x.wk == wk and x.i == i) then kept[#kept + 1] = x end
    end
    kept[#kept + 1] = { wk = wk, i = i, id = new.id }
    st.tc = kept
  end)
  if not ok2 then return false, e end
  return true, cur, new
end

local function Value(w, k)
  if type(k) == "table" then
    local s = 0
    for _, x in ipairs(k) do s = s + (w[x] or 0) end
    return s
  end
  return w[k] or 0
end
TB.Value = Value

-- how many questions a week has: six, the old weeks (closed before the change) three
function TB.QCount(wk)
  if not (ns.state and P.HasSettings(ns.state)) then return #TB.QUESTIONS end
  return TB.Closes(wk) > TB.SIX_AT and #TB.QUESTIONS or 3
end

-- the questions of a week: { { key = "a", stat, text }, ... }, the same on every computer; the first three are
-- drawn as they always were, so a week keeps its questions whatever the count
local questions = {}
function TB.Questions(wk)
  wk = math.max(1, wk or Week() or 1)
  local qc = ns.state and ns.state.settings and ns.state.settings.qc
  local n = TB.QCount(wk)
  local key = (ns.state and ns.state.code or "") .. ":q:" .. wk .. ":" .. n
  for _, x in ipairs(type(qc) == "table" and qc or {}) do if x.wk == wk then key = key .. ":" .. tostring(x.k) .. "=" .. tostring(x.id) end end
  if questions[key] then return questions[key] end
  local rnd = SeededFor(wk, (ns.state and ns.state.code or "") .. ":q:" .. wk)
  local pool = {}
  for _, q in ipairs(TB.QPOOL) do if (q.wk or 1) <= wk then pool[#pool + 1] = q end end
  local out, rare = {}, false
  while #out < n and #pool > 0 do
    local q = table.remove(pool, rnd(#pool))
    if not (q.rare and rare) then
      rare = rare or q.rare
      out[#out + 1] = { key = TB.QUESTIONS[#out + 1].key, id = q.id, stat = q.stat, text = q.text }
    end
  end
  -- the capo's swaps (a question nobody can do, or a wrong one): the same on every computer, from the settings
  for _, x in ipairs(type(ns.state and ns.state.settings.qc) == "table" and ns.state.settings.qc or {}) do
    if x.wk == wk then
      for _, q in ipairs(TB.QPOOL) do
        if q.id == x.id then
          for _, o in ipairs(out) do if o.key == x.k then o.id, o.stat, o.text = q.id, q.stat, q.text end end
        end
      end
    end
  end
  questions[key] = out
  return out
end

-- the capo changes a question of this week's schedina (once per slot a week); the giocate on it are void and each
-- one gets his stake back at once (TB.Update)
function TB.SwapQuestion(qkey)
  if not (ns.state and P.HasSettings(ns.state) and ns.CanAdmin and ns.CanAdmin()) or ns.alt then return false, "Solo er capo pò cambià le domande." end
  local wk = TB.Week()
  local qs = TB.Questions(wk)
  for _, x in ipairs(type(ns.state.settings.qc) == "table" and ns.state.settings.qc or {}) do
    if x.wk == wk and x.k == qkey then return false, "'Sta domanda l'hai già cambiata 'sta settimana." end
  end
  local used = {}
  for _, q in ipairs(qs) do used[q.id] = true end
  local choices = {}
  for _, q in ipairs(TB.QPOOL) do if not used[q.id] and (q.wk or 1) <= wk then choices[#choices + 1] = q end end
  if #choices == 0 then return false, "Nun c'è 'n'antra domanda da mette." end
  local new = choices[math.random(#choices)]
  local ok, e = P.EditSettings(ns.state, ns.recordGuid, function(st)
    local kept = {}
    for _, x in ipairs(type(st.qc) == "table" and st.qc or {}) do if x.wk >= wk - 1 then kept[#kept + 1] = x end end
    kept[#kept + 1] = { wk = wk, k = qkey, id = new.id, at = U.Now() }
    st.qc = kept
  end)
  if not ok then return false, e end
  return true, new
end
local function QuestionOf(wk, qkey)
  for _, q in ipairs(TB.Questions(wk)) do if q.key == qkey then return q end end
end

function TB.Progress(sq, w)
  if sq.zero then
    local ok = (w[sq.zero] or 0) == 0 and (w[sq.min[1]] or 0) >= sq.min[2]
    return ok, ok and 1 or 0, 1
  end
  local v = Value(w, sq.k)
  return v >= sq.n, math.min(v, sq.n), sq.n
end

function TB.ProgressText(sq, cur, target)
  if sq.k == "pt" then return string.format("%d/%d ore", math.floor(cur / 3600), target / 3600) end
  if sq.k == "g" then return string.format("%d/%d oro", math.floor(cur / 10000), target / 10000) end
  if sq.k == "tr" then return string.format("%.1f/%d km", cur * YD_KM, math.floor(target * YD_KM + 0.5)) end
  if sq.zero then return cur >= 1 and "fatto" or "ancora no" end
  return cur .. "/" .. target
end

function TB.Score(rec, wk)
  wk = wk or Week()
  local card = wk and TB.Card(wk)
  if not (card and rec) then return nil end
  local w = Weekly(rec, wk)
  local done, cells = {}, 0
  for i, sq in ipairs(card) do
    done[i] = TB.Progress(sq, w)
    if done[i] then cells = cells + 1 end
  end
  local lines = 0
  for _, l in ipairs(LINES) do if done[l[1]] and done[l[2]] and done[l[3]] then lines = lines + 1 end end
  local full = cells == 9
  return { wk = wk, done = done, cells = cells, lines = lines, full = full, points = cells + 2 * lines + (full and 10 or 0) }
end

----------------------------------------------------------------------
-- the book: my piotte
----------------------------------------------------------------------
-- the book of a patto; in test mode a book of its own (code .. ":prova"), so what you try never touches the real one
function TB.BookKey()
  return ns.state and (ns.state.code .. (TB.Testing() and ":prova" or "")) or nil
end
local function Book()
  if not (ns.db and ns.state) then return nil end
  ns.db.points = type(ns.db.points) == "table" and ns.db.points or {}
  local key = TB.BookKey()
  local b = ns.db.points[key]
  -- new: no book on this PC yet (a new player, or a known one on a new computer: see TB.Update)
  if type(b) ~= "table" then b = { new = true } ns.db.points[key] = b end
  b.weeks = type(b.weeks) == "table" and b.weeks or {}
  b.spent = b.spent or 0
  b.right = b.right or 0
  -- older books kept a number per week
  for wk, v in pairs(b.weeks) do if type(v) == "number" then b.weeks[wk] = { t = v, w = 0 } end end
  return b
end
TB.Book = Book

-- my schedina in test mode (kept apart, and only for the patto it was played in)
function TB.TestVotes()
  local t = ns.db and ns.db.testVotes
  if type(t) ~= "table" or not ns.state or t.code ~= ns.state.code then return nil end
  return t
end

-- a giocata on a question the capo changed after it was played is void (its stake goes back)
local function SwapAt(wk, key)
  local at
  for _, x in ipairs(type(ns.state and ns.state.settings.qc) == "table" and ns.state.settings.qc or {}) do
    if x.wk == wk and x.k == key then at = math.max(at or 0, x.at or 0) end
  end
  return at
end
local function Valid(v, wk)
  if not v then return nil end
  local out
  for _, q in ipairs(TB.QUESTIONS) do
    local at = SwapAt(wk, q.key)
    if at and v[q.key] and (v["t" .. q.key] or 0) < at then
      out = out or {}
      for k, x in pairs(v) do out[k] = x end
      out[q.key], out["s" .. q.key], out["q" .. q.key], out["t" .. q.key] = nil, nil, nil, nil
    end
  end
  return out or v
end
TB.Valid = Valid

-- bets of a member for a week: their record (this week or last), or what we saw before; in test mode, mine are local
function TB.VotesOf(m, wk)
  wk = wk or Week()
  if not m then return nil end
  if m.guid == ns.recordGuid and TB.Testing() then
    local t = TB.TestVotes()
    return (t and t.wk == wk) and Valid(t, wk) or nil
  end
  if m.vt and m.vt.wk == wk then return Valid(m.vt, wk) end
  if m.vp and m.vp.wk == wk then return Valid(m.vp, wk) end
  local seen = ns.db and ns.db.betsSeen and ns.state and ns.db.betsSeen[ns.state.code]
  local w = seen and seen[wk]
  return w and Valid(w[m.guid], wk) or nil
end

-- remember the bets we see, so a week can be counted even after people bet again
local function Remember(m)
  if not (ns.db and ns.state and m and m.guid) then return end
  ns.db.betsSeen = type(ns.db.betsSeen) == "table" and ns.db.betsSeen or {}
  local all = ns.db.betsSeen[ns.state.code] or {}
  ns.db.betsSeen[ns.state.code] = all
  for _, v in ipairs({ m.vt, m.vp }) do
    if type(v) == "table" and v.wk then
      all[v.wk] = all[v.wk] or {}
      all[v.wk][m.guid] = v
    end
  end
  for wk in pairs(all) do if (Week() or 0) - wk > 3 then all[wk] = nil end end
end

local function StakeOf(v, key) return v and v[key] and (v["s" .. key] or 0) or 0 end

----------------------------------------------------------------------
-- Li scontrini: every piotta in and out, as lines { at, k (what), o (with whom), w (week), s (put in), g (taken,
-- nil while it's still open) }, newest first; mine from the book, the friends' from their records (lg)
----------------------------------------------------------------------
function TB.Ledger()
  local b = Book()
  local rec = ns.MyRecord and ns.MyRecord()
  local out = {}
  if not (b and rec) then return out end
  local start = ns.state.settings and ns.state.settings.start or 0
  out[#out + 1] = { at = start, k = "st", g = TB.START }
  if TB.Testing() then out[#out + 1] = { at = start, k = "tp", g = TB.TEST_PIOTTE } end
  local hours = TB.GroupPiotte(rec)
  if hours > 0 then out[#out + 1] = { at = rec.up or U.Now(), k = "gp", g = hours } end
  local quests = TB.QuestPiotte(rec)
  if quests > 0 then out[#out + 1] = { at = rec.up or U.Now(), k = "qt", g = quests } end
  local catch = TB.CatchPiotte(rec)
  if catch > 0 then out[#out + 1] = { at = rec.up or U.Now(), k = "cu", g = catch } end
  local wk = Week() or 1
  local stakesClosed = 0
  for w, e in pairs(b.weeks) do
    local at = TB.WeekStart(w) + M.WEEK
    if (e.t or 0) > 0 then out[#out + 1] = { at = at, k = "tb", w = w, g = e.t } end
    if (e.s or 0) > 0 or (e.w or 0) > 0 then out[#out + 1] = { at = at, k = "sc", w = w, s = e.s or 0, g = e.w or 0 } end
    stakesClosed = stakesClosed + (e.s or 0)
  end
  local now = TB.Score(rec, wk)
  if now and now.points > 0 and not b.weeks[wk] then out[#out + 1] = { at = U.Now(), k = "tb", w = wk, g = now.points, open = 1 } end
  for w, st in pairs(b.stakes or {}) do if st > 0 then out[#out + 1] = { at = TB.WeekStart(w), k = "sc", w = w, s = st } end end
  local sfo = type(b.sfo) == "table" and b.sfo or {}
  for _, x in ipairs(sfo) do out[#out + 1] = { at = x.at, k = "fo", o = x.o, s = TB.SFOTTO, g = 0 } end
  local fcPaid = 0
  for _, x in ipairs(type(b.fc) == "table" and b.fc or {}) do
    out[#out + 1] = { at = x.at, k = "fc", o = x.o, s = x.p or 0, g = 0 }
    fcPaid = fcPaid + (x.p or 0)
  end
  local ppPaid = 0
  for _, x in ipairs(type(b.pp) == "table" and b.pp or {}) do
    out[#out + 1] = { at = x.at, k = "pa", o = x.o, s = x.n or 0, g = 0 }
    ppPaid = ppPaid + (x.n or 0)
  end
  for _, x in ipairs(type(b.got) == "table" and b.got or {}) do if not x.pre then out[#out + 1] = { at = x.at, k = "pr", o = x.o, g = x.n or 0 } end end
  if (b.gotOld or 0) > 0 then out[#out + 1] = { at = start, k = "pr", g = b.gotOld } end
  for _, x in ipairs(type(b.cd) == "table" and b.cd or {}) do if not x.pre then out[#out + 1] = { at = x.at, k = "cd", o = x.o, g = x.n or 0 } end end
  local liPaid = 0
  for _, x in ipairs(type(b.li) == "table" and b.li or {}) do
    out[#out + 1] = { at = x.at, k = "li", w = x.cap, s = x.p or 0, g = 0 }
    liPaid = liPaid + (x.p or 0)
  end
  -- li sfizi (Sfizi.lua): the jukebox, er cartellone, er paparazzo, er padrone, li squilli; one that lost the place
  -- came back
  local szPaid = 0
  for _, x in ipairs(type(b.sz) == "table" and b.sz or {}) do
    out[#out + 1] = { at = x.at, k = x.k, o = x.o, s = x.p or 0, g = x.back and (x.p or 0) or 0 }
    if not x.back then szPaid = szPaid + (x.p or 0) end
  end
  -- Er Paolo hung up on (Cellulare.lua)
  local phPaid = 0
  for _, x in ipairs(type(b.ph) == "table" and b.ph or {}) do
    out[#out + 1] = { at = x.at, k = "ph", s = x.p or 0, g = 0 }
    phPaid = phPaid + (x.p or 0)
  end
  local rest = (b.spent or 0) - stakesClosed - TB.SFOTTO * #sfo - fcPaid - ppPaid - liPaid - szPaid - phPaid
  if rest > 0 then out[#out + 1] = { at = start, k = "fo", s = rest, g = 0 } end
  if ns.Sfide then for _, x in ipairs(ns.Sfide.Ledger()) do out[#out + 1] = x end end
  if TB.Testing() then
    local t = TB.TestVotes()
    if t and t.wk == wk then
      local sum = 0
      for _, q in ipairs(TB.QUESTIONS) do sum = sum + StakeOf(t, q.key) end
      if sum > 0 then out[#out + 1] = { at = U.Now(), k = "sc", w = wk, s = sum, open = 1 } end
    end
  end
  -- newest first; lines of the same moment always in the same order (the shared ones don't change for nothing)
  table.sort(out, function(x, y)
    if (x.at or 0) ~= (y.at or 0) then return (x.at or 0) > (y.at or 0) end
    if x.k ~= y.k then return tostring(x.k) < tostring(y.k) end
    if (x.w or 0) ~= (y.w or 0) then return (x.w or 0) > (y.w or 0) end
    return tostring(x.o or "") < tostring(y.o or "")
  end)
  return out
end

-- a friend's lines (the last ones he shared), or mine
function TB.LedgerOf(m)
  if not m or m.guid == ns.recordGuid then return TB.Ledger() end
  local out = {}
  for _, x in ipairs(m.lg or {}) do out[#out + 1] = x end
  return out
end

local function Who(guid)
  local m = guid and ns.state and ns.state.members[guid]
  if not m then for _, x in ipairs(UI.Members()) do if x.guid == guid then m = x end end end
  return m and U.Short(m.name) or "?"
end
TB.Who = Who
-- what a line is, in words
function TB.LedgerText(x)
  local k = x.k
  if k == "st" then return "Le piotte de partenza" end
  if k == "tp" then return "Le piotte de prova" end
  if k == "gp" then return "Paghetta pe' giocà assieme" end
  if k == "qt" then return "Quest consegnate assieme" end
  if k == "cu" then return "Pe' recuperà (stavi indietro)" end
  if k == "tb" then return "Tombola, settimana " .. tostring(x.w or "?") .. (x.open and " (finora)" or "") end
  if k == "sc" then return "Schedina, settimana " .. tostring(x.w or "?") end
  if k == "fo" then return x.o and ("Sfottò a " .. Who(x.o)) or "Sfottò" end
  if k == "fc" then return "Faccione a " .. Who(x.o) end
  if k == "pa" then return "Passate a " .. Who(x.o) end
  if k == "cd" then return "Corona difesa da " .. Who(x.o) end
  if k == "li" then return "Linguaccia der Giampaolo levata" .. (x.w and (" (cap " .. tostring(x.w) .. ")") or "") end
  if k == "ph" then return "Attaccato in faccia a Er Paolo" end
  if k == "sq" then return "Squillo a " .. Who(x.o) end
  if k == "jb" or k == "cb" or k == "pz" or k == "pd" then
    local back = (x.g or 0) > 0 and (x.g or 0) >= (x.s or 0) and ", ridate: er posto era già preso" or ""
    if k == "jb" then return "Er jukebox: " .. (ns.Sfizi and ns.Sfizi.SongName(x.o) or "'na canzone") .. back end
    if k == "cb" then return "Er cartellone" .. back end
    if k == "pd" then return "Er padrone" .. back end
    return "Er paparazzo su " .. Who(x.o) .. back
  end
  if k == "pr" then return x.o and ("Passate da " .. Who(x.o)) or "Passate da l'amici (le più vecchie)" end
  if k == "sf" then return "Sfida co' " .. Who(x.o) end
  if k == "tj" then return "Taja su " .. Who(x.o) end
  if k == "tjw" then return "Taja presa su " .. Who(x.o) end
  if k == "gu" then return "Gufata su " .. Who(x.o) end
  if k == "gut" then return "Gufata de " .. Who(x.o) .. " su de te" end
  if k == "sb" then return "Ar Colosseo, su " .. Who(x.o) end
  if k == "ev" then return "Caciara, puntata su " .. Who(x.o) end
  return "?"
end

-- the last lines, short, for my record (so the friends can read my scontrini)
-- the last lines everyone can read in my scontrini (and check against what I say I have). The running totals (hours
-- together, quests, catching up) and this week's tombola so far carry a fixed time: they go out again only when
-- their piotte change, not every time my record does
TB.SHARED_LINES = 40
local RUNNING = { gp = true, qt = true, cu = true }
local function Shared()
  local out = {}
  local wk = Week()
  for i, x in ipairs(TB.Ledger()) do
    if i > TB.SHARED_LINES then break end
    local at = math.floor(x.at or 0)
    if RUNNING[x.k] then at = 0 elseif x.open and x.k == "tb" and wk then at = math.floor(TB.WeekStart(wk)) end
    out[i] = { at = at, k = x.k, o = x.o, w = x.w, s = x.s, g = x.g, open = x.open }
  end
  return out
end
local function Sig(list)
  local t = {}
  for _, x in ipairs(list or {}) do t[#t + 1] = table.concat({ x.at or 0, x.k or "", x.o or "", x.w or "", x.s or "", x.g or "-" }, ",") end
  return table.concat(t, ";")
end

-- a piotta for every hour played with the patto (Tracker: more for every friend right next to me)
TB.GROUP_HOUR = 3600
function TB.GroupPiotte(rec)
  local gp = rec and rec.stats and rec.stats.t and rec.stats.t.gp or 0
  return math.floor(gp / TB.GROUP_HOUR)
end
-- the quests turned in together with friends next to me: the piotte as they were paid ("qp": 3 in two, 6 in three,
-- 9 in four, 10 in five), plus the ones from before, when each paid 10 ("qt", how many: they stay)
TB.QUEST_PIOTTE = 10
function TB.QuestPiotte(rec)
  local t = rec and rec.stats and rec.stats.t or {}
  return math.floor(t.qt or 0) * TB.QUEST_PIOTTE + math.floor(t.qp or 0)
end

----------------------------------------------------------------------
-- Passà le piotte: to a friend of the patto, once a day, 1 to 50; one can get at most 100 a day from everybody.
-- Not between two characters of one player, not from who's catching up (those are his), not before 5 hours
-- played with the patto (a character made just to pass). The one who passes pays them at once (the book); the
-- record says to whom ("pp", the last 30 days), and the one who gets them takes them once, by its id, into his
-- book. Both have it in li scontrini.
----------------------------------------------------------------------
TB.PASS_MAX = 50
TB.PASS_IN_DAY = 100
TB.PASS_HOURS = 5
TB.PASS_KEEP = 30 * 86400
local function DayOf(t)
  local r = U.RomeParts(t or U.Now())
  return string.format("%d-%02d-%02d", r.year, r.month, r.day)
end
-- what came in, in my book
function TB.Received(b)
  b = b or Book()
  local n = b and (b.gotOld or 0) or 0
  for _, x in ipairs(b and type(b.got) == "table" and b.got or {}) do if not x.pre then n = n + (x.n or 0) end end
  return n
end
-- what reached guid today, from everybody (as far as the records already say)
local function PassedTo(guid, day)
  local n = 0
  for g, r in pairs(ns.state and ns.state.members or {}) do
    for _, x in ipairs(type(r.pp) == "table" and r.pp or {}) do
      if x.to == guid and DayOf(x.at) == day then n = n + (x.n or 0) end
    end
  end
  return n
end
function TB.CanPass(guid)
  if not ns.state or ns.alt then return false, "Da 'n alt nun se passa gnente." end
  if TB.Testing() then return false, "In prova nun se passa gnente." end
  if not guid or guid == ns.recordGuid or TB.Mine(guid) then return false, "A te stesso, o a 'n alt tuo, no." end
  if not ns.state.members[guid] then return false, "Nun sta ner patto." end
  local rec = ns.MyRecord and ns.MyRecord()
  local played = rec and rec.stats and rec.stats.t and rec.stats.t.pt or 0
  if played < TB.PASS_HOURS * 3600 then return false, "Prima giocace " .. TB.PASS_HOURS .. " ore cor patto." end
  if ns.T and ns.T.Behind and ns.T.Behind() then return false, "Chi recupera nun passa piotte: quelle so' pe' te." end
  local b = Book()
  local today = DayOf()
  for _, x in ipairs(b and type(b.pp) == "table" and b.pp or {}) do
    if DayOf(x.at) == today then return false, "Oggi l'hai già fatto: se ripassa domani." end
  end
  return true
end
function TB.Pass(guid, n)
  local ok, why = TB.CanPass(guid)
  if not ok then return false, why end
  n = math.floor(tonumber(n) or 0)
  if n < 1 or n > TB.PASS_MAX then return false, "Da 1 a " .. TB.PASS_MAX .. " piotte." end
  if n > TB.Balance() then return false, "Nun c'hai abbastanza piotte." end
  local today = DayOf()
  local already = PassedTo(guid, today)
  if already + n > TB.PASS_IN_DAY then
    return false, "Oggi a " .. Who(guid) .. " je ne so' già arrivate " .. already .. ": ar massimo " .. TB.PASS_IN_DAY .. " ar giorno."
  end
  local now = U.Now()
  local id = tostring(ns.recordGuid):sub(-8) .. ":" .. now .. ":" .. math.random(100, 999)
  local b = Book()
  b.spent = b.spent + n
  b.pp = type(b.pp) == "table" and b.pp or {}
  table.insert(b.pp, 1, { at = now, o = guid, n = n })
  while #b.pp > 60 do table.remove(b.pp) end
  -- what the record says, for the friend and for everybody's scontrini: the last 30 days
  local rec = ns.MyRecord()
  local keep = { { id = id, to = guid, n = n, at = now } }
  for _, x in ipairs(type(rec.pp) == "table" and rec.pp or {}) do
    if #keep < 30 and now - (x.at or 0) <= TB.PASS_KEEP then keep[#keep + 1] = x end
  end
  P.UpdateSelf(ns.state, ns.recordGuid, { pp = keep }, "pass")
  U.Log("Tombola", "piotte passate", n, "a", Who(guid))
  TB.Update()
  return true, n
end
-- the ones passed to me that I haven't taken yet: into the book, once each. A new book (a new PC) only marks the
-- ones already there: the piotte my record carries over have them already
local function TakePassed(b, quiet)
  b.got = type(b.got) == "table" and b.got or {}
  local have = {}
  for _, x in ipairs(b.got) do have[x.id] = true end
  local me = ns.recordGuid
  local all = ns.state.members
  local took = false
  for g, r in pairs(all) do
    if g ~= me and not TB.SameAccount(r, all[me]) then
      for _, x in ipairs(type(r.pp) == "table" and r.pp or {}) do
        if x.to == me and x.id and not have[x.id] and (x.n or 0) >= 1 and x.n <= TB.PASS_MAX then
          have[x.id] = true
          -- (passed before I came into the patto on this PC, the game reinstalled: the piotte of my record have it)
          local before = quiet or (x.at or 4e9) < (ns.state.joinedAt or 0)
          table.insert(b.got, 1, { id = x.id, at = x.at or U.Now(), o = g, n = math.floor(x.n), pre = before or nil })
          took = true
          if not before and ns.News then ns.News.Add(U.Short(r.name) .. " t'ha passato |cffffffff" .. TB.Piotte(math.floor(x.n)) .. "|r.") end
        end
      end
    end
  end
  -- (the old ones: kept as a sum; the records only say the last 30 days)
  local now = U.Now()
  while #b.got > 200 or (#b.got > 0 and now - (b.got[#b.got].at or 0) > 60 * 86400) do
    local x = table.remove(b.got)
    if not x.pre then b.gotOld = (b.gotOld or 0) + (x.n or 0) end
  end
  return took
end
TB.TakePassed = TakePassed

-- the crown of the gogna defended (Sfide works out the defences from the gogne): 100 each, into my book once (a new
-- book only marks the ones already there: the piotte my record carries have them)
function TB.CrownPiotte(b)
  b = b or Book()
  local n = 0
  for _, x in ipairs(b and type(b.cd) == "table" and b.cd or {}) do if not x.pre then n = n + (x.n or 0) end end
  return n + (b and b.cdOld or 0)
end
local function TakeCrown(b, quiet)
  if not (ns.Sfide and ns.Sfide.CrownPaid) then return end
  b.cd = type(b.cd) == "table" and b.cd or {}
  local have = {}
  for _, x in ipairs(b.cd) do have[x.id] = true end
  for _, d in ipairs(ns.Sfide.CrownPaid() or {}) do
    if d.g == ns.recordGuid and not have[d.id] then
      have[d.id] = true
      local before = quiet or (d.at or 4e9) < (ns.state.joinedAt or 0)
      table.insert(b.cd, 1, { id = d.id, at = d.at, o = d.by, n = ns.Sfide.CROWN_PAY or 100, pre = before or nil })
    end
  end
  while #b.cd > 100 do
    local x = table.remove(b.cd)
    if not x.pre then b.cdOld = (b.cdOld or 0) + (x.n or 0) end
  end
end

-- the piotte for catching up, who's behind (Tracker: "cu")
function TB.CatchPiotte(rec)
  local t = rec and rec.stats and rec.stats.t or {}
  return math.floor(t.cu or 0)
end

-- my balance: start + an hour in a group, a piotta + every week's tombola and winnings - every stake - what I spent
function TB.Balance()
  local b = Book()
  local rec = ns.MyRecord and ns.MyRecord()
  if not (b and rec) then return TB.START end
  local wk = Week() or 0
  local total = TB.START - b.spent + TB.GroupPiotte(rec) + TB.QuestPiotte(rec) + TB.CatchPiotte(rec) + TB.Received(b) + TB.CrownPiotte(b) + (TB.Testing() and TB.TEST_PIOTTE or 0) + (b.carry or 0)
  for w, e in pairs(b.weeks) do if w < wk then total = total + (e.t or 0) + (e.w or 0) end end
  local now = TB.Score(rec, wk)
  total = total + (now and now.points or 0)
  -- stakes are paid when placed (this week's and the open ones)
  for w, s in pairs(b.stakes or {}) do total = total - s end
  -- le sfide and le taje (Sfide.lua)
  if ns.Sfide then total = total + ns.Sfide.Delta() end
  if TB.Testing() then
    local t = TB.TestVotes()
    if t and t.wk == wk then for _, q in ipairs(TB.QUESTIONS) do total = total - StakeOf(t, q.key) end end
  end
  return math.max(0, total)
end

-- me or one of my own characters (an alt that joined, or my main seen from the alt): never a bet, a taja or a
-- gufata on them, nobody plays on himself
-- two records of the same player (one lists the other among his characters)
function TB.SameAccount(a, b)
  if not (a and b) then return false end
  if a == b then return true end
  -- the whole name without the realm: on Forever many share the first name ("Er Nia", "Er Matto")
  local function short(n) return U.Short(tostring(n or "")) end
  for _, x in ipairs(a.alts or {}) do if short(x.name) == short(b.name) then return true end end
  for _, x in ipairs(b.alts or {}) do if short(x.name) == short(a.name) then return true end end
  return false
end
function TB.Mine(guid)
  if not guid then return false end
  if guid == ns.recordGuid then return true end
  local all = ns.state and ns.state.members or {}
  return TB.SameAccount(all[ns.recordGuid], all[guid])
end

-- what a member did for a question of a week. The duels (dv): the duels he won by knockout against the patto, at
-- most three from the same one; not against who played him on that question at the schedina, nor their other
-- characters, nor his own: losing on purpose to the one you played pays nothing
-- who played whom on a question: { [picked] = { [bettor guid] = record } }, worked out once a second
local backers = { key = nil, by = nil }
local function Backers(wk, qkey)
  local key = wk .. ":" .. qkey .. ":" .. math.floor(U.Now())
  if backers.key == key then return backers.by end
  local by = {}
  for g, r in pairs(ns.state and ns.state.members or {}) do
    local v = TB.VotesOf(r.guid and r or setmetatable({ guid = g }, { __index = r }), wk)
    local pick = v and v[qkey]
    if pick then
      by[pick] = by[pick] or {}
      by[pick][g] = r
    end
  end
  backers.key, backers.by = key, by
  return by
end
function TB.QValue(m, wk, q)
  if not (q and q.stat == "dv" and m) then return Value(Weekly(m, wk), q and q.stat or "") end
  local all = ns.state and ns.state.members or {}
  local set = Backers(wk, q.key)[m.guid] or {}
  local seen, n = {}, 0
  for _, x in ipairs(type(m.dv) == "table" and m.dv or {}) do
    local o = all[x.o]
    if x.wk == wk and o and not seen[x.o] and x.o ~= m.guid and not set[x.o] and not TB.SameAccount(o, m) then
      seen[x.o] = true
      local ok = true
      for _, b in pairs(set) do if TB.SameAccount(b, o) then ok = false break end end
      if ok then n = n + math.min(ns.T and ns.T.DUEL_PER or 3, x.n or 1) end
    end
  end
  return n
end

-- the schedine won and played (questions): mine from the book, theirs as shared
-- and the return on them, in %: (won - staked) / staked over the closed weeks; nil before the first one
local function Staked(b)
  local s, w = 0, 0
  for _, e in pairs(b and b.weeks or {}) do s, w = s + (e.s or 0), w + (e.w or 0) end
  return s, w
end
local function Roi(s, w) if (s or 0) <= 0 then return nil end return math.floor((w - s) * 100 / s + 0.5) end
function TB.SchedineOf(m)
  if m.guid == ns.recordGuid then
    local b = Book()
    local s, w = Staked(b)
    return b and b.right or 0, b and b.played or 0, Roi(s, w)
  end
  local p = m.pts or {}
  return p.r or 0, p.n or 0, Roi(p.ps, p.pw or 0)
end

-- anybody's balance: theirs as shared, mine live
function TB.TotalOf(m)
  if m.guid == ns.recordGuid then return TB.Balance() end
  return m.pts and m.pts.t or TB.START
end

----------------------------------------------------------------------
-- La Schedina
----------------------------------------------------------------------
-- the schedina is open the whole week (and before the start, for week 1); the later you play, the more the odds
-- already know who's ahead
function TB.CanVote()
  local wk = Week()
  if TB.Testing() then return true, wk end
  if not wk or ns.alt then return false end
  return U.Now() < TB.Closes(wk), wk
end

-- la schedina is open from the reset to Saturday night (the first Sunday 00:00, Italian time): Sunday, Monday and
-- Tuesday are still to be played after it, and it's paid at the next reset
function TB.Closes(wk)
  local start = TB.WeekStart(wk)
  local p = U.RomeParts(start)
  local days = (7 - (p.wday or 0)) % 7
  if days == 0 then days = 7 end
  return start + days * 86400
end

-- pick (guid) and/or stake (any whole number of piotte) for a question; the stake is paid now, a change refunds the old one
function TB.Bet(qkey, guid, stake)
  local ok, wk = TB.CanVote()
  if not ok then return false, "Le giocate so' chiuse." end
  local rec = ns.MyRecord()
  if not rec then return false end
  local cur = TB.VotesOf(rec, wk) or { wk = wk }
  local new = { wk = wk }
  for _, q in ipairs(TB.QUESTIONS) do new[q.key], new["s" .. q.key], new["q" .. q.key], new["t" .. q.key] = cur[q.key], cur["s" .. q.key], cur["q" .. q.key], cur["t" .. q.key] end
  -- a giocata is final: no changing it later when the week tells who's ahead
  if (cur["s" .. qkey] or 0) > 0 and cur[qkey] then return false, "La giocata è fatta: nun se cambia più." end
  if guid and TB.Mine(guid) then return false, "Su te stesso (o su 'n alt tuo) nun se gioca." end
  if guid then new[qkey] = guid end
  if not new[qkey] then return false, "Prima scegli su chi giocà." end
  local old = new["s" .. qkey] or 0
  if stake ~= nil then
    stake = tonumber(stake)
    if not stake or stake < 1 then return false, "Scrivi quante piotte ce metti (armeno 1)." end
    stake = math.floor(stake)
  end
  stake = stake or (old > 0 and old or math.min(5, TB.Balance() + old))
  local available = TB.Balance() + old
  if stake < 1 then return false, "Nun c'hai manco 'na piotta." end
  if stake > TB.MAX_STAKE then return false, "Ar massimo " .. TB.MAX_STAKE .. " piotte pe' domanda." end
  if stake > available then return false, "Nun c'hai abbastanza piotte (" .. available .. ")." end
  new["s" .. qkey] = stake
  new["t" .. qkey] = U.Now()
  -- the odds of this moment are yours (counted without your own old bet)
  local odds = TB.Odds(wk, UI.Members(), qkey, ns.recordGuid)
  new["q" .. qkey] = odds[new[qkey]] and odds[new[qkey]].q or 10
  if TB.Testing() then
    new.code = ns.state.code
    ns.db.testVotes = new
    ns.Fire("Refresh")
    return true
  end
  local b = Book()
  b.stakes = b.stakes or {}
  local sum = 0
  for _, q in ipairs(TB.QUESTIONS) do sum = sum + StakeOf(new, q.key) end
  b.stakes[wk] = sum
  local fields = { vt = new }
  if rec.vt and rec.vt.wk and rec.vt.wk < wk then fields.vp = rec.vt end
  P.UpdateSelf(ns.state, ns.recordGuid, fields, "vote")
  TB.Update()
  return true
end
TB.Vote = function(qkey, guid) return TB.Bet(qkey, guid) end

-- who won each question in a week (ties all win; nobody if the best is zero)
function TB.Winners(wk, list)
  local out = {}
  for _, q in ipairs(TB.Questions(wk)) do
    local best = 0
    local val = {}
    for _, m in ipairs(list) do val[m.guid] = TB.QValue(m, wk, q) best = math.max(best, val[m.guid]) end
    out[q.key] = {}
    if best > 0 then
      for _, m in ipairs(list) do if val[m.guid] == best then out[q.key][m.guid] = true end end
    end
  end
  return out
end

-- what a member usually does on a question, before the week shows anything: his last week and his weekly average
-- since the start (the records keep two weeks; the totals the whole road), half and half
function TB.Usual(m, wk, q)
  if not (m and q and q.stat and wk) then return 0 end
  local last = wk > 1 and Value(Weekly(m, wk - 1), q.stat) or 0
  local total
  if q.stat == "ding" then total = math.max(0, (tonumber(m.lv) or 1) - 1)
  else total = Value(type(m.stats) == "table" and type(m.stats.t) == "table" and m.stats.t or {}, q.stat) end
  local weeks = math.max(1, wk - 1)
  if wk <= 1 then return total > 0 and total or 0 end
  return 0.5 * last + 0.5 * total / weeks
end

-- the odds of a question: for every member, what a piotta on them pays (x10, an integer), with the piotte already
-- on them and how many played them. The patto's bets weigh as much as the house once there are HOUSE piotte down.
-- The house's part: at the reset what each one usually does (TB.Usual: who makes the most gold every week opens as
-- the favourite), and as the week goes, more and more what each did this week and last; by the close of the bets
-- only that. Who never does it opens at the top odds. The numbers count squared: the odds are of being the first,
-- and who does twice as much as the others is first far more than twice as often.
local HOUSE, EDGE, MINQ, MAXQ, SHARP = 30, 0.85, 11, 100, 2
TB.ODDS = { HOUSE = HOUSE, EDGE = EDGE, MINQ = MINQ, MAXQ = MAXQ, SHARP = SHARP }
function TB.Odds(wk, list, qkey, without)
  local q = QuestionOf(wk, qkey) or { stat = "" } -- a slot the week hasn't got: even odds
  local form, sumForm, staked, count, total = {}, 0, {}, {}, 0
  local usual, sumUsual = {}, 0
  for _, m in ipairs(list) do
    local f = (1 + TB.QValue(m, wk, q) + (wk and wk > 1 and Value(Weekly(m, wk - 1), q.stat) or 0)) ^ SHARP
    form[m.guid] = f
    sumForm = sumForm + f
    usual[m.guid] = q.stat ~= "" and TB.Usual(m, wk, q) ^ SHARP or 0
    sumUsual = sumUsual + usual[m.guid]
    local v = m.guid ~= without and TB.VotesOf(m, wk)
    local g = v and v[qkey]
    if g then
      local st = StakeOf(v, qkey)
      staked[g] = (staked[g] or 0) + st
      count[g] = (count[g] or 0) + 1
      total = total + st
    end
  end
  -- everyone keeps a little chance: a tenth of the average (even odds when nobody has done it yet)
  local n = math.max(1, #list)
  local floorU = sumUsual > 0 and 0.1 * sumUsual / n or 1
  local sumPrior = sumUsual + floorU * n
  -- how far the week is to the close of the bets
  local wkStart = wk and TB.WeekStart(wk)
  local weight = 1
  if wkStart then
    local span = math.max(1, TB.Closes(wk) - wkStart)
    weight = math.max(0, math.min(1, (U.Now() - wkStart) / span))
  end
  local out = {}
  for _, m in ipairs(list) do
    local prior = (usual[m.guid] + floorU) / sumPrior
    local share = weight * form[m.guid] / sumForm + (1 - weight) * prior
    local p = ((staked[m.guid] or 0) + HOUSE * share) / (total + HOUSE)
    local x10 = math.floor(10 * EDGE / p + 0.5)
    out[m.guid] = { q = math.max(MINQ, math.min(MAXQ, x10)), staked = staked[m.guid] or 0, n = count[m.guid] or 0 }
  end
  return out, total
end

-- "2,5"
function TB.Quota(x10) return (string.format("%.1f", (x10 or 10) / 10):gsub("%.", ",")) end

-- what a week paid me: per question the payout at my odds (stakes back when nobody did anything)
function TB.Payout(wk, list, myVotes)
  local win = TB.Winners(wk, list)
  local total, right, lines = 0, 0, {}
  myVotes = myVotes or {}
  for _, q in ipairs(TB.Questions(wk)) do
    local mine = StakeOf(myVotes, q.key)
    local pick = myVotes[q.key]
    local nobody = next(win[q.key]) == nil
    local x10 = myVotes["q" .. q.key]
    if pick and not x10 then local o = TB.Odds(wk, list, q.key) x10 = o[pick] and o[pick].q or 10 end
    local got = 0
    if mine > 0 then
      if nobody then got = mine
      elseif win[q.key][pick] then
        got = math.floor(mine * x10 / 10)
        right = right + 1
      end
    end
    total = total + got
    lines[#lines + 1] = { q = q, got = got, mine = mine, nobody = nobody, winners = win[q.key], quota = x10 }
  end
  return total, right, lines
end

----------------------------------------------------------------------
-- closing the weeks
----------------------------------------------------------------------
-- everything the closing window shows for one week
local function Result(wk, rec, list, mine, sc, test)
  local byGuid = {}
  for _, m in ipairs(list) do byGuid[m.guid] = m end
  local function Name(g) return byGuid[g] and U.Short(byGuid[g].name) or "?" end
  local won, right, details = TB.Payout(wk, list, mine or {})
  local bets = {}
  for _, d in ipairs(details) do
    local names = {}
    for g in pairs(d.winners) do names[#names + 1] = Name(g) end
    table.sort(names)
    local pick = mine and mine[d.q.key]
    bets[#bets + 1] = { text = d.q.text, winners = names, pick = pick and Name(pick) or nil, stake = d.mine, got = d.got,
      nobody = d.nobody, quota = d.quota, right = pick ~= nil and d.winners[pick] or false }
  end
  sc = sc or { points = 0, cells = 0, lines = 0 }
  return { wk = wk, test = test, tomb = sc, bets = bets, won = won, right = right, total = sc.points + won, played = mine ~= nil }
end
TB.Result = Result

local Update
-- one at a time: what it calls (the sfide paying back) can ask for it again before it's done
local updating = false
function TB.Update()
  if updating then return end
  updating = true
  local ok, err = pcall(Update)
  updating = false
  if not ok then error(err, 0) end
end
Update = function()
  if not ns.state or ns.alt or not P.HasSettings(ns.state) then return end
  for _, m in pairs(ns.state.members) do Remember(m) end
  if TB.Testing() then return end
  local rec = ns.MyRecord()
  -- a question the capo changed after I played on it: the giocata is void, the stake comes back now
  local bw = Week()
  if rec and rec.vt and rec.vt.wk == bw then
    local valid = Valid(rec.vt, bw)
    if valid ~= rec.vt then
      local back = 0
      for _, q in ipairs(TB.QUESTIONS) do if rec.vt[q.key] and not valid[q.key] then back = back + (rec.vt["s" .. q.key] or 0) end end
      local bk = Book()
      bk.stakes = bk.stakes or {}
      local sum = 0
      for _, q in ipairs(TB.QUESTIONS) do sum = sum + StakeOf(valid, q.key) end
      bk.stakes[bw] = sum
      P.UpdateSelf(ns.state, ns.recordGuid, { vt = valid }, "vote")
      if ns.News and back > 0 then ns.News.Add("Er capo ha cambiato 'na domanda de la schedina: te so' tornate |cffffffff" .. TB.Piotte(back) .. "|r.") end
    end
  end
  -- piotte passed to me (a new book takes them quietly: the piotte the record carries already have them)
  do
    local bk = Book()
    if bk then TakePassed(bk, bk.new) TakeCrown(bk, bk.new) end
  end
  -- a new book on this PC: if my record came back from the friends (a new computer, the WTF folder lost) it
  -- knows my piotte; wait until the patto's records are all in (a minute and a half), then carry them over
  local nb = Book()
  if nb and nb.new then
    if TB.Testing() then nb.new = nil
    elseif not rec or rec.fresh or (GetTime and ns.C and ns.C.startedAt and GetTime() - ns.C.startedAt < 90) then return end
  end
  local wk = RealWeek()
  if not (rec and wk and wk >= 1) then return end
  local b = Book()
  local list = UI.Members()
  if b.closed == nil then b.closed = math.max(0, wk - 2) end
  local closed = {}
  -- just come in: the friends' last numbers of the week are still arriving (a minute and a half): closed on the copies
  -- of before, a bet would be settled wrong, once and for all. The next look closes it
  -- (the same for who is on when the week turns: the slow counters go out within a minute)
  local early = not TB.Testing() and ((GetTime and ns.C and ns.C.startedAt and GetTime() - ns.C.startedAt < 90)
    or U.Now() - TB.WeekStart(wk) < 180) or false
  for prev = b.closed + 1, early and 0 or wk - 1 do
    if not b.weeks[prev] then
      local sc = TB.Score(rec, prev)
      local mine = TB.VotesOf(rec, prev)
      local res = Result(prev, rec, list, mine, sc, false)
      local won, right = mine and res.won or 0, mine and res.right or 0
      b.weeks[prev] = { t = sc and sc.points or 0, w = won }
      if b.stakes and b.stakes[prev] then b.weeks[prev].s = b.stakes[prev] b.spent = b.spent + b.stakes[prev] b.stakes[prev] = nil end
      b.right = b.right + right
      -- the schedine played (one per question with a stake), for the won/played count in Li ricchi
      if mine then for _, q in ipairs(TB.Questions(prev)) do if (mine["s" .. q.key] or 0) > 0 and mine[q.key] then b.played = (b.played or 0) + 1 end end end
      if res.total > 0 or mine then closed[#closed + 1] = res end
    end
  end
  if not early then b.closed = math.max(b.closed, wk - 1) end
  local bal = TB.Balance()
  if b.new then
    b.new = nil
    if type(rec.pts) == "table" and type(rec.pts.t) == "number" then
      local had = rec.pts.t
      -- the sfide, taje and gufate already paid come back in the new book first; the rest is the carry
      b.carry = 0
      if ns.Sfide and ns.Sfide.Update then pcall(ns.Sfide.Update) end
      b.carry = had - TB.Balance()
      bal = TB.Balance()
      U.Log("Tombola", "PC novo: piotte riprese da la scheda", had, "riporto", b.carry)
    end
  end
  local now = TB.Score(rec, wk)
  local cur = rec.pts or {}
  local lg = Shared()
  local ps, pw = Staked(b)
  if cur.t ~= bal or cur.wk ~= wk or cur.w ~= (now and now.points or 0) or cur.r ~= b.right or cur.n ~= (b.played or 0)
    or cur.ps ~= ps or cur.pw ~= pw or Sig(lg) ~= Sig(rec.lg) then
    P.UpdateSelf(ns.state, ns.recordGuid, { pts = { t = bal, w = now and now.points or 0, wk = wk, r = b.right, n = b.played or 0, ps = ps, pw = pw }, lg = lg }, "pts")
  end
  for _, res in ipairs(closed) do
    res.balance = bal
    if ns.News then
      ns.News.Add("Settimana " .. res.wk .. " chiusa: |cffffffff+" .. TB.Piotte(res.total) .. "|r (tombola " .. res.tomb.points ..
        ", Schedina " .. res.won .. ")")
    end
    ns.Fire("WeekClosed", res)
  end
end

-- test mode: close this week now and see what it gives (nothing is kept)
function TB.SimulateClose()
  local wk = Week()
  local rec = ns.MyRecord()
  if not (wk and rec) then return nil end
  local sc = TB.Score(rec, wk) or { points = 0, cells = 0, lines = 0 }
  local list = UI.Members()
  local mine = TB.VotesOf(rec, wk)
  local res = Result(wk, rec, list, mine, sc, true)
  -- the tombola is already in the balance, the stakes already out of it: what changes is the winnings
  res.balance = TB.Balance() + res.won
  local out = {}
  for _, d in ipairs(res.bets) do
    out[#out + 1] = d.text .. " " .. (#d.winners > 0 and table.concat(d.winners, ", ") or "nessuno") ..
      (d.stake > 0 and (d.got > 0 and (" +" .. d.got) or " perso") or "")
  end
  return res.total, sc, res.right, out, res.won, res
end

----------------------------------------------------------------------
-- sfottò: for 3 piotte a line on a friend's screen, written big. The lines come from his own numbers (his
-- deaths, his last words, his level against yours, his quests, his piotte...), so they hit where it hurts; a few
-- plain ones fill in when there's nothing to say. Chosen in a window from the right click menu (Sfide.lua).
----------------------------------------------------------------------
TB.SFOTTI = {
  "Ao, svejate: er cap nun aspetta.",
  "Pure 'n murloc c'ha più grinta de te.",
  "Stai fermo così tanto che te scambiano pe' 'n NPC.",
  "Gioca de più, che er patto te sta a aspettà.",
  "Er cap te guarda e ride.",
  "Te stai a fa' superà da tutti, pure da chi gioca cor gatto in braccio.",
}
local function ShortName(m) return m and U.Short(m.name) or "?" end
-- three lines for guid, the ones about him first
function TB.SfottiFor(guid)
  local list = UI.Members()
  local m, me
  for _, x in ipairs(list) do if x.guid == guid then m = x end if x.guid == ns.recordGuid then me = x end end
  if not m then return {} end
  me = me or ns.MyRecord()
  local wk = Week()
  local w, mw = TB.Weekly(m, wk), TB.Weekly(me, wk)
  local out = {}
  local function add(t) if #out < 6 then out[#out + 1] = t end end
  local g = m.rip and m.rip[1]
  if g and g.k == "cascato" then add("Cascato da 'n dirupo. La gravità 1, " .. ShortName(m) .. " 0.")
  elseif g and g.k == "affogato" then add("Affogato. Lo sai che se pò pure risalì a respirà?")
  elseif g and g.by then add("T'ha ammazzato " .. g.by .. ". Ma te pare?") end
  if g and g.w then add("Urtime parole: \"" .. g.w:sub(1, 50) .. "\". Ce credo che sei morto.") end
  if (w.dt or 0) >= 2 then add((w.dt or 0) .. " morti 'sta settimana. Ar cimitero t'hanno riservato er posto.") end
  if (w.em or 0) >= 1 then add((w.em or 0) .. " morti da scemo 'sta settimana. Sei 'n artista.") end
  if me and (me.lv or 0) > (m.lv or 0) then add("Livello " .. (m.lv or 1) .. "? Io sto ar " .. me.lv .. ". Te aspetto, eh.") end
  if (mw.q or 0) > (w.q or 0) + 5 then add((mw.q or 0) .. " quest io, " .. (w.q or 0) .. " tu. Ma che fai tutto er giorno?") end
  local h = me and me.h2h and me.h2h[m.name]
  if h and (h.w or 0) > (h.l or 0) then add("A duello te ho battuto " .. h.w .. " vorte. Nun te stanchi?") end
  if ns.Sfide and ns.Sfide.AtGogna(guid) then add("Ancora a la gogna? Te sta proprio bene.") end
  if TB.TotalOf(m) < 10 then add("C'hai " .. TB.Piotte(TB.TotalOf(m)) .. ". Manco pe' 'n supplì.") end
  -- mix the ones about him, keep three, fill with the plain ones
  for i = #out, 2, -1 do local j = math.random(i) out[i], out[j] = out[j], out[i] end
  while #out > 3 do table.remove(out) end
  local pool = {}
  for _, t in ipairs(TB.SFOTTI) do pool[#pool + 1] = t end
  while #out < 3 and #pool > 0 do out[#out + 1] = table.remove(pool, math.random(#pool)) end
  return out
end

-- sent straight to him (whispered, or through the group), urgent, and kept until he says he got it: if he's
-- offline or the whisper gets lost, it goes again as soon as he's heard from (PeerOnline) or every minute while
-- he's online; after a week it's dropped
TB.SFOTTO_KEEP = 7 * 86400
local function Outbox()
  if not (ns.db and ns.state) then return nil end
  ns.db.sfoOut = type(ns.db.sfoOut) == "table" and ns.db.sfoOut or {}
  local l = ns.db.sfoOut[ns.state.code]
  if type(l) ~= "table" then l = {} ns.db.sfoOut[ns.state.code] = l end
  local now = U.Now()
  for i = #l, 1, -1 do
    local x = l[i]
    if type(x) ~= "table" or type(x.t) ~= "string" or (type(x.x) ~= "string" and not tonumber(x.f))
      or now - (tonumber(x.at) or 0) > TB.SFOTTO_KEEP then table.remove(l, i) end
  end
  return l
end
TB.SfottoOutbox = Outbox

local function Deliver(x)
  local to = ns.C.RouteOf and ns.C.RouteOf(x.t)
  if not to then return end
  x.try = GetTime and GetTime() or 0
  ns.C.SendTo("F", { t = x.t, x = x.x, i = x.i, f = x.f, im = x.im }, to, true)
  -- an older version online never says it got it: once is all it gets (or it would see it again every minute)
  if ns.C.IsOnline(x.t) and not ns.C.AcksSfotto(x.t) then
    local l = Outbox()
    if l then for i = #l, 1, -1 do if l[i] == x then table.remove(l, i) end end end
  end
end

-- whatever is still waiting for guid (nil: for everyone online, not tried in the last minute)
function TB.SfottiPending(guid)
  local l = Outbox()
  if not l or #l == 0 then return end
  local now = GetTime and GetTime() or 0
  for _, x in ipairs({ unpack(l) }) do
    if (guid and x.t == guid) or (not guid and ns.C.IsOnline(x.t) and now - (x.try or 0) >= 60) then Deliver(x) end
  end
end

local lastSfotto = 0
function TB.Sfotti(guid, text)
  if not (ns.state and guid) or ns.alt then return false end
  if guid == ns.recordGuid then return false, "Nun te poi sfotte da solo." end
  if not ns.state.members[guid] and not TB.Testing() then return false, "Nun sta ner patto." end
  if type(text) == "number" then text = TB.SFOTTI[text] end
  text = type(text) == "string" and text:gsub("|", ""):gsub("[%c]", ""):sub(1, 140) or nil
  if not text or text == "" then return false, "Scegli che je dici." end
  local now = GetTime and GetTime() or 0
  if now - lastSfotto < 30 then return false, "Aspetta 'n attimo prima de sfotte de novo." end
  if TB.Balance() < TB.SFOTTO then return false, "Te servono " .. TB.Piotte(TB.SFOTTO) .. "." end
  lastSfotto = now
  local online = ns.C.IsOnline(guid)
  if not TB.Testing() then
    local b = Book()
    b.spent = b.spent + TB.SFOTTO
    b.sfo = type(b.sfo) == "table" and b.sfo or {}
    table.insert(b.sfo, 1, { at = U.Now(), o = guid })
    while #b.sfo > 30 do table.remove(b.sfo) end
    local l = Outbox()
    local x = { i = tostring(ns.recordGuid) .. ":" .. U.Now() .. ":" .. math.random(1000, 9999), t = guid, x = text, at = U.Now() }
    if l then l[#l + 1] = x end
    U.Log("Tombola", "sfottò a", ns.C.RouteOf(guid) or guid, online and "(collegato)" or "(nun collegato: aspetta)")
    Deliver(x)
    TB.Update()
  end
  return true, text, online
end

----------------------------------------------------------------------
-- er faccione: for 10, 20 or 30 piotte one of the patto's faces (at random) covers his screen for 10, 15 or 20
-- seconds, with Corona playing. Only his bars, the party frames and the map stay over it: it sits under the whole
-- interface and over the world. Sent and kept as a sfottò (Outbox), shown one at a time.
----------------------------------------------------------------------
TB.FACCIONE = { { s = 10, p = 10 }, { s = 15, p = 20 }, { s = 20, p = 30 } }
TB.FACCIONI = 19 -- Media\faccioni\f01.tga ... f19.tga
local lastFace = 0
local ShowFaccione
function TB.Faccione(guid, tier)
  if not (ns.state and guid) or ns.alt then return false end
  if guid == ns.recordGuid then return false, "Er faccione a te stesso, no." end
  if not ns.state.members[guid] and not TB.Testing() then return false, "Nun sta ner patto." end
  local t = TB.FACCIONE[tonumber(tier) or 0]
  if not t then return false, "Scegli quanto dura." end
  local now = GetTime and GetTime() or 0
  if now - lastFace < 30 then return false, "Aspetta 'n attimo prima de mannanne 'n artro." end
  if TB.Balance() < t.p then return false, "Te servono " .. TB.Piotte(t.p) .. "." end
  -- only to who is playing now: one sent to who's away waited for him and came up out of nowhere days later
  local online = ns.C.IsOnline(guid) or (ns.C.GuildOnline and ns.C.GuildOnline(guid)) or false
  if not online and not TB.Testing() then return false, Who(guid) .. " nun sta a giocà: er faccione se manna solo a chi è collegato." end
  lastFace = now
  local img = math.random(TB.FACCIONI)
  if TB.Testing() then
    -- test mode: on my own screen, nothing paid
    ShowFaccione("Tu (prova)", tonumber(tier), img)
    return true, t, true
  end
  local b = Book()
  b.spent = b.spent + t.p
  b.fc = type(b.fc) == "table" and b.fc or {}
  table.insert(b.fc, 1, { at = U.Now(), o = guid, p = t.p })
  while #b.fc > 30 do table.remove(b.fc) end
  local l = Outbox()
  local x = { i = tostring(ns.recordGuid) .. ":" .. U.Now() .. ":" .. math.random(1000, 9999), t = guid, f = tonumber(tier), im = img, at = U.Now() }
  if l then l[#l + 1] = x end
  U.Log("Tombola", "faccione a", ns.C.RouteOf(guid) or guid, t.s .. "s", online and "(collegato)" or "(nun collegato: aspetta)")
  Deliver(x)
  TB.Update()
  return true, t, online
end

-- er faccione in a duel: it goes back to who sent it, 30 seconds, as loud as the game goes (the master volume
-- up to full for the time, and a clip five times louder), with the reason written on it
TB.FURBO = { s = 30, loud = true }
local function Spec(tier) if tier == "furbo" then return TB.FURBO end return TB.FACCIONE[tonumber(tier) or 0] end

-- on my screen: one at a time (the next waits for the one showing)
local face
local faceQueue = {}
local function FaceNext()
  local n = table.remove(faceQueue, 1)
  if n then ShowFaccione(n[1], n[2], n[3], n[4]) end
end
local function CVar(name)
  local get = (C_CVar and C_CVar.GetCVar) or GetCVar
  if not get then return nil end
  local ok, v = pcall(get, name)
  return ok and v or nil
end
local function SetVar(name, v)
  local set = (C_CVar and C_CVar.SetCVar) or SetCVar
  if set and v ~= nil then pcall(set, name, v) end
end
function TB.VolumeBack()
  local v = ns.db and ns.db.volBack
  if type(v) ~= "table" then return end
  ns.db.volBack = nil
  SetVar("Sound_MasterVolume", v.master)
  SetVar("Sound_EnableSFX", v.sfx)
  SetVar("Sound_EnableAllSound", v.all)
end
do
  local out = CreateFrame("Frame")
  pcall(out.RegisterEvent, out, "PLAYER_LOGOUT")
  out:SetScript("OnEvent", function() pcall(TB.VolumeBack) end)
  ns.On("Login", function() pcall(TB.VolumeBack) end)
end
ShowFaccione = function(name, tier, img, caption)
  local t = Spec(tier)
  if not t or not UIParent then return end
  img = math.max(1, math.min(TB.FACCIONI, math.floor(tonumber(img) or 1)))
  if face and face:IsShown() then faceQueue[#faceQueue + 1] = { name, tier, img, caption } return end
  local media = "Interface\\AddOns\\" .. ADDON .. "\\Media\\faccioni\\"
  if not face then
    face = CreateFrame("Frame", "ErPattoFaccione", UIParent)
    -- under every window and bar of the interface, over the world (and over la linguaccia)
    face:SetFrameStrata("BACKGROUND")
    face:SetFrameLevel(2)
    face:EnableMouse(false)
    face.tex = face:CreateTexture(nil, "BACKGROUND")
    face.tex:SetAllPoints()
    face.cap = face:CreateFontString(nil, "OVERLAY")
    face.cap:SetFont("Fonts\\FRIZQT__.TTF", 26, "THICKOUTLINE")
    face.cap:SetPoint("TOP", face, "TOP", 0, -24)
    face.cap:SetJustifyH("CENTER")
    -- a quick fade in and out
    face:SetScript("OnUpdate", function(self, el)
      self.t = (self.t or 0) + (el or 0)
      local left = (self.dur or 0) - self.t
      self:SetAlpha(math.max(0, math.min(1, self.t / 0.3, left / 0.6)))
    end)
  end
  local w = UIParent.GetWidth and tonumber(UIParent:GetWidth()) or 0
  local h = UIParent.GetHeight and tonumber(UIParent:GetHeight()) or 0
  if w <= 0 then w = 1024 end
  if h <= 0 then h = 768 end
  face:SetSize(math.floor(w * 0.86), math.floor(h * 0.80))
  face:ClearAllPoints()
  face:SetPoint("CENTER", UIParent, "CENTER", 0, math.floor(h * 0.03))
  face.tex:SetTexture(media .. string.format("f%02d.tga", img))
  face.cap:SetWidth(math.floor(w * 0.80))
  if t.loud then face.cap:SetTextColor(1, 0.25, 0.25) else face.cap:SetTextColor(1, 0.82, 0) end
  face.cap:SetText(caption or (name .. " t'ha mannato er faccione!"))
  face.t, face.dur = 0, t.s
  face:SetAlpha(0)
  face:Show()
  -- loud: the game's volume up to full for the time (and the sound on), put back after
  local saved
  if t.loud then
    saved = true
    -- (kept in the saved data too: a /reload or a logout in the middle would leave it at full)
    ns.db.volBack = type(ns.db.volBack) == "table" and ns.db.volBack
      or { all = CVar("Sound_EnableAllSound"), sfx = CVar("Sound_EnableSFX"), master = CVar("Sound_MasterVolume") }
    SetVar("Sound_EnableAllSound", "1")
    SetVar("Sound_EnableSFX", "1")
    SetVar("Sound_MasterVolume", "1")
  end
  local token = {}
  face.token = token
  local function Done()
    if face.token ~= token then return end
    face.token = nil
    face:Hide()
    if face.sound and StopSound then pcall(StopSound, face.sound, 300) end
    face.sound = nil
    if saved then TB.VolumeBack() end
    FaceNext()
  end
  if C_Timer and C_Timer.After then C_Timer.After(t.s, Done) end
  face.sound = nil
  if PlaySoundFile then
    local file = t.loud and "corona30forte.ogg" or ("corona" .. t.s .. ".ogg")
    local ok, willPlay, handle = pcall(PlaySoundFile, media .. file, "Master")
    if ok and willPlay then face.sound = handle end
  end
  U.Busy((t.s or 10) + 1)
end
TB.ShowFaccione = function(...) return ShowFaccione(...) end
-- the furbetto: tried to ruin someone's duel with a faccione
function TB.Furbetto(name, img)
  ShowFaccione(name, "furbo", tonumber(img) or math.random(TB.FACCIONI),
    "FURBETTO! " .. name .. " stava a duellà e j'hai mannato er faccione pe' rovinaje er duello.\nMo' te lo becchi tu: 30 secondi, a tutto volume.")
  if ns.News then ns.News.Add("Hai provato a rovinà er duello de |cffffd100" .. name .. "|r co' 'n faccione: t'è tornato indietro.") end
end

----------------------------------------------------------------------
-- la linguaccia der Giampaolo: who goes over his cap gets the Giampaolo's tongue on the whole screen (70%
-- see-through, over the world and under the windows, clicks go through it, it stays with the interface hidden),
-- until the cap comes up to him. Or he pays 500 piotte and it goes for that cap (a higher cap he's still over
-- brings it back). Cost: a look at my level and my cap on every refresh of the window (every 20 seconds, and on a
-- change); the two halves of the photo are read only the first time it shows.
----------------------------------------------------------------------
TB.LINGUACCIA = 500
TB.LINGUA_ALPHA = 0.15
-- paid for this cap: in my book, or (a new computer, a new book) in the lines I shared
function TB.LinguacciaPaid(cap)
  local b = Book()
  for _, x in ipairs(b and type(b.li) == "table" and b.li or {}) do if x.cap == cap then return true end end
  local rec = ns.MyRecord and ns.MyRecord()
  for _, x in ipairs(rec and rec.lg or {}) do if x.k == "li" and x.w == cap then return true end end
  return false
end
-- the cap I'm over and haven't paid for, and my level (nil: no linguaccia)
-- er capo's try (/patto linguaccia): on his screen only, as if he were two levels over his cap; "paying" just ends it
TB.linguaTry = false
function TB.TryLinguaccia()
  if not (ns.IsCapo and ns.IsCapo()) then return false, "la linguaccia de prova la pò vedé solo er capo." end
  TB.linguaTry = not TB.linguaTry
  TB.RefreshLinguaccia()
  return true, TB.linguaTry
end
function TB.Linguaccia()
  if not ns.state or ns.alt or not P.HasSettings(ns.state) then return nil end
  local rec = ns.MyRecord and ns.MyRecord()
  local st = ns.MyStatus and ns.MyStatus()
  if TB.linguaTry and st then return st.cap, st.cap + 2, true end
  if not (rec and st) or st.lifted or not st.started then return nil end
  local lv = tonumber(rec.lv)
  if not lv or M.PlayerState(lv, st.cap) ~= "over" then return nil end
  if TB.LinguacciaPaid(st.cap) then return nil end
  return st.cap, lv
end
function TB.PayLinguaccia()
  local cap, _, try = TB.Linguaccia()
  if not cap then return false, "La linguaccia nun ce l'hai." end
  if try then
    TB.linguaTry = false
    TB.RefreshLinguaccia()
    return true, 0
  end
  local have = TB.Balance()
  if have < TB.LINGUACCIA then return false, "C'hai " .. TB.Piotte(have) .. ": te ne mancano " .. (TB.LINGUACCIA - have) .. "." end
  local b = Book()
  b.li = type(b.li) == "table" and b.li or {}
  table.insert(b.li, 1, { at = U.Now(), cap = cap, p = TB.LINGUACCIA })
  while #b.li > 30 do table.remove(b.li) end
  b.spent = b.spent + TB.LINGUACCIA
  TB.Update()
  TB.RefreshLinguaccia()
  ns.Fire("Refresh")
  return true, TB.LINGUACCIA
end

-- hanging up on Er Paolo (Cellulare.lua): TB.PAOLO piotte, or not enough
TB.PAOLO = 20
function TB.PayPaolo()
  if not ns.state or ns.alt then return false, "Dar principale." end
  if TB.Testing() then return true, 0 end
  local have = TB.Balance()
  if have < TB.PAOLO then return false, "Te servono " .. TB.PAOLO .. " piotte." end
  local b = Book()
  b.ph = type(b.ph) == "table" and b.ph or {}
  table.insert(b.ph, 1, { at = U.Now(), p = TB.PAOLO })
  while #b.ph > 30 do table.remove(b.ph) end
  b.spent = b.spent + TB.PAOLO
  TB.Update()
  ns.Fire("Refresh")
  return true, TB.PAOLO
end

local lingua
local function LinguaFrame()
  if lingua then return lingua end
  -- on the world's frame: Alt+Z hides the interface, not this
  local parent = WorldFrame or UIParent
  local f = CreateFrame("Frame", "ErPattoLinguaccia", parent)
  f:SetFrameStrata("BACKGROUND")
  f:SetFrameLevel(0)
  f:EnableMouse(false)
  f:SetAllPoints(parent)
  -- the photo in two halves of 1024 (2048 x 1024 in all, his face where they meet, in the middle of the screen)
  local media = "Interface\\AddOns\\" .. ADDON .. "\\Media\\linguaccia\\"
  f.l = f:CreateTexture(nil, "BACKGROUND")
  f.l:SetTexture(media .. "giampaolo1.tga")
  f.l:SetPoint("TOPLEFT", f, "TOPLEFT")
  f.l:SetPoint("BOTTOMRIGHT", f, "BOTTOM")
  f.r = f:CreateTexture(nil, "BACKGROUND")
  f.r:SetTexture(media .. "giampaolo2.tga")
  f.r:SetPoint("TOPLEFT", f, "TOP")
  f.r:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT")
  -- (15%, as the user asked)
  f.l:SetAlpha(TB.LINGUA_ALPHA)
  f.r:SetAlpha(TB.LINGUA_ALPHA)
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
  f.pay = H.Btn(f, "Paga " .. TB.Piotte(TB.LINGUACCIA), 150, function() if ns.Sfide and ns.Sfide.OpenLinguaccia then ns.Sfide.OpenLinguaccia() end end)
  f.pay:SetPoint("TOP", f.small, "BOTTOM", 0, -10)
  f:Hide()
  lingua = f
  return f
end
-- the screen's shape: the photo covers it all, cut at the sides (or, wider than 2:1, at the top and the bottom)
local function LinguaCover(f)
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
  local tw = math.floor(w * 0.9)
  f.big:SetWidth(tw) f.sub:SetWidth(tw) f.small:SetWidth(tw)
end
function TB.RefreshLinguaccia()
  local cap, lv, try = TB.Linguaccia()
  if not cap then
    if lingua then lingua:Hide() end
    return
  end
  local f = LinguaFrame()
  local parent = f:GetParent()
  if parent ~= UIParent and UIParent and UIParent.GetEffectiveScale and parent and parent.GetEffectiveScale then
    local p = tonumber(parent:GetEffectiveScale()) or 1
    if p > 0 then f:SetScale((tonumber(UIParent:GetEffectiveScale()) or 1) / p) end
  end
  LinguaCover(f)
  f.big:SetText("AH FURBETTO, HAI SCAVARCATO ER CAP!")
  f.sub:SetText("E mo' er Giampaolo te fa la linguaccia finché er cap nun t'aripija.")
  f.small:SetText(try and "De prova: la vedi solo te. /patto linguaccia la leva." or ("Livello " .. lv .. ", er cap è " .. cap .. ". Pe' levattela prima: " .. TB.Piotte(TB.LINGUACCIA) .. "."))
  if not f:IsShown() then
    f:Show()
    if PlaySoundFile then pcall(PlaySoundFile, H.MEDIA .. "giampy\\basta.ogg", "Master") end
    U.Busy(4)
  end
end

-- in a box in the middle of his screen, a line in the chat and in the news: it's for
-- him alone and he paid nothing, so it shows even with the patto's announcements off
local function ShowSfotto(name, text)
  if ns.alt then return end
  if ns.News and ns.News.Annuncio then
    ns.News.Annuncio({ head = "Sfottò", title = name .. " te sfotte:", sub = text, color = { 1, 0.5, 0.2 }, icon = "Interface\\Icons\\Spell_Nature_Polymorph", secs = 8, force = true })
  end
  local f = DEFAULT_CHAT_FRAME
  if f and f.AddMessage then f:AddMessage("|cffffd100[Er Patto]|r |cffff8033" .. name .. " te sfotte:|r |cffffffff" .. text .. "|r") end
  if PlaySound and ns.db and ns.db.opts.toastSound then
    pcall(PlaySound, SOUNDKIT and SOUNDKIT.RAID_WARNING or 8959, "Master")
  end
  if ns.News then ns.News.Add("|cffffd100" .. name .. "|r t'ha sfottuto: " .. text) end
end

ns.On("Sfotto", function(from, data)
  if type(data) ~= "table" or data.t ~= ns.recordGuid then return end
  -- he got it: off my list
  if data.k == "ok" then
    local l = Outbox()
    if l then for i = #l, 1, -1 do if l[i].i == data.i then table.remove(l, i) end end end
    return
  end
  -- my faccione reached him in a duel: it comes back on me (once)
  if data.k == "rb" then
    local id = type(data.i) == "string" and data.i:sub(1, 80) or nil
    if not id or ns.alt then return end
    ns.db.sfoIn = type(ns.db.sfoIn) == "table" and ns.db.sfoIn or {}
    if ns.db.sfoIn["rb:" .. id] then return end
    ns.db.sfoIn["rb:" .. id] = U.Now()
    local l = Outbox()
    if l then for i = #l, 1, -1 do if l[i].i == id then table.remove(l, i) end end end
    local who = ns.state and ns.state.members[from]
    local name = who and U.Short(who.name) or "quarcuno"
    TB.Furbetto(name, data.im)
    return
  end
  local tier = tonumber(data.f)
  local text = type(data.x) == "string" and data.x:gsub("|", ""):gsub("[%c]", ""):sub(1, 140) or nil
  if not text and not tier then local p = tonumber(data.p) text = p and TB.SFOTTI[p] end
  if (not text or text == "") and not (tier and TB.FACCIONE[tier]) then return end
  -- tell him it arrived (also when it's a copy sent again: the first answer may have got lost)
  local id = type(data.i) == "string" and data.i:sub(1, 80) or nil
  if id and ns.C.RouteOf(from) then ns.C.SendTo("F", { k = "ok", i = id, t = from }, ns.C.RouteOf(from), true) end
  if id and ns.db then
    ns.db.sfoIn = type(ns.db.sfoIn) == "table" and ns.db.sfoIn or {}
    if ns.db.sfoIn[id] then return end
    ns.db.sfoIn[id] = U.Now()
    -- the ones older than the time a sfottò is kept can go
    for k, at in pairs(ns.db.sfoIn) do if U.Now() - (tonumber(at) or 0) > TB.SFOTTO_KEEP + 86400 then ns.db.sfoIn[k] = nil end end
  end
  local who = ns.state and ns.state.members[from]
  local name = who and U.Short(who.name) or "Quarcuno"
  if tier and TB.FACCIONE[tier] then
    if ns.alt then return end
    -- I'm in a duel: it goes back to him, and he gets the furbetto's one
    if ns.Sfide and ns.Sfide.InDuel and ns.Sfide.InDuel() then
      if id and ns.C.RouteOf(from) then ns.C.SendTo("F", { k = "rb", i = id, t = from, im = data.im }, ns.C.RouteOf(from), true) end
      local f = DEFAULT_CHAT_FRAME
      if f and f.AddMessage then f:AddMessage("|cffffd100[Er Patto]|r |cffff8033" .. name .. " t'ha provato a mannà er faccione mentre duellavi:|r |cffffffffj'è tornato indietro.|r") end
      if ns.News then ns.News.Add("|cffffd100" .. name .. "|r t'ha provato a mannà er faccione in duello: j'è tornato indietro, 30 secondi.") end
      return
    end
    ShowFaccione(name, tier, data.im)
    if ns.News then ns.News.Add("|cffffd100" .. name .. "|r t'ha mannato er faccione (" .. TB.FACCIONE[tier].s .. " secondi).") end
    return
  end
  ShowSfotto(name, text)
end)

ns.On("PeerOnline", function(guid) if ns.state then TB.SfottiPending(guid) end end)

-- a square swapped by the capo: everybody is told once
local function SwapsSeen(state)
  if state ~= ns.state or not (ns.db and P.HasSettings(state)) then return end
  local wk = math.max(1, RealWeek() or 1)
  ns.db.tcSeen = type(ns.db.tcSeen) == "table" and ns.db.tcSeen or {}
  local seen = ns.db.tcSeen[state.code] or {}
  ns.db.tcSeen[state.code] = seen
  for _, x in ipairs(Swaps(wk)) do
    local key = x.wk .. ":" .. x.i .. ":" .. x.id
    if not seen[key] then
      seen[key] = true
      local sq = PoolById(x.id)
      if sq and ns.News then ns.News.Add("Er capo ha cambiato 'na casella de la tombola: mo' c'è \"" .. sq.t .. "\".") end
    end
  end
end
ns.On("SettingsChanged", function(state) SwapsSeen(state) if ns.UI and ns.UI.Refresh then ns.UI.Refresh() end end)
ns.On("StateChanged", function(state, kind) if kind ~= "M" then SwapsSeen(state) pcall(TB.Update) end end)

ns.On("MemberUpdated", function(rec) Remember(rec) end)
-- my record came back from the friends (another computer was played on since): this PC's book is old; the piotte
-- of the record are carried over again at the next update
ns.On("SelfRestored", function(rec)
  local b = Book()
  if not b or TB.Testing() then return end
  -- (only the deaths and the honor were missing: the piotte are right as they are)
  if ns.P.whole == false then ns.P.whole = nil return end
  -- (what the blank record had taken as new, and the old one had already: once)
  local twice = 0
  for _, l in ipairs({ b.got or {}, b.cd or {} }) do
    for _, x in ipairs(l) do
      if not x.pre and (x.at or 4e9) < (ns.state and ns.state.joinedAt or 0) then x.pre = true twice = twice + (x.n or 0) end
    end
  end
  if twice > 0 and type(rec) == "table" and type(rec.pts) == "table" then rec.pts.t = math.max(0, (rec.pts.t or 0) - twice) end
  b.new = true
end)
ns.On("SelfChanged", function(state, reason)
  if state ~= ns.state or reason == "pts" or reason == "vote" then return end
  TB.Update()
end)
ns.On("Login", function()
  if C_Timer then
    C_Timer.After(15, TB.Update)
    C_Timer.NewTicker(120, TB.Update)
    C_Timer.NewTicker(30, function() if ns.state and not ns.alt then pcall(TB.SfottiPending) end end)
  end
end)
