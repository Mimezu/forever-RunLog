-- Run from the addon folder: lua5.1 tests/Core.lua
local passed = 0
local function check(ok, label) assert(ok, label); passed = passed + 1 end

local logging, inside, kind, cvar = false, false, "none", "0"
function LoggingCombat(v) if v ~= nil then logging = v end return logging end
function IsInInstance() return inside, kind end
C_CVar = {GetCVar = function() return cvar end, SetCVar = function(_, v) cvar = v end}
local printed = {}
function print(s) printed[#printed + 1] = s end
local frame
function CreateFrame() frame = {RegisterEvent = function() end, SetScript = function(self, _, fn) self.fn = fn end}; return frame end
SlashCmdList = {}
local function Fire(e, a) frame.fn(frame, e, a) end

local ns = {}
assert(loadfile("Core.lua"))("RunLog", ns)
Fire("ADDON_LOADED", "RunLog")
check(RunLogDB.on == true, "on by default")

Fire("PLAYER_ENTERING_WORLD")
check(not logging, "outside: off")
inside, kind = true, "party"; Fire("PLAYER_ENTERING_WORLD")
check(logging and cvar == "1", "dungeon: on, advanced logging")
inside, kind = false, "none"; Fire("ZONE_CHANGED_NEW_AREA")
check(not logging, "left: off")

-- a log you started yourself stays on
logging = true; Fire("PLAYER_ENTERING_WORLD")
check(logging, "your own log: kept outside")
inside, kind = true, "raid"; Fire("PLAYER_ENTERING_WORLD")
inside, kind = false, "none"; Fire("PLAYER_ENTERING_WORLD")
check(logging, "your own log: not stopped on leaving")
logging = false; Fire("PLAYER_ENTERING_WORLD")

-- battlegrounds are not runs
inside, kind = true, "pvp"; Fire("PLAYER_ENTERING_WORLD")
check(not logging, "battleground: off")

-- /runlog off inside stops ours
inside, kind = true, "party"; Fire("PLAYER_ENTERING_WORLD")
SlashCmdList.RUNLOG()
check(not logging and RunLogDB.on == false, "/runlog off: stopped")
SlashCmdList.RUNLOG()
check(logging, "/runlog on: started")

-- a reload inside a dungeon: still ours to stop
ns = {}; RunLogDB = {on = true}
assert(loadfile("Core.lua"))("RunLog", ns)
Fire("ADDON_LOADED", "RunLog")
inside, kind = false, "none"; Fire("PLAYER_ENTERING_WORLD")
check(not logging, "after a reload inside: stopped on leaving")

io.stdout:write("PASS: " .. passed .. " checks\n")
