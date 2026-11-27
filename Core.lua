-- RunLog: the combat log on inside dungeons and raids, off outside, for reading runs later
-- (mana, regeneration, threat, damage). The game writes it to Logs\WoWCombatLog-<date>.txt.
-- A log you start yourself (/combatlog) is never stopped here.
local _, ns = ...

local LOGGED = {party = true, raid = true}
local ours = false   -- (the log was started here: only then is it stopped here)

local function Print(msg) print("|cff8fc6ffRunLog|r " .. msg) end

local function Want()
    if not RunLogDB.on then return false end
    local inside, kind = IsInInstance()
    return inside and LOGGED[kind] or false
end

local function Update()
    local want, now = Want(), LoggingCombat()
    if want and not now then
        -- (mana after every spell: advanced logging)
        if C_CVar and C_CVar.GetCVar("advancedCombatLogging") ~= "1" then C_CVar.SetCVar("advancedCombatLogging", "1") end
        LoggingCombat(true)
        ours = true
        Print("logging on")
    elseif not want and now and ours then
        LoggingCombat(false)
        ours = false
        Print("logging off")
    elseif not now then
        ours = false
    end
end
ns.Update = Update

local f = CreateFrame("Frame")
f:RegisterEvent("ADDON_LOADED")
f:RegisterEvent("PLAYER_ENTERING_WORLD")
f:RegisterEvent("ZONE_CHANGED_NEW_AREA")
f:SetScript("OnEvent", function(_, event, name)
    if event == "ADDON_LOADED" then
        if name ~= "RunLog" then return end
        RunLogDB = RunLogDB or {}
        if RunLogDB.on == nil then RunLogDB.on = true end
        -- (after a reload inside, the game is still logging: it is ours to stop)
        if LoggingCombat() and Want() then ours = true end
        return
    end
    if RunLogDB then Update() end
end)

-- /runlog: on or off
SLASH_RUNLOG1 = "/runlog"
SlashCmdList.RUNLOG = function()
    RunLogDB.on = not RunLogDB.on
    Print(RunLogDB.on and "on" or "off")
    Update()
end
