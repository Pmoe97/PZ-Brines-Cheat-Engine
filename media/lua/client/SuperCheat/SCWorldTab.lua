--[[
    Brine's Cheat Engine - World Tab
    Time control, game speed, weather manipulation, temperature,
    meta events, and teleportation with saved locations.
]]

require "ISUI/ISPanel"
require "ISUI/ISButton"
require "ISUI/ISLabel"
require "ISUI/ISTickBox"
require "ISUI/ISTextEntryBox"
require "ISUI/ISScrollingListBox"
require "SuperCheat/SCMain"
require "SuperCheat/SCLocations"

SCWorldTab = ISPanel:derive("SCWorldTab")

function SCWorldTab:new(x, y, w, h)
    local o = ISPanel.new(self, x, y, w, h)
    o.background = false
    return o
end

function SCWorldTab:createChildren()
    ISPanel.createChildren(self)

    local x = 20
    local y = 10
    local w = self.width - 40
    local btnH = 26
    local btnW = math.floor((w - 30) / 4)

    -------------------------------------------------
    -- TIME
    -------------------------------------------------
    local lbl = ISLabel:new(x, y, 20, "TIME CONTROL", 1, 1, 0.5, 1, UIFont.Medium, true)
    self:addChild(lbl)
    y = y + 22

    local times = {
        {"Morning (7am)",  7},
        {"Noon (12pm)",    12},
        {"Evening (6pm)",  18},
        {"Night (11pm)",   23},
    }
    for i, t in ipairs(times) do
        local btn = ISButton:new(x + (i - 1) * (btnW + 10), y, btnW, btnH, t[1], self, self.onSetTime)
        btn:initialise(); btn:instantiate()
        btn.hour = t[2]
        self:addChild(btn)
    end
    y = y + btnH + 4

    -- Precise time: Hour, Minute, AM/PM
    local ptLbl = ISLabel:new(x, y + 3, 20, "Set Time:", 1, 1, 1, 1, UIFont.Small, true)
    self:addChild(ptLbl)
    self.hourEntry = ISTextEntryBox:new("12", x + 65, y, 32, 22)
    self.hourEntry:initialise(); self.hourEntry:instantiate()
    self:addChild(self.hourEntry)
    local colonLbl = ISLabel:new(x + 99, y + 3, 20, ":", 1, 1, 1, 1, UIFont.Small, true)
    self:addChild(colonLbl)
    self.minuteEntry = ISTextEntryBox:new("00", x + 107, y, 32, 22)
    self.minuteEntry:initialise(); self.minuteEntry:instantiate()
    self:addChild(self.minuteEntry)

    self.amBtn = ISButton:new(x + 145, y, 32, 22, "AM", self, self.onSetAMPM)
    self.amBtn:initialise(); self.amBtn:instantiate()
    self.amBtn.ampm = "AM"
    self.amBtn.borderColor = {r=0.4, g=0.8, b=0.4, a=1}
    self:addChild(self.amBtn)
    self.pmBtn = ISButton:new(x + 181, y, 32, 22, "PM", self, self.onSetAMPM)
    self.pmBtn:initialise(); self.pmBtn:instantiate()
    self.pmBtn.ampm = "PM"
    self:addChild(self.pmBtn)

    local setPreciseBtn = ISButton:new(x + 219, y, 60, 22, "Set", self, self.onSetPreciseTime)
    setPreciseBtn:initialise(); setPreciseBtn:instantiate()
    setPreciseBtn.borderColor = {r=0.4, g=0.6, b=0.8, a=1}
    self:addChild(setPreciseBtn)

    self.selectedAMPM = "AM"

    -- Current time display
    self.timeDisplayLabel = ISLabel:new(x + 290, y + 3, 20, "", 0.7, 0.7, 0.7, 1, UIFont.Small, true)
    self:addChild(self.timeDisplayLabel)
    y = y + 26

    -- Freeze time + custom hour
    self.freezeTickBox = ISTickBox:new(x, y, 200, 20, "", self, self.onFreezeToggle)
    self.freezeTickBox:initialise()
    self.freezeTickBox:instantiate()
    self.freezeTickBox:addOption("Freeze Time at Current Hour")
    self:addChild(self.freezeTickBox)

    -- Set date
    local dateLbl = ISLabel:new(x + 250, y + 2, 20, "Day:", 1, 1, 1, 1, UIFont.Small, true)
    self:addChild(dateLbl)
    self.dayEntry = ISTextEntryBox:new("1", x + 280, y, 40, 20)
    self.dayEntry:initialise(); self.dayEntry:instantiate()
    self:addChild(self.dayEntry)
    local monthLbl = ISLabel:new(x + 325, y + 2, 20, "Month:", 1, 1, 1, 1, UIFont.Small, true)
    self:addChild(monthLbl)
    self.monthEntry = ISTextEntryBox:new("7", x + 370, y, 30, 20)
    self.monthEntry:initialise(); self.monthEntry:instantiate()
    self:addChild(self.monthEntry)
    local setDateBtn = ISButton:new(x + 406, y, 50, 20, "Set", self, self.onSetDate)
    setDateBtn:initialise(); setDateBtn:instantiate()
    self:addChild(setDateBtn)
    y = y + 26

    -- Game speed
    local speedLbl = ISLabel:new(x, y + 2, 20, "Game Speed:", 1, 1, 1, 1, UIFont.Small, true)
    self:addChild(speedLbl)
    local speeds = {"Pause", "1x", "3x", "5x", "10x", "50x"}
    local speedVals = {0, 1, 3, 5, 10, 50}
    local sx = x + 85
    for i, label in ipairs(speeds) do
        local btn = ISButton:new(sx, y, 42, 22, label, self, self.onSetGameSpeed)
        btn:initialise(); btn:instantiate()
        btn.speedVal = speedVals[i]
        self:addChild(btn)
        sx = sx + 48
    end
    y = y + 28

    -------------------------------------------------
    -- WEATHER
    -------------------------------------------------
    local lbl2 = ISLabel:new(x, y, 20, "WEATHER CONTROL", 1, 1, 0.5, 1, UIFont.Medium, true)
    self:addChild(lbl2)
    y = y + 22

    local wBtnW = math.floor((w - 30) / 4)

    local stopRainBtn = ISButton:new(x, y, wBtnW, btnH, "Clear Skies", self, self.onStopRain)
    stopRainBtn:initialise(); stopRainBtn:instantiate()
    self:addChild(stopRainBtn)

    local startRainBtn = ISButton:new(x + wBtnW + 10, y, wBtnW, btnH, "Rain", self, self.onStartRain)
    startRainBtn:initialise(); startRainBtn:instantiate()
    self:addChild(startRainBtn)

    local stormBtn = ISButton:new(x + (wBtnW + 10) * 2, y, wBtnW, btnH, "Thunderstorm", self, self.onThunderstorm)
    stormBtn:initialise(); stormBtn:instantiate()
    self:addChild(stormBtn)

    local snowBtn = ISButton:new(x + (wBtnW + 10) * 3, y, wBtnW, btnH, "Snow", self, self.onSnow)
    snowBtn:initialise(); snowBtn:instantiate()
    self:addChild(snowBtn)
    y = y + btnH + 4

    local fogBtn = ISButton:new(x, y, wBtnW, btnH, "Heavy Fog", self, self.onFog)
    fogBtn:initialise(); fogBtn:instantiate()
    self:addChild(fogBtn)

    -- Temperature override
    local tempLbl = ISLabel:new(x + wBtnW + 10, y + 3, 20, "Temp (C):", 1, 1, 1, 1, UIFont.Small, true)
    self:addChild(tempLbl)
    self.tempEntry = ISTextEntryBox:new("20", x + wBtnW + 78, y, 40, btnH)
    self.tempEntry:initialise(); self.tempEntry:instantiate()
    self:addChild(self.tempEntry)
    local setTempBtn = ISButton:new(x + wBtnW + 124, y, 50, btnH, "Set", self, self.onSetTemperature)
    setTempBtn:initialise(); setTempBtn:instantiate()
    self:addChild(setTempBtn)
    y = y + btnH + 8

    -------------------------------------------------
    -- MAP REVEAL / FOG OF WAR
    -------------------------------------------------
    local lblMap = ISLabel:new(x, y, 20, "MAP & FOG OF WAR", 1, 1, 0.5, 1, UIFont.Medium, true)
    self:addChild(lblMap)
    y = y + 22

    local revealLbl = ISLabel:new(x, y + 3, 20, "Radius:", 1, 1, 1, 1, UIFont.Small, true)
    self:addChild(revealLbl)
    self.revealRadiusEntry = ISTextEntryBox:new("100", x + 55, y, 50, 22)
    self.revealRadiusEntry:initialise(); self.revealRadiusEntry:instantiate()
    self:addChild(self.revealRadiusEntry)

    local revealBtn = ISButton:new(x + 112, y, 100, 22, "Reveal Area", self, self.onRevealMap)
    revealBtn:initialise(); revealBtn:instantiate()
    revealBtn.borderColor = {r=0.4, g=0.8, b=0.4, a=1}
    self:addChild(revealBtn)

    local revealAllBtn = ISButton:new(x + 218, y, 100, 22, "Reveal All", self, self.onRevealFullMap)
    revealAllBtn:initialise(); revealAllBtn:instantiate()
    revealAllBtn.borderColor = {r=0.4, g=0.6, b=0.8, a=1}
    self:addChild(revealAllBtn)

    local resetFogBtn = ISButton:new(x + 324, y, 100, 22, "Reset Fog", self, self.onResetFog)
    resetFogBtn:initialise(); resetFogBtn:instantiate()
    resetFogBtn.borderColor = {r=0.8, g=0.4, b=0.4, a=1}
    self:addChild(resetFogBtn)
    y = y + 28

    -------------------------------------------------
    -- SEASON & EROSION
    -------------------------------------------------
    local lblSeason = ISLabel:new(x, y, 20, "SEASON & EROSION", 1, 1, 0.5, 1, UIFont.Medium, true)
    self:addChild(lblSeason)
    y = y + 22

    local seasons = {
        {"Spring", 3},
        {"Summer", 6},
        {"Fall",   9},
        {"Winter", 12},
    }
    for i, s in ipairs(seasons) do
        local sbtn = ISButton:new(x + (i - 1) * (wBtnW + 10), y, wBtnW, btnH, s[1], self, self.onSetSeason)
        sbtn:initialise(); sbtn:instantiate()
        sbtn.seasonMonth = s[2]
        sbtn.borderColor = {r=0.4, g=0.6, b=0.8, a=1}
        self:addChild(sbtn)
    end
    y = y + btnH + 4

    local erosionLbl = ISLabel:new(x, y + 3, 20, "Erosion:", 1, 1, 1, 1, UIFont.Small, true)
    self:addChild(erosionLbl)

    local resetErosionBtn = ISButton:new(x + 55, y, 90, 22, "Pristine", self, self.onResetErosion)
    resetErosionBtn:initialise(); resetErosionBtn:instantiate()
    resetErosionBtn.borderColor = {r=0.4, g=0.8, b=0.4, a=1}
    self:addChild(resetErosionBtn)

    local maxErosionBtn = ISButton:new(x + 150, y, 90, 22, "Overgrown", self, self.onMaxErosion)
    maxErosionBtn:initialise(); maxErosionBtn:instantiate()
    maxErosionBtn.borderColor = {r=0.4, g=0.6, b=0.2, a=1}
    self:addChild(maxErosionBtn)

    local erosionRadLbl = ISLabel:new(x + 250, y + 3, 20, "Radius:", 1, 1, 1, 1, UIFont.Small, true)
    self:addChild(erosionRadLbl)
    self.erosionRadiusEntry = ISTextEntryBox:new("30", x + 300, y, 40, 22)
    self.erosionRadiusEntry:initialise(); self.erosionRadiusEntry:instantiate()
    self:addChild(self.erosionRadiusEntry)

    self.seasonLabel = ISLabel:new(x + 350, y + 3, 20, "", 0.7, 0.7, 0.7, 1, UIFont.Small, true)
    self:addChild(self.seasonLabel)
    y = y + 28

    -------------------------------------------------
    -- META EVENTS
    -------------------------------------------------
    local lbl3 = ISLabel:new(x, y, 20, "EVENTS & SOUNDS", 1, 1, 0.5, 1, UIFont.Medium, true)
    self:addChild(lbl3)
    y = y + 22

    local halfBtnW = math.floor((w - 20) / 3)

    local heliBtn = ISButton:new(x, y, halfBtnW, btnH, "Helicopter Event", self, self.onHelicopterEvent)
    heliBtn:initialise(); heliBtn:instantiate()
    heliBtn.borderColor = {r=0.8, g=0.4, b=0.4, a=1}
    self:addChild(heliBtn)

    local alarmBtn = ISButton:new(x + halfBtnW + 10, y, halfBtnW, btnH, "Trigger Alarm", self, self.onTriggerAlarm)
    alarmBtn:initialise(); alarmBtn:instantiate()
    self:addChild(alarmBtn)

    local gunshotBtn = ISButton:new(x + (halfBtnW + 10) * 2, y, halfBtnW, btnH, "Gunshot Sound", self, self.onGunshotSound)
    gunshotBtn:initialise(); gunshotBtn:instantiate()
    self:addChild(gunshotBtn)
    y = y + btnH + 8

    -------------------------------------------------
    -- MUSIC & AMBIANCE PLAYER
    -------------------------------------------------
    local lblMusic = ISLabel:new(x, y, 20, "MUSIC & AMBIANCE", 1, 1, 0.5, 1, UIFont.Medium, true)
    self:addChild(lblMusic)
    y = y + 22

    local musicSearchLbl = ISLabel:new(x, y + 3, 20, "Search:", 1, 1, 1, 1, UIFont.Small, true)
    self:addChild(musicSearchLbl)
    self.musicSearchEntry = ISTextEntryBox:new("", x + 50, y, 200, 22)
    self.musicSearchEntry:initialise(); self.musicSearchEntry:instantiate()
    self:addChild(self.musicSearchEntry)

    local musicFilterBtn = ISButton:new(x + 258, y, 60, 22, "Filter", self, self.onFilterMusic)
    musicFilterBtn:initialise(); musicFilterBtn:instantiate()
    self:addChild(musicFilterBtn)
    y = y + 26

    self.musicList = ISScrollingListBox:new(x, y, w, 70)
    self.musicList:initialise(); self.musicList:instantiate()
    self.musicList.itemheight = 18
    self.musicList.font = UIFont.Small
    self.musicList.drawBorder = true
    self:addChild(self.musicList)

    -- Populate with game sounds
    local defaultSounds = {
        "zombie_male_attack", "zombie_female_attack",
        "zombie_male_idle", "zombie_female_idle",
        "gunshot_shotgun", "gunshot_pistol", "gunshot_rifle",
        "DoorOpen", "DoorClose", "DoorBreak", "WindowSmash",
        "ThunderClose", "ThunderFar", "RainHeavy", "RainLight",
        "WindStrong", "WindLight",
        "DogBark", "CatMeow", "BirdSong",
        "FireBurning", "FootstepGrass", "FootstepWood",
        "CarEngine", "CarHorn", "CarCrash",
        "AlarmClock", "SmokeAlarm", "PhoneRing",
        "HelicopterFlyover", "AirRaidSiren",
        "Eating", "Drinking",
        "ZombieEating", "ZombieBanging",
        "MetalDoorBreak", "GlassBreak",
        "GeneratorRunning", "CricketChirping",
    }
    self._allMusicItems = defaultSounds
    for _, snd in ipairs(defaultSounds) do
        self.musicList:addItem(snd, snd)
    end
    y = y + 74

    local playBtn = ISButton:new(x, y, halfBtnW, btnH, "Play Sound", self, self.onPlaySound)
    playBtn:initialise(); playBtn:instantiate()
    playBtn.borderColor = {r=0.4, g=0.8, b=0.4, a=1}
    self:addChild(playBtn)

    local stopBtn = ISButton:new(x + halfBtnW + 10, y, halfBtnW, btnH, "Stop All Sounds", self, self.onStopAllSounds)
    stopBtn:initialise(); stopBtn:instantiate()
    stopBtn.borderColor = {r=0.8, g=0.4, b=0.4, a=1}
    self:addChild(stopBtn)

    local customSndLbl = ISLabel:new(x + (halfBtnW + 10) * 2, y + 3, 20, "Custom:", 1, 1, 1, 1, UIFont.Small, true)
    self:addChild(customSndLbl)
    self.customSoundEntry = ISTextEntryBox:new("", x + (halfBtnW + 10) * 2 + 50, y, halfBtnW - 50, 22)
    self.customSoundEntry:initialise(); self.customSoundEntry:instantiate()
    self:addChild(self.customSoundEntry)
    y = y + btnH + 8

    -------------------------------------------------
    -- TELEPORT
    -------------------------------------------------
    local lbl4 = ISLabel:new(x, y, 20, "TELEPORT", 1, 1, 0.5, 1, UIFont.Medium, true)
    self:addChild(lbl4)
    y = y + 22

    -- Coordinate entry
    local xLbl = ISLabel:new(x, y + 3, 20, "X:", 1, 1, 1, 1, UIFont.Small, true)
    self:addChild(xLbl)
    self.teleX = ISTextEntryBox:new("0", x + 18, y, 70, 22)
    self.teleX:initialise(); self.teleX:instantiate()
    self:addChild(self.teleX)

    local yLbl = ISLabel:new(x + 96, y + 3, 20, "Y:", 1, 1, 1, 1, UIFont.Small, true)
    self:addChild(yLbl)
    self.teleY = ISTextEntryBox:new("0", x + 114, y, 70, 22)
    self.teleY:initialise(); self.teleY:instantiate()
    self:addChild(self.teleY)

    local teleBtn = ISButton:new(x + 192, y, 80, 22, "Teleport", self, self.onTeleport)
    teleBtn:initialise(); teleBtn:instantiate()
    teleBtn.borderColor = {r=0.4, g=0.4, b=0.8, a=1}
    self:addChild(teleBtn)
    y = y + 26

    -- POI category filter
    local catLbl = ISLabel:new(x, y + 2, 20, "Region:", 1, 1, 1, 1, UIFont.Small, true)
    self:addChild(catLbl)
    self.poiCatButtons = {}
    self.poiCatY = y
    self.selectedPOICat = "All"
    y = y + 20

    -- Search + Teleport to POI
    local searchLbl = ISLabel:new(x, y + 3, 20, "Search:", 1, 1, 1, 1, UIFont.Small, true)
    self:addChild(searchLbl)
    self.poiSearchField = ISTextEntryBox:new("", x + 55, y, w - 205, 22)
    self.poiSearchField:initialise(); self.poiSearchField:instantiate()
    self:addChild(self.poiSearchField)

    local telePOIBtn = ISButton:new(x + w - 140, y, 80, 22, "Go to POI", self, self.onTeleportPOI)
    telePOIBtn:initialise(); telePOIBtn:instantiate()
    telePOIBtn.borderColor = {r=0.4, g=0.4, b=0.8, a=1}
    self:addChild(telePOIBtn)

    local saveCurBtn = ISButton:new(x + w - 55, y, 55, 22, "Save", self, self.onSavePosition)
    saveCurBtn:initialise(); saveCurBtn:instantiate()
    self:addChild(saveCurBtn)
    y = y + 26

    -- GPS Waypoint
    local gpsLbl = ISLabel:new(x, y + 2, 20, "GPS:", 1, 1, 1, 1, UIFont.Small, true)
    self:addChild(gpsLbl)
    local gpsHereBtn = ISButton:new(x + 35, y, 95, 22, "Mark Here", self, self.onGPSMarkHere)
    gpsHereBtn:initialise(); gpsHereBtn:instantiate()
    gpsHereBtn.borderColor = {r=0.4, g=0.8, b=0.4, a=1}
    self:addChild(gpsHereBtn)
    local gpsPOIBtn = ISButton:new(x + 135, y, 115, 22, "Mark Selected POI", self, self.onGPSMarkPOI)
    gpsPOIBtn:initialise(); gpsPOIBtn:instantiate()
    self:addChild(gpsPOIBtn)
    local gpsClearBtn = ISButton:new(x + 255, y, 80, 22, "Clear GPS", self, self.onGPSClear)
    gpsClearBtn:initialise(); gpsClearBtn:instantiate()
    gpsClearBtn.borderColor = {r=0.8, g=0.4, b=0.4, a=1}
    self:addChild(gpsClearBtn)
    y = y + 26

    -- POI list
    local poiListH = math.max(self.height - y - 74, 60)
    self.poiList = ISScrollingListBox:new(x, y, w, poiListH)
    self.poiList:initialise(); self.poiList:instantiate()
    self.poiList.drawBorder = true
    self.poiList.backgroundColor = {r=0, g=0, b=0, a=0.5}
    self:addChild(self.poiList)
    y = y + poiListH + 4

    -- Saved locations row
    local saveBtnW3 = math.floor((w - 20) / 3)
    local loadSavedBtn = ISButton:new(x, y, saveBtnW3, btnH, "Go to Saved", self, self.onLoadPosition)
    loadSavedBtn:initialise(); loadSavedBtn:instantiate()
    loadSavedBtn.borderColor = {r=0.4, g=0.4, b=0.8, a=1}
    self:addChild(loadSavedBtn)

    local delSavedBtn = ISButton:new(x + saveBtnW3 + 10, y, saveBtnW3, btnH, "Delete Saved", self, self.onDeletePosition)
    delSavedBtn:initialise(); delSavedBtn:instantiate()
    delSavedBtn.borderColor = {r=0.8, g=0.4, b=0.4, a=1}
    self:addChild(delSavedBtn)

    local loadFileBtn = ISButton:new(x + (saveBtnW3 + 10) * 2, y, saveBtnW3, btnH, "Reload Saved", self, self.onReloadSaved)
    loadFileBtn:initialise(); loadFileBtn:instantiate()
    self:addChild(loadFileBtn)
    y = y + btnH + 4

    -- Current position display
    self.posLabel = ISLabel:new(x, self.height - 24, 20, "Position: ...", 0.7, 0.7, 0.7, 1, UIFont.Small, true)
    self:addChild(self.posLabel)

    self.lastPOISearch = ""
    self.lastPOICat = "All"
    self.poiInitDone = false
end

-------------------------------------------------
-- Callbacks
-------------------------------------------------
function SCWorldTab:onSetTime(button)
    if button and button.hour then
        getGameTime():setTimeOfDay(button.hour)
    end
end

function SCWorldTab:onSetAMPM(button)
    self.selectedAMPM = button.ampm or "AM"
    if self.selectedAMPM == "AM" then
        self.amBtn.borderColor = {r=0.4, g=0.8, b=0.4, a=1}
        self.pmBtn.borderColor = {r=0.4, g=0.4, b=0.4, a=1}
    else
        self.amBtn.borderColor = {r=0.4, g=0.4, b=0.4, a=1}
        self.pmBtn.borderColor = {r=0.4, g=0.8, b=0.4, a=1}
    end
end

function SCWorldTab:onSetPreciseTime()
    local h = tonumber(self.hourEntry:getText()) or 12
    local m = tonumber(self.minuteEntry:getText()) or 0
    h = math.max(1, math.min(12, h))
    m = math.max(0, math.min(59, m))
    -- Convert 12-hour to 24-hour
    if self.selectedAMPM == "AM" then
        if h == 12 then h = 0 end
    else
        if h ~= 12 then h = h + 12 end
    end
    -- setTimeOfDay uses float where decimal = fraction of hour
    local timeFloat = h + (m / 60.0)
    getGameTime():setTimeOfDay(timeFloat)
end

function SCWorldTab:onFreezeToggle(index, selected)
    SuperCheat.toggles.freezeTime = selected
    if selected then
        SuperCheat.frozenTimeHour = getGameTime():getTimeOfDay()
    end
end

function SCWorldTab:onSetDate()
    local day = tonumber(self.dayEntry:getText()) or 1
    local month = tonumber(self.monthEntry:getText()) or 7
    day = math.max(1, math.min(31, day))
    month = math.max(1, math.min(12, month))
    local gt = getGameTime()
    gt:setMonth(month - 1) -- PZ months are 0-indexed
    gt:setDay(day - 1)     -- PZ days are 0-indexed
end

function SCWorldTab:onSetGameSpeed(button)
    local val = button.speedVal or 1
    if val == 0 then
        setGameSpeed(0)
    elseif val == 1 then
        setGameSpeed(1)
        getGameTime():setMultiplier(1)
    elseif val == 3 then
        setGameSpeed(2)
        getGameTime():setMultiplier(5)
    elseif val == 5 then
        setGameSpeed(3)
        getGameTime():setMultiplier(20)
    elseif val == 10 then
        setGameSpeed(3)
        getGameTime():setMultiplier(40)
    elseif val >= 50 then
        setGameSpeed(3)
        getGameTime():setMultiplier(40)
    end
end

function SCWorldTab:onStopRain()
    local cm = getClimateManager()
    if cm then
        cm:stopWeatherAndThunder()
    end
end

function SCWorldTab:onStartRain()
    local cm = getClimateManager()
    if cm then
        cm:triggerCustomWeatherStage(3, 48)
    end
end

function SCWorldTab:onThunderstorm()
    local cm = getClimateManager()
    if cm then
        cm:triggerCustomWeatherStage(3, 48)
    end
end

function SCWorldTab:onSnow()
    local cm = getClimateManager()
    if cm then
        cm:triggerCustomWeatherStage(7, 48)
    end
end

function SCWorldTab:onFog()
    local cm = getClimateManager()
    if cm then
        cm:triggerCustomWeatherStage(8, 48)
    end
end

function SCWorldTab:onSetTemperature()
    local val = tonumber(self.tempEntry:getText()) or 20
    val = math.max(-40, math.min(60, val))
    local player = getPlayer()
    if player then
        player:setTemperature(val)
    end
end

function SCWorldTab:onHelicopterEvent()
    if testHelicopter then
        testHelicopter()
    end
end

function SCWorldTab:onTriggerAlarm()
    local player = getPlayer()
    if not player then return end
    local sq = player:getCurrentSquare()
    if sq and sq:getBuilding() then
        local building = sq:getBuilding()
        building:setHasBeenVisited(false)
        building:setAlarm(true)
    end
end

function SCWorldTab:onGunshotSound()
    local player = getPlayer()
    if not player then return end
    addSound(player, player:getX(), player:getY(), player:getZ(), 80, 80)
end

function SCWorldTab:onFilterMusic()
    local filter = string.lower(self.musicSearchEntry:getText() or "")
    self.musicList:clear()
    for _, snd in ipairs(self._allMusicItems) do
        if filter == "" or string.find(string.lower(snd), filter, 1, true) then
            self.musicList:addItem(snd, snd)
        end
    end
end

-- Helper: try multiple sound APIs for B42.16+ compatibility
function SCWorldTab:playSoundCompat(sndName)
    local player = getPlayer()
    if not player then return end
    local played = false
    -- Try player:playSound first (most reliable in B42.16+)
    pcall(function()
        player:playSound(sndName)
        played = true
    end)
    -- Also try world sound for positional audio
    pcall(function()
        local sq = player:getCurrentSquare()
        if sq then
            getSoundManager():PlayWorldSound(sndName, sq, 0, 10, 1, false)
        end
    end)
    -- Fallback: original 6-arg signature
    if not played then
        pcall(function()
            getSoundManager():PlayWorldSound(sndName, false, player:getCurrentSquare(), 0, 1, 1)
        end)
    end
end

function SCWorldTab:onPlaySound()
    local player = getPlayer()
    if not player then return end

    -- Check custom entry first
    local customSnd = self.customSoundEntry:getText()
    if customSnd and customSnd ~= "" then
        self:playSoundCompat(customSnd)
        return
    end

    -- Otherwise play selected from list
    local idx = self.musicList.selected
    if not idx or idx < 1 or not self.musicList.items[idx] then return end
    local sndName = self.musicList.items[idx].item
    self:playSoundCompat(sndName)
end

function SCWorldTab:onStopAllSounds()
    pcall(function()
        getSoundManager():stopEverySound()
    end)
end

function SCWorldTab:onTeleport()
    local player = getPlayer()
    if not player then return end
    local tx = tonumber(self.teleX:getText()) or 0
    local ty = tonumber(self.teleY:getText()) or 0
    player:setX(tx)
    player:setY(ty)
    player:setZ(0)
    player:setLx(tx)
    player:setLy(ty)
    player:setLz(0)
end

function SCWorldTab:onTeleportPOI()
    local idx = self.poiList.selected
    if not idx or idx < 1 or not self.poiList.items[idx] then return end
    local loc = self.poiList.items[idx].item
    local player = getPlayer()
    if player and loc then
        player:setX(loc.x)
        player:setY(loc.y)
        player:setZ(loc.z or 0)
        player:setLx(loc.x)
        player:setLy(loc.y)
        player:setLz(loc.z or 0)
    end
end

function SCWorldTab:onSavePosition()
    local player = getPlayer()
    if not player then return end
    local px = math.floor(player:getX())
    local py = math.floor(player:getY())
    local pz = math.floor(player:getZ())
    local name = string.format("Saved %d (%d, %d)", #SuperCheat.savedLocations + 1, px, py)
    table.insert(SuperCheat.savedLocations, {name = name, x = px, y = py, z = pz})
    self:saveToDisk()
    self:filterPOIList()
end

function SCWorldTab:onLoadPosition()
    -- Search saved locations in the current list
    local idx = self.poiList.selected
    if not idx or idx < 1 or not self.poiList.items[idx] then return end
    local loc = self.poiList.items[idx].item
    local player = getPlayer()
    if player and loc then
        player:setX(loc.x)
        player:setY(loc.y)
        player:setZ(loc.z or 0)
        player:setLx(loc.x)
        player:setLy(loc.y)
        player:setLz(loc.z or 0)
    end
end

function SCWorldTab:onDeletePosition()
    local idx = self.poiList.selected
    if not idx or idx < 1 or not self.poiList.items[idx] then return end
    local loc = self.poiList.items[idx].item
    if not loc or not loc.saved then return end
    -- Find and remove from savedLocations
    for i, sl in ipairs(SuperCheat.savedLocations) do
        if sl.x == loc.x and sl.y == loc.y and sl.name == loc.name then
            table.remove(SuperCheat.savedLocations, i)
            break
        end
    end
    self:saveToDisk()
    self:filterPOIList()
end

function SCWorldTab:onReloadSaved()
    self:loadFromDisk()
    self:filterPOIList()
end

-------------------------------------------------
-- POI List Filtering
-------------------------------------------------
function SCWorldTab:buildPOICatButtons()
    -- Remove old buttons
    if self.poiCatButtons then
        for _, btn in ipairs(self.poiCatButtons) do
            self:removeChild(btn)
        end
    end
    self.poiCatButtons = {}

    local catNames = SCLocations.getCategoryNames()
    table.insert(catNames, "Saved")

    local bx = 20 + 55
    local by = self.poiCatY
    local maxX = self.width - 40

    for _, cat in ipairs(catNames) do
        local textW = getTextManager():MeasureStringX(UIFont.Small, cat)
        local btnW = math.max(35, textW + 10)
        if bx + btnW > maxX then
            bx = 20 + 55
            by = by + 18
        end
        local btn = ISButton:new(bx, by, btnW, 16, cat, self, self.onPOICatFilter)
        btn:initialise(); btn:instantiate()
        btn.catName = cat
        if cat == self.selectedPOICat then
            btn.borderColor = {r=0.4, g=0.8, b=0.4, a=1}
        end
        self:addChild(btn)
        table.insert(self.poiCatButtons, btn)
        bx = bx + btnW + 3
    end
end

function SCWorldTab:onPOICatFilter(button)
    self.selectedPOICat = button.catName or "All"
    for _, btn in ipairs(self.poiCatButtons) do
        if btn.catName == self.selectedPOICat then
            btn.borderColor = {r=0.4, g=0.8, b=0.4, a=1}
        else
            btn.borderColor = {r=0.4, g=0.4, b=0.4, a=1}
        end
    end
    self:filterPOIList()
end

function SCWorldTab:filterPOIList()
    self.poiList:clear()
    local search = string.lower(self.poiSearchField:getText() or "")
    local cat = self.selectedPOICat

    if cat == "All" or cat ~= "Saved" then
        -- Show POI locations
        for _, region in ipairs(SCLocations.data) do
            local matchCat = (cat == "All") or (region.name == cat)
            if matchCat then
                for _, loc in ipairs(region.locations) do
                    if search == "" or string.find(string.lower(loc.name), search, 1, true)
                        or string.find(string.lower(region.name), search, 1, true) then
                        local display = string.format("[%s] %s  (%d, %d)", region.name, loc.name, loc.x, loc.y)
                        self.poiList:addItem(display, {name = loc.name, x = loc.x, y = loc.y, z = loc.z or 0, region = region.name})
                    end
                end
            end
        end
    end

    -- Always show saved locations when category is "All" or "Saved"
    if cat == "All" or cat == "Saved" then
        for _, sl in ipairs(SuperCheat.savedLocations) do
            if search == "" or string.find(string.lower(sl.name), search, 1, true) then
                local display = string.format("[Saved] %s  (%d, %d)", sl.name, sl.x, sl.y)
                self.poiList:addItem(display, {name = sl.name, x = sl.x, y = sl.y, z = sl.z or 0, saved = true})
            end
        end
    end
end

-------------------------------------------------
-- File-persistent saved locations
-------------------------------------------------
function SCWorldTab:getSaveFilePath()
    return "SuperCheat_SavedLocations.lua"
end

function SCWorldTab:saveToDisk()
    local path = self:getSaveFilePath()
    local file = getFileWriter(path, true, false)
    if not file then return end
    file:write("return {\n")
    for _, loc in ipairs(SuperCheat.savedLocations) do
        file:write(string.format("  {name=%q, x=%d, y=%d, z=%d},\n", loc.name, loc.x, loc.y, loc.z or 0))
    end
    file:write("}\n")
    file:close()
end

function SCWorldTab:loadFromDisk()
    local path = self:getSaveFilePath()
    local reader = getFileReader(path, false)
    if not reader then return end
    local lines = {}
    local line = reader:readLine()
    while line do
        table.insert(lines, line)
        line = reader:readLine()
    end
    reader:close()
    local code = table.concat(lines, "\n")
    local fn = loadstring(code)
    if fn then
        local ok, data = pcall(fn)
        if ok and type(data) == "table" then
            SuperCheat.savedLocations = data
        end
    end
end

function SCWorldTab:prerender()
    ISPanel.prerender(self)
    -- Initialize POI list on first render
    if not self.poiInitDone then
        self.poiInitDone = true
        self:loadFromDisk()
        self:buildPOICatButtons()
        self:filterPOIList()
    end
    -- Sync freezeTime toggle on first render
    if not self._synced then
        self._synced = true
        self.freezeTickBox:setSelected(1, SuperCheat.toggles.freezeTime == true)
        local player = getPlayer()
        if player then
            local gt = getGameTime()
            self.dayEntry:setText(tostring(gt:getDay() + 1))
            self.monthEntry:setText(tostring(gt:getMonth() + 1))
            self.teleX:setText(tostring(math.floor(player:getX())))
            self.teleY:setText(tostring(math.floor(player:getY())))
            local tod = gt:getTimeOfDay()
            local hours24 = math.floor(tod)
            local minutes = math.floor((tod - hours24) * 60)
            local ampm = "AM"
            local hours12 = hours24
            if hours24 >= 12 then ampm = "PM" end
            if hours24 > 12 then hours12 = hours24 - 12 end
            if hours24 == 0 then hours12 = 12 end
            self.hourEntry:setText(tostring(hours12))
            self.minuteEntry:setText(string.format("%02d", minutes))
            self.selectedAMPM = ampm
            if ampm == "AM" then
                self.amBtn.borderColor = {r=0.4, g=0.8, b=0.4, a=1}
                self.pmBtn.borderColor = {r=0.4, g=0.4, b=0.4, a=1}
            else
                self.amBtn.borderColor = {r=0.4, g=0.4, b=0.4, a=1}
                self.pmBtn.borderColor = {r=0.4, g=0.8, b=0.4, a=1}
            end
        end
    end
    self._tick = (self._tick or 0) + 1
    -- POI search filtering
    local currentSearch = self.poiSearchField:getText() or ""
    if currentSearch ~= self.lastPOISearch or self.selectedPOICat ~= self.lastPOICat then
        self.lastPOISearch = currentSearch
        self.lastPOICat = self.selectedPOICat
        self:filterPOIList()
    end
    if self._tick % 30 == 0 and self.posLabel then
        local player = getPlayer()
        if player then
            local gt = getGameTime()
            local tod = gt:getTimeOfDay()
            local hours24 = math.floor(tod)
            local minutes = math.floor((tod - hours24) * 60)
            local ampm = "AM"
            local hours12 = hours24
            if hours24 >= 12 then ampm = "PM" end
            if hours24 > 12 then hours12 = hours24 - 12 end
            if hours24 == 0 then hours12 = 12 end
            self.posLabel.name = string.format("Pos: %.0f, %.0f, %.0f  |  Day %d, Month %d  |  %d:%02d %s",
                player:getX(), player:getY(), player:getZ(),
                gt:getDay() + 1, gt:getMonth() + 1, hours12, minutes, ampm)
            -- Update inline time display
            if self.timeDisplayLabel then
                self.timeDisplayLabel.name = string.format("Now: %d:%02d %s", hours12, minutes, ampm)
            end
            -- Season display
            if self.seasonLabel then
                local m = gt:getMonth() + 1
                local sName = "?"
                if m >= 3 and m <= 5 then sName = "Spring"
                elseif m >= 6 and m <= 8 then sName = "Summer"
                elseif m >= 9 and m <= 11 then sName = "Fall"
                else sName = "Winter" end
                self.seasonLabel.name = string.format("Season: %s (M%d)", sName, m)
            end
        end
    end
end

-------------------------------------------------
-- Map Reveal
-------------------------------------------------
function SCWorldTab:onRevealMap()
    local player = getPlayer()
    if not player then return end
    local cell = getCell()
    if not cell then return end
    local px, py = math.floor(player:getX()), math.floor(player:getY())
    local radius = tonumber(self.revealRadiusEntry:getText()) or 100
    radius = math.max(10, math.min(500, radius))
    -- Reveal by touching every 8th tile (chunk granularity) in radius
    for xx = px - radius, px + radius, 8 do
        for yy = py - radius, py + radius, 8 do
            pcall(function()
                local sq = cell:getGridSquare(xx, yy, 0)
                if sq then
                    local chunk = sq:getChunk()
                    if chunk then
                        pcall(function() chunk:setSquaresExplored(player:getPlayerNum()) end)
                    end
                end
            end)
        end
    end
end

function SCWorldTab:onRevealFullMap()
    local player = getPlayer()
    if not player then return end
    local cell = getCell()
    if not cell then return end
    local px, py = math.floor(player:getX()), math.floor(player:getY())
    -- Reveal a very large area (2000 tile radius = 500 chunks across)
    for xx = px - 2000, px + 2000, 8 do
        for yy = py - 2000, py + 2000, 8 do
            pcall(function()
                local sq = cell:getGridSquare(xx, yy, 0)
                if sq then
                    local chunk = sq:getChunk()
                    if chunk then
                        pcall(function() chunk:setSquaresExplored(player:getPlayerNum()) end)
                    end
                end
            end)
        end
    end
end

function SCWorldTab:onResetFog()
    local player = getPlayer()
    if not player then return end
    local cell = getCell()
    if not cell then return end
    local px, py = math.floor(player:getX()), math.floor(player:getY())
    for xx = px - 2000, px + 2000, 8 do
        for yy = py - 2000, py + 2000, 8 do
            pcall(function()
                local sq = cell:getGridSquare(xx, yy, 0)
                if sq then
                    local chunk = sq:getChunk()
                    if chunk then
                        pcall(function() chunk:setSquaresUnexplored(player:getPlayerNum()) end)
                    end
                end
            end)
        end
    end
end

-------------------------------------------------
-- Season & Erosion
-------------------------------------------------
function SCWorldTab:onSetSeason(button)
    local month = button.seasonMonth or 6
    local gt = getGameTime()
    gt:setMonth(month - 1) -- PZ months are 0-indexed
    -- Also adjust temperature to match season
    local temps = {[3]=10, [6]=28, [9]=15, [12]=-5}
    local temp = temps[month] or 20
    local cm = getClimateManager()
    if cm then
        pcall(function() cm:setDayLightStrength(month == 12 and 0.5 or 1.0) end)
    end
end

function SCWorldTab:onResetErosion()
    local player = getPlayer()
    if not player then return end
    local px, py, pz = math.floor(player:getX()), math.floor(player:getY()), math.floor(player:getZ())
    local radius = tonumber(self.erosionRadiusEntry:getText()) or 30
    radius = math.max(5, math.min(200, radius))
    local cell = getCell()
    for dx = -radius, radius do
        for dy = -radius, radius do
            local sq = cell:getGridSquare(px + dx, py + dy, pz)
            if sq then
                pcall(function()
                    local erosion = sq:getErosionData()
                    if erosion then
                        erosion:reset()
                    end
                end)
            end
        end
    end
end

function SCWorldTab:onMaxErosion()
    local player = getPlayer()
    if not player then return end
    local px, py, pz = math.floor(player:getX()), math.floor(player:getY()), math.floor(player:getZ())
    local radius = tonumber(self.erosionRadiusEntry:getText()) or 30
    radius = math.max(5, math.min(200, radius))
    local cell = getCell()
    for dx = -radius, radius do
        for dy = -radius, radius do
            local sq = cell:getGridSquare(px + dx, py + dy, pz)
            if sq then
                pcall(function()
                    local erosion = sq:getErosionData()
                    if erosion then
                        erosion:setStage(100)
                    end
                end)
            end
        end
    end
end

-------------------------------------------------
-- GPS Waypoint
-------------------------------------------------
function SCWorldTab:onGPSMarkHere()
    local player = getPlayer()
    if not player then return end
    local px = math.floor(player:getX())
    local py = math.floor(player:getY())
    local pz = math.floor(player:getZ())
    SuperCheat.setGPSWaypoint(px, py, pz, string.format("Marked (%d, %d)", px, py))
end

function SCWorldTab:onGPSMarkPOI()
    local idx = self.poiList.selected
    if not idx or idx < 1 or not self.poiList.items[idx] then return end
    local loc = self.poiList.items[idx].item
    if loc then
        SuperCheat.setGPSWaypoint(loc.x, loc.y, loc.z or 0, loc.name or "POI")
    end
end

function SCWorldTab:onGPSClear()
    SuperCheat.clearGPSWaypoint()
end

function SCWorldTab:setVisible(visible)
    ISPanel.setVisible(self, visible)
    if visible then self._synced = false end
end
