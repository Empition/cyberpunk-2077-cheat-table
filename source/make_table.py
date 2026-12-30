#!/usr/bin/env python3
"""Makes Cyberpunk2077-GameModHelper.CT from the list of cheats."""
import re, sys, xml.sax.saxutils as x
# make_table.py               the published table
# make_table.py --test a      test version A: with smart.lua
# make_table.py --test b      test version B: A and keyboard shortcuts
test = sys.argv[2] if sys.argv[1:2] == ["--test"] else ""
KEYS = {"health": 1, "stamina": 2, "ammo": 3, "noreload": 4, "onehit": 5, "ram": 6, "cyberware": 7, "stealth": 8, "nopolice": 9} if test == "b" else {}
lua = open("GameModHelperCheats/init.lua", encoding="utf-8").read()
groups, info = [], {}
block = lua[lua.index("local LIST = {"):lua.index("local LIMIT")]
for m in re.finditer(r'^  \{"([^"]+)"(?:\}|, "([^"]+)", "(bool|number)"(?:, ([\d.]+))?\})', block, re.M):
    if m[2]: groups[-1][1].append(m[1]); info[m[1]] = m.groups()
    else: groups.append((m[1], []))
assert len(info) == 43, len(info)
# one-time entries: number = asks for it, None = just does it
once = {"Player": [("refillhealth", "Refill health, now", None), ("refillram", "Refill RAM, now", None)],
        "Inventory": [("money", "Edit money, set to", 100000), ("addparts", "Add components, every kind", 1000)],
        "Stats": [("attributes", "Edit attribute points, set to", 10), ("perks", "Edit perk points, set to", 10), ("relic", "Edit relic points, set to", 10),
                  ("level", "Edit player level, set to", 60), ("streetcred", "Edit street cred level, set to", 50), ("headhunter", "Edit Headhunter skill level, set to", 60),
                  ("netrunner", "Edit Netrunner skill level, set to", 60), ("shinobi", "Edit Shinobi skill level, set to", 60),
                  ("solo", "Edit Solo skill level, set to", 60), ("engineer", "Edit Engineer skill level, set to", 60)],
        "Game": [("hour", "Advance 1 hour, now", None)]}
script = r'''
-- Game Mod Helper table for Cyberpunk 2077. Single player only.
-- Free for everyone, not to be sold. Needs Cyber Engine Tweaks (Windows and Linux).
-- It does not change the game's memory. It writes your choices to a file that our game script reads.
gmh = {on = {}, jobs = {}, first = "Choose Cyberpunk2077.exe first (computer icon, top left)."}
local MOD = "plugins/cyber_engine_tweaks/mods/GameModHelperCheats/"
local GAMESCRIPT
function gmh.folder()
  if gmh.asking then return nil end
  local pid = getOpenedProcessID()
  if gmh.pid == pid and gmh.path then return gmh.path end
  gmh.why = nil
  gmh.pid, gmh.path, gmh.on, gmh.jobs, gmh.id = pid, nil, {}, {}, 0
  if not pid or pid == 0 then return nil end
  if gmh.fresh == pid then gmh.why = "Restart the game first, then choose Cyberpunk2077.exe again."; return nil end
  local bases = {}                                          -- the folder with Cyberpunk2077.exe
  local windows = getOperatingSystem() == 0
  if windows then
    for _, m in ipairs(enumModules(pid) or {}) do
      if m.Name:lower() == "cyberpunk2077.exe" then bases[1] = m.PathToFile:gsub("\\", "/"):match("^(.*/)") end
    end
  else
    for i, p in ipairs({"", "bin/x64/", "../../bin/x64/"}) do bases[i] = "/proc/" .. pid .. "/cwd/" .. p end
  end
  for _, base in ipairs(bases) do
    local f = io.open(base .. "plugins/cyber_engine_tweaks.asi", "rb")
    if f then f:close(); return gmh.install(base .. MOD, windows) end
  end
  if bases[1] then gmh.why = "Cyber Engine Tweaks was not found in this game. Install it first, start the game once, then try again." end
end
-- puts our game script (the text at the end of this table) next to Cyber Engine Tweaks, only after you said yes
function gmh.install(path, windows)
  local f = io.open(path .. "init.lua", "rb")
  local old = f and f:read("*a"):match('VERSION = "([%d%.]+)"')
  if f then f:close() end
  local new = GAMESCRIPT:match('VERSION = "([%d%.]+)"')
  if old ~= new then
    local ask = old and ("Replace our game script " .. old .. " by " .. new .. "?") or "Install our game script now?"
    gmh.why = "Without the game script the cheats cannot work."
    gmh.question(ask .. "\n\nIt goes to:\n" .. path .. "init.lua", function()
      if windows then runCommand("cmd.exe", {"/c", "mkdir", (path:sub(1, -2):gsub("/", "\\"))}) else os.execute('mkdir -p "' .. path .. '"') end
      local g = io.open(path .. "init.lua", "wb")
      if not g then error("Could not write to " .. path) end
      g:write(GAMESCRIPT); g:close()
      gmh.fresh = getOpenedProcessID(); gmh.why = "Restart the game first, then choose Cyberpunk2077.exe again."
      return "Done. Please restart Cyberpunk 2077 once, then the cheats work."
    end)
    return nil
  end
  gmh.path = path; gmh.id = tonumber(gmh.status("lastjob")) or 0
  return path
end
function gmh.status(key)
  local path = gmh.folder()
  local f = path and io.open(path .. "status.txt", "r")
  if not f then return nil end
  local t = f:read("*a"); f:close()
  return t:match(key .. "=([^\n]*)")
end
function gmh.write()
  local path = gmh.folder()
  if not path then return gmh.stop() end
  local t = {}
  for k, v in pairs(gmh.on) do t[#t + 1] = k .. "=" .. v end
  for _, j in ipairs(gmh.jobs) do t[#t + 1] = j end
  t[#t + 1] = "END\n"
  local f = assert(io.open(path .. "state.txt", "w"))
  f:write(table.concat(t, "\n")); f:close()
end
-- The free Cheat Engine for Linux (wleeaf) has no question window for tables, it answers by itself. There the table shows its own window.
function gmh.plain()
  if gmh.own == nil then
    gmh.own = false
    if getOperatingSystem() ~= 0 then
      local ok, f = pcall(createForm, false)
      if ok and f then gmh.own = f.ModalResult == nil; f:destroy() end
    end
  end
  return gmh.own
end
-- own window: text, a field for the answer (when value is given), OK and Cancel. done(answer) or done(nil)
function gmh.window(text, value, done, yes)
  if gmh.win then gmh.win.finish(nil) end
  local f = createForm(false); f.Caption = "Game Mod Helper"
  local w = {form = f}; gmh.win = w
  w.label = createLabel(f); w.label.Caption = text
  if value then w.edit = createEdit(f); w.edit.Text = tostring(value) end
  function w.finish(answer)
    if w.over then return end
    w.over = true; gmh.win = nil
    pcall(function() f:hide(); f:destroy() end)
    if done then
      local ok, why = pcall(done, answer)
      if not ok then gmh.window(tostring(why):gsub("^.-:%d+: ", ""), nil, nil) end
    end
  end
  w.ok = createButton(f); w.ok.Caption = yes or "OK"
  w.ok.OnClick = function() w.finish(w.edit and w.edit.Text or "yes") end
  if done then w.no = createButton(f); w.no.Caption = "Cancel"; w.no.OnClick = function() w.finish(nil) end end
  f.OnClose = function() w.finish(nil) end
  f.Width = 460; f.Height = 150
  local function place()                                    -- in the middle of the Cheat Engine window, not on another screen
    local m = getMainForm()
    f.Left = m.Left + math.floor((m.Width - 460) / 2); f.Top = m.Top + math.floor(m.Height / 3)
  end
  pcall(place); f:show(); if not pcall(place) then f:centerScreen() end
end
-- the line of the table: some versions do not tell it to the script, then it is found by its text
function gmh.line(rec, text)
  if rec then return rec end
  for _, find in ipairs({function() return getMemoryRecordByDescription(text) end, function() return getAddressList():getMemoryRecordByDescription(text) end}) do
    local ok, r = pcall(find); if ok and r then return r end
  end
end
function gmh.untick(rec)
  if not rec then return end
  local t = createTimer(nil, false); t.Interval = 700; t.OnTimer = function(s) s:destroy(); rec.Active = false end; t.Enabled = true
end
function gmh.number(a, low)
  a = a and tonumber((tostring(a):gsub(",", ".")))
  if not a or a < (low or 1e-9) then return nil end
  return a
end
-- asks for a number, then runs use(number). Cancel or a wrong number: nothing happens and the line is unticked
function gmh.ask(title, default, low, rec, use)
  if not gmh.folder() then return gmh.stop() end
  if gmh.plain() then
    gmh.window(title .. "\nFor example: " .. default, "", function(a)
      local n = gmh.number(a, low)
      if n then use(n) else gmh.untick(rec); if a then error("Please type a number. Nothing was changed.") end end
    end)
  else
    local n = gmh.number(inputQuery("Game Mod Helper", title, tostring(default)), low)
    if not n then error("nothing was changed") end
    use(n)
  end
end
function gmh.askset(name, title, default, rec) gmh.ask(title, default, nil, rec, function(n) gmh.set(name, n) end) end
function gmh.askonce(name, title, default, rec) gmh.ask(title, default, 0, rec, function(n) gmh.once(name, n, rec) end) end
-- no game or no game script: say why. While our own question is open, just wait for the answer
function gmh.stop() if not gmh.asking then error(gmh.why or gmh.first) end end
function gmh.untickall()
  pcall(function() local l = getAddressList(); for i = 0, l:getCount() - 1 do local r = l:getMemoryRecord(i); if r.Active then r.Active = false end end end)
end
-- "Install?" question. yes() installs and returns the closing text
function gmh.question(text, yes)
  if gmh.plain() then
    gmh.asking = true
    gmh.window(text, nil, function(a)
      gmh.untickall(); gmh.asking = nil
      if a then gmh.window(yes(), nil, nil) end
    end, "Yes, install")
  elseif messageDialog("Game Mod Helper", text, mtConfirmation, mbYes, mbNo) == mrYes then
    messageDialog("Game Mod Helper", yes(), mtInformation, mbOK)
  end
end
function gmh.set(name, value) gmh.folder(); gmh.on[name] = value; gmh.write() end
function gmh.off(name) if gmh.folder() then gmh.on[name] = nil; gmh.write() end end
function gmh.once(name, value, rec)
  gmh.folder(); gmh.id = gmh.id + 1
  gmh.jobs[#gmh.jobs + 1] = string.format("do %d %s %d", gmh.id, name, math.floor(value))
  gmh.write()
  gmh.untick(rec)
end
GAMESCRIPT = [==[@@]==]
'''
assert ']==]' not in lua
if test: script = script.replace('GAMESCRIPT = [==[', open('smart.lua', encoding='utf-8').read() + 'GAMESCRIPT = [==[')
script = script.replace('@@', lua)
n = 0
def hotkey(number):   # a number of the numeric keypad: the game does not use it, Alt draws the weapon
    return "" if not number else ("<Hotkeys><Hotkey><Action>Toggle Activation</Action><Keys><Key>%d</Key></Keys><ID>0</ID></Hotkey></Hotkeys>" % (96 + number))
def entry(text, on, off, key=None):
    global n
    n += 1
    if test: on = "gmh.rec = gmh.line(memrec, [=[%s]=])\n%s" % (text, on)
    body = "{$lua}\nif syntaxcheck then return end\n[ENABLE]\n%s\n[DISABLE]\n%s\n" % (on, off)
    return ("<CheatEntry><ID>%d</ID><Description>%s</Description><VariableType>Auto Assembler Script</VariableType>"
            "<AssemblerScript>%s</AssemblerScript>%s</CheatEntry>\n" % (n, x.quoteattr(text).join(("", "")) if '"' in text else x.escape('"%s"' % text), x.escape(body), hotkey(key)))
def group(text, inner):
    global n
    n += 1
    return ('<CheatEntry><ID>%d</ID><Description>%s</Description><Options moHideChildren="0"/><GroupHeader>1</GroupHeader><CheatEntries>\n%s</CheatEntries></CheatEntry>\n'
            % (n, x.escape('"%s"' % text), inner))
out = ""
for title, names in groups:
    inner = ""
    for k in names:
        _, text, kind, default = info[k]
        if k in KEYS: text += "  [Num %d]" % KEYS[k]
        inner += entry(text, "gmh.set('%s', 1)" % k if kind == "bool" else "gmh.askset('%s', '%s', %s, gmh.line(memrec, '%s'))" % (k, text, default, text), "gmh.off('%s')" % k, KEYS.get(k))
    for k, t, d in once.get(title, []):
        inner += entry(t, "gmh.once('%s', 1, gmh.line(memrec, '%s'))" % (k, t) if d is None else "gmh.askonce('%s', '%s', %d, gmh.line(memrec, '%s'))" % (k, t, d, t), "")
    out += group(title, inner)
open("Cyberpunk2077-TEST-%s.CT" % test.upper() if test else "Cyberpunk2077-GameModHelper.CT", "w", encoding="utf-8").write(
    '<?xml version="1.0" encoding="utf-8"?>\n<CheatTable CheatEngineTableVersion="45">\n<CheatEntries>\n' + out + "</CheatEntries>\n<UserdefinedSymbols/>\n<LuaScript>" + x.escape(script) + "</LuaScript>\n</CheatTable>\n")
