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
SHIPPED = {str(k): (int(v.n), [int(x) for x in v.s.values()]) for k, v in CE.CALLS.items()}
SHIPPED_SQ = [(str(x.id), str(x.n), int(x.s)) for x in CE.SQUILLI.values()]
for _k, _v in CE.CALLS.items():
    _v.n = 0
CE.SOLO_FOR = 10 ** 9   # alone while the patto plays: tried on its own, at the end
CE.SOLO_CHANCE = 0      # alone at random: tried on its own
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
CVARS = { Sound_EnableSoundWhenGameIsInBG = "0" }
GetCVar = function(k) return CVARS[k] end
SetCVar = function(k, v) CVARS[k] = tostring(v) end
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
A.g.SlashCmdList.ERPATTO('paolo scemo')
check(up() and top() == 'Chiamata in arrivo' and str(phone().name.text) == 'Er Paolo', 'the test: the phone up, "Chiamata in arrivo", Er Paolo')
check('paolo.tga' in str(phone().face.tex), 'his face (%s)' % phone().face.tex)
check(not any(x == 3081 for x in A.g.SOUNDS.values()), 'no ring of ours: the ring is in his audio')
secs(2)
check(call() is not None and str(call().phase) == 'talk' and top().startswith('0:0'), 'then he talks: the clock (%s)' % top())
hs = [float(b.h) for b in phone().bars.values()]
check(max(hs) > 6, 'the wave moves while he talks (%s)' % max(hs))
check(till_down(20), 'with no voice: six seconds of wave, "Chiamata finita", down')
check(book() is None or (book().n or 0) == 0, 'a test is not counted')

# ---- a test of a call whose file is missing: the usual six seconds, not the voice's length in silence
give('pesca', s=30)
A.g.VOICE_OK = False
A.g.SlashCmdList.ERPATTO('paolo pesca')
check(till_down(12), 'a test with no file: down in a few seconds')
A.g.VOICE_OK = True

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
give('scemo', 'zaino', 'rotto', 'alleanza', 'pvp_basso', 'pvp_tre', 'wipe', 'asta', 'notte', 'viola', 'solo', 'bg_danno', 'bg_cure', 'bg_wsg', 'bg_ab',
     'dungeon_ora', 'boe', 'asta_vendi', 'drink', 'ding_cortello', 'ding_nia', 'duelli_persi', 'cap_meta', 'solo_caso')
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
CE.Event('drink')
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

# ---- while he talks the game's sound plays in the background too (alt-tab), then as it was
fresh()
CE.Event('rotto')
secs(2.5)
check(str(A.g.CVARS.Sound_EnableSoundWhenGameIsInBG) == '1' and str(A.ns.db.paoloBG) == '0', 'he talks: the sound in background on (it was off)')
till_down()
check(str(A.g.CVARS.Sound_EnableSoundWhenGameIsInBG) == '0' and A.ns.db.paoloBG is None, 'he\'s done: off again, as it was')
fresh()
A.g.CVARS.Sound_EnableSoundWhenGameIsInBG = '1'
CE.Event('wipe')
secs(2.5)
check(A.ns.db.paoloBG is None, 'already on: left alone')
till_down()
check(str(A.g.CVARS.Sound_EnableSoundWhenGameIsInBG) == '1', 'and still on after')
A.g.CVARS.Sound_EnableSoundWhenGameIsInBG = '0'
# the game closed in the middle of a call: back as it was at the next login
A.ns.db.paoloBG = '0'
A.g.CVARS.Sound_EnableSoundWhenGameIsInBG = '1'
A.g.FIRE('PLAYER_ENTERING_WORLD')
check(str(A.g.CVARS.Sound_EnableSoundWhenGameIsInBG) == '0' and A.ns.db.paoloBG is None, 'the game closed while he talked: back off at the next login')
secs(6)

# ---- hang up: 20 piotte; the voice stops, the phone goes; not enough piotte: a red line, he goes on
fresh()
CE.Event('asta_vendi')
secs(2.5)
h = call().handle
btn = phone().hang
bal = int(A.ns.Tombola.Balance())
_bal = A.ns.Tombola.Balance
A.ns.Tombola.Balance = A.lua.eval('function() return 5 end')
btn.Click(btn)
A.ns.Tombola.Balance = _bal
check(str(call().phase) == 'talk' and 'piotte' in str(phone().why.text) and h not in list(A.g.STOPPED.values()),
      'five piotte: he goes on, a red line on the phone (%s)' % phone().why.text)
btn.Click(btn)
check(top() == 'Chiamata finita' and h in list(A.g.STOPPED.values()), '"Attacca" with the piotte: his voice stops')
check(int(A.ns.Tombola.Balance()) == bal - 20, 'twenty piotte (%d)' % (bal - int(A.ns.Tombola.Balance())))
lines = [str(A.ns.Tombola.LedgerText(x)) for x in A.ns.Tombola.Ledger().values()]
check('Attaccato in faccia a Er Paolo' in lines, 'in the scontrini: "Attaccato in faccia a Er Paolo"')
check(till_down(5) and str(A.g.CVARS.Sound_EnableSoundWhenGameIsInBG) == '0', 'the phone goes down, the background sound as it was')
# the capo's test: free
A.g.SlashCmdList.ERPATTO('paolo pesca')
secs(2.5)
bal = int(A.ns.Tombola.Balance())
btn.Click(btn)
check(int(A.ns.Tombola.Balance()) == bal and top() == 'Chiamata finita', 'hanging up on the capo\'s test: free')
till_down(5)

# ---- only the capo tries the calls
B.g.SlashCmdList.ERPATTO('paolo')
B.g.SlashCmdList.ERPATTO('paolo bg_danno')
check(B.g.ErPattoCellulare is None or not B.g.ErPattoCellulare.shown, 'Pietro (not the capo): /patto paolo rings nothing')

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

# ---- killed by an enemy player out of the battlegrounds: "alleanza"; in a battleground: nothing
fresh()
A.lua.execute('INSTANCE_KIND = "pvp"')
A.ns.Fire('MyDeath', 'pvp', 'Ganker')
check(CE.Pending() is None, 'killed by a player in a battleground: nothing')
A.g.INSTANCE_KIND = None
A.ns.Fire('MyDeath', 'pvp', 'Ganker')
secs(2.5)
check(up() and voices()[-1].endswith('alleanza.ogg'), 'killed by an enemy player in the world: "alleanza"')
till_down()
# ---- by one of a lower level than mine: "pvp_basso"; higher, or a skull: "alleanza"
oldLv = A.g.P_LEVEL
A.g.P_LEVEL = 30
myLv = 30
fresh()
A.ns.Fire('MyDeath', 'pvp', 'Pischello', myLv - 1)
secs(2.5)
check(up() and voices()[-1].endswith('pvp_basso.ogg'), 'killed in the world by one a level below (%d): "pvp_basso"' % (myLv - 1))
till_down()
fresh()
A.ns.Fire('MyDeath', 'pvp', 'Grosso', myLv + 3)
secs(2.5)
check(up() and voices()[-1].endswith('alleanza.ogg'), 'by one above: "alleanza"')
till_down()
fresh()
A.ns.Fire('MyDeath', 'pvp', 'Teschio', -1)
secs(2.5)
check(up() and voices()[-1].endswith('alleanza.ogg'), 'by a skull (??): "alleanza"')
till_down()
# its day already used: the usual one
fresh()
A.ns.Fire('MyDeath', 'pvp', 'Pischello', myLv - 2)
secs(2.5); till_down()
secs(CE.GAP + 5)
A.ns.Fire('MyDeath', 'pvp', 'Pischello', myLv - 2)
secs(2.5)
check(up() and voices()[-1].endswith('alleanza.ogg'), 'a second one below me the same day: "alleanza"')
till_down()
A.g.P_LEVEL = oldLv

# ---- three enemy players killed in the world in a quarter of an hour; two, a pause, one: no
fresh()
A.ns.Fire('MyWorldKills', 2)
secs(1000)
A.ns.Fire('MyWorldKills', 1)
check(CE.Pending() is None and not up(), 'two kills, and one more twenty minutes later: nothing')
A.ns.Fire('MyWorldKills', 1); A.ns.Fire('MyWorldKills', 1)
secs(2.5)
check(up() and voices()[-1].endswith('pvp_tre.ogg'), 'three in a quarter of an hour: "pvp_tre"')
till_down()

# ---- a battleground lost: Warsong Gulch, Arathi Basin; another one lost: nothing
A.lua.execute('''BG_NAME = "Warsong Gulch"
GetInstanceInfo = function() return BG_NAME, "pvp" end
for i = 1, 20 do BG_ROWS[i] = { name = "Uno" .. i, damageDone = 1000 * i, healingDone = 500 * i } end''')
for bgname, call_id in (('Warsong Gulch', 'bg_wsg'), ('Arathi Basin', 'bg_ab')):
    fresh()
    A.g.BG_NAME = bgname
    A.g.INSTANCE_KIND = 'pvp'
    A.ns.Fire('J_BG', False, 900)
    secs(3)
    A.g.INSTANCE_KIND = None
    secs(4)
    check(voices()[-1].endswith(call_id + '.ogg'), '%s lost: "%s"' % (bgname, call_id))
    till_down()
fresh()
A.g.BG_NAME = 'Warsong Gulch'
A.g.INSTANCE_KIND = 'pvp'
A.ns.Fire('J_BG', True, 900)
secs(3)
check(CE.Pending() is None, 'Warsong Gulch won (and not first in anything): nothing')
A.g.BG_NAME = 'Alterac Valley'
A.ns.Fire('J_BG', False, 900)
secs(3)
check(CE.Pending() is None, 'another battleground lost: nothing')
A.lua.execute('BG_NAME = "Warsong Gulch"; BG_ROWS[7] = { name = "Dario", damageDone = 999999, healingDone = 1 }')
A.ns.Fire('J_BG', False, 900)
secs(3)
check(str(CE.Pending()) == 'bg_danno', 'lost, but the most damage: the damage one, not both')
A.g.INSTANCE_KIND = None
till_down(60)
A.g.GetInstanceInfo = None

# ---- an hour in the same dungeon, once a run; a wipe and the run back don't start it again; another dungeon does
fresh()
A.lua.execute('INSTANCE_KIND = "party"; DGN = "The Deadmines"; GetInstanceInfo = function() return DGN, INSTANCE_KIND end')
A.g.FIRE('PLAYER_ENTERING_WORLD')
secs(1800)
A.g.INSTANCE_KIND = None; A.g.FIRE('PLAYER_ENTERING_WORLD')     # dead, out as a ghost
secs(300)
A.g.INSTANCE_KIND = 'party'; A.g.FIRE('PLAYER_ENTERING_WORLD')  # back in
secs(600)
check(not up() and not (book() and book().ev and book().ev.dungeon_ora), 'forty-five minutes, a run back in the middle: nothing yet')
secs(1000)
check(book() and book().ev and book().ev.dungeon_ora, 'more than an hour in the same dungeon, a run back included: "dungeon_ora"')
till_down()
A.ns.db.paolo = None
secs(130)
check(not (book() and book().ev and book().ev.dungeon_ora), 'the same run: not again')
A.g.INSTANCE_KIND = None; A.g.FIRE('PLAYER_ENTERING_WORLD')
secs(1000)                                                       # out for long
A.g.INSTANCE_KIND = 'party'; A.g.FIRE('PLAYER_ENTERING_WORLD')
check(A.ns.Cellulare.Dungeon().called is None, 'out for a quarter of an hour and back: a new run')
A.g.DGN = 'Shadowfang Keep'; A.g.FIRE('PLAYER_ENTERING_WORLD')
check(str(A.ns.Cellulare.Dungeon().name) == 'Shadowfang Keep', 'another dungeon: a new run')
A.g.INSTANCE_KIND = None; A.g.FIRE('PLAYER_ENTERING_WORLD')
A.g.GetInstanceInfo = None
secs(5)

# ---- an epic that binds when equipped; a soulbound epic or a blue one: nothing
fresh()
A.lua.execute('''ITEMS = { [1] = { "Bindy", 4, 2, "INVTYPE_CHEST" }, [2] = { "Soully", 4, 1, "INVTYPE_CHEST" }, [3] = { "Bluey", 3, 2, "INVTYPE_HEAD" } }
GetItemInfo = function(x) local i = ITEMS[x] if i then return i[1], "link", i[2], 50, 45, "Armor", "Plate", 1, i[4], 0, 0, 4, 4, i[3] end end''')
A.ns.J.Get().firstEpic = A.lua.table_from({'at': 1, 'n': 'Old'})
A.ns.Fire('J_Item', 2, 4, 1, 'loot', 2)
A.ns.Fire('J_Item', 3, 3, 1, 'loot', 3)
secs(2)
check(CE.Pending() is None and not up(), 'a soulbound epic, a blue: nothing')
A.ns.Fire('J_Item', 1, 4, 1, 'loot', 1)
secs(2.5)
check(up() and voices()[-1].endswith('boe.ogg'), 'an epic that binds when equipped: "boe"')
till_down()

# ---- something sold at the auction house: more than 20 gold
fresh()
A.ns.Fire('AuctionSold', 185000, 100000)
check(CE.Pending() is None and not up(), 'a sale of 19 gold and a half (18,5 after the cut): nothing')
A.ns.Fire('AuctionSold', 195000, 150000)
secs(2.5)
check(up() and voices()[-1].endswith('asta_vendi.ogg'), 'a sale of 20 gold and a half (19,5 after the cut): "asta_vendi"')
till_down()

# ---- drunk: the game's line
fresh()
A.g.FIRE('CHAT_MSG_SYSTEM', 'You feel sober again.')
check(CE.Pending() is None and not up(), '"You feel sober again": nothing')
A.g.FIRE('CHAT_MSG_SYSTEM', 'You feel tipsy.  Whee!')
secs(2.5)
check(up() and voices()[-1].endswith('drink.ogg'), '"You feel tipsy": "drink"')
till_down()

# ---- a ridiculous death: killed by something far below too
fresh()
A.ns.Fire('MyDeath', 'pischello', 'Rabbit')
secs(2.5)
check(up() and voices()[-1].endswith('scemo.ogg'), 'killed by a rabbit: "scemo"')
till_down()
fresh()
A.ns.Fire('MyDeath', 'mostro', 'Defias Pillager')
check(CE.Pending() is None, 'killed by a mob: nothing')

# ---- three duels lost in a row; a win breaks the row; an hour between two breaks it too
fresh()
A.ns.Fire('J_Duel', 'Pietro', False); A.ns.Fire('J_Duel', 'Pietro', False)
A.ns.Fire('J_Duel', 'Pietro', True)
A.ns.Fire('J_Duel', 'Pietro', False)
check(CE.Pending() is None and not up(), 'lost two, won one, lost one: nothing')
A.ns.Fire('J_Duel', 'Pietro', False)
secs(3700)
A.ns.Fire('J_Duel', 'Pietro', False)
check(CE.Pending() is None and not up(), 'two lost, an hour, one lost: nothing')
A.ns.Fire('J_Duel', 'Gina', False); A.ns.Fire('J_Duel', 'Pietro', False)
secs(2.5)
check(not up() and str(CE.Pending()) == 'duelli_persi', 'three lost in a row: he waits for the duel\'s clip to end')
secs(14)
check(up() and voices()[-1].endswith('duelli_persi.ogg'), 'then "duelli_persi"')
till_down()

# ---- at the cap with half the bar (cap 40: 40 and a half)
fresh()
A.lua.execute('''MY_LV, MY_XP = 40, 100
UnitLevel = function() return MY_LV end
UnitXP = function() return MY_XP end
UnitXPMax = function() return 1000 end''')
A.lua.execute('''LIFTED = nil''')
A.ns.MyStatus = A.lua.eval('''function(orig) return function()
  local c = {} for k, v in pairs(orig() or {}) do c[k] = v end
  c.cap, c.started, c.lifted = 40, true, LIFTED
  return c end end''')(A.ns.MyStatus)
A.g.FIRE('PLAYER_XP_UPDATE', 'player')
secs(20)   # (the test's jump to level 40 is a ding: its clip plays first)
A.g.FIRE('PLAYER_XP_UPDATE', 'player')
check(CE.Pending() is None, 'at the cap, a tenth of the bar: nothing')
A.ns.Cellulare.Clear()
A.ns.db.paolo = None
A.g.MY_LV = 39; A.g.MY_XP = 900
A.g.FIRE('PLAYER_XP_UPDATE', 'player')
check(CE.Pending() is None, 'under the cap: nothing')
A.g.MY_LV = 40; A.g.MY_XP = 100
secs(20)
A.g.MY_LV = 40; A.g.MY_XP = 520
A.g.FIRE('PLAYER_XP_UPDATE', 'player')
secs(2.5)
check(up() and voices()[-1].endswith('cap_meta.ogg'), 'cap 40, at 40 and a half: "cap_meta"')
till_down()
A.g.LIFTED = True
A.ns.db.paolo = None
A.g.FIRE('PLAYER_XP_UPDATE', 'player')
check(CE.Pending() is None, 'the cap lifted: nothing')

# ---- alone at random: only out of any group
fresh()
CE.SOLO_CHANCE = 1
A.lua.execute('IsInGroup = function() return true end')
secs(61)
check(not (book() and book().ev and book().ev.solo_caso), 'in a group: never')
A.lua.execute('IsInGroup = function() return false end')
secs(61)
check(book() and book().ev and book().ev.solo_caso, 'alone, the chance comes: "solo_caso"')
till_down()
CE.SOLO_CHANCE = 0

# ---- the ding: a minute later, to who dinged, if he has a call
fresh()
CE.DINGS.dario = 'ding_cortello'
A.ns.Fire('MyDing', 31)
secs(50)
check(not up(), 'the ding: not at once')
secs(15)
check(up() or (book() and book().ev and book().ev.ding_cortello), 'a minute later: his call')
till_down()
fresh()
CE.DINGS.dario = None
A.ns.Fire('MyDing', 32)
secs(70)
check(not (book() and book().ev and book().ev.ding_cortello), 'who has no call: nothing')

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
A.g.GROUPED = True; A.ns.Cellulare.CheckAlone()    # in a group till now
A.g.GROUPED = False; A.ns.Cellulare.CheckAlone()   # alone from now
rang = None
for _ in range(200):
    secs(10)
    if book() and book().ev and book().ev.solo: rang = book().ev.solo; break
check(rang is not None and 1800 <= rang - (T[0] - 10 * _ - 10) <= 1900, 'half an hour alone with two of the patto on: "solo" (after %s s)' % (rang and int(rang - (T[0] - 10 * _ - 10))))
till_down()
A.g.GROUPED = True
secs(61)
fresh()
secs(1900)
check(not (book() and book().ev and book().ev.solo), 'in a group with one of them: nothing')
A.g.GROUPED = False
fresh()
A.lua.execute('IsInGroup = function() return true end')
secs(1900)
check(not (book() and book().ev and book().ev.solo), 'in a group of strangers: not alone, nothing')
A.lua.execute('IsInGroup = function() return false end')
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

# ---- li squilli: a friend pays 25 piotte, Er Paolo calls you with one of his notes, "da" the friend
def notes(c, *ids):
    c.ns.Cellulare.SQUILLI = c.lua.table_from([c.lua.table_from({'id': i, 'n': 'Nota ' + i, 's': 4}) for i in ids])
    c.ns.Cellulare.SyncPhone()
def rich(c, n):
    b = c.ns.Tombola.Book()
    for _ in range(4):
        if c.ns.Tombola.Balance() == n: break
        b.carry = (b.carry or 0) + n - c.ns.Tombola.Balance() + (1000 if c.ns.Tombola.Balance() == 0 else 0)
SZB = B.ns.Sfizi
def wait_free(limit=120):
    for _ in range(limit * 4):
        if SZB.BusyTill(B.ns.state.members['Player-1-AAA']) is None and not up(): return True
        secs(0.25)
    return False
for _k, _v in CE.CALLS.items(): _v.n = 0   # (Er Paolo's own calls quiet: three in the morning is still on)
fresh()
notes(A, 'n1', 'n2'); notes(B, 'n1', 'n2', 'n3')
secs(10)
check(int(B.ns.state.members['Player-1-AAA'].ph or -1) == 3, "Dario's record: the phone on, two notes known (ph %s)" % B.ns.state.members['Player-1-AAA'].ph)
rich(B, 300); rich(A, 300)
secs(30)   # (the last call ended a moment ago: a squillo waits a bit after one)
bal = B.ns.Tombola.Balance()
r = R(SZB.Squillo('Player-1-AAA', 'n2'))
check(r[0] is True and B.ns.Tombola.Balance() == bal - 25, 'Pietro sends Dario a squillo: 25 piotte (%s, %s)' % (r[1], bal - B.ns.Tombola.Balance()))
secs(1)
check(up() and 'Pietro' in str(getattr(phone(), 'from').text) and top() == 'Chiamata in arrivo', 'Dario\'s phone rings at once: Er Paolo, "da Pietro" (%s)' % getattr(phone(), 'from').text)
secs(2.5)
check(voices()[-1].endswith('squilli\\n2.ogg'), 'the note Pietro chose (%s)' % voices()[-1])
check(book() is None or (book().n or 0) == 0, "not counted against Er Paolo's own calls")
till_down()
lines = [str(B.ns.Tombola.LedgerText(x)) for x in B.ns.Tombola.Ledger().values()]
check('Squillo a Dario' in lines, 'in Pietro\'s scontrini: "Squillo a Dario"')
A.ns.Cellulare.TakeSquilli(); secs(3)
check(not up(), 'it rang: never again (the record read again)')
r = R(SZB.Squillo('Player-1-BBB', 'n1'))
check(r[0] is False and 'te stesso' in str(r[1]), 'to himself: no (%s)' % r[1])
r = R(SZB.Squillo('Player-1-AAA', 'n3'))
check(r[0] is False and 'nota' in str(r[1]), "a note Dario's addon doesn't know: no (%s)" % r[1])
# his phone busy: a squillo just sent to him, or Er Paolo talking to him: the sender is told, nothing paid
bal = B.ns.Tombola.Balance()
r = R(SZB.Squillo('Player-1-AAA', 'n1'))
check(r[0] is False and 'impegnato' in str(r[1]) and B.ns.Tombola.Balance() == bal, 'right after Pietro\'s squillo: "Er cellulare de Dario è impegnato" (%s)' % r[1])
check(wait_free(), 'free again once it has rung')
give('pesca', s=4)
A.ns.db.paolo = None
CE.Event('pesca')
secs(1.5)
r = R(SZB.Squillo('Player-1-AAA', 'n1'))
check(up() and r[0] is False and 'impegnato' in str(r[1]), 'Er Paolo talking to Dario: impegnato too (%s)' % r[1])
check(till_down(), 'Er Paolo\'s own call goes on and ends')
secs(2)
# right after a call: the squillo is sent, and waits the pause on his side
r = R(SZB.Squillo('Player-1-AAA', 'n1'))
r2 = R(SZB.Squillo('Player-1-AAA', 'n1'))
check(r[0] is True and r2[0] is False, 'two clicks: one squillo (%s / %s)' % (r[1], r2[1]))
secs(10)
check(not up() and len(list(A.ns.Cellulare.SqBook().q.values())) == 1, 'the squillo waits: not right after a call')
for _ in range(120):
    if up(): break
    secs(0.25)
check(up() and 'Pietro' in str(getattr(phone(), 'from').text), 'then it rings')
# hanging up a squillo: 20 piotte, as any call
secs(2.5)
bal = int(A.ns.Tombola.Balance())
phone().hang.Click(phone().hang)
check(int(A.ns.Tombola.Balance()) == bal - 20 and top() == 'Chiamata finita', 'hanging up on a squillo: 20 piotte (%s, %s, %s)' % (bal - int(A.ns.Tombola.Balance()), top(), phone().why.text))
secs(2)
check(int(B.ns.state.members['Player-1-AAA'].pb or 0) == 0, 'hung up: his record says the phone is free again')
till_down()
# in combat: it waits; out of it, it rings
wait_free()
A.g.COMBAT = True
secs(31)
r = R(SZB.Squillo('Player-1-AAA', 'n1'))
secs(5)
check(r[0] is True and not up(), 'Dario fights: the squillo waits')
A.g.COMBAT = False; A.g.FIRE('PLAYER_REGEN_ENABLED')
secs(2)
check(up(), 'out of the fight: it rings')
till_down()
# the phone off: nobody can send him one
A.ns.Cellulare.Command('no')
secs(10)
r = R(SZB.Squillo('Player-1-AAA', 'n1'))
check(r[0] is False and 'spento' in str(r[1]) and int(B.ns.state.members['Player-1-AAA'].ph) == 0, 'Dario switched his phone off: no (%s)' % r[1])
A.ns.Cellulare.Command('sì')
secs(10)
check(int(B.ns.state.members['Player-1-AAA'].ph) == 3, 'on again: ph back')
# Gina (logged off a while ago): not on; an old addon: no phone
r = R(SZB.Squillo('Player-1-CCC', 'n1'))
check(r[0] is False and 'collegato' in str(r[1]), 'Gina is not on: no (%s)' % r[1])
B.ns.state.members['Player-1-AAA'].ph = None
r = R(SZB.Squillo('Player-1-AAA', 'n1'))
check(r[0] is False and 'vecchio' in str(r[1]), 'an addon without the phone: no (%s)' % r[1])
B.ns.state.members['Player-1-AAA'].ph = 3
# a squillo more than a day old in a record: never
old = A.lua.table_from({'k': 'sq', 'at': int(T[0]) - 90000, 'o': 'Player-1-AAA', 'n': 'n1'})
A.ns.state.members['Player-1-BBB'].sz = A.lua.table_from([old])
A.ns.Cellulare.TakeSquilli(); secs(3)
check(not up(), 'a squillo a day old: never rings')
# in my record: the squilli after the other sfizi, four at most (an old addon keeps the first eight)
jb = [B.lua.table_from({'k': 'jb', 'at': int(T[0]) - 1000 - 20 * i, 's': 'k1'}) for i in range(8)]   # (each after the one before ended)
B.ns.P.UpdateSelf(B.ns.state, B.ns.recordGuid, B.lua.table_from({'sz': B.lua.table_from(jb)}), 'sfide')
done0 = set(str(k) for k in A.ns.Cellulare.SqBook().done.keys())
for i in range(5):
    wait_free()
    secs(6)
    SZB.Squillo('Player-1-AAA', 'n1')
ks = [str(x.k) for x in B.rec().sz.values()] if hasattr(B, 'rec') else [str(x.k) for x in B.ns.MyRecord().sz.values()]
check(ks == ['jb'] * 8 + ['sq'] * 4, 'my record: the eight others first, then the last four squilli (%s)' % ks)
secs(3)
seen = [str(x.k) for x in A.ns.state.members['Player-1-BBB'].sz.values()]
check(seen == ['jb'] * 8 + ['sq'] * 4, 'Dario reads all twelve (%s)' % seen)
# they ring one after the other, never two together
together = False
for _ in range(400):
    secs(1)
rang = set(str(k) for k in A.ns.Cellulare.SqBook().done.keys()) - done0
check(len(rang) == 5 and len(list(A.ns.Cellulare.SqBook().q.values())) == 0, 'the five ring, one after another (%d)' % len(rang))
# the page: "Lo squillo", a chi (who's on with the phone on: not Gina, not me), che, and the button
wait_free()
secs(40)
B.ns.UI.Show('botteghino'); B.ns.Botteghino.Show('sfizi'); B.ns.UI.Refresh()
pg = B.ns.UI._views.botteghino.sfizi
check(pg.sqBox.shown and 'Squillo' not in str(pg.sqNow.text) and 'Dario' in str(pg.sqNow.text), 'the box, with my last one (%s)' % pg.sqNow.text)
pg.sqWho.GetScript(pg.sqWho, 'OnClick')(pg.sqWho)
ch = B.g.ErPattoChoose
names = [str(r.text.text) for r in ch.rows.values() if r.shown]
check(len(names) >= 2 and 'Dario' in names[0] and not any('Pietro' in n for n in names) and any('Gina' in n and 'scollegato' in n for n in names[1:]),
      'a chi: the list always opens, Dario first, the others in grey with why (Gina scollegata), not me (%s)' % names)
row = [r for r in ch.rows.values() if r.shown and 'Gina' in str(r.text.text)][0]
row.GetScript(row, 'OnClick')(row)
st = str(B.ns.UI._views.botteghino.status.text)
check('collegat' in st, 'choosing Gina: the red line says why at once (%s)' % st)
pg.sqWho.GetScript(pg.sqWho, 'OnClick')(pg.sqWho)
row = [r for r in ch.rows.values() if r.shown][0]
row.GetScript(row, 'OnClick')(row)
pg.sqWhat.GetScript(pg.sqWhat, 'OnClick')(pg.sqWhat)
names = [str(r.text.text) for r in ch.rows.values() if r.shown]
check(len(names) == 3, 'che: the three notes (%s)' % names)
row = [r for r in ch.rows.values() if r.shown and 'n1' in str(r.text.text)][0]
row.GetScript(row, 'OnClick')(row)
bal = B.ns.Tombola.Balance()
pg.sqGo.Click(pg.sqGo)
st = str(B.ns.UI._views.botteghino.status.text)
check(B.ns.Tombola.Balance() == bal - 25 and 'Dario' in st, 'Fallo squillà: 25 piotte, the line says so (%s)' % st)
for _ in range(120):
    if up(): break
    secs(0.25)
check(up() and voices()[-1].endswith('squilli\\n1.ogg'), "and Dario's phone rings")
till_down()
# only the capo tries them, free: /patto paolo <nota> rings his own phone; not for the others
nB = len([x for x in B.g.SOUNDS.values() if 'squilli' in str(x)])
B.g.SlashCmdList.ERPATTO('paolo n1')
secs(3)
check(len([x for x in B.g.SOUNDS.values() if 'squilli' in str(x)]) == nB and not (B.g.ErPattoCellulare and B.g.ErPattoCellulare.shown), 'Pietro (not the capo) can\'t try them')
bal = A.ns.Tombola.Balance()
A.g.SlashCmdList.ERPATTO('paolo n2')
secs(2.5)
check(up() and voices()[-1].endswith('squilli\\n2.ogg') and A.ns.Tombola.Balance() == bal, 'the capo tries one: his phone, free')
till_down()
# the capo sends one for free, to test it on the others: /patto squillo <nome> [nota], and in test mode
def bphone():
    f = B.g.ErPattoCellulare
    return f if f is not None and f.shown else None
def b_down():
    for _ in range(300):
        if not bphone(): return True
        secs(0.25)
    return False
b_down()
balA = A.ns.Tombola.Balance()
A.g.SlashCmdList.ERPATTO('squillo pietro n1')
for _ in range(40):
    if bphone(): break
    secs(0.25)
check(bphone() is not None and 'Dario' in str(getattr(bphone(), 'from').text) and A.ns.Tombola.Balance() == balA,
      "/patto squillo pietro n1: Pietro's phone rings, da Dario, and the capo pays nothing (%s)" % (A.ns.Tombola.Balance() - balA))
b_down(); secs(40)
A.g.SlashCmdList.ERPATTO('squillo er pietro')
for _ in range(40):
    if bphone(): break
    secs(0.25)
check(bphone() is not None, '/patto squillo er pietro, no note: one at random')
b_down(); secs(40)
balB = B.ns.Tombola.Balance()
B.g.SlashCmdList.ERPATTO('squillo dario n1')
secs(3)
check(not up() and B.ns.Tombola.Balance() == balB, "Pietro (not the capo): no free squillo")
b_down(); secs(40)
spentA = int(A.ns.Tombola.Book().spent or 0)
A.ns.db.opts.testMode = True
r = R(A.ns.Sfizi.Squillo('Player-1-BBB', 'n2'))
for _ in range(40):
    if bphone(): break
    secs(0.25)
rang = bphone() is not None
A.ns.db.opts.testMode = False
check(r[0] is True and rang and int(A.ns.Tombola.Book().spent or 0) == spentA, 'test mode, a friend chosen: his phone rings for real, free (%s %s)' % (r, int(A.ns.Tombola.Book().spent or 0) - spentA))
A.ns.db.opts.testMode = True
b_down()
r = R(A.ns.Sfizi.Squillo(None, 'n2'))
check(r[0] is True and up(), 'test mode, nobody chosen: the capo\'s own phone')
till_down()
A.ns.db.opts.testMode = False
# to himself: his own phone
A.g.SlashCmdList.ERPATTO('squillo dario n2')
secs(2.5)
check(up() and voices()[-1].endswith('squilli\\n2.ogg') and 'Dario' in str(getattr(phone(), 'from').text), '/patto squillo dario (himself): his own phone')
till_down()
A.g.SlashCmdList.ERPATTO('squillo io')
secs(2.5)
check(up(), '/patto squillo io: the same, a note at random')
till_down()
check(not A.errors(), 'no errors with li squilli: ' + str(A.errors()[:3]))

media = os.path.join(ADDON, 'Media', 'paolo')
import subprocess
missing, wrong = [], []
for k, (n, ss) in SHIPPED.items():
    for i in range(1, n + 1):
        f = os.path.join(media, k + (str(i) if i > 1 else '') + '.ogg')
        if not os.path.exists(f): missing.append(f); continue
        d = float(subprocess.run(['ffprobe', '-v', 'error', '-show_entries', 'format=duration', '-of', 'csv=p=0', f], capture_output=True, text=True).stdout or 0)
        if not (len(ss) >= i and ss[i - 1] >= d and ss[i - 1] - d < 1.5): wrong.append((k, ss, round(d, 1)))
check(not missing and not wrong, 'every voice of the table is there, with its seconds (%s %s)' % (missing, wrong))
# li squilli: each note there, as loud as the calls, with its seconds
sqm = os.path.join(media, 'squilli')
bad = []
for i, n, sec in SHIPPED_SQ:
    f = os.path.join(sqm, i + '.ogg')
    if not os.path.exists(f): bad.append((i, 'missing')); continue
    d = float(subprocess.run(['ffprobe', '-v', 'error', '-show_entries', 'format=duration', '-of', 'csv=p=0', f], capture_output=True, text=True).stdout or 0)
    if not (sec >= d and sec - d < 1.5): bad.append((i, sec, round(d, 1)))
check(len(SHIPPED_SQ) == 8 and not bad, 'eight squilli, each with its file and its seconds (%s)' % (bad or [n for _, n, _ in SHIPPED_SQ]))
on = sorted(k for k, (n, _) in SHIPPED.items() if n > 0)
check(len(on) == 30, 'thirty calls with a voice: ' + ', '.join(on))
check(all(v in SHIPPED and SHIPPED[v][0] == 1 for v in A.lua.eval('function(t) local o = {} for _, v in pairs(t) do o[#o + 1] = v end return o end')(CE.DINGS).values()), 'each ding of the table has its voice')

check(not A.errors(), 'no errors: ' + str(A.errors()[:3]))
print('\ntest_paolo: %d failures' % len(fails))
