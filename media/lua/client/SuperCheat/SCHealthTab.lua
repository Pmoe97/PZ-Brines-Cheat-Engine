--[[
    Brine's Cheat Engine - Health Tab
    Per-limb health control, injury management, body temperature,
    blood level, nutrition, infection timer, and more.
]]

require "ISUI/ISPanel"
require "ISUI/ISButton"
require "ISUI/ISLabel"
require "ISUI/ISScrollingListBox"
require "ISUI/ISTextEntryBox"
require "ISUI/ISTickBox"
require "ISUI/BodyParts/ISBodyPartPanel"
require "SuperCheat/SCMain"

SCHealthTab = ISPanel:derive("SCHealthTab")

-- Body part definitions matching PZ BodyPartType enum
SCHealthTab.bodyPartDefs = nil

function SCHealthTab:getBodyPartDefs()
    if not SCHealthTab.bodyPartDefs then
        SCHealthTab.bodyPartDefs = {
            {type = BodyPartType.Head,          name = "Head"},
            {type = BodyPartType.Neck,          name = "Neck"},
            {type = BodyPartType.Torso_Upper,   name = "Torso (Upper)"},
            {type = BodyPartType.Torso_Lower,   name = "Torso (Lower)"},
            {type = BodyPartType.Groin,         name = "Groin"},
            {type = BodyPartType.UpperArm_L,    name = "Upper Arm (L)"},
            {type = BodyPartType.UpperArm_R,    name = "Upper Arm (R)"},
            {type = BodyPartType.ForeArm_L,     name = "Forearm (L)"},
            {type = BodyPartType.ForeArm_R,     name = "Forearm (R)"},
            {type = BodyPartType.Hand_L,        name = "Hand (L)"},
            {type = BodyPartType.Hand_R,        name = "Hand (R)"},
            {type = BodyPartType.UpperLeg_L,    name = "Upper Leg (L)"},
            {type = BodyPartType.UpperLeg_R,    name = "Upper Leg (R)"},
            {type = BodyPartType.LowerLeg_L,    name = "Lower Leg (L)"},
            {type = BodyPartType.LowerLeg_R,    name = "Lower Leg (R)"},
            {type = BodyPartType.Foot_L,        name = "Foot (L)"},
            {type = BodyPartType.Foot_R,        name = "Foot (R)"},
        }
    end
    return SCHealthTab.bodyPartDefs
end

function SCHealthTab:new(x, y, w, h)
    local o = ISPanel.new(self, x, y, w, h)
    o.background = false
    return o
end

function SCHealthTab:createChildren()
    ISPanel.createChildren(self)

    local x = 20
    local y = 10
    local w = self.width - 40

    -------------------------------------------------
    -- GLOBAL HEALTH CONTROLS
    -------------------------------------------------
    local lbl = ISLabel:new(x, y, 20, "GLOBAL HEALTH", 1, 1, 0.5, 1, UIFont.Medium, true)
    self:addChild(lbl)
    y = y + 24

    local btnW = math.floor((w - 20) / 3)
    local btnH = 26

    -- Row 1: Full Heal, Cure All, Fix Limbs
    local healBtn = ISButton:new(x, y, btnW, btnH, "Full Heal", self, self.onFullHeal)
    healBtn:initialise(); healBtn:instantiate()
    healBtn.borderColor = {r=0.4, g=0.8, b=0.4, a=1}
    self:addChild(healBtn)

    local cureBtn = ISButton:new(x + btnW + 10, y, btnW, btnH, "Cure All Infections", self, self.onCureAll)
    cureBtn:initialise(); cureBtn:instantiate()
    cureBtn.borderColor = {r=0.4, g=0.8, b=0.4, a=1}
    self:addChild(cureBtn)

    local fixBtn = ISButton:new(x + (btnW + 10) * 2, y, btnW, btnH, "Fix All Limbs", self, self.onFixAllLimbs)
    fixBtn:initialise(); fixBtn:instantiate()
    fixBtn.borderColor = {r=0.4, g=0.8, b=0.4, a=1}
    self:addChild(fixBtn)
    y = y + btnH + 4

    -- Row 2: Kill Self, Zombify, Inflict All Injuries
    local killBtn = ISButton:new(x, y, btnW, btnH, "Kill Self", self, self.onKillSelf)
    killBtn:initialise(); killBtn:instantiate()
    killBtn.borderColor = {r=0.8, g=0.2, b=0.2, a=1}
    self:addChild(killBtn)

    local zombifyBtn = ISButton:new(x + btnW + 10, y, btnW, btnH, "Zombify Self", self, self.onZombifySelf)
    zombifyBtn:initialise(); zombifyBtn:instantiate()
    zombifyBtn.borderColor = {r=0.8, g=0.2, b=0.2, a=1}
    self:addChild(zombifyBtn)

    local inflictAllBtn = ISButton:new(x + (btnW + 10) * 2, y, btnW, btnH, "Injure All Limbs", self, self.onInflictAllInjuries)
    inflictAllBtn:initialise(); inflictAllBtn:instantiate()
    inflictAllBtn.borderColor = {r=0.8, g=0.4, b=0.4, a=1}
    self:addChild(inflictAllBtn)
    y = y + btnH + 4

    -- Prevent Death toggle
    self.preventDeathBox = ISTickBox:new(x, y, w, 20, "", self, self.onPreventDeathToggle)
    self.preventDeathBox:initialise()
    self.preventDeathBox:instantiate()
    self.preventDeathBox:addOption("Prevent Death (auto-heal at critical)")
    self:addChild(self.preventDeathBox)
    y = y + 26

    -------------------------------------------------
    -- BODY TEMPERATURE & BLOOD
    -------------------------------------------------
    local lbl2 = ISLabel:new(x, y, 20, "BODY STATUS", 1, 1, 0.5, 1, UIFont.Medium, true)
    self:addChild(lbl2)
    y = y + 24

    local halfW = math.floor((w - 10) / 2)

    -- Temperature
    local tempLbl = ISLabel:new(x, y + 3, 20, "Temp (C):", 1, 1, 1, 1, UIFont.Small, true)
    self:addChild(tempLbl)
    self.tempEntry = ISTextEntryBox:new("37", x + 70, y, 50, 22)
    self.tempEntry:initialise(); self.tempEntry:instantiate()
    self:addChild(self.tempEntry)
    local setTempBtn = ISButton:new(x + 126, y, 60, 22, "Set", self, self.onSetTemp)
    setTempBtn:initialise(); setTempBtn:instantiate()
    self:addChild(setTempBtn)

    -- Blood level
    local bloodLbl = ISLabel:new(x + halfW + 10, y + 3, 20, "Blood:", 1, 1, 1, 1, UIFont.Small, true)
    self:addChild(bloodLbl)
    self.bloodEntry = ISTextEntryBox:new("100", x + halfW + 58, y, 50, 22)
    self.bloodEntry:initialise(); self.bloodEntry:instantiate()
    self:addChild(self.bloodEntry)
    local setBloodBtn = ISButton:new(x + halfW + 114, y, 60, 22, "Set", self, self.onSetBlood)
    setBloodBtn:initialise(); setBloodBtn:instantiate()
    self:addChild(setBloodBtn)
    y = y + 28

    -- Weight / Calories
    local calLbl = ISLabel:new(x, y + 3, 20, "Calories:", 1, 1, 1, 1, UIFont.Small, true)
    self:addChild(calLbl)
    self.caloriesEntry = ISTextEntryBox:new("2000", x + 70, y, 50, 22)
    self.caloriesEntry:initialise(); self.caloriesEntry:instantiate()
    self:addChild(self.caloriesEntry)
    local setCalBtn = ISButton:new(x + 126, y, 60, 22, "Set", self, self.onSetCalories)
    setCalBtn:initialise(); setCalBtn:instantiate()
    self:addChild(setCalBtn)

    local weightLbl = ISLabel:new(x + halfW + 10, y + 3, 20, "Weight:", 1, 1, 1, 1, UIFont.Small, true)
    self:addChild(weightLbl)
    self.weightEntry = ISTextEntryBox:new("80", x + halfW + 58, y, 50, 22)
    self.weightEntry:initialise(); self.weightEntry:instantiate()
    self:addChild(self.weightEntry)
    local setWeightBtn = ISButton:new(x + halfW + 114, y, 60, 22, "Set", self, self.onSetWeight)
    setWeightBtn:initialise(); setWeightBtn:instantiate()
    self:addChild(setWeightBtn)
    y = y + 28

    -- Infection timer
    local infLbl = ISLabel:new(x, y + 3, 20, "Zombie Infection %:", 1, 1, 1, 1, UIFont.Small, true)
    self:addChild(infLbl)
    self.infectionEntry = ISTextEntryBox:new("0", x + 130, y, 50, 22)
    self.infectionEntry:initialise(); self.infectionEntry:instantiate()
    self:addChild(self.infectionEntry)
    local setInfBtn = ISButton:new(x + 186, y, 60, 22, "Set", self, self.onSetInfection)
    setInfBtn:initialise(); setInfBtn:instantiate()
    self:addChild(setInfBtn)

    local cureVirusBtn = ISButton:new(x + 256, y, 100, 22, "Cure Virus", self, self.onCureVirus)
    cureVirusBtn:initialise(); cureVirusBtn:instantiate()
    cureVirusBtn.borderColor = {r=0.4, g=0.8, b=0.4, a=1}
    self:addChild(cureVirusBtn)
    y = y + 32

    -------------------------------------------------
    -- PER LIMB CONTROL (Body Paperdoll + List Selector)
    -------------------------------------------------
    local lbl3 = ISLabel:new(x, y, 20, "PER-LIMB CONTROL", 1, 1, 0.5, 1, UIFont.Medium, true)
    self:addChild(lbl3)
    y = y + 24

    -- Body paperdoll (visual health display, clickable to set list selection)
    local player = getPlayer()
    self.bodyPanel = ISBodyPartPanel:new(player or getSpecificPlayer(0), x, y, self, SCHealthTab.onBodyPartSelected)
    self.bodyPanel:initialise()
    self.bodyPanel:instantiate()
    self:addChild(self.bodyPanel)

    -- Compact body part list (right of paperdoll, reliable click selection)
    local rx = x + 140
    local rw = w - 140
    local listH = 100
    self.limbList = ISScrollingListBox:new(rx, y, rw, listH)
    self.limbList:initialise()
    self.limbList:instantiate()
    self.limbList.itemheight = 18
    self.limbList.drawBorder = true
    self.limbList.backgroundColor = {r=0, g=0, b=0, a=0.5}
    self.limbList.font = UIFont.Small
    self:addChild(self.limbList)
    -- Populate body part list
    for _, def in ipairs(self:getBodyPartDefs()) do
        self.limbList:addItem(def.name, def)
    end
    local ry = y + listH + 4

    -- Selected limb info
    self.limbInfoLabel = ISLabel:new(rx, ry, 20, "Select a body part from the list", 0.7, 0.7, 0.7, 1, UIFont.Small, true)
    self:addChild(self.limbInfoLabel)
    ry = ry + 20

    -- Limb HP control
    local hpLbl = ISLabel:new(rx, ry + 3, 20, "Set HP (0-100):", 1, 1, 1, 1, UIFont.Small, true)
    self:addChild(hpLbl)
    self.limbHPEntry = ISTextEntryBox:new("100", rx + 105, ry, 50, 22)
    self.limbHPEntry:initialise(); self.limbHPEntry:instantiate()
    self:addChild(self.limbHPEntry)
    local setHPBtn = ISButton:new(rx + 161, ry, 55, 22, "Set HP", self, self.onSetLimbHP)
    setHPBtn:initialise(); setHPBtn:instantiate()
    self:addChild(setHPBtn)

    local healLimbBtn = ISButton:new(rx + 222, ry, 70, 22, "Heal Limb", self, self.onHealLimb)
    healLimbBtn:initialise(); healLimbBtn:instantiate()
    healLimbBtn.borderColor = {r=0.4, g=0.8, b=0.4, a=1}
    self:addChild(healLimbBtn)
    ry = ry + 28

    -- Injury infliction buttons (row 1)
    local ibtnW = math.floor((rw - 30) / 4)
    local ibtnH = 24

    local scratchBtn = ISButton:new(rx, ry, ibtnW, ibtnH, "Scratch", self, self.onInflictScratch)
    scratchBtn:initialise(); scratchBtn:instantiate()
    scratchBtn.borderColor = {r=0.8, g=0.6, b=0.2, a=1}
    self:addChild(scratchBtn)

    local cutBtn = ISButton:new(rx + ibtnW + 10, ry, ibtnW, ibtnH, "Laceration", self, self.onInflictCut)
    cutBtn:initialise(); cutBtn:instantiate()
    cutBtn.borderColor = {r=0.8, g=0.6, b=0.2, a=1}
    self:addChild(cutBtn)

    local deepBtn = ISButton:new(rx + (ibtnW + 10) * 2, ry, ibtnW, ibtnH, "Deep Wound", self, self.onInflictDeepWound)
    deepBtn:initialise(); deepBtn:instantiate()
    deepBtn.borderColor = {r=0.8, g=0.4, b=0.2, a=1}
    self:addChild(deepBtn)

    local biteBtn = ISButton:new(rx + (ibtnW + 10) * 3, ry, ibtnW, ibtnH, "Bite", self, self.onInflictBite)
    biteBtn:initialise(); biteBtn:instantiate()
    biteBtn.borderColor = {r=0.8, g=0.2, b=0.2, a=1}
    self:addChild(biteBtn)
    ry = ry + ibtnH + 4

    -- Injury infliction buttons (row 2)
    local burnBtn = ISButton:new(rx, ry, ibtnW, ibtnH, "Burn", self, self.onInflictBurn)
    burnBtn:initialise(); burnBtn:instantiate()
    burnBtn.borderColor = {r=0.8, g=0.4, b=0.2, a=1}
    self:addChild(burnBtn)

    local fracBtn = ISButton:new(rx + ibtnW + 10, ry, ibtnW, ibtnH, "Fracture", self, self.onInflictFracture)
    fracBtn:initialise(); fracBtn:instantiate()
    fracBtn.borderColor = {r=0.8, g=0.2, b=0.2, a=1}
    self:addChild(fracBtn)

    local bulletBtn = ISButton:new(rx + (ibtnW + 10) * 2, ry, ibtnW, ibtnH, "Bullet", self, self.onInflictBullet)
    bulletBtn:initialise(); bulletBtn:instantiate()
    bulletBtn.borderColor = {r=0.8, g=0.2, b=0.2, a=1}
    self:addChild(bulletBtn)

    local glassBtn = ISButton:new(rx + (ibtnW + 10) * 3, ry, ibtnW, ibtnH, "Glass", self, self.onInflictGlass)
    glassBtn:initialise(); glassBtn:instantiate()
    glassBtn.borderColor = {r=0.8, g=0.4, b=0.2, a=1}
    self:addChild(glassBtn)
    ry = ry + ibtnH + 4

    -- State toggles (row 3)
    local bleedBtn = ISButton:new(rx, ry, ibtnW, ibtnH, "Toggle Bleed", self, self.onToggleBleeding)
    bleedBtn:initialise(); bleedBtn:instantiate()
    bleedBtn.borderColor = {r=0.8, g=0.3, b=0.3, a=1}
    self:addChild(bleedBtn)

    local infectWBtn = ISButton:new(rx + ibtnW + 10, ry, ibtnW, ibtnH, "Infect Wound", self, self.onToggleInfectedWound)
    infectWBtn:initialise(); infectWBtn:instantiate()
    infectWBtn.borderColor = {r=0.6, g=0.8, b=0.2, a=1}
    self:addChild(infectWBtn)

    local bandageBtn = ISButton:new(rx + (ibtnW + 10) * 2, ry, ibtnW, ibtnH, "Toggle Bandage", self, self.onToggleBandage)
    bandageBtn:initialise(); bandageBtn:instantiate()
    self:addChild(bandageBtn)

    local splintBtn = ISButton:new(rx + (ibtnW + 10) * 3, ry, ibtnW, ibtnH, "Toggle Splint", self, self.onToggleSplint)
    splintBtn:initialise(); splintBtn:instantiate()
    self:addChild(splintBtn)
    ry = ry + ibtnH + 4

    -- Row 4: Advanced wound controls
    local cureWoundInfBtn = ISButton:new(rx, ry, ibtnW, ibtnH, "Cure Wound Inf", self, self.onCureLimbWoundInfection)
    cureWoundInfBtn:initialise(); cureWoundInfBtn:instantiate()
    cureWoundInfBtn.borderColor = {r=0.4, g=0.8, b=0.4, a=1}
    self:addChild(cureWoundInfBtn)

    local toggleZInfBtn = ISButton:new(rx + ibtnW + 10, ry, ibtnW, ibtnH, "Toggle Z-Bite Inf", self, self.onToggleZombieBiteInfection)
    toggleZInfBtn:initialise(); toggleZInfBtn:instantiate()
    toggleZInfBtn.borderColor = {r=0.8, g=0.2, b=0.2, a=1}
    self:addChild(toggleZInfBtn)

    local setPainBtn = ISButton:new(rx + (ibtnW + 10) * 2, ry, ibtnW, ibtnH, "Set Pain", self, self.onSetLimbPain)
    setPainBtn:initialise(); setPainBtn:instantiate()
    self:addChild(setPainBtn)

    self.limbPainEntry = ISTextEntryBox:new("0", rx + (ibtnW + 10) * 3, ry, ibtnW, ibtnH)
    self.limbPainEntry:initialise(); self.limbPainEntry:instantiate()
    self:addChild(self.limbPainEntry)

    -- Global status display
    self.statusLabel = ISLabel:new(x, self.height - 24, 20, "Health: ... | Blood: ... | Temp: ...", 0.7, 0.7, 0.7, 1, UIFont.Small, true)
    self:addChild(self.statusLabel)

    self:refreshLimbList()
end

-------------------------------------------------
-- Helpers
-------------------------------------------------
function SCHealthTab:getSelectedBodyPart()
    -- Read selection from the list (always reliable)
    local idx = self.limbList.selected
    if idx and idx > 0 and self.limbList.items[idx] then
        return self.limbList.items[idx].item
    end
    return nil
end

function SCHealthTab:getPlayerBodyPart(def)
    local player = getPlayer()
    if not player or not def then return nil end
    local bd = player:getBodyDamage()
    return bd:getBodyPart(def.type)
end

function SCHealthTab:refreshLimbList()
    -- Update paperdoll colors
    local player = getPlayer()
    if not player then return end
    local bd = player:getBodyDamage()
    if self.bodyPanel then
        for _, def in ipairs(self:getBodyPartDefs()) do
            local bp = bd:getBodyPart(def.type)
            if bp then
                self.bodyPanel:setValue(def.type, bp:getHealth() / 100)
            end
        end
    end
    -- Update list text with current HP and injury status
    if self.limbList then
        local savedSel = self.limbList.selected
        self.limbList:clear()
        for _, def in ipairs(self:getBodyPartDefs()) do
            local bp = bd:getBodyPart(def.type)
            local status = def.name
            if bp then
                local hp = math.floor(bp:getHealth())
                local injuries = {}
                if bp:scratched() then table.insert(injuries, "Scr") end
                if bp:isCut() then table.insert(injuries, "Cut") end
                if bp:bitten() then table.insert(injuries, "BIT") end
                if bp:getBurnTime() > 0 then table.insert(injuries, "Brn") end
                if bp:getFractureTime() > 0 then table.insert(injuries, "Frc") end
                if bp:getBleedingTime() > 0 then table.insert(injuries, "Bld") end
                if bp:bandaged() then table.insert(injuries, "Bnd") end
                local inj = #injuries > 0 and (" " .. table.concat(injuries, ",")) or ""
                status = string.format("%s %d%%%s", def.name, hp, inj)
            end
            self.limbList:addItem(status, def)
        end
        if savedSel and savedSel > 0 and savedSel <= #self.limbList.items then
            self.limbList.selected = savedSel
        end
    end
end

-- Paperdoll click syncs to list selection
function SCHealthTab:onBodyPartSelected(bp)
    if bp and self.limbList then
        for i, def in ipairs(self:getBodyPartDefs()) do
            if def.type == bp.bodyPartType then
                self.limbList.selected = i
                break
            end
        end
    end
end

-------------------------------------------------
-- GLOBAL CALLBACKS
-------------------------------------------------
function SCHealthTab:onFullHeal()
    local player = getPlayer()
    if not player then return end
    player:getBodyDamage():RestoreToFullHealth()
    player:getStats():setHealth(1)
    self:refreshLimbList()
end

function SCHealthTab:onCureAll()
    local player = getPlayer()
    if not player then return end
    local bd = player:getBodyDamage()
    bd:setInfected(false)
    bd:setInfectionLevel(0)
    bd:setInfectionTime(-1)
    bd:setInfectionMortalityDuration(-1)
    bd:setFakeInfected(false)
    for i = 0, bd:getBodyParts():size() - 1 do
        local bp = bd:getBodyParts():get(i)
        bp:SetInfected(false)
        bp:setInfectedWound(false)
    end
    self:refreshLimbList()
end

function SCHealthTab:onFixAllLimbs()
    local player = getPlayer()
    if not player then return end
    local bd = player:getBodyDamage()
    for i = 0, bd:getBodyParts():size() - 1 do
        local bp = bd:getBodyParts():get(i)
        bp:setHealth(100)
        bp:setFractureTime(0)
        bp:setSplintFactor(0)
        bp:setHaveBullet(false, 0)
        bp:setDeepWoundTime(0)
        bp:setBurnTime(0)
        bp:setBleedingTime(0)
        bp:setStitchTime(0)
        bp:setCutTime(0)
        bp:setScratched(false, false)
        bp:setBitten(false, false)
        bp:setInfectedWound(false)
        bp:setHaveGlass(false)
    end
    self:refreshLimbList()
end

function SCHealthTab:onKillSelf()
    local player = getPlayer()
    if not player then return end
    player:getBodyDamage():RestoreToFullHealth()
    player:setHealth(0)
end

function SCHealthTab:onZombifySelf()
    local player = getPlayer()
    if not player then return end
    local bd = player:getBodyDamage()
    bd:setInfected(true)
    bd:setInfectionLevel(1.0)
    bd:setInfectionTime(0)
    bd:setInfectionMortalityDuration(0)
end

function SCHealthTab:onInflictAllInjuries()
    local player = getPlayer()
    if not player then return end
    local bd = player:getBodyDamage()
    for i = 0, bd:getBodyParts():size() - 1 do
        local bp = bd:getBodyParts():get(i)
        bp:setScratched(true, true)
        bp:setBleedingTime(10)
        bp:setHealth(50)
    end
    self:refreshLimbList()
end

function SCHealthTab:onPreventDeathToggle(index, selected)
    if index == 1 then
        SuperCheat.setToggle("preventDeath", selected)
    end
end

-------------------------------------------------
-- BODY STATUS CALLBACKS
-------------------------------------------------
function SCHealthTab:onSetTemp()
    local player = getPlayer()
    if not player then return end
    local val = tonumber(self.tempEntry:getText()) or 37
    val = math.max(20, math.min(45, val))
    player:getBodyDamage():setTemperature(val)
end

function SCHealthTab:onSetBlood()
    local player = getPlayer()
    if not player then return end
    local val = tonumber(self.bloodEntry:getText()) or 100
    val = math.max(0, math.min(100, val))
    -- PZ uses 0-100 for blood level on body damage
    local bd = player:getBodyDamage()
    -- Iterate to approximate the blood level via health restoration
    for i = 0, bd:getBodyParts():size() - 1 do
        local bp = bd:getBodyParts():get(i)
        bp:setBleedingTime(0)
    end
    -- Direct method if available
    if bd.setBloodLevel then
        bd:setBloodLevel(val)
    end
end

function SCHealthTab:onSetCalories()
    local player = getPlayer()
    if not player then return end
    local val = tonumber(self.caloriesEntry:getText()) or 2000
    val = math.max(0, math.min(5000, val))
    player:getNutrition():setCalories(val)
end

function SCHealthTab:onSetWeight()
    local player = getPlayer()
    if not player then return end
    local val = tonumber(self.weightEntry:getText()) or 80
    val = math.max(40, math.min(150, val))
    player:getNutrition():setWeight(val)
end

function SCHealthTab:onSetInfection()
    local player = getPlayer()
    if not player then return end
    local val = tonumber(self.infectionEntry:getText()) or 0
    val = math.max(0, math.min(100, val))
    local bd = player:getBodyDamage()
    if val > 0 then
        bd:setInfected(true)
        bd:setInfectionLevel(val / 100.0)
    else
        bd:setInfected(false)
        bd:setInfectionLevel(0)
        bd:setInfectionTime(-1)
    end
end

function SCHealthTab:onCureVirus()
    local player = getPlayer()
    if not player then return end
    local bd = player:getBodyDamage()
    bd:setInfected(false)
    bd:setInfectionLevel(0)
    bd:setInfectionTime(-1)
    bd:setInfectionMortalityDuration(-1)
    bd:setFakeInfected(false)
end

-------------------------------------------------
-- PER-LIMB CALLBACKS
-------------------------------------------------
function SCHealthTab:onSetLimbHP()
    local def = self:getSelectedBodyPart()
    if not def then return end
    local bp = self:getPlayerBodyPart(def)
    if not bp then return end
    local val = tonumber(self.limbHPEntry:getText()) or 100
    val = math.max(0, math.min(100, val))
    bp:setHealth(val)
    self:refreshLimbList()
end

function SCHealthTab:onHealLimb()
    local def = self:getSelectedBodyPart()
    if not def then return end
    local bp = self:getPlayerBodyPart(def)
    if not bp then return end
    bp:setHealth(100)
    bp:setFractureTime(0)
    bp:setSplintFactor(0)
    bp:setHaveBullet(false, 0)
    bp:setDeepWoundTime(0)
    bp:setBurnTime(0)
    bp:setBleedingTime(0)
    bp:setStitchTime(0)
    bp:setCutTime(0)
    bp:setScratched(false, false)
    bp:setBitten(false, false)
    bp:setInfectedWound(false)
    bp:setHaveGlass(false)
    bp:setAdditionalPain(0)
    self:refreshLimbList()
end

function SCHealthTab:onInflictScratch()
    local def = self:getSelectedBodyPart()
    if not def then return end
    local bp = self:getPlayerBodyPart(def)
    if not bp then return end
    bp:setScratched(true, true)
    self:refreshLimbList()
end

function SCHealthTab:onInflictCut()
    local def = self:getSelectedBodyPart()
    if not def then return end
    local bp = self:getPlayerBodyPart(def)
    if not bp then return end
    bp:setCutTime(100)
    bp:setBleedingTime(5)
    self:refreshLimbList()
end

function SCHealthTab:onInflictDeepWound()
    local def = self:getSelectedBodyPart()
    if not def then return end
    local bp = self:getPlayerBodyPart(def)
    if not bp then return end
    bp:setDeepWoundTime(100)
    bp:setBleedingTime(10)
    self:refreshLimbList()
end

function SCHealthTab:onInflictBite()
    local def = self:getSelectedBodyPart()
    if not def then return end
    local bp = self:getPlayerBodyPart(def)
    if not bp then return end
    bp:setBitten(true, true)
    self:refreshLimbList()
end

function SCHealthTab:onInflictBurn()
    local def = self:getSelectedBodyPart()
    if not def then return end
    local bp = self:getPlayerBodyPart(def)
    if not bp then return end
    bp:setBurnTime(100)
    self:refreshLimbList()
end

function SCHealthTab:onInflictFracture()
    local def = self:getSelectedBodyPart()
    if not def then return end
    local bp = self:getPlayerBodyPart(def)
    if not bp then return end
    bp:setFractureTime(100)
    self:refreshLimbList()
end

function SCHealthTab:onInflictBullet()
    local def = self:getSelectedBodyPart()
    if not def then return end
    local bp = self:getPlayerBodyPart(def)
    if not bp then return end
    bp:setHaveBullet(true, 0)
    bp:setDeepWoundTime(100)
    bp:setBleedingTime(10)
    self:refreshLimbList()
end

function SCHealthTab:onInflictGlass()
    local def = self:getSelectedBodyPart()
    if not def then return end
    local bp = self:getPlayerBodyPart(def)
    if not bp then return end
    bp:setHaveGlass(true)
    bp:setCutTime(80)
    bp:setBleedingTime(5)
    self:refreshLimbList()
end

function SCHealthTab:onToggleBleeding()
    local def = self:getSelectedBodyPart()
    if not def then return end
    local bp = self:getPlayerBodyPart(def)
    if not bp then return end
    if bp:getBleedingTime() > 0 then
        bp:setBleedingTime(0)
    else
        bp:setBleedingTime(10)
    end
    self:refreshLimbList()
end

function SCHealthTab:onToggleInfectedWound()
    local def = self:getSelectedBodyPart()
    if not def then return end
    local bp = self:getPlayerBodyPart(def)
    if not bp then return end
    bp:setInfectedWound(not bp:isInfectedWound())
    self:refreshLimbList()
end

function SCHealthTab:onToggleBandage()
    local def = self:getSelectedBodyPart()
    if not def then return end
    local bp = self:getPlayerBodyPart(def)
    if not bp then return end
    bp:setBandaged(not bp:bandaged())
    self:refreshLimbList()
end

function SCHealthTab:onToggleSplint()
    local def = self:getSelectedBodyPart()
    if not def then return end
    local bp = self:getPlayerBodyPart(def)
    if not bp then return end
    if bp:getSplintFactor() > 0 then
        bp:setSplintFactor(0)
    else
        bp:setSplintFactor(1)
    end
    self:refreshLimbList()
end

function SCHealthTab:onCureLimbWoundInfection()
    local def = self:getSelectedBodyPart()
    if not def then return end
    local bp = self:getPlayerBodyPart(def)
    if not bp then return end
    bp:setInfectedWound(false)
    bp:SetInfected(false)
    self:refreshLimbList()
end

function SCHealthTab:onToggleZombieBiteInfection()
    local def = self:getSelectedBodyPart()
    if not def then return end
    local bp = self:getPlayerBodyPart(def)
    if not bp then return end
    local player = getPlayer()
    if not player then return end
    local bd = player:getBodyDamage()
    if bp:IsInfected() then
        bp:SetInfected(false)
        -- Check if any limb still infected, if not clear global infection
        local anyInfected = false
        for i = 0, bd:getBodyParts():size() - 1 do
            if bd:getBodyParts():get(i):IsInfected() then
                anyInfected = true
                break
            end
        end
        if not anyInfected then
            bd:setInfected(false)
            bd:setInfectionLevel(0)
            bd:setInfectionTime(-1)
            bd:setInfectionMortalityDuration(-1)
        end
    else
        bp:SetInfected(true)
        bd:setInfected(true)
        bd:setInfectionLevel(0.01)
    end
    self:refreshLimbList()
end

function SCHealthTab:onSetLimbPain()
    local def = self:getSelectedBodyPart()
    if not def then return end
    local bp = self:getPlayerBodyPart(def)
    if not bp then return end
    local val = tonumber(self.limbPainEntry:getText()) or 0
    val = math.max(0, math.min(100, val))
    bp:setAdditionalPain(val)
    self:refreshLimbList()
end

-------------------------------------------------
-- Live updates
-------------------------------------------------
function SCHealthTab:prerender()
    ISPanel.prerender(self)
    if not self._synced then
        self._synced = true
        self.preventDeathBox:setSelected(1, SuperCheat.toggles.preventDeath == true)
        -- Auto-populate text fields with current values
        local player = getPlayer()
        if player then
            local bd = player:getBodyDamage()
            self.tempEntry:setText(string.format("%.1f", bd:getTemperature()))
            self.caloriesEntry:setText(tostring(math.floor(player:getNutrition():getCalories())))
            self.weightEntry:setText(tostring(math.floor(player:getNutrition():getWeight())))
            local infLvl = bd:getInfectionLevel()
            self.infectionEntry:setText(tostring(math.floor(infLvl * 100)))
            self.bloodEntry:setText(tostring(math.floor(bd:getOverallBodyHealth())))
        end
    end
    self._tick = (self._tick or 0) + 1
    if self._tick % 60 == 0 then
        self:refreshLimbList()
        -- Update status bar
        local player = getPlayer()
        if player and self.statusLabel then
            local bd = player:getBodyDamage()
            local health = math.floor(bd:getOverallBodyHealth())
            local temp = string.format("%.1f", bd:getTemperature())
            local infected = bd:isInfected() and "YES" or "No"
            self.statusLabel.name = string.format(
                "Overall Health: %d%%  |  Temp: %s C  |  Zombie Infected: %s",
                health, temp, infected)
        end
        -- Update selected limb info
        local def = self:getSelectedBodyPart()
        if def and self.limbInfoLabel then
            local bp = self:getPlayerBodyPart(def)
            if bp then
                local pain = math.floor(bp:getAdditionalPain())
                self.limbInfoLabel.name = string.format(
                    "Selected: %s  |  HP: %d  |  Pain: %d  |  Bleed: %.1f",
                    def.name, math.floor(bp:getHealth()), pain, bp:getBleedingTime())
            end
        end
    end
end

function SCHealthTab:setVisible(visible)
    ISPanel.setVisible(self, visible)
    if visible then self._synced = false end
end
