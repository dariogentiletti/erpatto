# Er Patto: dings told to everyone, invites, fun counters, Avventure, Tombola, Totopatto, Casa, Bollettino
from lupa.lua51 import LuaRuntime
import os, random, re
random.seed(5)
ADDON = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
FILES = [l.strip() for l in open(os.path.join(ADDON, 'ErPatto.toc')) if l.strip().endswith('.lua')]
START = 1793833200
WEEK = 604800
fails = []
def check(cond, label):
    print(('OK  ' if cond else 'FAIL') + ' ' + label)
    if not cond: fails.append(label)
class Client:
    def __init__(self, guid, name):
        self.lua = LuaRuntime(unpack_returned_tuples=True)
        for st in ['stub3.lua', 'stub4.lua', 'stub5.lua', 'stub6.lua']: self.lua.execute(open(st).read())
        self.lua.execute('math.randomseed(%d)' % random.randint(1, 10**6))
        self.ns = self.lua.table()
        load = self.lua.eval('function(s, n) local f, e = loadstring(s, n); if not f then error(e) end; return f end')
        for f in FILES: load(open(os.path.join(ADDON, f)).read(), f)("ErPatto", self.ns)
        self.ns.Tombola.SIX_AT = 0 # a patto all after the six questions (the weeks of START are older)
        self.g = self.lua.globals()
        self.g.P_GUID, self.g.P_NAME = guid, name
        self.guid = guid
        self.name = name
    def login(self, t):
        self.g.NOWV = t
        self.g.FIRE('ADDON_LOADED', 'ErPatto'); self.g.FIRE('PLAYER_LOGIN'); self.g.FIRE('PLAYER_ENTERING_WORLD')
    def texts(self): return [str(x) for x in self.g.VISIBLE_TEXTS().values()]
    def has(self, sub): return any(sub in t for t in self.texts())
    def rec(self): return self.ns.MyRecord()
    def stat(self, k): return self.rec().stats.t[k] or 0
    def news(self): return [str(n.t) for n in self.ns.News.List().values()]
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

A = Client('Player-1-AAA', 'Dario'); clients.append(A)
B = Client('Player-1-BBB', 'Pietro'); clients.append(B)
B.g.P_LEVEL = 4
A.login(T[0]); B.login(T[0])
opts = A.lua.table_from({'name': 'Er Patto der Cap', 'start': START, 'teamIndex': 1,
    'teams': A.lua.table_from({1: A.lua.table_from({'name': 'I Pazzi', 'hours': 30})})})
A.ns.CreatePatto(opts)
code = str(A.ns.state.code)
B.ns.JoinPatto(code)
B.ns.P.UpdateSelf(B.ns.state, B.ns.recordGuid, B.lua.table_from({'team': 't1', 'tat': T[0]}), 'team')
secs(30)
check(B.ns.P.HasSettings(B.ns.state) and 'Player-1-BBB' in [str(k) for k in A.ns.state.members.keys()], 'two members in the patto, started')

# ---- a ding: everyone gets the banner and the news (Pietro came in at 4)
B.g.P_LEVEL = 5; B.g.FIRE('PLAYER_LEVEL_UP', 5)
secs(10)
check(any('[Er Patto]' in str(m) and 'Pietro' in str(m) and '5' in str(m) for m in A.g.CHAT.values()), 'ding: one line in the chat on the other screen, no window')
dl = [str(m) for m in A.g.CHAT.values() if 'Pietro' in str(m) and ('ding' in str(m) or 'livello 5' in str(m) or 'ar livello 5' in str(m))]
check(len(dl) == 1, 'the ding is said once, not twice: ' + str(dl))
check(any('Pietro' in n and 'livello' in n for n in A.news()), 'ding in the news list')
dc = A.g.ErPattoDing
check(dc is not None and dc.shown and 'Pietro' in str(dc.title.text) and '5' in str(dc.title.text), 'ding: the clip with Giampy on the others\' screen: ' + str(dc and dc.title.text))
check(any('livello' in str(x) and 'ding' in str(x) for x in A.g.SOUNDS.values()), 'and its music plays')
check(B.g.ErPattoDing is not None and B.g.ErPattoDing.shown and 'Sei salito' in str(B.g.ErPattoDing.title.text), 'and on the screen of who levelled')
# a player with his own video (the user gave one per player): his ding plays it, tall, with its sound
A.g.ErPattoDing.Hide(A.g.ErPattoDing)
A.ns.News.DingClip(A.lua.table_from({'name': 'Er Ghiacciolino', 'lv': 12, 'guid': 'Player-9-GHI', 'cls': 'MAGE'}))
dc = A.g.ErPattoDing
dc.scripts.OnUpdate(dc, 2.4)  # (the stub runs no frames: one by hand, 2.4 s in: frame 28, the second sheet)
check(dc.shown and 'ghiacciolino2.tga' in str(dc.screen.tex) and dc.screen.h == 320 and dc.screen.w == 180
      and any('ghiacciolino.ogg' in str(x) for x in A.g.SOUNDS.values()), "Er Ghiacciolino's ding: his own video, tall, and its sound (%s %sx%s)" % (dc.screen.tex, dc.screen.w, dc.screen.h))
A.g.ErPattoDing.Hide(A.g.ErPattoDing)
# Re Puma has two: one or the other at random
seen = set()
for _ in range(30):
    A.ns.News.DingClip(A.lua.table_from({'name': 'Re Puma', 'lv': 20, 'guid': 'Player-9-PUM'}))
    dc.scripts.OnUpdate(dc, 4.9)  # frame 58: the 3:4 videos have 20 to a sheet, so the third
    tex = str(dc.screen.tex)
    seen.add('pumaprimo3.tga' if 'pumaprimo3.tga' in tex else 'puma3.tga' if 'puma3.tga' in tex else tex)
    ok_size = dc.screen.w == 240 and dc.screen.h == 320
    A.g.ErPattoDing.Hide(A.g.ErPattoDing)
check(seen == {'pumaprimo3.tga', 'puma3.tga'} and ok_size, "Re Puma's: his two videos, one or the other at random, 3:4 (%s)" % seen)
for who in ('Er Matto', 'Er Piromane', 'Er Cortello', 'Er Gnomo', 'Er Giapponese', 'Er Nia', 'Er Martellone', 'Er Mutanda'):
    A.ns.News.DingClip(A.lua.table_from({'name': who, 'lv': 20, 'guid': 'Player-9-X'}))
    dc.scripts.OnUpdate(dc, 0.1)
    check(who.split()[1].lower() + '1.tga' in str(dc.screen.tex), '%s: his video (%s)' % (who, dc.screen.tex))
    A.g.ErPattoDing.Hide(A.g.ErPattoDing)
A.ns.News.DingClip(A.lua.table_from({'name': 'Er Gnomo', 'lv': 40, 'guid': 'Player-9-GNO'}))
dc.scripts.OnUpdate(dc, 6.9)  # his is 7 seconds: still on at 6.9, the last sheet
check(dc.shown and 'gnomo3.tga' in str(dc.screen.tex), "Er Gnomo's runs seven seconds (%s)" % dc.screen.tex)
dc.scripts.OnUpdate(dc, 0.5)
check(not dc.shown, 'and then it goes')
A.ns.News.DingClip(A.lua.table_from({'name': 'Er Canaro', 'lv': 40, 'guid': 'Player-9-CAN'}))
check(not dc.shown, 'Er Canaro wants no video: nothing on the screen, not even Giampy')
A.ns.News.DingClip(A.lua.table_from({'name': 'Er Mutanda', 'lv': 40, 'guid': 'Player-9-MUT'}))
dc.scripts.OnUpdate(dc, 7.2)  # a wide video: 28 to a sheet, the fourth has the last four
check(dc.screen.w == 320 and dc.screen.h == 180 and 'mutanda4.tga' in str(dc.screen.tex), "Er Mutanda's is wide, as Giampy's (%s %sx%s)" % (dc.screen.tex, dc.screen.w, dc.screen.h))
A.g.ErPattoDing.Hide(A.g.ErPattoDing)
A.ns.News.DingClip(A.lua.table_from({'name': 'Pietro', 'lv': 6, 'guid': 'Player-1-BBB'}))
dc.scripts.OnUpdate(dc, 0.1)
check('livello\\ding' in str(dc.screen.tex) and dc.screen.h == 180, 'the others: still Giampy, wide (%s)' % dc.screen.tex)
A.g.ErPattoDing.Hide(A.g.ErPattoDing)
check(len(list(A.g.SOUNDS.values())) > 0, 'banner plays a sound')
A.ns.db.opts.toasts = False
B.g.P_LEVEL = 6; B.g.FIRE('PLAYER_LEVEL_UP', 6); secs(12)
check(any('livello' in n and '6' in n for n in A.news()), 'banners off: still in the news')
A.ns.db.opts.toasts = True


# ---- fishing, gathering, luck
A.g.FISHING = True
A.lua.eval("function() LOOT = { { qty = 3, link = '|cffffffff|Hitem:6303::::::::|h[Raw Slitherskin Mackerel]|h|r' } } end")()
A.g.FIRE('LOOT_OPENED'); A.g.FISHING = False
A.lua.eval("function() LOOT = {} end")()
check(A.stat('fi') == 3, 'fish caught counted: %s' % A.stat('fi'))
# with the game's own count ("Fish caught"): that's the count, the loot window only says when to look
A.lua.execute('''FISH = "--"
GetStatisticsCategoryList = function() return { 1 } end
GetCategoryNumAchievements = function() return 1 end
GetAchievementInfo = function(cat, i) return 1456, "Fish caught" end
GetStatistic = function(id) if id == 1456 then return FISH end end''')
A.ns.Fun.ReadGameStats(); A.ns.Fun.CheckFish()
fi0, wk = A.stat('fi'), A.ns.Tombola.Week()
wfi = lambda: (A.rec().stats.w[wk].fi or 0)
w0 = wfi()
A.lua.execute('FISH = "5"'); A.ns.Fun.CheckFish()
check(A.stat('fi') == fi0 + 5 and wfi() == w0 + 5, 'the game counts 5 fish: 5 more, in the total and in the week (%s %s)' % (A.stat('fi') - fi0, wfi() - w0))
A.g.FISHING = True
A.lua.eval("function() LOOT = { { qty = 1, link = '|cffffffff|Hitem:6303::::::::|h[Raw Slitherskin Mackerel]|h|r' } } end")()
A.g.FIRE('LOOT_OPENED'); A.g.FISHING = False
A.lua.eval("function() LOOT = {} end")()
A.lua.execute('FISH = "6"')
secs(10)
check(A.stat('fi') == fi0 + 6, 'one more caught: counted once, by the game, not twice (%s)' % (A.stat('fi') - fi0))
# the game's count grows a lot while the addon doesn't look (a reload, a crash, a late count): all of it, at the next look
A.lua.execute('FISH = "256"'); A.ns.Fun.CheckFish()
check(wfi() == w0 + 256 and A.stat('fi') >= 256, 'the count grew by 250 unseen: all of it in the week (%s since the count was 0), the total at least the game count (%s)' % (wfi() - w0, A.stat('fi')))
# where the week started is kept in the journal: a look that comes again counts nothing twice
A.ns.Fun.CheckFish(); A.ns.Fun.CheckFish()
check(wfi() == w0 + 256 and A.ns.J.Get().fish.wk == wk, 'looking again counts nothing more; the start of the week kept in the journal (%s)' % A.ns.J.Get().fish.wk)
A.lua.execute('GetStatisticsCategoryList = nil')
A.lua.eval("function() ITEMINFO[765] = { 7, 9 } ITEMINFO[2770] = { 7, 7 } end")()
A.g.FIRE('CHAT_MSG_LOOT', 'You receive loot: |cffffffff|Hitem:765::::::::|h[Silverleaf]|h|rx4.')
A.g.FIRE('CHAT_MSG_LOOT', 'You receive loot: |cffffffff|Hitem:2770::::::::|h[Copper Ore]|h|rx2.')
check(A.stat('he') == 4 and A.stat('mi') == 2, 'herbs and ore gathered: %s %s' % (A.stat('he'), A.stat('mi')))
A.g.FIRE('CHAT_MSG_LOOT', 'You receive loot: |cff0070dd|Hitem:2000::::::::|h[Spada Blu]|h|r.')
A.g.FIRE('CHAT_MSG_LOOT', 'You receive loot: |cffa335ee|Hitem:2001::::::::|h[Spada Viola]|h|r.')
secs(5)
check(A.stat('lb') == 1 and A.stat('le') == 1 and A.rec().fe and str(A.rec().fe.n) == 'Spada Viola', 'blue and epic counted, first epic remembered')
secs(10)
check(any('Dario' in n and 'epico' in n for n in B.news()), 'the epic is news for the others')
check(A.ns.Fun.LuckOf(A.rec(), 't') > 0, 'luck has a value')

# ---- silly deaths and the nemesis
# a jump in a fight (half a second in the air) with the mob that kills him in the target: not a fall
A.lua.eval("""function() UNITS.target = { guid = "Creature-0-1-2-3-4-61", name = "Murloc Raider", level = 12, attack = true } end""")()
A.g.FALLING = True; secs(0.5); A.g.FIRE('PLAYER_DEAD'); A.g.FALLING = False
A.lua.eval("function() UNITS.target = nil end")()
secs(16)
check(A.stat('em') == 0 and str(A.rec().rip[1].k) != 'cascato', 'jumping while a mob kills you is not a fall: ' + str(A.rec().rip[1].k))
A.g.FALLING = True; secs(2); A.g.FIRE('PLAYER_DEAD'); A.g.FALLING = False
secs(1)
check(A.stat('em') == 1 and str(A.rec().ed.k) == 'cascato', 'death by falling (two seconds in the air) is a silly death')
secs(16)
A.g.P_LEVEL = 12
A.lua.eval("""function() UNITS.target = { guid = "Creature-0-1-2-3-4-60", name = "Kobold Vermin", level = 2 } end""")()
A.g.FIRE('PLAYER_DEAD'); secs(16)
# WoW Forever tells one death twice, a second apart: it counts once, one gravestone
_dt, _rips = A.stat('dt'), len(list(A.rec().rip.values()))
A.g.FIRE('PLAYER_DEAD'); secs(1); A.g.FIRE('PLAYER_DEAD'); secs(1)
check(A.stat('dt') == _dt + 1 and len(list(A.rec().rip.values())) == min(10, _rips + 1), 'one death told twice by the game: one death, one gravestone (%s -> %s)' % (_dt, A.stat('dt')))
A.lua.eval("function() UNITS.target = nil end")()
check(A.stat('em') == 3 and str(A.rec().ed.k) == 'pischello', 'killed by a mob ten levels lower is silly too')
secs(6)
check(A.rec().ne and str(A.rec().ne.n) == 'Kobold Vermin' and A.rec().ne.c == 2, 'nemesis: what killed me most')
secs(10)
check(any('Dario' in n and 'Kobold Vermin' in n for n in B.news()), "silly death in the others' news: " + str(B.news()[:3]))

# the game's death recap, where there is one, says what really happened: it beats any guess
A.lua.eval("""function() C_DeathRecap = { GetRecapEvents = function() return { { timestamp = 1001, event = "ENVIRONMENTAL_DAMAGE", environmentalType = "Falling" } } end }
  UNITS.target = { guid = "Creature-0-1-2-3-4-62", name = "Gnoll", level = 12, attack = true } end""")()
_em = A.stat('em')
secs(16); A.g.FIRE('PLAYER_DEAD'); secs(1)
check(str(A.rec().rip[1].k) == 'cascato' and A.stat('em') == _em + 1, 'recap says Falling: a fall, even with a mob in the target')
A.lua.eval("""function() C_DeathRecap = { GetRecapEvents = function() return { { timestamp = 1002, event = "SWING_DAMAGE", sourceName = "Murloc Raider" } } end }
  UNITS.target = nil end""")()
secs(16); A.g.FALLING = True; secs(2); A.g.FIRE('PLAYER_DEAD'); A.g.FALLING = False; secs(1)
check(str(A.rec().rip[1].k) == 'mostro' and str(A.rec().rip[1].by) == 'Murloc Raider', 'recap names a mob: killed by it, not a fall, whatever the jump: ' + str(A.rec().rip[1].k) + ' ' + str(A.rec().rip[1].by))
A.lua.eval("function() C_DeathRecap = nil end")()
secs(3)
# the doubles from before (a hunter's deaths told twice, counted twice): once, at login, they go
A.lua.eval('''function(ns)
  local now = GetServerTime()
  local j = ns.J.Get()
  j.deaths = { { at = now - 900 }, { at = now - 899 }, { at = now - 500 }, { at = now - 100 }, { at = now - 100 } }
  local rec = ns.MyRecord()
  rec.rip = { { at = now - 100, k = "mostro" }, { at = now - 100, k = "mostro", by = "Lightning Hide" }, { at = now - 500, k = "cascato" }, { at = now - 899, k = "mostro" }, { at = now - 900, k = "mostro", by = "Thunder Lizard" } }
  ns.db.fixed = nil
end''')(A.ns)
_dt, _em = A.stat('dt'), A.stat('em')
n = A.ns.Fun.FixDoubleDeaths()
check(n == 2 and A.stat('dt') == _dt - 2 and len(list(A.rec().rip.values())) == 3 and len(list(A.ns.J.Get().deaths.values())) == 3,
      'deaths counted twice before: the doubles go, from the count, the gravestones and the diary (%s, %s -> %s)' % (n, _dt, A.stat('dt')))
check(A.ns.Fun.FixDoubleDeaths() == 0 and A.stat('dt') == _dt - 2, 'and only once')
# kills from the game's PARTY_KILL (Midnight, Forever): mine and my group's, grey mobs too; no guessing then
A.lua.eval("function() C_EventUtils = { IsEventValid = function(e) return e == 'PARTY_KILL' end } end")()
_k = A.ns.J.Get().counters.kills or 0
A.g.FIRE('PARTY_KILL', 'Player-1-AAA', 'Creature-0-1-2-3-99-777')
A.g.FIRE('PARTY_KILL', 'Player-9-ZZZ', 'Creature-0-1-2-3-99-778')
check((A.ns.J.Get().counters.kills or 0) == _k + 1, 'PARTY_KILL: my kill counted, a stranger\'s not')
A.lua.eval("function() C_EventUtils = nil end")()

# ---- famous kills, travel, hearthstone
A.g.FIRE('ENCOUNTER_END', 1, 'Edwin VanCleef', 1, 5, 1)
secs(5)
check(A.stat('nk') == 1 and any(str(x.n) == 'Edwin VanCleef' for x in A.rec().nkl.values()), 'boss kill counted as a famous kill')
for x in range(7):
    A.lua.eval("function() MAPPOS = { x = %d, y = 0 } end" % (x * 40))()
    A.ns.Fun.SampleTravel()
check(A.stat('tr') >= 200, 'travel counted in yards: %s' % A.stat('tr'))
A.g.FIRE('UNIT_SPELLCAST_SUCCEEDED', 'player', 'cast', 8690)
check(A.stat('hs') == 1, 'hearthstone counted')
secs(70)

# ---- Avventure page
A.ns.UI.Toggle()
A.ns.UI.ShowProgress('adv')
check(A.has('Fortuna') and A.has('Pesci pescati') and A.has('Morti ridicole') and A.has('Debiti') and not A.has('Re der duello') and A.has('Nemesi der patto'), 'Avventure: the fun cards')
check(A.has('Kobold Vermin') and A.has('Strada fatta'), 'nemesis card and road card filled')
holders = A.ns.Titles.Holders()
mine = [str(k) for k, v in holders.items() if v['Player-1-AAA']]
check('pescivendolo' in mine and 'imbranato' in mine and 'fruttarolo' in mine, 'new titles go to whoever leads: ' + str(sorted(mine)))
A.ns.UI.ShowProgress('titles')
check(A.has('A Pescivendolo') and A.has('Dario'), 'titles page shows the new titles and their holders')

# ---- Tombola
card = A.ns.Tombola.Card()
ids = [str(sq.id) for sq in card.values()]
cardB = [str(sq.id) for sq in B.ns.Tombola.Card().values()]
check(len(set(ids)) == 9 and ids == cardB, 'one 3x3 card, the same for everybody: ' + ','.join(ids))
groups = [str(sq.zero or (sq.k if isinstance(sq.k, str) else '+'.join(sq.k.values()))) for sq in card.values()]
check(len(set(groups)) == 9, 'never two squares on the same thing: ' + ','.join(groups))
sc = A.ns.Tombola.Score(A.rec())
A.ns.Tombola.Update()
check(A.rec().pts and A.rec().pts.t == 20 + sc.points, 'my piotte shared: 20 + %s' % sc.points)
A.ns.Botteghino.Show('tombola')
check(A.has('Settimana 1') and A.has('terno = +2') and A.has('A che stanno') and A.has('piotte'), 'Botteghino, Tombola page: card, payouts, everybody on the card, purse')
check(not A.has('se gioca a piotte'), 'no explanation under the header')
A.ns.Botteghino.Show('ricchi')
check(A.has('Li compari') and A.has('Piotte') and A.has('Che je fai?') and A.has('Sfotti') and A.has('Er faccione') and A.has('Gufata') and A.has('Taja') and A.has('Pietro'),
      'Li compari: everybody by piotte, and for the one clicked what to do to him')
A.ns.Botteghino.Show('schedina')
check(A.has('Chi sale più livelli?') and A.has('Quota') and A.has('Piotte'), 'Schedina page: the questions with odds')

# ---- "mine" (self or own alt) by the whole name: on Forever many share the first name
_mine = A.lua.eval("""function(ns, other)
  local me, o = ns.state.members[ns.recordGuid], ns.state.members[other]
  local oldAlts, oldName = me.alts, o.name
  o.name = "Er Matto"
  me.alts = { { name = "Er Gnomo-Realm", lv = 3 } }
  local a = ns.Tombola.Mine(other)
  me.alts = { { name = "Er Matto", lv = 3 } }
  local b = ns.Tombola.Mine(other)
  me.alts, o.name = oldAlts, oldName
  return a, b
end""")(A.ns, 'Player-1-BBB')
check(_mine[0] is False and _mine[1] is True, 'another "Er" is not mine; my alt with the same whole name is: ' + str(_mine))

# ---- odds: at the reset they come from what each one usually does (last week, his weekly average); the form of
# the week counts more and more as it goes
_wk = A.ns.Tombola.Week(); _save = A.g.NOWV
A.g.NOWV = A.ns.Tombola.WeekStart(_wk) + 60
_q = [q for q in A.ns.Tombola.Questions(_wk).values() if str(q.key) == 'a'][0]
_list = A.ns.UI.Members()
_us = {str(m.guid): float(A.ns.Tombola.Usual(m, _wk, _q)) for m in _list.values()}
_o = A.ns.Tombola.Odds(_wk, _list, 'a')[0]
_qs = {str(g): int(x.q) for g, x in _o.items()}
_ok = all((_us[x] > _us[y]) <= (_qs[x] <= _qs[y]) and (_us[x] != _us[y] or _qs[x] == _qs[y]) for x in _us for y in _us)
check(_ok, 'odds at the reset: who usually does more opens lower, the same the same (%s / %s)' % (_us, _qs))
# Pietro the gold maker of the patto: at the reset the favourite, well under 10
_old = {str(m.guid): m.stats.t.g for m in _list.values()}
_gq = A.lua.table_from({'key': 'a', 'stat': 'g', 'text': 'Chi fa più sordi?'})
for _m in _list.values():
    _m.stats.t.g = 30_000_000 if str(_m.guid) == 'Player-1-BBB' else 3_000_000
_qf = A.ns.Tombola.Questions
A.ns.Tombola.Questions = A.lua.eval('function(q) return function() return { q } end end')(_gq)
_o2 = A.ns.Tombola.Odds(_wk, _list, 'a')[0]
A.ns.Tombola.Questions = _qf
for _m in _list.values(): _m.stats.t.g = _old[str(_m.guid)]
A.g.NOWV = _save
check(int(_o2['Player-1-BBB'].q) < 30 and int(_o2['Player-1-AAA'].q) > int(_o2['Player-1-BBB'].q) * 2,
      'who makes ten times the gold opens as the favourite: %s, the others %s' % (_o2['Player-1-BBB'].q, _o2['Player-1-AAA'].q))

# ---- la Schedina: Dario bets 10 on Pietro levelling most; Pietro bets 5 on himself, Gina nobody
TB = A.ns.Tombola
bal0 = TB.Balance()
ok = TB.Bet('a', 'Player-1-BBB', 10)
check(ok and str(A.rec().vt.a) == 'Player-1-BBB' and A.rec().vt.sa == 10 and TB.Balance() == bal0 - 10, 'bet placed and paid: 10 piotte on Pietro')
check(A.rec().vt.qa and A.rec().vt.qa > 10, 'the odds are taken with the bet: %s' % A.rec().vt.qa)
bad = TB.Bet('a', None, 'boh')
check((bad[0] if isinstance(bad, tuple) else bad) is False, 'a stake must be a number')
again = TB.Bet('a', 'Player-1-AAA', 7)
check((again[0] if isinstance(again, tuple) else again) is False and 'nun se cambia' in str(again[1]) and A.rec().vt.sa == 10, 'a giocata is final: no changing it later')
# the box shows it, and Punta again says it's done
A.ns.Botteghino.Show('schedina')
bv = A.ns.UI._views.botteghino
r1 = bv.q[1]
pos = [(bv.q[i].box.points[1][2], bv.q[i].box.points[1][3]) for i in range(1, 7)]
check(len(bv.q) == 6 and all(bv.q[i].box.shown for i in range(1, 7)) and pos[0][1] == pos[1][1] == pos[2][1] and pos[3][1] == pos[4][1] == pos[5][1]
      and pos[3][1] < pos[0][1] and [p[0] for p in pos[:3]] == [p[0] for p in pos[3:]], 'six questions, three over three: %s' % pos)
check(all(str(bv.q[i].title.text) != '' for i in range(1, 7)), 'each of the six boxes asks its question')
check('10 su Pietro a ' in str(r1.mineLine.text) and 'Si vince' in str(r1.winLine.text) and r1.place.text == 'Giocata', 'the bet is shown with what it pays: ' + str(r1.mineLine.text) + ' / ' + str(r1.winLine.text))
r1.place.Click(r1.place)
check('nun se cambia' in str(r1.err.text), 'Punta on a giocata done says why, under the payout: ' + str(r1.err.text))
# click a member in the list, write the stake, Punta
r2 = bv.q[2]
me_row = [b for b in r2.rows.values() if b.shown and str(b.guid) == 'Player-1-AAA'][0]
me_row.Click(me_row)
check('te stesso' in str(r2.err.text), 'no bet on yourself: ' + str(r2.err.text))
row = [b for b in r2.rows.values() if b.shown and str(b.guid) == 'Player-1-BBB'][0]
row.Click(row)
check(row.selTex.shown and 'Su Pietro a ' in str(r2.mineLine.text), 'clicking a member picks them: ' + str(r2.mineLine.text))
r2.stake.SetText(r2.stake, '3'); r2.stake.GetScript(r2.stake, 'OnTextChanged')(r2.stake)
check('Si vince' in str(r2.winLine.text), 'the payout shows while you write the stake: ' + str(r2.winLine.text))
r2.place.Click(r2.place)
check(str(A.rec().vt.b) == 'Player-1-BBB' and A.rec().vt.sb == 3, 'Punta places it')
res = TB.Bet('c', None, 5)
check(res[0] is False if isinstance(res, tuple) else res is False, 'no stake without a pick')
big = TB.Bet('c', 'Player-1-AAA', 10000)
check((big[0] if isinstance(big, tuple) else big) is False, 'cannot stake more than you have')
qBefore = TB.Odds(1, A.ns.UI.Members(), 'a')[0]['Player-1-BBB'].q
selfbet = B.ns.Tombola.Bet('a', 'Player-1-BBB', 5)
check((selfbet[0] if isinstance(selfbet, tuple) else selfbet) is False and 'te stesso' in str(selfbet[1]), 'Pietro cannot bet on himself')
B.ns.Tombola.Bet('a', 'Player-1-AAA', 5)
secs(10)
check(str(B.ns.state.members['Player-1-AAA'].vt.a) == 'Player-1-BBB', 'the others see the bet')
odds = TB.Odds(1, A.ns.UI.Members(), 'a')[0]
check(odds['Player-1-BBB'].staked == 10 and odds['Player-1-AAA'].staked == 5 and odds['Player-1-AAA'].q > odds['Player-1-BBB'].q,
  'more piotte on Pietro, he pays less; who nobody plays pays more: %s -> %s, Dario %s' % (qBefore, odds['Player-1-BBB'].q, odds['Player-1-AAA'].q))
A.ns.Botteghino.Show('schedina')
prow = [b for b in bv.q[1].rows.values() if b.shown and str(b.guid) == 'Player-1-BBB'][0]
check(str(prow.staked.text) == '10' and prow.mine.shown, 'Pietro: 10 piotte on him, my check on him')
mineQ = A.rec().vt.qa
T[0] = START + WEEK + 3600; secs(130)
# a new week of fish starts where the last one left the game's count
A.lua.execute('FISH = "259"'); A.ns.Fun.CheckFish()
check((A.rec().stats.w[2].fi or 0) == 3 and A.ns.J.Get().fish.wk == 2, 'week 2: three fish more than where week 1 ended (%s)' % A.rec().stats.w[2].fi)
book = A.g.ErPattoDB.points[code]
expect = 10 * mineQ // 10
check(book.weeks[1] is not None and book.right >= 1 and book.weeks[1].w >= expect, 'week 1 paid at my odds: 10 x %s = %s, got %s' % (mineQ, expect, book.weeks[1].w))
check(A.g.ErPattoChiusura is None, 'no closing window: Er Bollettino tells the week')
check(not any('Schedina de la settimana' in str(x) for x in A.g.CHAT.values()), 'nothing in the chat')
check(any('Settimana 1 chiusa' in n for n in A.news()), 'and a line in the news')
# a sfottò costs 3 and lands on the other screen
before = TB.Balance()
B.lua.execute('')
B.ns.T.Bump('dt', 3)
secs(10)
A.ns.Sfide.OpenSfotti('Player-1-BBB')
sf = A.g.ErPattoSfotti
lines = [str(r.text.text) for r in sf.radios.values()]
check(sf.shown and 'Pietro' in str(sf.title.text) and any('morti' in l for l in lines) and '3 piotte' in str(sf.text.text), 'the sfottò window: three lines, one from Pietro\'s deaths: ' + str(lines))
pick = [r for r in sf.radios.values() if 'morti' in str(r.text.text)][0]
pick.Click(pick)
sf.yes.Click(sf.yes)
secs(5)
check(TB.Balance() == before - 3 and any("t'ha sfottuto" in n and 'morti' in n for n in B.news()), "sfotto paid and delivered with the line chosen: " + str([n for n in B.news() if 'sfottuto' in n][:1]))
# it lands in a box on his screen, even with the patto's announcements off, and comes back as received
def rw(c): return [str(x.title) for x in c.ns.News.Seen.values()]
for c in (A, B):
    while len(list(c.ns.News.Seen.values())): c.lua.execute('table.remove(...)', c.ns.News.Seen)
B.ns.db.opts.toasts = False
A.ns.Sfide.OpenSfotti('Player-1-BBB')
secs(31)
sf.yes.Click(sf.yes)
secs(3)
check(any('te sfotte' in x for x in rw(B)) and len(rw(B)) == 1 and B.g.ErPattoAnnuncio.shown, 'sfottò: a box in the middle of his screen, with the announcements off: ' + str(rw(B)))
check(len(list(A.ns.Tombola.SfottoOutbox().values())) == 0, 'he said he got it: nothing left to send')
# he's gone (the whisper is lost): it waits, and goes when he's back, once
clients.remove(B)
B.lua.execute('local t = ... for i = #t, 1, -1 do t[i] = nil end', B.ns.News.Seen)
secs(31)
A.ns.Sfide.OpenSfotti('Player-1-BBB')
sf.yes.Click(sf.yes)
secs(3)
check(len(list(A.ns.Tombola.SfottoOutbox().values())) == 1 and rw(B) == [], 'offline: nothing arrives, it waits in the outbox')
secs(200)
clients.append(B)
B.ns.C.Hello()
secs(90)
check(len([x for x in rw(B) if 'te sfotte' in x]) == 1, 'back: it arrives, once: ' + str(rw(B)))
check(len(list(A.ns.Tombola.SfottoOutbox().values())) == 0, 'and the outbox is empty again')
before2 = TB.Balance()
check(before2 == before - 9, 'three sfottò, nine piotte (%s)' % (before - before2))
# an older version online never answers: it gets it once, not again every minute
acks = A.ns.C.AcksSfotto
A.lua.eval('function(ns) ns.C.AcksSfotto = function() return false end end')(A.ns)
secs(31)
B.lua.execute('local t = ... for i = #t, 1, -1 do t[i] = nil end', B.ns.News.Seen)
A.ns.Sfide.OpenSfotti('Player-1-BBB')
sf.yes.Click(sf.yes)
secs(200)
check(len([x for x in rw(B) if 'te sfotte' in x]) == 1 and len(list(A.ns.Tombola.SfottoOutbox().values())) == 0, 'older version: sent once, then off the list: ' + str(rw(B)))
A.ns.C.AcksSfotto = acks
book = A.g.ErPattoDB.points[code]; book.spent = book.spent - 3; A.lua.eval("function(b) table.remove(b.sfo, 1) end")(book)   # (the piotte of this one back, for the gufate below)
# er faccione: 10 piotte, 10 seconds of a face over Pietro's screen with Corona; the second one waits for the first
secs(31)
bal0 = TB.Balance()
A.ns.Sfide.OpenFaccione('Player-1-BBB')
fd = A.g.ErPattoFaccioneScegli
check(fd.shown and 'Pietro' in str(fd.title.text) and '10 secondi' in str(fd.radios[1].text.text) and '30 piotte' in str(fd.radios[3].text.text), 'the faccione window: three lengths and prices')
fd.yes.Click(fd.yes)
secs(2)
fc = B.g.ErPattoFaccione
check(TB.Balance() == bal0 - 10 and fc is not None and fc.shown and 'faccioni' in str(fc.tex.tex) and 'Dario' in str(fc.cap.text), 'faccione: paid 10, on Pietro\'s screen: ' + str(fc and fc.tex.tex))
check(fc.w > 0.8 * 1024 and fc.h >= 0.79 * 768, 'over most of the screen (%s x %s)' % (fc.w, fc.h))
check(any('corona10' in str(x) for x in B.g.SOUNDS.values()), 'with ten seconds of Corona')
check(any(x.k == 'fc' and 'Faccione a Pietro' in str(TB.LedgerText(x)) for x in TB.Ledger().values()), 'and in the scontrini')
B.ns.Tombola.ShowFaccione('Gina', 2, 3)
secs(9)
check(fc.shown and 'Gina' in str(fc.cap.text), 'the first one lasts 10 seconds, then the one waiting: ' + str(fc.cap.text))
secs(16)
check(not fc.shown, 'after both: gone')
book = A.g.ErPattoDB.points[code]; book.spent = book.spent - 10; A.lua.eval("function(b) table.remove(b.fc, 1) end")(book)
# not to someone who isn't playing: nothing paid, the window says why
secs(31)
A.lua.eval('function(st) st.members["G-VIA"] = { guid = "G-VIA", name = "Er Via", up = 1, lv = 20, stats = { t = {}, w = {} } } end')(A.ns.state)
bal1 = TB.Balance()
r = TB.Faccione('G-VIA', 1)
check(r[0] is False and 'nun sta a giocà' in str(r[1]) and TB.Balance() == bal1, 'a faccione to who is offline: refused, nothing paid (%s)' % (r,))
A.lua.eval('function(st) st.members["G-VIA"] = nil end')(A.ns.state)
# a faccione to someone in a duel goes back: 30 seconds on who sent it, loud, with the reason
secs(31)
B.g.FIRE('DUEL_COUNTDOWN', 3)
nB = len(list(B.g.SOUNDS.values()))
A.ns.Sfide.OpenFaccione('Player-1-BBB')
fd.yes.Click(fd.yes)
secs(2)
fa = A.g.ErPattoFaccione
check(not B.g.ErPattoFaccione.shown and fa is not None and fa.shown and 'FURBETTO' in str(fa.cap.text) and 'Pietro' in str(fa.cap.text),
      'faccione in a duel: Pietro sees nothing, Dario gets it back: ' + str(fa and fa.cap.text))
check(any('corona30forte' in str(x) for x in A.g.SOUNDS.values()) and not any('corona' in str(x) for x in list(B.g.SOUNDS.values())[nB:]), 'with the loud 30 seconds, on Dario only')
check(len(list(A.ns.Tombola.SfottoOutbox().values())) == 0, 'and nothing left to send')
secs(28)
check(fa.shown, 'still there after 28 seconds')
secs(4)
check(not fa.shown, 'gone after 30')
B.g.FIRE('DUEL_FINISHED')
secs(5)
book = A.g.ErPattoDB.points[code]; book.spent = book.spent - 10; A.lua.eval("function(b) table.remove(b.fc, 1) end")(book)
# the odds ar Colosseo: 10-0 and five levels up with better gear against 0-10
oddsA = A.lua.eval('''function(ns)
  local all = { a = { guid = "a", name = "Forte", lv = 25, il = 30, stats = { t = { dw = 10, dl = 0 } }, eq = "2/1.1.3.30/2.2.3.30/3.3.3.30/4.4.4.30" },
                b = { guid = "b", name = "Debole", lv = 20, il = 18, stats = { t = { dw = 0, dl = 10 } } },
                c = { guid = "c", name = "Pari1", lv = 20, stats = { t = {} } }, d = { guid = "d", name = "Pari2", lv = 20, stats = { t = {} } } }
  local S = ns.Sfide
  return S.Quota("a", "b", all), S.Quota("b", "a", all), S.Quota("c", "d", all), S.Chance("a", "b", all)
end''')(A.ns)
check(oddsA[0] <= 110 and oddsA[1] >= 1500 and oddsA[2] == 190, 'odds: 10-0, 5 levels and gear up pays %s, the other %s; even ones 1.9 (%s)' % (oddsA[0], oddsA[1], oddsA[2]))
B.ns.db.opts.toasts = True

# ---- Casa and Er Bollettino
A.ns.UI.Show('casa')
check(A.has('Er cap tuo') and A.has("Mo' online") and A.has('Notizie') and A.has("'Sta settimana"), 'Casa: cap, online, news, week')
check(A.has('Prossimo cap') or A.has('Cap '), 'Casa shows the cap')
A.ns.Home.ShowBulletin(True)
bull = A.g.ErPattoBulletin
check(bull.shown and 'settimana 1' in str(bull.title.text) and A.has('Li titoli de la settimana') and A.has('Le piotte') and A.has('Li ricchi') and A.has('Pietro'), 'Er Bollettino of week 1: ' + str(bull.title.text))
btxt = lambda rows: ' | '.join(str(l.text) for l in rows.values())
check(A.has('Li primati') and A.has('Er PvP') and A.has('Ar Botteghino'), 'the bulletin has li primati, er PvP and ar Botteghino')
sch = [str(l.text) for l in bull.bets.values()]
check(len(sch) == 6 and all(t != '' for t in sch), 'la schedina in the bulletin: the six questions, one a line: ' + ' | '.join(sch))
check('ammazzati pe' in btxt(bull.pvp) or 'Gnente PvP' in btxt(bull.pvp), 'er PvP: pe\' strada and in BG apart: ' + btxt(bull.pvp))
check(any('Più ore giocate' in str(r.label.text) for r in bull.prim.values()), 'li primati: ' + ' | '.join(str(r.label.text) + ' ' + str(r.who.text) for r in bull.prim.values()))
# the week of the sfottò and the faccione (week 2): who mocked, who got mocked
d2 = A.ns.Bollettino.Data(2)
check(d2.shop.mocker is not None and str(d2.shop.mocker.name) == 'Dario' and str(d2.shop.mocked.name) == 'Pietro' and d2.shop.mockerN >= 2,
      'ar Botteghino of week 2: Dario mocked Pietro (%s sfottò)' % d2.shop.mockerN)

# ---- invite: a player with no patto gets a window and joins in one click
C = Client('Player-1-CCC', 'Gina'); clients.append(C)
C.login(T[0])
A.ns.InviteFriend('Gina')
secs(2)
inv = C.g.ErPattoInvite
check(inv is not None and inv.shown and 'Dario' in str(inv.text.text), "invite window on the friend's screen")
check(any('ha ricevuto' in str(x) for x in A.g.CHAT.values()), 'the inviter knows it arrived')
inv.yes.Click(inv.yes)
check(C.ns.state is not None and str(C.ns.state.code) == code, 'one click and she is in the patto')
secs(20)
check(C.ns.P.HasSettings(C.ns.state), 'she got the settings from the others')
A.ns.InviteFriend('Nessuno'); secs(10)
check(any('nun risponne' in str(x) for x in A.g.CHAT.values()), 'nobody answers: told to give the code')

# ---- wipes: Dario, Pietro, Gina and Ugo (not of the patto) in a group. Two of four dying is no wipe; all four is
GROUP = ['Dario', 'Pietro', 'Gina', 'Ugo']
for c in (A, B, C):
    c.lua.execute('''
      GRP_DEAD = {} GRP_SAVE = { IsInGroup, IsInRaid, UnitName, UnitExists, UnitIsDeadOrGhost, UnitIsVisible, UnitIsConnected }
      function GRP_ON(me, names)
        local units = { player = me }
        local i = 0
        for _, n in ipairs(names) do if n ~= me then i = i + 1 units["party" .. i] = n end end
        IsInGroup = function() return true end
        IsInRaid = function() return false end
        local old = GRP_SAVE[3]
        UnitName = function(u) if units[u] then return units[u], nil end if type(u) == "string" and u:match("^party") then return nil end return old(u) end
        UnitExists = function(u) return units[u] ~= nil end
        UnitIsDeadOrGhost = function(u) return units[u] ~= nil and GRP_DEAD[units[u]] == true end
        UnitIsVisible = function(u) return units[u] ~= nil end
        UnitIsConnected = function(u) return true end
      end
      function GRP_OFF() IsInGroup, IsInRaid, UnitName, UnitExists, UnitIsDeadOrGhost, UnitIsVisible, UnitIsConnected = unpack(GRP_SAVE) end
    ''')
    c.g.GRP_ON(str(c.name), c.lua.table_from(GROUP))
def dead(names):
    for c in (A, B, C):
        for n in GROUP: c.g.GRP_DEAD[n] = n in names
dead(['Dario']); A.g.FIRE('PLAYER_DEAD'); secs(10)
dead(['Dario', 'Pietro']); B.g.FIRE('PLAYER_DEAD'); secs(40)
check(not any('Wipe' in n for n in A.news() + B.news() + C.news()) and A.ns.News.WipeCount() == 0, 'two of four dead (Gina and Ugo still standing): no wipe')
dead([]); secs(20)
dead(['Dario', 'Gina']); A.g.FIRE('PLAYER_DEAD'); C.g.FIRE('PLAYER_DEAD'); secs(5)
dead(['Dario', 'Gina', 'Ugo']); secs(5)
dead(GROUP); B.g.FIRE('PLAYER_DEAD'); secs(15)
wn = [n for n in C.news() if 'Wipe' in n]
check(len(wn) == 1 and all(x in wn[0] for x in GROUP), 'all four dead: a wipe, with the whole group: ' + str(wn))
check(all(c.ns.News.WipeCount() == 1 for c in (A, B, C)), 'one wipe, though three of them saw it: %s' % [c.ns.News.WipeCount() for c in (A, B, C)])
seen = [str(x.title) + ' ' + str(x.sub) for x in C.ns.News.Seen.values()]
an = C.g.ErPattoAnnuncio
check(an is not None and any('WIPE' in x and 'Ugo' in x for x in seen), 'on screen in a box (not letters across it): ' + str(seen[:1]))
for c in (A, B, C): c.g.GRP_OFF()
dead([])

# ---- a death, on everyone's screen at once: up top like a ding (not in the chat): how, where, last words, in all
secs(20)
clear = A.lua.eval('function() CHAT = {} SOUNDS = {} end'); clear()
B.g.FIRE('CHAT_MSG_SAY', 'mo me sarvo', 'Pietro'); secs(1)
B.lua.eval('''function() UNITS.target = { guid = "Creature-0-1-2-3-4-77", name = "Lightning Hide", level = 12, attack = true } end''')()
B.g.FIRE('PLAYER_DEAD'); secs(2)
B.lua.eval("function() UNITS.target = nil end")()
rb = A.g.ErPattoRip
txt = (str(rb.title.text) + ' / ' + str(rb.sub.text)) if rb else ''
check(rb is not None and rb.shown and 'Pietro' in txt and 'Lightning Hide' in txt and 'mo me sarvo' in txt and 'in tutto' in txt,
      'a death: the box up top on the others\' screen within two seconds, killer, last words, deaths in all: ' + txt)
check(not any('R.I.P.' in str(x) for x in A.g.CHAT.values()), 'and nothing in the chat')
check(847 in [x for x in A.g.SOUNDS.values()], 'with its own soft sound')
check(B.g.ErPattoRip is not None and B.g.ErPattoRip.shown and 'tu' in str(B.g.ErPattoRip.title.text), 'and on the screen of who died')
secs(15)
check(not rb.shown, 'it goes by itself after a few seconds')
secs(20)
check(not rb.shown, 'and does not come back when the whole record follows')


# ---- the race to each milestone: hours played when reaching level 10
B.g.P_LEVEL = 10; B.g.FIRE('PLAYER_LEVEL_UP', 10); secs(10)
mp = A.ns.state.members['Player-1-BBB'].mp
check(mp is not None and mp[10] is not None, 'played time at level 10 shared: %s' % (mp and mp[10]))
A.ns.UI.ShowProgress('diary')
diary = A.ns.UI._views.progresso.diary
row = [b for b in diary.list.rows.values() if b.shown and b.guid == 'Player-1-BBB'][0]
row.Click(row)
check(A.has('Livello 10 in '), 'diary shows the time to reach level 10')

# ---- versions: a friend with a newer one gets you told once
A.ns.VERSION = '0.10.0'
B.ns.P.UpdateSelf(B.ns.state, B.ns.recordGuid, B.lua.table_from({'ver': '0.11.2'}), 'ver'); secs(10)
check(any('0.11.2' in str(x) and 'aggiorna' in str(x) for x in A.g.CHAT.values()), 'newer version noticed')
check(A.ns.Extras.VersionKey('dev') is None and A.ns.Extras.VersionKey('v0.10.3') > A.ns.Extras.VersionKey('0.9.9'), 'version compare')

# ---- the small things
check(A.g.ErPattoMinimapButton is not None and A.g.ErPattoMinimapButton.shown, 'minimap button')
A.ns.db.opts.minimap = False; A.ns.Fire('Refresh')
check(not A.g.ErPattoMinimapButton.shown, 'minimap button can be hidden')
check(A.g.ErPattoGuide is None and A.ns.Extras.INFO.botteghino is not None, 'no guide; each tab explains itself on the i')
_info = A.ns.Extras.INFO
check(all(_info['botteghino:' + p] is not None for p in ('tombola', 'schedina', 'sfide', 'conti', 'ricchi')) and
      A.ns.Botteghino.Page() in ('tombola', 'schedina', 'sfide', 'conti', 'ricchi'), 'the Botteghino has one i per tab')
A.lua.eval("""function() UNITS.target = { guid = "Player-1-BBB", name = "Pietro" } TT = {} end""")()
A.ns.Extras.TooltipLine(A.g.GameTooltip, 'target')
A.lua.eval("function() UNITS.target = nil end")()
check(any('Er Patto' in str(x) for x in A.g.TT.values()), 'patto line on a member\'s tooltip: ' + str(list(A.g.TT.values())))
txt = str(A.ns.Extras.ShareText())
check('Er Patto der Cap' in txt and 'Pietro' in txt and 'Dario' in txt, 'share text for Discord: ' + txt.split('\n')[0])
A.ns.Extras.ShowShare()
check(A.g.ErPattoShare.shown, 'share window')

nils = []
for page in ['adv', 'titles', 'rank', 'diary']:
    A.ns.UI.ShowProgress(page)
    nils += [t for t in A.texts() if re.search(r'\bnil\b', t)]
for tab in ['casa', 'pg', 'cap', 'gruppi', 'botteghino', 'imp', 'capo']:
    A.ns.UI.Show(tab)
    nils += [t for t in A.texts() if re.search(r'\bnil\b', t)]
check(not nils, 'no "nil" on any page: ' + str(nils[:3]))
A.ns.db.opts.testMode = True
for page in ['adv', 'titles']:
    A.ns.UI.ShowProgress(page)
A.ns.UI.Show('botteghino')
A.ns.UI.Show('casa')
check(A.has('Aldo'), 'test mode members fill the new pages too')
A.ns.db.opts.testMode = False
# ---- er duello a la gogna: the game's duel request is the yes, our windows only tell
S, SB, SC = A.ns.Sfide, B.ns.Sfide, C.ns.Sfide
for x in clients:
    x.lua.execute('EMOTES = {}; DoEmote = function(e, t) table.insert(EMOTES, e .. ":" .. tostring(t)) end; DUELS = {}; StartDuel = function(u) table.insert(DUELS, u) end; TARGETNAME = nil; UnitName = function(u) if u == "player" then return P_NAME end if u == "target" then return TARGETNAME end return nil end')
A.g.TARGETNAME, B.g.TARGETNAME, C.g.TARGETNAME = 'Pietro', 'Dario', 'Pietro'
secs(15)
def first(v): return v[0] if isinstance(v, tuple) else v
def second(v): return v[1] if isinstance(v, tuple) else None
NAMES = {A: 'Dario', B: 'Pietro', C: 'Gina'}
def duel(w, l, accepted=True):
    # the duel request accepted: the game's countdown on both screens, then the fight
    if accepted:
        for x in (w, l): x.g.FIRE('DUEL_COUNTDOWN')
        secs(2)
    T[0] += 60
    for x in (w, l): x.ns.T.OnSystemMessage('%s has defeated %s in a duel' % (NAMES[w], NAMES[l]))
    secs(10)
def ndu(x): return len(list(x.g.DUELS.values()))
def shown(x, name): f = x.g[name]; return f is not None and f.shown
gogna_windows = ['ErPattoDuelloGogna', 'ErPattoAvviso', 'ErPattoRivincita', 'ErPattoPegno', 'ErPattoPena']
def one_at_a_time(x): return sum(1 for n in gogna_windows if shown(x, n)) <= 1
balA = A.ns.Tombola.Balance()
S.OpenDuel('Player-1-BBB', 'target')
dd = A.g.ErPattoDuelloGogna
check(dd.shown and 'Pietro' in str(dd.text.text) and 'pegno' in str(dd.text.text) and 'piotte' not in str(dd.text.text), 'the duel window: no piotte, the rule in one line')
dd.yes.Click(dd.yes)
check(ndu(A) == 1 and 'Richiesta de duello' in str(dd.msg.text) and A.ns.Tombola.Balance() == balA, 'Sfida! sends the game\'s duel request, nothing paid: ' + str(dd.msg.text))
secs(2)
check(any('[Er Patto]' in str(x) and 'ha sfidato Pietro a duello a la gogna' in str(x) for x in C.g.CHAT.values()), 'the whole patto hears it: Dario called Pietro, Pietro is thinking')
av = B.g.ErPattoAvviso
check(av is not None and av.shown and 'gogna' in str(av.title.text) and 'accetta la richiesta' in str(av.text.text) and av.yes is None, 'Pietro is told what\'s at stake, no buttons of ours: ' + str(av and av.text.text))
check(ndu(B) == 0, 'Pietro sends no duel request of his own')
busy = SC.Gogna('Player-1-AAA')
check(first(busy) is False and 'ballo' in str(second(busy)), 'Gina can\'t throw one at Dario while he has one going: ' + str(second(busy)))
bet = C.g.ErPattoScommessa
check(bet is not None and bet.shown and 'Colosseo' in str(bet.title.text), 'Gina, in the same zone, can bet')
bet.stake.SetText(bet.stake, '3')
qD = C.ns.Sfide.Quota(bet.a, bet.b)
check('paga' in str(bet.qa.text) and C.ns.Sfide.QuotaText(qD) in str(bet.qa.text), 'the odds over Dario\'s name: ' + str(bet.qa.text) + ' / ' + str(bet.qb.text))
bet.pa.Click(bet.pa)
balC = C.ns.Tombola.Balance()
# the duel: Gina watching sees the game's message too, and is paid at once, with the summary in the middle
for x in (A, B): x.g.FIRE('DUEL_COUNTDOWN')
secs(2)
T[0] += 60
for x in (A, B, C): x.g.NOWV = T[0]
nsC = len(list(C.g.SOUNDS.values()))
for x in (A, B, C): x.ns.T.OnSystemMessage('%s has defeated %s in a duel' % (NAMES[A], NAMES[B]))
step(1)
pr = C.g.ErPattoPuntata
check(C.ns.Tombola.Balance() == balC + 3 * qD // 100, 'Gina bet 3 on Dario and got it back at his odds (%s) at once: %s' % (C.ns.Sfide.QuotaText(qD), C.ns.Tombola.Balance() - balC))
check(pr is not None and pr.shown and 'vinto' in str(pr.title.text) and 'Dario' in str(pr.duel.text) and C.ns.Sfide.QuotaText(qD) in str(pr.bet.text) and '3 piotte' in str(pr.bet.text),
      'the summary: ' + ' | '.join(str(t.text) for t in (pr.title, pr.duel, pr.bet, pr.net)) if pr else 'no summary')
check(any(x in (120, 878) for x in list(C.g.SOUNDS.values())[nsC:]), 'with the coins')
pts = pr.points[1]
check(str(pts[1]) == 'TOP' and str(pts[3]) == 'TOP' and pts[4] == 0, 'in the middle of the screen: ' + str(list(pts.values())))
secs(10)
check(C.ns.Tombola.Balance() == balC + 3 * qD // 100, 'and paid once, not again when the records come')
off = B.g.ErPattoRivincita
check(off is not None and off.shown and str(off.yes.text) == 'Rivincita!' and one_at_a_time(B), 'Pietro lost: offered la rivincita, alone on his screen')
check(shown(A, 'ErPattoAvviso') and 'Hai vinto' in str(A.g.ErPattoAvviso.title.text) and one_at_a_time(A), 'Dario is told he won, nothing to click')
off.yes.Click(off.yes)
secs(2)
check(ndu(B) == 1 and 'Richiesta de duello' in str(off.msg.text), 'Rivincita! sends Pietro\'s duel request')
secs(3)
check(any('dipiu' in str(x) for x in C.g.SOUNDS.values()) and any('vole la rivincita' in str(x) for x in C.g.CHAT.values()), 'the patto hears the rivincita asked, with er DI PIÙÙÙ')
check(shown(A, 'ErPattoAvviso') and 'Rivincita' in str(A.g.ErPattoAvviso.title.text) and 'settimana' in str(A.g.ErPattoAvviso.text.text), 'Dario is told what la rivincita puts at stake')
duel(B, A)
off = A.g.ErPattoRivincita
check(off is not None and off.shown and str(off.yes.text) == 'La bella!' and one_at_a_time(A), 'Pietro got even: Dario can ask for la bella')
off.yes.Click(off.yes)
secs(2)
check(shown(B, 'ErPattoAvviso') and 'bella' in str(B.g.ErPattoAvviso.title.text).lower(), 'Pietro is told about la bella')
duel(B, A)
secs(10)
check(not shown(A, 'ErPattoRivincita'), 'after la bella nobody can ask for more')
peg = B.g.ErPattoPegno
check(peg.shown and 'Dario' in str(peg.text.text) and 'settimana' in str(peg.text.text) and one_at_a_time(B), 'Pietro won la bella Dario asked for: he chooses er pegno, a week')
check(shown(A, 'ErPattoAvviso') and 'sceje' in str(A.g.ErPattoAvviso.text.text), 'Dario is told he is a la gogna, er pegno to come')
verRow = [r for r in peg.pena.radios.values() if r.v == 3][0]
verRow.Click(verRow)
check(peg.shown and peg.pena.text.shown and peg.pena.go.shown, 'er verso: the click opens the box for its word, nothing given yet')
peg.pena.go.Click(peg.pena.go)
check('Scrivi' in str(peg.err.text), 'er verso needs its word')
sanRow = [r for r in peg.pena.radios.values() if r.v == 1][0]
# (the sheep comes by a dice every five seconds: kept off here so the check below doesn't hang on a lucky roll)
sheepEvery = A.ns.Sfide.SHEEP_EVERY; A.ns.Sfide.SHEEP_EVERY = 10**9
sanRow.Click(sanRow)
check('fatto' in str(peg.msg.text), 'one click on la pecora gives it: ' + str(peg.msg.text))
secs(5)
pw = A.g.ErPattoPena
check(pw is not None and pw.shown and 'pecora' in str(pw.name.text) and 'mpecorato' in str(pw.text.text), 'Dario is told plainly what his pegno does: ' + str(pw and pw.text.text))
card = A.g.ErPattoSantino
check(card is None or not card.shown, 'la pecora is not there all the time')
A.ns.Sfide.SHEEP_EVERY = sheepEvery
A.ns.Sfide.SheepNow()
card = A.g.ErPattoSantino
check(card is not None and card.shown and str(card.who.text) == "Ricordate che Pietro te ha 'mpecorato", 'when it comes, over Dario: ' + str(card and card.who.text))
secs(2)
check(':' in str(card.caption.text), 'with the seconds left under it: ' + str(card.caption.text))
clipA = A.g.ErPattoDuelloFinito
check(clipA is not None and 'perso' in str(clipA.title.text).lower() and 'Pietro' in str(clipA.record.text), 'after the duels Dario got the loser\'s clip with the record: ' + str(clipA and clipA.record.text))
check(B.g.ErPattoDuelloFinito is not None and 'vinto' in str(B.g.ErPattoDuelloFinito.title.text).lower(), 'Pietro the winner\'s one')
gA = SC.AtGogna('Player-1-AAA')
check(gA is not None and gA.til - T[0] > 6 * 86400, 'a la gogna for a week, Gina sees it')
res = B.ns.Titles.ChatFilter(None, 'CHAT_MSG_SAY', 'ciao', 'Dario-Realm')
check('Porcello' not in str(res), 'no animal name in chat: ' + str(res))
check(str(SC.Champion()) == 'Player-1-BBB', 'Pietro sent Dario a la gogna: er Campione')
check(any('pure la bella' in n for n in C.news()) and any('Er pegno de' in n and 'pecora' in n for n in C.news()), 'news: the bella lost and er pegno')
r1 = S.Gogna('Player-1-CCC')
check(first(r1) is False and 'Stai a la gogna' in str(second(r1)), 'Dario a la gogna: no duelli a la gogna')
check(SB.BlockText('Player-1-BBB', SB.Series(), SB.Members()) is None, 'Pietro won: he can throw another one at once, no daily limit')
# not near: no request, the reason in the window
T[0] += 86400 + 60; secs(5)
C.g.TARGETNAME = None
SC.OpenDuel('Player-1-BBB')
gd = C.g.ErPattoDuelloGogna
gd.yes.Click(gd.yes)
check(ndu(C) == 0 and 'vicino' in str(gd.err.text), 'Pietro not near: no request, Gina is told: ' + str(gd.err.text))
# targeted but not playing (or out of sight): no request either
C.g.TARGETNAME = 'Pietro'
C.lua.execute('UnitIsConnected = function() return false end')
gd.yes.Click(gd.yes)
check(ndu(C) == 0 and 'vicino' in str(gd.err.text), 'Pietro in the target but not connected: no request')
C.lua.execute('UnitIsConnected = nil')
C.g.TARGETNAME = 'Pietro'
# Pietro beats Gina, she says basta, Pietro doesn't choose: the mask, a day
gd.yes.Click(gd.yes)
secs(2)
duel(B, C)
C.g.ErPattoRivincita.no.Click(C.g.ErPattoRivincita.no)
secs(5)
peg = B.g.ErPattoPegno
check(peg.shown and 'Gina' in str(peg.text.text) and "'n giorno" in str(peg.text.text), 'she said basta: Pietro chooses at once, a day')
peg.Hide(peg)
T[0] += 1000; secs(40)
g = A.ns.Sfide.AtGogna('Player-1-CCC')
check(g is not None and 0 < g.til - T[0] < 86400 and g.s.pena == 1, 'Pietro didn\'t choose: Gina gets er santino for a day')
check(shown(C, 'ErPattoPena') and 'pecora' in str(C.g.ErPattoPena.name.text) and 'schermo' in str(C.g.ErPattoPena.text.text), 'Gina is told about la pecora')
C.g.ErPattoPena.Hide(C.g.ErPattoPena)
# er piagnone
T[0] += 86400 + 60; secs(5)
B.g.TARGETNAME = 'Gina'
SB.Gogna('Player-1-CCC', 'target'); secs(2)
duel(B, C)
C.g.ErPattoRivincita.no.Click(C.g.ErPattoRivincita.no); secs(5)
peg = B.g.ErPattoPegno
row = [r for r in peg.pena.radios.values() if r.v == 4][0]
row.Click(row)
secs(10)
n0 = len([e for e in C.g.EMOTES.values() if 'CRY' in str(e)])
secs(125)
n1 = len([e for e in C.g.EMOTES.values() if 'CRY' in str(e)])
check(n1 >= n0 + 1, 'er piagnone: Gina cries every two minutes: %s -> %s' % (n0, n1))
check('piagne' in str(C.g.ErPattoPena.text.text), 'her window says so')
# la rivincita turned down: Gina beats Pietro, Pietro asks, Gina declines the duel request: Pietro a la gogna a day
T[0] += 86400 + 60; secs(5)
C.g.TARGETNAME = 'Pietro'; B.g.TARGETNAME = 'Gina'
ok = SC.Gogna('Player-1-BBB', 'target')
check(first(ok), 'Gina throws another: ' + str(second(ok)))
secs(8)
duel(C, B)
B.g.ErPattoRivincita.yes.Click(B.g.ErPattoRivincita.yes); secs(4)
check(shown(C, 'ErPattoAvviso') and 'nun accetti' in str(C.g.ErPattoAvviso.text.text), 'Gina is told what declining means')
T[0] += 20
C.g.FIRE('DUEL_FINISHED'); B.g.FIRE('DUEL_FINISHED')
secs(15)
check(any('nun ha dato la rivincita' in n for n in A.news()), 'declined: news says so')
peg = C.g.ErPattoPegno
check(peg.shown, 'Gina chooses er pegno')
row = [r for r in peg.pena.radios.values() if r.v == 6][0]
row.Click(row)
secs(10)  # whispered to each one on Forever: a few seconds more than over the channel
gB = A.ns.Sfide.AtGogna('Player-1-BBB')
check(gB is not None and gB.til - T[0] < 86400 and str(SC.Champion()) == 'Player-1-CCC', 'Pietro a la gogna a day; Gina has the crown')
check(shown(B, 'ErPattoPena') and 'servo de Gina' in str(B.g.ErPattoPena.text.text) and 'is the slave of Gina' in str(B.g.ErPattoPena.text.text), 'Pietro is told what being er servo means: ' + str(B.g.ErPattoPena.text.text))
res = A.ns.Titles.ChatFilter(None, 'CHAT_MSG_SAY', 'ciao', 'Pietro-Realm')
check('servo de Gina' in str(res[1]), 'in chat: [servo de Gina]')
B.g.TARGETNAME = 'Gina'; B.g.FIRE('PLAYER_TARGET_CHANGED'); secs(1)
check(not any('BOW' in str(e) for e in B.g.EMOTES.values()) and B.ns.Sfide.SERVO_LINE % 'Gina' == 'is the slave of Gina.', 'no game emote (the game blocks them); er servo\'s line is ready')
# a reload in the middle: the window still due comes back
T[0] += 86400 + 60; secs(5)
SC.Gogna('Player-1-BBB', 'target'); secs(8)
duel(C, B)
B.g.ErPattoRivincita.Hide(B.g.ErPattoRivincita)
B.ns.Sfide.Update()
check(not B.g.ErPattoRivincita.shown, 'closed by hand: not shown again in the same session')
B.ns.Sfide.Forget()
B.ns.Sfide.Update()
check(B.g.ErPattoRivincita.shown, 'after a reload Pietro is offered la rivincita again')
T[0] += 700; secs(40)
check(C.g.ErPattoPegno.shown and C.g.ErPattoPegno.pena.radios[1].shown, 'ten minutes passed: Gina chooses er pegno')
peg = C.g.ErPattoPegno
row = [r for r in peg.pena.radios.values() if r.v == 2][0]
row.Click(row)
secs(5)
ok = SC.Pull('Player-1-BBB', 1)
secs(3)
check(first(ok) and any('DANCE' in str(e) for e in B.g.EMOTES.values()) and any('tirà li fili' in str(e) for e in B.g.CHAT.values()), 'er burattino: Gina pulls the strings, Pietro dances and says so')
soon = SC.Pull('Player-1-BBB', 2)
check(not first(soon) and 'minuti' in str(second(soon)), 'the strings once every five minutes: ' + str(second(soon)))
secs(301)
secs(4)
again = SC.Pull('Player-1-BBB', 2)
secs(3)
check(first(again) and any('CHICKEN' in str(e) for e in B.g.EMOTES.values()), 'and five minutes later again: the chicken')
# ---- er Re de la gogna: a week; a gogna someone else asked and he won is a defence, 100 piotte (once from each,
# one a day; not when he wouldn't give the rivincita); turning one down: un pollo for everybody; on the Baretto
cr = S.Crown()
check(cr is not None and str(cr.g) == 'Player-1-CCC' and abs((cr.til - cr.since) - 7 * 86400) < 1, 'Gina has the crown, for a week')
code = A.ns.state.code
now = A.ns.U.Now()
def ev(x, **kw): return x.lua.table_from(kw)
for x in (A, C):
    log = x.ns.db.crowns[code]
    log['t1'] = ev(x, w='Player-1-CCC', l='Player-1-BBB', a='Player-1-BBB', at=now - 300)
    log['t2'] = ev(x, w='Player-1-CCC', l='Player-1-AAA', a='Player-1-AAA', at=now - 290)
    log['t3'] = ev(x, w='Player-1-CCC', l='Player-1-BBB', a='Player-1-BBB', at=now - 280)
    log['t4'] = ev(x, w='Player-1-CCC', l='Player-1-AAA', a='Player-1-AAA', at=now - 270, no=1)
balC = C.ns.Tombola.Balance()
S.Update(); C.ns.Sfide.Update(); C.ns.Tombola.Update()
cr = S.Crown()
paid = [d for d in cr.defs.values() if d.paid]
check(len(list(cr.defs.values())) == 3 and len(paid) == 1 and str(paid[0].by) == 'Player-1-BBB', 'three defences (the one without la rivincita is none), one paid: the first, from Pietro (%s)' % len(list(cr.defs.values())))
check(C.ns.Tombola.Balance() == balC + 100, 'Gina gets 100 piotte (%s)' % (C.ns.Tombola.Balance() - balC))
check(any('Corona difesa da Pietro' == str(C.ns.Tombola.LedgerText(x)) and x.g == 100 for x in C.ns.Tombola.Ledger().values()), 'in her scontrini: Corona difesa da Pietro, 100')
check(any('ha difeso la corona' in str(x) for x in A.g.CHAT.values()), 'everybody hears she defended it')
C.ns.Sfide.Update(); C.ns.Tombola.Update()
check(C.ns.Tombola.Balance() == balC + 100, 'paid once')
# Gina turns down a gogna: un pollo
nchat = len(list(A.g.CHAT.values()))
A.ns.db.crowns[code]['x:no'] = ev(A, r='Player-1-CCC', by='Player-1-AAA', at=now - 10)
S.Update()
S.Herald('no', 1, A.lua.table_from({'from': 'Player-1-AAA', 'to': 'Player-1-CCC', 'at': now - 10}), S.Members())
check(any("Gina è 'n pollo" in str(x) for x in list(A.g.CHAT.values())[nchat:]) and S.Crown().polli == 1, "the king said no: Gina è 'n pollo, for everybody")
# on the Baretto
A.ns.UI.Show('casa'); A.ns.UI.Refresh()
hv = A.ns.UI._views.casa
check('Gina' in str(hv.crownName.text) and 'Scade tra' in str(hv.crownLine.text) and 'Sfidanti stesi:|r 3' in str(hv.crownStats.text) and '+100' in str(hv.crownStats.text)
      and 'Pollo:|r |cffff40401' in str(hv.crownStats.text) and str(hv.crownTitle.text) == 'Re de la gogna',
      'the Baretto: Re de la gogna, the king, his challengers beaten, the piotte, his pollo (%s / %s / %s)' % (hv.crownName.text, hv.crownLine.text, hv.crownStats.text))
check(hv.crownOn.shown and (hv.crownModel.shown or hv.crownIcon.shown), "the king's face in the slot (his model, or his class), the little crown on his head")
# the crown on the king's nameplate: small, above his name; nobody else's
plates = {}
def mkplate(unit):
    pl = A.lua.eval('function() local p = CreateFrame("Frame") p.UnitFrame = CreateFrame("Frame", nil, p) p.UnitFrame.name = p.UnitFrame:CreateFontString() p.UnitFrame.name:Show() return p end')()
    pl.namePlateUnitToken = unit
    plates[unit] = pl
    return pl
A.g.UNITS['nameplate1'] = A.lua.table_from({'guid': 'Player-1-CCC', 'name': 'Gina'})
A.g.UNITS['nameplate2'] = A.lua.table_from({'guid': 'Player-1-BBB', 'name': 'Pietro'})
mkplate('nameplate1'); mkplate('nameplate2')
A.g.C_NamePlate = A.lua.table_from({
    'GetNamePlateForUnit': lambda u: plates.get(u),
    'GetNamePlates': lambda *a: A.lua.table_from(list(plates.values())),
})
A.g.FIRE('NAME_PLATE_UNIT_ADDED', 'nameplate1'); A.g.FIRE('NAME_PLATE_UNIT_ADDED', 'nameplate2')
c1, c2 = S.PlateCrownOf(plates['nameplate1']), S.PlateCrownOf(plates['nameplate2'])
check(c1 is not None and c1.shown and 'LeaderIcon' in str(c1.t.tex) and int(c1.w) == 16 and (c2 is None or not c2.shown),
      "Gina's nameplate: the little crown, 16, above her name; Pietro's none")
A.g.FIRE('NAME_PLATE_UNIT_REMOVED', 'nameplate1')
check(not c1.shown, 'her plate goes: the crown with it')
A.g.C_NamePlate = None
# a week later the crown is gone; the next one to win a gogna takes it, whoever beats him takes it from him
for k, x in list(A.ns.db.crowns[code].items()): x.at = x.at - 8 * 86400
S.Update()
check(S.Crown() is None and S.Champion() is None and any('è scaduta' in n for n in A.news()), 'a week later: the crown is free, and the news says so')
A.ns.UI.Refresh()
check('libera' in str(hv.crownName.text) and not hv.crownOn.shown and hv.crownIcon.shown and not hv.crownModel.shown, 'the Baretto: nobody, the crown is free (the big crown in the slot, grey)')
now = A.ns.U.Now()
A.ns.db.crowns[code]['t5'] = ev(A, w='Player-1-BBB', l='Player-1-CCC', a='Player-1-BBB', at=now - 20)
S.Update()
check(str(S.Champion()) == 'Player-1-BBB', 'the first gogna after: Pietro takes it')
A.ns.db.crowns[code]['t6'] = ev(A, w='Player-1-AAA', l='Player-1-BBB', a='Player-1-AAA', at=now - 10)
S.Update()
check(str(S.Champion()) == 'Player-1-AAA' and str(S.Crown().beat) == 'Player-1-BBB', 'Dario beats Pietro a la gogna: the crown is his')
# ---- the duels at the schedina and the tombola: the duels won by knockout against the patto, at most three a week
# from the same one; one who ran away doesn't count; who played you on that question doesn't count (losing on
# purpose to the one you played pays nothing)
TB_A, wkA = A.ns.Tombola, A.ns.Tombola.Week()
def dario(): return [m for m in A.ns.UI.Members().values() if str(m.guid) == 'Player-1-AAA'][0]
def nof(g): return [x.n for x in A.rec().dv.values() if str(x.o) == g and x.wk == wkA]
dq = A.lua.table_from({'key': 'a', 'stat': 'dv'})
for _ in range(3): A.ns.T.OnSystemMessage('Dario has defeated Pietro in a duel')
A.ns.T.OnSystemMessage('Gina has fled from Dario in a duel')
check(nof('Player-1-BBB') == [3] and nof('Player-1-CCC') == [] and A.rec().dd[1].k == 0,
      'three knockouts on Pietro: three; Gina ran away: not knocked out (%s %s)' % (nof('Player-1-BBB'), nof('Player-1-CCC')))
for _ in range(2): A.ns.T.OnSystemMessage('Dario has defeated Pietro in a duel')
check(nof('Player-1-BBB') == [3], 'two more on Pietro: still three, the most from the same one (%s)' % nof('Player-1-BBB'))
A.ns.T.OnSystemMessage('Dario has defeated Gina in a duel')
secs(2)
check(TB_A.QValue(dario(), wkA, dq) == 4 and A.rec().stats.w[wkA].dv == 4, 'Dario: three on Pietro and one on Gina, 4 at the schedina and on the card (%s %s)' % (TB_A.QValue(dario(), wkA, dq), A.rec().stats.w[wkA].dv))
pv = A.ns.state.members['Player-1-BBB']
old_vt = pv.vt
pv.vt = A.lua.table_from({'wk': wkA, 'a': 'Player-1-AAA', 'sa': 5})
secs(2)
check(TB_A.QValue(dario(), wkA, dq) == 1, 'Pietro played Dario on that question: his defeats don\'t count for Dario, only Gina\'s (%s)' % TB_A.QValue(dario(), wkA, dq))
pv.vt = old_vt
secs(2)
# the version before kept no list: this week's knockouts come from the duel log, each as many times as it's there
A.rec().dv = None
A.ns.T.BeatenFromLog()
check(nof('Player-1-BBB') == [3] and nof('Player-1-CCC') == [1] and A.rec().stats.w[wkA].dv == 4,
      'the list rebuilt from the duel log: Pietro three, Gina one, not the one who ran away (%s %s)' % (nof('Player-1-BBB'), nof('Player-1-CCC')))
# the draw: every week its own questions and card (before, a week's digit got lost and the same came back)
TB_A.SEED_AT = 0
qsets = [tuple(str(q.id) for q in TB_A.Questions(w).values()) for w in range(20, 27)]
cards = [tuple(str(c.id) for c in TB_A.Card(w).values()) for w in range(20, 27)]
check(all(qsets[i] != qsets[i + 1] for i in range(6)) and len(set(qsets)) == 7, 'the new draw: seven weeks, seven different schedine: %s' % qsets[:3])
check(all(cards[i] != cards[i + 1] for i in range(6)) and len(set(cards)) == 7, 'the new draw: seven weeks, seven different cards')
check(all(len(set(q)) == len(q) == 6 and sum(1 for x in q if x in ('dw', 'em')) <= 1 for q in qsets), 'six different questions a week, at most one rare')
TB_A.SEED_AT = 1796500000
# the dropdowns of the Sfide page: pick a member, pick what, the labels change
A.ns.Botteghino.Show('sfide')
pg = A.ns.UI._views.botteghino.sfide
bvw = A.ns.UI._views.botteghino
pg.put.Click(pg.put)
check('Scegli su chi' in str(bvw.status.text), 'Metti without a name: the reason by the piotte: ' + str(bvw.status.text))
pg.who.GetScript(pg.who, 'OnClick')(pg.who)
ch = A.g.ErPattoChoose
row = [r for r in ch.rows.values() if 'Pietro' in str(r.text.text)][0]
row.GetScript(row, 'OnClick')(row)
pg.what.GetScript(pg.what, 'OnClick')(pg.what)
row = [r for r in ch.rows.values() if 'pesci' in str(r.text.text)][0]
row.GetScript(row, 'OnClick')(row)
check(str(pg.who.label.text) == 'Pietro' and 'pesci' in str(pg.what.label.text) and not ch.shown and not ch.catcher.shown, 'the dropdowns pick and close: %s / %s' % (pg.who.label.text, pg.what.label.text))
pg.who.GetScript(pg.who, 'OnClick')(pg.who)
ch.catcher.GetScript(ch.catcher, 'OnClick')(ch.catcher)
check(not ch.shown, 'a click outside closes the list')
# it can't get stuck: the same dropdown again closes it; two seconds with the mouse away close it; it goes with its window
pg.what.GetScript(pg.what, 'OnClick')(pg.what)
pg.what.GetScript(pg.what, 'OnClick')(pg.what)
check(not ch.shown and not ch.catcher.shown, 'the same dropdown clicked again closes the list')
pg.what.GetScript(pg.what, 'OnClick')(pg.what)
upd = ch.GetScript(ch, 'OnUpdate')
A.g.MOUSE_OVER = True; upd(ch, 3)
check(ch.shown, 'the mouse on the list: it stays')
A.g.MOUSE_OVER = False; upd(ch, 1)
check(ch.shown, 'a second away: still there')
upd(ch, 1.2)
check(not ch.shown and not ch.catcher.shown, 'two seconds with the mouse away: the list closes by itself, as in 1.12')
pg.who.GetScript(pg.who, 'OnClick')(pg.who)
A.ns.UI.Hide()
upd(ch, 0.1)
check(not ch.shown, 'the window closed: its list goes too')
A.g.MOUSE_OVER = None
A.ns.UI.Show('botteghino')
# Cimitero: hovering who's a la gogna tells er pegno
B.ns.UI.ShowProgress('rip')
cv = B.ns.UI._views.progresso.cimitero
hov = [l for l in cv.shame.values() if l.gogna is not None]
check(len(hov) > 0, 'someone a la gogna in the Cimitero list')
# a fall is a fall: an old breath bar doesn't make it drowning
A.g.FIRE('MIRROR_TIMER_START', 'BREATH', 180000, 180000, -1)
secs(2)
kind = A.ns.Fun.DeathKind()
check(str(kind[0] if isinstance(kind, tuple) else kind) != 'affogato', 'a full breath bar is not drowning: ' + str(kind))
# a sfida a piotte: who fishes more until the end of the week
balA, balB = A.ns.Tombola.Balance(), B.ns.Tombola.Balance()
ok, c4 = SB.Challenge(B.lua.table_from({'to': 'Player-1-AAA', 'k': 's', 'st': 'fi', 's': 2}))
check(ok and B.ns.Tombola.Balance() == balB - 2, 'Pietro throws a sfida a piotte')
nostake = S.Challenge(A.lua.table_from({'to': 'Player-1-CCC', 'k': 's', 'st': 'q', 's': 0}))
check(first(nostake) is False and 'piotta' in str(second(nostake)), 'a sfida is always for piotte')
secs(5)
dupe = S.Challenge(A.lua.table_from({'to': 'Player-1-BBB', 'k': 's', 'st': 'q', 's': 1}))
check(first(dupe) is False, 'one open sfida at a time between two: ' + str(second(dupe)) + str(len(A.ns.Sfide.All())))
ask = A.g.ErPattoSfida
check(ask.shown and 'pesci' in str(ask.text.text) and 'gogna' not in str(ask.text.text), 'Dario gets the sfida: ' + str(ask.text.text))
ask.yes.Click(ask.yes)
secs(5)
A.ns.Botteghino.Show('sfide')
check(A.has('Lancia \'na sfida') and A.has('in corso') and A.has('Chi fa più pesci') and not A.has('Duello a la gogna'), 'the Sfide page lists it, no gogna there')
B.ns.T.Bump('fi', 7); A.ns.T.Bump('fi', 3)
secs(10)
e = A.ns.Sfide.EndOf(T[0])
T[0] = e + 60; secs(70)
r4 = A.ns.Sfide.Store().res[c4.id]
check(r4 is not None and str(r4.w) == 'Player-1-BBB' and r4.da == 7 and r4.db == 3, 'the fishing week: Pietro 7 to 3: %s %s' % (r4 and (r4.w, r4.da, r4.db), [str(x) for x in A.ns.Sfide.State(A.ns.Sfide.All()[1])]))
# ---- schedina questions change every week, the capo swaps a square, an hour in a group is a piotta
q1 = [str(q.text) for q in A.ns.Tombola.Questions(1).values()]
q2 = [str(q.text) for q in A.ns.Tombola.Questions(2).values()]
check(len(q1) == 6 and len(set(q1)) == 6 and q1 != q2 and q1 == [str(q.text) for q in B.ns.Tombola.Questions(1).values()], 'six questions a week, new each week, the same for everyone: %s / %s' % (q1, q2))
rares = [q for q in A.ns.Tombola.QPOOL.values() if q.rare]
rare_ids = set(str(q.id) for q in rares)
check(all(sum(1 for q in A.ns.Tombola.Questions(w).values() if str(q.id) in rare_ids) <= 1 for w in range(1, 12)), 'at most one rare question a week, with six')
# a week closed before the six: its three questions stay, the same three it always had
six_at = A.ns.Tombola.SIX_AT
A.ns.Tombola.SIX_AT = 4e9
q1old = [str(q.text) for q in A.ns.Tombola.Questions(1).values()]
A.ns.Tombola.SIX_AT = six_at
check(q1old == q1[:3], 'an old week keeps its three questions, the first three of the draw: %s' % q1old)
wk = A.ns.Tombola.Week()
before = [str(x.id) for x in A.ns.Tombola.Card(wk).values()]
r = A.ns.Tombola.Swap(3)
check(first(r), 'the capo swaps square 3: ' + str(r))
secs(15)
afterA = [str(x.id) for x in A.ns.Tombola.Card(wk).values()]
afterB = [str(x.id) for x in B.ns.Tombola.Card(wk).values()]
check(afterA[2] != before[2] and afterA[:2] == before[:2] and afterA == afterB, 'only that square changed, and Pietro has the same card: %s -> %s' % (before[2], afterA[2]))
check(any('cambiato' in n and 'tombola' in n for n in B.news()), 'Pietro is told')
rb = B.ns.Tombola.Swap(1)
check(first(rb) is False, 'only the capo swaps')
groups = set()
check(len(set(afterA)) == 9, 'still nine different squares')
bal = B.ns.Tombola.Balance()
B.lua.execute('IsInGroup = function() return true end; IsInRaid = function() return false end; UnitName = function(u) if u == "party1" then return "Dario" end if u == "player" then return P_NAME end return nil end')
secs(3600 + 70)
check(B.ns.Tombola.Balance() == bal + 1, 'an hour in a group with Dario: one piotta more: %s -> %s' % (bal, B.ns.Tombola.Balance()))
# playing right next to him: two an hour (one for the group, one for him close by)
B.lua.execute('UnitInRange = function(u) if u == "party1" then return true, true end return false, true end')
bal = B.ns.Tombola.Balance()
secs(1800 + 70)
check(B.ns.Tombola.Balance() >= bal + 1, 'half an hour right next to Dario: one piotta already (three an hour): %s -> %s' % (bal, B.ns.Tombola.Balance()))
check(B.ns.T.GroupRate()[0] == 3, 'the rate with one friend close by: 3 an hour (1 the group, 2 him next to me): %s' % B.ns.T.GroupRate()[0])
B.lua.execute('UnitName = function(u) local n = ({ party1 = "Dario", party2 = "Gina", party3 = "Lia", party4 = "Er Sconosciuto" })[u] if n then return n end if u == "player" then return P_NAME end return nil end; UnitInRange = function(u) return true, true end')
r = B.ns.T.GroupRate()[0]
check(r == 5, 'two friends close by (Dario, Gina): 5 an hour, at most 9; a stranger in the group counts nothing (here %s)' % r)
B.lua.execute('UnitInRange = nil')
B.lua.execute('IsInGroup = function() return false end')
# next to a friend without a group: he says where he is (once a minute, when someone of the patto is in his zone)
check(B.ns.T.GroupRate()[0] == 0, 'no group, nobody near: nothing')
A.lua.execute('MAPPOS = { x = 100, y = 200 }'); B.lua.execute('MAPPOS = { x = 120, y = 210 }')
A.ns.state.members['Player-1-BBB'].zone = str(A.g.P_ZONE)
A.ns.T.SayWhere(); secs(3)
check(B.ns.T.GroupRate()[0] == 2 and B.ns.T.GroupRate()[1] == 1, 'no group, Dario 22 yards away: 2 an hour (%s)' % (B.ns.T.GroupRate(),))
B.lua.execute('MAPPOS = { x = 400, y = 210 }')
check(B.ns.T.GroupRate()[0] == 0, 'far from him: nothing')
B.lua.execute('MAPPOS = { x = 120, y = 210 }')
A.lua.execute('MAPPOS = nil')
secs(200)
check(B.ns.T.GroupRate()[0] == 0, 'what he said goes old in two minutes and a half')
A.lua.execute('MAPPOS = { x = 100, y = 200 }')
A.ns.T.SayWhere(); secs(3)
# a quest turned in together, standing next to each other: 3 piotte each in two, once
balA, balB = A.ns.Tombola.Balance(), B.ns.Tombola.Balance()
A.g.FIRE('QUEST_TURNED_IN', 8888, 100, 0); secs(2)
B.g.FIRE('QUEST_TURNED_IN', 8888, 100, 0); secs(3)
B.g.FIRE('QUEST_TURNED_IN', 8888, 100, 0); secs(3)
check(A.ns.Tombola.Balance() == balA + 3 and B.ns.Tombola.Balance() == balB + 3, 'the same quest turned in by two: 3 piotte each, once (%s %s)' % (A.ns.Tombola.Balance() - balA, B.ns.Tombola.Balance() - balB))
check(any('Quest consegnate assieme' == str(A.ns.Tombola.LedgerText(x)) for x in A.ns.Tombola.Ledger().values()), 'and it has its line in the scontrini')
A.g.FIRE('QUEST_TURNED_IN', 8889, 100, 0); secs(2)
B.lua.execute('MAPPOS = { x = 900, y = 900 }')
B.g.FIRE('QUEST_TURNED_IN', 8889, 100, 0); secs(3)
check(A.ns.Tombola.Balance() == balA + 3 and B.ns.Tombola.Balance() == balB + 3, 'the same quest turned in far away: nothing')
# three of the patto: 6 each; Gina comes a moment later, and the first two go from 3 to 6
B.lua.execute('MAPPOS = { x = 120, y = 210 }'); C.lua.execute('MAPPOS = { x = 110, y = 190 }')
balC = C.ns.Tombola.Balance()
A.g.FIRE('QUEST_TURNED_IN', 8890, 100, 0); secs(2)
B.g.FIRE('QUEST_TURNED_IN', 8890, 100, 0); secs(3)
check(A.ns.Tombola.Balance() == balA + 6, 'two so far: 3 more for Dario (%s)' % (A.ns.Tombola.Balance() - balA))
C.g.FIRE('QUEST_TURNED_IN', 8890, 100, 0); secs(3)
check(A.ns.Tombola.Balance() == balA + 9 and B.ns.Tombola.Balance() == balB + 9 and C.ns.Tombola.Balance() == balC + 6,
      'in three: 6 each (Dario and Pietro 3 + 3 more, Gina 6) (%s %s %s)' % (A.ns.Tombola.Balance() - balA, B.ns.Tombola.Balance() - balB, C.ns.Tombola.Balance() - balC))
check(list(A.ns.T.QUEST_PAY.values()) == [3, 6, 9, 10], 'the pay: 3 in two, 6 in three, 9 in four, 10 in five')
# what was earned at 10 each before stays: "qt" quests at 10, plus "qp" piotte
st = A.rec().stats.t
check(A.ns.Tombola.QuestPiotte(A.rec()) == (st.qt or 0) * 10 + (st.qp or 0) and (st.qp or 0) == 9, 'the quests of before stay at 10, the new ones as paid (%s %s)' % (st.qt, st.qp))
A.lua.execute('MAPPOS = nil'); B.lua.execute('MAPPOS = nil'); C.lua.execute('MAPPOS = nil')
# ---- who's behind (5 levels under the others' average) earns more, but only doing things
TA = A.ns.T
mem = A.ns.state.members
fake = ['Player-1-ZZ1', 'Player-1-ZZ2', 'Player-1-ZZ3']
for i, g in enumerate(fake):
    mem[g] = A.lua.table_from({'guid': g, 'name': 'Amico%d' % i, 'lv': 30, 'up': A.ns.U.Now(), 'cls': 'WARRIOR'})
old_lv = {g: mem[g].lv for g in ('Player-1-BBB', 'Player-1-CCC')}
for g in old_lv: mem[g].lv = 30
a_lv, a_plv = A.rec().lv, A.g.P_LEVEL
A.rec().lv = 10; A.lua.execute('P_LEVEL = 10')
TA.ForgetBehind()
check(TA.Behind()[0] if isinstance(TA.Behind(), tuple) else TA.Behind(), 'Dario at 10, the others at 30: behind')
cu0 = A.ns.Tombola.CatchPiotte(A.rec()); bal0 = A.ns.Tombola.Balance()
A.g.FIRE('QUEST_TURNED_IN', 9101, 450, 0); secs(1)
check(A.ns.Tombola.CatchPiotte(A.rec()) == cu0 + 10 and A.ns.Tombola.Balance() == bal0 + 10, 'behind, a quest with experience: +10 (%s)' % (A.ns.Tombola.Balance() - bal0))
A.g.FIRE('QUEST_TURNED_IN', 9102, 0, 0); secs(1)
check(A.ns.Tombola.CatchPiotte(A.rec()) == cu0 + 10, 'a quest that gives no experience: nothing')
A.ns.Tombola.Balance()
check(any("Pe' recuperà" in str(A.ns.Tombola.LedgerText(x)) for x in A.ns.Tombola.Ledger().values()), 'its line in the scontrini')
# a minute that gives experience: one piotta every six; a minute standing still: nothing
A.lua.execute('P_XP = 100'); secs(61)
xp = 100
for _ in range(6):
    xp += 50; A.lua.execute('P_XP = %d' % xp); secs(60)
got = A.ns.Tombola.CatchPiotte(A.rec()) - cu0 - 10
check(got == 1, 'six minutes gaining experience: 1 piotta (10 an hour) (%s)' % got)
for _ in range(12): secs(60)
check(A.ns.Tombola.CatchPiotte(A.rec()) - cu0 - 10 == 1, 'twelve minutes standing still: nothing more')
# a level gained while behind: +20
A.g.FIRE('PLAYER_LEVEL_UP', 11); secs(1)
check(A.ns.Tombola.CatchPiotte(A.rec()) == cu0 + 31, 'a level while behind: +20 (%s)' % (A.ns.Tombola.CatchPiotte(A.rec()) - cu0))
# at most 100 a day
for q in range(9200, 9215): A.g.FIRE('QUEST_TURNED_IN', q, 300, 0)
secs(1)
check(A.ns.Tombola.CatchPiotte(A.rec()) == cu0 + 100, 'at most 100 a day (%s)' % (A.ns.Tombola.CatchPiotte(A.rec()) - cu0))
# an alt of someone up there: no catching up
A.rec().alts = A.lua.table_from([A.lua.table_from({'name': 'Dariomain', 'lv': 40, 'cls': 'MAGE'})])
TA.ForgetBehind()
check(not (TA.Behind()[0] if isinstance(TA.Behind(), tuple) else TA.Behind()), "the alt of one who's up with the others: not behind")
A.rec().alts = None
# back as it was
for g in fake: mem[g] = None
for g, lv in old_lv.items(): mem[g].lv = lv
A.rec().lv = a_lv; A.g.P_LEVEL = a_plv; TA.ForgetBehind()
secs(60) # (the fifteen quests' messages go out)
# ---- passing piotte: to a friend, once a day, 1 to 50, at most 100 a day to one; logged on both sides
TBa, TBb = A.ns.Tombola, B.ns.Tombola
st = A.rec().stats.t
pt0 = st.pt
st.pt = 3600
check(not TBa.CanPass('Player-1-BBB')[0] if isinstance(TBa.CanPass('Player-1-BBB'), tuple) else not TBa.CanPass('Player-1-BBB'), 'an hour with the patto: not yet (%s)' % (TBa.CanPass('Player-1-BBB'),))
st.pt = 6 * 3600
r = TBa.CanPass('Player-1-AAA')
check(not r[0], 'to himself: no (%s)' % r[1])
r = TBa.Pass('Player-1-BBB', 60)
check(not r[0] and '50' in str(r[1]), 'more than 50 at a time: no (%s)' % r[1])
balA, balB = TBa.Balance(), TBb.Balance()
r = TBa.Pass('Player-1-BBB', 20)
check(r[0] and TBa.Balance() == balA - 20, 'Dario passes 20 to Pietro: paid at once (%s)' % (TBa.Balance() - balA))
check(any('Passate a Pietro' == str(TBa.LedgerText(x)) and x.s == 20 for x in TBa.Ledger().values()), "in Dario's scontrini: Passate a Pietro, 20")
r = TBa.Pass('Player-1-CCC', 5)
check(not r[0] and 'domani' in str(r[1]), 'a second time the same day: no (%s)' % r[1])
secs(5); TBb.Update()
check(TBb.Balance() == balB + 20, 'Pietro gets the 20 (%s)' % (TBb.Balance() - balB))
check(any('Passate da Dario' == str(TBb.LedgerText(x)) and x.g == 20 for x in TBb.Ledger().values()), "in Pietro's scontrini: Passate da Dario, 20")
check(any('passato' in n for n in B.news()), 'and Pietro is told')
TBb.Update(); TBb.Update()
check(TBb.Balance() == balB + 20, 'taken once, however many times the book looks')
# a new computer for Pietro: the ones already there are marked, not counted again (his piotte carry them)
fresh = B.lua.table_from({})
TBb.TakePassed(fresh, True)
check(TBb.Received(fresh) == 0 and len(fresh.got) >= 1, 'a new book: the transfers already there are known, not counted twice')
# one who's catching up keeps his piotte
saveB = A.ns.T.Behind
A.ns.T.Behind = A.lua.eval('function() return true end')
T[0] += 86400; secs(1)
r = TBa.CanPass('Player-1-BBB')
check(not r[0] and 'recupera' in str(r[1]), "who's catching up doesn't pass them (%s)" % r[1])
A.ns.T.Behind = saveB
# the next day: Pietro already got 90 today from others: Dario can't pass 20
now = A.ns.U.Now()
gina = A.ns.state.members['Player-1-CCC']
gina_pp = gina.pp
gina.pp = A.lua.table_from([A.lua.table_from({'id': 'x1', 'to': 'Player-1-BBB', 'n': 50, 'at': now}), A.lua.table_from({'id': 'x2', 'to': 'Player-1-BBB', 'n': 40, 'at': now})])
r = TBa.Pass('Player-1-BBB', 20)
check(not r[0] and '100' in str(r[1]), 'at most 100 a day to one, from everybody (%s)' % r[1])
r = TBa.Pass('Player-1-BBB', 10)
check(r[0], 'up to 100: yes')
gina.pp = gina_pp
# li compari: "Passaje" on the friend chosen opens the dialog; why not today, in red, and the button off
A.ns.UI.Show('botteghino')
bv = A.ns.UI._views.botteghino
bv.tabRich.GetScript(bv.tabRich, 'OnClick')(bv.tabRich); A.ns.UI.Refresh()
row = [r for r in bv.rich.values() if r.guid == 'Player-1-BBB'][0]
row.GetScript(row, 'OnClick')(row); A.ns.UI.Refresh()
pb = [b for b in bv.acts.values() if 'Passaje' in str(b.text)][0]
check(pb.enabled is not False and '50' in str(pb.cost.text), 'li compari: Passaje on Pietro, 1-50 piotte (%s)' % pb.cost.text)
pb.GetScript(pb, 'OnClick')(pb)
dp = A.g.ErPattoPassa
check(dp is not None and dp.shown and 'Pietro' in str(dp.text.text) and 'domani' in str(dp.err.text), 'the dialog: to Pietro, and why not today: %s / %s / %s' % (dp and dp.err.text, A.ns.Tombola.CanPass('Player-1-BBB'), A.rec().stats.t.pt))
dp.Hide(dp)
T[0] += 86400; secs(1)
balA = A.ns.Tombola.Balance()
pb.GetScript(pb, 'OnClick')(pb)
check(dp.yes.enabled is not False and str(dp.err.text) == '', 'the next day: the dialog lets him')
dp.n.SetText(dp.n, '5')
dp.yes.GetScript(dp.yes, 'OnClick')(dp.yes)
check(A.ns.Tombola.Balance() == balA - 5 and 'Passate 5 piotte a Pietro' in str(dp.msg.text), 'Passa: 5 to Pietro, one line, the dialog closes by itself (%s)' % dp.msg.text)
st.pt = pt0
secs(5)
# the gufata: Dario jinxes Pietro, who survives; then Gina jinxes Dario, who dies
balA, balB = A.ns.Tombola.Balance(), B.ns.Tombola.Balance()
ok = S.Gufa('Player-1-BBB', 10)
check(ok and A.ns.Tombola.Balance() == balA - 10, 'gufata placed')
secs(5)
gw = B.g.ErPattoGufaWatch
check(gw is not None and gw.shown and 'Dario te gufa' in str(gw['items'][1].title.text) and '10 piotte' in str(gw['items'][1].line1.text) and ':' in str(gw['items'][1].bar.text.text), 'Pietro sees the gufata with its timer: ' + str(gw and gw['items'][1].bar.text.text))
check(A.g.ErPattoGufaWatch is not None and A.g.ErPattoGufaWatch.shown and 'gufi Pietro' in str(A.g.ErPattoGufaWatch['items'][1].title.text), 'and Dario sees his own')
B.ns.Sfide.RefreshStrip()
st = B.g.ErPattoStato
ic = [b for b in st.icons.values() if b.shown and b.data] if st else []
owl = [b for b in ic if 'Owl' in str(b.data.icon)]
check(st is not None and st.shown and owl and owl[0].border.shown and 'gufà' in str(owl[0].data.tip[1]) and ':' in str(owl[0].time.text), 'under the cap bar Pietro has the owl, red bordered, with the time: ' + str(owl and owl[0].data.tip[1]))
# the five minutes over: Pietro knows at once he lived; his record says so, and Dario knows a moment later; then
# the watch shows how it ended a few seconds and goes
T[0] += 296; secs(6)
B.ns.Sfide.Update(); B.ns.Sfide.GufaWatch()
gw = B.g.ErPattoGufaWatch
check(gw.shown and 'Sei campato' in str(gw['items'][1].bar.text.text), "at once on Pietro's screen: %s" % gw['items'][1].bar.text.text)
# (Pietro's record a few seconds after, behind the other messages of the minute)
for _ in range(15):
    secs(1)
    if A.ns.state.members['Player-1-BBB'].gz is not None: break
A.ns.Sfide.Update(); A.ns.Sfide.GufaWatch()
gwA = A.g.ErPattoGufaWatch
check(gwA.shown and 'campato' in str(gwA['items'][1].bar.text.text) and A.ns.state.members['Player-1-BBB'].gz is not None, "on Dario's too, from Pietro's record: %s" % gwA['items'][1].bar.text.text)
secs(7); A.ns.Sfide.GufaWatch(); B.ns.Sfide.GufaWatch()
check(not gw.shown and not gwA.shown, 'and a few seconds later the watch goes, on both')
check(B.ns.Tombola.Balance() == balB + 10 and A.ns.Tombola.Balance() == balA - 10, 'Pietro lived: he takes the 10')
T[0] += 100; secs(10)
balA, balC = A.ns.Tombola.Balance(), C.ns.Tombola.Balance()
ok = SC.Gufa('Player-1-AAA', 10)
secs(5)
A.ns.Fun.Said('mo\' vado a pijà er boss', 'Dario')
A.ns.Fun.OnDeath(); A.ns.T.OnDeath()
secs(40)
check(C.ns.Tombola.Balance() == balC + 5 and A.ns.Tombola.Balance() == max(0, balA - 5), 'Dario died: Gina gets half more, Dario pays 5 (or what he has): %s %s' % (C.ns.Tombola.Balance(), A.ns.Tombola.Balance()))
# li scontrini: every line adds up to the purse, and the gufata paid
for x in (A, B, C):
    lines = list(x.ns.Tombola.Ledger().values())
    tot = sum((l.g or 0) - (l.s or 0) for l in lines)
    check(tot == x.ns.Tombola.Balance(), '%s: the scontrini add up to the purse: %s vs %s' % (x.name, tot, x.ns.Tombola.Balance()))
gl = [l for l in C.ns.Tombola.Ledger().values() if str(l.k) == 'gu']
check(gl and gl[0].g == 15 and gl[0].s == 10, 'Gina\'s gufata on Dario: 10 in, 15 back')
C.ns.Botteghino.Show('conti')
check(C.has('Scontrini') and C.has('Gufata su Dario') and C.has('Messe'), 'the Scontrini page lists it')
secs(65) # (the piotte go out within a minute)
lgA = [str(C.ns.Tombola.LedgerText(l)) for l in C.ns.Tombola.LedgerOf(C.ns.state.members['Player-1-AAA']).values()]
check(any('Gufata de Gina' in t for t in lgA), 'and Gina can read Dario\'s: ' + str(lgA[:4]))
# the game blocks the emotes: remembered, and from then on a line in the emote colour for the patto
B.g.FIRE('ADDON_ACTION_BLOCKED', 'ErPatto', 'C_ChatInfo.PerformEmote()')
n0 = len(list(B.g.EMOTES.values()))
T[0] += 5
B.ns.Sfide.Emote('DANCE')
secs(3)
check(len(list(B.g.EMOTES.values())) == n0 and any('se mette a ballà' in str(m) for m in A.g.CHAT.values()), 'emote blocked once: no more tries, Dario reads the line')
# er karaoke: every song at every speed is there, and the speeds gather round 1x
import collections
media = os.path.join(ADDON, 'Media', 'karaoke')
missing = [f'k{i}_{sp:03d}.ogg' for i in range(1, 5) for sp in (50, 70, 85, 100, 115, 130, 150) if not os.path.exists(os.path.join(media, f'k{i}_{sp:03d}.ogg'))]
check(not missing, 'the karaoke files are all there: ' + str(missing))
cnt = collections.Counter(int(A.ns.Sfide.KaraSpeed()) for _ in range(2000))
check(150 < cnt[50] < 250 and 150 < cnt[150] < 250 and cnt[100] > cnt[85] > cnt[50], 'the speed: round 1x, 0.5x and 1.5x one time in ten each: ' + str(sorted(cnt.items())))
# the graveyard
rip = A.rec().rip
check(rip and 'boss' in str(rip[1].w), 'the gravestone keeps the last words')
check(any('R.I.P.' in n and 'boss' in n for n in B.news()), 'and the friends read them in the news')
B.ns.UI.ShowProgress('rip')
check(B.has('Cimitero') and B.has('R.I.P.') and B.has('Li più morti') and B.has('A la gogna'), 'Cimitero page')
holders = A.ns.Titles.Holders()
sb, scc = A.ns.Sfide.ShameOf('Player-1-BBB'), A.ns.Sfide.ShameOf('Player-1-CCC')
hp = holders['pecore']
if sb == scc:
    check(hp is None, 'A Re de le Pecore: Pietro and Gina tie (%s), so nobody has it' % sb)
else:
    check(hp and len(list(hp.keys())) == 1, 'A Re de le Pecore: only the one who went most a la gogna')
# la guardia: Dario plays an hour with the addon off (his /played grows, the addon wasn't there)
GA = A.ns.Guardia
GA.OnPlayed(50000)
secs(60)
GA.OnPlayed(50000 + 60 + 3600)
secs(5)
na = A.rec().na
check(na and 3500 <= na[1].s <= 3700, 'Dario\'s own /played tells an hour without the addon: ' + str(na and na[1].s))
# a quarter of an hour (a crash loses what the addon counted): not enough
GA.OnPlayed(50000 + 60 + 3600 + 5)
secs(60)
GA.OnPlayed(50000 + 60 + 3600 + 5 + 60 + 900)
secs(5)
check(len(list(A.rec().na.values())) == 1, 'a quarter of an hour without the addon: not written (half an hour counts)')
# Gina's addon goes quiet, but she writes in the guild chat: Pietro sees it after ten minutes
C.ns.C.Stop()
T[0] += 700; secs(5)
B.ns.Guardia.OnChat('Gina-Realm')
T[0] += 700; secs(65)
nv = B.rec().nv
check(nv and str(nv[1].g) == 'Player-1-CCC' and str(nv[1].k) == 'chat', 'Pietro saw Gina writing with the addon off: ' + str(nv and nv[1].k))
secs(40)
check(A.ns.Guardia.Report()['Player-1-CCC'] is None, 'one friend alone: not believed')
# Dario sees her too, within the hour: now it counts
A.ns.Guardia.OnChat('Gina-Realm')
T[0] += 700; secs(65)
secs(40)
rep = A.ns.Guardia.Report()
check(rep['Player-1-AAA'] is not None and rep['Player-1-CCC'] is not None and any('Pietro' in str(l) for l in rep['Player-1-CCC'].lines.values()), 'the capo\'s report has both')
A.ns.UI.Show('capo')
check(A.has('spento'), 'Capo, Membri: "addon spento" by their names')
check(any('addon spento' in n for n in A.news()), 'and the capo reads it in the news')
check(rep['Player-1-CCC'].recent and len(list(rep['Player-1-CCC'].lines.values())) == 2, 'two sightings, both listed, recent')
# three days later: still in the week's tooltip, no more red
for g, m in A.ns.state.members.items():
    for x in (m.na or {}).values(): x.at = x.at - 3 * 86400
    for x in (m.nv or {}).values(): x.at = x.at - 3 * 86400
rep = A.ns.Guardia.Report()
check(rep['Player-1-CCC'] is not None and not rep['Player-1-CCC'].recent, 'three days later: in the tooltip, no more red')
A.ns.UI.Show('capo'); A.ns.UI.Refresh()
check(not A.has('cffff4040spento'), 'Capo, Membri: no red "spento" (%s)' % [l for l in A.texts() if 'spento' in l][:3])
# on Forever everyone is "Er Something" and the game often gives just "Er": that must never point at someone
B.lua.eval('''function(st)
  st.members["G-CANARO"] = { guid = "G-CANARO", name = "Er Canaro", up = 1, lv = 20, stats = { t = {}, w = {} } }
  st.members["G-NIA"] = { guid = "G-NIA", name = "Er Nia", up = 1, lv = 20, stats = { t = {}, w = {} } }
end''')(B.ns.state)
W = B.ns.Guardia.Who
check(W(None, 'Er') is None and W(None, 'Er-Realm') is None and W('G-CANARO', 'Er') == 'G-CANARO' and W(None, 'Er Nia') == 'G-NIA',
      'la guardia: "Er" alone is nobody, the guid (or the whole name) says who')
old = B.lua.eval('function(rec) rec.nv = { { g = "Player-1-AAA", at = %d, k = "gilda" } } end' % int(T[0]))(B.rec())
repB = B.ns.Guardia.Report()['Player-1-AAA']
check(repB is None or all('gilda' not in str(l) for l in repB.lines.values()),
      'and a sighting written the old way (by first name) is not believed')
B.lua.eval('function(st) st.members["G-CANARO"] = nil st.members["G-NIA"] = nil end')(B.ns.state)
# er Giampaolato: a jump, "ahia" or "basta"; a /thanks, er Cerbero
A.ns.db.opts.testMode = True
for _ in range(12):
    name = A.ns.Sfide.TestGogna()
    if str(name) == 'Er Giampaolato': break
check(str(name) == 'Er Giampaolato', 'the test cycles to Er Giampaolato')
n0 = len(list(A.g.SOUNDS.values()))
A.ns.Sfide.OnJump()
snd = [str(x) for x in list(A.g.SOUNDS.values())[n0:]]
check(any('ahia' in x or 'basta' in x for x in snd), 'a jump: ' + str(snd))
A.ns.Sfide.OnEmote('THANK', 'Pietro')
snd = [str(x) for x in list(A.g.SOUNDS.values())[n0:]]
check(any('cerbero' in x for x in snd), '/thanks: er Cerbero')
A.ns.Sfide.OnEmote('BOW', 'Pietro')
check(len([x for x in A.g.SOUNDS.values() if 'cerbero' in str(x)]) == 1, 'other emotes: nothing')
cnt = collections.Counter('ahia' if A.lua.eval('math.random()') < 0.8 else 'basta' for _ in range(1000))
A.ns.db.opts.testMode = False
# the herald of a refusal mocks him
cl = [str(x) for x in C.g.CHAT.values() if "s'è cagato sotto" in str(x)]
# the capo changes a question nobody played; the others get the same one
TBA = A.ns.Tombola
wkq = TBA.Week()
before = str(TBA.Questions(wkq)[1].text)
sw = TBA.SwapQuestion('a')
secs(10)
after = str(TBA.Questions(wkq)[1].text)
check((sw[0] if isinstance(sw, tuple) else sw) is True and before != after and str(B.ns.Tombola.Questions(wkq)[1].text) == after, 'the capo swapped a question: %s -> %s, the same for Pietro' % (before, after))
again = TBA.SwapQuestion('a')
check((again[0] if isinstance(again, tuple) else again) is False, 'once per question a week')
# a question with giocate on it: the capo changes it anyway and the stakes go back
bb0 = B.ns.Tombola.Balance()
pb = B.ns.Tombola.Bet('b', 'Player-1-AAA', 4)
check((pb[0] if isinstance(pb, tuple) else pb) is True and B.ns.Tombola.Balance() == bb0 - 4, 'Pietro plays 4 on question b')
secs(5)
swb = TBA.SwapQuestion('b')
secs(10)
check((swb[0] if isinstance(swb, tuple) else swb) is True and B.ns.Tombola.Balance() == bb0 and not B.rec().vt.b, 'the capo changed b anyway: Pietro has his 4 back (%s -> %s)' % (bb0, B.ns.Tombola.Balance()))
pb2 = B.ns.Tombola.Bet('b', 'Player-1-AAA', 3)
check((pb2[0] if isinstance(pb2, tuple) else pb2) is True, 'and he can play the new question')
nb = B.ns.Tombola.SwapQuestion('b')
check((nb[0] if isinstance(nb, tuple) else nb) is False, 'only the capo')
# a stake has a ceiling
cap = TBA.Bet('b', 'Player-1-BBB', TBA.MAX_STAKE + 1)
check((cap[0] if isinstance(cap, tuple) else cap) is False and 'massimo' in str(cap[1]), 'no more than %d piotte per question' % TBA.MAX_STAKE)
# experience from a kill starts er karaoke as the target's death does
# er burattino who keeps running: FERMATE! until he stops; a minute and the patto knows
B.lua.execute('GetUnitSpeed = function() return PUPPET_SPEED or 0 end')
B.lua.execute('PUPPET_SPEED = 7')
tok = str(B.ns.Sfide.PUPO[4].tok)
n0 = len([e for e in B.g.EMOTES.values() if tok in str(e)])
B.ns.Sfide.Puppet(B.ns.Sfide.PUPO[4], 'Dario', 'Player-1-AAA')
secs(10)
check(B.ns.Sfide.PuppetWaiting() is not None and not any('tirà li fili da Dario' in str(x) for x in B.g.CHAT.values()), 'running: the strings wait')
fb = B.g.ErPattoFermate
check(fb is not None and fb.shown and 'FERMATE' in str(fb.big.text) and 'Dario' in str(fb.who.text) and 'secondi' in str(fb.left.text) and B.ns.Sfide.NagShown(),
      'running: FERMATE! over half the screen, with who pulls and the seconds left (%s)' % (fb and str(fb.left.text)))
B.lua.execute('PUPPET_SPEED = 0')
secs(2)
check(B.ns.Sfide.PuppetWaiting() is None and any('tirà li fili da Dario' in str(x) for x in B.g.CHAT.values()), 'he stops: the emote goes (here as the line: the game refused emotes earlier in this test)')
check(not B.g.ErPattoFermate.shown, 'and the big FERMATE goes')
B.lua.execute('PUPPET_SPEED = 7')
B.ns.Sfide.Puppet(B.ns.Sfide.PUPO[1], 'Dario', 'Player-1-AAA')
secs(65)
check(B.ns.Sfide.PuppetWaiting() is None and any('nun obbedisce' in str(x) for x in B.g.CHAT.values()), 'a minute running: the patto reads he disobeyed')
check(any('scappato' in str(x) for x in A.g.CHAT.values()), 'and his master is told')
B.lua.execute('PUPPET_SPEED = 0')
# er karaoke on a grey mob (no experience): the fight ends and I'm alive, the song plays
A.ns.db.opts.testMode = True
for _ in range(60):
    name = A.ns.Sfide.TestGogna()
    if str(name) == 'Er karaoke': break
secs(62)  # a song from the gogne above may still be on (one at a time; a slow one lasts up to a minute)
n0 = len([x for x in A.g.SOUNDS.values() if 'karaoke' in str(x)])
A.g.FIRE('PLAYER_REGEN_DISABLED'); secs(3); A.g.FIRE('PLAYER_REGEN_ENABLED'); secs(1)
check(len([x for x in A.g.SOUNDS.values() if 'karaoke' in str(x)]) == n0 + 1, 'a fight won without experience: er karaoke plays')
A.ns.db.opts.testMode = False

# ---- someone joining at level 12 (or coming back in): no ding, no Giampy, on any screen
secs(60)
for c in (A, B):
    if c.g.ErPattoDing: c.g.ErPattoDing.Hide(c.g.ErPattoDing)
N = Client('Player-1-NNN', 'Nando'); clients.append(N); N.g.P_LEVEL = 12
N.login(T[0]); N.ns.JoinPatto(code); secs(90)
check('Player-1-NNN' in [str(k) for k in A.ns.state.members.keys()] and A.ns.state.members['Player-1-NNN'].lv == 12, 'Nando is in, at 12')
fake = [c.name for c in (A, B, N) if c.g.ErPattoDing and c.g.ErPattoDing.shown]
check(not fake, 'joining at 12 is no ding: no clip anywhere %s' % fake)
check(not any('Nando' in n and 'livello' in n for n in A.news() + N.news()), 'and no ding in the news')
N.ns.T.Bump('rk', 1); N.ns.T.Bump('q', 7); secs(10)
N.ns.LeavePatto(); secs(5); N.ns.JoinPatto(code); secs(90)
check(N.stat('rk') == 1 and N.stat('q') == 7, 'out and back in from the same PC: his rare and quests are still his (%s %s)' % (N.stat('rk'), N.stat('q')))
fake = [c.name for c in (A, B, N) if c.g.ErPattoDing and c.g.ErPattoDing.shown]
check(not fake and not any('Nando' in n and 'livello' in n for n in A.news()), 'out and in again: still no ding %s' % fake)
# tonight's case, step by step: a record waiting for the data (born before the level was read, as the old versions
# did: level 1) and then its real level 6, seen by the capo who knew him at 6, and by a friend who never saw him
mk = A.lua.eval('''function(lv, fresh) return { guid = "Player-1-CORT", name = "Er Cortello", lv = lv, fresh = fresh, stats = { t = {}, w = {} } } end''')
if A.g.ErPattoDing: A.g.ErPattoDing.Hide(A.g.ErPattoDing)
nb = len(A.news())
A.ns.News.Check(mk(6, None)); A.ns.News.Check(mk(1, True)); A.ns.News.Check(mk(6, True))
check(len(A.news()) == nb and not (A.g.ErPattoDing and A.g.ErPattoDing.shown), 'back in at 1 then his real 6: no ding for who knew him')
A.ns.News.Check(A.lua.eval('''function() return { guid = "Player-1-NEW", name = "Er Novo", lv = 1, fresh = true, stats = { t = {}, w = {} } } end''')())
A.ns.News.Check(A.lua.eval('''function() return { guid = "Player-1-NEW", name = "Er Novo", lv = 6, fresh = true, stats = { t = {}, w = {} } } end''')())
check(len(A.news()) == nb and not (A.g.ErPattoDing and A.g.ErPattoDing.shown), 'new one at 1 then his real 6: no ding either')
check(A.ns.P.Join('X', 'G', 'Y').members['G'].lv == A.g.P_LEVEL, 'a new record has the real level from the start')
# dings while I was away: at login they're in the list, but no clip and no banner; only a ding while I play gets them
now = int(T[0])
def ding(lv, at):
    return A.lua.eval('''function(lv, at) return { guid = "Player-1-AWAY", name = "Er Lontano", lv = lv, fresh = nil, dl = at and { lv = lv, s = 3600, at = at } or nil, stats = { t = {}, w = {} } } end''')(lv, at)
def clip(): return bool(A.g.ErPattoDing and A.g.ErPattoDing.shown)
def hide():
    if A.g.ErPattoDing: A.g.ErPattoDing.Hide(A.g.ErPattoDing)
hide(); A.ns.News.Check(ding(8, None))
nb = len(A.news())
A.ns.News.Check(ding(9, now - 3 * 3600))
check(not clip() and 'Er Lontano' in A.news()[0] and '9' in A.news()[0], 'a ding three hours ago, arriving now: in the news, no clip')
A.ns.News.settleUntil = A.g.GetTime() + 100
A.ns.News.Check(ding(10, None))
check(not clip(), 'a ding with no time (older version) in the first minutes after login: no clip')
A.ns.News.settleUntil = 0
A.ns.News.Check(ding(11, now))
check(clip(), 'a ding just now: the clip')
hide()
N.g.P_LEVEL = 13; N.g.FIRE('PLAYER_LEVEL_UP', 13); secs(80)
check(any('Nando' in n and '13' in n for n in A.news()), 'his real ding later is told')

# a new computer (no WTF folder): the books of the piotte are gone, the record comes back from the friends.
# The piotte stay what they were, and what comes after counts on top
A.ns.Tombola.Update(); secs(5)
had = A.ns.Tombola.Balance()
pub = A.rec().pts.t
A.lua.eval('function(ns) ns.db.points = nil ns.db.sfide = nil ns.C.startedAt = GetTime() end')(A.ns)
A.ns.Tombola.Update()
check(A.rec().pts.t == pub, 'new PC: nothing published before the records are in (%s)' % A.rec().pts.t)
secs(100); A.ns.Tombola.Update()
check(A.ns.Tombola.Balance() == had and A.rec().pts.t == pub, 'new PC: the piotte are the ones of before (%s -> %s)' % (had, A.ns.Tombola.Balance()))
A.lua.eval('function(ns) local r = ns.MyRecord() r.stats.t.gp = (r.stats.t.gp or 0) + 3600 end')(A.ns)
check(A.ns.Tombola.Balance() == had + 1, 'and an hour in a group after it adds one, as always (%s)' % A.ns.Tombola.Balance())
# back on a computer whose book is old: the record that came back says 7 piotte more (won on the other PC)
A.ns.Tombola.Update(); now_bal = A.ns.Tombola.Balance()
A.lua.eval('function(ns) local r = ns.MyRecord() r.pts.t = r.pts.t + 7 ns.C.startedAt = GetTime() end')(A.ns)
A.ns.Fire('SelfRestored', A.rec())
secs(100); A.ns.Tombola.Update()
check(A.ns.Tombola.Balance() == now_bal + 7, 'old book on this PC, newer record back from the friends: its piotte count (%s -> %s)' % (now_bal, A.ns.Tombola.Balance()))

# a battleground: dying there counts nothing and says nothing; out in the world (world PvP too) it counts
secs(20)
_dt, _rips = B.stat('dt'), len(list(B.rec().rip.values()))
B.lua.execute('_IsInInstance = IsInInstance IsInInstance = function() return true, "pvp" end')
B.g.FIRE('PLAYER_DEAD'); secs(20); B.g.FIRE('PLAYER_DEAD'); secs(5)
B.lua.execute('IsInInstance = _IsInInstance')
check(B.stat('dt') == _dt and len(list(B.rec().rip.values())) == _rips and not A.g.ErPattoRip.shown, 'battleground: no death counted, no gravestone, no box (%s -> %s)' % (_dt, B.stat('dt')))
secs(20); B.g.FIRE('PLAYER_DEAD'); secs(3)
check(B.stat('dt') == _dt + 1 and A.g.ErPattoRip.shown, 'out in the world it counts again, with the box')
# the battleground deaths from before (counted then): they go once, from the count, the gravestones, the diary
B.lua.eval('''function(ns)
  local now = GetServerTime()
  local r = ns.MyRecord()
  table.insert(r.rip, 1, { at = now - 50, k = "pvp", by = "Horde Guy", z = "Warsong Gulch", lv = 19 })
  table.insert(r.rip, 2, { at = now - 80, k = "pvp", by = "Horde Guy", z = "Warsong Gulch", lv = 19 })
  r.stats.t.dt = r.stats.t.dt + 2
  local j = ns.J.Get()
  table.insert(j.deaths, { at = now - 80, z = "Warsong Gulch", inst = "pvp" })
  table.insert(j.deaths, { at = now - 50, z = "Warsong Gulch", inst = "pvp" })
  ns.db.fixed = ns.db.fixed or {}
  ns.db.fixed["bgdeaths:" .. ns.recordGuid] = nil
end''')(B.ns)
_dt2 = B.stat('dt')
n = B.ns.Fun.FixBattlegroundDeaths()
check(n == 2 and B.stat('dt') == _dt2 - 2 and not any(str(g.z) == 'Warsong Gulch' for g in B.rec().rip.values()) and not any(str(d.z) == 'Warsong Gulch' for d in B.ns.J.Get().deaths.values()),
      'battleground deaths from before: gone from the count, the gravestones and the diary (%s, %s -> %s)' % (n, _dt2, B.stat('dt')))
check(B.ns.Fun.FixBattlegroundDeaths() == 0, 'and only once')
check(not any(str(x.g.z) == 'Warsong Gulch' for x in A.ns.Sfide.Graves().values()), 'and the Cimitero shows none, whoever still has them')

# the week behind the totals (an old life given back before 1.0.9 went to the totals only): the tombola counts again
wk = A.ns.M.WeekIndex(A.ns.state.settings, int(T[0]))
A.lua.eval('''function(ns, wk)
  local r = ns.MyRecord()
  r.stats.t.rk = (r.stats.t.rk or 0) + 2
  r.rl = { { at = GetServerTime() - 60, n = "Brokespear", z = "Durotar" }, { at = GetServerTime() - 3600, n = "Swiftmane", z = "Durotar" } }
  ns.db.fixed = ns.db.fixed or {}
  ns.db.fixed["weeks:" .. ns.recordGuid] = nil
end''')(A.ns, wk)
_wrk = (A.rec().stats.w[wk].rk if A.rec().stats.w[wk] else 0) or 0
A.ns.Fun.FixWeekGaps()
check((A.rec().stats.w[wk].rk or 0) >= max(2, _wrk), 'two rari of this week the tombola had missed: counted in the week now (%s -> %s, week %s)' % (_wrk, A.rec().stats.w[wk].rk, wk))

# ---- Ar Colosseo: only who can watch the duel bets (100 yards), and a duel turned down gives the bets back
secs(120)
for x, pos in ((A, (100, 100)), (B, (102, 100)), (N, (900, 100))):
    x.lua.eval('function(x, y) MAPPOS = { x = x, y = y } end')(*pos)
cb = N.g.ErPattoScommessa
if cb is not None: cb.Hide(cb)
B.g.FIRE('DUEL_REQUESTED', 'Dario'); secs(3)
cb = N.g.ErPattoScommessa
check(cb is None or not cb.shown, 'Nando 800 yards away in the same zone: no window to bet')
N.lua.eval('function() MAPPOS = { x = 160, y = 100 } end')()
B.ns.Sfide.Live('Player-1-AAA', 'Player-1-BBB')  # (the same duel, told again: once in 90 seconds)
secs(100); B.g.FIRE('DUEL_REQUESTED', 'Dario'); secs(3)
cb = N.g.ErPattoScommessa
check(cb is not None and cb.shown, 'Nando 60 yards from the duel: the window to bet')
balC = N.ns.Tombola.Balance()
cb.stake.SetText(cb.stake, '4'); cb.pa.Click(cb.pa); secs(1)
check(N.ns.Tombola.Balance() == balC - 4, 'he puts 4 on it')
for x in (A, B): x.g.FIRE('DUEL_FINISHED')
secs(8)
check(N.ns.Tombola.Balance() == balC and any("nun c'è stato" in n for n in N.news()), 'turned down: his 4 piotte back at once (%s -> %s)' % (balC, N.ns.Tombola.Balance()))
# the window to bet: 5 seconds with a bar counting them, then gone; or gone at once when the duel starts
secs(100); B.g.FIRE('DUEL_REQUESTED', 'Dario'); secs(1)
cb = N.g.ErPattoScommessa
check(cb.shown and cb.bar.shown and 'second' in str(cb.bar.text.text), 'the window to bet with its bar: ' + str(cb.bar.text.text))
secs(5)
check(not cb.shown, 'five seconds and it goes')
secs(100); B.g.FIRE('DUEL_REQUESTED', 'Dario'); secs(1)
check(cb.shown, 'a new duel: the window again')
B.g.FIRE('DUEL_COUNTDOWN'); secs(1)
check(not cb.shown, 'the duel starts: the window goes at once')
for x in (A, B, N): x.lua.eval('function() MAPPOS = nil end')()

# the right-click menu finds the member however the game gives the name (Forever: "Er" and "Nia" apart)
look = A.lua.eval('''function(ns)
  ns.state.members["G-ERNIA"] = { guid = "G-ERNIA", name = "Er Nia", stats = { t = {}, w = {} } }
  ns.state.members["G-ERGNO"] = { guid = "G-ERGNO", name = "Er Gnomo", stats = { t = {}, w = {} } }
  local S = ns.Sfide
  local r = { S.MemberByName("Er", nil, "Nia"), S.MemberByName("Er Nia"), S.MemberByName("Er-Gnomo"), S.MemberByName("Er") or "nobody", (S.MemberByName("Pietro")) }
  ns.state.members["G-ERNIA"], ns.state.members["G-ERGNO"] = nil, nil
  return table.concat(r, ",")
end''')(A.ns)
check(str(look) == 'G-ERNIA,G-ERNIA,G-ERGNO,nobody,Player-1-BBB', 'right click: "Er" + "Nia" is Er Nia, "Er" alone is nobody, "Pietro" still Pietro: ' + str(look))

# ---- a la gogna, the edge cases: only the duel of an accepted request counts
NAMES[N] = 'Nando'
def series_with(x, other):
    for s_ in x.ns.Sfide.Series().values():
        if {str(s_.a), str(s_.b)} == {str(x.ns.recordGuid), other}: return s_
    return None
secs(200)
A.g.TARGETNAME = 'Nando'
r = A.ns.Sfide.Gogna('Player-1-NNN', 'target'); secs(3)
check(first(r) is not False, 'Dario throws a duello a la gogna at Nando: ' + str(r))
# 1) Nando never accepts it; two minutes later Dario asks him a normal duel and they fight it: not a la gogna
secs(120)
N.g.FIRE('DUEL_REQUESTED', 'Dario')
secs(2)
duel(A, N)
s1 = series_with(A, 'Player-1-NNN')
check(s1 is not None and str(s1.state) != 'chiusa' and A.ns.Sfide.AtGogna('Player-1-NNN') is None,
      'not accepted, then a normal duel won: Nando is NOT a la gogna (%s)' % (s1 and s1.state))
# 2) a new one, turned down (the request ends without a duel); then a normal duel right after: not a la gogna
secs(200)
r = A.ns.Sfide.Gogna('Player-1-NNN', 'target'); secs(3)
for x in (A, N): x.g.FIRE('DUEL_FINISHED')
secs(6)
duel(A, N)
check(A.ns.Sfide.AtGogna('Player-1-NNN') is None, 'turned down, then a normal duel: Nando is NOT a la gogna')
# 3) and one accepted and fought, on WoW Forever (no countdown event), a long duel: that one counts, and nobody
# is told he ran away while they fight
secs(200)
r = A.ns.Sfide.Gogna('Player-1-NNN', 'target'); secs(3)
T[0] += 100; secs(5)
check(not any('cagato' in n for n in B.news() + C.news()), 'a long duel, no countdown: nobody hears he ran away')
duel(A, N, accepted=False)
s3 = series_with(A, 'Player-1-NNN')
check(s3 is not None and str(s3.state) in ('rivincita', 'chiusa') and len(list(s3.duels.values())) == 1, 'accepted and fought (no countdown): the duel counts a la gogna (%s)' % (s3 and s3.state))
sN = series_with(N, 'Player-1-AAA')
check(sN is not None and str(sN.state) == str(s3.state), 'and Nando reads it the same (%s)' % (sN and sN.state))
check(any('accettato' in n for n in B.news()), 'the patto hears he took it')
A.g.TARGETNAME = 'Pietro'

# the capo gives the squadra more hours in the middle of the week: the cap goes up now, for him and for Pietro
st0 = A.ns.MyStatus(); wk0 = st0.week; cap0 = st0.cap
ok, frm = A.ns.P.SetPace(A.ns.state, A.ns.me, 't1', 60)
secs(10)
capA, capB = A.ns.MyStatus().cap, B.ns.MyStatus().cap
check(ok and frm == wk0 and capA > cap0 and capB == capA, 'more hours mid-week: from this week (%s), cap %s -> %s, Pietro too (%s)' % (frm, cap0, capA, capB))
check(any("cap de 'sta settimana mo' è" in str(m) and str(capA) in str(m) for m in B.g.CHAT.values()), 'and Pietro is told the new cap')
ok, frm2 = A.ns.P.SetPace(A.ns.state, A.ns.me, 't1', 70)
secs(10)
check(frm2 == wk0 and B.ns.MyStatus().cap >= capA, 'changed again the same week: still this week (%s), cap %s' % (frm2, B.ns.MyStatus().cap))

# ---- a gogna nobody answers: three minutes after, the two are free (Gina calls Pietro, he lets it run out)
secs(700)
okq = SC.Gogna('Player-1-BBB')
secs(30)
def blk(x): return str(x.ns.Sfide.Block('Player-1-BBB', x.ns.Sfide.Series())[0]) if isinstance(x.ns.Sfide.Block('Player-1-BBB', x.ns.Sfide.Series()), tuple) else str(x.ns.Sfide.Block('Player-1-BBB', x.ns.Sfide.Series()))
b1 = blk(C)
secs(160)
b2 = blk(C)
check(first(okq) is True and b1 == 'aperto' and b2 == 'None', 'Pietro let Gina\'s gogna run out: in ballo at first (%s), free three minutes after (%s)' % (b1, b2))

# ---- the bulletins of the weeks before: the one of the week just ended is kept, and can be opened again later
A.ns.db.opts.testMode = False
BL = A.ns.Bollettino
wkL = int(A.ns.M.WeekIndex(A.ns.state.settings, T[0])) - 1
if wkL < 1:
    T[0] += 7 * 86400; secs(5); wkL += 1
BL.Show(wkL)
rich1 = str(bull.rich[1].name.text)
k0 = list(BL.Kept().values())
check(k0[0] == wkL, 'the bulletin of the week just ended (%d) is kept: %s' % (wkL, k0))
T[0] += 7 * 86400; secs(5)
check(list(BL.Kept().values())[:2] == [wkL + 1, wkL], 'a week later: one more to pick from: ' + str(list(BL.Kept().values())))
BL.Show(wkL)
check(bull.shown and ('settimana %d' % wkL) in str(bull.title.text) and str(bull.rich[1].name.text) == rich1 and 'come stava' in str(bull.foot.text) and bull.week.shown,
      'the old one opens as it was (%s), with the list of the weeks' % rich1)
BL.Show(wkL + 1)
check(('settimana %d' % (wkL + 1)) in str(bull.title.text) and 'come stava' not in str(bull.foot.text), 'and back to the last one')
bull.Hide(bull)

# ---- la linguaccia der Giampaolo: over the cap, the photo on the whole screen until the cap comes up, or 500 piotte
TBl = A.ns.Tombola
stl = A.ns.MyStatus()
capl = int(stl.cap)
lv_was = A.rec().lv
A.rec().lv = capl
A.ns.UI.Refresh()
lw = A.g.ErPattoLinguaccia
check(lw is None or not lw.shown, 'at the cap: no linguaccia')
A.rec().lv = capl + 2
A.ns.UI.Refresh()
lw = A.g.ErPattoLinguaccia
check(lw is not None and lw.shown and 'FURBETTO' in str(lw.big.text) and 'linguaccia' in str(lw.sub.text) and str(capl) in str(lw.small.text) and lw._mouse is not True,
      'two levels over the cap: the Giampaolo on the whole screen, clicks go through (%s / %s)' % (lw and lw.big.text, lw and lw.small.text))
check(abs(float(lw.l._alpha) - 0.15) < 0.01 and abs(float(lw.r._alpha) - 0.15) < 0.01, 'the photo at 15%')
# not enough piotte: the dialog says how many are missing, the button is off
book = TBl.Book()
carry0 = book.carry or 0
book.carry = carry0 - TBl.Balance() + 120
lw.pay.GetScript(lw.pay, 'OnClick')(lw.pay)
dl = A.g.ErPattoLevaLinguaccia
check(dl is not None and dl.shown and '500 piotte' in str(dl.text.text) and 'mancano 380' in str(dl.err.text) and dl.yes.enabled is False,
      'with 120 piotte: te ne mancano 380 (%s)' % (dl and dl.err.text))
dl.Hide(dl)
book.carry = (book.carry or 0) - TBl.Balance() + 700
bal_l = TBl.Balance()
lw.pay.GetScript(lw.pay, 'OnClick')(lw.pay)
check(dl.yes.enabled is not False and str(dl.err.text) == '', 'with 700: the dialog lets him (%s)' % bal_l)
dl.yes.GetScript(dl.yes, 'OnClick')(dl.yes)
check(TBl.Balance() == bal_l - 500 and not lw.shown and 'levata' in str(dl.msg.text), 'paid 500: the linguaccia goes, one line (%s)' % (bal_l - TBl.Balance()))
check(any(str(x.k) == 'li' and 'Linguaccia' in str(TBl.LedgerText(x)) for x in TBl.Ledger().values()), 'its line in the scontrini')
A.ns.UI.Refresh()
check(not lw.shown and TBl.Linguaccia() is None, 'still over the same cap: it stays away')
check(TBl.PayLinguaccia()[0] is False, 'nothing to pay twice')
# a new book (a new computer): the line shared in the record still says it was paid
li_keep = book.li
book.li = None
check(TBl.LinguacciaPaid(capl), 'a new book: paid, from the shared lines (%s)' % [str(x.k) for x in (A.rec().lg or {}).values()])
book.li = li_keep
# er capo's try: /patto linguaccia shows it on his screen at his cap, "paying" ends it for free
A.rec().lv = capl
A.ns.UI.Refresh()
balT = TBl.Balance()
A.g.SlashCmdList.ERPATTO('linguaccia')
check((not A.ns.IsCapo()) or (lw.shown and 'De prova' in str(lw.small.text)), 'er capo, at his cap: /patto linguaccia shows the try (%s)' % lw.small.text)
if A.ns.IsCapo():
    lw.pay.GetScript(lw.pay, 'OnClick')(lw.pay)
    check(dl.yes.enabled is not False, 'the try: the button works without piotte')
    dl.yes.GetScript(dl.yes, 'OnClick')(dl.yes)
    check(not lw.shown and TBl.Balance() == balT and 'prova' in str(dl.msg.text), 'and "paying" ends it for nothing (%s)' % dl.msg.text)
A.rec().lv = capl + 2
A.ns.UI.Refresh()
# paid for this cap only: a higher cap he's still over brings it back
check(not TBl.LinguacciaPaid(capl + 2), 'another cap: not paid')
A.rec().lv = lv_was
book.carry = carry0
A.ns.UI.Refresh()

# ---- li scontrini condivisi: the last 40 lines for everyone; the running totals don't go out again for nothing
same = A.lua.eval('function(a, b) return a == b end')
sfo_was = book.sfo
book.sfo = A.lua.table_from([A.lua.table_from({'at': int(T[0]) - 60 * i, 'o': 'Player-1-BBB'}) for i in range(1, 46)])
TBl.Update(); secs(90) # (a minute, then the parts by whisper)
nA = len(list(A.rec().lg.values()))
seenB = B.ns.state.members['Player-1-AAA']
nB = len(list((seenB.lg or {}).values())) if seenB else 0
check(nA == 40 and nB == 40, 'my last 40 lines in my record, and Pietro reads all 40 (%d / %d)' % (nA, nB))
lg_before = A.rec().lg
T[0] += 300; A.ns.P.UpdateSelf(A.ns.state, A.ns.recordGuid, A.lua.table_from({'zone': 'Elwynn Forest x'}), 'zone')
TBl.Update()
check(same(A.rec().lg, lg_before), 'my record changes, the piotte don\'t: the lines don\'t go out again')
A.ns.UI.Show('botteghino')
A.ns.Botteghino.Show('conti'); A.ns.UI.Refresh()
bvc = A.ns.UI._views.botteghino
rows_on = [r for r in bvc.contiRows.values() if str(r[2].text or '') != '']
bar = A.g.ErPattoScontriniScrollBar
check(len(rows_on) > 40 and (bar is None or bar.shown), 'the Scontrini: every line of mine, scrolling (%d)' % len(rows_on))
book.sfo = sfo_was
TBl.Update(); secs(5)

# ---- li sfizi: er jukebox, er cartellone, er paparazzo
SZ = A.ns.Sfizi
def R(x): return x if isinstance(x, tuple) else (x, None)
def R2(x): return R(x)[:2]
def rich(c, n):
    # (the balance shows no less than zero: step until it's right)
    b = c.ns.Tombola.Book()
    for _ in range(4):
        if c.ns.Tombola.Balance() == n: break
        b.carry = (b.carry or 0) + n - c.ns.Tombola.Balance() + (1000 if c.ns.Tombola.Balance() == 0 else 0)
for c in (A, B, C): rich(c, 400)
# (er cartellone's 150: from the day it changed; the test's days are before it)
for c in (A, B, C): c.ns.Sfizi.CB_SINCE = 0
secs(70)
# er jukebox: 20 piotte, everybody playing hears it; not while another one plays. Its own files, louder (the stub
# says they're there); 1x for now (one in four comes out "storta": below)
for c in (A, B, C):
    c.lua.execute('PlaySoundFile = function(f) table.insert(SOUNDS, f) return f:find("jukebox", 1, true) ~= nil end')
    c.ns.Sfizi.JB_STORTE = 0
nS = len(list(B.g.SOUNDS.values()))
balA = A.ns.Tombola.Balance()
ok = R(SZ.Jukebox('corona'))[0]
check(ok is True and A.ns.Tombola.Balance() == balA - 20, 'er jukebox: Corona, 20 piotte (%s)' % (balA - A.ns.Tombola.Balance()))
check(any('jukebox\\corona_100.ogg' in str(x) for x in A.g.SOUNDS.values()) and not any('corona20' in str(x) for x in A.g.SOUNDS.values()),
      "it plays for me: the jukebox's own file, louder")
secs(3)
heard = [str(x) for x in list(B.g.SOUNDS.values())[nS:]]
check(any('jukebox\\corona_100' in x for x in heard) and any('Er jukebox' in str(l) and 'Corona' in str(l) for l in B.g.CHAT.values()),
      'Pietro hears it too, with a line in the chat (%s)' % heard)
okB, whyB = R2(B.ns.Sfizi.Jukebox('dipiu'))
check(okB is False and 'Corona' in str(whyB) and 'finisce tra' in str(whyB), 'Pietro while it plays: no (%s)' % whyB)
check(any(str(x.k) == 'jb' and 'Corona' in str(A.ns.Tombola.LedgerText(x)) for x in A.ns.Tombola.Ledger().values()), 'in the scontrini: Er jukebox: «Corona»')
A.ns.Botteghino.Show('sfizi'); A.ns.UI.Refresh()
bv = A.ns.UI._views.botteghino
check('Corona' in str(bv.sfizi.jbNow.text) and 'min' not in str(bv.sfizi.jbNow.text), 'the page: what plays, no wait of minutes (%s)' % bv.sfizi.jbNow.text)
check(not hasattr(bv.sfizi, 'listen') or bv.sfizi.listen is None, 'no "Senti": nobody hears it before paying')
secs(19)
nS = len(list(A.g.SOUNDS.values()))
okB, whyB = R2(B.ns.Sfizi.Jukebox('d:matto'))
secs(3)
check(okB is True and any('jukebox\\d_matto_100' in str(x) for x in list(A.g.SOUNDS.values())[nS:]), 'Corona over, Pietro puts er ding de Er Matto right away: Dario hears it (%s)' % whyB)
# a song that comes late (a record arriving minutes after) isn't played
nS = len(list(B.g.SOUNDS.values()))
B.ns.state.members['Player-1-ZZ1'].sz = B.lua.table_from([B.lua.table_from({'k': 'jb', 'at': int(T[0]) - 300, 's': 'k3'})])
B.ns.Sfizi.Check()
check(not any('k3_' in str(x) for x in list(B.g.SOUNDS.values())[nS:]), 'a song five minutes old, come late: not played')
B.ns.state.members['Player-1-ZZ1'].sz = None
secs(10)
# two at the same moment: the second gets his piotte back
balA, balB = A.ns.Tombola.Balance(), B.ns.Tombola.Balance()
okA = R(SZ.Jukebox('k1'))[0]; okB = R2(B.ns.Sfizi.Jukebox('k2'))[0]
check(okA is True and okB is True, 'two at the same moment, before they know of each other: both paid')
secs(5)
check(A.ns.Tombola.Balance() == balA - 20 and B.ns.Tombola.Balance() == balB, 'the second (Pietro) gets his 20 back (%d / %d)' % (balA - A.ns.Tombola.Balance(), balB - B.ns.Tombola.Balance()))
check(any(str(x.k) == 'jb' and 'ridate' in str(B.ns.Tombola.LedgerText(x)) for x in B.ns.Tombola.Ledger().values()), "his line says so: ridate, er posto era già preso")
check(not any(str(x.k) == 'jb' and str(x.s) == 'k2' for x in (B.rec().sz or {}).values()), 'and it leaves his record')
# two in three come out "storte": the buyer's addon picks the speed, everybody hears the same one, as long as it lasts
secs(30)
A.ns.Sfizi.JB_STORTE = 2
picks = [int(A.ns.Sfizi.PickSpeed()) for _ in range(6000)]
odd = sum(1 for p in picks if p != 100)
check(3800 <= odd <= 4200 and set(picks) == {40, 60, 80, 100, 130, 160, 200}, 'two in three come out storte (%d in 6000), from 0.4x to 2x' % odd)
realPick = A.ns.Sfizi.PickSpeed
A.ns.Sfizi.PickSpeed = A.lua.eval('function() return 40 end')
nS = len(list(B.g.SOUNDS.values()))
r = R(SZ.Jukebox('corona'))
check(r[0] is True and int(r[2] or 0) == 40, "storta: Corona at 0.4x (%s)" % (r,))
secs(3)
heard = [str(x) for x in list(B.g.SOUNDS.values())[nS:]]
check(any('jukebox\\corona_040' in x for x in heard), 'Pietro hears it at the same speed (%s)' % heard)
check(any('Corona' in str(l) and '0,4x' in str(l) for l in B.g.CHAT.values()), 'his chat line says "a 0,4x"')
okB, whyB = R2(B.ns.Sfizi.Jukebox('dipiu'))
secs(30)
okB2, whyB2 = R2(B.ns.Sfizi.Jukebox('dipiu'))
secs(14)
okB3, whyB3 = R2(B.ns.Sfizi.Jukebox('dipiu'))
check(okB is False and okB2 is False and okB3 is False, 'at 0.4x its 20 s last 50: still playing 47 s later (%s)' % whyB3)
secs(8)
okB, whyB = R2(B.ns.Sfizi.Jukebox('dipiu'))
check(okB is True, 'over after 50 s: free again (%s)' % whyB)
A.ns.Sfizi.PickSpeed = realPick
A.ns.Sfizi.JB_STORTE = 0
# every song of the list, at every speed, as long as the list says (or a little less)
import os as _os, subprocess as _sp, shutil as _sh
_jb = _os.path.join(_os.path.dirname(_os.path.abspath(__file__)), '..', 'Media', 'jukebox')
_probe = _sh.which('ffprobe')   # (not on GitHub's machine: there only that the files are there)
_bad = []
for song in A.ns.Sfizi.Songs().values():
    sid = str(song.id).replace(':', '_')
    for sp in (40, 60, 80, 100, 130, 160, 200):
        f = _os.path.join(_jb, '%s_%03d.ogg' % (sid, sp))
        if not _os.path.exists(f): _bad.append((sid, sp, 'missing')); continue
        if _probe and (sp == 100 or sp == 40):
            d = float(_sp.run(['ffprobe', '-v', 'error', '-show_entries', 'format=duration', '-of', 'csv=p=0', f], capture_output=True, text=True).stdout or 0)
            want = int(song.s) * 100 / sp
            if not (d <= want + 0.05 and want - d < 2.2 * 100 / sp): _bad.append((sid, sp, round(d, 1), want))
check(not _bad, 'every jukebox song, at every speed, with its length (%s)' % _bad[:5])
secs(15)
# in test mode the capo's song goes to everybody for real, and he pays nothing
spentA = int(A.ns.Tombola.Book().spent or 0)
A.ns.db.opts.testMode = True
nS = len(list(B.g.SOUNDS.values()))
r = R(SZ.Jukebox('cerbero'))
secs(3)
A.ns.db.opts.testMode = False
check(r[0] is True and any('jukebox\\cerbero_100' in str(x) for x in list(B.g.SOUNDS.values())[nS:]) and int(A.ns.Tombola.Book().spent or 0) == spentA,
      'test mode: the capo puts one, Pietro hears it, nothing paid (%s)' % (r,))

secs(10)
# er cartellone: 150 piotte, big at the top of the Baretto and of everybody's screen for as long as it's up; covering
# it costs 10 more than it did; the boxes under it move down
okC, whyC = R(SZ.Cartellone('x' * 61))
check(okC is False and '60' in str(whyC), 'more than 60 letters: no (%s)' % whyC)
check(R(SZ.Cartellone('   '))[0] is False, 'nothing written: no')
check(int(SZ.Price('cb')) == 150, 'none up: 150 piotte (%s)' % SZ.Price('cb'))
balA = A.ns.Tombola.Balance()
ok = R(SZ.Cartellone("Er Pietro è 'n pollo!"))[0]
check(ok is True and A.ns.Tombola.Balance() == balA - 150, 'Dario puts it up: 150 piotte (%s)' % (balA - A.ns.Tombola.Balance()))
secs(3)
B.ns.UI.Show('casa'); B.ns.UI.Refresh()
hv = B.ns.UI._views.casa
check(ok is True and hv.cbBox.shown and "Er Pietro è 'n pollo!" in str(hv.cbText.text) and 'Dario' in str(hv.cbBy.text) and 'ancora 24 h' in str(hv.cbBy.text),
      "Pietro's Baretto: Dario's line on top (%s / %s)" % (hv.cbText.text, hv.cbBy.text))
check(int(hv.newsFit) == 2 and int(hv.weekFit) == 5, 'the boxes under it: fewer lines (%s news, %s week)' % (hv.newsFit, hv.weekFit))
check(any('attaccato er cartellone' in n for n in B.news()), 'and the news says so')
def board(c):
    b = c.g.ErPattoCartellone
    return (str(b.text.text), str(b.by.text)) if b is not None and b.shown else None
check(board(B) is not None and board(B)[0] == "Er Pietro è 'n pollo!" and 'Dario' in board(B)[1],
      "on Pietro's screen: the sentence at the top, Dario's under it (%s)" % (board(B),))
check(board(A) is not None and board(A)[0] == "Er Pietro è 'n pollo!", "and on Dario's, who put it up")
bB = B.g.ErPattoCartellone
check(bB._mouse and bB.scripts.OnDragStart is not None, 'it can be dragged')
bB.scripts.OnDragStart(bB); bB.ClearAllPoints(bB); bB.SetPoint(bB, 'TOPLEFT', B.g.UIParent, 'TOPLEFT', 40, -300); bB.scripts.OnDragStop(bB)
saved = B.ns.db.ui.board
check(saved is not None and str(saved[1]) == 'TOPLEFT', 'Pietro drags it: the place kept (%s)' % (saved and list(saved.values()),))
B.ns.Sfizi.RefreshBoard()
pt = bB.points[1] if bB.points else None
check(pt is not None and str(pt[1]) == 'TOPLEFT' and len(bB.points) == 1, 'and it stays there when it comes back')
check(int(SZ.Price('cb')) == 160 and int(B.ns.Sfizi.Price('cb')) == 160, 'with it up, covering it costs 160 (%s)' % SZ.Price('cb'))
okB, whyB = R(B.ns.Sfizi.Cartellone('Mo tocca a me'))
check(okB is False and 'nun se pò coprì' in str(whyB), 'Pietro covers it within the hour: no (%s)' % whyB)
secs(7200)
check(board(B) is not None and board(A) is not None, 'two hours later still on the screens (it stays as long as it is up)')
balB = B.ns.Tombola.Balance()
okB, whyB = R(B.ns.Sfizi.Cartellone('Mo tocca a me'))
check(okB is True and B.ns.Tombola.Balance() == balB - 160, 'Pietro covers it: 160 piotte (%s)' % (balB - B.ns.Tombola.Balance()))
secs(3); A.ns.UI.Show('casa'); A.ns.UI.Refresh()
hA = A.ns.UI._views.casa
check(okB is True and 'Mo tocca a me' in str(hA.cbText.text) and 'Pietro' in str(hA.cbBy.text), 'Pietro covers it: on Dario\'s Baretto too')
check(board(A) is not None and board(A)[0] == 'Mo tocca a me' and 'Pietro' in board(A)[1], "and on Dario's screen, Pietro's now")
check(int(SZ.Price('cb')) == 170, 'the next one: 170 (%s)' % SZ.Price('cb'))
# er paparazzo: 100 piotte, a member and one of his numbers in the Baretto for a day; one at a time
balB = B.ns.Tombola.Balance()
okP, whyP = R(B.ns.Sfizi.Paparazzo('Player-1-CCC', 'em'))
secs(3); A.ns.UI.Refresh()
check(okP is True and B.ns.Tombola.Balance() == balB - 100 and hA.pzBox.shown and 'Paparazzato' in str(hA.photo.name.text) and 'Gina' in str(hA.photo.name.text)
      and 'Morti ridicole' in str(hA.photo.metric.text) and 'Pietro' in str(hA.photo.line.text),
      "Pietro paparazza Gina's morti ridicole: Dario sees it (%s / %s / %s)" % (hA.photo.name.text, hA.photo.metric.text, hA.photo.line.text))
check(hA.cbBox.shown and hA.pzBox.shown, 'er cartellone and er paparazzo side by side')
# on everybody's screen too, small, under er cartellone
def snap(c):
    f = c.g.ErPattoPaparazzo
    return f if f is not None and f.shown else None
sA = snap(A)
check(sA is not None and 'Gina' in str(sA.name.text) and 'Morti ridicole' in str(sA.metric.text) and int(sA.GetWidth(sA)) <= 260 and int(sA.GetHeight(sA)) <= 50,
      "on Dario's screen: small, Gina and her morti ridicole (%s / %s)" % (sA and sA.name.text, sA and sA.metric.text))
check(sA is not None and A.lua.eval('rawequal')(sA.points[1][2], A.g.ErPattoCartellone) and str(sA.points[1][1]) == 'TOP', 'under er cartellone')
check(snap(B) is not None, "and on Pietro's, who took it")
sA.scripts.OnEnter(sA)
tip = [str(x) for x in A.g.TOOLTIP.values()] if A.g.TOOLTIP is not None else []
check(not A.errors(), 'its tooltip: where she stands, who took it (%s)' % tip[:4])
sA.scripts.OnDragStart(sA); sA.ClearAllPoints(sA); sA.SetPoint(sA, 'TOPLEFT', A.g.UIParent, 'TOPLEFT', 20, -200); sA.scripts.OnDragStop(sA)
A.ns.Sfizi.RefreshBoard()
check(A.ns.db.ui.pz is not None and str(sA.points[1][1]) == 'TOPLEFT' and len(sA.points) == 1, 'dragged: it stays where Dario put it')
okP2, whyP2 = R(SZ.Paparazzo('Player-1-BBB', 'fi'))
check(okP2 is False and 'sta già su' in str(whyP2), 'another one while it\'s up: no (%s)' % whyP2)
check(any('paparazzato' in n and 'Morti ridicole' in n for n in A.news()), 'the news: Pietro ha paparazzato Gina')
okP3, whyP3 = R(SZ.Paparazzo('Player-1-AAA', 'nope'))
check(okP3 is False, 'a number that isn\'t there: no')
# the page
A.ns.Botteghino.Show('sfizi'); A.ns.UI.Refresh()
bv = A.ns.UI._views.botteghino
check(bv.sfizi.shown and 'Pietro' in str(bv.sfizi.cbNow.text) and bv.sfizi.sqBox.shown and 'Gina' in str(bv.sfizi.pzNow.text) and 'Pietro' in str(bv.sfizi.pzNow.text) and 'Nessun padrone' in str(bv.sfizi.pdNow.text), 'the Sfizi page: what\'s up now (%s)' % bv.sfizi.pzNow.text)
bv.sfizi.song.GetScript(bv.sfizi.song, 'OnClick')(bv.sfizi.song)
ch = A.g.ErPattoChoose
check(ch.shown and int(ch.w) > 202, 'the songs (more than twenty): the list in two columns')
ch.Hide(ch)
# er padrone: 150 piotte; for a day whoever of the patto is near him says it in /say, in capitals, once a minute
rich(B, 400)
okD, whyD = R(B.ns.Sfizi.Padrone())
secs(3)
check(okD is True and str(SZ.Active('pd').g) == 'Player-1-BBB', 'Pietro se fa padrone (%s)' % whyD)
okD2, whyD2 = R(SZ.Padrone())
check(okD2 is False and 'già padrone' in str(whyD2), 'one at a time (%s)' % whyD2)
check(str(SZ.SlaveLine(A.ns.state.members['Player-1-BBB'])) == "SO' LO SCHIAVO DE PIETRO!" and str(SZ.SlaveLine(A.lua.table_from({'name': 'Er Canaro'}))) == "SO' LO SCHIAVO DER CANARO!",
      'the line: SO\' LO SCHIAVO DER CANARO! (Er + de = der)')
sent = []
A.g.C_ChatInfo.SendChatMessage = lambda text, kind, lang=None, target=None: sent.append((str(text), str(kind), target))
A.g.GetChannelName = lambda x=None: 6 if x == 6 else 0
A.g.UNITS['target'] = A.lua.table_from({'guid': 'Player-1-BBB', 'name': 'Pietro'})
A.g.UnitIsVisible = lambda u: True
A.g.CheckInteractDistance = lambda u, n: True
SZ.Serve()
kf = A.g.ErPattoSchiavo
check(kf is not None and kf._prop is True and kf._kb is True and not sent, 'Pietro near: the line waits for my next key (the frame passes keys on)')
kf.scripts.OnKeyDown(kf, 'W')
check(sent == [("SO' LO SCHIAVO DE PIETRO!", 'SAY', None)] and kf._kb is False, 'a key: in /say, all in capitals; the frame lets the keys go (%s)' % sent)
SZ.Serve()
check(kf._kb is False, 'not again before a minute')
secs(61); SZ.Serve(); kf.scripts.OnKeyDown(kf, 'W')
check(len(sent) == 2, 'a minute later, again')
# the /say refused: an emote
def refuse_say(text, kind, lang=None, target=None):
    if str(kind) == 'SAY': raise Exception('blocked')
    sent.append((str(text), str(kind), target))
A.g.C_ChatInfo.SendChatMessage = refuse_say
secs(61); SZ.Serve(); kf.scripts.OnKeyDown(kf, 'W')
check(sent[-1][1] == 'EMOTE' and 'SO\' LO SCHIAVO DE PIETRO!' in sent[-1][0], 'no /say: the emote (%s)' % (sent[-1],))
A.g.CheckInteractDistance = lambda u, n: False
A.g.UNITS['target'] = None
secs(61); SZ.Serve()
check(kf._kb is False and len(sent) == 3, 'Pietro far away: nothing')
okSelf = B.ns.Sfizi.Serve()
check(B.g.ErPattoSchiavo is None, 'er padrone himself shouts nothing')
check(any(str(x.k) == 'pd' and 'padrone' in str(B.ns.Tombola.LedgerText(x)) for x in B.ns.Tombola.Ledger().values()), 'in his scontrini: Er padrone')
# er cartellone, two at the same moment, both at 170 (Pietro's up, his first hour gone): the second gets his back
secs(3700)
balA, balB = A.ns.Tombola.Balance(), B.ns.Tombola.Balance()
okA = R(SZ.Cartellone('Primo'))[0]; okB = R(B.ns.Sfizi.Cartellone('Secondo'))[0]
secs(5)
check(okA is True and okB is True and A.ns.Tombola.Balance() == balA - 170 and B.ns.Tombola.Balance() == balB,
      'two cartelloni at once at 170: Dario keeps it, Pietro gets his 170 back (%d / %d)' % (balA - A.ns.Tombola.Balance(), balB - B.ns.Tombola.Balance()))
check(board(B) is not None and board(B)[0] == 'Primo', "Pietro's screen: Dario's (%s)" % (board(B),))
# a day later: all gone, the Baretto as before, er cartellone and er paparazzo off the screens and back to 150
secs(86400 + 60)
A.ns.UI.Show('casa'); A.ns.UI.Refresh()
check(not hA.cbBox.shown and not hA.pzBox.shown and int(hA.newsFit) == 7 and int(hA.weekFit) == 9, 'a day later: the top is free, the boxes as before')
check(board(A) is None and board(B) is None, 'and er cartellone off the screens')
check(snap(A) is None and snap(B) is None, 'and er paparazzo')
check(int(SZ.Price('cb')) == 150, 'none up: back to 150 (%s)' % SZ.Price('cb'))
# one put up before the price changed, for 100: it stays good; after, 100 isn't enough
old = A.lua.table_from([A.lua.table_from({'k': 'cb', 'at': int(T[0]) - 60, 't': 'Vecchio', 'p': 100})])
A.ns.state.members['Player-1-CCC'].sz = old
SZ.CB_SINCE = int(T[0])
check(SZ.Active('cb') is not None and str(SZ.Active('cb').x.t) == 'Vecchio', 'a cartellone of 100 from before the change: still up')
SZ.CB_SINCE = 0
check(SZ.Active('cb') is None, 'one of 100 after it: not good')
A.ns.state.members['Player-1-CCC'].sz = None

# what was announced is kept for the session only (the pegni shown for good): kept for days it grew past what the
# game can read back from the saved file, and the whole saved data was lost
S_ = A.ns.Sfide
st_ = S_.Store()
for i in range(6001): st_.told['rip:FAKE-1:%d' % i] = True
st_.told['y:ABC:1797000000:3'] = True
st_.toldN = 6001
S_.Update()
nt = len(list(st_.told.keys()))
check(nt < 500 and st_.told['y:ABC:1797000000:3'] == True, 'too many announced in a session: starts over, the pegni shown stay (%d left)' % nt)

# the game's own numbers into the record (whole: the game keeps them from the creation of the character)
F = A.ns.Fun
check(F.Money('203|TInterface\\MoneyFrame\\UI-GoldIcon:0:0:2:0|t 2|TInterface\\MoneyFrame\\UI-SilverIcon:0:0:2:0|t 30|TInterface\\MoneyFrame\\UI-CopperIcon:0:0:2:0|t') == 2030230,
      'a money statistic back to copper: 203g 2s 30c')
A.lua.execute('''
C_Map.GetMapChildrenInfo = function(id) if id == 1414 then return { { mapID = 1 }, { mapID = 2 } } end return { { mapID = 3 } } end
C_MapExplorationInfo = { GetExploredMapTextures = function(id) if id == 1 then return { {}, {}, {} } elseif id == 3 then return { {} } end return {} end }
''')
g = A.lua.table_from({"Total times LOL'd": 1462, 'Number of hugs': 1, 'Total deaths': 442})
raw = A.lua.table_from({'Most gold ever owned': '372|TInterface\\MoneyFrame\\UI-GoldIcon:0:0:2:0|t'})
gs = F.Lifetime(g, raw)
check(int(gs.lol) == 1462 and int(gs.hg) == 1 and int(gs.dt) == 442 and int(gs.mg) == 3720000 and int(gs.mx) == 4,
      'the lifetime numbers: /lol, hugs, deaths, the most gold (in copper), 4 pieces of map')
P = A.ns.P
cl = P.CleanMember(A.lua.table_from({'guid': 'Player-1-ZZZ', 'name': 'X', 'up': 5,
    'gs': A.lua.table_from({'lol': 1462, 'zz': 5, 'dt': -3, 'mx': 4})}))
check(int(cl.gs.lol) == 1462 and cl.gs.zz is None and cl.gs.dt is None and int(cl.gs.mx) == 4, 'the cleaner keeps the known ones only')

# a few of the journal's numbers into the record: the level it began at, the class spells, the friends, the clock
J = A.ns.J
jj = J.Get()
jj.spells = A.lua.table_from({1: A.lua.table_from({'n': 'Charge', 'c': 5222}), 2: A.lua.table_from({'n': 'Smelt Copper', 'c': 900}),
    3: A.lua.table_from({'n': 'Heroic Strike', 'c': 12000})})
jj.together = A.lua.table_from({'Player-1-BBB': 74 * 3600, 'Player-1-CCC': 1800})
ses = A.lua.table()
t0 = 1796000000
for i in range(1, 61): ses[i] = A.lua.table_from({'at': t0 + i * 86400, 'out': t0 + i * 86400 + 3600})
jj.sessions = ses
d = J.ShareData()
check(d is not None and int(d.s.Charge) == 5222 and int(d.s['Smelt Copper']) == 900 and d.s['Heroic Strike'] is None,
      'the class and profession spells, by name (not every spell)')
check(len(list(d.t.values())) == 1 and str(d.t[1].g) == 'Player-1-BBB' and int(d.t[1].h) == 74, 'the friends of the most hours (an hour at least)')
check(d.o is not None and int(d.o.h) == 60 and 0 <= int(d.o.n) <= 100 and 6 <= int(d.o.m) <= 29, 'the hours by the clock: 60 hours, a share at night, the middle hour')
J.Share()
jd = A.ns.MyRecord().jd
check(jd is not None and int(jd.l) >= 1, 'into my record')
cl = A.ns.P.CleanMember(A.lua.table_from({'guid': 'Player-1-ZZZ', 'name': 'X', 'up': 5, 'jd': A.lua.table_from({'l': 12, 's': A.lua.table_from({'Charge': 5, 'x|cff': 3}),
    't': A.lua.table_from([A.lua.table_from({'g': 'Player-1-BBB', 'h': 3}), A.lua.table_from({'g': 'Creature-1', 'h': 3})])})}))
check(int(cl.jd.l) == 12 and int(cl.jd.s.Charge) == 5 and len(list(cl.jd.s.keys())) == 1 and len(list(cl.jd.t.values())) == 1, 'the cleaner keeps the good ones')

bad = [e for c in clients for e in c.errors()]
check(not bad, 'no errors: ' + str(bad[:4]))
unk = dict(A.g.UNKNOWN)
print('methods not in stub list:', {str(k): v for k, v in unk.items()})
print('\n%d failures' % len(fails))
