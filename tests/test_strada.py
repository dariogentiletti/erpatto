# Er Patto: la strada der 60. The cap's box and bar give way to it at 60; the bosses light up when at least five of the
# patto kill one, for everybody; the next raid night; the weakest piece; the gold for the mount; the PvP rank.
src = open('test_fun.py').read()
exec(src[:src.index("A = Client('Player-1-AAA', 'Dario')")])
random.seed(7)
A = Client('Player-1-AAA', 'Dario'); clients.append(A)
B = Client('Player-1-BBB', 'Pietro'); clients.append(B)
C = Client('Player-1-CCC', 'Gina'); clients.append(C)
A.g.P_LEVEL = 60; B.g.P_LEVEL = 60; C.g.P_LEVEL = 45
PVP = '''C_MajorFactions = {
  GetMajorFactionProgressionInfo = function(id) if id == 2800 then return { renownLevel = 5, renownReputationEarned = 300, renownLevelThreshold = 1500, maxLevel = 14, currentWeekProgressiveMaxLevel = 9 } end end,
  GetTotalReputationForRenownLevel = function(id, lv) return ({ [5] = 5250, [9] = 12150, [14] = 24750 })[lv] or 0 end }
  PVP_RANK_18_0 = "High Warlord" KNOWN = {} IsPlayerSpell = function(id) return KNOWN[id] or false end'''
for x in clients: x.lua.execute(PVP); x.g.P_FACTION = 'Horde'; x.login(T[0])
opts = A.lua.table_from({'name': 'Er Patto', 'start': START, 'teamIndex': 1, 'teams': A.lua.table_from({1: A.lua.table_from({'name': 'I Pazzi', 'hours': 30})})})
A.ns.CreatePatto(opts); code = str(A.ns.state.code)
for x in (B, C):
    x.ns.JoinPatto(code); x.ns.P.UpdateSelf(x.ns.state, x.ns.recordGuid, x.lua.table_from({'team': 't1', 'tat': T[0]}), 'team')
T[0] = START + 7 * 7 * 86400 + 3600 * 40; secs(90)
SA, SB, SC = (x.ns.Strada for x in clients)
A.ns.UI.Show('casa'); C.ns.UI.Show('casa')
v, vc = A.ns.UI._views.casa, C.ns.UI._views.casa
road = v.roadBox
txt = lambda o: str(o.text.text) if o.text and not isinstance(o.text, str) else str(o.text)
hud = lambda x: (x.ns.UI.RefreshHUD(), x.g.ErPattoHUD)[1]

check(SA.On() and not SC.On(), 'at 60 yes, at 45 no')
check(road.shown and not v.capBox.shown and vc.capBox.shown and not vc.roadBox.shown, "at 60 the box is la strada, under it er cap")
up = lambda x: hud(x).up
check(up(A).shown and txt(up(A)) == 'Boss (0/23)' and txt(hud(A)) == 'Rank 5/14 (5.550/24.750)' and abs(hud(A).value - 5550 / 24750) < 1e-6 and not str(hud(A).over.text or ''), 'two bars, the bosses over the rank, nothing on the side: %s, %s' % (txt(up(A)), txt(hud(A))))
check('ap' in txt(hud(C)) and not up(C).shown, 'the bar of who is at 45: ' + txt(hud(C)))

cnt = lambda S, i=1: S.Count(S.RAIDS[i])
# (what was done before the first time here isn't news: past that)
secs(1000)
# ---- the kills: with four of the patto nothing, with five it's down, for everybody and once
with_ = lambda x, n: x.lua.execute('_n = %d' % n) or setattr(x.ns.T, 'WithPatto', x.lua.eval('function() return true, _n, _n end'))
with_(A, 3); A.g.FIRE('ENCOUNTER_END', 3491, 'Chillhowl', 1, 10, 1); secs(20)
check(cnt(SA) == 0, 'four of the patto in a group of others: not ours')
with_(A, 9); with_(B, 9)
A.g.FIRE('ENCOUNTER_END', 3491, 'Chillhowl', 1, 10, 0); check(cnt(SA) == 0, 'a wipe: nothing')
A.g.FIRE('ENCOUNTER_END', 1234, 'Hogger', 1, 10, 1); check(cnt(SA) == 0, 'another boss: nothing')
for x in (A, B): x.g.FIRE('ENCOUNTER_END', 3491, 'Chillhowl', 1, 10, 1); x.g.FIRE('BOSS_KILL', 3491, 'Chillhowl')
check(A.ns.MyRecord().stats.t.b1 == 1, 'said by two events, counted once')
secs(90)
check(cnt(SC) == 1 and SC.Down(1), 'Gina, who was not there, sees it down')
for x in clients:
    n = [y for y in x.ns.News.List().values() if 'Chillhowl' in str(y.t)]
    s = [str(y.title) for y in x.ns.News.Seen.values() if 'Chillhowl' in str(y.title)]
    check(len(n) == 1 and len(s) == 1, '%s: in the news once, in the big letters once (%d, %d)' % (x.name, len(n), len(s)))
A.ns.UI.Refresh()
check(txt(up(A)) == 'Boss (1/23)' and abs(up(A).value - 1 / 23) < 1e-6, 'the bar: one of all of them')
lit = lambda: [bool(x.down) for x in road.boss.values() if x.shown]
check(str(road.count.text) == '1 boss su 23' and 'The Barrow Deeps' in str(road.raid.text) and 'in 10' in str(road.raid.text) and '1 su 9' in str(road.raid.text), 'the total on the top, the raid and its own: %s | %s' % (road.count.text, road.raid.text))
check(lit() == [True] + [False] * 8, 'its nine bosses, the first one lit')
road.prev.Click(road.prev); check('The Barrow Deeps' in str(road.raid.text), 'nothing before the first')
road.next.Click(road.next); check('Hyjal Summit' in str(road.raid.text) and '0 su 13' in str(road.raid.text) and lit() == [False] * 13, 'the right arrow: Hyjal Summit, thirteen')
check(txt(up(A)) == 'Boss (1/23)', 'the bar on screen: all the raids, whatever the arrows')
road.next.Click(road.next); check("Onyxia's Lair" in str(road.raid.text) and lit() == [False], "again: Onyxia's Lair, one")
road.next.Click(road.next); check("Onyxia's Lair" in str(road.raid.text), 'nothing after the last')
road.prev.Click(road.prev); road.prev.Click(road.prev); check('The Barrow Deeps' in str(road.raid.text) and len(lit()) == 9, 'and back')
secs(700); A.g.FIRE('ENCOUNTER_END', 3491, 'Chillhowl', 1, 10, 1); secs(60)
check(A.ns.MyRecord().stats.t.b1 == 2 and cnt(SA) == 1 and len([y for y in A.ns.News.List().values() if 'Chillhowl' in str(y.t)]) == 1, 'killed again: no news')

# ---- the next night
check(road.new.shown and 'Nessun raid' in str(road.night.text.text) and road.night._mouse is False, 'no raid put up: the button, and the line under it takes no clicks')
road.new.Click(road.new)
d = A.g.ErPattoAppuntamento
check(d.shown and str(d.name.GetText(d.name)) == 'The Barrow Deeps' and str(d.places.GetText(d.places)) == '10', 'the window ready: The Barrow Deeps, ten places')
d.yes.Click(d.yes); secs(40)
e, count, mine = SA.Next()
p = A.ns.U.RomeParts(e.t); check(sorted(str(e.q).split(',')) == ['dt', 'fd'], 'its bets: only what is counted in a raid (%s)' % e.q)
check(p.wday == 0 and p.hour == 21 and p.min == 30 and e.d == 180 and str(e.k) == 'dg' and str(e.tm) == '', 'next Sunday, 21:30, three hours, for everybody')
eb = SB.Next()[0]; check(eb is not None and str(eb.id) == str(e.id), 'Pietro has it')
B.ns.Lunario.Answer(eb.id, 1); secs(20); A.ns.UI.Refresh()
check(str(SA.Next()[1]) == '2 su 10' and '2 su 10' in str(road.night.right.text) and not road.new.shown and 'The Barrow Deeps' in str(road.night.text.text) and road.night._mouse is True, 'who is in: ' + str(road.night.right.text))
check('2 su 10' in str(A.ns.Lunario.HudLine(T[0]).text), 'under the bar too: ' + str(A.ns.Lunario.HudLine(T[0]).text))
A.ns.Lunario.Create(A.lua.table_from({'k': 'dg', 'n': 'Scholomance', 't': T[0] + 7200, 'd': 60, 'tm': '', 'm': 5}))
check(str(SA.Next()[0].id) == str(e.id), 'a dungeon before it is not the raid')

# a raid's name with more written after it is still that raid; the button takes the raid looked at
check(all(A.ns.Lunario.IsRaid(A.lua.table_from({'k': 'dg', 'n': n})) for n in ('The Barrow Deeps co Pietro', 'barrow deeps', 'Hyjal Summit 2', "Onyxia's Lair")) and not A.ns.Lunario.IsRaid(A.lua.table_from({'k': 'dg', 'n': 'Scholomance'})) and not A.ns.Lunario.IsRaid(A.lua.table_from({'k': 'bg', 'n': 'Hyjal'})), 'the raids by name, also retouched')
road.next.Click(road.next); road.new.Click(road.new)
check(str(d.name.GetText(d.name)) == 'Hyjal Summit' and str(d.places.GetText(d.places)) == '20', 'from the page of Hyjal Summit: that one, twenty places'); d.Hide(d); road.prev.Click(road.prev)
# ---- who comes in later, who was away, a version that leaves the counters out
D = Client('Player-1-DDD', 'Novo'); clients.append(D); D.lua.execute(PVP); D.g.P_LEVEL = 60; D.login(T[0]); D.ns.JoinPatto(code); secs(200)
SD = D.ns.Strada; said = lambda x: [str(y.t) for y in x.ns.News.List().values() if 'ito giù' in str(y.t)]
check(cnt(SD) == 1 and not said(D) and not any('ito giù' in str(y.title) for y in D.ns.News.Seen.values()), 'who joins later sees it down, and gets no old news')
rec = C.ns.state.members['Player-1-AAA']; was = rec.stats.t.b1; rec.stats.t.b1 = None
check(cnt(SC) == 1, 'seen down once stays down, whatever copy comes after'); rec.stats.t.b1 = was
check(any('[Er Patto]' in str(m) and 'Chillhowl' in str(m) for m in C.g.CHAT.values()), 'said in the chat as the others')
# ---- the weakest piece, the gold, the rank
g = lambda s: A.ns.P.UpdateSelf(A.ns.state, A.ns.recordGuid, A.lua.table_from({'eq': s}), 'eq')
full = {s: 60 for s in (1, 2, 3, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16)}
eq = lambda m: '/'.join(['2'] + ['%d.%d.3.%d' % (s, 1000 + s, il) for s, il in m.items()])
g(eq({**full, 14: 20, 4: 1, 19: 1})); w = SA.Weakest(); check(str(w[0]) == 'Trinket' and w[1] == 20 and w[2] == 1014, 'the weakest: the trinket at 20, never the shirt or the tabard')
g(eq({**full, 14: 1, 10: 44})); check(str(SA.Weakest()[0]) == 'Hands', 'the PvP insignia (item level 1) is not a weak piece')
f2 = dict(full); del f2[2]; g(eq(f2)); check(str(SA.Weakest()[0]) == 'Neck' and SA.Weakest()[1] == 0, 'nothing on the neck: that one')
g(eq(full)); check(SA.Weakest()[1] == 60, 'a two hander, no other hand: fine')
A.g.P_MONEY = 3600000; check('640' in str(SA.Mount()), 'the gold still missing: ' + str(SA.Mount()))
A.g.P_MONEY = 12000000; check('valla a pij' in str(SA.Mount()), 'enough: ' + str(SA.Mount()))
A.lua.execute('KNOWN[33391] = true'); check("ce l'hai" in str(SA.Mount()), 'learnt')
rec = B.ns.MyRecord(); was = rec.cls; rec.cls = 'WARLOCK'; check('quest de classe' in str(SB.Mount()), 'the warlock has his own way'); rec.cls = was
rk = SA.Rank(); check(rk.rank == 5 and rk.pts == 5550 and rk.goal == 24750 and rk.week == 9, 'the rank and the points')
A.ns.UI.Refresh()
check('PvP, rank 5: 5.550 su 24.750' in str(road.pvp.text.text) and 'PvPRank14' in str(road.pvp.goal.texture or road.pvp.goal.tex or 'PvPRank14') and 'High Warlord' in str(road.pvp.tip[1]), 'on the box: %s, %s' % (road.pvp.text.text, road.pvp.tip[1]))
A.lua.execute('C_MajorFactions = nil'); A.ns.UI.Refresh(); check(SA.Rank() is None and txt(hud(A)) == 'Rank ?' and hud(A).value == 0, 'a client that does not say the rank: empty')

# ---- all eight
for i in (3486, 3489, 3483, 3484, 3485, 3487, 3490): B.g.FIRE('BOSS_KILL', i, 'x')
secs(90); A.ns.UI.Refresh()
check(cnt(SA) == 8 and txt(up(A)) == 'Boss (8/23)', 'eight of nine')
check(not any('robba nostra' in str(y.sub) for y in C.ns.News.Seen.values()), 'not ours yet: the secret one is missing')
B.g.FIRE('BOSS_KILL', 3488, 'Umbrinoth'); secs(90)
check(any('The Barrow Deeps è robba nostra' in str(y.sub) for y in C.ns.News.Seen.values()), 'and everybody is told')
for i in list(range(3337, 3350)) + [1084]: B.g.FIRE('ENCOUNTER_END', i, 'x', 1, 20, 1)
secs(90); check(cnt(SA, 2) == 13 and cnt(SA, 3) == 1 and txt(up(A)) == 'Boss (23/23)' and up(A).value == 1, 'all three raids: ' + txt(up(A)))
A.ns.UI.Refresh(); check(str(road.count.text) == '23 boss su 23' and all(lit()), 'and the box: ' + str(road.count.text))
for x in clients: check(not x.errors(), x.name + ': no errors ' + str(x.errors()[:2]))
print(len(fails), 'failures')
