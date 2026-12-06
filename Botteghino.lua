-- Er Patto: the "Botteghino" tab, everything with piotte (logic in Tombola.lua and Sfide.lua). The pages:
--   Li compari everybody by piotte; click one and what you can do to him with yours (sfottò, faccione, gufata,
--              taja, sfida) and what's going on with him
--   Tombola    this week's card, and how far everybody is on it
--   Schedina   three questions side by side: every member with the piotte on them and the odds; click one, write
--              the stake, Punta. Your bet stays marked with what it pays
--   Sfide      le sfide, le taje e le gufate
--   Scontrini  every piotta in and out
-- Top right: your piotte. And the window that closes a week (a vanilla dialog box) instead of lines in the chat.
local ADDON, ns = ...
local U, M, P, C, T, UI = ns.U, ns.M, ns.P, ns.C, ns.T, ns.UI
local H = UI.H
local TB = ns.Tombola

local GREY = "|cff9d9d9d"
local GOLD = "|cffffd100"
local page = "ricchi"
local sel = {} -- the member clicked in each question, before Punta
local function Short(m) return U.Short(m and m.name) end
-- errors and confirmations in the page, under the purse, never in the chat
local view
local sayToken
local function Say(ok, msg, good)
  if not (view and view.status) then return end
  if not ok then view.status:SetText(msg or "Nun se pò fà.")
  elseif good then view.status:SetText("|cff20ff20" .. good .. "|r")
  else view.status:SetText("") end
  -- it stays a while, then goes
  local token = {}
  sayToken = token
  if C_Timer then C_Timer.After(8, function() if sayToken == token and view.status then view.status:SetText("") end end) end
  -- right next to the piotte, never over the tabs
  local w = view.purse and view.purse.GetStringWidth and view.purse:GetStringWidth() or 60
  view.status:ClearAllPoints()
  view.status:SetPoint("RIGHT", view.coin, "LEFT", -(tonumber(w) or 60) - 18, 0)
end
local function Sound(kit, fallback)
  if not (PlaySound and ns.db and ns.db.opts.toastSound ~= false) then return end
  local id = (SOUNDKIT and SOUNDKIT[kit]) or fallback
  if id then pcall(PlaySound, id) end
end
local HL = "Interface\\Buttons\\UI-Listbox-Highlight2"
local SEL = "Interface\\FriendsFrame\\UI-FriendsFrame-HighlightBar-Blue"

local GREEN, RED = "|cff20ff20", "|cffff4040"
ns.Botteghino = ns.Botteghino or {}
ns.Botteghino.Say = Say
function ns.Botteghino.Page() return page end
-- the week closed: no window of its own any more, Er Bollettino tells it (with "La settimana tua")

----------------------------------------------------------------------
-- build
----------------------------------------------------------------------
local ROWS = 12
local function BuildTombola(v)
  local p = H.Box(v, 744, 424)
  p:SetPoint("TOPLEFT", 0, -28)
  v.tomb = p
  v.cardTitle = H.Text(p, "GameFontNormal", "", 300)
  v.cardTitle:SetPoint("TOPLEFT", 12, -12)
  v.cardSub = H.Text(p, "GameFontHighlight", "", 300, "RIGHT")
  v.cardSub:SetPoint("TOPRIGHT", p, "TOPLEFT", 484, -12)
  v.cells = {}
  for i = 1, 9 do
    local col, row = (i - 1) % 3, math.floor((i - 1) / 3)
    local c = H.Box(p, 154, 116)
    c:SetPoint("TOPLEFT", 10 + col * 158, -34 - row * 120)
    c.text = H.Text(c, "GameFontNormal", "", 130, "CENTER")
    c.text:SetPoint("TOP", 0, -24)
    c.prog = H.Text(c, "GameFontHighlightSmall", "", 130, "CENTER")
    c.prog:SetPoint("BOTTOM", 0, 16)
    c.check = c:CreateTexture(nil, "OVERLAY")
    c.check:SetTexture("Interface\\Buttons\\UI-CheckBox-Check")
    c.check:SetSize(24, 24)
    c.check:SetPoint("TOPRIGHT", -1, -1)
    -- the capo can swap a square that can't be done (two clicks: the second confirms)
    c.swap = H.Btn(c, "Cambia", 56, function(self)
      local now = GetTime and GetTime() or 0
      if not (self.armed and now - self.armed < 4) then
        self.armed = now
        self:SetText("Sicuro?")
        if C_Timer then C_Timer.After(4, function() self.armed = nil self:SetText("Cambia") end) end
        return
      end
      self.armed = nil
      self:SetText("Cambia")
      local ok, old, new = TB.Swap(i)
      if ok then Say(true, nil, "Casella cambiata: " .. new.t .. ".") else Say(false, old) end
    end, 16)
    c.swap:SetPoint("BOTTOM", 0, 8)
    v.cells[i] = c
  end
  -- under the card: how it pays, in one line
  v.pays = H.Text(p, "GameFontDisableSmall", "Casella = +1, terno = +2, tombola = +10", 470)
  v.pays:SetPoint("BOTTOMLEFT", 14, 8)
  -- right: how everybody is doing on this card
  local side = H.Box(p, 238, 400)
  side:SetPoint("TOPRIGHT", -8, -14)
  v.raceTitle = H.Text(side, "GameFontNormal", "A che stanno", 200)
  v.raceTitle:SetPoint("TOPLEFT", 12, -10)
  v.race = {}
  for i = 1, 20 do
    local y = -30 - (i - 1) * 17
    local r = {}
    r.name = H.Text(side, "GameFontHighlightSmall", "", 150)
    r.name:SetPoint("TOPLEFT", 14, y)
    if r.name.SetWordWrap then r.name:SetWordWrap(false) end
    r.val = H.Text(side, "GameFontHighlightSmall", "", 60, "RIGHT")
    r.val:SetPoint("TOPRIGHT", -14, y)
    v.race[i] = r
  end
end

local SCH_ROWS = 30 -- everyone in the list, with a scroll past what fits
local SCH_BOX, SCH_LIST = 182, 80 -- a question's box (two rows of them fill the page), its list (five names)
local function BuildSchedina(v)
  v.sch = CreateFrame("Frame", nil, v)
  v.sch:SetAllPoints()
  -- the week of the schedina, as a bar: green while you can play, grey while the week is played, the end is when
  -- it's paid. A notch where it closes, the spark where we are now, the days under it.
  local tl = H.Box(v.sch, 744, 54)
  tl:SetPoint("TOPLEFT", 0, -28)
  v.tlOpen = tl:CreateTexture(nil, "ARTWORK")
  v.tlOpen:SetTexture("Interface\\TargetingFrame\\UI-StatusBar")
  v.tlOpen:SetVertexColor(0.1, 0.6, 0.1)
  v.tlOpen:SetHeight(9)
  v.tlShut = tl:CreateTexture(nil, "ARTWORK")
  v.tlShut:SetTexture("Interface\\TargetingFrame\\UI-StatusBar")
  v.tlShut:SetVertexColor(0.4, 0.4, 0.4)
  v.tlShut:SetHeight(9)
  v.tlNow = tl:CreateTexture(nil, "OVERLAY")
  v.tlNow:SetTexture("Interface\\CastingBar\\UI-CastingBar-Spark")
  v.tlNow:SetBlendMode("ADD")
  v.tlNow:SetSize(20, 28)
  v.tlA = H.Text(tl, "GameFontHighlightSmall", "", 360)
  v.tlA:SetPoint("TOPLEFT", 14, -10)
  v.tlC = H.Text(tl, "GameFontHighlightSmall", "", 300, "RIGHT")
  v.tlC:SetPoint("TOPRIGHT", -14, -10)
  v.tlDays = {}
  for d = 1, 7 do
    local t = H.Text(tl, "GameFontDisableSmall", "", 90, "CENTER")
    v.tlDays[d] = t
  end
  v.tlBox = tl
  v.q = {}
  -- six questions, three over three: each box its list of five (a scroll for the rest), your giocata, Posta and Punta
  for i, q in ipairs(TB.QUESTIONS) do
    local box = H.Box(v.sch, 244, SCH_BOX)
    box:SetPoint("TOPLEFT", ((i - 1) % 3) * 250, -84 - math.floor((i - 1) / 3) * (SCH_BOX + 4))
    local r = { key = q.key, box = box, i = i }
    r.title = H.Text(box, "GameFontNormal", "", 166)
    r.title:SetPoint("TOPLEFT", 12, -9)
    if r.title.SetWordWrap then r.title:SetWordWrap(false) end
    -- the capo can change a question nobody played yet (two clicks: the second confirms)
    r.swap = H.Btn(box, "Cambia", 56, function(self)
      local now = GetTime and GetTime() or 0
      if not (self.armed and now - self.armed < 4) then
        self.armed = now
        self:SetText("Sicuro?")
        if C_Timer then C_Timer.After(4, function() self.armed = nil self:SetText("Cambia") end) end
        return
      end
      self.armed = nil
      self:SetText("Cambia")
      local ok, x = TB.SwapQuestion(q.key)
      r.Err(ok and ("|cff20ff20Domanda cambiata: " .. x.text .. "|r") or (x or "Nun se pò."))
      UI.Refresh()
    end, 16)
    r.swap:SetPoint("TOPRIGHT", -8, -6)
    r.status = H.Text(box, "GameFontDisableSmall", "", 56, "RIGHT")
    r.status:SetPoint("TOPRIGHT", -12, -11)
    local hName = H.Text(box, "GameFontDisableSmall", "Chi", 100) hName:SetPoint("TOPLEFT", 14, -25)
    local hSt = H.Text(box, "GameFontDisableSmall", "Piotte", 60, "RIGHT") hSt:SetPoint("TOPRIGHT", box, "TOPLEFT", 172, -25)
    local hHit = CreateFrame("Frame", nil, box) hHit:SetSize(60, 14) hHit:SetPoint("TOPRIGHT", box, "TOPLEFT", 172, -23) hHit:EnableMouse(true)
    hHit:SetScript("OnEnter", function(self) H.Tip(self, { "Piotte", "Quante piotte ha puntato er patto su de lui (in tutto, de tutti)." }) end)
    hHit:SetScript("OnLeave", H.HideTip)
    -- the list scrolls when the patto is big
    local scroll = CreateFrame("ScrollFrame", "ErPattoSchedina" .. i, box, "UIPanelScrollFrameTemplate")
    if H.VanillaScroll then H.VanillaScroll(scroll) end
    scroll:SetPoint("TOPLEFT", 8, -36)
    scroll:SetPoint("TOPRIGHT", -28, -36)
    scroll:SetHeight(SCH_LIST)
    local body = CreateFrame("Frame", nil, scroll)
    body:SetSize(208, 10)
    scroll:SetScrollChild(body)
    r.scroll, r.body = scroll, body
    local hQ = H.Text(box, "GameFontDisableSmall", "Quota", 50, "RIGHT") hQ:SetPoint("TOPRIGHT", -14, -25)
    r.rows = {}
    for k = 1, SCH_ROWS do
      local b = CreateFrame("Button", nil, body)
      b:SetSize(208, 16)
      b:SetPoint("TOPLEFT", 2, -(k - 1) * 16)
      b:SetHighlightTexture(HL, "ADD")
      b.selTex = b:CreateTexture(nil, "BACKGROUND")
      b.selTex:SetAllPoints()
      b.selTex:SetTexture(SEL)
      b.selTex:SetBlendMode("ADD")
      b.mine = b:CreateTexture(nil, "OVERLAY")
      b.mine:SetTexture("Interface\\Buttons\\UI-CheckBox-Check")
      b.mine:SetSize(16, 16)
      b.mine:SetPoint("RIGHT", b, "RIGHT", -46, 0)
      b.name = H.Text(b, "GameFontHighlightSmall", "", 100)
      b.name:SetPoint("LEFT", 6, 0)
      if b.name.SetWordWrap then b.name:SetWordWrap(false) end
      b.staked = H.Text(b, "GameFontHighlightSmall", "", 50, "RIGHT")
      b.staked:SetPoint("RIGHT", b, "LEFT", 150, 0)
      b.quota = H.Text(b, "GameFontHighlightSmall", "", 50, "RIGHT")
      b.quota:SetPoint("RIGHT", -4, 0)
      b:SetScript("OnClick", function(self)
        if not self.guid or not TB.CanVote() then return end
        if TB.Mine(self.guid) then r.Err("Su te stesso (o su 'n alt tuo) nun se gioca.") UI.Refresh() return end
        sel[q.key] = self.guid
        Sound("IG_MAINMENU_OPTION_CHECKBOX_ON", 856)
        UI.Refresh()
      end)
      r.rows[k] = b
    end
    -- your bet, and under it what it pays (or what the last click did, for a few seconds)
    r.mineLine = H.Text(box, "GameFontHighlightSmall", "", 224)
    r.mineLine:SetPoint("TOPLEFT", 12, -119)
    if r.mineLine.SetWordWrap then r.mineLine:SetWordWrap(false) end
    r.winLine = H.Text(box, "GameFontNormalSmall", "", 224)
    r.winLine:SetPoint("TOPLEFT", 12, -132)
    r.err = H.Text(box, "GameFontRedSmall", "", 224)
    r.err:SetPoint("TOPLEFT", 12, -132)
    if r.err.SetWordWrap then r.err:SetWordWrap(false) end
    function r.Err(text)
      r.err:SetText(text or "")
      r.winLine:SetShown(not text or text == "")
      local token = {}
      r.errToken = token
      if C_Timer then C_Timer.After(8, function()
        if r.errToken == token then r.err:SetText("") r.winLine:Show() end
      end) end
    end
    local function Place()
      local guid = sel[q.key]
      local ok, msg = TB.Bet(q.key, guid, r.stake:GetText())
      r.stake:ClearFocus()
      if ok then
        sel[q.key] = nil
        Sound("LOOT_WINDOW_COIN_SOUND", 120)
        r.flash = (GetTime and GetTime() or 0) + 3
        r.Err("|cff20ff20Giocata! Mo' nun se cambia più.|r")
      else r.Err(msg or "Nun se pò fà.") end
      UI.Refresh()
    end
    r.stakeLabel = H.Text(box, "GameFontNormalSmall", "Posta", 40)
    r.stakeLabel:SetPoint("BOTTOMLEFT", 14, 16)
    r.stake = H.Input(box, 50, 5, Place)
    if r.stake.SetNumeric then r.stake:SetNumeric(true) end
    r.stake:SetPoint("BOTTOMLEFT", 58, 12)
    r.stake:SetScript("OnTextChanged", function() if r.preview then r.preview() end end)
    r.place = H.Btn(box, "Punta", 90, Place, 22)
    r.place:SetPoint("BOTTOMRIGHT", -12, 10)
    v.q[i] = r
  end
end

-- Li compari: everybody, richest first, with what each has done with his piotte; click one and on the right
-- everything you can do to him with yours (sfottò, faccione, gufata, taja, sfida) and what's going on with him
local selGuid -- the one clicked (nil: the first that isn't me)
local ACTIONS = {
  { key = "sfotti", label = "Sfotti", cost = function() return TB.Piotte(TB.SFOTTO) end,
    tip = { "Sfotti", "'Na frase su li numeri sua, scritta grossa sur su' schermo." }, go = function(g) ns.Sfide.OpenSfotti(g) end },
  { key = "faccione", label = "Er faccione", cost = function() return TB.FACCIONE[1].p .. "-" .. TB.FACCIONE[#TB.FACCIONE].p .. " piotte" end,
    tip = { "Er faccione", "'Na faccia der patto je copre lo schermo pe' 10, 15 o 20 secondi, co' la musica. Vede solo le barre sue." },
    go = function(g) ns.Sfide.OpenFaccione(g) end },
  { key = "gufa", label = "Gufata", cost = function() return "la posta tua" end,
    tip = { "Gufata", "Je gufi la morte pe' 5 minuti: si more vinci mezza posta in più, si campa la posta è sua." },
    go = function(g) ns.Sfide.OpenGufa(g) end },
  { key = "taja", label = "Taja", cost = function() return "la posta tua" end,
    tip = { "Taja", "Piotte su la testa sua: chi lo batte a duello pe' primo se le pija." }, go = function(g) ns.Sfide.OpenTaja(g) end },
  { key = "sfida", label = "Sfida", cost = function() return "la posta tua" end,
    tip = { "Sfida", "Chi fa de più (quest, sordi, pesci...) o chi arriva prima ar livello, fino a fine settimana: er vincitore se pija tutto." },
    go = function(g) ns.Sfide.Prefill(g) end },
}
local function BuildRicchi(v)
  local p = CreateFrame("Frame", nil, v)
  p:SetAllPoints()
  v.ricchi = p
  -- the list
  local l = H.Box(p, 470, 424)
  l:SetPoint("TOPLEFT", 0, -28)
  local cols = { { "", 24, 10, "RIGHT" }, { "Chi", 130, 40, "LEFT" }, { "Liv", 30, 170, "RIGHT" }, { "Piotte", 64, 206, "RIGHT" },
    { "Tombola", 54, 276, "RIGHT" }, { "Schedine", 58, 336, "RIGHT" }, { "Resa", 50, 404, "RIGHT" } }
  for _, c in ipairs(cols) do
    local t = H.Text(l, "GameFontDisableSmall", c[1], c[2], c[4])
    t:SetPoint("TOPLEFT", c[3], -12)
    if c[1] == "Resa" or c[1] == "Schedine" or c[1] == "Tombola" then
      local hit = CreateFrame("Frame", nil, l)
      hit:SetSize(c[2], 14) hit:SetPoint("TOPLEFT", c[3], -10) hit:EnableMouse(true)
      hit:SetScript("OnEnter", function(self)
        if c[1] == "Resa" then
          H.Tip(self, { "Resa de le schedine", "Quanto t'hanno reso: (vinto - giocato) / giocato. Vince de più chi azzecca dove nessuno punta: 'na quota arta vale tanto, la vittoria scontata poco." })
        elseif c[1] == "Tombola" then H.Tip(self, { "Tombola", "Caselle fatte 'sta settimana." })
        else H.Tip(self, { "Schedine", "Domande azzeccate su quelle giocate." }) end
      end)
      hit:SetScript("OnLeave", H.HideTip)
    end
  end
  v.rich = {}
  for i = 1, 20 do
    local y = -28 - (i - 1) * 19
    local r = CreateFrame("Button", nil, l)
    r:SetSize(450, 18)
    r:SetPoint("TOPLEFT", 10, y)
    r:SetHighlightTexture(HL, "ADD")
    r.selTex = r:CreateTexture(nil, "BACKGROUND")
    r.selTex:SetAllPoints()
    r.selTex:SetTexture(SEL)
    r.selTex:SetBlendMode("ADD")
    r.pos = H.Text(r, "GameFontHighlightSmall", "", 24, "RIGHT") r.pos:SetPoint("LEFT", 0, 0)
    r.name = H.Text(r, "GameFontHighlightSmall", "", 130) r.name:SetPoint("LEFT", 30, 0)
    if r.name.SetWordWrap then r.name:SetWordWrap(false) end
    r.lv = H.Text(r, "GameFontHighlightSmall", "", 30, "RIGHT") r.lv:SetPoint("LEFT", 160, 0)
    r.money = H.Text(r, "GameFontHighlightSmall", "", 64, "RIGHT") r.money:SetPoint("LEFT", 196, 0)
    r.tomb = H.Text(r, "GameFontHighlightSmall", "", 54, "RIGHT") r.tomb:SetPoint("LEFT", 266, 0)
    r.sch = H.Text(r, "GameFontHighlightSmall", "", 58, "RIGHT") r.sch:SetPoint("LEFT", 326, 0)
    r.roi = H.Text(r, "GameFontHighlightSmall", "", 50, "RIGHT") r.roi:SetPoint("LEFT", 394, 0)
    r:SetScript("OnClick", function(self)
      if not self.guid or self.guid == ns.recordGuid then return end
      selGuid = self.guid
      Sound("IG_MAINMENU_OPTION_CHECKBOX_ON", 856)
      UI.Refresh()
    end)
    v.rich[i] = r
  end
  -- what to do to the one clicked
  local a = H.Box(p, 268, 424)
  a:SetPoint("TOPLEFT", 476, -28)
  v.who = H.Text(a, "GameFontNormal", "", 240)
  v.who:SetPoint("TOPLEFT", 14, -12)
  v.whoLines = {}
  for i = 1, 3 do
    local t = H.Text(a, "GameFontHighlightSmall", "", 240)
    t:SetPoint("TOPLEFT", 14, -32 - (i - 1) * 15)
    if t.SetWordWrap then t:SetWordWrap(false) end
    v.whoLines[i] = t
  end
  local th = H.Text(a, "GameFontNormal", "Che je fai?", 200) th:SetPoint("TOPLEFT", 14, -86)
  v.acts = {}
  for i, x in ipairs(ACTIONS) do
    local y = -108 - (i - 1) * 30
    local b = H.Btn(a, x.label, 120, function() if selGuid then x.go(selGuid) end end, 22)
    b:SetPoint("TOPLEFT", 14, y)
    b:HookScript("OnEnter", function(self) H.Tip(self, x.tip) end)
    b:HookScript("OnLeave", H.HideTip)
    b.cost = H.Text(a, "GameFontHighlightSmall", x.cost(), 110, "RIGHT")
    b.cost:SetPoint("TOPRIGHT", -14, y - 5)
    v.acts[i] = b
  end
  -- what's going on with him: taje, gufate, sfide, and the duels between you
  local oh = H.Text(a, "GameFontNormal", "Co' lui", 200) oh:SetPoint("TOPLEFT", 14, -268)
  -- one under the other; a long one goes on two lines instead of being cut
  v.onHim = {}
  for i = 1, 8 do
    local t = H.Text(a, "GameFontHighlightSmall", "", 240)
    if i == 1 then t:SetPoint("TOPLEFT", 14, -288) else t:SetPoint("TOPLEFT", v.onHim[i - 1], "BOTTOMLEFT", 0, -3) end
    if t.SetWordWrap then t:SetWordWrap(true) end
    v.onHim[i] = t
  end
end

-- Li scontrini: every piotta in and out of a member (me by default), newest first
local CONTI_ROWS = 19
local contiOf -- the guid shown (nil: me)
local function BuildConti(v)
  local p = H.Box(v, 744, 424)
  p:SetPoint("TOPLEFT", 0, -28)
  v.conti = p
  local l = H.Text(p, "GameFontNormalSmall", "De chi", 50) l:SetPoint("TOPLEFT", 14, -16)
  v.contiWho = H.Dropdown(p, 170, function(self)
    local items = { { ns.recordGuid, "Tu" } }
    local list = {}
    for _, m in ipairs(UI.Members()) do if m.guid ~= ns.recordGuid then list[#list + 1] = m end end
    table.sort(list, function(a, b) return tostring(a.name) < tostring(b.name) end)
    for _, m in ipairs(list) do items[#items + 1] = { m.guid, H.Colored(m, true) } end
    ns.Sfide.Choose(self, items, function(g) contiOf = (g ~= ns.recordGuid) and g or nil end)
  end)
  v.contiWho:SetPoint("TOPLEFT", 64, -10)
  v.contiSum = H.Text(p, "GameFontHighlight", "", 420, "RIGHT")
  v.contiSum:SetPoint("TOPRIGHT", -16, -16)
  local cols = { { "Quanno", 14, 90, "LEFT" }, { "Che", 110, 360, "LEFT" }, { "Messe", 480, 70, "RIGHT" }, { "Prese", 560, 80, "RIGHT" }, { "Netto", 650, 80, "RIGHT" } }
  for _, c in ipairs(cols) do
    local t = H.Text(p, "GameFontDisableSmall", c[1], c[3], c[4]) t:SetPoint("TOPLEFT", c[2], -46)
  end
  v.contiRows = {}
  for i = 1, CONTI_ROWS do
    local y = -62 - (i - 1) * 17
    local r = {}
    for k, c in ipairs(cols) do
      local t = H.Text(p, "GameFontHighlightSmall", "", c[3], c[4]) t:SetPoint("TOPLEFT", c[2], y)
      if t.SetWordWrap then t:SetWordWrap(false) end
      r[k] = t
    end
    v.contiRows[i] = r
  end
  v.contiMore = H.Text(p, "GameFontDisableSmall", "", 500) v.contiMore:SetPoint("BOTTOMLEFT", 14, 12)
  -- passà le piotte to the friend shown (two clicks: the second confirms)
  v.passMsg = H.Text(p, "GameFontHighlightSmall", "", 440)
  v.passMsg:SetPoint("BOTTOMLEFT", 14, 30)
  if v.passMsg.SetWordWrap then v.passMsg:SetWordWrap(false) end
  local function Say(text) v.passMsg:SetText(text) v.passUntil = (GetTime and GetTime() or 0) + 8 end
  local function Pass(self)
    local now = GetTime and GetTime() or 0
    local n = tonumber(v.passIn:GetText())
    v.passIn:ClearFocus()
    if not (self.armed and now - self.armed < 4) then
      if not n or n < 1 then Say(RED .. "Quante piotte?|r") return end
      self.armed = now
      self:SetText("Sicuro?")
      if C_Timer then C_Timer.After(4, function() self.armed = nil self:SetText("Passa") end) end
      return
    end
    self.armed = nil
    self:SetText("Passa")
    local ok, x = TB.Pass(contiOf, n)
    if ok then
      v.passIn:SetText("")
      Sound("LOOT_WINDOW_COIN_SOUND", 120)
      Say(GREEN .. "Passate " .. TB.Piotte(x) .. " a " .. TB.Who(contiOf) .. ".|r")
    else Say(RED .. (x or "Nun se pò.") .. "|r") end
    UI.Refresh()
  end
  v.passBtn = H.Btn(p, "Passa", 80, Pass, 22)
  v.passBtn:SetPoint("BOTTOMRIGHT", -12, 8)
  v.passWord = H.Text(p, "GameFontNormalSmall", "piotte", 40)
  v.passWord:SetPoint("RIGHT", v.passBtn, "LEFT", -6, 0)
  v.passIn = H.Input(p, 40, 2, function() Pass(v.passBtn) end)
  if v.passIn.SetNumeric then v.passIn:SetNumeric(true) end
  v.passIn:SetPoint("RIGHT", v.passWord, "LEFT", -6, 0)
  v.passLabel = H.Text(p, "GameFontNormalSmall", "Passaje", 52, "RIGHT")
  v.passLabel:SetPoint("RIGHT", v.passIn, "LEFT", -10, 0)
end

local function RefreshConti(v, list, byGuid)
  local m = contiOf and byGuid[contiOf]
  if contiOf and not m then contiOf = nil end
  v.contiWho:SetText(m and U.Short(m.name) or "Tu")
  local lines = TB.LedgerOf(m or ns.MyRecord())
  local put, took = 0, 0
  for _, x in ipairs(lines) do put = put + (x.s or 0) took = took + (x.g or 0) end
  v.contiSum:SetText("Messe " .. put .. "   Prese " .. took .. "   " .. (m and "C'ha " or "Mo' c'hai ") .. TB.Money(m and TB.TotalOf(m) or TB.Balance()))
  for i, r in ipairs(v.contiRows) do
    local x = lines[i]
    if x then
      r[1]:SetText((x.k == "gp" or x.k == "qt" or x.k == "cu") and "" or U.Day(x.at or 0))
      r[2]:SetText(TB.LedgerText(x))
      r[3]:SetText((x.s and x.s > 0) and tostring(x.s) or (GREY .. "-|r"))
      r[4]:SetText(x.g == nil and (GREY .. "in ballo|r") or tostring(x.g))
      local net = (x.g or 0) - (x.s or 0)
      r[5]:SetText(x.g == nil and (GREY .. "-|r") or (net > 0 and (GREEN .. "+" .. net .. "|r") or (net < 0 and (RED .. net .. "|r") or (GREY .. "0|r"))))
    else
      for _, t in ipairs(r) do t:SetText("") end
    end
  end
  v.contiMore:SetText(#lines > CONTI_ROWS and (GREY .. "E antre " .. (#lines - CONTI_ROWS) .. " righe più vecchie.|r") or
    (m and #lines == 0 and (GREY .. "Ancora gnente: le righe arriveno co' l'urtima versione de l'addon.|r") or ""))
  -- passing: only to a friend (not to one of my characters); why not, in grey, until a click says something
  local friend = m and not TB.Mine(m.guid)
  for _, w in ipairs({ v.passBtn, v.passIn, v.passWord, v.passLabel }) do w:SetShown(friend and true or false) end
  local can, why = false, nil
  if friend then can, why = TB.CanPass(m.guid) end
  v.passBtn:SetEnabled(can and true or false)
  if not ((v.passUntil or 0) > (GetTime and GetTime() or 0)) then
    v.passMsg:SetText(friend and not can and why and (GREY .. why .. "|r") or "")
  end
end

local function Build()
  local v = H.NewView("botteghino")
  v.tabRich = H.TopTab(v, "Li compari", function() page = "ricchi" end)
  v.tabRich:SetPoint("TOPLEFT", 0, 0)
  v.tabTomb = H.TopTab(v, "Tombola", function() page = "tombola" end)
  v.tabTomb:SetPoint("LEFT", v.tabRich, "RIGHT", 2, 0)
  v.tabSch = H.TopTab(v, "Schedina", function() page = "schedina" end)
  v.tabSch:SetPoint("LEFT", v.tabTomb, "RIGHT", 2, 0)
  v.tabSfide = H.TopTab(v, "Sfide", function() page = "sfide" end)
  v.tabSfide:SetPoint("LEFT", v.tabSch, "RIGHT", 2, 0)
  v.tabConti = H.TopTab(v, "Scontrini", function() page = "conti" end)
  v.tabConti:SetPoint("LEFT", v.tabSfide, "RIGHT", 2, 0)
  -- my piotte, top right
  local purse = CreateFrame("Frame", nil, v)
  purse:SetSize(200, 24)
  purse:SetPoint("TOPRIGHT", -4, 0)
  v.coin = purse:CreateTexture(nil, "ARTWORK")
  v.coin:SetTexture(TB.ICON)
  v.coin:SetSize(20, 20)
  v.coin:SetPoint("RIGHT", 0, 0)
  v.purse = H.Text(purse, "GameFontHighlight", "", 170, "RIGHT")
  v.purse:SetPoint("RIGHT", v.coin, "LEFT", -6, 0)
  v.status = H.Text(v, "GameFontRedSmall", "", 290, "RIGHT")
  if v.status.SetWordWrap then v.status:SetWordWrap(false) end
  v.status:SetPoint("RIGHT", purse, "LEFT", -10, 0)
  view = v
  BuildTombola(v)
  BuildSchedina(v)
  BuildRicchi(v)
  ns.Sfide.BuildPage(v)
  BuildConti(v)
end

----------------------------------------------------------------------
-- refresh
----------------------------------------------------------------------
local function RefreshTombola(v, wk, me, list, testing)
  local card = TB.Card(wk)
  if not card then
    v.cardTitle:SetText("La Tombola")
    local start = ns.state and ns.state.settings and ns.state.settings.start
    v.cardSub:SetText(GREY .. "Parte co' er patto" .. (start and (", " .. U.When(start)) or "") .. "|r")
    for _, c in ipairs(v.cells) do c:Hide() end
  else
    local sc = TB.Score(me, wk) or { done = {}, cells = 0, lines = 0, points = 0 }
    v.cardTitle:SetText("Settimana " .. wk .. (testing and " |cffff8000(prova)|r" or ""))
    v.cardSub:SetText((sc.full and (GOLD .. "TOMBOLA!|r  ") or "") .. GOLD .. "+" .. TB.Piotte(sc.points) .. "|r")
    local w = TB.Weekly(me, wk)
    for i, c in ipairs(v.cells) do
      local sq = card[i]
      local done, cur, target = TB.Progress(sq, w)
      c.text:SetText(sq.t)
      c.prog:SetText(done and "|cff20ff20Fatto|r" or TB.ProgressText(sq, cur, target))
      c.check:SetShown(done)
      local swap = TB.CanSwap() and true or false
      c.swap:SetShown(swap)
      c.prog:ClearAllPoints()
      c.prog:SetPoint("BOTTOM", 0, swap and 28 or 16)
      c:Show()
    end
  end
  -- everybody on the card
  local order = {}
  for _, m in ipairs(list) do
    local sc = card and TB.Score(m, wk)
    order[#order + 1] = { m = m, cells = sc and sc.cells or 0, pts = sc and sc.points or 0 }
  end
  table.sort(order, function(a, b) if a.pts ~= b.pts then return a.pts > b.pts end return tostring(a.m.name) < tostring(b.m.name) end)
  for i, r in ipairs(v.race) do
    local o = order[i]
    if o and card then
      r.name:SetText(H.Colored(o.m) .. (o.m.guid == ns.recordGuid and (" " .. GOLD .. "(tu)|r") or ""))
      r.val:SetText(o.cells .. "/9")
    else r.name:SetText("") r.val:SetText("") end
  end
end

local RefreshQuestion
local function RefreshSchedina(v, wk, me, list, testing, byGuid)
  local can = TB.CanVote()
  local mine = TB.VotesOf(me, wk) or {}
  local closes = wk and wk >= 1 and not testing and TB.Closes(wk)
  local qs = TB.Questions(wk)
  -- the timeline: green while open, grey while it's played, the spark where we are, the days under it
  if wk and wk >= 1 and ns.state and P.HasSettings(ns.state) then
    local start = TB.WeekStart(wk)
    local close, pay = TB.Closes(wk), start + M.WEEK
    local W = 716
    local function X(t) return math.floor(W * math.max(0, math.min(1, (t - start) / (pay - start))) + 0.5) end
    local cx, nx = X(close), X(U.Now())
    v.tlOpen:ClearAllPoints() v.tlOpen:SetPoint("TOPLEFT", v.tlBox, "TOPLEFT", 14, -26) v.tlOpen:SetWidth(math.max(1, cx))
    v.tlShut:ClearAllPoints() v.tlShut:SetPoint("TOPLEFT", v.tlBox, "TOPLEFT", 14 + cx, -26) v.tlShut:SetWidth(math.max(1, W - cx))
    v.tlNow:ClearAllPoints() v.tlNow:SetPoint("CENTER", v.tlBox, "TOPLEFT", 14 + nx, -30)
    local open = U.Now() < close
    v.tlA:SetText(open and ("|cff20ff20Se pò puntà:|r fino a " .. U.When(close - 60)) or (GREY .. "Giocate chiuse: mo' se gioca la settimana|r"))
    v.tlC:SetText("|cffffd100Se paga|r " .. U.When(pay))
    -- the days: today in white, the rest grey
    local today = math.floor((U.Now() - start) / 86400) + 1
    for d, t in ipairs(v.tlDays) do
      local at = start + (d - 1) * 86400
      local p = U.RomeParts(at)
      local name = ({ "dom", "lun", "mar", "mer", "gio", "ven", "sab" })[(p.wday or 0) + 1]
      t:ClearAllPoints()
      t:SetPoint("TOP", v.tlBox, "TOPLEFT", 14 + math.floor(W * (d - 0.5) / 7), -36)
      t:SetText((d == today and "|cffffffff" or "") .. name .. (d == today and " (oggi)|r" or ""))
    end
  end
  for _, r in ipairs(v.q) do
    -- an old week had three questions: the second row isn't there
    r.box:SetShown(qs[r.i] ~= nil)
    if qs[r.i] then RefreshQuestion(v, r, qs[r.i], wk, me, list, testing, byGuid, can, mine) end
  end
end
RefreshQuestion = function(v, r, question, wk, me, list, testing, byGuid, can, mine)
  r.title:SetText(question.text)
  local swap = ns.CanAdmin and ns.CanAdmin() and can and true or false
  r.swap:SetShown(swap)
  local status
  -- the dates are in the timeline above; the capo's Cambia sits where the status goes
  if swap then status = ""
  elseif testing then status = "|cffff8000prova|r"
  elseif can then status = ""
  else status = GREY .. "chiusa|r" end
  r.status:SetText(status)
  r.winLine:SetShown((r.err:GetText() or "") == "")
  local odds = TB.Odds(wk or 0, list, r.key)
  local placed = mine[r.key] and (mine["s" .. r.key] or 0) > 0 and mine[r.key] or nil
  local picked = sel[r.key] or placed
  -- favourites first; my pick and the clicked one always in the list
  local order = {}
  for _, m in ipairs(list) do order[#order + 1] = m end
  table.sort(order, function(a, b)
    local x, y = odds[a.guid].q, odds[b.guid].q
    if x ~= y then return x < y end
    return tostring(a.name) < tostring(b.name)
  end)
  r.body:SetHeight(math.max(10, math.min(#order, SCH_ROWS) * 16))
  if UI.FitScroll then UI.FitScroll(r.scroll, math.min(#order, SCH_ROWS) * 16, SCH_LIST) end
  for k, b in ipairs(r.rows) do
    local m = order[k]
    if m then
      local o = odds[m.guid]
      b.guid = m.guid
      b.name:SetText(H.Colored(m) .. (TB.Mine(m.guid) and (GREY .. " (tu)|r") or ""))
      b.staked:SetText(o.staked > 0 and (o.staked .. "") or (GREY .. "-|r"))
      b.quota:SetText(GOLD .. TB.Quota(o.q) .. "|r")
      b.selTex:SetShown(m.guid == picked)
      b.mine:SetShown(m.guid == placed)
      b:SetEnabled(can and true or false)
      b:Show()
    else
      b.guid = nil
      b:Hide()
    end
  end
  -- what I played, and what it pays
  local stake = mine["s" .. r.key] or 0
  local flash = r.flash and GetTime and GetTime() < r.flash
  if placed then
    local x10 = mine["q" .. r.key] or (odds[placed] and odds[placed].q) or 10
    r.mineLine:SetText((flash and "|cff20ff20Giocata!|r  " or "") .. stake .. " su " .. Short(byGuid[placed]) .. " a " .. TB.Quota(x10))
    r.winLine:SetText("Si vince: " .. GOLD .. TB.Piotte(math.floor(stake * x10 / 10)) .. "|r")
  else
    r.mineLine:SetText(GREY .. "Nun hai giocato|r")
    r.winLine:SetText("")
  end
  -- the clicked one, not played yet: what the stake would pay
  r.preview = function()
    local g = sel[r.key]
    if not g then return end
    local n = tonumber(r.stake:GetText()) or 0
    local q = odds[g] and odds[g].q or 10
    r.mineLine:SetText("Su " .. Short(byGuid[g]) .. " a " .. TB.Quota(q))
    r.winLine:SetText(n > 0 and ("Si vince: " .. GOLD .. TB.Piotte(math.floor(n * q / 10)) .. "|r") or (GREY .. "Scrivi la posta|r"))
  end
  if sel[r.key] then r.preview() end
  if not r.stake:HasFocus() then r.stake:SetText(stake > 0 and tostring(stake) or "") end
  -- open while the schedina is: Punta without a name says what's missing
  local open = can and true or false
  if r.stake.SetEnabled then r.stake:SetEnabled(open) end
  r.place:SetEnabled(open)
  r.place:SetText(placed and "Giocata" or "Punta")
  if placed and r.stake.SetEnabled then r.stake:SetEnabled(false) end
end

-- what's going on with guid (taje and gufate on him, his sfide, the gogna), said from his side: one line each
local function OnHim(guid, byGuid)
  local out = {}
  local S = ns.Sfide
  if not S then return out end
  local all = S.Members()
  local function Who(g) return g == ns.recordGuid and "te" or Short(all[g]) end
  for _, t in ipairs(S.Taje()) do
    if t.on == guid and S.TajaState(t, all) == "aperta" then out[#out + 1] = "Taja de " .. Who(t.by) .. ": " .. TB.Piotte(t.s) end
  end
  for _, g in ipairs(S.Gufate()) do
    if g.on == guid and S.GufaState(g, all) == "aperta" then out[#out + 1] = "Gufata de " .. Who(g.by) .. ": " .. TB.Piotte(g.s) end
  end
  for _, c in ipairs(S.All()) do
    local st = S.State(c, all)
    if (c.from == guid or c.to == guid) and (st == "aspetta" or st == "incorso") then
      local other = c.from == guid and c.to or c.from
      out[#out + 1] = "Sfida co' " .. Who(other) .. ": " .. TB.Piotte(c.s) .. (st == "aspetta" and (GREY .. " (aspetta)|r") or "")
    end
  end
  local g = S.AtGogna(guid)
  if g then out[#out + 1] = RED .. "Sta a la gogna|r" end
  return out
end

local function RefreshRicchi(v, wk, list)
  local order = {}
  for _, m in ipairs(list) do order[#order + 1] = m end
  table.sort(order, function(a, b)
    local x, y = TB.TotalOf(a), TB.TotalOf(b)
    if x ~= y then return x > y end
    return tostring(a.name) < tostring(b.name)
  end)
  local byGuid = {}
  for _, m in ipairs(order) do byGuid[m.guid] = m end
  -- the one clicked, or the first that isn't me
  if not (selGuid and byGuid[selGuid]) or selGuid == ns.recordGuid then
    selGuid = nil
    for _, m in ipairs(order) do if m.guid ~= ns.recordGuid then selGuid = m.guid break end end
  end
  local myPos
  for i, m in ipairs(order) do if m.guid == ns.recordGuid then myPos = i end end
  for i, r in ipairs(v.rich) do
    local m = order[i]
    if i == #v.rich and myPos and myPos > #v.rich then m = order[myPos] end
    if m then
      local pos = (m.guid == ns.recordGuid and myPos) or i
      local sc = TB.Card(wk) and TB.Score(m, wk)
      local won, played, roi = TB.SchedineOf(m)
      r.guid = m.guid
      r.pos:SetText(pos .. "º")
      r.name:SetText(H.Colored(m) .. ((m.guid == ns.recordGuid) and (" " .. GOLD .. "(tu)|r") or ""))
      r.lv:SetText(tostring(m.lv or "?"))
      r.money:SetText(TB.TotalOf(m) .. " " .. TB.Coin(12))
      r.tomb:SetText(sc and (sc.cells .. "/9") or (GREY .. "-|r"))
      r.sch:SetText(played > 0 and (won .. "/" .. played) or (GREY .. "-|r"))
      r.roi:SetText(roi and ((roi > 0 and "|cff20ff20+" or roi < 0 and "|cffff4040" or GREY) .. roi .. "%|r") or (GREY .. "-|r"))
      r.selTex:SetShown(m.guid == selGuid)
      r:Show()
    else
      r.guid = nil
      r:Hide()
    end
  end
  -- the right side
  local m = selGuid and byGuid[selGuid]
  if not m then
    v.who:SetText(GREY .. "Nessun compare ancora.|r")
    for _, t in ipairs(v.whoLines) do t:SetText("") end
    for _, b in ipairs(v.acts) do b:Disable() end
    for _, t in ipairs(v.onHim) do t:SetText("") end
    return
  end
  v.who:SetText(H.Colored(m))
  local t = m.stats and m.stats.t or {}
  local me = ns.MyRecord and ns.MyRecord()
  local h = me and me.h2h and me.h2h[m.name]
  local wl = {}
  wl[1] = "Livello " .. tostring(m.lv or "?") .. ", " .. TB.Piotte(TB.TotalOf(m))
  wl[2] = "Duelli " .. (t.dw or 0) .. "-" .. (t.dl or 0) .. (h and ((h.w or 0) + (h.l or 0) > 0) and (", co' te " .. (h.w or 0) .. "-" .. (h.l or 0)) or "")
  wl[3] = m.il and ("Item level " .. m.il) or ""
  for i, x in ipairs(v.whoLines) do x:SetText(wl[i] or "") end
  local can = not ns.alt and m.guid ~= ns.recordGuid
  for i, b in ipairs(v.acts) do
    if can then b:Enable() else b:Disable() end
    b.cost:SetText(ACTIONS[i].cost())
  end
  local lines = OnHim(m.guid, byGuid)
  if #lines == 0 then lines[1] = GREY .. "Gnente in ballo.|r" end
  for i, x in ipairs(v.onHim) do x:SetText(lines[i] or "") x:SetShown(lines[i] ~= nil) end
end

local function Refresh(v)
  local wk = TB.Week()
  local me = ns.MyRecord()
  local list = UI.Members()
  local testing = TB.Testing()
  local byGuid = {}
  for _, m in ipairs(list) do byGuid[m.guid] = m end
  v.purse:SetText(TB.Piotte(TB.Balance()))
  v.tabTomb:SetSelected(page == "tombola")
  v.tabSch:SetSelected(page == "schedina")
  v.tabRich:SetSelected(page == "ricchi")
  v.tabSfide:SetSelected(page == "sfide")
  v.tabConti:SetSelected(page == "conti")
  v.conti:SetShown(page == "conti")
  v.tomb:SetShown(page == "tombola")
  v.sch:SetShown(page == "schedina")
  v.ricchi:SetShown(page == "ricchi")
  v.sfide:SetShown(page == "sfide")
  if page == "tombola" then RefreshTombola(v, wk, me, list, testing)
  elseif page == "schedina" then RefreshSchedina(v, wk, me, list, testing, byGuid)
  elseif page == "sfide" then ns.Sfide.RefreshPage(v)
  elseif page == "conti" then RefreshConti(v, list, byGuid)
  else RefreshRicchi(v, wk, list) end
end

UI.AddView("botteghino", "Botteghino", Build, Refresh, false)

-- open the Botteghino on a page ("tombola", "schedina", "ricchi", "sfide")
function ns.Botteghino.Show(which)
  page = which or page
  UI.Show("botteghino")
end
