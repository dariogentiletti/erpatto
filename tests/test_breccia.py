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
check('nun l\'ha ancora scerto' in str(f.fin.GetText(f.fin)), 'no finale yet: said so')
check('500' in str(f.l1.GetText(f.l1)), 'my line: 500 XP to 60 (%s)' % f.l1.GetText(f.l1))
rows = [r for r in f.rows.values() if r.IsShown(r)]
check(len(rows) == 2, 'one row each')
txt = str(rows[0].cells[1].GetText(rows[0].cells[1]))
check('Dario' in txt, 'the nearest to 60 first (%s)' % txt)
way = [str(b.text.GetText(b.text)) for b in f.way.values()]
check(any('Deadwind' in w and '2' in w for w in way), 'my way: two areas in Deadwind Pass (%s)' % way)
disc = [str(b.text.GetText(b.text)) for b in f.disc.values()]
check('Thunder Falls' in disc[0], 'the discoveries, newest first (%s)' % disc[0])

# a finale: an area of level 57 (600 at 59)
BR.TEST_FIN = lua.table_from({'a': 2561, 't': 'The Vice'})
A.ns.UI.Refresh()
check('600' in str(f.fin.GetText(f.fin)), 'the finale and what it gives (%s)' % f.fin.GetText(f.fin))
check('Pronto' in str(f.l2.GetText(f.l2)), 'missing 500, the finale gives 600: ready (%s)' % f.l2.GetText(f.l2))
A.g.P_XP = 208000
A.ns.T.RefreshSelf('xp')
A.ns.UI.Refresh()
l2, l3 = str(f.l2.GetText(f.l2)), str(f.l3.GetText(f.l3))
check('1.200' in l2 or '1.200' in str(f.l1.GetText(f.l1)), 'missing 1.800: do 1.200 more (%s)' % l2)
check('mob de livello 58' in l3 and 'Più o meno 4 ' in l3, 'and how: about 4 level 58 mobs (%s)' % l3)
BR.TEST_FIN = None
A.ns.UI.ShowCap('cal')
check(v.cal.IsShown(v.cal) and not f.IsShown(f), 'back to the calendar')

errs = A.errors() + B.errors()
check(not errs, 'no errors (%s)' % errs[:3])
print('\n%d failures' % len(fails))
