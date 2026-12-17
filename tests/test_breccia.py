# Er Patto: la breccia (everybody to 60 together, going into Stormwind): the XP numbers, the areas not discovered,
# the discoveries from the chat, what each one lacks, the page
from lupa.lua51 import LuaRuntime
import os
ADDON = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
FILES = [l.strip() for l in open(os.path.join(ADDON, 'ErPatto.toc')) if l.strip().endswith('.lua')]
START = 1793833200
fails = []
def check(cond, label):
    print(('OK  ' if cond else 'FAIL') + ' ' + label)
    if not cond: fails.append(label)

class Client:
    def __init__(self, guid, name):
        self.lua = LuaRuntime(unpack_returned_tuples=True)
        for st in ['stub3.lua', 'stub4.lua', 'stub5.lua', 'stub6.lua']: self.lua.execute(open(st).read())
        # the game's map lookup: what this player discovered, by map and by a piece of the map
        self.lua.execute('''
EXPLORED = {}
CreateVector2D = function(x, y) return { x = x, y = y } end
C_MapExplorationInfo = { GetExploredAreaIDsAtPosition = function(map, p)
  local m = EXPLORED[map]
  if not m then return nil end
  local out = {}
  for id, half in pairs(m) do
    if half == "all" or (half == "left" and p.x < 0.5) or (half == "right" and p.x >= 0.5) then out[#out + 1] = id end
  end
  return #out > 0 and out or nil
end }
C_Map.GetAreaInfo = function(id) return nil end
C_Map.GetMapInfo = function(id) return nil end
ERR_ZONE_EXPLORED_XP = "Discovered %s: %d experience gained"
ERR_ZONE_EXPLORED = "Discovered %s"
''')
        self.lua.execute('math.randomseed(3)')
        self.ns = self.lua.table()
        load = self.lua.eval('function(s, n) local f, e = loadstring(s, n); if not f then error(e) end; return f end')
        for f in FILES: load(open(os.path.join(ADDON, f)).read(), f)("ErPatto", self.ns)
        self.g = self.lua.globals()
        self.g.P_GUID, self.g.P_NAME = guid, name
        self.guid, self.name = guid, name
    def login(self, t):
        self.g.NOWV = t
        self.g.FIRE('ADDON_LOADED', 'ErPatto'); self.g.FIRE('PLAYER_LOGIN'); self.g.FIRE('PLAYER_ENTERING_WORLD')
    def errors(self):
        return [str(x) for x in self.g.ErPattoDB.log.values() if '[Errore]' in str(x)] + list(self.g.ERRORS.values())

clients = []
T = [START + 86400 * 3 + 3600 * 12]
def step(n=1, dt=0.25):
    for _ in range(n):
        T[0] += dt
        for c in clients:
            c.g.ROSTER = c.lua.table_from([c.lua.table_from({'name': d.name, 'guid': d.guid}) for d in clients
                if d.g.JOINED and d.g.JOINED == c.g.JOINED])
            c.g.NOWV = T[0]; c.g.RUN_TIMERS()
        for c in clients:
            for m in c.g.TAKE_OUTBOX().values():
                for d in clients:
                    if d is c: continue
                    if m.kind == 'CHANNEL' and d.g.JOINED and d.g.JOINED == c.g.JOINED:
                        d.ns.C.OnAddonMessage(m.prefix, m.text, 'CHANNEL', c.name, '', 0, 7, d.g.JOINED)
                    elif m.kind == 'WHISPER' and m.target == d.name:
                        d.ns.C.OnAddonMessage(m.prefix, m.text, 'WHISPER', c.name, d.name)
def secs(s): step(max(1, int(s / 0.25)))

A = Client('Player-1-AAA', 'Dario'); clients.append(A)
B = Client('Player-1-BBB', 'Pietro'); clients.append(B)
for c in clients: c.login(T[0])
opts = A.lua.table_from({'name': 'Er Patto der Cap', 'start': START, 'teamIndex': 1,
    'teams': A.lua.table_from({1: A.lua.table_from({'name': 'I Pazzi', 'hours': 30})})})
A.ns.CreatePatto(opts)
code = str(A.ns.state.code)
B.ns.JoinPatto(code)
secs(30)
BR = A.ns.Breccia
check(BR is not None and len(list(A.ns.state.members.keys())) == 2, 'two in the patto, la breccia loaded')

# --- the numbers (classic): an area of level 10 (Stormwind) gives nothing at 59; 35 is the lowest that gives
check(BR.ExploreXP(59, 10) == 0, 'Stormwind City (level 10) at 59: 0 XP')
check(BR.ExploreXP(59, 34) == 0 and BR.ExploreXP(59, 35) == 13, 'at 59: level 34 nothing, level 35 gives 13')
check(BR.ExploreXP(59, 50) == 376 and BR.ExploreXP(59, 57) == 600 and BR.ExploreXP(59, 60) == 660, 'at 59: level 50 376, 57 600, 60 660')
check(BR.ExploreXP(20, 30) == 200, 'an area far above you: the base XP of your level + 5')
check(BR.ExploreXP(60, 60) == 0, 'at 60 nothing')
check(BR.KillXP(59, 58) == 318 and BR.KillXP(59, 59) == 340 and BR.KillXP(59, 60) == 357, 'kills at 59: 58 318, 59 340, 60 357')
check(BR.KillXP(59, 47) == 0 and BR.KillXP(59, 48) == 106, 'kills at 59: 47 grey, 48 106')
check(BR.KillXP(59, 55, True) == 510, 'an elite twice')
lua = A.lua
rec = lambda **k: lua.table_from(k)
check(BR.ToSixty(rec(lv=59, xp=147060, xpm=209800)) == 62740, 'to 60 from 59: the rest of the bar')
check(BR.ToSixty(rec(lv=58, xp=197000, xpm=202300)) == 5300 + 209800, 'to 60 from 58: the bar, then all of 59')
check(BR.ToSixty(rec(lv=60)) == 0, 'at 60: nothing')
st = lambda r, fx: tuple(BR.Stand(r, fx))
check(st(rec(lv=59, xp=209300, xpm=209800), 600) == ('ready', 500), 'missing 500, the finale gives 600: ready')
check(st(rec(lv=59, xp=209000, xpm=209800), 600) == ('far', 800), 'missing 800: not yet')
check(st(rec(lv=58, xp=1, xpm=202300), 600)[0] == 'low', 'at 58: still under')
check(st(rec(lv=59, xp=1, xpm=209800), None)[0] == 'open', 'no finale chosen: just the XP')

# what to do next: one kill (no rest, with rest) or an area that lands between ready and the ding
s = BR.NextStep(900, 600, 0, None)
check(s is not None and s.what.k == 'mob' and 300 <= s.g <= 899 and s.what.l <= 60, 'missing 900, finale 600: a kill gets there (%s, +%s)' % (s and s.what.l, s and s.g))
s = BR.NextStep(1000, 600, 5000, None)
check(s is not None and s.g == 2 * BR.KillXP(59, s.what.l), 'with rest the kill counts twice')
# a guard finale: the share doubles with what rest is left after the kills
s = BR.NextStep(500, 40, 0, None, 20)
check(s is not None and 1 <= s.left <= 40, 'two kills land it when one does not (%s)' % (s and [(x.what.l, x.g) for x in s.steps.values()]))
s = BR.NextStep(400, 40, 300, None, 20)
check(s is not None and 1 <= s.left <= 20 + min(300 - sum(min(300, BR.KillXP(59, x.what.l)) for x in []), 20), 'with rest: lands under what the finale will give')
s = BR.NextStep(140, 40, 0, lua.table_from([129]))
check(s is not None and s.what.k == 'mob' and s.what.l in (48, 49) and 1 <= 140 - s.g <= 40, 'missing 140, finale 40: a level 48 or 49 mob (%s)' % (s and s.g))
s = BR.NextStep(60, 40, 0, lua.table_from([129]))
check(s is not None and s.what.k == 'area' and s.g == 42, 'missing 60, finale 40: Mizjah Ruins (+42) does it')
check(BR.NextStep(500, 600, 0, None) is None, 'already ready: nothing to do')

# --- the areas I never discovered: the game's map lookup
A.g.BRX = BR
A.lua.execute('''
EXPLORED[1430] = { [2697] = "left" }
EXPLORED[1428] = {} EXPLORED[1435] = {} EXPLORED[1419] = {} EXPLORED[1434] = {}
for _, a in ipairs(BRX.AREAS) do if a[2] ~= 1430 then EXPLORED[a[2]][a[1]] = "all" end end
''')
BR.Scan(True)
me = A.ns.MyRecord()
bz = sorted(int(x) for x in me.bz.values()) if me.bz else None
check(bz == sorted([2938, 2561, 2562]), 'Deadwind Pass: three areas never discovered (%s)' % bz)
secs(70)
brec = B.ns.state.members['Player-1-AAA']
check(brec.bz is not None and sorted(int(x) for x in brec.bz.values()) == sorted([2938, 2561, 2562]), 'my friend sees them')
# nothing answers: unknown, not "everything to discover"
B.lua.execute('C_MapExplorationInfo = nil')
B.ns.Breccia.Scan(True)
check(B.ns.MyRecord().bz is None, 'no map lookup: unknown')

# --- a discovery in the chat: what it gave, in my record and to my friends
A.g.P_LEVEL = 59
A.g.FIRE('CHAT_MSG_SYSTEM', 'Discovered Karazhan: 660 experience gained')
me = A.ns.MyRecord()
check(me.sc is not None and str(me.sc[1].n) == 'Karazhan' and int(me.sc[1].x) == 660 and int(me.sc[1].a) == 2562 and int(me.sc[1].l) == 59,
      'Karazhan +660 at 59, in my record')
check(A.ns.db.breccia.seen[2562] == True, 'and known as discovered from now on')
bz = sorted(int(x) for x in me.bz.values())
check(bz == sorted([2938, 2561]), 'rescanned: Karazhan off my list (%s)' % bz)
A.g.FIRE('CHAT_MSG_SYSTEM', 'Discovered Stormwind City')
me = A.ns.MyRecord()
check(str(me.sc[1].n) == 'Stormwind City' and int(me.sc[1].x) == 0 and int(me.sc[1].a) == 1519, 'Stormwind City: 0 XP')
A.g.FIRE('CHAT_MSG_SYSTEM', 'Discovered Goldshire: 0 experience gained')
A.g.FIRE('CHAT_MSG_SYSTEM', 'Discovered Thunder Falls')
me = A.ns.MyRecord()
check(len(list(me.sc.values())) == 3 and str(me.sc[3].n) == 'Stormwind City', 'the last three only')
A.g.FIRE('CHAT_MSG_SYSTEM', 'Dario has defeated Pietro in a duel')
check(str(A.ns.MyRecord().sc[1].n) == 'Thunder Falls', 'other system lines: nothing')
secs(70)
brec = B.ns.state.members['Player-1-AAA']
check(brec.sc is not None and str(brec.sc[1].n) == 'Thunder Falls', 'my friend sees my discoveries')
# a record with junk in it
P = A.ns.P
bad = P.CleanMember(lua.table_from({'guid': 'Player-1-ZZZ', 'name': 'X', 'up': 5,
    'bz': lua.table_from(['a', 70, -1, 2562.7]), 'sc': lua.table_from([lua.table_from({'n': 'A|cffff0000b', 'x': 'q', 'at': 3}), 'no'])}))
check(sorted(int(x) for x in bad.bz.values()) == [70, 2562] and str(bad.sc[1].n) == 'Acffff0000b' and int(bad.sc[1].x) == 0, 'the cleaner keeps only good values')

# --- the page
A.g.P_XP, A.g.P_XPMAX = 209300, 209800
A.ns.T.RefreshSelf('xp')
A.ns.UI.ShowCap('breccia')
v = A.ns.UI._views.cap
f = v.breccia
check(f is not None and f.IsShown(f) and not v.cal.IsShown(v.cal), 'Cap, La breccia: the page shows, the calendar hides')
fin = str(f.fin.GetText(f.fin))
check('prima guardia' in fin and 'stimato' in fin, 'the finale: the first guard, estimated (%s)' % fin)
# the default: a 55 elite (510 at 59) split among 6 at least, half kept: 42
check(BR.Share(None) == 42, 'a share: 510 / 6 / 2 = 42 (%s)' % BR.Share(None))
steps = [str(b.text.GetText(b.text)) for b in f.steps.values() if b.IsShown(b)]
check(len(steps) >= 4 and 'Arriva ar 59' in steps[0] and any(x.startswith("Mo'") for x in steps), 'er piano: 59 done, then what to do now (%s)' % steps[:4])
check(any("nun c'hai gnente da scoprì" in x for x in steps) and any("Grom'gol" in x and 'prima guardia' in x for x in steps[-1:]), 'the way: nothing to discover; the day: Grom\'gol, the first guard (%s)' % steps[-1])
rows = [r for r in f.rows.values() if r.IsShown(r)]
check(len(rows) == 2, 'one row each')
txt = str(rows[0].cells[1].GetText(rows[0].cells[1]))
check('Dario' in txt, 'the nearest to 60 first (%s)' % txt)
check(f.way is None and f.disc is None, 'no ways and no discoveries on the page: the plan and the patto only')
# an area on the way never discovered: discover it first, before stopping the bar
me_ = A.ns.MyRecord()
saved_bz = me_.bz
me_.bz = lua.table_from([37, 2938])
A.ns.UI.Refresh()
steps = [str(b.text.GetText(b.text)) for b in f.steps.values() if b.IsShown(b)]
check('Prima de fermà la barra' in steps[1] and '+28' in steps[1], 'Lake Nazferiti never discovered: go and discover it first (+28) (%s)' % steps[1])
me_.bz = saved_bz
A.ns.UI.Refresh()

# a finale: an area of level 57 (600 at 59)
BR.TEST_FIN = lua.table_from({'a': 2561, 't': 'The Vice'})
A.ns.UI.Refresh()
check('600' in str(f.fin.GetText(f.fin)), 'the finale and what it gives (%s)' % f.fin.GetText(f.fin))
steps = [str(b.text.GetText(b.text)) for b in f.steps.values() if b.IsShown(b)]
check(any('Pronto.' in x for x in steps), 'missing 500, the finale gives 600: ready (%s)' % steps)
A.g.P_XP = 208000
A.ns.T.RefreshSelf('xp')
A.ns.UI.Refresh()
steps = [str(b.text.GetText(b.text)) for b in f.steps.values() if b.IsShown(b)]
now = [x for x in steps if x.startswith("Mo'")]
check(now and 'ammazza' in now[0] and 'Poi fermo' in now[0], 'missing 1.800: the exact count (%s)' % now)
# the exact count: the kills (and the rest, as long as it lasts) land with 1 to r XP left
def total(plan, rest):
    base = sum(int(plan[i].n) * int(plan[i].x) for i in range(1, len(plan) + 1))
    return base + min(rest, base)
for miss, rest in ((9797, 0), (5000, 1000), (8000, 300), (3333, 0), (1800, 0)):
    p_ = BR.Exact(miss, rest, 3)
    check(p_ is not None and miss - total(p_, rest) == int(p_.r) and 1 <= int(p_.r) <= 3, 'exact from %d (rest %d): %s' % (miss, rest, p_ and [(int(p_[i].n), int(p_[i].l)) for i in range(1, len(p_) + 1)]))
# alone, a normal mob of a known level: what it really gives at 59 is learned, and the count uses it
A.lua.execute('GetNumGroupMembers = function() return 0 end IsInRaid = function() return false end local _un = UnitName UnitName = function(u) if UNITS[u] and UNITS[u].name then return UNITS[u].name end return _un(u) end')
A.g.P_LEVEL = 59
A.lua.execute('UNITS.target = { guid = "Creature-0-4372-0-12-9999-0000AB12EE", level = 57, class = "normal", name = "Ghoul Ravener" }')
A.g.FIRE('PLAYER_TARGET_CHANGED')
A.lua.execute('UNITS.target = nil')
A.g.FIRE('CHAT_MSG_COMBAT_XP_GAIN', 'Ghoul Ravener dies, you gain 301 experience.')
check(int(A.ns.db.breccia.kxp[59][57]) == 301 and int(BR.Kill59(57)[0]) == 301 and int(BR.Kill59(56)[0]) == BR.KillXP(59, 56), 'a level 57 mob gave 301 (not 297): learned; the others from the formula')
A.g.FIRE('CHAT_MSG_COMBAT_XP_GAIN', 'Ghoul Ravener dies, you gain 602 experience. (+301 exp Rested bonus)')
check(int(A.ns.db.breccia.kxp[59][57]) == 301, 'with the rest: the base is still 301')
A.ns.db.breccia.kxp = None
BR.kxpV = (BR.kxpV or 0) + 1

# far away: up to the parking point as one likes; then the count; the page follows each mob
A.g.P_XP = 150000
A.g.FIRE('PLAYER_XP_UPDATE', 'player')
steps = [str(b.text.GetText(b.text)) for b in f.steps.values() if b.IsShown(b)]
import re as _re
plain = [_re.sub(r'\|c[0-9a-f]{8}|\|r', '', x) for x in steps]
check(any('fino a 199.800' in x and 'come te pare' in x for x in plain), 'far: up to 199.800 as you like (%s)' % plain)
A.g.P_XP = 200500
A.g.FIRE('PLAYER_XP_UPDATE', 'player')
steps = [str(b.text.GetText(b.text)) for b in f.steps.values() if b.IsShown(b)]
cnt = [x for x in steps if x.startswith("Mo', da solo")]
check(cnt and 'Poi fermo' in cnt[0], 'at 200.500: the count of mobs, at once (%s)' % cnt)
A.g.P_XP = 208000
A.ns.T.RefreshSelf('xp')
A.ns.UI.Refresh()

# the quests in the plan: at 58 what they give towards the 59; at 59 the ones that would ding (with the game's XP)
qs = lua.table_from([lua.table_from({'t': 'Tutti in cucina', 'xp': 9000}), lua.table_from({'t': 'Er gatto', 'xp': 300})])
pl = BR.Plan(rec(lv=58, xp=190000, xpm=202300), BR.TEST_FIN, qs)
check('12.300' in str(pl[1].t) and '9.300' in str(pl[1].t), 'at 58: 12.300 to the 59, the quests give 9.300 (%s)' % pl[1].t)
pl = BR.Plan(rec(lv=59, xp=201000, xpm=209800), BR.TEST_FIN, qs)
txt = ' | '.join(str(x.t) for x in pl.values())
check("Nun consegnà: Tutti in cucina" in txt and 'Er gatto' not in txt.split('Nun consegnà')[1].split('|')[0], 'at 59: keep the quest that would ding (%s)' % txt)
A.lua.execute('''
QLOG = { { "Er gatto", 58, nil, false, false, 0, nil, 77 }, { "Zona", 0, nil, true }, { "Tutti in cucina", 59, nil, false, false, 1, nil, 78 } }
GetNumQuestLogEntries = function() return #QLOG end
GetQuestLogTitle = function(i) local q = QLOG[i] return q[1], q[2], q[3], q[4], q[5], q[6], q[7], q[8] end
GetQuestLogRewardXP = function(id) return id == 78 and 9000 or 300 end
''')
mq = BR.MyQuests()
check(len(list(mq.values())) == 2 and str(mq[1].t) == 'Tutti in cucina' and int(mq[1].xp) == 9000 and mq[1].done, 'my quest log: two quests, the biggest first, with the game\'s XP')
BR.TEST_FIN = None

# --- the guard seen, the raid's penalty measured: the estimate becomes the real thing, for the patto too
A.lua.execute('''
UNITS.target = { guid = "Creature-0-4372-0-12-68-0000AB12CD", level = 58, class = "elite" }
''')
A.g.FIRE('PLAYER_TARGET_CHANGED')
gd = A.ns.MyRecord().gd
check(gd is not None and int(gd.l) == 58 and int(gd.e) == 1, 'a Stormwind City Guard on my target: level 58, elite')
A.lua.execute('UNITS.target = { guid = "Creature-0-4372-0-12-69-0000AB12CD", level = 30, class = "normal" }')
A.g.FIRE('PLAYER_TARGET_CHANGED')
check(int(A.ns.MyRecord().gd.l) == 58, 'another creature: nothing')
A.lua.execute('IsInRaid = function() return true end GetNumGroupMembers = function() return 10 end')
A.g.FIRE('CHAT_MSG_COMBAT_XP_GAIN', 'Blackrock Soldier dies, you gain 20 experience. (+10 exp Rested bonus, -30 raid penalty)')
rp = A.ns.MyRecord().rp
check(rp is not None and int(rp.f) == 250 and int(rp.n) == 10, 'a kill in raid: keeps a quarter (10 of 40), in 10')
A.g.FIRE('CHAT_MSG_COMBAT_XP_GAIN', 'Blackrock Soldier dies, you gain 340 experience.')
check(int(A.ns.MyRecord().rp.f) == 250, 'a kill out of raid: nothing')
xl = A.ns.db.breccia.xlog
check(xl is not None and len(list(xl.values())) >= 2 and str(xl[2].m).startswith('Blackrock Soldier dies, you gain 20') and xl[2].raid == True and int(xl[2].n) == 10,
      'la prova: every XP line in the log, with the raid round it')
fin = BR.Finale()
check(int(fin.l) == 58 and fin.e and abs(float(fin.f) - 0.25) < 1e-9 and int(fin.n) == 10 and fin.live, 'the finale: 58 elite, a quarter, the raid of 10')
check(BR.Share(fin) == (2 * BR.KillXP(59, 58)) * 25 // 1000, 'the share: 636 / 10 / 4 = 15 (%s)' % BR.Share(fin))
A.ns.UI.Refresh()
check('stimato' not in str(f.fin.GetText(f.fin)), 'measured: no "estimated" any more')
tip = [str(x) for x in f.finBtn.tip.values()]
check(any('58' in x for x in tip) and any('25%' in x for x in tip), 'the tooltip says the guard and the penalty (%s)' % tip)
secs(70)
fb = B.ns.Breccia.Finale()
check(int(fb.l) == 58 and abs(float(fb.f) - 0.25) < 1e-9, 'my friend takes the guard and the penalty from me')
A.lua.execute('UNITS.mouseover = { guid = "Creature-0-4372-0-12-1976-0000AB12CE", level = 55, class = "elite", name = "Stormwind City Patroller" }')
A.g.FIRE('UPDATE_MOUSEOVER_UNIT')
npc = A.ns.db.breccia.npcs and A.ns.db.breccia.npcs[1976]
check(npc is not None and int(npc.l) == 55 and str(npc.c) == 'elite', 'the creatures round Stormwind in the log too')
check(int(BR.Finale().l) == 55, 'and the newest guard seen counts')
A.lua.execute('IsInRaid = function() return false end')

# --- a quest that would ding 60 before the breccia: the warning
A.ns.db.opts.questWarn = True
A.g.P_LEVEL, A.g.P_XP, A.g.P_XPMAX = 59, 209000, 209800
A.lua.execute('GetRewardXP = function() return 900 end')
A.ns.T.MyCap = lambda: None   # the calendar is over: no cap
said = []
A.ns.On('QuestWarning', lambda t: said.append(t))
A.g.FIRE('QUEST_COMPLETE')
check(said and said[-1] and 'breccia' in str(said[-1]), 'a quest that dings 60: warned (%s)' % (said and said[-1]))
A.lua.execute('GetRewardXP = function() return 500 end')
A.g.FIRE('QUEST_COMPLETE')
check(said and said[-1] is None, 'a quest that does not: no warning')

# --- er sacco: the Stormwind guards killed, mine and my group's, on the page
A.ns.UI.ShowCap('breccia')
A.g.FIRE('PARTY_KILL', 'Player-1-AAA', 'Creature-0-4372-0-12-68-0000AB12CD')
A.g.FIRE('PARTY_KILL', 'Player-1-AAA', 'Creature-0-4372-0-12-1976-0000AB12CE')
A.g.FIRE('PARTY_KILL', 'Player-1-BBB', 'Creature-0-4372-0-12-68-0000AB12CF')
A.g.FIRE('PARTY_KILL', 'Player-1-AAA', 'Creature-0-4372-0-12-69-0000AB12D0')
bk = A.ns.MyRecord().bk
check(bk is not None and int(bk.m) == 2 and int(bk.a) == 3, 'er sacco: 2 guards mine, 3 with the group (another creature: nothing)')
A.ns.UI.Refresh()
secs(70)
check(B.ns.state.members['Player-1-AAA'].bk is not None and int(B.ns.state.members['Player-1-AAA'].bk.m) == 2, 'my friend sees it')

A.ns.UI.ShowCap('cal')
check(v.cal.IsShown(v.cal) and not f.IsShown(f), 'back to the calendar')

errs = A.errors() + B.errors()
check(not errs, 'no errors (%s)' % errs[:3])
print('\n%d failures' % len(fails))
