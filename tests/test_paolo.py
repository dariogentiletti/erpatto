# Er Patto: er cellulare (Er Paolo's calls): when it rings, how it looks, one at a time, the limits, the good moment,
# and each thing that makes him call
from lupa.lua51 import LuaRuntime
import os, random
random.seed(11)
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
T = [START + 86400 * 3 + 3600 * 12]   # a Thursday at noon or so, Rome
def step(n=1, dt=0.25):
    for _ in range(n):
        T[0] += dt
        for c in clients:
            c.g.ROSTER = c.lua.table_from([c.lua.table_from({'name': d.name, 'guid': d.guid}) for d in clients
                if d.g.JOINED and d.g.JOINED == c.g.JOINED])
            c.g.NOWV = T[0]; c.g.RUN_TIMERS()
            if c.ns.Cellulare: c.ns.Cellulare.Tick(dt)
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
C = Client('Player-1-CCC', 'Gina'); clients.append(C)
for c in clients: c.login(T[0])
opts = A.lua.table_from({'name': 'Er Patto der Cap', 'start': START, 'teamIndex': 1,
    'teams': A.lua.table_from({1: A.lua.table_from({'name': 'I Pazzi', 'hours': 30})})})
A.ns.CreatePatto(opts)
code = str(A.ns.state.code)
B.ns.JoinPatto(code); C.ns.JoinPatto(code)
secs(30)
CE = A.ns.Cellulare
CE.SOLO_FOR = 10 ** 9   # alone while the patto plays: tried on its own, at the end
check(CE is not None and len(list(A.ns.state.members.keys())) == 3, 'three in the patto, er cellulare loaded')

# the voice files: none yet; A's game plays them when the test says they're there
A.lua.execute('''
HANDLE = 0
VOICE_OK = true
STOPPED = {}
PlaySoundFile = function(f) table.insert(SOUNDS, f) if f:find("paolo") then if not VOICE_OK then return false end HANDLE = HANDLE + 1 return true, HANDLE end return false end
StopSound = function(h) table.insert(STOPPED, h) end
COMBAT = false
UnitAffectingCombat = function() return COMBAT end
AFK = false
UnitIsAFK = function() return AFK end
''')
def phone(): return A.g.ErPattoCellulare
def up(): return phone() is not None and phone().shown
def top(): return str(phone().top.text) if phone() is not None else ''
def voices(): return [str(x) for x in A.g.SOUNDS.values() if 'paolo' in str(x)]
def call(): return CE.Call()
def R(v): return v if isinstance(v, tuple) else (v, None)
def book(): return A.ns.db.paolo
def give(*ids, n=1, s=5):
    for i in ids:
        CE.CALLS[i].n = n
        CE.CALLS[i].s = A.lua.table_from([s] * n)
def fresh():
    # a new day, far from the last call, nothing waiting
    A.ns.db.paolo = None
    CE.Clear()
    secs(1)
def till_down(limit=60):
    for _ in range(int(limit / 0.25)):
        if not up(): return True
        secs(0.25)
    return not up()

# ---- no voice yet: never rings
r = R(CE.Event('pesca'))
check(r[0] is False and str(r[1]) == 'senza audio' and not up(), 'a call with no voice yet never rings (%s)' % r[1])

# ---- the test: /patto paolo shows it even with no voice (to see the phone), not counted
A.g.SlashCmdList.ERPATTO('paolo')
check(up() and top() == 'Chiamata in arrivo' and str(phone().name.text) == 'Er Paolo', 'the test: the phone up, "Chiamata in arrivo", Er Paolo')
check('paolo.tga' in str(phone().face.tex), 'his face (%s)' % phone().face.tex)
check(3081 in list(A.g.SOUNDS.values()) or any(x == 3081 for x in A.g.SOUNDS.values()), 'the ring: the game\'s whisper sound')
secs(2)
check(call() is not None and str(call().phase) == 'talk' and top().startswith('0:0'), 'then he talks: the clock (%s)' % top())
hs = [float(b.h) for b in phone().bars.values()]
check(max(hs) > 6, 'the wave moves while he talks (%s)' % max(hs))
check(till_down(20), 'with no voice: six seconds of wave, "Chiamata finita", down')
check(book() is None or (book().n or 0) == 0, 'a test is not counted')

# ---- a real call: ten minutes of fishing
give('pesca', s=5)
for i in range(11):
    A.ns.Fire('J_Fish', 1)
    if i < 10:
        secs(60)
        check(not up(), 'fishing %d minutes: not yet' % (i + 1)) if i == 8 else None
secs(0.5)
check(up() and call() is not None, 'ten minutes of fishing: Er Paolo calls')
secs(2)
check(voices() and voices()[-1].endswith('paolo\\pesca.ogg'), 'his voice: pesca.ogg (%s)' % (voices()[-1:],))
check(book().n == 1 and book().ev.pesca, 'counted: one today')
secs(4.5)
check(top() == 'Chiamata finita', 'after its five seconds: "Chiamata finita"')
check(till_down(5), 'and it goes down by itself')

# ---- the limits
give('scemo', 'zaino', 'rotto', 'campato', 'wipe', 'asta', 'notte', 'viola', 'solo', 'bg_danno', 'bg_cure')
r = R(CE.Event('pesca'))
check(r[0] is False and str(r[1]) == 'già oggi', 'the same call twice a day: no (%s)' % r[1])
r = R(CE.Event('scemo'))
check(r[0] is False and str(r[1]) == 'troppo presto', 'another one ten minutes later: no, 45 minutes between two (%s)' % r[1])
book().last = 0
A.ns.Fire('MyDeath', 'cascato', None)
secs(2.5)
check(up() and voices()[-1].endswith('scemo.ogg'), 'dead by a fall: "scemo"')
till_down()
book().last = 0
A.ns.Fire('MyDeath', 'affogato', None)
check(not up(), 'drowned the same day: no second "scemo"')
book().last = 0
for _ in range(3):
    A.g.FIRE('UI_ERROR_MESSAGE', 3, 'Inventory is full.')
secs(2.5)
check(up() and voices()[-1].endswith('zaino.ogg'), '"Inventory is full" three times in a minute: "zaino"')
till_down()
check(book().n == 3, 'three today')
book().last = 0
r = R(CE.Event('rotto'))
check(r[0] is False and str(r[1]) == 'troppe oggi', 'a fourth the same day: no (%s)' % r[1])

# ---- one at a time: a call that comes while he talks is lost, not queued
fresh()
CE.Event('wipe')
secs(1)
r = R(CE.Event('asta'))
check(up() and r[0] is False and str(r[1]) == 'in chiamata' and CE.Pending() is None, 'while he talks another call is lost (%s)' % r[1])
till_down()
check(not up() and CE.Pending() is None, 'and nothing rings after')

# ---- a good moment: in combat it waits, out of combat it rings
fresh()
A.g.COMBAT = True
r = R(CE.Event('viola'))
secs(5)
check(r[0] is True and not up() and str(CE.Pending()) == 'viola', 'in combat: it waits')
A.g.COMBAT = False
secs(1.5)
check(up(), 'out of combat: it rings')
till_down()
# too long in combat: lost
fresh()
A.g.COMBAT = True
CE.Event('notte')
secs(130)
A.g.COMBAT = False
secs(3)
check(not up() and CE.Pending() is None, 'two minutes in combat: the call is lost')
# the addon's own sounds: it waits for them
fresh()
A.ns.U.Busy(8)
CE.Event('campato')
secs(3)
check(not up(), 'a ding video or the jukebox playing: it waits')
secs(7)
check(up(), 'then it rings')
till_down()
# AFK: waits; a loading screen: four seconds
fresh()
A.g.AFK = True
CE.Event('solo')
secs(10)
check(not up(), 'AFK: it waits')
A.g.AFK = False
A.g.FIRE('PLAYER_ENTERING_WORLD')
secs(2)
check(not up(), 'just out of a loading screen: not yet')
secs(4)
check(up(), 'then it rings')
till_down()

# ---- hang up: the voice stops, the phone goes
fresh()
CE.Event('rotto')
secs(2.5)
h = call().handle
btn = phone().hang
btn.Click(btn)
check(top() == 'Chiamata finita' and h in list(A.g.STOPPED.values()), '"Attacca": his voice stops')
check(till_down(5), 'and the phone goes down')

# ---- a voice file missing: the phone goes, it doesn't count
fresh()
A.g.VOICE_OK = False
CE.Event('asta')
secs(2.5)
check((book().n or 0) == 0 and book().ev.asta is None, 'the file isn\'t there: not counted')
check(till_down(5), 'and the phone goes down at once')
A.g.VOICE_OK = True

# ---- the switch: /patto paolo no
fresh()
A.g.SlashCmdList.ERPATTO('paolo no')
r = R(CE.Event('asta'))
check(r[0] is False and str(r[1]) == 'spento', '/patto paolo no: he never calls (%s)' % r[1])
A.g.SlashCmdList.ERPATTO('paolo sì')
check(R(CE.Event('asta'))[0] is True, '/patto paolo sì: he calls again')
till_down(30)

# ---- the battleground: the most damage of all, the call when you're out of it
fresh()
A.lua.execute('''
INSTANCE_KIND = "pvp"
IsInInstance = function() return INSTANCE_KIND ~= nil, INSTANCE_KIND or "none" end
BG_ROWS = {}
for i = 1, 20 do BG_ROWS[i] = { name = "Uno" .. i, damageDone = 1000 * i, healingDone = 500 } end
BG_ROWS[7] = { name = "Dario", damageDone = 99999, healingDone = 10 }
GetNumBattlefieldScores = function() return #BG_ROWS end
C_PvP = C_PvP or {}
C_PvP.GetScoreInfo = function(i) return BG_ROWS[i] end
''')
rows = CE.Scores()
check(len(rows) == 20 and CE.TopOf(rows, 'd', 'Dario') and not CE.TopOf(rows, 'h', 'Dario'), 'the table: Dario the most damage, not the most healing')
A.ns.Fire('J_BG', True, 900)
secs(3)
check(not up() and str(CE.Pending()) == 'bg_danno', 'the end of the battleground: it waits to be out')
A.g.INSTANCE_KIND = None
secs(2)
check(up(), 'out of the battleground: he calls')
secs(2)
check(voices()[-1].endswith('bg_danno.ogg'), 'about the damage')
till_down()
fresh()
A.lua.execute('INSTANCE_KIND = "pvp"; BG_ROWS[7].damageDone = 5; BG_ROWS[7].healingDone = 80000')
A.ns.Fire('J_BG', False, 900)
secs(3)
A.g.INSTANCE_KIND = None
secs(4)
check(voices()[-1].endswith('bg_cure.ogg'), 'the most healing, even losing: the healing one')
till_down()
fresh()
A.lua.execute('INSTANCE_KIND = "pvp"; BG_ROWS[7].healingDone = 80000; BG_ROWS[3].healingDone = 90000')
A.ns.Fire('J_BG', True, 900)
secs(3)
check(CE.Pending() is None, 'second in healing: nothing')
A.lua.execute('BG_ROWS[3].healingDone = 500')
A.ns.Fire('J_BG', True, 60)
secs(3)
check(CE.Pending() is None, 'a battleground of one minute: nothing')
A.lua.execute('for i = 10, 20 do BG_ROWS[i] = nil end')
A.ns.Fire('J_BG', True, 900)
secs(3)
check(CE.Pending() is None, 'less than ten players: nothing')
A.lua.execute('for i = 1, 20 do if BG_ROWS[i] then BG_ROWS[i].damageDone = nil BG_ROWS[i].healingDone = nil end end')
check(not CE.TopOf(CE.Scores(), 'd', 'Dario'), 'a table with no damage in it: nothing')
A.g.INSTANCE_KIND = None

# ---- a pvp death three times in ten minutes; two then a pause: no
fresh()
for _ in range(2): A.ns.Fire('MyDeath', 'pvp', 'Ganker')
secs(700)
A.ns.Fire('MyDeath', 'pvp', 'Ganker')
check(CE.Pending() is None and not up(), 'killed by players twice, and once more later: nothing')
A.ns.Fire('MyDeath', 'pvp', 'Ganker'); A.ns.Fire('MyDeath', 'pvp', 'Ganker')
secs(2.5)
check(up() and voices()[-1].endswith('campato.ogg'), 'three times in ten minutes: "campato"')
till_down()

# ---- broken gear
fresh()
A.lua.execute('''DUR = {}
for s = 1, 10 do DUR[s] = { s <= 6 and 0 or 50, 100 } end
GetInventoryItemDurability = function(s) local d = DUR[s] if d then return d[1], d[2] end end''')
A.g.FIRE('UPDATE_INVENTORY_DURABILITY')
secs(2.5)
check(up() and voices()[-1].endswith('rotto.ogg'), 'six pieces of ten broken: "rotto"')
till_down()
fresh()
A.lua.execute('for s = 1, 10 do DUR[s] = { s <= 2 and 0 or 50, 100 } end')
A.g.FIRE('UPDATE_INVENTORY_DURABILITY')
secs(2)
check(not up(), 'two broken: nothing')

# ---- the auction house: twenty minutes in an hour, in two goes
fresh()
A.g.FIRE('AUCTION_HOUSE_SHOW'); secs(600); A.g.FIRE('AUCTION_HOUSE_CLOSED')
secs(300)
check(not up(), 'ten minutes at the auction house: nothing')
A.g.FIRE('AUCTION_HOUSE_SHOW'); secs(660)
check(up() or str(CE.Pending()) == 'asta' or (book() and book().ev.asta), 'twenty-one minutes in the hour: "asta"')
till_down()
A.g.FIRE('AUCTION_HOUSE_CLOSED')

# ---- alone while the patto plays: half an hour, two friends on, not in a group with them
fresh()
CE.SOLO_FOR = 1800
A.lua.execute('''GROUPED = false''')
A.ns.T.GroupedWithPatto = A.lua.eval('function() return GROUPED end')
secs(1900)
check(up() or (book() and book().ev and book().ev.solo), 'half an hour alone with two of the patto on: "solo"')
till_down()
fresh()
A.g.GROUPED = True
secs(1900)
check(not (book() and book().ev and book().ev.solo), 'in a group with one of them: nothing')
A.g.GROUPED = False
clients.remove(C)   # Gina logs off
secs(500)
fresh()
secs(1900)
check(not (book() and book().ev and book().ev.solo), 'only one of them on: nothing')
A.g.GROUPED = False

# ---- three in the morning (Rome)
fresh()
import datetime
day = int(T[0]) - int(T[0]) % 86400 + 86400
T[0] = day + 2 * 3600 + 60   # 03:01 in Rome in winter (UTC+1)
secs(70)
check(book().ev and book().ev.notte, 'three in the morning: "notte"')
till_down()

# ---- the first epic: once in a life
fresh()
A.ns.Fire('FirstEpic', 'Ironfoe')
secs(2.5)
check(up() and voices()[-1].endswith('viola.ogg'), 'the first epic: "viola"')
till_down()
A.ns.db.paolo.ev.viola = 0
A.ns.db.paolo.last = 0
r = R(CE.Event('viola'))
check(r[0] is False and str(r[1]) == 'già fatta', 'never twice (%s)' % r[1])

# ---- a wipe: only in a dungeon
fresh()
A.ns.Fire('MyWipe', 'Westfall')
check(CE.Pending() is None and not up(), 'a wipe out of a dungeon: nothing')
A.lua.execute('INSTANCE_KIND = "party"')
A.ns.Fire('MyWipe', 'The Deadmines')
check(CE.Pending() is not None or up(), 'a wipe in a dungeon: "wipe"')
A.g.INSTANCE_KIND = None
till_down()

# ---- a second voice: one of the two at random
fresh()
give('pesca', n=2, s=4)
got = set()
for _ in range(12):
    A.ns.db.paolo = None
    CE.Event('pesca'); secs(2.5)
    got.add(voices()[-1].split('\\')[-1])
    till_down()
check(got == {'pesca.ogg', 'pesca2.ogg'}, 'two voices for a call: one or the other (%s)' % sorted(got))

# ---- it can be moved, and stays there
CE.Command('')
secs(2)
f = phone()
f.scripts.OnDragStart(f); f.ClearAllPoints(f); f.SetPoint(f, 'TOPLEFT', A.g.UIParent, 'TOPLEFT', 40, -300); f.scripts.OnDragStop(f)
check(A.ns.db.ui.phone is not None and str(A.ns.db.ui.phone[1]) == 'TOPLEFT', 'dragged: the place kept')
till_down()
CE.Command('')
secs(2)
check(str(phone().points[1][1]) == 'TOPLEFT', 'the next call comes up there')
till_down()

check(not A.errors(), 'no errors: ' + str(A.errors()[:3]))
print('\ntest_paolo: %d failures' % len(fails))
