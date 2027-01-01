-- Game Mod Helper: single-player cheats for Cyberpunk 2077 (needs Cyber Engine Tweaks).
-- Own work, uses only the game's own script functions. Free for everyone, not to be sold. See LICENSE.
-- The Cheat Engine table writes "state.txt" in this folder. This script reads it and answers in "status.txt".
local VERSION = "0.3.0"
local TAG = "GameModHelper"

local S = {}                 -- what is switched on: name -> number
local seen, lastJob = {}, 0  -- what the table file said last
local mods, keep = {}, {}    -- our stat modifiers, amounts to keep
local clock, fast, slow, beat, message, draw, own = 0, 0, 0, 0, "", false, false
local cetOpen = false

-- name, text, kind (bool or number), default number. A line with only a text starts a new group
local LIST = {
  {"Player"},
  {"health", "Unlimited health", "bool"},
  {"healthregen", "Health regeneration rate (x)", "number", 2},
  {"stamina", "Unlimited stamina", "bool"},
  {"staminaregen", "Stamina regeneration rate (x)", "number", 2},
  {"staminause", "Stamina consumption rate (%)", "number", 50},
  {"ram", "Unlimited RAM", "bool"},
  {"ramregen", "RAM regeneration rate (x)", "number", 2},
  {"ramuse", "RAM consumption rate (%)", "number", 50},
  {"stealth", "Stealth mode (attacking gives you away)", "bool"},
  {"carry", "Max carrying weight, set to", "number", 1000},
  {"speed", "Movement speed multiplier", "number", 1.5},
  {"superjump", "Super jump", "bool"},
  {"doublejump", "Unlimited double jump (not in safe zones)", "bool"},
  {"defense", "Defence multiplier", "number", 5},
  {"Inventory"},
  {"moreitems", "Unlimited items and ammo (use one: it fills up)", "bool"},
  {"items", "Items do not decrease", "bool"},
  {"healing", "Healing items: no cooldown", "bool"},
  {"grenades", "Grenades: no cooldown", "bool"},
  {"launcher", "Projectile launcher: no cooldown", "bool"},
  {"components", "Unlimited components", "bool"},
  {"quickhackparts", "Unlimited quickhack components", "bool"},
  {"Stats"},
  {"maxxp", "Unlimited XP (at the next XP you gain)", "bool"},
  {"xp", "XP multiplier", "number", 5},
  {"maxcred", "Unlimited street cred (at the next gain)", "bool"},
  {"cred", "Street cred multiplier", "number", 5},
  {"maxskill", "Max skill progression (at the next gain)", "bool"},
  {"skillxp", "Skill progression multiplier", "number", 5},
  {"capacity", "Ignore cyberware capacity", "bool"},
  {"Weapons"},
  {"noreload", "No reload", "bool"},
  {"accuracy", "Super accuracy", "bool"},
  {"norecoil", "No recoil", "bool"},
  {"Enemies"},
  {"onehit", "One-hit kills (off in cars and fist fights)", "bool"},
  {"damage", "Damage multiplier", "number", 5},
  {"Game"},
  {"breach", "Freeze Breach Protocol timer", "bool"},
  {"freezetime", "Freeze daytime", "bool"},
  {"gamespeed", "Game speed (0.5 = half)", "number", 0.5},
  {"Extra (not in Wand)"},
  {"ammo", "Endless ammo (reserve stays the same)", "bool"},
  {"cyberware", "Sandevistan, Berserk, camo, Overclock: stay on until you switch them off", "bool"},
  {"oxygen", "Unlimited oxygen", "bool"},
  {"money", "Money does not go down", "bool"},
  {"jump", "Jump height multiplier", "number", 2},
  {"nofall", "No fall damage", "bool"},
  {"nopolice", "Police ignores you", "bool"},
}
local LIMIT = {xp={1,1000}, cred={1,1000}, skillxp={1,1000}, damage={0.1,10000}, defense={0.1,10000}, carry={1,1000000},
  speed={0.5,5}, jump={0.5,10}, gamespeed={0.1,5}, healthregen={1,100}, staminaregen={1,100}, ramregen={1,100}, staminause={1,100}, ramuse={1,100}}
local KNOWN = {}
for _, c in ipairs(LIST) do if c[2] then KNOWN[c[1]] = c end end

local SKILLS = {headhunter="CoolSkill", netrunner="IntelligenceSkill", shinobi="ReflexesSkill", solo="StrengthSkill", engineer="TechnicalAbilitySkill"}
local POINTS = {perks="Primary", attributes="Attribute", relic="Espionage"}
local PARTS = {"Items.CommonMaterial1", "Items.UncommonMaterial1", "Items.RareMaterial1", "Items.RareMaterial2", "Items.EpicMaterial1",
  "Items.EpicMaterial2", "Items.LegendaryMaterial1", "Items.LegendaryMaterial2"}
local QPARTS = {"Items.QuickHackUncommonMaterial1", "Items.QuickHackRareMaterial1", "Items.QuickHackEpicMaterial1", "Items.QuickHackLegendaryMaterial1"}
local STEADY = {accuracy = {"SpreadDefaultX", "SpreadDefaultY", "SpreadMinX", "SpreadMinY", "SpreadMaxX", "SpreadMaxY", "SpreadChangePerShot",
    "SpreadAdsDefaultX", "SpreadAdsDefaultY", "SpreadAdsMinX", "SpreadAdsMinY", "SpreadAdsMaxX", "SpreadAdsMaxY", "SpreadAdsChangePerShot"},
  norecoil = {"RecoilKickMin", "RecoilKickMax", "RecoilKickMinADS", "RecoilKickMaxADS"}}

local function tell(t) message = t; print("[GameModHelper] " .. t) end
local function player()
  local p = Game.GetPlayer()
  if not p or not IsDefined(p) then return nil end
  if Game.GetSystemRequestsHandler():IsPreGame() then return nil end
  return p
end
local function item(name) return ItemID.FromTDBID(TweakDBID.new(name)) end
local function moneyID() return MarketSystem.Money() end

local function set(name, value)
  local c = KNOWN[name]
  if not c then return end
  value = tonumber(value) or 0
  if value ~= value then value = 0 end
  if c[3] == "bool" then value = value ~= 0 and 1 or 0
  elseif value ~= 0 then value = math.max(LIMIT[name][1], math.min(LIMIT[name][2], value)) end
  if value == 0 then S[name] = nil else S[name] = value end
  keep[name] = nil
end

-- stat modifiers: they are not saved in your save file and are put back after loading
local function stat(p, key, statType, kind, value)
  local id = p:GetEntityID()
  local old = mods[key]
  if old and old.value == value then return end
  if old then Game.GetStatsSystem():RemoveModifier(id, old.mod); mods[key] = nil end
  if value then
    local m = RPGManager.CreateStatModifier(gamedataStatType[statType], gameStatModifierType[kind], value)
    if Game.GetStatsSystem():AddModifier(id, m) then mods[key] = {mod = m, value = value} end
  end
end

local function fill(p, ...)
  local pools, id = Game.GetStatPoolsSystem(), p:GetEntityID()
  for _, n in ipairs({...}) do pools:RequestSettingStatPoolMaxValue(id, gamedataStatPoolType[n], p) end
end

local function hold(p, name, ids)
  if not S[name] then keep[name] = nil; return end
  local T = Game.GetTransactionSystem()
  keep[name] = keep[name] or {}
  for i, id in ipairs(ids) do
    local now, want = T:GetItemQuantity(p, id), keep[name][i]
    if not want or now > want then keep[name][i] = now
    elseif now < want then T:GiveItem(p, id, want - now) end
  end
end

-- weapon in your hand: these numbers become 0 while the cheat is on
local steady = {}
local function weapon(p)
  local w = Game.GetTransactionSystem():GetItemInSlot(p, "AttachmentSlots.WeaponRight")
  if w and IsDefined(w) and WeaponObject.IsRanged(w:GetItemID()) then return w end
end
local function steady_weapon(p, name)
  local w = S[name] and weapon(p)
  local id = w and w:GetItemData():GetStatsObjectID()
  local key, old = id and tostring(w:GetEntityID().hash), steady[name]
  if old and old.key == key then return end
  local Z = Game.GetStatsSystem()
  if old then for _, m in ipairs(old.mods) do Z:RemoveModifier(old.id, m) end; steady[name] = nil end
  if not id then return end
  local list = {}
  for _, n in ipairs(STEADY[name]) do
    local m = RPGManager.CreateStatModifier(gamedataStatType[n], gameStatModifierType.Multiplier, 0)
    if Z:AddModifier(id, m) then list[#list + 1] = m end
  end
  steady[name] = {key = key, id = id, mods = list}
end

-- gives back a part of what was used, and adds to what comes back by itself
local last = {}
local function rate(p, name, pool, faster)
  if not S[name] and not S[faster] then last[name] = nil; return end
  local Z, id, kind = Game.GetStatPoolsSystem(), p:GetEntityID(), gamedataStatPoolType[pool]
  local now, before = Z:GetStatPoolValue(id, kind, false), last[name]
  local back = 0
  if before and S[name] and now < before - 0.001 then back = (before - now) * (1 - S[name] / 100)
  elseif before and S[faster] and now > before + 0.001 then back = (now - before) * (S[faster] - 1) end
  if back > 0 then
    back = math.min(back, Z:GetStatPoolMaxPointValue(id, kind) - now)
    Z:RequestChangingStatPoolValue(id, kind, back, p, false, false)
    now = now + back
  end
  last[name] = now
end

-- everything in the backpack that you have more than one of
local bag
local function watch_bag(p)
  if not (S.items or S.moreitems) then bag = nil; return end
  local T, new = Game.GetTransactionSystem(), {}
  local _, list = T:GetItemList(p)
  for _, d in ipairs(list or {}) do
    local id, n = d:GetID(), d:GetQuantity()
    if n > 1 and not d:HasTag("Quest") and tostring(id.id) ~= tostring(moneyID().id) then new[tostring(id.id) .. tostring(id.rng_seed)] = {id, n} end
  end
  for k, old in pairs(bag or {}) do
    local n = new[k] and new[k][2] or T:GetItemQuantity(p, old[1])
    if n < old[2] and not (S.moreitems and old[2] >= 9999 and not S.items) then
      local want = S.moreitems and math.max(9999, old[2]) or old[2]
      T:GiveItem(p, old[1], want - n); new[k] = {old[1], T:GetItemQuantity(p, old[1])}
    end
  end
  bag = new
end

-- Sandevistan, Berserk, Optical Camo and Overclock: once switched on they stay on. Each has a charge that runs down and an effect with
-- an end time; both are put back before they get low. The charge is kept just below full: at "full" the game plays its "recharged" sound
-- and accepts a new start, so it clicked all the time. The face mask is left alone.
local STAY = {
  {pool = "SandevistanCharge", kind = "Sandevistan"}, {pool = "BerserkCharge", kind = "Berserk"},
  {pool = "OpticalCamoCharges", tag = "CamoActiveOnPlayer"}, {pool = "CyberdeckOverclock", name = "BaseStatusEffect.Intelligence_Central_Milestone_3_Overclock_Buff"}}
local NEARLY = 99          -- per cent
local listens             -- the game tells the player script about the camouflage key only when asked
local function running(c, id)
  local E = Game.GetStatusEffectSystem()
  if c.tag then return E:GetAppliedEffectsWithTag(id, c.tag) end
  if c.kind then return E:GetAppliedEffectsOfType(id, gamedataStatusEffectType[c.kind]) end
  return E:GetAppliedEffectsWithID(id, c.name)
end
local function stay_on(p)
  local Z, id = Game.GetStatPoolsSystem(), p:GetEntityID()
  if not listens then p:RegisterInputListener(p, "UseCombatGadget"); listens = true end
  for _, c in ipairs(STAY) do
    local pool, list = gamedataStatPoolType[c.pool], running(c, id) or {}
    if #list > 0 then
      Z:RequestSettingStatPoolValue(id, pool, NEARLY, p, true)
      c.ends = c.ends or {}
      for _, e in ipairs(list) do
        local what, left = e:GetRecord():GetID(), e:GetRemainingDuration()
        local key = tostring(what.hash)
        if left > 0 then
          local full = math.max(c.ends[key] or 0, left)
          c.ends[key] = full
          if left < full * 0.8 then Game.GetStatusEffectSystem():SetStatusEffectRemainingDuration(id, what, full) end
        end
      end
    elseif Z:GetStatPoolMaxPointValue(id, pool) > 0 then
      c.ends = nil
      if Z:GetStatPoolValue(id, pool, true) < 99.9 then Z:RequestSettingStatPoolMaxValue(id, pool, p) end     -- ready again at once
    end
  end
end
-- the game has no "off" for the camouflage, because it normally ends by itself: the same key switches it off
local function camo_key(p)
  local id, off = p:GetEntityID(), false
  local item = EquipmentSystem.GetData(p):GetItemIDFromHotkey(EHotkey.RB)
  if not ItemID.IsValid(item) or TweakDBInterface.GetItemRecord(ItemID.GetTDBID(item)):FriendlyName() ~= "OpticalCamo" then return end
  for _, e in ipairs(running(STAY[3], id) or {}) do StatusEffectHelper.RemoveStatusEffect(p, e:GetRecord():GetID()); off = true end
  return off
end

local partIDs, quickIDs, breach
local function every_tenth(p)
  if S.stamina then fill(p, "Stamina") end
  if S.ram then fill(p, "Memory") end
  if S.oxygen then fill(p, "Oxygen") end
  if S.healing then fill(p, "HealingItemsCharges") end
  if S.grenades then fill(p, "GrenadesCharges") end
  if S.launcher then fill(p, "ProjectileLauncherCharges") end
  rate(p, "staminause", "Stamina", "staminaregen"); rate(p, "ramuse", "Memory")
  if S.breach and breach and IsDefined(breach) then breach:PauseTheTimer() end
  if S.noreload then
    local w = weapon(p)
    if w then
      local full = WeaponObject.GetMagazineCapacity(w)
      if WeaponObject.HasAvailableAmmoInInventory(w) and WeaponObject.GetMagazineAmmoCount(w) < full then
        local e = SetAmmoCountEvent.new()
        e.ammoTypeID, e.count = WeaponObject.GetAmmoType(w), full
        w:QueueEvent(e)
      end
    end
  end
  if S.cyberware then stay_on(p) end
end

-- carrying weight: the game multiplies what we add with the bonuses of the character, so look at the result and correct it
local load
local function carry_weight(p, id)
  if not S.carry then load = nil; return stat(p, "carry") end
  local now, old = Game.GetStatsSystem():GetStatValue(id, gamedataStatType.CarryCapacity), mods.carry
  if not old then load = {base = now, times = 1} end
  if load.want ~= S.carry then load.want, load.tries = S.carry, 0
  elseif load.tries < 4 and old and old.value ~= 0 and math.abs(now - S.carry) > 0.5 then
    load.tries = load.tries + 1
    local times = (now - load.base) / old.value
    if times < 0.05 then return end
    load.times = times
  else return end
  stat(p, "carry", "CarryCapacity", "Additive", (S.carry - load.base) / load.times)
end

local was = {}
local function every_half(p)
  local id, G = p:GetEntityID(), Game.GetGodModeSystem()
  if S.health then
    if not G:HasGodMode(id, gameGodModeType.Invulnerable) then G:AddGodMode(id, gameGodModeType.Invulnerable, TAG) end
    fill(p, "Health")
  elseif was.health then G:RemoveGodMode(id, gameGodModeType.Invulnerable, TAG) end
  local FX = "GameplayRestriction.InfiniteAmmo"
  if S.ammo then
    if not StatusEffectSystem.ObjectHasStatusEffect(p, FX) then StatusEffectHelper.ApplyStatusEffect(p, FX) end
  elseif was.ammo then StatusEffectHelper.RemoveStatusEffect(p, FX) end
  if S.stealth then if not p:IsInvisible() then p:SetInvisible(true) end
  elseif was.stealth then p:SetInvisible(false) end
  if S.nopolice or was.nopolice then
    local P = Game.GetScriptableSystemsContainer():Get("PreventionSystem")
    if P then P:TogglePreventionSystem(not S.nopolice) end
  end
  carry_weight(p, id)
  stat(p, "healthregen1", "HealthInCombatRegenRate", "Multiplier", S.healthregen)
  stat(p, "healthregen2", "HealthOutOfCombatRegenRate", "Multiplier", S.healthregen)
  stat(p, "ramregen", "MemoryRegenRate", "Multiplier", S.ramregen)
  stat(p, "capacity", "HumanityAllocated", "Additive", S.capacity and -10000 or nil)    -- everything counts as free
  steady_weapon(p, "accuracy"); steady_weapon(p, "norecoil"); watch_bag(p)
  stat(p, "speed", "MaxSpeed", "Multiplier", S.speed)
  stat(p, "jump", "JumpHeight", "Multiplier", S.jump or (S.superjump and 3) or nil)          -- 0 on the ground, the game fills it in during a jump
  stat(p, "doublejump", "HasDoubleJump", "Additive", S.doublejump)
  stat(p, "nofall", "FallDamageReduction", "Additive", S.nofall and 100 or nil)
  local T = Game.GetTimeSystem()
  if S.gamespeed then if was.gamespeed ~= S.gamespeed then T:SetTimeDilation(TAG, S.gamespeed) end
  elseif was.gamespeed then T:UnsetTimeDilation(TAG) end
  if S.freezetime then if not T:IsPausedState() then T:SetPausedState(true, TAG) end
  elseif was.freezetime then T:SetPausedState(false, TAG) end
  if was.breach and not S.breach and breach and IsDefined(breach) then breach:ResumeTheTimer() end
  if not partIDs then
    partIDs, quickIDs = {}, {}
    for i, n in ipairs(PARTS) do partIDs[i] = item(n) end
    for i, n in ipairs(QPARTS) do quickIDs[i] = item(n) end
  end
  hold(p, "components", partIDs); hold(p, "quickhackparts", quickIDs)
  hold(p, "money", {moneyID()})
  was = {}
  for k, v in pairs(S) do was[k] = v end
end

-- setting a level gives and takes no points. The game hands some out a moment later, so they are put back twice
local points
local function put_back(p)
  if not points then return end
  local D = PlayerDevelopmentSystem.GetData(p)
  for n, t in pairs(POINTS) do
    local k = gamedataDevelopmentPointType[t]
    D:AddDevelopmentPoints(points[n] - D:GetDevPoints(k), k)
  end
  if clock > points.till then points = nil end
end

-- things that happen once
local function job(name, value)
  local p = player()
  if not p then return tell("Load a save first") end
  value = math.floor(tonumber(value) or 0)
  local D = PlayerDevelopmentSystem.GetData(p)
  local why = telemetryLevelGainReason.Ignore
  local T = Game.GetTransactionSystem()
  if name == "money" and value >= 0 then
    value = math.min(value, 999999999)
    local diff = value - T:GetItemQuantity(p, moneyID())
    keep.money = nil
    if diff > 0 then T:GiveItem(p, moneyID(), diff) elseif diff < 0 then T:RemoveItem(p, moneyID(), -diff) end
    tell("Money set to " .. value)
  elseif name == "addparts" and value >= 1 then
    for _, l in ipairs({PARTS, QPARTS}) do for _, n in ipairs(l) do T:GiveItem(p, item(n), math.min(value, 9999)) end end
    tell("Components added, each: " .. math.min(value, 9999))
  elseif name == "refillhealth" then fill(p, "Health"); tell("Health refilled")
  elseif name == "refillram" then fill(p, "Memory"); tell("RAM refilled")
  elseif name == "hour" then
    local C = Game.GetTimeSystem()
    C:SetGameTimeBySeconds(math.floor(C:GetGameTimeStamp()) + 3600); tell("One hour later")
  elseif POINTS[name] and value >= 0 then
    value = math.min(value, 999)
    local kind = gamedataDevelopmentPointType[POINTS[name]]
    D:AddDevelopmentPoints(value - D:GetDevPoints(kind), kind)
    if points then points[name] = value end
    tell("Points set (" .. name .. "): " .. value)
  elseif (name == "level" or name == "streetcred" or SKILLS[name]) and value >= 1 then
    local kind = gamedataProficiencyType[name == "level" and "Level" or name == "streetcred" and "StreetCred" or SKILLS[name]]
    value = math.min(value, D:GetProficiencyMaxLevel(kind))
    if not points then
      points = {}
      for n, t in pairs(POINTS) do points[n] = D:GetDevPoints(gamedataDevelopmentPointType[t]) end
    end
    points.till = clock + 1.5
    own = true
    local ok, err = pcall(function() D:SetLevel(kind, value, why) end)
    own = false
    put_back(p)
    tell(ok and (name .. " set to " .. value) or ("Failed: " .. tostring(err)))
  else tell("Not understood: " .. tostring(name)) end
end

local function read_table()
  local f = io.open("state.txt", "r")
  if not f then return end
  local text = f:read("*a"); f:close()
  if not text:find("END", 1, true) then return end          -- still being written
  local now = {}
  for k, v in text:gmatch("(%w+)=([%d%.%-]+)") do if KNOWN[k] then now[k] = v end end
  for k in pairs(KNOWN) do if now[k] ~= seen[k] then set(k, now[k] or 0) end end
  seen = now
  for id, n, v in text:gmatch("do (%d+) (%w+) ([%d%.%-]+)") do
    id = tonumber(id)
    if id > lastJob then lastJob = id; job(n, v) end
  end
end

local function write_status(p)
  local f = io.open("status.txt", "w")
  if not f then return end
  beat = beat + 1
  f:write("beat=", beat, "\nversion=", VERSION, "\ningame=", p and 1 or 0, "\nlastjob=", lastJob, "\nmessage=", message, "\n")
  for k, v in pairs(S) do f:write("on ", k, "=", v, "\n") end
  f:write("END\n"); f:close()
end

registerForEvent("onInit", function()
  for _, n in ipairs({"state.txt", "status.txt"}) do local f = io.open(n, "w"); if f then f:close() end end   -- every game start begins with all cheats off
  Override("PlayerDevelopmentData", "AddExperience", function(self, amount, kind, reason, debug, wrapped)
    local k = 1
    if not own then
      if kind == gamedataProficiencyType.Level then k = S.maxxp and 1e8 or S.xp or 1
      elseif kind == gamedataProficiencyType.StreetCred then k = S.maxcred and 1e8 or S.cred or 1
      else k = S.maxskill and 1e8 or S.skillxp or 1 end
    end
    if k ~= 1 then amount = math.floor(math.min(amount * k, 100000000)) end
    return wrapped(amount, kind, reason, debug)
  end)
  ObserveAfter("DamageSystem", "ProcessLocalizedDamage", function(_, hit)
    if not (S.damage or S.defense or S.onehit) or not hit or not hit.attackComputed then return end
    local from, to = hit.attackData and hit.attackData:GetInstigator(), hit.target
    if (S.damage or S.onehit) and from and from:IsPlayer() and to and not to:IsPlayer() then
      hit.attackComputed:MultAttackValue(S.onehit and 1000000 or S.damage)
    end
    if S.defense and to and to:IsPlayer() then hit.attackComputed:MultAttackValue(1 / S.defense) end
  end)
  Observe("PlayerPuppet", "OnAction", function(self, action)
    if not S.cyberware or ListenerAction.GetName(action).value ~= "UseCombatGadget" or not ListenerAction.IsButtonJustPressed(action) then return end
    local p = player()
    if p then pcall(camo_key, p) end
  end)
  ObserveAfter("DoubleJumpEvents", "OnEnter", function(_, context)
    if S.doublejump then context:SetPermanentIntParameter("currentNumberOfJumps", 0, true) end
  end)
  ObserveAfter("HackingMinigameGameController", "OnInitialize", function(this) breach = this end)
  Observe("HackingMinigameGameController", "OnUninitialize", function() breach = nil end)
  Observe("PlayerPuppet", "OnGameAttached", function() mods, keep, was, steady, last, bag, breach, listens = {}, {}, {}, {}, {}, nil, nil, nil end)      -- a save was loaded: put everything back
  draw = true
  tell("ready, version " .. VERSION)
end)

local function safely(f, ...)
  local ok, err = pcall(f, ...)
  if not ok then tell("Error: " .. tostring(err):sub(1, 160)) end
end

registerForEvent("onUpdate", function(dt)
  if not draw then return end
  clock = clock + dt
  if clock - fast < 0.1 then return end
  fast = clock
  local p = player()
  if p then safely(every_tenth, p) end
  if clock - slow >= 0.5 then
    slow = clock
    safely(read_table)
    if p then safely(put_back, p); safely(every_half, p) end
    safely(write_status, p)
  end
end)

registerForEvent("onShutdown", function()
  local p = player()
  if p then S = {}; pcall(every_half, p) end
end)

for _, c in ipairs(LIST) do
  if c[2] then registerHotkey(TAG .. c[1], c[2], function()
    set(c[1], S[c[1]] and 0 or (c[4] or 1)); tell(c[2] .. (S[c[1]] and ": ON" or ": off"))
  end) end
end

registerForEvent("onOverlayOpen", function() cetOpen = true end)
registerForEvent("onOverlayClose", function() cetOpen = false end)
registerForEvent("onDraw", function()
  if not cetOpen then return end
  if ImGui.Begin("Game Mod Helper cheats", ImGuiWindowFlags.AlwaysAutoResize) then
    for _, c in ipairs(LIST) do if not c[2] then ImGui.TextDisabled(c[1]) else
      local on, changed = ImGui.Checkbox(c[2], S[c[1]] ~= nil)
      if changed then set(c[1], on and (c[4] or 1) or 0) end
      if c[3] == "number" and S[c[1]] then
        ImGui.SameLine(); ImGui.SetNextItemWidth(140)
        local v, used = ImGui.InputFloat("##" .. c[1], S[c[1]], c[1] == "carry" and 100 or 0.5)
        if used and v > 0 then set(c[1], v) end
      end
    end end
    ImGui.Text(message)
  end
  ImGui.End()
end)
