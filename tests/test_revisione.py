# what a review of the whole code found (dic 2026), each error played again: the guard's note over the gogna's list,
# the guild that refuses, la schedina closed too early, the seventh sfida and the seventh caciara, a caciara called off
from lupa.lua51 import LuaRuntime
import os, random, re, time
random.seed(7)
# the PCs' own clock (some hours are told by it): Rome's, as the patto's
os.environ['TZ'] = 'Europe/Rome'
time.tzset()
ADDON = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
os.chdir(os.path.join(ADDON, 'tests'))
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
        self.ns = self.lua.table()
        load = self.lua.eval('function(s, n) local f, e = loadstring(s, n); if not f then error(e) end; return f end')
        for f in FILES: load(open(os.path.join(ADDON, f)).read(), f)("ErPatto", self.ns)
        self.ns.Tombola.SIX_AT = 0
        self.g = self.lua.globals()
        self.g.P_GUID, self.g.P_NAME = guid, name
        self.guid, self.name = guid, name
    def login(self, t):
        self.g.NOWV = t
        self.g.FIRE('ADDON_LOADED', 'ErPatto'); self.g.FIRE('PLAYER_LOGIN'); self.g.FIRE('PLAYER_ENTERING_WORLD')
    def texts(self): return [str(x) for x in self.g.VISIBLE_TEXTS().values()]
    def errors(self):
        logs = [str(x) for x in self.g.ErPattoDB.log.values() if '[Errore]' in str(x)]
        return logs + list(self.g.ERRORS.values())
clients = []
T = [START + 86400]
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
def secs(s): step(int(s / 0.25))
def patto(*who):
    clients.clear(); T[0] += 3600
    cs = [Client('Player-1-%s' % g, n) for g, n in who]
    clients.extend(cs)
    for c in cs: c.login(T[0])
    A = cs[0]
    A.ns.CreatePatto(A.lua.table_from({'name': 'P', 'start': START, 'teamIndex': 1, 'teams': A.lua.table_from({1: A.lua.table_from({'name': 'I', 'hours': 30})})}))
    for c in cs[1:]: c.ns.JoinPatto(str(A.ns.state.code))
    secs(150)
    return cs
GNOMO, PIETRO, MUTANDA = ('AAA', 'Er Gnomo'), ('BBB', 'Er Pietro'), ('CCC', 'Er Mutanda')

# ---- the Stormwind guard seen: her duelli a la gogna stay
A, B = patto(GNOMO, PIETRO)
B.ns.P.UpdateSelf(B.ns.state, B.ns.recordGuid, B.lua.table_from({'gd': B.lua.table_from({1: B.lua.table_from({'id': 'duel1', 'to': 'Player-1-AAA', 'at': T[0]})})}), 'sfide'); secs(20)
B.lua.execute("""local og, on, ol = UnitGUID, UnitName, UnitLevel
UnitGUID = function(u) if u == "mouseover" then return "Creature-0-1465-0-2105-68-000043F59F" end return og(u) end
UnitName = function(u) if u == "mouseover" then return "Stormwind City Guard" end return on(u) end
UnitLevel = function(u) if u == "mouseover" then return 55 end return ol(u) end UnitClassification = function() return "elite" end""")
B.g.FIRE('UPDATE_MOUSEOVER_UNIT'); secs(120)
for c in (A, B):
    r = c.ns.state.members['Player-1-BBB']
    check(r.gd and r.gd[1] and str(r.gd[1].id) == 'duel1' and r.gu and int(r.gu.l) == 55, '%s: the gogna and the guard, each in its place' % c.name)
check(int(A.ns.Breccia.Finale().l) == 55, "and the guard's level reaches the friends")

# ---- the guild refuses the addon's messages: whispers, and the guild tried again only every three minutes
A, B = patto(GNOMO, PIETRO)
for c in clients:
    c.lua.execute('IsInGuild = function() return true end')
    c.g.GUILDNAME = 'G'; c.g.GUILDROSTER = c.lua.table_from([c.lua.table_from({'name': d.name, 'guid': d.guid, 'online': True}) for d in clients])
    c.lua.execute("""local old = C_ChatInfo.SendAddonMessage GTRY = 0
    C_ChatInfo.SendAddonMessage = function(p, t, k, tg) if k == "GUILD" then GTRY = GTRY + 1 return 11 end return old(p, t, k, tg) end""")
    c.ns.C.AskGuild()
secs(30)
for i in range(6): B.ns.P.UpdateSelf(B.ns.state, B.ns.recordGuid, B.lua.table_from({'lv': 20 + i}), 'level'); secs(60)
check(int(A.ns.state.members['Player-1-BBB'].lv) == 25, 'the guild refusing: her levels arrive by whisper')
check(B.g.GTRY < 60 and B.g.guildFails is None, 'and few tries at the guild (%d)' % B.g.GTRY)

# ---- la schedina: who comes back after the week is over waits for the friends' last numbers
A, B, C = patto(GNOMO, PIETRO, MUTANDA)
def dump(t): return {k: (dump(v) if hasattr(v, 'items') else v) for k, v in t.items()}
def back(c, d): return c.lua.table_from({k: (back(c, v) if isinstance(v, dict) else v) for k, v in d.items()})
TB = B.ns.Tombola; wk = int(TB.Week())
key, stat = [(str(q.key), str(q.stat)) for q in TB.Questions(wk).values() if isinstance(q.stat, str) and q.stat in ('q', 'dt', 'fi', 'tr', 'g', 'em', 'rk', 'ding', 'pt')][0]
A.ns.T.Bump(stat, 10); C.ns.T.Bump(stat, 3); secs(120)
check(TB.Bet(key, 'Player-1-CCC', 5), 'the bet on Er Mutanda'); secs(60)
saved = dump(B.g.ErPattoDB); clients.remove(B)
C.ns.T.Bump(stat, 100); secs(300)
T[0] = START + wk * 7 * 86400 + 3600
for c in clients: c.g.NOWV = T[0]
secs(5)
B2 = Client('Player-1-BBB', 'Er Pietro'); B2.g.ErPattoDB = back(B2, saved); clients.append(B2)
B2.lua.execute('GetXPExhaustion = function() return 5000 end'); B2.login(T[0]); secs(30)
check(B2.ns.Tombola.Book().weeks[wk] is None, 'half a minute in: the week not closed yet')
secs(200)
w = B2.ns.Tombola.Book().weeks[wk]
due = B2.ns.Tombola.Payout(wk, B2.ns.UI.Members(), B2.ns.Tombola.VotesOf(B2.ns.MyRecord(), wk))[0]
check(w is not None and int(w.w) == int(due) > 0, 'then closed on the real numbers: won %s of %s' % (w and w.w, due))

# ---- er capo changes a question while an old change drops out: the new one at once
A, = patto(GNOMO)
TB = A.ns.Tombola
T[0] = START + 40 * 7 * 86400; A.g.NOWV = T[0]; secs(5); TB.SwapQuestion('a')
T[0] += 2 * 7 * 86400; A.g.NOWV = T[0]; secs(5); wk = int(TB.Week())
TB.Questions(wk); r = TB.SwapQuestion('b')
check(r[0] and str(r[1].id) == {str(x.key): str(x.id) for x in TB.Questions(wk).values()}['b'], 'a question changed: seen at once')

# ---- the seventh sfida: refused, the first still on
for i in range(1, 9):
    A.ns.state.members['Player-1-F%02d' % i] = A.lua.eval('function(g, n) return { guid = g, name = n, lv = 20, up = GetServerTime(), stats = { t = {}, w = {} }, h2h = {}, alts = {}, sv = {} } end')('Player-1-F%02d' % i, 'Er Finto%d' % i)
A.ns.Tombola.Book().carry = 1000
sf = [A.ns.Sfide.Challenge(A.lua.table_from({'to': 'Player-1-F%02d' % i, 'k': 's', 'st': 'q', 's': 10})) for i in range(1, 8)]
check(all(x[0] for x in sf[:6]) and not sf[6][0] and 'già 6' in str(sf[6][1]), 'six sfide open, the seventh refused')
check(str(sf[0][1].id) in [str(x.id) for x in A.ns.MyRecord().sf.values()], 'and the first still in the record')
b0 = int(A.ns.Tombola.Balance()); T[0] += 9 * 86400; A.g.NOWV = T[0]; secs(40); A.ns.Sfide.Update()
check(int(A.ns.Tombola.Balance()) >= b0 + 60, 'never answered: the six stakes back')

# ---- a caciara called off by er capo: off for everybody, whatever the order the records are met in
bad = []
for k in range(5):
    A, B, C = patto(('AA%d' % k, 'Er Gnomo'), ('BB%d' % (k * 7 % 10), 'Er Pietro'), ('CC%d' % (k * 3 % 10), 'Er Mutanda'))
    e = B.ns.Lunario.Create(B.lua.table_from({'k': 'dg', 'n': 'Scarlet', 't': T[0] + 7200, 'd': 60}))[1]; secs(100)
    A.ns.Lunario.Cancel(e.id); secs(100)
    for c in clients:
        x = c.ns.Lunario.Find(e.id)
        if str(c.ns.Lunario.State(x)) != 'annullato' or str(x.by) != B.guid: bad.append((k, c.name, str(x.by)))
check(not bad, 'called off by er capo: off on every PC, and still its owner\'s %s' % bad)

# ---- the seventh caciara: refused, the first (with a bet on it) still there
A, B = patto(GNOMO, PIETRO)
L = A.ns.Lunario
mk = lambda i: L.Create(A.lua.table_from({'k': 'dg', 'n': 'Caciara %d' % i, 't': T[0] + 86400 * i, 'd': 60}))
ev = [mk(i) for i in range(1, 3)]; secs(100)
q = str(list(B.ns.Lunario.Qs(B.ns.Lunario.Find(ev[0][1].id)).values())[0])
B.ns.Lunario.Bet(ev[0][1].id, q, 'Player-1-AAA', 5)
ev += [mk(i) for i in range(3, 8)]; secs(100)
check(all(x[0] for x in ev[:6]) and not ev[6][0], 'six caciare to come, the seventh refused')
check('Caciara 1' in [str(e.n) for e in B.ns.Lunario.Events().values()], 'the first still there for who bet on it')
check(not any(c.errors() for c in clients), 'no errors')

# ---------------------------------------------------------------- the second look
# ---- bets on caciare: only the open ones count
A, B = patto(GNOMO, PIETRO); B.ns.Tombola.Book().carry = 1000; said = []
for d in range(6):
    r = A.ns.Lunario.Create(A.lua.table_from({'k': 'dg', 'n': 'Sera %d' % d, 't': T[0] + 1800, 'd': 30})); secs(60)
    for q in B.ns.Lunario.Qs(B.ns.Lunario.Find(r[1].id)).values(): said.append(B.ns.Lunario.Bet(r[1].id, str(q), 'Player-1-AAA', 1))
    T[0] += 86400
    for c in clients: c.g.NOWV = T[0]
    secs(60); B.ns.Lunario.SettleAll()
bk = {str(k): v for k, v in B.ns.Sfide.Store().book.items() if str(k).startswith('ev:')}
check(len(said) > 14 and all(x is True for x in said) and all(v.got is not None for v in bk.values()), '%d bets in a week, one evening at a time: all taken, all settled' % len(said))
r = A.ns.Lunario.Create(A.lua.table_from({'k': 'dg', 'n': 'Vota', 't': T[0] + 600, 'd': 15}))[1]; secs(100)
q = str(list(B.ns.Lunario.Qs(B.ns.Lunario.Find(r.id)).values())[0]); B.ns.Lunario.Bet(r.id, q, 'Player-1-AAA', 5); secs(30)
T[0] += 10800
for c in clients: c.g.NOWV = T[0]
secs(60); B.ns.Lunario.SettleAll(); b = B.ns.Sfide.Store().book['ev:%s:%s' % (r.id, q)]
B.ns.Lunario.Show(r.id); secs(1)
check(int(b.s) == 5 and int(b.got) == 5 and any('posta ridata' in t for t in B.texts()) and not any('hai perso' in t for t in B.texts()), 'nobody did it: the stake back, and the page says so')

# ---- a day clicked in the month: that day, at any hour
A, = patto(GNOMO); day0 = START + 30 * 86400; days = []
for h in (1, 5, 7, 9, 15, 23):
    T[0] = day0 + h * 3600; A.g.NOWV = T[0]
    p = A.ns.U.RomeParts(day0 + 20 * 3600)
    for more in (0, 3):
        A.ns.Lunario.OpenNew(A.ns.U.FromRome(p.year, p.month, p.day, 20, 0) + more * 86400)
        day = str(A.ns.U.Day(day0 + more * 86400 + 43200))
        days.append(any(t.endswith(day) for t in A.texts())); A.g.ErPattoAppuntamento.Hide(A.g.ErPattoAppuntamento)
check(all(days), 'the day clicked is the day of the window, from one in the night to eleven')

# ---- the week turning with everybody on: la schedina closed on the last numbers
A, B, C = patto(GNOMO, PIETRO, MUTANDA); TB = B.ns.Tombola
T[0] = START + 50 * 7 * 86400 + 3600
for c in clients: c.g.NOWV = T[0]
secs(100); wk = int(TB.Week())
key, stat = [(str(x.key), str(x.stat)) for x in TB.Questions(wk).values() if isinstance(x.stat, str)][0]
A.ns.T.Bump(stat, 10); C.ns.T.Bump(stat, 3); secs(120); TB.Bet(key, 'Player-1-CCC', 5); secs(100)
T[0] = START + wk * 7 * 86400 - 80
for c in clients: c.g.NOWV = T[0]
secs(60); C.ns.T.Bump(stat, 100); secs(500)
w = TB.Book().weeks[wk]; due = TB.Payout(wk, B.ns.UI.Members(), TB.VotesOf(B.ns.MyRecord(), wk))
check(w is not None and int(w.w) == int(due[0]) and int(w.w) > 0, 'he passed her a minute before the end: paid %s' % (w and w.w))

# ---- Er Bollettino waits for the friends' numbers
A, B = patto(GNOMO, PIETRO)
B.lua.eval('function(B) SHOWN = {} local o = B.Show B.Show = function(wk, t) SHOWN[#SHOWN + 1] = GetTime() return o(wk, t) end end')(B.ns.Bollettino)
B.ns.T.Bump('q', 5); secs(100); T[0] = START + int(B.ns.Tombola.Week()) * 7 * 86400 + 3600
dump = lambda t: {k: (dump(v) if hasattr(v, 'items') else v) for k, v in t.items()}
back = lambda c, d: c.lua.table_from({k: (back(c, v) if isinstance(v, dict) else v) for k, v in d.items()})
saved = dump(B.g.ErPattoDB); A.g.NOWV = T[0]
B2 = Client('Player-1-BBB', 'Er Pietro'); B2.g.ErPattoDB = back(B2, saved); clients[1] = B2
B2.lua.eval('function(B) SHOWN = {} local o = B.Show B.Show = function(wk, t) SHOWN[#SHOWN + 1] = GetTime() return o(wk, t) end end')(B2.ns.Bollettino)
B2.login(T[0]); t0 = B2.g.GetTime(); secs(90)
check(B2.g.SHOWN[1] is None and B2.g.ErPattoDB.titleWeeks[str(B2.ns.state.code)][int(B2.ns.Tombola.Week())] is None, 'a minute and a half: nothing shown, nothing written down')
secs(60)
check(B2.g.SHOWN[1] is not None and B2.g.SHOWN[1] - t0 >= 95 and B2.g.ErPattoDB.titleWeeks[str(B2.ns.state.code)][int(B2.ns.Tombola.Week())] is not None, 'then the bulletin, and the titles')

# ---- la bella's window: its own ten minutes
A, B = patto(GNOMO, PIETRO); S = B.ns.Sfide
mk = B.lua.eval('function(n, t) return { id = "serie1", n = n, last = { w = "Player-1-AAA", at = t } } end')
S.OfferRematch(mk(1, int(T[0]))); f = B.g.ErPattoRivincita; secs(300)
f.Hide(f); S.OfferRematch(mk(2, int(T[0]))); secs(560); one = bool(f.shown); secs(60)
check(one and not f.shown, "la bella: up for its ten minutes, not closed by the first loss's timer")

# ---- the capo's two clicks: for the one asked about
A, = patto(GNOMO)
mk = A.lua.eval('function(g, n, lv) return { guid = g, name = n, lv = lv, up = GetServerTime(), stats = { t = {}, w = {} }, h2h = {}, alts = {}, sv = {} } end')
for g, n, lv in (('X1', 'Er Uno', 30), ('X2', 'Er Due', 29)): A.ns.state.members['Player-1-' + g] = mk('Player-1-' + g, n, lv)
A.ns.UI.Show('capo'); secs(1)
row = [r for r in A.ns.UI._views.capo.rows.values() if str(r.ban.guid) == 'Player-1-X1'][0].ban
row.scripts.OnClick(row); A.ns.state.members['Player-1-X2'].lv = 31; A.ns.UI.Refresh(); moved = str(row.guid)
row.scripts.OnClick(row)
check(moved == 'Player-1-X2' and A.ns.state.members['Player-1-X1'] is not None and A.ns.state.members['Player-1-X2'] is not None, 'the list moved between the two clicks: nobody thrown out')
row.scripts.OnClick(row)
check(A.ns.state.members['Player-1-X2'] is None and A.ns.state.members['Player-1-X1'] is not None, 'the second click on the same one: out')

# ---- the page open isn't hidden and shown again (a box one writes in kept its keyboard)
A.ns.UI.Show('cap'); secs(1)
A.lua.eval('function(v) HID = 0 local o = v.Hide v.Hide = function(self) HID = HID + 1 return o(self) end end')(A.ns.UI._views.cap)
for _ in range(5): A.ns.UI.Refresh()
v = A.ns.UI._views
check(int(A.g.HID) == 0 and bool(v.cap.shown) and [str(k) for k in v if v[k].shown] == ['cap'], 'five refreshes: the page never hidden, and only that one shown')
A.ns.UI.Show('imp')
check(int(A.g.HID) >= 1 and [str(k) for k in v if v[k].shown] == ['imp'], 'another page: the first one goes')

# ---- a whole raid dead: the first eight, and how many more
A, = patto(GNOMO)
A.lua.eval('function(T) T.GroupDead = function() local n = {} for i = 1, 25 do n[i] = string.format("Er Mortaccio%02d", i) end return true, n end end')(A.ns.T)
A.ns.T.WatchWipe(); wp = A.ns.MyRecord().wp
check(int(wp.c) == 25 and str(wp.n).endswith('Er Mortaccio08 e artri 17'), 'a wipe of 25: %s' % wp.n)

# ---- the text for Discord: no icon codes
A, B = patto(GNOMO, PIETRO)
B.ns.UI.H.Mark = B.lua.eval('function() return "|A:nameplates-icon-elite-gold:16:16|a" end')
for x in ('q', 'dt', 'fi', 'g', 'tr', 'pt', 'dg', 'rk'): B.ns.T.Bump(x, 50)
secs(120)
check('nameplates' not in str(B.ns.Extras.ShareText()), 'the text to share: names and nothing else')
check(not any(c.errors() for c in clients), 'no errors in the second look')

# ---- er capo's test mode turned on and off: the friends' old deaths don't come out again as news, the fake ones go
A, B = patto(('AAA', 'Er Gnomo'), ('BBB', 'Er Pietro')) if 'patto' in globals() else (A, B)
A.ns.db.news = A.lua.table(); A.ns.Sfide.Update()
news = lambda: [str(x.t) for x in A.ns.News.List().values()]
B.ns.P.UpdateSelf(B.ns.state, B.ns.recordGuid, B.lua.table_from({'rip': B.lua.table_from([B.lua.table_from({'at': int(T[0]) - 5000 * k, 'l': 40, 'w': 'parole %d' % k, 'z': 'Westfall', 'k': 'Hogger'}) for k in range(1, 6)])}), 'rip')
secs(60); A.ns.Sfide.Update(); A.ns.db.news = A.lua.table()
for _ in range(2):
    A.ns.SetTestMode(True); A.ns.Sfide.Update(); secs(5); A.ns.SetTestMode(False); A.ns.Sfide.Update(); secs(5)
check(not any('parole' in t for t in news()), 'test mode on and off: no old news (%s)' % news()[:2])

# ---------------------------------------------------------------- the game reinstalled: the record comes back
# (Er Matto, 23 dic: he put the code in and only er Gnomo was there, just updated: his good copy had been put at
# version zero, wasn't given back, and the blank one went over it; quests and hours only as the game tells them)
MATTO = ('MMM', 'Er Matto'); G = 'Player-1-MMM'
GAME = "GetQuestsCompleted = function() local t = {} for i = 1, 1404 do t[i] = true end return t end C_QuestLog = nil P_LEVEL = 59 RequestTimePlayed = function() end"
def played(M):   # a life with something in every part
    M.lua.execute('P_LEVEL = 59')
    for k, n in (('q', 1404), ('dg', 87), ('hn', 89254), ('pt', 1875362), ('dt', 140), ('gp', 1115880), ('fi', 2672)): M.ns.T.Bump(k, n)
    M.lua.eval("""function(ns) local at = GetServerTime() ns.P.UpdateSelf(ns.state, ns.recordGuid, { lv = 59,
        zq = { ["The Barrens"] = 427, Duskwood = 1 }, ms = { [10] = at - 900, [50] = at - 100 }, tt = { turista = at - 500 },
        rip = { { at = at - 50, by = "Scarab", z = "Zul'Farrak", lv = 59 } }, fe = { at = at - 700, n = "Edgemaster's Handguards" },
        h2h = { ["Er Krokodyle"] = { w = 42, l = 17 } } }, "quest") end""")(M.ns)
    j = M.ns.J.Get(); j.since = T[0] - 500; j.levels = M.lua.table_from({1: M.lua.table_from({'lv': 12, 'at': T[0] - 900})})
    j.spells = M.lua.table_from({1: M.lua.table_from({'n': 'Ritual of Summoning', 'c': 126})}); M.ns.J.Share()
def rejoined(M, s=0):
    r = M.ns.MyRecord(); t = r.stats.t
    return (int(t.q or 0), round((t.pt or 0) / 3600), int(t.dg or 0), int(t.dt or 0), int(r.zq['The Barrens'] or 0), r.ms[50] is not None, r.tt and r.tt.turista is not None,
        r.fe is not None, any(str(x.by) == 'Scarab' for x in r.rip.values()), r.h2h['Er Krokodyle'] is not None)
WHOLE = (1404, 521, 87, 140, 427, True, True, True, True, True)
A, M = patto(GNOMO, MATTO); code = str(A.ns.state.code); played(M); M.ns.Tombola.Book().carry = 50; secs(300)
had = int(M.ns.Tombola.Balance()); good = dump(A.ns.state.members[G]); sa = dump(A.g.ErPattoDB)
check(int(A.ns.state.members[G].stats.t.q) == 1404, 'his record with the friend')
sa['patti'][code]['syncVer'] = 'pezzi-0'
def again(sa, new_life=0):
    clients.clear(); T[0] += 8 * 3600
    A = Client('Player-1-AAA', 'Er Gnomo'); A.g.ErPattoDB = back(A, sa); clients.append(A); A.login(T[0]); secs(60)
    M = Client(G, 'Er Matto'); M.lua.execute(GAME); clients.append(M); M.login(T[0]); M.ns.JoinPatto(code)
    return A, M
A, M = again(sa)
check(A.ns.state.stale and A.ns.state.stale[G] is not None and int(A.ns.state.members[G].sv.t) > 0, 'just updated: everything asked again, with the versions still there')
secs(14); M.g.FIRE('TIME_PLAYED_MSG', 2100000, 100); secs(300)
check(rejoined(M) == WHOLE, 'the only friend online gives him all back: %s' % (rejoined(M),))
check(rejoined(M)[:3] == tuple(x(A.ns.state.members[G].stats.t) for x in (lambda t: int(t.q), lambda t: round(t.pt / 3600), lambda t: int(t.dg))), 'and the friend has the same')
jd = M.ns.MyRecord().jd
check(jd and int(jd.l) == int(good['jd']['l']) < 59 and int(jd.s['Ritual of Summoning'] or 0) == 126, "and what the friends had of his diary")
check(abs(int(M.ns.Tombola.Balance()) - had) <= 2, 'his piotte too: %d of %d' % (M.ns.Tombola.Balance(), had))
C = Client('Player-1-CCC', 'Er Canaro'); sc = dump(sa); sc['chars'] = {}; sc['patti'][code]['main'] = 'Player-1-CCC'
C.g.ErPattoDB = back(C, sc); C.login(T[0]); C.ns.JoinPatto(code); clients.append(C); secs(300)
check(rejoined(M) == WHOLE, 'another friend with the copy of before: nothing counted twice')

# the blank one already over it, some hours ago (an addon before this): a friend kept the old one aside
def broken(double=False, hours=10):
    none = dict(sa, patti={code: dict(sa['patti'][code], members={g: r for g, r in sa['patti'][code]['members'].items() if g != G})})
    A, M = again(none); secs(20)
    M.g.FIRE('TIME_PLAYED_MSG', 2100000, 100); secs(120)
    M.g.ErPattoDB.bf[code + ':' + G] = True   # (as 1.0.45 wrote it)
    M.ns.T.Bump('dg', 1); M.ns.T.Bump('pt', 3600 * 2); M.ns.T.Bump('q', 3); secs(100)
    t = M.ns.MyRecord().stats.t
    M.ns.state.undone = None
    if double:
        t.q, t.pt, t.dg = t.q + 1404, t.pt + 1875362, 88
        M.ns.MyRecord().abt = M.lua.table_from({'q': 1404, 'pt': 1875362, 'dg': 87, 'hn': 89254})
    sm, sg = dump(M.g.ErPattoDB), dump(A.g.ErPattoDB)
    if not double: sg['patti'][code]['prev'] = {G: dict(good, up=good['sv']['t'])}
    clients.clear(); T[0] += hours * 3600
    A = Client('Player-1-AAA', 'Er Gnomo'); A.g.ErPattoDB = back(A, sg); M = Client(G, 'Er Matto'); M.lua.execute(GAME); M.g.ErPattoDB = back(M, sm)
    clients.extend([A, M]); A.login(T[0]); M.login(T[0]); return A, M
A, M = broken()
check(int(M.ns.MyRecord().stats.t.dg) == 1 and round(M.ns.MyRecord().stats.t.pt / 3600) == 585, 'ten hours after: still the blank one')
secs(300); got = rejoined(M)
check(got[0] in (1404, 1407) and got[1:] == (523, 88) + WHOLE[3:], 'the old one kept by a friend comes back, with what he did since: %s' % (got,))
check(int(A.ns.state.members[G].stats.t.dg) == 88 and round(A.ns.state.members[G].stats.t.pt / 3600) == 523, 'and the friend sees it')
bal = int(M.ns.Tombola.Balance()); check(abs(bal - had) <= 3, 'the piotte: %d of %d' % (bal, had))
secs(700); check(rejoined(M) == got and abs(int(M.ns.Tombola.Balance()) - bal) <= 1, 'and it stays so')
A, M = broken(True); secs(30); t = M.ns.MyRecord().stats.t
check(int(t.q) in (1404, 1407) and round(t.pt / 3600) == 523 and int(t.dg) == 88, 'counted twice by the addon of before: put right (q %s, ore %s)' % (t.q, round(t.pt / 3600)))
v = (int(t.q), int(t.dg)); M.g.ErPattoDB = M.g.ErPattoDB; saved = dump(M.g.ErPattoDB); clients.remove(M)
M = Client(G, 'Er Matto'); M.lua.execute(GAME); M.g.ErPattoDB = back(M, saved); clients.append(M); M.login(T[0]); secs(100); t = M.ns.MyRecord().stats.t
check((int(t.q), int(t.dg)) == v, 'once only')
# come back through the 1.0.45: all but the deaths and the honor. A friend who kept the old copy gives those, once
A, M = broken(); secs(300); r = M.ns.MyRecord(); pt0, dg0 = int(r.stats.t.pt), int(r.stats.t.dg)
r.stats.t.dt = 2
for k in ('dt', 'em', 'hk', 'hw', 'hb', 'gv', 'db'): r.abt[k] = None
bal = int(M.ns.Tombola.Balance()); sm, sg = dump(M.g.ErPattoDB), dump(A.g.ErPattoDB)
sg['patti'][code]['members'][G] = dump(r); sg['patti'][code]['prev'] = {G: dict(good, up=good['sv']['t'])}; sg['patti'][code]['prevTries'] = {}
clients.clear(); T[0] += 3600
# (his addon still the old one: not sent, and it stays aside with the friend)
A = Client('Player-1-AAA', 'Er Gnomo'); A.g.ErPattoDB = back(A, sg); M = Client(G, 'Er Matto'); M.lua.execute(GAME); M.g.ErPattoDB = back(M, sm); M.ns.VERSION = '1.0.45'
clients.extend([A, M]); A.login(T[0]); M.login(T[0]); secs(200)
check(int(M.ns.MyRecord().stats.t.dt) == 2 and A.ns.state.prev[G] and not A.ns.state.prevTries[G], 'an addon that can\'t take the deaths: nothing sent, the old copy kept for later')
check(A.ns.U.OldVersion('1.0.45', 1, 0, 46) and not A.ns.U.OldVersion('1.0.46', 1, 0, 46) and not A.ns.U.OldVersion('v1.1.0', 1, 0, 46) and not A.ns.U.OldVersion('dev', 1, 0, 46), 'versions compared')
clients.clear(); T[0] += 3600
A = Client('Player-1-AAA', 'Er Gnomo'); A.g.ErPattoDB = back(A, sg); M = Client(G, 'Er Matto'); M.lua.execute(GAME); M.g.ErPattoDB = back(M, sm)
clients.extend([A, M]); A.login(T[0]); M.login(T[0]); secs(300); t = M.ns.MyRecord().stats.t
check(int(t.dt) == 142 and 0 <= int(t.pt) - pt0 <= 600 and int(t.dg) == dg0, 'the deaths of before added to the two of now, the rest as it was (%s, %s of %s, %s of %s)' % (t.dt, t.pt, pt0, t.dg, dg0))
check(int(A.ns.state.members[G].stats.t.dt) == 142 and not (A.ns.state.prev and A.ns.state.prev[G]), 'told to the friend, who keeps it no more')
secs(400); check(int(M.ns.MyRecord().stats.t.dt) == 142 and abs(int(M.ns.Tombola.Balance()) - bal) <= 1, 'once only, and the piotte untouched (%d, %d)' % (bal, M.ns.Tombola.Balance()))
# and with the quests counted twice too, put right on his PC while the friend was away: the old copy isn't lost on the way
q2 = dump(sm); g2 = dump(sg)
q2['patti'][code]['undone'] = None; q2['bf'] = {code + ':' + G: True}
for d in (q2, g2): d['patti'][code]['members'][G]['stats']['t']['q'] = 2228; d['patti'][code]['members'][G]['abt']['q'] = 1404
for first in ('M', 'A'):
    clients.clear(); T[0] += 3600
    A = Client('Player-1-AAA', 'Er Gnomo'); A.g.ErPattoDB = back(A, g2); M = Client(G, 'Er Matto'); M.lua.execute(GAME); M.g.ErPattoDB = back(M, q2)
    for c in ((M, A) if first == 'M' else (A, M)): clients.append(c); c.login(T[0]); secs(200)
    secs(200); t = M.ns.MyRecord().stats.t; u = A.ns.state.members[G].stats.t
    check((int(t.dt), int(t.q)) == (int(u.dt), int(u.q)) and int(t.dt) == 142 and int(t.q) in (1404, 1407) and not (A.ns.state.prev and A.ns.state.prev[G]), '%s first: deaths and quests right with both (%s, %s; %s, %s)' % (first, t.dt, t.q, u.dt, u.q))
print([e for c in clients for e in c.errors()][:3])
check(not any(c.errors() for c in clients), 'no errors with the record back')
print(len(fails), 'failures')
