--[[
    Brine's Cheat Engine - Player Tab
    Toggle cheats for player stats, combat cheats, and quick-action buttons.
]]

require "ISUI/ISPanel"
require "ISUI/ISButton"
require "ISUI/ISTickBox"
require "ISUI/ISLabel"
require "ISUI/ISTextEntryBox"
require "SuperCheat/SCMain"

SCPlayerTab = ISPanel:derive("SCPlayerTab")

function SCPlayerTab:new(x, y, w, h)
    local o = ISPanel.new(self, x, y, w, h)
    o.background = false
    return o
end

function SCPlayerTab:createChildren()
    ISPanel.createChildren(self)

    local x = 20
    local y = 10
    local w = self.width - 40

    -- Header
    local lbl = ISLabel:new(x, y, 20, "PLAYER TOGGLES", 1, 1, 0.5, 1, UIFont.Medium, true)
    self:addChild(lbl)
    y = y + 24

    -- Maps checkbox index -> toggle key in SuperCheat.toggles
    self.toggleNames = {
        "godMode", "infiniteStamina", "noHunger", "noThirst",
        "noFatigue", "noBoredom", "noUnhappiness", "noPain",
        "noStress", "invisible", "ghostMode", "speedBoost",
        "unlimitedCarry", "nightVision", "preventDeath",
        "instantActions", "flyMode",
    }

    self.toggleLabels = {
        "God Mode (Invincible + Auto-Heal)",
        "Infinite Stamina",
        "No Hunger",
        "No Thirst",
        "No Fatigue",
        "No Boredom",
        "No Unhappiness",
        "No Pain",
        "No Stress / Fear / Panic",
        "Invisible to Zombies",
        "Ghost Mode (No Clip)",
        "Speed Boost (3x)",
        "Unlimited Carry Weight",
        "Night Vision (Bright Ambient)",
        "Prevent Death (auto-heal at critical)",
        "Instant Actions (skip timed actions)",
        "Fly Mode (PageUp/Down = altitude)",
    }

    self.tickBox = ISTickBox:new(x, y, w, 20, "", self, self.onToggleChanged)
    self.tickBox:initialise()
    self.tickBox:instantiate()
    for _, label in ipairs(self.toggleLabels) do
        self.tickBox:addOption(label)
    end
    self:addChild(self.tickBox)

    y = y + self.tickBox:getHeight() + 8

    -- Speed multiplier control
    local speedLbl = ISLabel:new(x, y + 3, 20, "Speed Mult:", 1, 1, 1, 1, UIFont.Small, true)
    self:addChild(speedLbl)
    self.speedEntry = ISTextEntryBox:new("3.0", x + 80, y, 50, 22)
    self.speedEntry:initialise()
    self.speedEntry:instantiate()
    self:addChild(self.speedEntry)
    local setSpeedBtn = ISButton:new(x + 136, y, 60, 22, "Apply", self, self.onSetSpeed)
    setSpeedBtn:initialise(); setSpeedBtn:instantiate()
    self:addChild(setSpeedBtn)
    y = y + 28

    -- Survival time editor
    local survLbl = ISLabel:new(x, y + 3, 20, "Survival Hrs:", 1, 1, 1, 1, UIFont.Small, true)
    self:addChild(survLbl)
    self.survivalEntry = ISTextEntryBox:new("0", x + 90, y, 60, 22)
    self.survivalEntry:initialise()
    self.survivalEntry:instantiate()
    self:addChild(self.survivalEntry)
    local setSurvBtn = ISButton:new(x + 156, y, 60, 22, "Set", self, self.onSetSurvivalTime)
    setSurvBtn:initialise(); setSurvBtn:instantiate()
    self:addChild(setSurvBtn)
    y = y + 28

    -------------------------------------------------
    -- COMBAT CHEATS
    -------------------------------------------------
    local lbl2 = ISLabel:new(x, y, 20, "COMBAT CHEATS", 1, 1, 0.5, 1, UIFont.Medium, true)
    self:addChild(lbl2)
    y = y + 24

    self.combatToggleNames = {
        "infiniteAmmo",
        "oneHitKill",
        "infiniteDurability",
        "noRecoil",
    }
    self.combatToggleLabels = {
        "Infinite Ammo (ranged weapons)",
        "One-Hit Kill (melee - sets max damage)",
        "Infinite Durability (weapon never breaks)",
        "No Recoil / Shot Delay",
    }

    self.combatTickBox = ISTickBox:new(x, y, w, 20, "", self, self.onCombatToggleChanged)
    self.combatTickBox:initialise()
    self.combatTickBox:instantiate()
    for _, label in ipairs(self.combatToggleLabels) do
        self.combatTickBox:addOption(label)
    end
    self:addChild(self.combatTickBox)

    y = y + self.combatTickBox:getHeight() + 8

    -------------------------------------------------
    -- QUICK ACTIONS
    -------------------------------------------------
    local lbl3 = ISLabel:new(x, y, 20, "QUICK ACTIONS", 1, 1, 0.5, 1, UIFont.Medium, true)
    self:addChild(lbl3)
    y = y + 24

    local btnW = math.floor((w - 20) / 3)
    local btnH = 26

    -- Row 1
    local healBtn = ISButton:new(x, y, btnW, btnH, "Full Heal", self, self.onFullHeal)
    healBtn:initialise(); healBtn:instantiate()
    healBtn.borderColor = {r=0.4, g=0.8, b=0.4, a=1}
    self:addChild(healBtn)

    local cureBtn = ISButton:new(x + btnW + 10, y, btnW, btnH, "Cure Infections", self, self.onCureInfections)
    cureBtn:initialise(); cureBtn:instantiate()
    cureBtn.borderColor = {r=0.4, g=0.8, b=0.4, a=1}
    self:addChild(cureBtn)

    local moodleBtn = ISButton:new(x + (btnW + 10) * 2, y, btnW, btnH, "Clear Moodles", self, self.onClearMoodles)
    moodleBtn:initialise(); moodleBtn:instantiate()
    moodleBtn.borderColor = {r=0.4, g=0.8, b=0.4, a=1}
    self:addChild(moodleBtn)

    y = y + btnH + 4

    -- Row 2
    local limbBtn = ISButton:new(x, y, btnW, btnH, "Fix Broken Limbs", self, self.onFixLimbs)
    limbBtn:initialise(); limbBtn:instantiate()
    limbBtn.borderColor = {r=0.4, g=0.8, b=0.4, a=1}
    self:addChild(limbBtn)

    local virusBtn = ISButton:new(x + btnW + 10, y, btnW, btnH, "Remove Zombie Virus", self, self.onRemoveZombieVirus)
    virusBtn:initialise(); virusBtn:instantiate()
    virusBtn.borderColor = {r=0.8, g=0.4, b=0.4, a=1}
    self:addChild(virusBtn)

    local wakeBtn = ISButton:new(x + (btnW + 10) * 2, y, btnW, btnH, "Wake Up", self, self.onWakeUp)
    wakeBtn:initialise(); wakeBtn:instantiate()
    wakeBtn.borderColor = {r=0.4, g=0.4, b=0.8, a=1}
    self:addChild(wakeBtn)

    y = y + btnH + 4

    -- Row 3 (new actions)
    local cleanBtn = ISButton:new(x, y, btnW, btnH, "Clean Blood/Dirt", self, self.onCleanSelf)
    cleanBtn:initialise(); cleanBtn:instantiate()
    self:addChild(cleanBtn)

    local refillAmmoBtn = ISButton:new(x + btnW + 10, y, btnW, btnH, "Refill Equipped", self, self.onRefillAmmo)
    refillAmmoBtn:initialise(); refillAmmoBtn:instantiate()
    self:addChild(refillAmmoBtn)

    local repairEquipBtn = ISButton:new(x + (btnW + 10) * 2, y, btnW, btnH, "Repair Equipped", self, self.onRepairEquipped)
    repairEquipBtn:initialise(); repairEquipBtn:instantiate()
    self:addChild(repairEquipBtn)
    y = y + btnH + 4

    -- Row 4 (affliction controls)
    local drunkBtn = ISButton:new(x, y, btnW, btnH, "Sober Up", self, self.onSoberUp)
    drunkBtn:initialise(); drunkBtn:instantiate()
    self:addChild(drunkBtn)

    local warmBtn = ISButton:new(x + btnW + 10, y, btnW, btnH, "Warm Up / Dry Off", self, self.onWarmUp)
    warmBtn:initialise(); warmBtn:instantiate()
    self:addChild(warmBtn)

    local wellFedBtn = ISButton:new(x + (btnW + 10) * 2, y, btnW, btnH, "Well Fed + Hydrated", self, self.onWellFed)
    wellFedBtn:initialise(); wellFedBtn:instantiate()
    wellFedBtn.borderColor = {r=0.4, g=0.8, b=0.4, a=1}
    self:addChild(wellFedBtn)
    y = y + btnH + 4

    -- Row 5 (sickness)
    local cureSickBtn = ISButton:new(x, y, btnW, btnH, "Cure Sickness/Nausea", self, self.onCureSickness)
    cureSickBtn:initialise(); cureSickBtn:instantiate()
    self:addChild(cureSickBtn)

    local maxFitnessBtn = ISButton:new(x + btnW + 10, y, btnW, btnH, "Max Fitness/Strength", self, self.onMaxFitnessStrength)
    maxFitnessBtn:initialise(); maxFitnessBtn:instantiate()
    maxFitnessBtn.borderColor = {r=0.4, g=0.8, b=0.4, a=1}
    self:addChild(maxFitnessBtn)

    local removeAllBtn = ISButton:new(x + (btnW + 10) * 2, y, btnW, btnH, "Remove All Debuffs", self, self.onRemoveAllDebuffs)
    removeAllBtn:initialise(); removeAllBtn:instantiate()
    removeAllBtn.borderColor = {r=0.4, g=0.8, b=0.4, a=1}
    self:addChild(removeAllBtn)
    y = y + btnH + 10

    -------------------------------------------------
    -- STATS DASHBOARD
    -------------------------------------------------
    local lbl4 = ISLabel:new(x, y, 20, "STATS DASHBOARD", 1, 1, 0.5, 1, UIFont.Medium, true)
    self:addChild(lbl4)
    y = y + 22

    local showStatsBtn = ISButton:new(x, y, btnW, btnH, "Toggle Stats Panel", self, self.onToggleStats)
    showStatsBtn:initialise(); showStatsBtn:instantiate()
    showStatsBtn.borderColor = {r=0.4, g=0.6, b=0.8, a=1}
    self:addChild(showStatsBtn)
    self.showStatsBtn = showStatsBtn

    local resetStatsBtn = ISButton:new(x + btnW + 10, y, btnW, btnH, "Reset Stats", self, self.onResetStats)
    resetStatsBtn:initialise(); resetStatsBtn:instantiate()
    resetStatsBtn.borderColor = {r=0.8, g=0.4, b=0.4, a=1}
    self:addChild(resetStatsBtn)
end

-------------------------------------------------
-- Callbacks
-------------------------------------------------
function SCPlayerTab:onToggleChanged(index, selected)
    local name = self.toggleNames[index]
    if name then
        SuperCheat.setToggle(name, selected)
    end
end

function SCPlayerTab:onCombatToggleChanged(index, selected)
    local name = self.combatToggleNames[index]
    if name then
        SuperCheat.setToggle(name, selected)
        -- One-hit kill: boost melee damage on equipped weapon
        if name == "oneHitKill" then
            local player = getPlayer()
            if player and selected then
                local primary = player:getPrimaryHandItem()
                if primary and instanceof(primary, "HandWeapon") and not primary:isRanged() then
                    primary:setMaxDamage(500)
                    primary:setMinDamage(500)
                end
            end
        end
    end
end

function SCPlayerTab:onSetSpeed()
    local val = tonumber(self.speedEntry:getText()) or 3.0
    val = math.max(1.0, math.min(20.0, val))
    SuperCheat.speedMultiplier = val
end

function SCPlayerTab:onSetSurvivalTime()
    local player = getPlayer()
    if not player then return end
    local val = tonumber(self.survivalEntry:getText()) or 0
    val = math.max(0, val)
    pcall(function() player:setHoursSurvived(val) end)
end

function SCPlayerTab:onFullHeal()
    local player = getPlayer()
    if not player then return end
    player:getBodyDamage():RestoreToFullHealth()
    player:getStats():setHealth(1)
end

function SCPlayerTab:onCureInfections()
    local player = getPlayer()
    if not player then return end
    local bd = player:getBodyDamage()
    bd:setInfected(false)
    bd:setInfectionLevel(0)
    bd:setInfectionTime(-1)
    bd:setInfectionMortalityDuration(-1)
    for i = 0, bd:getBodyParts():size() - 1 do
        local bp = bd:getBodyParts():get(i)
        bp:SetInfected(false)
        bp:setInfectedWound(false)
    end
end

function SCPlayerTab:onClearMoodles()
    local player = getPlayer()
    if not player then return end
    local stats = player:getStats()
    stats:setHunger(0)
    stats:setThirst(0)
    stats:setFatigue(0)
    stats:setStress(0)
    stats:setPain(0)
    stats:setBoredom(0)
    stats:setUnhappiness(0)
    stats:setFear(0)
    stats:setPanic(0)
    stats:setEndurance(1)
    stats:setSickness(0)
    stats:setDrunkenness(0)
    player:getBodyDamage():setTemperature(37)
    player:getBodyDamage():setColdStrength(0)
end

function SCPlayerTab:onFixLimbs()
    local player = getPlayer()
    if not player then return end
    local bd = player:getBodyDamage()
    for i = 0, bd:getBodyParts():size() - 1 do
        local bp = bd:getBodyParts():get(i)
        bp:setFractureTime(0)
        bp:setSplintFactor(0)
        bp:setHaveBullet(false, 0)
        bp:setDeepWoundTime(0)
        bp:setBurnTime(0)
        bp:setBleedingTime(0)
        bp:setStitchTime(0)
    end
end

function SCPlayerTab:onRemoveZombieVirus()
    local player = getPlayer()
    if not player then return end
    local bd = player:getBodyDamage()
    bd:setInfected(false)
    bd:setInfectionLevel(0)
    bd:setInfectionTime(-1)
    bd:setInfectionMortalityDuration(-1)
    bd:setFakeInfected(false)
end

function SCPlayerTab:onWakeUp()
    local player = getPlayer()
    if not player then return end
    player:setAsleep(false)
    player:setForceWakeUpTime(-1)
    player:getStats():setFatigue(0)
end

function SCPlayerTab:onCleanSelf()
    local player = getPlayer()
    if not player then return end
    local bd = player:getBodyDamage()
    for i = 0, bd:getBodyParts():size() - 1 do
        local bp = bd:getBodyParts():get(i)
        bp:setBloodLevel(0)
        bp:setDirtLevel(0)
    end
    player:resetModelNextFrame()
end

function SCPlayerTab:onRefillAmmo()
    local player = getPlayer()
    if not player then return end
    local primary = player:getPrimaryHandItem()
    if primary and instanceof(primary, "HandWeapon") and primary:isRanged() then
        primary:setCurrentAmmoCount(primary:getMaxAmmo() or primary:getClipSize() or 30)
        if primary:haveChamber() then
            primary:setRoundChambered(true)
        end
    end
end

function SCPlayerTab:onRepairEquipped()
    local player = getPlayer()
    if not player then return end
    local primary = player:getPrimaryHandItem()
    if primary and instanceof(primary, "HandWeapon") then
        primary:setCondition(primary:getConditionMax())
    end
end

function SCPlayerTab:onSoberUp()
    local player = getPlayer()
    if not player then return end
    player:getStats():setDrunkenness(0)
end

function SCPlayerTab:onWarmUp()
    local player = getPlayer()
    if not player then return end
    local bd = player:getBodyDamage()
    bd:setTemperature(37)
    bd:setColdStrength(0)
    bd:setWetness(0)
    bd:setCatchACold(0)
    bd:setHasACold(0)
    for i = 0, bd:getBodyParts():size() - 1 do
        local bp = bd:getBodyParts():get(i)
        bp:setFrostbittenTime(0)
    end
end

function SCPlayerTab:onWellFed()
    local player = getPlayer()
    if not player then return end
    local stats = player:getStats()
    stats:setHunger(0)
    stats:setThirst(0)
    player:getNutrition():setCalories(2000)
    player:getNutrition():setProteins(100)
    player:getNutrition():setLipids(100)
    player:getNutrition():setCarbohydrates(100)
end

function SCPlayerTab:onCureSickness()
    local player = getPlayer()
    if not player then return end
    local stats = player:getStats()
    stats:setSickness(0)
    local bd = player:getBodyDamage()
    bd:setFoodSicknessLevel(0)
    bd:setPoisonLevel(0)
end

function SCPlayerTab:onMaxFitnessStrength()
    local player = getPlayer()
    if not player then return end
    player:getXp():setXPToLevel(Perks.Fitness, 10)
    player:getXp():setXPToLevel(Perks.Strength, 10)
end

function SCPlayerTab:onRemoveAllDebuffs()
    local player = getPlayer()
    if not player then return end
    local stats = player:getStats()
    local bd = player:getBodyDamage()
    -- Zero all stats
    stats:setHunger(0)
    stats:setThirst(0)
    stats:setFatigue(0)
    stats:setStress(0)
    stats:setPain(0)
    stats:setBoredom(0)
    stats:setUnhappiness(0)
    stats:setFear(0)
    stats:setPanic(0)
    stats:setEndurance(1)
    stats:setSickness(0)
    stats:setDrunkenness(0)
    stats:setHealth(1)
    -- Body damage
    bd:setTemperature(37)
    bd:setColdStrength(0)
    bd:setWetness(0)
    bd:setCatchACold(0)
    bd:setHasACold(0)
    bd:setFoodSicknessLevel(0)
    bd:setPoisonLevel(0)
    bd:setInfected(false)
    bd:setInfectionLevel(0)
    bd:setInfectionTime(-1)
    bd:setInfectionMortalityDuration(-1)
    bd:setFakeInfected(false)
    -- Heal all body parts
    for i = 0, bd:getBodyParts():size() - 1 do
        local bp = bd:getBodyParts():get(i)
        bp:setHealth(100)
        bp:setAdditionalPain(0)
        bp:setBleedingTime(0)
        bp:setFractureTime(0)
        bp:setDeepWoundTime(0)
        bp:setBurnTime(0)
        bp:setCutTime(0)
        bp:setStitchTime(0)
        bp:setScratched(false, false)
        bp:setBitten(false, false)
        bp:SetInfected(false)
        bp:setInfectedWound(false)
        bp:setHaveBullet(false, 0)
        bp:setHaveGlass(false)
        bp:setSplintFactor(0)
        bp:setFrostbittenTime(0)
        bp:setBloodLevel(0)
        bp:setDirtLevel(0)
    end
    player:resetModelNextFrame()
end

function SCPlayerTab:onToggleStats()
    SuperCheat.toggleStatsPanel()
end

function SCPlayerTab:onResetStats()
    SuperCheat.resetStats()
end

-- Auto-populate tickbox states from current toggle values
function SCPlayerTab:prerender()
    ISPanel.prerender(self)
    if not self._synced then
        self._synced = true
        for i, name in ipairs(self.toggleNames) do
            self.tickBox:setSelected(i, SuperCheat.toggles[name] == true)
        end
        for i, name in ipairs(self.combatToggleNames) do
            self.combatTickBox:setSelected(i, SuperCheat.toggles[name] == true)
        end
        self.speedEntry:setText(tostring(SuperCheat.speedMultiplier or 3.0))
    end
end

function SCPlayerTab:setVisible(visible)
    ISPanel.setVisible(self, visible)
    if visible then self._synced = false end
end
