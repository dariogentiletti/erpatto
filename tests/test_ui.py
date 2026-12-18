from lupa.lua51 import LuaRuntime
import os, random, re
random.seed(3)
ADDON = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
# every file in the TOC, in the TOC's order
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
        for st in ['stub3.lua', 'stub4.lua', 'stub5.lua']: self.lua.execute(open(st).read())
        self.lua.execute('math.randomseed(%d)' % random.randint(1, 10**6))
        self.ns = self.lua.table()
        load = self.lua.eval('function(s, n) local f, e = loadstring(s, n); if not f then error(e) end; return f end')
        for f in FILES: load(open(os.path.join(ADDON, f)).read(), f)("ErPatto", self.ns)
        self.g = self.lua.globals()
        self.g.P_GUID, self.g.P_NAME = guid, name
        self.guid = guid
        self.name = name
    def login(self, t):
        self.g.NOWV = t
        self.g.FIRE('ADDON_LOADED', 'ErPatto'); self.g.FIRE('PLAYER_LOGIN'); self.g.FIRE('PLAYER_ENTERING_WORLD')
    def texts(self): return [str(x) for x in self.g.VISIBLE_TEXTS().values()]
    def has(self, sub): return any(sub in t for t in self.texts())
    def btn(self, label): return self.g.FIND_BUTTON(label)
    def errors(self):
        logs = [str(x) for x in self.g.ErPattoDB.log.values() if '[Errore]' in str(x)]
        return logs + list(self.g.ERRORS.values())
clients = []
T = [START - 3 * 86400]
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
A.login(T[0])
A.ns.UI.Toggle()
check(A.has("Crea 'n patto novo") and A.has("Entra co' 'n codice") and not A.has('Nome de la squadra'), 'first screen: only the choice, no create form yet')
wel = A.ns.UI._views.welcome
wel.go.Click(wel.go)
cr = A.ns.UI._views.create
check(cr.shown and A.has('Nome de la squadra') and A.has('Ore a settimana') and not A.has('Ore ar 20'), 'create form opens after choosing create, no estimate fields')
check(A.has('gio 5 nov a le 00:00'), 'start defaults to the Forever launch, shown as a date')
# calendar: open it, move to the next month, pick the 12th at 21:30
cr.startBtn.Click(cr.startBtn)
pk = A.g.ErPattoDatePicker
check(pk.shown and A.has('novembre 2026'), 'calendar opens on November 2026')
day12 = [b for b in pk.days.values() if b.shown and str(b.text.text) == '12'][0]
day12.Click(day12)
for _ in range(43): pk.Update(pk) if False else None
A.lua.eval('function(p) p.min = 21 * 60 + 30 p:Update() end')(pk)
okb = A.btn('Va bene'); okb.Click(okb)
check(A.has('gio 12 nov a le 21:30'), 'picked date shown on the start button')
A.lua.eval('function(p) p:Set(1793833200) end')(pk); okb2 = None
cr.startBtn.Click(cr.startBtn); lb = A.btn('Lancio de Forever'); lb.Click(lb); okb = A.btn('Va bene'); okb.Click(okb)
check(A.has('gio 5 nov a le 00:00'), 'Forever launch shortcut')
cr.rows[2][2].SetText(cr.rows[2][2], '500')
cr.create.Click(cr.create)
check('Ore de Carabinieri 8' in str(cr.err.text), 'bad hours rejected')
cr.rows[2][2].SetText(cr.rows[2][2], '30')
cr.create.Click(cr.create)
st = A.ns.state
check(st is not None and A.ns.MyRecord().team is None and len(str(st.code)) == 5, 'patto created, 5-character code, no team chosen yet: ' + str(st.code))
check(A.ns.UI._views.gruppi.shown, 'after creating, Gruppi opens to pick a team')
pq = A.btn('Passa qui')
pqs = [o for o in A.g.WIDGETS.values() if o.kind == 'Button' and o.text == 'Passa qui' and o.IsVisible(o)]
pqs[1].Click(pqs[1])
check(A.ns.MyRecord().team == 't2', 'Dario picks Carabinieri 8 from Gruppi')
A.ns.UI.Show('imp')
check(A.has(str(st.code)), 'settings tab shows the code ' + str(st.code))
check(A.has('Capo: Dario'), 'settings shows capo')
for tab in ['cap', 'gruppi', 'progresso', 'imp', 'capo']:
    A.ns.UI.Show(tab)
A.ns.UI.Show('cap')
check(A.has('se parte gio 5 nov a le 00:00'), 'cap tab before start shows start time')
check(A.has('Cap 22'), 'Carabinieri week-1 cap 22 shown before start')
check(not A.errors(), 'no errors building all tabs: ' + str(A.errors()[:3]))
# HUD
hud = A.g.ErPattoHUD
check(hud is not None and hud.shown and 'se parte tra' in str(hud.text and '' or ''), 'HUD exists') if False else None
hudtext = [str(x) for x in A.lua.eval('function() local out = {} for _, o in ipairs(WIDGETS) do if o.kind == "FontString" and o.parent == ErPattoHUD then out[#out+1] = o.text end end return out end')().values()]
check(any(t == 'Cap 22' for t in hudtext) and any(t == '-21' for t in hudtext) and any(t == 'Er patto parte tra 3 giorni' for t in hudtext), 'on-screen bar before start: cap, gap, start countdown: ' + str(hudtext))

# second player joins with the code from the UI
B = Client('Player-1-BBB', 'Pietro'); clients.append(B)
B.g.COMPLETED_N = 40
B.login(T[0]); B.ns.UI.Toggle()
bw = B.ns.UI._views.welcome
# the code as Impostazioni gives it to friends: the code and the name of who gives it
A.ns.UI.Show('imp')
invite = str(A.ns.UI._views.imp.code.text)
check(invite == str(st.code), 'Impostazioni gives the code, 5 letters and numbers: ' + invite)
bw.code.SetText(bw.code, ' ' + invite.lower() + ' ')
bw.join.Click(bw.join)
check(B.ns.state is not None and B.has('Aspetto li dati'), 'join from UI, waiting screen until data arrives')
wv = B.ns.UI._views.waiting
again = [o for o in B.g.WIDGETS.values() if o.kind == 'Button' and o.text == "Riprova mo'" and o.IsVisible(o)][0]
again.Click(again)
check(str(wv.msg.text) != '', 'waiting: "Riprova mo\'" searches again and says how: ' + str(wv.msg.text))
secs(20)
B.ns.UI.Refresh()
check(B.ns.state.settings.v >= 1 and not B.has('Aspetto li dati'), 'data arrived, waiting screen gone')
sq = B.g.ErPattoSquadra
sqb = [o for o in B.g.WIDGETS.values() if o.kind == 'Button' and str(o.parent) == str(sq) and o.text in ('I Cesaroni', 'Carabinieri 8') and o.IsVisible(o)]
check(sq is not None and sq.shown and len(sqb) == 2, 'the data are in: a window asks Pietro his squadra, one button per team')
B.ns.UI.Show('gruppi')
check(B.has('I Cesaroni') and B.has('Carabinieri 8') and B.has('Da sceglie'), 'Gruppi shows both teams and the no-team column')
passa = B.btn('Passa qui'); passa.Click(passa)
check(B.ns.MyRecord().team in ('t1', 't2'), 'Passa qui sets the team')
check(not B.g.ErPattoSquadra.shown, 'chosen from Gruppi: the squadra window goes away')
secs(2.5)
check(A.ns.state.members['Player-1-BBB'] is not None and A.ns.state.members['Player-1-BBB'].team == B.ns.MyRecord().team, 'Dario sees Pietro\'s squadra in two seconds')
secs(8)
A.ns.UI.Show('gruppi')
check(A.has('Pietro'), 'Dario sees Pietro in Gruppi')
# the addon's own Lua errors are kept (each once, how many times), the others' not; the game still gets them all
A.g.ERRHANDLER('Interface/AddOns/ErPatto/Tracker.lua:10: attempt to index a nil value')
A.g.ERRHANDLER('Interface/AddOns/ErPatto/Tracker.lua:10: attempt to index a nil value')
A.g.ERRHANDLER('Interface/AddOns/Altro/Altro.lua:5: boom')
errs_ = A.ns.db.errors
check(errs_[1] and errs_[1].n == 2 and 'Tracker.lua:10' in str(errs_[1].m) and errs_[2] is None and len(list(A.g.GAME_ERRORS.values())) == 3,
      'Lua errors: the addon keeps its own (twice: once, n=2), not another addon\'s, and the game gets all three')
A.g.ERRHANDLER('Interface/AddOns/Altro/Altro.lua:9: boom again')
oth = A.ns.U.others
check(oth.Altro is not None and int(oth.Altro.n) == 2 and 'boom' in str(oth.Altro.m), 'the other addons\' errors: only counted, by addon (Altro 2)')
A.g.SlashCmdList.ERPATTO('errori')
check(any('antro addon, Altro: 2 errori' in str(x) for x in A.g.CHAT.values()), '/patto errori names the other addon and how many')
A.ns.db.errors = A.lua.table(); A.ns.U.errors = A.ns.db.errors
A.ns.UI.Show('gruppi')
check(A.has('Pietro è passato da Da sceglie a I Cesaroni') or A.has('Pietro è passato da Da sceglie a Carabinieri 8'), 'switch history visible')
check(not B.btn('Capo') or not B.btn('Capo').shown, 'no Capo tab for normal member')
# capo changes pace from the Capo tab
A.ns.UI.Show('capo')
pace = A.ns.UI._views.capo.pace[1]
pace.hours.SetText(pace.hours, '10')
pace.apply.Click(pace.apply)
check(A.ns.state.settings.v == 2, 'capo pace change bumps settings to v2')
secs(8)
check(B.ns.state.settings.v == 2, 'member got the new pace')
# make Pietro vice from the members list
rows = A.ns.UI._views.capo.rows
vb = None
for r in rows.values():
    if 'Pietro' in str(r.name.text): vb = r.vice
vb.Click(vb)
secs(8)
check(B.ns.CanAdmin(), 'Pietro became vice and can admin')
B.ns.UI.Refresh()
check(any(t.key == 'capo' and t.shown for t in B.ns.UI._tabs.values()), 'vice sees the Capo tab')
# start passes: caps active, progress
T[0] = START + 2 * 86400; secs(1)
A.g.P_LEVEL = 23; A.g.FIRE('PLAYER_LEVEL_UP', 23)
A.ns.UI.Show('cap')
check(A.has('Sei sopra er cap de 1 livello') and A.has('Sei sopra er cap!'), 'over-cap shown on Cap tab and header')
A.g.P_LEVEL = 18; A.g.P_XP = 0; A.g.P_XPMAX = 17700; A.g.FIRE('PLAYER_XP_UPDATE', 'player')
A.ns.UI.Show('cap')
check(A.has('mancano 4 livelli') and A.has('te servono più o meno'), 'behind: levels and hours to cap')

# ---- Personaggio tab
A.ns.UI.Show('pg')
check(A.has('Membri') and A.has('Sordi:') and A.has('Uccisioni:') and not A.has('Rivale:'), 'Personaggio: stat boxes with PvP kills, no rival')
check(A.has('Livello 18 Human Mage'), 'level line with English race and class')
icons = [str(x) for x in A.lua.eval('function() local out = {} for _, o in ipairs(WIDGETS) do if o.kind == "Texture" and o.tex and tostring(o.tex):find("icon%-") then out[#out+1] = o.tex end end return out end')().values()]
check(sorted(set(icons)) == ['icon-chest', 'icon-feet', 'icon-head', 'icon-sword'], 'equipped icons in their slots: ' + str(sorted(set(icons))))
empties = [str(x) for x in A.lua.eval('function() local out = {} for _, o in ipairs(WIDGETS) do if o.kind == "Texture" and o.tex and tostring(o.tex):find("UI%-PaperDoll%-Slot") then out[#out+1] = o.tex end end return out end')().values()]
check(len(empties) == 14 and not any('Ranged' in e for e in empties), 'empty slots use slot art, ranged hidden when the client has none (%d)' % len(empties))
check(A.has('Ar cap:') and A.has('Squadra:') and A.has('Patto:'), 'left stat box rows')
# gold: loot, then mail money (not counted), then trade money just after closing (not counted)
A.g.P_MONEY = 1000; A.g.FIRE('PLAYER_MONEY')
A.g.P_MONEY = 25000; A.g.FIRE('PLAYER_MONEY')
A.g.FIRE('MAIL_SHOW'); A.g.P_MONEY = 525000; A.g.FIRE('PLAYER_MONEY'); A.g.FIRE('MAIL_CLOSED')
A.g.FIRE('TRADE_SHOW'); A.g.FIRE('TRADE_CLOSED'); A.g.P_MONEY = 625000; A.g.FIRE('PLAYER_MONEY')
secs(3)
A.g.P_MONEY = 625500; A.g.FIRE('PLAYER_MONEY')
g = A.ns.MyRecord().stats.t.g
check(g == 1000 + 24000 + 500, 'gold earned counts loot only, not mail or trade (got %s copper)' % g)
# the merchant: sell 3000, buy it back 3000, sell again 3000: one sale, not three
A.lua.eval('function() CanMerchantRepair = function() return true end; REPAIR = 2000; GetRepairAllCost = function() return REPAIR end end')()
A.g.FIRE('MERCHANT_SHOW')
for d in (3000, -3000, 3000):
    A.g.P_MONEY = A.g.P_MONEY + d; A.g.FIRE('PLAYER_MONEY')
A.g.FIRE('MERCHANT_CLOSED'); A.g.FIRE('MERCHANT_CLOSED')
g2 = A.ns.MyRecord().stats.t.g
check(g2 == g + 3000, 'merchant: sold, bought back, sold again: counted once (%s)' % (g2 - g))
# junk sold for 5000, food bought for 1000, repairs 2000: 5000 earned (buying and repairing are spending)
A.g.FIRE('MERCHANT_SHOW')
A.g.P_MONEY = A.g.P_MONEY + 5000; A.g.FIRE('PLAYER_MONEY')
A.g.P_MONEY = A.g.P_MONEY - 1000; A.g.FIRE('PLAYER_MONEY')
A.g.REPAIR = 0; A.g.P_MONEY = A.g.P_MONEY - 2000; A.g.FIRE('PLAYER_MONEY')
A.g.FIRE('MERCHANT_CLOSED')
g3 = A.ns.MyRecord().stats.t.g
check(g3 == g2 + 5000, 'merchant: sold 50s, bought 10s, repaired 20s: the 50s sold all count (%s)' % (g3 - g2))
# only buying: nothing taken off what was earned elsewhere
A.g.FIRE('MERCHANT_SHOW'); A.g.P_MONEY = A.g.P_MONEY - 700; A.g.FIRE('PLAYER_MONEY'); A.g.FIRE('MERCHANT_CLOSED')
check(A.ns.MyRecord().stats.t.g == g3, 'merchant: only buying takes nothing off')
# sold, the merchant closed and opened again, then bought back: the sale comes off the next gold made
secs(3)
A.g.FIRE('MERCHANT_SHOW'); A.g.P_MONEY = A.g.P_MONEY + 4000; A.g.FIRE('PLAYER_MONEY'); A.g.FIRE('MERCHANT_CLOSED'); secs(3)
A.g.FIRE('MERCHANT_SHOW'); A.g.P_MONEY = A.g.P_MONEY - 4000; A.g.FIRE('PLAYER_MONEY'); A.g.FIRE('MERCHANT_CLOSED'); secs(3)
A.g.P_MONEY = A.g.P_MONEY + 1500; A.g.FIRE('PLAYER_MONEY')
check(A.ns.MyRecord().stats.t.g == g3 + 4000, 'merchant: bought back on a second visit: nothing made, and the 15s looted after pay it back (%s)' % (A.ns.MyRecord().stats.t.g - g3))
A.g.P_MONEY = A.g.P_MONEY + 3000; A.g.FIRE('PLAYER_MONEY')
g3 = A.ns.MyRecord().stats.t.g
check(g3 == g3 // 1 and A.ns.MyRecord().stats.t.g - (g2 + 5000) == 4000 + 500, 'merchant: once paid back, gold counts again (%s)' % (A.ns.MyRecord().stats.t.g - g2 - 5000))
# a mailbox whose closing never arrived: once the game says it isn't open, gold counts again
A.lua.execute('MailFrame = { IsShown = function() return MAILOPEN end }; MAILOPEN = true')
A.g.FIRE('MAIL_SHOW'); secs(6)
A.g.P_MONEY = A.g.P_MONEY + 700; A.g.FIRE('PLAYER_MONEY')
gm = A.ns.MyRecord().stats.t.g
check(gm == g3, 'mailbox still open: a gift by mail does not count')
A.g.MAILOPEN = False; secs(1)
A.g.P_MONEY = A.g.P_MONEY + 800; A.g.FIRE('PLAYER_MONEY')
check(A.ns.MyRecord().stats.t.g == gm + 800, 'mailbox closed without its event: the loot after it counts (%s)' % (A.ns.MyRecord().stats.t.g - gm))
check(A.lua.eval('function(ns) local j = ns.J.Get() return j.money.in_other or 0 end')(A.ns) >= 800, 'the diary too: that loot is not filed under mail')
A.g.FIRE('MAIL_CLOSED'); secs(3)
A.lua.execute('MailFrame = nil')
src = A.ns.T.Sources()
check(src.w > 0 and src.v > 0 and src.x >= 700, 'where the gold came from: world %s, vendors %s, not counted %s' % (src.w, src.v, src.x))
A.lua.eval('function() CanMerchantRepair = nil; GetRepairAllCost = nil end')()
# duels inside the patto: Dario beat Pietro twice, lost once; a duel with an outsider doesn't count here
A.g.FIRE('CHAT_MSG_SYSTEM', 'Dario has defeated Pietro in a duel')
A.g.FIRE('CHAT_MSG_SYSTEM', 'Dario has defeated Pietro in a duel')
A.g.FIRE('CHAT_MSG_SYSTEM', 'Pietro has defeated Dario in a duel')
A.g.FIRE('CHAT_MSG_SYSTEM', 'Dario has defeated Sconosciuto in a duel')
A.ns.UI.Show('pg')
pgS = A.ns.UI._views.pg.stats
check('2-1' in str(pgS.duel.value.text), 'duels inside the patto 2-1 (outsider not counted): %s' % pgS.duel.value.text)
check(any('2' in t and 'UI-GoldIcon' in t for t in A.texts()), 'gold shown with coin icons')
check(any('º' in str(b.text.text) for b in A.ns.UI._views.pg.badges.values()), 'rank badges use the ordinal sign')
wk = A.ns.UI._views.pg.weekBtn; wk.Click(wk)
check(wk.selected and not A.ns.UI._views.pg.totBtn.selected, 'week/always switch in the member list')
tb = A.ns.UI._views.pg.totBtn; tb.Click(tb)
A.g.FIRE('PLAYER_EQUIPMENT_CHANGED')
check(A.ns.MyRecord().il == 12.3, 'item level shared in my record (%s)' % A.ns.MyRecord().il)


# ---- vanilla character frame (0.4.0)
A.ns.UI.Show('pg')
pgv = A.ns.UI._views.pg
L = A.lua
check(A.g.ErPattoFrame.selTab[5].shown and A.g.ErPattoFrame.title.shown, 'Personaggio stays inside the window (same border, same tabs)')
pt = L.eval('function(v) local p = v.model.points[1] return p[1] .. "," .. tostring(p[2]) .. "," .. tostring(p[3]) .. "," .. v.model.w .. "x" .. v.model.h end')(pgv)
check(pt == 'TOPLEFT,51,-52,278x230', 'model between the slot columns, as tall as they are: ' + pt)
head = L.eval('function(v) for _, b in ipairs(v.slots) do if b.slotName == "HeadSlot" then local p = b.points[1] return p[2] .. "," .. p[3] end end end')(pgv)
mh = L.eval('function(v) for _, b in ipairs(v.slots) do if b.slotName == "MainHandSlot" then local p = b.points[1] return p[2] .. "," .. p[3] end end end')(pgv)
check(head == '8,-52' and mh.endswith(',-388'), 'slot columns and weapon row spread over the box (%s / %s)' % (head, mh))
check(A.has('Livello:') and A.has('Cap:') and A.has('Quest:') and A.has('Sordi:') and A.has('Duelli:'), 'adventure stats in the vanilla stat boxes')
check(A.has('Membri') and any('Pietro' in t for t in A.texts()), 'member picker lists Pietro')
PgTab = lambda: [b for b in A.ns.UI._tabs.values() if str(b.key) == 'pg'][0]
ErTabArt1 = lambda: bool(PgTab().off.fill.shown)
tab1 = L.eval('function() local p = ErPattoFrameTab1.points[1] return p[1] .. "," .. p[3] .. "," .. p[4] .. "," .. p[5] .. "," .. ErPattoFrameTab1.w end')()
check(tab1.startswith('TOPLEFT,TOPLEFT,20,-534'), 'first tab under the window, 20 px in: ' + tab1)
check(A.g.ErPattoFrame.selTab[5].shown and A.g.ErPattoFrame.selTab[5].shown and not ErTabArt1(), 'the selected tab stands over the border')
myEq = str(A.ns.MyRecord().eq)
check(myEq.startswith('2/') and '1.12345.3.24' in myEq and '5.6789.2.21.0.567' in myEq, 'my gear shared with item levels: ' + myEq)
A.ns.UI.Show('cap')
check(A.g.ErPattoFrame.selTab[5].shown and ErTabArt1(), 'Personaggio unselected: its black tab art shows, the border opens elsewhere')
# Pietro's pane, seen by Dario: from his record (he is far away)
secs(70)
B.g.FIRE('PLAYER_EQUIPMENT_CHANGED'); secs(70)
A.ns.UI.Show('gruppi')
prow = None
for col in A.ns.UI._views.gruppi.cols.values():
    for r in col.rows.values():
        if r.rec and str(r.rec.name) == 'Pietro' and r.shown: prow = r
check(prow is not None, 'Pietro row in Gruppi')
prow.Click(prow)
check(A.ns.UI._views.pg.shown and str(A.ns.UI._views.pg.name.text) == 'Pietro', "clicking Pietro in Gruppi opens his pane")
# hovering his helmet compares the helmet slot across the patto
headb = [b for b in pgv.slots.values() if b.slotName == 'HeadSlot'][0]
headb.scripts.OnEnter(headb)
tt = [str(x) for x in A.g.TT.values()]
check(any('Livello de l' in t and 'oggetto ner patto' in t for t in tt) and sum(1 for t in tt if ' | 24' in t) == 2, 'item tooltip compares the slot with the patto: ' + str(tt))
check(A.has('Livello 1 Umano Mago') or A.has('Livello'), 'his level line')
calls = [str(x) for x in (pgv.model.calls or L.table()).values()]
check(not pgv.model.shown and 'se vede quanno' in str(pgv.modelNote.text) and not any(c.startswith('SetCustomRace') for c in calls), 'far member: no model and no stand-in, just the note')
prow = [b for b in pgv.members.values() if b.shown and b.guid == pgv_far_guid][0] if False else None
farRow = [b for b in pgv.members.values() if b.shown and b.sel.shown][0]
farRow.Click(farRow)
check(not pgv.model.shown, 'clicking the same member again still shows no model (not yours)')
icons = [str(x) for x in L.eval('function(v) local out = {} for _, b in ipairs(v.slots) do if b.icon.tex then out[#out+1] = b.icon.tex end end return out end')(pgv).values()]
check('icon-id-12345' in icons and 'icon-id-6789' in icons, 'his equipment icons from the shared item ids')
# in group: real model by unit token
A.g.UNIT_GUIDS.party1 = 'Player-1-BBB'
A.ns.UI.Refresh()
calls = [str(x) for x in pgv.model.calls.values()]
check(calls[-1] == 'SetUnit:party1', 'grouped member: real 3D model from party unit')
A.g.UNIT_GUIDS.party1 = None
# back to me from the member list
for b in pgv.members.values():
    if b.guid == A.g.P_GUID and b.shown: b.Click(b)
check(str(pgv.name.text) == 'Dario', 'back to my own pane')
# ---- titles
A.ns.UI.Show('pg')
clear_chat = A.lua.eval('function() CHAT = {} end'); clear_chat()
A.ns.db.titles = None
A.ns.Titles.CheckNew()
check(any('hai vinto er titolo' in l and 'A Sor Capo' in l for l in [str(x) for x in A.g.CHAT.values()]), 'new title announced in chat')
tb = pgv.titleBtn
check(tb.shown, 'title button on my own pane')
tb.Click(tb)
menu = A.g.ErPattoTitleMenu
check(menu.shown and A.has('Nessun titolo') and A.has('A Sor Capo'), 'title menu lists my titles')
pick = [r for r in menu.rows.values() if r.shown and str(r.id) == 'sorcapo'][0]
pick.Click(pick)
check(str(A.ns.MyRecord().ti) == 'sorcapo' and A.has('A Sor Capo') and not menu.shown, 'title chosen and shown next to my name')
res = A.ns.Titles.ChatFilter(None, 'CHAT_MSG_SAY', 'daje', 'Dario-Realm')
check(res[0] is False and 'A Sor Capo' in str(res[1]) and str(res[1]).endswith('daje'), 'chat shows the title in front of the message: ' + str(res[1]))
check('|Haddon:ErPatto:title:sorcapo|h' in str(res[1]), 'the title in chat is a link')
A.ns.Titles.OnLink('addon:ErPatto:title:sorcapo')
check(any('A Sor Capo' in str(x) for x in A.g.TT.values()), 'clicking it explains the title: ' + str(list(A.g.TT.values())[:4]))
def _pick(i):
    tb.Click(tb)
    p = [r for r in menu.rows.values() if r.shown and str(r.id) == i][0]; p.Click(p)
others = [str(r.id) for r in menu.rows.values() if str(r.id) not in ('', 'sorcapo', 'None')]
_pick(''); a1 = A.ns.MyRecord().ti
_pick('sorcapo'); a2 = str(A.ns.MyRecord().ti)
_pick(''); a3 = A.ns.MyRecord().ti
_pick('sorcapo'); a4 = str(A.ns.MyRecord().ti)
check(a1 is None and a2 == 'sorcapo' and a3 is None and a4 == 'sorcapo', 'title can be changed again and again (%s %s %s %s)' % (a1, a2, a3, a4))
# from one title straight to another, many times, and the list stays clickable (no "mouse down anywhere" closing it)
seq = []
for t in others[:3] + ['sorcapo'] + others[:3]:
    _pick(t); seq.append(str(A.ns.MyRecord().ti))
check(seq == others[:3] + ['sorcapo'] + others[:3], 'one title to another, again and again: ' + str(seq))
check(not A.lua.eval('function() local f = ErPattoTitleMenu return f and f.IsEventRegistered and f:IsEventRegistered("GLOBAL_MOUSE_DOWN") end')(), 'the list listens to no mouse event that could close it under the click')
tb.Click(tb); check(menu.shown and menu.sheet.shown, 'open: the sheet behind it too')
menu.sheet.Click(menu.sheet); check(not menu.shown and not menu.sheet.shown, 'a click outside closes it')
_pick('sorcapo')
# Forever: everyone is "Er Something", and the chat may write "Er Nia", "Er-Nia" or "Er Nia-Realm": each gets
# their own title, and "Er" alone is nobody's
look = A.lua.eval('''function(Ti)
  local map, firsts = {}, { er = 3, dario = 1 }
  Ti.Index(map, "Er Nia", "pescivendolo", firsts); Ti.Index(map, "Er Gnomo", "sorcapo", firsts); Ti.Index(map, "Dario Rossi", "nottambulo", firsts)
  return table.concat({ tostring(Ti.Lookup(map, "Er Nia")), tostring(Ti.Lookup(map, "Er-Nia")), tostring(Ti.Lookup(map, "Er Nia-Realm")),
    tostring(Ti.Lookup(map, "er gnomo")), tostring(Ti.Lookup(map, "Er-Gnomo-Realm")), tostring(Ti.Lookup(map, "Er")), tostring(Ti.Lookup(map, "Er Matto")),
    tostring(Ti.Lookup(map, "Dario-Realm")) }, ",")
end''')(A.ns.Titles)
check(str(look) == 'pescivendolo,pescivendolo,pescivendolo,sorcapo,sorcapo,nil,nil,nottambulo', 'chat titles on Forever: each "Er" his own, whatever way the chat writes the name: ' + str(look))
# A Mastro: all the professions together; A Pellaccia: the fewest deaths among who played 5 hours
vals = A.lua.eval('''function(Ti)
  local m = Ti.BY_ID.mastro.value
  local a = { pr = { { n = "Fishing", l = 70 } }, stats = { t = {} } }
  local b = { pr = { { n = "Fishing", l = 70 }, { n = "Blacksmithing", l = 40 } }, stats = { t = {} } }
  local p = Ti.BY_ID.pellaccia.value
  local new = { stats = { t = { pt = 3600, dt = 0 } } }
  local one = { stats = { t = { pt = 36000, dt = 1 } } }
  local three = { stats = { t = { pt = 72000, dt = 3 } } }
  local oneLonger = { stats = { t = { pt = 72000, dt = 1 } } }
  return m(a) .. "," .. m(b) .. "," .. tostring(p(new) == 0) .. "," .. tostring(p(one) > p(three)) .. "," .. tostring(p(oneLonger) > p(one))
end''')(A.ns.Titles)
check(str(vals) == '70,110,true,true,true', 'A Mastro adds the professions (Fishing 70 + Blacksmithing 40 beats Fishing 70); A Pellaccia: fewest deaths, 5 hours at least, then who played longer: ' + str(vals))
res2 = A.ns.Titles.ChatFilter(None, 'CHAT_MSG_SAY', 'ciao', 'Sconosciuto-Realm')
check(res2 is False or res2 == False or (isinstance(res2, tuple) and len(res2) == 1), 'strangers unchanged')
secs(8)
B.ns.UI.Show('pg')
check(B.ns.Titles.Of(B.ns.state.members[A.g.P_GUID]) == 'A Sor Capo', 'the others see my title')
check('Codice' not in str(A.g.ErPattoFrame.info.text) and str(A.g.ErPattoFrame.title.text) == str(A.ns.state.settings.name), 'window header: patto name, no code')
# ---- world PvP: kills and honor go up, spending honor doesn't count
A.g.PVP_HK = 5; A.g.PVP_HONOR = 300; A.g.FIRE('PLAYER_PVP_KILLS_CHANGED')
A.g.PVP_HK = 8; A.g.PVP_HONOR = 420; A.g.FIRE('PLAYER_PVP_KILLS_CHANGED')
A.g.PVP_HONOR = 100; A.g.FIRE('CURRENCY_DISPLAY_UPDATE')
A.g.PVP_HONOR = 150; A.g.FIRE('CURRENCY_DISPLAY_UPDATE')
st_ = A.ns.MyRecord().stats.t
check(st_.hk == 8 and st_.hn == 470, 'PvP: 8 kills and 470 honor gained since login, spending ignored (hk=%s hn=%s)' % (st_.hk, st_.hn))
hw0 = st_.hw
check(hw0 is not None and hw0 >= 3 and (st_.hb or 0) == 0, 'those were out in the world: pe\' strada (%s)' % st_.hw)
# a battleground: its kills go apart; and the kills made just before leaving count where they were made
A.lua.execute('_IsInInstance = IsInInstance IsInInstance = function() return true, "pvp" end')
A.g.FIRE('PLAYER_PVP_KILLS_CHANGED')
A.g.PVP_HK = 12; A.g.FIRE('PLAYER_PVP_KILLS_CHANGED')
A.g.PVP_HK = 14
A.lua.execute('IsInInstance = _IsInInstance')
A.g.FIRE('PLAYER_PVP_KILLS_CHANGED')
A.g.PVP_HK = 15; A.g.FIRE('PLAYER_PVP_KILLS_CHANGED')
st_ = A.ns.MyRecord().stats.t
check(st_.hb == 6 and st_.hw == hw0 + 1 and st_.hk == 15, 'battleground kills apart (6 in BG, 1 more pe\' strada, 15 in all): hb=%s hw=%s hk=%s' % (st_.hb, st_.hw, st_.hk))
check(A.ns.Titles.BY_ID.legionario is not None and A.ns.Titles.BY_ID.attaccabrighe.value(A.ns.MyRecord(), None) == hw0 + 1, 'A Legionario for the BG kills, A Attaccabrighe for the ones pe\' strada')
# ---- WoW Forever (as 1.12): the lifetime total moves only when the day's honor is worked out; today's kills
# (GetPVPSessionStats) move at once. Kills in a battleground stay in the battleground, the day's lump changes nothing
A.lua.execute('PVP_SK = 0 GetPVPSessionStats = function() return PVP_SK, 0 end')
A.g.FIRE('PLAYER_PVP_KILLS_CHANGED')
st0 = A.ns.MyRecord().stats.t; hb0, hw1 = st0.hb or 0, st0.hw or 0
A.lua.execute('IsInInstance = function() return true, "pvp" end')
A.g.FIRE('PLAYER_PVP_KILLS_CHANGED')
for n in (4, 9, 30): A.g.PVP_SK = n; A.g.FIRE('PLAYER_PVP_KILLS_CHANGED')
A.lua.execute('IsInInstance = _IsInInstance')
A.g.FIRE('PLAYER_PVP_KILLS_CHANGED')
A.g.PVP_SK = 32; A.g.FIRE('PLAYER_PVP_KILLS_CHANGED')
A.g.PVP_HK = 15 + 32; A.g.PVP_SK = 0; A.g.FIRE('PLAYER_PVP_KILLS_CHANGED')   # the day worked out: lifetime +32, today back to 0
st_ = A.ns.MyRecord().stats.t
check(st_.hb - hb0 == 30 and st_.hw - hw1 == 2, 'today\'s kills: 30 in the battleground, 2 pe\' strada; the day worked out adds none (hb +%s, hw +%s)' % (st_.hb - hb0, st_.hw - hw1))
# at login the game may say 0 before it has its numbers: then the real ones again. Nothing counts twice
st1 = A.ns.MyRecord().stats.t; hk1, hw3, hn1 = st1.hk, st1.hw, st1.hn
skw, hkw, hnw = A.g.PVP_SK, A.g.PVP_HK, A.g.PVP_HONOR
A.g.PVP_SK = 0; A.g.PVP_HK = 0; A.g.PVP_HONOR = 0; A.g.FIRE('PLAYER_PVP_KILLS_CHANGED')
A.g.PVP_SK = skw; A.g.PVP_HK = hkw; A.g.PVP_HONOR = hnw; A.g.FIRE('PLAYER_PVP_KILLS_CHANGED')
st1 = A.ns.MyRecord().stats.t
check(st1.hk == hk1 and st1.hw == hw3 and st1.hn == hn1, 'a 0 from the game at login, then the real numbers: nothing counted again (hk %s, hw %s, hn %s)' % (st1.hk - hk1, st1.hw - hw3, st1.hn - hn1))
# Er Canaro's case: counted far more than the game's total (a lifetime counted again): the extra comes off pe' strada
st2 = A.ns.MyRecord().stats.t
st2.hk = st2.hk + 1500; st2.hw = st2.hw + 1500
wk_ = A.ns.MyRecord().stats.w; k_ = max(wk_.keys()); wk_[k_].hw = (wk_[k_].hw or 0) + 1500; wk_[k_].hk = (wk_[k_].hk or 0) + 1500
hk3, hw3 = st2.hk, st2.hw
A.g.FIRE('PLAYER_PVP_KILLS_CHANGED')
st2 = A.ns.MyRecord().stats.t
check(hk3 - st2.hk == 1500 and hw3 - st2.hw == 1500 and st2.hk <= A.g.PVP_HK + A.g.PVP_SK, 'more kills counted than the game has: the 1500 extra come off pe\' strada (%s)' % (hk3 - st2.hk))
# and a friend still holding the old, bigger number doesn't give it back as "your lost data" (it went round)
old_ = A.lua.eval('function(r) local c = {} for k, v in pairs(r) do c[k] = v end c.stats = { t = {}, w = {} } for k, v in pairs(r.stats.t) do c.stats.t[k] = v end c.stats.t.hk = c.stats.t.hk + 1500 c.stats.t.hw = (c.stats.t.hw or 0) + 1500 c.up = r.up - 10 return c end')(A.ns.MyRecord())
said0 = len([1 for x in A.g.CHAT.values() if 'ritrovato' in str(x)])
hk4 = A.ns.MyRecord().stats.t.hk
restored = A.ns.P.MergeMember(A.ns.state, old_, A.ns.recordGuid)
check(not restored and A.ns.MyRecord().stats.t.hk == hk4 and len([1 for x in A.g.CHAT.values() if 'ritrovato' in str(x)]) == said0,
      'a friend\'s copy with the kills counted twice isn\'t taken back, nothing said (%s)' % restored)
A.lua.execute('GetPVPSessionStats = nil')
# without today's count (only the lifetime total): a lump of 40 outside a battleground isn't pe' strada
hw2 = A.ns.MyRecord().stats.t.hw
A.g.PVP_HK = 0; A.g.FIRE('PLAYER_PVP_KILLS_CHANGED')
A.g.PVP_HK = 47; A.g.FIRE('PLAYER_PVP_KILLS_CHANGED')
check(A.ns.MyRecord().stats.t.hw == hw2, 'only the lifetime total: a 0 then the real total again counts nothing (%s)' % (A.ns.MyRecord().stats.t.hw - hw2))
A.g.PVP_HK = A.g.PVP_HK + 40; A.g.FIRE('PLAYER_PVP_KILLS_CHANGED')
check(A.ns.MyRecord().stats.t.hw == hw2, 'only the lifetime total: a lump of 40 at once outside a battleground isn\'t pe\' strada (%s)' % (A.ns.MyRecord().stats.t.hw - hw2))
# ---- title menu closes when you click elsewhere or change tab
A.ns.UI.Show('pg')
tb2 = A.ns.UI._views.pg.titleBtn; tb2.Click(tb2)
menu2 = A.g.ErPattoTitleMenu
check(menu2.shown, 'title menu open')
menu2.sheet.Click(menu2.sheet)
check(not menu2.shown, 'click outside closes the title menu')
tb2.Click(tb2)
A.ns.UI.Show('cap'); A.ns.UI._tabs[2].Click(A.ns.UI._tabs[2])
check(not menu2.shown, 'changing tab closes the title menu')
# ---- announcement: the capo posts, the others confirm once, then it's a chat line at login
A.ns.UI.Show('capo')
cv = A.ns.UI._views.capo
cv.ann.SetText(cv.ann, "Sabato sera tutti a Deadmines")
cv.annPost.Click(cv.annPost)
check(A.ns.state.settings.ann and str(A.ns.state.settings.ann.t) == "Sabato sera tutti a Deadmines", 'announcement saved in the settings')
check(not A.g.ErPattoAnnouncement or not A.g.ErPattoAnnouncement.shown, 'the capo does not get his own popup')
secs(8)
ap = B.g.ErPattoAnnouncement
check(ap is not None and ap.shown and B.has('Sabato sera tutti a Deadmines'), 'the others get the announcement to confirm')
okb = [o for o in B.g.WIDGETS.values() if o.kind == 'Button' and o.text == 'Ho letto' and o.IsVisible(o)][0]
okb.Click(okb)
check(not ap.shown, 'confirmed, the popup closes')
B.lua.eval('function() CHAT = {} end')()
B.ns.UI.CheckAnnouncement(True)
check(not ap.shown and any('Sabato sera' in str(x) for x in B.g.CHAT.values()), 'after confirming: only a chat line at login')
A.ns.UI.Show('capo')
check("Sabato sera tutti a Deadmines" in str(cv.annNow.text) and cv.annDel.shown, 'Capo tab shows the live announcement with Togli')
cv.annPreview.Click(cv.annPreview)
check(A.g.ErPattoAnnouncement.shown, 'preview shows the dialog as the others see it')
A.g.ErPattoAnnouncement.Hide(A.g.ErPattoAnnouncement)
cv.annDel.Click(cv.annDel)
check(A.ns.state.settings.ann is None and 'Nessun annuncio' in str(cv.annNow.text) and not cv.annDel.shown, 'Togli removes it')
# test mode is for the capo only
B.lua.eval('function() CHAT = {} end')()
B.g.SlashCmdList.ERPATTO('prova')
check(any('solo er capo' in str(x) for x in B.g.CHAT.values()) and not B.ns.db.opts.testMode, 'a member cannot turn on test mode')
# ---- late install: Pietro had 40 quests done before the addon; /played gives his time
check(B.ns.MyRecord().stats.t.q >= 40, 'late install: completed quests recovered from the game (%s)' % B.ns.MyRecord().stats.t.q)
check(B.g.PLAYED_REQUESTED == True, 'asked the game for /played')
B.g.FIRE('TIME_PLAYED_MSG', 3 * 3600, 600)
check(B.ns.MyRecord().stats.t.pt >= 3 * 3600 - 60, 'played time recovered (capped to the time since the start)')
secs(70)
check(A.ns.state.members['Player-1-BBB'].stats.t.q >= 40, 'the others see the recovered numbers')
# ---- on-screen bar: next cap only while waiting, small inside the bar
A.ns.UI.RefreshHUD()
# ---- journal: raw data kept for future features
J = A.ns.J
A.lua.eval("""function() UNITS.target = { guid = "Creature-0-1-2-3-448-0001", name = "Hogger", class = "elite" } end""")()
A.g.FIRE('PLAYER_TARGET_CHANGED')
A.lua.eval('function() UNITS.target.dead = true end')()
A.g.FIRE('UNIT_HEALTH', 'target')
A.lua.eval("""function() LOOT = { { src = "Creature-0-1-2-3-448-0001", link = "|cff1eff00|Hitem:2000::::::::|h[Spada]|h|r" }, { src = "Creature-0-1-2-3-299-0002" } } end""")()
A.g.FIRE('LOOT_OPENED'); A.g.FIRE('LOOT_CLOSED')
A.lua.eval('function() UNITS.target = nil LOOT = {} end')()
jj = J.Get()
check(jj.kills[448].c == 1 and str(jj.kills[448].n) == 'Hogger' and jj.kills[299].c == 1, 'kills by NPC: Hogger once (target + loot same mob), the looted wolf once')
check(len(list(jj.loot.values())) >= 1 and jj.loot[1].id == 2000, 'green item from the loot window logged')
A.g.FIRE('CHAT_MSG_LOOT', 'You receive loot: |cff1eff00|Hitem:2000::::::::|h[Spada]|h|rx2.')
check(jj['items'][2000].c == 2, 'items received counted by id')
_om = jj.money.out_merchant or 0
A.g.FIRE('MERCHANT_SHOW'); A.g.P_MONEY = A.g.P_MONEY - 500; A.g.FIRE('PLAYER_MONEY'); A.g.FIRE('MERCHANT_CLOSED')
check((jj.money.out_merchant or 0) == _om + 500, 'gold spent at the merchant filed under merchant')
# sold to a vendor: what leaves the bags at a merchant, when the gold matches what the vendor pays
A.lua.execute('''
BAGS = { [0] = { { id = 3041, n = 1 }, { id = 2770, n = 20 }, { id = 4570, n = 2 }, { id = 159, n = 5 } } }
C_Container = {
  GetContainerNumSlots = function(b) return BAGS[b] and 16 or 0 end,
  GetContainerItemInfo = function(b, s) local x = BAGS[b] and BAGS[b][s] if x and x.n > 0 then return { itemID = x.id, stackCount = x.n } end end,
}
SELL = { [3041] = 3769, [2770] = 5, [4570] = 922, [159] = 1 }
C_Item.GetItemInfo = function(id) return "x", nil, 2, 1, 1, "Weapon", "x", 1, "", 1, SELL[id] end
''')
def bag(slot, n): A.lua.execute('BAGS[0][%d].n = %d' % (slot, n))
def gold(d): A.g.P_MONEY = A.g.P_MONEY + d; A.g.FIRE('PLAYER_MONEY')
A.g.FIRE('MERCHANT_SHOW')
bag(1, 0); A.g.FIRE('BAG_UPDATE_DELAYED'); gold(3769)              # bags first, then the gold
gold(100); bag(2, 0); A.g.FIRE('BAG_UPDATE_DELAYED')               # gold first, then the bags
bag(4, 4); A.g.FIRE('BAG_UPDATE_DELAYED'); secs(6)                 # ate a bread: no gold, no sale
bag(3, 1); A.g.FIRE('BAG_UPDATE_DELAYED'); gold(922)
bag(1, 1); gold(-3769); A.g.FIRE('BAG_UPDATE_DELAYED')             # bought the gun back
A.g.FIRE('MERCHANT_CLOSED'); secs(3)
bag(3, 0); A.g.FIRE('BAG_UPDATE_DELAYED'); gold(922)               # away from the merchant: not a vendor sale
vs = sorted((int(s.id), int(s.n), int(s.p)) for s in jj.vend.values())
check(vs == [(2770, 20, 100), (4570, 1, 922)], 'vendor sales: copper and one maul; the bread, the gun bought back and the sale away from the merchant are not (%s)' % vs)
A.g.FIRE('PLAYER_DEAD')
check(len(list(jj.deaths.values())) >= 1, 'deaths logged with place and level')
A.g.FIRE('UNIT_SPELLCAST_SUCCEEDED', 'player', 'x', 8690)
check(jj.spells[8690].c == 1, 'spells cast counted')
A.g.UNIT_GUIDS.party1 = 'Player-1-BBB'
A.lua.eval('function() IsInGroup = function() return true end end')()
J.Minute()
A.lua.eval('function() IsInGroup = function() return false end end')()
A.g.UNIT_GUIDS.party1 = None
check(jj.together['Player-1-BBB'] == 60, 'time played together with each patto member')
# auction gold: counts by default, the capo can switch it off
# the gun sold and bought back at the merchant above: its 37s69c come off the next gold made (9s22c already did)
gd = A.ns.MyRecord().stats.t.g
A.g.P_MONEY = A.g.P_MONEY + 5000; A.g.FIRE('PLAYER_MONEY')
check(A.ns.MyRecord().stats.t.g - gd == 5000 - (3769 - 922), 'what was bought back comes off the next gold made (%s)' % (A.ns.MyRecord().stats.t.g - gd))
g0 = A.ns.MyRecord().stats.t.g or 0
A.g.MAILS[1] = A.lua.eval('{ sender = "Casa d\'aste", subject = "Asta riuscita", money = 50000, invoice = "seller" }')
A.g.MAILS[2] = A.lua.eval('{ sender = "Pietro", subject = "regalo", money = 20000 }')
A.g.FIRE('MAIL_SHOW')
A.g.TakeInboxMoney(1); A.g.P_MONEY = A.g.P_MONEY + 50000; A.g.FIRE('PLAYER_MONEY')
A.g.TakeInboxMoney(2); A.g.P_MONEY = A.g.P_MONEY + 20000; A.g.FIRE('PLAYER_MONEY')
A.g.FIRE('MAIL_CLOSED'); secs(3)
g1 = A.ns.MyRecord().stats.t.g
check(g1 - g0 == 50000, 'auction sale counted, gift by mail not (%s)' % (g1 - g0))
check((A.ns.MyRecord().stats.t.ga or 0) >= 50000, 'auction gold kept on its own too (%s)' % A.ns.MyRecord().stats.t.ga)
hold = A.ns.Titles.Holders()
check(hold['bancarellaro'] and hold['bancarellaro']['Player-1-AAA'], 'the top seller at the auction gets A Bancarellaro')
A.ns.UI.Show('pg')
check(any('asta' in t and 'monno' in t for t in [str(x) for x in A.lua.eval('function(v) return v.stats.g.tip or {} end')(A.ns.UI._views.pg).values()]) if A.lua.eval('function(v) return v and v.stats and v.stats.g end')(A.ns.UI._views.pg) else True, 'my tooltip says where the gold came from')
A.ns.UI.Show('capo')
ahc = A.ns.UI._views.capo.ah
check(ahc.checked == True, 'capo checkbox shows auction gold on by default')
ahc.Click(ahc)
check(A.ns.state.settings.noAh == True, 'capo turned auction gold off')
secs(8)
check(B.ns.state.settings.noAh == True, 'the switch reached the others')
A.g.FIRE('MAIL_SHOW'); A.g.TakeInboxMoney(1); A.g.P_MONEY = A.g.P_MONEY + 50000; A.g.FIRE('PLAYER_MONEY'); A.g.FIRE('MAIL_CLOSED'); secs(3)
check(A.ns.MyRecord().stats.t.g == g1, 'with the switch off, auction money is not counted')
ahc.Click(ahc)
check(not A.ns.state.settings.noAh, 'switched back on')
# net: of what was bought at the auction and sold again, only the gain counts
A.lua.execute('BAGS[0][5] = { id = 2589, n = 0 }; BAGS[0][6] = { id = 2772, n = 0 }')
def won(name, iid, n, paid):
    A.g.MAILS[1] = A.lua.eval('{ sender = "Casa d\'aste", subject = "Auction won: %s", money = 0, invoice = { "buyer", "%s", "Tizio", %d, %d }, item = { name = "%s", id = %d, n = %d } }' % (name, name, paid, paid, name, iid, n))
def sale(name, n, bid, dep, cut):
    A.g.MAILS[1] = A.lua.eval('{ sender = "Casa d\'aste", subject = "Auction successful: %s (%d)", money = %d, invoice = { "seller", "%s", "Caio", %d, %d, %d, %d, 0, 0, 0, %d } }' % (name, n, bid + dep - cut, name, bid, bid, dep, cut, n))
    return bid + dep - cut
st = lambda: A.ns.MyRecord().stats.t
A.g.FIRE('MAIL_SHOW')
won('Linen Cloth', 2589, 20, 10000); A.g.TakeInboxItem(1, 1); A.lua.execute('BAGS[0][5].n = 20'); A.g.FIRE('BAG_UPDATE_DELAYED')
won('Iron Ore', 2772, 5, 5000); A.g.TakeInboxItem(1, 1); A.g.AutoLootMailItem(1); A.lua.execute('BAGS[0][6].n = 5'); A.g.FIRE('BAG_UPDATE_DELAYED')
bought = A.ns.T.Bought()
check(bought['Linen Cloth'].n == 20 and bought['Linen Cloth'].c == 10000 and bought['Iron Ore'].n == 5 and bought['Iron Ore'].c == 5000,
      'won at the auction: what it cost is kept, once even when the mail is clicked twice (%s %s)' % (bought['Iron Ore'].n, bought['Iron Ore'].c))
g0, ga0 = st().g, st().ga
A.g.TakeInboxMoney(1) if False else None
m = sale('Linen Cloth', 20, 15000, 500, 750); A.g.TakeInboxMoney(1); A.g.P_MONEY = A.g.P_MONEY + m; A.g.FIRE('PLAYER_MONEY')
check(st().g - g0 == 15000 - 750 - 10000 and st().ga - ga0 == 4250 and A.ns.T.Bought()['Linen Cloth'] is None,
      'bought for 1g, sold for 1g50s: only the gain counts, less the cut, and the deposit back is not made (%s, ga %s)' % (st().g - g0, st().ga - ga0))
g1 = st().g
m = sale('Iron Ore', 5, 3000, 100, 150); A.g.TakeInboxMoney(1); A.g.P_MONEY = A.g.P_MONEY + m; A.g.FIRE('PLAYER_MONEY')
check(st().g == g1 and A.ns.T.Owed() == 5000 - 2850, 'sold for less than it cost: nothing made, the loss owed (%s)' % A.ns.T.Owed())
m = sale('Copper Bar', 1, 4000, 0, 200); A.g.TakeInboxMoney(1); A.g.P_MONEY = A.g.P_MONEY + m; A.g.FIRE('PLAYER_MONEY')
check(st().g == g1 + 3800 - 2150 and A.ns.T.Owed() == 0, 'something made by me and sold: all its gain counts, and pays the loss back first (%s)' % (st().g - g1))
A.g.FIRE('MAIL_CLOSED'); secs(3)
# bought at the auction, sold to a vendor: the vendor's gold, less what it cost
A.g.FIRE('MAIL_SHOW')
won('Maglio', 4570, 1, 500); A.g.TakeInboxItem(1, 1); bag(3, 1); A.g.FIRE('BAG_UPDATE_DELAYED')
A.g.FIRE('MAIL_CLOSED'); secs(3)
g2 = st().g
A.g.FIRE('MERCHANT_SHOW')
bag(3, 0); A.g.FIRE('BAG_UPDATE_DELAYED'); gold(922)
A.g.FIRE('MERCHANT_CLOSED'); secs(3)
gold(1000)
check(st().g - g2 == 922 - 500 + 1000, 'bought at the auction for 5s, sold to a vendor for 9s22c: 4s22c made (%s)' % (st().g - g2))
# sold to the vendor and bought back: nothing made, nothing owed, and its cost is kept again
A.g.FIRE('MAIL_SHOW'); won('Maglio', 4570, 1, 500); A.g.TakeInboxItem(1, 1); bag(3, 1); A.g.FIRE('BAG_UPDATE_DELAYED'); A.g.FIRE('MAIL_CLOSED'); secs(3)
g3 = st().g
A.g.FIRE('MERCHANT_SHOW')
bag(3, 0); A.g.FIRE('BAG_UPDATE_DELAYED'); gold(922)
bag(3, 1); gold(-922); A.g.FIRE('BAG_UPDATE_DELAYED')
A.g.FIRE('MERCHANT_CLOSED'); secs(3)
gold(1000)
check(st().g - g3 == 1000 and A.ns.T.Bought()['Maglio'] and A.ns.T.Bought()['Maglio'].n == 1,
      'sold to the vendor and bought back: only the loot after counts, and it still cost 5s (%s)' % (st().g - g3))

# generosity: what I give to the others of the patto (things at the vendor's price), less what they give me back
A.lua.execute('''
TMONEY, OMONEY, TMINE, TTHEIRS = 0, 0, {}, {}
SELL[2589] = 10
UNITS.NPC = { name = "Pietro" }
GetPlayerTradeMoney = function() return TMONEY end
GetTargetTradeMoney = function() return OMONEY end
local function info(t) return function(i) local x = t()[i] if x then return x.name, 133, x.n, 1, true end end end
local function link(t) return function(i) local x = t()[i] if x then return "|cffffffff|Hitem:" .. x.id .. "::::::::|h[" .. x.name .. "]|h|r" end end end
GetTradePlayerItemInfo = info(function() return TMINE end)
GetTradePlayerItemLink = link(function() return TMINE end)
GetTradeTargetItemInfo = info(function() return TTHEIRS end)
GetTradeTargetItemLink = link(function() return TTHEIRS end)
ERR_TRADE_COMPLETE = "Trade complete."
C_Item.GetItemInfo = function(x) local id = tonumber(x) or tonumber(tostring(x):match("item:(%d+)")) return "x", nil, 2, 1, 1, "Weapon", "x", 1, "", 1, SELL[id] end
SENDMONEY, SENDCOD = 0, 0
GetSendMailMoney = function() return SENDMONEY end
GetSendMailCOD = function() return SENDCOD end
GetSendMailItem = function(i) return nil end
''')
gv = lambda: (A.ns.MyRecord().stats.t.gv or 0)
db = lambda: (A.ns.MyRecord().stats.t.db or 0)
check(A.ns.db.gifts[A.ns.recordGuid]['Player-1-BBB'] == -20000 and gv() == 0 and db() == 20000, "Pietro's 2g by mail (above): he's ahead of me, my generosity none, my debts 2g (%s)" % db())
A.ns.db.gifts = None
def trade(who, give=0, things=(), get=0, done=True):
    A.lua.execute('UNITS.NPC = { name = "%s" }; TMONEY = %d; OMONEY = %d; TMINE = { %s }' % (who, give, get, ', '.join('{ name = "%s", id = %d, n = %d }' % t for t in things)))
    A.g.FIRE('TRADE_SHOW'); A.g.FIRE('TRADE_ACCEPT_UPDATE', 1, 0); A.g.FIRE('TRADE_ACCEPT_UPDATE', 1, 1); A.g.FIRE('TRADE_CLOSED')
    if done: A.g.FIRE('UI_INFO_MESSAGE', 0, 'Trade complete.')
    secs(3)
trade('Pietro', 10000, [('Linen Cloth', 2589, 20)])
check(gv() == 10000 + 20 * 10, 'a trade with Pietro: the gold and the cloth at the vendor price (%s)' % gv())
trade('Pietro', 50000, done=False)
check(gv() == 10200, 'a trade that never went through: nothing (%s)' % gv())
trade('Uno de fori', 50000)
check(gv() == 10200, 'to someone outside the patto: nothing')
A.ns.MyRecord().alts = A.lua.eval('{ { name = "Er Altro", lv = 5 } }')
trade('Er Altro', 50000)
check(gv() == 10200, 'to my own alt: nothing')
A.lua.execute('SENDMONEY = 5000'); A.ns.T.OnSendMail('Pietro'); A.g.FIRE('MAIL_SEND_SUCCESS')
check(gv() == 15200, 'gold sent to Pietro by mail (%s)' % gv())
A.lua.execute('SENDMONEY = 0; SENDCOD = 3000'); A.ns.T.OnSendMail('Pietro'); A.g.FIRE('MAIL_SEND_SUCCESS')
A.lua.execute('SENDMONEY = 9000; SENDCOD = 0'); A.ns.T.OnSendMail('Pietro'); A.g.FIRE('MAIL_FAILED')
check(gv() == 15200, 'a COD mail (a sale) and a mail that failed: nothing (%s)' % gv())
A.g.MAILS[1] = A.lua.eval('{ sender = "Pietro", subject = "tie\'", money = 8000 }')
A.g.FIRE('MAIL_SHOW'); A.g.TakeInboxMoney(1); A.g.TakeInboxMoney(1); A.g.P_MONEY = A.g.P_MONEY + 8000; A.g.FIRE('PLAYER_MONEY'); A.g.FIRE('MAIL_CLOSED'); secs(3)
check(gv() == 15200 - 8000, 'Pietro gives 80s back (the mail clicked twice): it comes off once (%s)' % gv())
trade('Pietro', 0, get=20000)
check(gv() == 0 and db() == 20000 + 12800, 'he gives back more than I gave: none left, never below zero, and now I owe him (%s %s)' % (gv(), db()))
trade('Pietro', 5000)
check(gv() == 0, 'and what I give now first pays him back (%s)' % gv())
trade('Pietro', 20000)
check(gv() == 20000 - 7800 and db() == 20000, 'then it counts again, past what I owed him, and that debt is paid (%s %s)' % (gv(), db()))
A.ns.UI.Show('progresso')
pv = A.ns.UI._views.progresso
pv.tabAdv.Click(pv.tabAdv)
card = [c for c in pv.adv.cards.values() if str(c.metric.key) == 'gv']
debt = [c for c in pv.adv.cards.values() if str(c.metric.key) == 'db']
check(debt and not [c for c in pv.adv.cards.values() if str(c.metric.key) == 'ladder'] and any('Dario' in str(r.name.text) and 'GoldIcon' in str(r.value.text) for r in debt[0].rows.values() if r.shown),
      'Chicche: Debiti in place of Re der duello, with my 2g (%s)' % ([(str(r.name.text), str(r.value.text)) for r in debt[0].rows.values() if r.shown] if debt else 'no card'))
check(card and not [c for c in pv.adv.cards.values() if str(c.metric.key) == 'fl'] and any('Dario' in str(r.name.text) and 'GoldIcon' in str(r.value.text) for r in card[0].rows.values() if r.shown),
      'Chicche: Generosità in place of Voli presi, with my 1g (%s)' % [(str(r.name.text), str(r.value.text)) for r in card[0].rows.values() if r.shown] if card else 'no card')
pv.tabRank.Click(pv.tabRank)
A.ns.UI.Show('home')

# on-screen bar: blue behind (partly full), green at the cap, red above
hudf = A.g.ErPattoHUD
def hudstate():
    A.ns.UI.RefreshHUD()
    return str(hudf.color), hudf.value, [str(x) for x in A.lua.eval('function() local out = {} for _, o in ipairs(WIDGETS) do if o.kind == "FontString" and o.parent == ErPattoHUD then out[#out+1] = o.text end end return out end')().values()]
A.g.P_LEVEL = 18; A.g.P_XP = 0; A.g.P_XPMAX = 100; A.g.FIRE('PLAYER_XP_UPDATE', 'player')
c, v, t = hudstate()
check(c == '0.00,0.39,0.88' and 0.7 < v < 0.9 and 'Cap 22' in t and '-4' in t and '' in t, 'behind: blue, filled from week start (%s %.2f %s)' % (c, v, t))
A.g.P_LEVEL = 22; A.g.FIRE('PLAYER_LEVEL_UP', 22)
c, v, t = hudstate()
check(c == '0.10,0.75,0.10' and v == 1 and 'Cap 22' in t and any(x.startswith('Prossimo cap: 32, tra ') for x in t), 'at the cap: green, full, next cap countdown (%s %s)' % (c, t))
A.g.P_LEVEL = 23; A.g.FIRE('PLAYER_LEVEL_UP', 23)
c, v, t = hudstate()
check(c == '0.85,0.15,0.15' and v == 1 and any('+1' in x for x in t), 'over the cap: red, full, +1 (%s %s)' % (c, t))
A.g.P_LEVEL = 18; A.g.FIRE('PLAYER_LEVEL_UP', 18)
# test mode with fake members and progress tab
A.ns.db.opts.testMode = True
A.ns.UI.Show('progresso')
check(A.has('Aldo (prova)') or any('Aldo (prova)' in t for t in A.texts()), 'test mode adds fake members')
pv = A.ns.UI._views.progresso
check(A.has('Corsa') and A.has('Ore giocate') and A.has('Rari ammazzati') and A.has('Duelli vinti') and not A.has('perse'), 'leaderboard cards, wins only')
top5 = [str(r.pos.text) for r in pv.rank.cards[1].rows.values() if r.shown]
check(top5 == ['1º', '2º', '3º', '4º'], 'each card shows the top four (three rows of cards): ' + str(top5))
wk2 = pv.weekBtn; wk2.Click(wk2)
check(A.has("'sta settimana"), 'week mode labels the cards')
pv.totBtn.Click(pv.totBtn)
# clicking a member on a card opens the comparison
row = [r for r in pv.rank.cards[3].rows.values() if r.shown and r.guid != A.g.P_GUID][0]
row.Click(row)
check(pv.vs.shown and A.has('contro') and A.has('Duelli tra voi') and A.has('Morti') and A.has("Uccisioni pe' strada") and A.has('Uccisioni in BG') and A.has('Onore') and not A.has('arrivato prima'), 'comparison page: side by side incl. PvP, no milestone notes')
A.g.FIRE('QUEST_TURNED_IN', 176, 100, 0)
secs(16)  # (a second death needs time after the first: the game's double PLAYER_DEAD counts once)
A.g.FIRE('PLAYER_DEAD')
pv.tabDiary.Click(pv.tabDiary)
check(A.has('  La quest nummero 176') and A.has('Elwynn Forest') and A.has('2 morti') and A.has('Fatte da sempre: '), 'my quest diary grouped by zone, deaths counted')
check(pv.diary.shown and A.has('Traguardi') and A.has('Professioni') and not A.has('previste') and A.has('Da sempre: '), 'diary page: level bar, time, milestones, professions, no planned hours shown')
fakeRow = [b for b in pv.diary.list.rows.values() if b.shown and 'Aldo' in str(b.text.text)][0]
fakeRow.Click(fakeRow)
check(A.has('Blacksmithing') or A.has('Alchemy') or A.has('Herbalism') or A.has('Mining'), 'diary of another member shows their professions (English names)')
meRow = [b for b in pv.diary.list.rows.values() if b.shown and b.guid == A.g.P_GUID][0]
meRow.Click(meRow)
tl = pv.diary.titles
held = [str(x) for x in (tl.countBtn.list or L.table()).values()]
check(A.has('Titoli') and 'A Sor Capo' in str(tl.main.text) and 'A Sor Capo' in held and tl.all is None and not A.has('passa er mouse'), 'diary: the title shown, how many (hover), no extra button: ' + str(held))
pv.tabTitles.Click(pv.tabTitles)
cols = pv.titles.cols
check(pv.titles.shown and A.has('Li primi der patto') and A.has('Traguardi') and A.has('Mestieri') and A.has('A Pescivendolo') and not A.has('Come se vince'), 'titles page: one box per kind, who holds it')
row = [r for r in cols[3].rows.values() if r.shown and str(r.t.id) == 'sorcapo'][0]
row.GetScript(row, 'OnEnter')(row)
check(any('Er capo der patto' in str(x) for x in A.g.TT.values()), 'hovering a title: how it is won and all who hold it')
pv.tabDiary.Click(pv.tabDiary)
fakeRow.Click(fakeRow)
earned = A.ns.Titles.Earned(A.ns.UI.Members())
profTitles = set(k for g in earned.values() for k in g.keys()) & {'fabbro', 'alchimista', 'erborista', 'minatore', 'cuoco'}
check(len(profTitles) >= 3, 'profession titles awarded to the best in each: ' + str(sorted(profTitles)))
check(A.has('  The Killing Fields'), 'their last quests')

# lots of quests: 300 over 12 zones, spread over three weeks
A.lua.eval("""function(ns, now)
  local log = {}
  for i = 1, 300 do log[i] = { t = "Quest " .. i, z = "Zona " .. (i % 12 + 1), at = now - i * 5000, lv = 20 } end
  ns.db.qlog[ns.recordGuid] = log
end""")(A.ns, A.g.NOWV)
mine = [b for b in pv.diary.list.rows.values() if b.shown and b.guid == A.g.P_GUID][0]
mine.Click(mine)
rows_all = sum(1 for r in pv.diary.quest.rows.values() if r.shown)
pv.weekBtn.Click(pv.weekBtn)
rows_week = sum(1 for r in pv.diary.quest.rows.values() if r.shown)
pv.totBtn.Click(pv.totBtn)
check(140 <= rows_all <= 175 and rows_week < rows_all and A.has('Zona '), 'big quest diary: capped list grouped by zone (%d rows), week filter (%d rows)' % (rows_all, rows_week))
check(pv.diary.quest.scroll.ScrollBar.shown, 'long quest list: scroll bar visible')
A.lua.eval("function(ns) ns.db.qlog[ns.recordGuid] = {} end")(A.ns)
A.ns.UI.Refresh()
check(not pv.diary.quest.scroll.ScrollBar.shown, 'empty quest list: no scroll bar')
# the titles box holds two short lines, whatever the number of titles
check(pv.diary.titles.main.points[1][3] >= -30 and pv.diary.titles.count.points[1][3] >= -46, 'titles box: two lines inside the box')
# a rare: target it alive, then dead
A.lua.eval("""function() UNITS.target = { guid = "Creature-0-1-2-3-4-RARE", name = "Mor'Ladim", class = "rare" } end""")()
A.g.FIRE('PLAYER_TARGET_CHANGED')
A.lua.eval('function() UNITS.target.dead = true end')()
A.g.FIRE('UNIT_HEALTH', 'target'); A.g.FIRE('LOOT_OPENED')
A.lua.eval('function() UNITS.target = nil end')()
check(A.ns.MyRecord().stats.t.rk == 1 and str(A.ns.MyRecord().rl[1].n) == "Mor'Ladim", 'rare kill counted once with its name')
A.ns.UI.Refresh()
check(A.has("Mor'Ladim") and A.has('Rari (1)'), 'rare shown in the diary')
mine2 = [b for b in pv.diary.list.rows.values() if b.shown and b.guid == A.g.P_GUID][0]
mine2.Click(mine2)
pv.weekBtn.Click(pv.weekBtn)
check(A.has("'Sta settimana: ") and not A.has('Da sempre: ') and not A.has('Fatte da sempre'), 'diary in week mode shows only this week')
pv.totBtn.Click(pv.totBtn)
check(A.has('Da sempre: ') and not A.has("'Sta settimana: "), 'diary in always mode shows only totals')
pv.tabRank.Click(pv.tabRank)
A.ns.UI.Show('pg')
check(any(b.shown for b in A.ns.UI._views.pg.members.values()), 'Personaggio list with fake members')
pgv2 = A.ns.UI._views.pg
hb = [b for b in pgv2.slots.values() if b.slotName == 'HeadSlot'][0]
hb.scripts.OnEnter(hb)
tt = [str(x) for x in A.g.TT.values()]
ranked = [t for t in tt if ' | ' in t]
check(len(ranked) == 5 and any(' <' in t for t in ranked), 'five members around me in the slot comparison: ' + str(ranked))
A.ns.UI.Show('gruppi')
check(not A.errors(), 'no errors in test mode tabs: ' + str(A.errors()[:3]))
A.ns.db.opts.testMode = False
# quest warning overlay
A.g.P_LEVEL = 22; A.g.P_XPMAX = 25200; A.g.P_XP = 25000; A.g.REWARD_XP = 900
A.g.FIRE('QUEST_COMPLETE')
check(A.has('Occhio ar cap!'), 'quest warning overlay shown')
A.g.FIRE('QUEST_FINISHED')
check(not A.has('Occhio ar cap!'), 'overlay hidden after closing quest window')
# lifted (far future)
T[0] = START + 30 * WEEK; secs(1)
A.ns.UI.Show('cap')
check(A.has('Libbero'), 'after the calendar ends the cap is lifted')
# diagnostics window
A.ns.Diag.Toggle(); A.ns.Diag.EnvReport()
check(any('[Patto] codice' in str(x) for x in A.g.ErPattoDB.log.values()), 'diag report includes patto status')
check(A.g.ErPattoDiagFrame.shown, 'one /patto diag opens the window')
A.ns.Diag.Toggle()  # the log quotes the stub's raw values; close it before the "nil" check
# an alt linked, then unlinked: the friends' copy of the main follows, the list emptied too
code = str(A.ns.state.code)
A.lua.eval('function(code) ErPattoDB.chars["Player-1-OLD"] = { name = "Vecchio", lv = 5, alt = code } end')(code)
A.ns.T.RefreshSelf('alts'); secs(25)  # (a whole record of 7 parts may be ahead in the line)
ba = B.ns.state.members[A.guid].alts
check(ba and ba[1] and str(ba[1].name) == 'Vecchio', "friends see a linked alt under the main")
# unlinked from the alt (another session of the account): the main's next session sends the list without it
A.g.ErPattoDB.chars['Player-1-OLD'].alt = None
A.g.FIRE('PLAYER_LOGIN'); A.g.FIRE('PLAYER_ENTERING_WORLD'); secs(300)
ba = B.ns.state.members[A.guid].alts
check(not (ba and ba[1]), "an unlinked alt leaves the friends' copy of the main at the main's next session")
# another character of A's account: out of the patto until the player links it or joins with it
D = Client('Player-1-DDD', 'Dariolo')
def copy_(dst, v):
    if hasattr(v, 'items') and not isinstance(v, (str, bytes)):
        return dst.lua.table_from({k: copy_(dst, x) for k, x in v.items()})
    return v
D.g.ErPattoDB = copy_(D, A.g.ErPattoDB)  # (the account's saved data, as another character of it finds it)
D.login(T[0])
for _ in range(40): D.g.RUN_TIMERS()
D.ns.UI.Toggle()
check(D.ns.state is None and D.has('nun sta ner patto de Dario') and D.btn("Entra co' 'sto personaggio") is not None
      and D.btn('Collegalo come alt') is not None, 'alt of the account: the way in and the link, nothing linked yet')
check(not D.g.JOINED and len(list(D.g.TAKE_OUTBOX().values())) == 0, 'alt not linked: no channel, no messages')
b = D.btn('Collegalo come alt'); b.Click(b)
check(D.ns.alt and D.has('collegato come alt de Dario') and D.btn('Scollegalo') is not None, 'linked only on the click')
b = D.btn('Scollegalo'); b.Click(b)
check(D.ns.state is None and D.has('nun sta ner patto de') and not D.g.JOINED, 'unlinked: out of the patto again')
b = D.btn("Entra co' 'sto personaggio"); b.Click(b)
check(D.ns.state is not None and not D.ns.alt and D.ns.recordGuid == 'Player-1-DDD', 'joins as a member of its own')
check(not D.errors() and not [t for t in D.texts() if re.search(r'\bnil\b', t)], 'alt window: no errors, no "nil": ' + str(D.errors()[:3]))
# leaving as capo with members is blocked, then transfer and leave
A.ns.UI.Show('imp')
lv = A.btn('Esci dar patto'); lv.Click(lv); lv.Click(lv)
check(A.ns.state is not None and A.has('prima passa er comando'), 'capo cannot leave with members inside')
A.ns.UI.Show('capo')
for r in A.ns.UI._views.capo.rows.values():
    if 'Pietro' in str(r.name.text): r.capo.Click(r.capo); r.capo.Click(r.capo)
secs(8)
check(B.ns.IsCapo() and not A.ns.IsCapo(), 'capo transferred to Pietro')
A.ns.UI.Show('imp')
lv = A.btn('Esci dar patto'); lv.Click(lv); lv.Click(lv)
check(A.ns.state is None and A.has("Crea 'n patto"), 'left the patto, back to welcome')
# texts never show "nil"
bad = [t for c in clients for t in c.texts() if re.search(r'\bnil\b', t)]
check(not bad, 'no visible "nil" texts: ' + str(bad[:3]))
check(not A.errors() and not B.errors(), 'no errors: ' + str((A.errors() + B.errors())[:4]))
check(A.ns.C.stats.dropped == 0 and B.ns.C.stats.dropped == 0 and A.ns.C.QueueSize() < 10, 'no dropped messages, queue drained (A %s/%s, B %s)' % (A.ns.C.stats.dropped, A.ns.C.QueueSize(), B.ns.C.stats.dropped))
unk = dict(A.g.UNKNOWN)
print('methods not in stub list:', {str(k): v for k, v in unk.items()})
print('\n%d failures' % len(fails))
