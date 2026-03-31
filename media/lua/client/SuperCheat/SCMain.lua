--[[
    Brine's Cheat Engine - Core Module
    Manages global state, tick handler for active cheats, and keybind.
    Configurable keybind (default: none) + right-click context menu.
]]

require "ISUI/ISPanel"

SuperCheat = SuperCheat or {}

-- All toggleable cheat states
SuperCheat.toggles = {
    -- Player
    godMode = false,
    infiniteStamina = false,
    noHunger = false,
    noThirst = false,
    noFatigue = false,
    noBoredom = false,
    noUnhappiness = false,
    noPain = false,
    noStress = false,
    invisible = false,
    ghostMode = false,
    speedBoost = false,
    unlimitedCarry = false,
    nightVision = false,
    preventDeath = false,
    -- Combat
    infiniteAmmo = false,
    oneHitKill = false,
    infiniteDurability = false,
    noRecoil = false,
    -- Vehicle
    infiniteFuel = false,
    vehicleGodMode = false,
    -- Zombie
    zombiesIgnore = false,
    zombieFreeze = false,
    safeBubble = false,
    -- World
    freezeTime = false,
    infinitePower = false,
    infiniteWater = false,
    -- Creative
    freeBuild = false,
    -- Extra
    instantActions = false,
    flyMode = false,
    mechanicsCheat = false,
}

SuperCheat.speedMultiplier = 3.0
SuperCheat.frozenTimeHour = 12
SuperCheat.xpMultiplier = 1.0
SuperCheat.vehicleSpeedMult = 1.0
SuperCheat.safeBubbleRadius = 30
SuperCheat.ui = nil
SuperCheat.savedLocations = {}
SuperCheat._vehicleSelectMode = false
SuperCheat._vehicleSelectTab = nil
SuperCheat._zombiePaintMode = false
SuperCheat._fireBrushMode = false
SuperCheat._deleteBrushMode = false
SuperCheat._animalPaintMode = false
SuperCheat._animalType = "rabbit"
SuperCheat.flyAltitude = 0
SuperCheat._origAdjustMaxTime = nil
SuperCheat._tilePaintMode = false
SuperCheat._tilePaintSprite = ""
SuperCheat.gpsWaypoint = nil
SuperCheat.gpsPanel = nil
SuperCheat._inspectorMode = false
SuperCheat._inspectorPanel = nil
SuperCheat._statsPanel = nil
SuperCheat._statsTracking = false
SuperCheat._statsData = {
    zombieKills = 0,
    distWalked = 0,
    itemsLooted = 0,
    sessionStart = 0,
    lastX = 0,
    lastY = 0,
}

-------------------------------------------------
-- GPS Waypoint Overlay
-------------------------------------------------
SCGPSOverlay = ISPanel:derive("SCGPSOverlay")

function SCGPSOverlay:new(x, y, w, h)
    local o = ISPanel.new(self, x, y, w, h)
    o.backgroundColor = {r=0, g=0, b=0, a=0.6}
    o.borderColor = {r=0.4, g=0.8, b=0.4, a=0.8}
    o.moveWithMouse = true
    return o
end

function SCGPSOverlay:prerender()
    ISPanel.prerender(self)
    local player = getPlayer()
    if not player or not SuperCheat.gpsWaypoint then
        self:setVisible(false)
        return
    end
    local wp = SuperCheat.gpsWaypoint
    local dx = wp.x - player:getX()
    local dy = wp.y - player:getY()
    local dist = math.sqrt(dx * dx + dy * dy)
    local angle = math.atan2(-dy, dx) * 180 / math.pi
    if angle < 0 then angle = angle + 360 end
    local dir
    if angle >= 337.5 or angle < 22.5 then dir = "E"
    elseif angle < 67.5 then dir = "NE"
    elseif angle < 112.5 then dir = "N"
    elseif angle < 157.5 then dir = "NW"
    elseif angle < 202.5 then dir = "W"
    elseif angle < 247.5 then dir = "SW"
    elseif angle < 292.5 then dir = "S"
    else dir = "SE" end
    local arrows = {N="^", NE="/", E=">", SE="\\", S="v", SW="/", W="<", NW="\\"}
    local nameText = wp.name or "Waypoint"
    local distText = string.format("%.0f tiles  %s %s", dist, arrows[dir] or ">", dir)
    self:drawText(nameText, 8, 4, 0.4, 1, 0.4, 1, UIFont.Small)
    self:drawText(distText, 8, 20, 1, 1, 1, 1, UIFont.Small)
end

function SCGPSOverlay:onMouseDown(x, y)
    self.dragStartX = x
    self.dragStartY = y
    self.dragging = true
    return true
end

function SCGPSOverlay:onMouseMove(dx, dy)
    if self.dragging then
        self:setX(self:getX() + dx)
        self:setY(self:getY() + dy)
    end
end

function SCGPSOverlay:onMouseUp(x, y)
    self.dragging = false
    return true
end

function SuperCheat.showGPS()
    if not SuperCheat.gpsPanel then
        SuperCheat.gpsPanel = SCGPSOverlay:new(10, 10, 220, 40)
        SuperCheat.gpsPanel:initialise()
        SuperCheat.gpsPanel:addToUIManager()
    end
    SuperCheat.gpsPanel:setVisible(true)
end

function SuperCheat.hideGPS()
    if SuperCheat.gpsPanel then
        SuperCheat.gpsPanel:setVisible(false)
    end
end

function SuperCheat.setGPSWaypoint(x, y, z, name)
    SuperCheat.gpsWaypoint = {x = x, y = y, z = z or 0, name = name or "Waypoint"}
    SuperCheat.showGPS()
end

function SuperCheat.clearGPSWaypoint()
    SuperCheat.gpsWaypoint = nil
    SuperCheat.hideGPS()
end

-------------------------------------------------
-- Object Inspector Popup
-------------------------------------------------
SCInspectorPanel = ISPanel:derive("SCInspectorPanel")

function SCInspectorPanel:new(x, y, w, h)
    local o = ISPanel.new(self, x, y, w, h)
    o.backgroundColor = {r=0, g=0, b=0, a=0.85}
    o.borderColor = {r=0.8, g=0.6, b=0.2, a=1}
    o.moveWithMouse = true
    o.lines = {}
    return o
end

function SCInspectorPanel:createChildren()
    ISPanel.createChildren(self)
    local closeBtn = ISButton:new(self.width - 22, 2, 20, 18, "X", self, self.onClose)
    closeBtn:initialise(); closeBtn:instantiate()
    closeBtn.borderColor = {r=0.8, g=0.4, b=0.4, a=1}
    self:addChild(closeBtn)
end

function SCInspectorPanel:onClose()
    self:setVisible(false)
    self:removeFromUIManager()
    SuperCheat._inspectorPanel = nil
end

function SCInspectorPanel:prerender()
    ISPanel.prerender(self)
    self:drawText("OBJECT INSPECTOR", 8, 2, 0.8, 0.6, 0.2, 1, UIFont.Small)
    local lineY = 20
    for _, line in ipairs(self.lines) do
        self:drawText(line, 8, lineY, 0.9, 0.9, 0.9, 1, UIFont.Small)
        lineY = lineY + 16
    end
end

function SCInspectorPanel:onMouseDown(x, y)
    self.dragStartX = x
    self.dragStartY = y
    self.dragging = true
    return true
end

function SCInspectorPanel:onMouseMove(dx, dy)
    if self.dragging then
        self:setX(self:getX() + dx)
        self:setY(self:getY() + dy)
    end
end

function SCInspectorPanel:onMouseUp(x, y)
    self.dragging = false
    return true
end

function SuperCheat.showInspector(lines)
    if SuperCheat._inspectorPanel then
        SuperCheat._inspectorPanel:setVisible(false)
        SuperCheat._inspectorPanel:removeFromUIManager()
    end
    local lineCount = #lines
    local h = math.max(60, 24 + lineCount * 16)
    local w = 380
    local sw = getCore():getScreenWidth()
    local panel = SCInspectorPanel:new(sw - w - 20, 60, w, h)
    panel.lines = lines
    panel:initialise()
    panel:addToUIManager()
    panel:setVisible(true)
    SuperCheat._inspectorPanel = panel
end

function SuperCheat.inspectSquare(worldX, worldY, worldZ)
    local cell = getCell()
    if not cell then return end
    local sq = cell:getGridSquare(math.floor(worldX), math.floor(worldY), math.floor(worldZ))
    if not sq then return end

    local lines = {}
    table.insert(lines, string.format("Pos: %d, %d, %d", math.floor(worldX), math.floor(worldY), math.floor(worldZ)))

    local floor = sq:getFloor()
    if floor and floor:getSprite() then
        table.insert(lines, "Floor: " .. (floor:getSprite():getName() or "?"))
    end

    local objCount = sq:getObjects():size()
    table.insert(lines, string.format("Objects on tile: %d", objCount))

    for i = 0, objCount - 1 do
        local obj = sq:getObjects():get(i)
        if obj then
            local className = "IsoObject"
            if instanceof(obj, "IsoDoor") then className = "IsoDoor"
            elseif instanceof(obj, "IsoWindow") then className = "IsoWindow"
            elseif instanceof(obj, "IsoThumpable") then className = "IsoThumpable"
            elseif instanceof(obj, "IsoFire") then className = "IsoFire"
            elseif instanceof(obj, "IsoGenerator") then
                className = "IsoGenerator"
            end

            local sprite = obj:getSprite()
            local spriteName = sprite and sprite:getName() or "none"
            local line = string.format("  [%d] %s  sprite=%s", i, className, spriteName)
            table.insert(lines, line)

            -- Health if available
            pcall(function()
                local hp = obj:getHealth()
                if hp and hp > 0 then
                    table.insert(lines, string.format("       health=%d", hp))
                end
            end)

            -- ModData
            pcall(function()
                local md = obj:getModData()
                if md then
                    local count = 0
                    for k, v in pairs(md) do
                        if count < 5 then
                            table.insert(lines, string.format("       md.%s = %s", tostring(k), tostring(v)))
                            count = count + 1
                        end
                    end
                    if count >= 5 then
                        table.insert(lines, "       ... (more modData)")
                    end
                end
            end)

            -- Properties
            pcall(function()
                if sprite then
                    local props = sprite:getProperties()
                    if props then
                        local propCount = 0
                        local flagsList = props:getFlagsList()
                        if flagsList and flagsList:size() > 0 then
                            local flags = {}
                            for f = 0, math.min(flagsList:size() - 1, 4) do
                                table.insert(flags, tostring(flagsList:get(f)))
                            end
                            table.insert(lines, "       flags: " .. table.concat(flags, ", "))
                        end
                    end
                end
            end)
        end
    end

    -- Zombies on square
    local movingObjs = sq:getMovingObjects()
    if movingObjs and movingObjs:size() > 0 then
        local zombieCount = 0
        for m = 0, movingObjs:size() - 1 do
            local mo = movingObjs:get(m)
            if mo and instanceof(mo, "IsoZombie") then
                zombieCount = zombieCount + 1
            end
        end
        if zombieCount > 0 then
            table.insert(lines, string.format("Zombies here: %d", zombieCount))
        end
    end

    SuperCheat.showInspector(lines)
end

-------------------------------------------------
-- Kill Counter / Stats Dashboard Overlay
-------------------------------------------------
SCStatsOverlay = ISPanel:derive("SCStatsOverlay")

function SCStatsOverlay:new(x, y, w, h)
    local o = ISPanel.new(self, x, y, w, h)
    o.backgroundColor = {r=0, g=0, b=0, a=0.7}
    o.borderColor = {r=0.4, g=0.6, b=0.8, a=0.8}
    o.moveWithMouse = true
    return o
end

function SCStatsOverlay:prerender()
    ISPanel.prerender(self)
    local d = SuperCheat._statsData

    self:drawText("STATS DASHBOARD", 8, 2, 0.4, 0.6, 1, 1, UIFont.Small)
    self:drawText(string.format("Zombie Kills:  %d", d.zombieKills), 8, 20, 1, 1, 1, 1, UIFont.Small)
    self:drawText(string.format("Dist Walked:   %.0f tiles", d.distWalked), 8, 36, 1, 1, 1, 1, UIFont.Small)
    self:drawText(string.format("Items Looted:  %d", d.itemsLooted), 8, 52, 1, 1, 1, 1, UIFont.Small)

    local elapsed = os.time() - d.sessionStart
    local mins = math.floor(elapsed / 60)
    local hrs = math.floor(mins / 60)
    mins = mins % 60
    self:drawText(string.format("Session Time:  %dh %dm", hrs, mins), 8, 68, 0.7, 0.7, 0.7, 1, UIFont.Small)

    -- KPM
    local kpm = 0
    if elapsed > 0 then kpm = d.zombieKills / (elapsed / 60.0) end
    self:drawText(string.format("Kills/min:     %.1f", kpm), 8, 84, 0.7, 0.7, 0.7, 1, UIFont.Small)
end

function SCStatsOverlay:onMouseDown(x, y)
    self.dragStartX = x
    self.dragStartY = y
    self.dragging = true
    return true
end

function SCStatsOverlay:onMouseMove(dx, dy)
    if self.dragging then
        self:setX(self:getX() + dx)
        self:setY(self:getY() + dy)
    end
end

function SCStatsOverlay:onMouseUp(x, y)
    self.dragging = false
    return true
end

function SuperCheat.toggleStatsPanel()
    if SuperCheat._statsPanel and SuperCheat._statsPanel:isVisible() then
        SuperCheat._statsPanel:setVisible(false)
        SuperCheat._statsTracking = false
    else
        if not SuperCheat._statsPanel then
            SuperCheat._statsPanel = SCStatsOverlay:new(10, 60, 200, 104)
            SuperCheat._statsPanel:initialise()
            SuperCheat._statsPanel:addToUIManager()
        end
        SuperCheat._statsPanel:setVisible(true)
        SuperCheat._statsTracking = true
        if SuperCheat._statsData.sessionStart == 0 then
            SuperCheat._statsData.sessionStart = os.time()
            local player = getPlayer()
            if player then
                SuperCheat._statsData.lastX = player:getX()
                SuperCheat._statsData.lastY = player:getY()
            end
        end
    end
end

function SuperCheat.resetStats()
    SuperCheat._statsData = {
        zombieKills = 0,
        distWalked = 0,
        itemsLooted = 0,
        sessionStart = os.time(),
        lastX = 0,
        lastY = 0,
    }
    local player = getPlayer()
    if player then
        SuperCheat._statsData.lastX = player:getX()
        SuperCheat._statsData.lastY = player:getY()
    end
end

-------------------------------------------------
-- UI toggle
-------------------------------------------------
function SuperCheat.toggleUI()
    if SuperCheat.ui and SuperCheat.ui:isVisible() then
        SuperCheat.ui:setVisible(false)
        SuperCheat.ui:removeFromUIManager()
    else
        if SuperCheat.ui then
            SuperCheat.ui:addToUIManager()
            SuperCheat.ui:setVisible(true)
        else
            local sw = getCore():getScreenWidth()
            local sh = getCore():getScreenHeight()
            local w = 700
            local h = math.min(sh - 50, 950)
            local x = (sw - w) / 2
            local y = (sh - h) / 2
            SuperCheat.ui = SCWindow:new(x, y, w, h)
            SuperCheat.ui:initialise()
            SuperCheat.ui:addToUIManager()
            SuperCheat.ui:setVisible(true)
        end
    end
end

-------------------------------------------------
-- Toggle management
-------------------------------------------------
function SuperCheat.setToggle(name, value)
    local old = SuperCheat.toggles[name]
    SuperCheat.toggles[name] = value
    -- Sync invisible <-> zombiesIgnore (both set player invisible)
    if name == "invisible" and value then
        SuperCheat.toggles.zombiesIgnore = true
    elseif name == "zombiesIgnore" and value then
        SuperCheat.toggles.invisible = true
    end
    -- Instant Actions: override ISBaseTimedAction.adjustMaxTime
    if name == "instantActions" then
        if value then
            if not SuperCheat._origAdjustMaxTime then
                SuperCheat._origAdjustMaxTime = ISBaseTimedAction.adjustMaxTime
            end
            ISBaseTimedAction.adjustMaxTime = function(self2) return 1 end
        end
    end
    if old and not value then
        SuperCheat.onToggleOff(name)
    end
end

function SuperCheat.onToggleOff(name)
    local player = getPlayer()
    if not player then return end

    if name == "godMode" then
        player:setGodMod(false)
    elseif name == "invisible" then
        if not SuperCheat.toggles.zombiesIgnore then
            player:setInvisible(false)
        end
    elseif name == "zombiesIgnore" then
        if not SuperCheat.toggles.invisible then
            player:setInvisible(false)
        end
    elseif name == "ghostMode" then
        player:setGhostMode(false)
    elseif name == "speedBoost" then
        player:setSpeedMod(1.0)
    elseif name == "unlimitedCarry" then
        player:setMaxWeightBase(8)
    elseif name == "flyMode" then
        player:setZ(0)
        player:setLz(0)
        player:setGhostMode(false)
        SuperCheat.flyAltitude = 0
    elseif name == "instantActions" then
        if SuperCheat._origAdjustMaxTime then
            ISBaseTimedAction.adjustMaxTime = SuperCheat._origAdjustMaxTime
            SuperCheat._origAdjustMaxTime = nil
        end
    end
end

-------------------------------------------------
-- Per-tick cheat application
-------------------------------------------------
SuperCheat._tickCounter = 0

function SuperCheat.onTick()
    local player = getPlayer()
    if not player then return end

    SuperCheat._tickCounter = SuperCheat._tickCounter + 1
    local slowTick = (SuperCheat._tickCounter % 10 == 0)  -- stat setters every 10 ticks

    local stats = player:getStats()
    local bd    = player:getBodyDamage()
    local t     = SuperCheat.toggles

    -- === PLAYER ===
    if t.godMode then
        player:setGodMod(true)
        bd:RestoreToFullHealth()
    end

    -- === PLAYER (throttled stat setters to reduce packet spam) ===
    if slowTick then
        if t.infiniteStamina then
            stats:setEndurance(1.0)
        end

        if t.noHunger then
            stats:setHunger(0)
            player:getNutrition():setCalories(2000)
        end

        if t.noThirst then
            stats:setThirst(0)
        end

        if t.noFatigue then
            stats:setFatigue(0)
        end

        if t.noBoredom then
            stats:setBoredom(0)
            stats:setIdleboredom(0)
        end

        if t.noUnhappiness then
            stats:setUnhappiness(0)
        end

        if t.noPain then
            stats:setPain(0)
            for i = 0, bd:getBodyParts():size() - 1 do
                bd:getBodyParts():get(i):setAdditionalPain(0)
            end
        end

        if t.noStress then
            stats:setStress(0)
            stats:setFear(0)
            stats:setPanic(0)
        end
    end -- end slowTick

    if t.invisible or t.zombiesIgnore then
        player:setInvisible(true)
    end

    if t.ghostMode then
        player:setGhostMode(true)
    end

    if t.speedBoost then
        player:setSpeedMod(SuperCheat.speedMultiplier)
    end

    if t.unlimitedCarry then
        player:setMaxWeightBase(200)
    end

    if t.nightVision and slowTick then
        local cm = getClimateManager()
        if cm then
            cm:setDayLightStrength(1.0)
            cm:setAmbient(1.0)
        end
    end

    if t.preventDeath then
        if bd:getOverallBodyHealth() < 30 then
            bd:RestoreToFullHealth()
        end
        if stats:getHealth() < 0.3 then
            stats:setHealth(1)
        end
    end

    -- === COMBAT ===
    if t.infiniteAmmo then
        local primary = player:getPrimaryHandItem()
        if primary and instanceof(primary, "HandWeapon") and primary:isRanged() then
            if primary:getCurrentAmmoCount() ~= nil then
                primary:setCurrentAmmoCount(primary:getMaxAmmo() or primary:getCurrentAmmoCount())
            end
            if primary:haveChamber() and not primary:isRoundChambered() then
                primary:setRoundChambered(true)
            end
        end
    end

    if t.infiniteDurability then
        local primary = player:getPrimaryHandItem()
        if primary and instanceof(primary, "HandWeapon") then
            primary:setCondition(primary:getConditionMax())
        end
        local secondary = player:getSecondaryHandItem()
        if secondary and instanceof(secondary, "Drainable") then
            secondary:setUsedDelta(1.0)
        end
    end

    if t.noRecoil then
        local primary = player:getPrimaryHandItem()
        if primary and instanceof(primary, "HandWeapon") and primary:isRanged() then
            primary:setRecoilDelay(0)
        end
    end

    -- === VEHICLE ===
    if t.infiniteFuel then
        local vehicle = player:getVehicle()
        if vehicle then
            local tank = vehicle:getPartById("GasTank")
            if tank and tank:getContainerCapacity() > 0 then
                tank:setContainerContentAmount(tank:getContainerCapacity())
            end
        end
    end

    if t.vehicleGodMode and slowTick then
        local vehicle = player:getVehicle()
        if vehicle then
            for i = 0, vehicle:getPartCount() - 1 do
                local part = vehicle:getPartByIndex(i)
                if part then
                    part:setCondition(100)
                end
            end
        end
    end

    -- === ZOMBIE (throttled — heavy loops) ===
    if t.zombieFreeze and slowTick then
        local cell = getCell()
        if cell then
            local zombies = cell:getZombieList()
            for i = 0, zombies:size() - 1 do
                local z = zombies:get(i)
                if z and not z:isDead() then
                    z:setUseless(true)
                end
            end
        end
    end

    if t.safeBubble then
        local cell = getCell()
        if cell then
            local px, py = player:getX(), player:getY()
            local r2 = SuperCheat.safeBubbleRadius * SuperCheat.safeBubbleRadius
            local zombies = cell:getZombieList()
            for i = zombies:size() - 1, 0, -1 do
                local z = zombies:get(i)
                if z and not z:isDead() then
                    local dx = z:getX() - px
                    local dy = z:getY() - py
                    if (dx * dx + dy * dy) <= r2 then
                        z:removeFromWorld()
                        z:removeFromSquare()
                    end
                end
            end
        end
    end

    -- === WORLD ===
    if t.freezeTime then
        getGameTime():setTimeOfDay(SuperCheat.frozenTimeHour)
    end

    -- === FLY MODE ===
    if t.flyMode then
        player:setGhostMode(true)
        player:setZ(SuperCheat.flyAltitude)
        player:setLz(SuperCheat.flyAltitude)
        player:clearFalling()
    end

    -- === MECHANICS CHEAT ===
    if t.mechanicsCheat then
        local vehicle = player:getVehicle()
        if vehicle then
            for i = 0, vehicle:getPartCount() - 1 do
                local part = vehicle:getPartByIndex(i)
                if part then
                    -- Set mechanic skill requirement to 0 effectively
                    pcall(function() part:setMechanicSkillInstaller(0) end)
                end
            end
        end
    end

    -- === XP MULTIPLIER (applied via hook, tracked here) ===

    -- === STATS TRACKING ===
    if SuperCheat._statsTracking then
        local px, py = player:getX(), player:getY()
        local sd = SuperCheat._statsData
        if sd.lastX ~= 0 or sd.lastY ~= 0 then
            local dx = px - sd.lastX
            local dy = py - sd.lastY
            local dist = math.sqrt(dx * dx + dy * dy)
            if dist < 10 then -- ignore teleports
                sd.distWalked = sd.distWalked + dist
            end
        end
        sd.lastX = px
        sd.lastY = py
    end
end

-------------------------------------------------
-- XP multiplier hook
-------------------------------------------------
function SuperCheat.onAddXP(player, perk, amount)
    if SuperCheat.xpMultiplier > 1.0 and player and player == getPlayer() then
        local extra = amount * (SuperCheat.xpMultiplier - 1.0)
        if extra > 0 then
            player:getXp():AddXPNoMultiplier(perk, extra)
        end
    end
end

-------------------------------------------------
-- Configurable keybind (appears in Options > Key Bindings)
-- Insert into global keyBinding table at load time (engine reads it later).
-- Do NOT call getCore():addKeyBinding() — that forces the key value
-- and would override the user's saved setting every launch.
-------------------------------------------------
local SC_KEY_NAME = "Toggle_Super_Cheat_Menu"

if type(keyBinding) == "table" then
    table.insert(keyBinding, {value = "[Brine's Cheat Engine]"})
    table.insert(keyBinding, {value = SC_KEY_NAME, key = Keyboard.KEY_NONE})
end

function SuperCheat.onKeyPressed(key)
    -- Escape cancels paint brush / vehicle select / other brush modes
    if key == Keyboard.KEY_ESCAPE then
        if SuperCheat._zombiePaintMode then
            SuperCheat._zombiePaintMode = false
            return
        end
        if SuperCheat._vehicleSelectMode then
            SuperCheat._vehicleSelectMode = false
            return
        end
        if SuperCheat._fireBrushMode then
            SuperCheat._fireBrushMode = false
            return
        end
        if SuperCheat._deleteBrushMode then
            SuperCheat._deleteBrushMode = false
            return
        end
        if SuperCheat._animalPaintMode then
            SuperCheat._animalPaintMode = false
            return
        end
        if SuperCheat._tilePaintMode then
            SuperCheat._tilePaintMode = false
            return
        end
        if SuperCheat._inspectorMode then
            SuperCheat._inspectorMode = false
            return
        end
    end
    -- Fly mode: PageUp/PageDown to change altitude
    if SuperCheat.toggles.flyMode then
        if key == Keyboard.KEY_PRIOR then -- PageUp
            SuperCheat.flyAltitude = math.min(SuperCheat.flyAltitude + 1, 8)
            return
        elseif key == Keyboard.KEY_NEXT then -- PageDown
            SuperCheat.flyAltitude = math.max(SuperCheat.flyAltitude - 1, 0)
            return
        end
    end
    local bound = getCore():getKey(SC_KEY_NAME)
    if bound and bound ~= 0 and key == bound then
        SuperCheat.toggleUI()
    end
end

-------------------------------------------------
-- Right-click context menu (B42 signature: player, context, worldobjects)
-------------------------------------------------
function SuperCheat.onFillWorldObjectContextMenu(player, context, worldobjects)
    context:addOption("Brine's Cheat Engine", nil, function()
        SuperCheat.toggleUI()
    end)
end

-------------------------------------------------
-- Vehicle cursor-select tick handler
-------------------------------------------------
function SuperCheat.onMouseDown(x, y)
    -- Inspector mode
    if SuperCheat._inspectorMode then
        SuperCheat._inspectorMode = false
        local player = getPlayer()
        if not player then return end
        local worldX = screenToIsoX(player:getPlayerNum(), x, y, 0)
        local worldY = screenToIsoY(player:getPlayerNum(), x, y, 0)
        local pz = math.floor(player:getZ())
        SuperCheat.inspectSquare(worldX, worldY, pz)
        return
    end

    -- Vehicle select mode
    if SuperCheat._vehicleSelectMode then
        SuperCheat._vehicleSelectMode = false
        local player = getPlayer()
        if not player then return end
        local worldX = screenToIsoX(player:getPlayerNum(), x, y, 0)
        local worldY = screenToIsoY(player:getPlayerNum(), x, y, 0)
        local cell = getCell()
        if cell then
            -- Search nearby squares for a vehicle
            local bestVehicle = nil
            local bestDist = 999
            for dx = -3, 3 do
                for dy = -3, 3 do
                    local sq = cell:getGridSquare(math.floor(worldX) + dx, math.floor(worldY) + dy, math.floor(player:getZ()))
                    if sq then
                        local vc = sq:getVehicleContainer()
                        if vc then
                            local dist = math.abs(dx) + math.abs(dy)
                            if dist < bestDist then
                                bestDist = dist
                                bestVehicle = vc
                            end
                        end
                    end
                end
            end
            if bestVehicle and SuperCheat._vehicleSelectTab then
                SuperCheat._vehicleSelectTab.selectedWorldVehicle = bestVehicle
                if SuperCheat._vehicleSelectTab.selectedVehicleLabel then
                    SuperCheat._vehicleSelectTab.selectedVehicleLabel.name =
                        "Target: " .. (bestVehicle:getScriptName() or "Selected Vehicle")
                end
            end
        end
        return
    end

    -- Zombie paint-brush mode
    if SuperCheat._zombiePaintMode then
        local player = getPlayer()
        if not player then return end
        local worldX = screenToIsoX(player:getPlayerNum(), x, y, 0)
        local worldY = screenToIsoY(player:getPlayerNum(), x, y, 0)
        local pz = math.floor(player:getZ())
        local sq = getCell():getGridSquare(math.floor(worldX), math.floor(worldY), pz)
        if sq then
            addZombiesInOutfit(math.floor(worldX), math.floor(worldY), pz, 1, nil, 0)
        end
        return
    end

    -- Fire brush mode
    if SuperCheat._fireBrushMode then
        local player = getPlayer()
        if not player then return end
        local worldX = screenToIsoX(player:getPlayerNum(), x, y, 0)
        local worldY = screenToIsoY(player:getPlayerNum(), x, y, 0)
        local pz = math.floor(player:getZ())
        local sq = getCell():getGridSquare(math.floor(worldX), math.floor(worldY), pz)
        if sq then
            local fire = IsoFire.new(sq)
            sq:addObject(fire)
        end
        return
    end

    -- Delete brush mode
    if SuperCheat._deleteBrushMode then
        local player = getPlayer()
        if not player then return end
        local worldX = screenToIsoX(player:getPlayerNum(), x, y, 0)
        local worldY = screenToIsoY(player:getPlayerNum(), x, y, 0)
        local pz = math.floor(player:getZ())
        local sq = getCell():getGridSquare(math.floor(worldX), math.floor(worldY), pz)
        if sq then
            for i = sq:getObjects():size() - 1, 0, -1 do
                local obj = sq:getObjects():get(i)
                if obj and not instanceof(obj, "IsoPlayer") then
                    sq:transmitRemoveItemFromSquare(obj)
                end
            end
        end
        return
    end

    -- Animal paint-brush mode
    if SuperCheat._animalPaintMode then
        local player = getPlayer()
        if not player then return end
        local worldX = screenToIsoX(player:getPlayerNum(), x, y, 0)
        local worldY = screenToIsoY(player:getPlayerNum(), x, y, 0)
        local pz = math.floor(player:getZ())
        pcall(function()
            local sq = getCell():getGridSquare(math.floor(worldX), math.floor(worldY), pz)
            if sq then
                local animalType = SuperCheat._animalType or "rabbit"
                addZombiesInOutfit(math.floor(worldX), math.floor(worldY), pz, 0, animalType, 0)
            end
        end)
        return
    end

    -- Tile paint brush mode
    if SuperCheat._tilePaintMode then
        local player = getPlayer()
        if not player then return end
        local worldX = screenToIsoX(player:getPlayerNum(), x, y, 0)
        local worldY = screenToIsoY(player:getPlayerNum(), x, y, 0)
        local pz = math.floor(player:getZ())
        local sq = getCell():getGridSquare(math.floor(worldX), math.floor(worldY), pz)
        if sq and SuperCheat._tilePaintSprite ~= "" then
            pcall(function()
                local obj = IsoObject.new(getCell(), sq, SuperCheat._tilePaintSprite)
                sq:addObject(obj)
            end)
        end
        return
    end
end

-- Right-click cancels paint brush / vehicle select modes
function SuperCheat.onRightMouseDown(x, y)
    if SuperCheat._zombiePaintMode then
        SuperCheat._zombiePaintMode = false
        return
    end
    if SuperCheat._vehicleSelectMode then
        SuperCheat._vehicleSelectMode = false
        return
    end
    if SuperCheat._fireBrushMode then
        SuperCheat._fireBrushMode = false
        return
    end
    if SuperCheat._deleteBrushMode then
        SuperCheat._deleteBrushMode = false
        return
    end
    if SuperCheat._animalPaintMode then
        SuperCheat._animalPaintMode = false
        return
    end
    if SuperCheat._tilePaintMode then
        SuperCheat._tilePaintMode = false
        return
    end
    if SuperCheat._inspectorMode then
        SuperCheat._inspectorMode = false
        return
    end
end

-------------------------------------------------
-- Zombie kill event hook for stats
-------------------------------------------------
function SuperCheat.onZombieDead(zombie)
    if SuperCheat._statsTracking then
        SuperCheat._statsData.zombieKills = SuperCheat._statsData.zombieKills + 1
    end
end

-------------------------------------------------
-- Register events after game loads (matching B42 pattern)
-------------------------------------------------
local function onGameStart()
    Events.OnTick.Add(SuperCheat.onTick)
    Events.OnKeyPressed.Add(SuperCheat.onKeyPressed)
    Events.AddXP.Add(SuperCheat.onAddXP)
    Events.OnFillWorldObjectContextMenu.Add(SuperCheat.onFillWorldObjectContextMenu)
    Events.OnMouseDown.Add(SuperCheat.onMouseDown)
    if Events.OnRightMouseDown then
        Events.OnRightMouseDown.Add(SuperCheat.onRightMouseDown)
    end
    if Events.OnZombieDead then
        Events.OnZombieDead.Add(SuperCheat.onZombieDead)
    end
end

Events.OnGameStart.Add(onGameStart)
