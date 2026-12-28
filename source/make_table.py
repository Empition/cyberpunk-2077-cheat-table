#!/usr/bin/env python3
"""Makes Cyberpunk2077-GameModHelper.CT from the list of cheats."""
import re, xml.sax.saxutils as x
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
gmh = {on = {}, jobs = {}}
local MOD = "plugins/cyber_engine_tweaks/mods/GameModHelperCheats/"
local GAMESCRIPT
function gmh.folder()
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
    if messageDialog("Game Mod Helper", ask .. "\n\nIt goes to:\n" .. path .. "init.lua", mtConfirmation, mbYes, mbNo) ~= mrYes then
      gmh.why = "Without the game script the cheats cannot work."; return nil
    end
    if windows then runCommand("cmd.exe", {"/c", "mkdir", (path:sub(1, -2):gsub("/", "\\"))}) else os.execute('mkdir -p "' .. path .. '"') end
    f = io.open(path .. "init.lua", "wb")
    if not f then gmh.why = "Could not write to " .. path; return nil end
    f:write(GAMESCRIPT); f:close()
    messageDialog("Game Mod Helper", "Done. Please restart Cyberpunk 2077 once, then the cheats work.", mtInformation, mbOK)
    gmh.fresh = getOpenedProcessID(); gmh.why = "Restart the game first, then choose Cyberpunk2077.exe again."; return nil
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
  if not path then error(gmh.why or "Choose Cyberpunk2077.exe first (computer icon, top left).") end
  local t = {}
  for k, v in pairs(gmh.on) do t[#t + 1] = k .. "=" .. v end
  for _, j in ipairs(gmh.jobs) do t[#t + 1] = j end
  t[#t + 1] = "END\n"
  local f = assert(io.open(path .. "state.txt", "w"))
  f:write(table.concat(t, "\n")); f:close()
end
function gmh.ask(title, default, low)
  local a = inputQuery("Game Mod Helper", title, tostring(default))
  a = a and tonumber((a:gsub(",", ".")))
  if not a or a < (low or 1e-9) then error("nothing was changed") end
  return a
end
function gmh.set(name, value) gmh.folder(); gmh.on[name] = value; gmh.write() end
function gmh.off(name) if gmh.folder() then gmh.on[name] = nil; gmh.write() end end
function gmh.once(name, value, rec)
  gmh.folder(); gmh.id = gmh.id + 1
  gmh.jobs[#gmh.jobs + 1] = string.format("do %d %s %d", gmh.id, name, math.floor(value))
  gmh.write()
  if rec then local t = createTimer(nil, false); t.Interval = 700; t.OnTimer = function(s) s.destroy(); rec.Active = false end; t.Enabled = true end
end
GAMESCRIPT = [==[@@]==]
'''
assert ']==]' not in lua
script = script.replace('@@', lua)
n = 0
def entry(text, on, off):
    global n
    n += 1
    body = "{$lua}\nif syntaxcheck then return end\n[ENABLE]\n%s\n[DISABLE]\n%s\n" % (on, off)
    return ("<CheatEntry><ID>%d</ID><Description>%s</Description><VariableType>Auto Assembler Script</VariableType>"
            "<AssemblerScript>%s</AssemblerScript></CheatEntry>\n" % (n, x.quoteattr(text).join(("", "")) if '"' in text else x.escape('"%s"' % text), x.escape(body)))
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
        inner += entry(text, "gmh.set('%s', 1)" % k if kind == "bool" else "gmh.set('%s', gmh.ask('%s', %s))" % (k, text, default), "gmh.off('%s')" % k)
    for k, t, d in once.get(title, []):
        inner += entry(t, "gmh.once('%s', %s, memrec)" % (k, "1" if d is None else "gmh.ask('%s', %d, 0)" % (t, d)), "")
    out += group(title, inner)
open("Cyberpunk2077-GameModHelper.CT", "w", encoding="utf-8").write(
    '<?xml version="1.0" encoding="utf-8"?>\n<CheatTable CheatEngineTableVersion="45">\n<CheatEntries>\n' + out + "</CheatEntries>\n<UserdefinedSymbols/>\n<LuaScript>" + x.escape(script) + "</LuaScript>\n</CheatTable>\n")
