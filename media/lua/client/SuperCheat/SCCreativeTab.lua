--[[
    Brine's Cheat Engine - Creative Tab
    Free building, infinite utilities, farming, object manipulation.
]]

require "ISUI/ISPanel"
require "ISUI/ISButton"
require "ISUI/ISLabel"
require "ISUI/ISTickBox"
require "ISUI/ISTextEntryBox"
require "SuperCheat/SCMain"

SCCreativeTab = ISPanel:derive("SCCreativeTab")

function SCCreativeTab:new(x, y, w, h)
    local o = ISPanel.new(self, x, y, w, h)
    o.background = false
    return o
end

function SCCreativeTab:createChildren()
    ISPanel.createChildren(self)

    local x = 20
    local y = 15
    local w = self.width - 40
    local btnH = 28
    local btnW = math.floor((w - 10) / 2)

    -------------------------------------------------
    -- TOGGLES
    -------------------------------------------------
    local lbl = ISLabel:new(x, y, 20, "CREATIVE TOGGLES", 1, 1, 0.5, 1, UIFont.Medium, true)
    self:addChild(lbl)
    y = y + 24

    self.toggleNames = {
        "freeBuild",
        "infinitePower",
        "infiniteWater",
    }
    self.toggleLabels = {
        "Free Build (no materials/skills needed)",
        "Infinite Power (electricity always on)",
        "Infinite Water (plumbing always on)",
    }

    self.tickBox = ISTickBox:new(x, y, w, 20, "", self, self.onToggleChanged)
    self.tickBox:initialise()
    self.tickBox:instantiate()
    for _, label in ipairs(self.toggleLabels) do
        self.tickBox:addOption(label)
    end
    self:addChild(self.tickBox)
    y = y + self.tickBox:getHeight() + 12

    -------------------------------------------------
    -- FARMING
    -------------------------------------------------
    local lbl2 = ISLabel:new(x, y, 20, "FARMING", 1, 1, 0.5, 1, UIFont.Medium, true)
    self:addChild(lbl2)
    y = y + 24

    local growBtn = ISButton:new(x, y, btnW, btnH, "Grow Nearby Crops", self, self.onGrowCrops)
    growBtn:initialise(); growBtn:instantiate()
    growBtn.borderColor = {r=0.4, g=0.8, b=0.4, a=1}
    self:addChild(growBtn)

    local fillRainBtn = ISButton:new(x + btnW + 10, y, btnW, btnH, "Fill Rain Collectors", self, self.onFillRainCollectors)
    fillRainBtn:initialise(); fillRainBtn:instantiate()
    fillRainBtn.borderColor = {r=0.4, g=0.4, b=0.8, a=1}
    self:addChild(fillRainBtn)
    y = y + btnH + 10

    -------------------------------------------------
    -- GENERATORS
    -------------------------------------------------
    local lbl3 = ISLabel:new(x, y, 20, "GENERATORS", 1, 1, 0.5, 1, UIFont.Medium, true)
    self:addChild(lbl3)
    y = y + 24

    local fuelGenBtn = ISButton:new(x, y, btnW, btnH, "Fuel All Nearby Gens", self, self.onFuelGenerators)
    fuelGenBtn:initialise(); fuelGenBtn:instantiate()
    self:addChild(fuelGenBtn)

    local condGenBtn = ISButton:new(x + btnW + 10, y, btnW, btnH, "Fix All Nearby Gens", self, self.onFixGenerators)
    condGenBtn:initialise(); condGenBtn:instantiate()
    condGenBtn.borderColor = {r=0.4, g=0.8, b=0.4, a=1}
    self:addChild(condGenBtn)
    y = y + btnH + 10

    -------------------------------------------------
    -- DOORS & BARRICADES
    -------------------------------------------------
    local lbl4 = ISLabel:new(x, y, 20, "DOORS & BARRICADES", 1, 1, 0.5, 1, UIFont.Medium, true)
    self:addChild(lbl4)
    y = y + 24

    local halfBtnW = math.floor((w - 30) / 4)

    local unlockBtn = ISButton:new(x, y, halfBtnW, btnH, "Unlock Nearby", self, self.onUnlockDoors)
    unlockBtn:initialise(); unlockBtn:instantiate()
    self:addChild(unlockBtn)

    local lockBtn = ISButton:new(x + halfBtnW + 10, y, halfBtnW, btnH, "Lock Nearby", self, self.onLockDoors)
    lockBtn:initialise(); lockBtn:instantiate()
    self:addChild(lockBtn)

    local unbarBtn = ISButton:new(x + (halfBtnW + 10) * 2, y, halfBtnW, btnH, "Unbarricade", self, self.onUnbarricade)
    unbarBtn:initialise(); unbarBtn:instantiate()
    self:addChild(unbarBtn)

    local barBtn = ISButton:new(x + (halfBtnW + 10) * 3, y, halfBtnW, btnH, "Barricade", self, self.onBarricade)
    barBtn:initialise(); barBtn:instantiate()
    self:addChild(barBtn)
    y = y + btnH + 4

    -- Barricade level controls
    local bLvlLbl = ISLabel:new(x, y + 3, 20, "Planks:", 1, 1, 1, 1, UIFont.Small, true)
    self:addChild(bLvlLbl)
    self.plankLevelEntry = ISTextEntryBox:new("4", x + 50, y, 30, 22)
    self.plankLevelEntry:initialise(); self.plankLevelEntry:instantiate()
    self:addChild(self.plankLevelEntry)
    local addPlankBtn = ISButton:new(x + 86, y, 80, 22, "Add Planks", self, self.onAddPlanks)
    addPlankBtn:initialise(); addPlankBtn:instantiate()
    self:addChild(addPlankBtn)

    local mLvlLbl = ISLabel:new(x + 180, y + 3, 20, "Metal:", 1, 1, 1, 1, UIFont.Small, true)
    self:addChild(mLvlLbl)
    self.metalLevelEntry = ISTextEntryBox:new("3", x + 225, y, 30, 22)
    self.metalLevelEntry:initialise(); self.metalLevelEntry:instantiate()
    self:addChild(self.metalLevelEntry)
    local addMetalBtn = ISButton:new(x + 260, y, 85, 22, "Add Metal", self, self.onAddMetal)
    addMetalBtn:initialise(); addMetalBtn:instantiate()
    self:addChild(addMetalBtn)
    y = y + 28

    -------------------------------------------------
    -- DESTRUCTION & CLEANUP
    -------------------------------------------------
    local lbl5 = ISLabel:new(x, y, 20, "WORLD MANIPULATION", 1, 1, 0.5, 1, UIFont.Medium, true)
    self:addChild(lbl5)
    y = y + 24

    local trashLbl = ISLabel:new(x, y + 3, 20, "Radius:", 1, 1, 1, 1, UIFont.Small, true)
    self:addChild(trashLbl)
    self.radiusEntry = ISTextEntryBox:new("10", x + 55, y, 50, 24)
    self.radiusEntry:initialise(); self.radiusEntry:instantiate()
    self:addChild(self.radiusEntry)
    y = y + 30

    local cleanCorpBtn = ISButton:new(x, y, btnW, btnH, "Clean Blood/Corpses", self, self.onCleanBlood)
    cleanCorpBtn:initialise(); cleanCorpBtn:instantiate()
    self:addChild(cleanCorpBtn)

    local removeItemsBtn = ISButton:new(x + btnW + 10, y, btnW, btnH, "Remove Ground Items", self, self.onRemoveGroundItems)
    removeItemsBtn:initialise(); removeItemsBtn:instantiate()
    removeItemsBtn.borderColor = {r=0.8, g=0.4, b=0.4, a=1}
    self:addChild(removeItemsBtn)
    y = y + btnH + 4

    local vacuumBtn = ISButton:new(x, y, btnW, btnH, "Vacuum Items to Inv", self, self.onVacuumItems)
    vacuumBtn:initialise(); vacuumBtn:instantiate()
    vacuumBtn.borderColor = {r=0.4, g=0.8, b=0.4, a=1}
    self:addChild(vacuumBtn)

    local growTreeBtn = ISButton:new(x + btnW + 10, y, btnW, btnH, "Regrow Trees Nearby", self, self.onRegrowTrees)
    growTreeBtn:initialise(); growTreeBtn:instantiate()
    self:addChild(growTreeBtn)
    y = y + btnH + 10

    -------------------------------------------------
    -- FIRE
    -------------------------------------------------
    local lbl6 = ISLabel:new(x, y, 20, "FIRE CONTROL", 1, 1, 0.5, 1, UIFont.Medium, true)
    self:addChild(lbl6)
    y = y + 24

    local fireBtn = ISButton:new(x, y, btnW, btnH, "Start Fire at Player", self, self.onStartFire)
    fireBtn:initialise(); fireBtn:instantiate()
    fireBtn.borderColor = {r=0.8, g=0.4, b=0.2, a=1}
    self:addChild(fireBtn)

    local extinguishBtn = ISButton:new(x + btnW + 10, y, btnW, btnH, "Extinguish Nearby", self, self.onExtinguish)
    extinguishBtn:initialise(); extinguishBtn:instantiate()
    extinguishBtn.borderColor = {r=0.4, g=0.4, b=0.8, a=1}
    self:addChild(extinguishBtn)
    y = y + btnH + 4

    -- Brush tools row
    local fireBrushBtn = ISButton:new(x, y, btnW, btnH, "Fire Brush (click to burn)", self, self.onToggleFireBrush)
    fireBrushBtn:initialise(); fireBrushBtn:instantiate()
    fireBrushBtn.borderColor = {r=0.8, g=0.6, b=0.2, a=1}
    self:addChild(fireBrushBtn)
    self.fireBrushBtn = fireBrushBtn

    local deleteBrushBtn = ISButton:new(x + btnW + 10, y, btnW, btnH, "Delete Brush (click to remove)", self, self.onToggleDeleteBrush)
    deleteBrushBtn:initialise(); deleteBrushBtn:instantiate()
    deleteBrushBtn.borderColor = {r=0.8, g=0.6, b=0.2, a=1}
    self:addChild(deleteBrushBtn)
    self.deleteBrushBtn = deleteBrushBtn
    y = y + btnH + 10

    -------------------------------------------------
    -- TILE PAINTER
    -------------------------------------------------
    local lbl6b = ISLabel:new(x, y, 20, "TILE PAINTER", 1, 1, 0.5, 1, UIFont.Medium, true)
    self:addChild(lbl6b)
    y = y + 22

    local spLbl = ISLabel:new(x, y + 3, 20, "Sprite:", 1, 1, 1, 1, UIFont.Small, true)
    self:addChild(spLbl)
    self.tileSpriteEntry = ISTextEntryBox:new("", x + 52, y, w - 290, 22)
    self.tileSpriteEntry:initialise(); self.tileSpriteEntry:instantiate()
    self:addChild(self.tileSpriteEntry)

    local pickBtn = ISButton:new(x + w - 230, y, 110, 22, "Pick From Ground", self, self.onPickTileFromGround)
    pickBtn:initialise(); pickBtn:instantiate()
    pickBtn.borderColor = {r=0.4, g=0.6, b=0.8, a=1}
    self:addChild(pickBtn)

    local tileBrushBtn = ISButton:new(x + w - 112, y, 112, 22, "Tile Brush (click to paint)", self, self.onToggleTileBrush)
    tileBrushBtn:initialise(); tileBrushBtn:instantiate()
    tileBrushBtn.borderColor = {r=0.8, g=0.6, b=0.2, a=1}
    self:addChild(tileBrushBtn)
    self.tileBrushBtn = tileBrushBtn
    y = y + 28

    -------------------------------------------------
    -- OBJECT INTERACTIONS
    -------------------------------------------------
    local lbl6a = ISLabel:new(x, y, 20, "OBJECT INTERACTIONS", 1, 1, 0.5, 1, UIFont.Medium, true)
    self:addChild(lbl6a)
    y = y + 22

    local restoreWinBtn = ISButton:new(x, y, btnW, btnH, "Restore Nearby Windows", self, self.onRestoreWindows)
    restoreWinBtn:initialise(); restoreWinBtn:instantiate()
    self:addChild(restoreWinBtn)

    local doorKeyBtn = ISButton:new(x + btnW + 10, y, btnW, btnH, "Spawn Door Key", self, self.onSpawnDoorKey)
    doorKeyBtn:initialise(); doorKeyBtn:instantiate()
    self:addChild(doorKeyBtn)
    y = y + btnH + 3

    local inspectBtn = ISButton:new(x, y, w, btnH, "Inspector (click any tile to inspect)", self, self.onToggleInspector)
    inspectBtn:initialise(); inspectBtn:instantiate()
    inspectBtn.borderColor = {r=0.8, g=0.6, b=0.2, a=1}
    self:addChild(inspectBtn)
    self.inspectBtn = inspectBtn
    y = y + btnH + 10

    -------------------------------------------------
    -- CRAFTING STATIONS
    -------------------------------------------------
    local lbl7 = ISLabel:new(x, y, 20, "CRAFTING STATIONS", 1, 1, 0.5, 1, UIFont.Medium, true)
    self:addChild(lbl7)
    y = y + 22

    local stations = {
        {"Campfire",       "campfire"},
        {"Oven / Stove",   "stove"},
        {"BBQ",            "barbecue"},
        {"Fireplace",      "fireplace"},
        {"Metal Welder",   "workbench"},
    }

    local sBtnW = math.floor((w - 20) / 3)
    local col = 0
    for _, s in ipairs(stations) do
        local bx = x + col * (sBtnW + 10)
        local btn = ISButton:new(bx, y, sBtnW, btnH, s[1], self, self.onOpenCraftStation)
        btn:initialise(); btn:instantiate()
        btn.stationType = s[2]
        self:addChild(btn)
        col = col + 1
        if col >= 3 then
            col = 0
            y = y + btnH + 3
        end
    end
    if col > 0 then y = y + btnH + 3 end
    y = y + 4

    -------------------------------------------------
    -- POCKET DIMENSION (infinite storage)
    -------------------------------------------------
    local lbl8 = ISLabel:new(x, y, 20, "POCKET DIMENSION", 1, 1, 0.5, 1, UIFont.Medium, true)
    self:addChild(lbl8)
    y = y + 22

    local pocketBtn = ISButton:new(x, y, btnW, btnH, "Open Pocket Storage", self, self.onOpenPocketStorage)
    pocketBtn:initialise(); pocketBtn:instantiate()
    pocketBtn.borderColor = {r=0.4, g=0.6, b=0.8, a=1}
    self:addChild(pocketBtn)

    local closePocketBtn = ISButton:new(x + btnW + 10, y, btnW, btnH, "Clear Pocket Storage", self, self.onClearPocketStorage)
    closePocketBtn:initialise(); closePocketBtn:instantiate()
    closePocketBtn.borderColor = {r=0.8, g=0.4, b=0.4, a=1}
    self:addChild(closePocketBtn)
    y = y + btnH + 10

    -------------------------------------------------
    -- AIRDROP SYSTEM
    -------------------------------------------------
    local lbl9 = ISLabel:new(x, y, 20, "AIRDROP SYSTEM", 1, 1, 0.5, 1, UIFont.Medium, true)
    self:addChild(lbl9)
    y = y + 22

    local dropXLbl = ISLabel:new(x, y + 3, 20, "X:", 1, 1, 1, 1, UIFont.Small, true)
    self:addChild(dropXLbl)
    self.dropXEntry = ISTextEntryBox:new("0", x + 18, y, 60, 22)
    self.dropXEntry:initialise(); self.dropXEntry:instantiate()
    self:addChild(self.dropXEntry)

    local dropYLbl = ISLabel:new(x + 86, y + 3, 20, "Y:", 1, 1, 1, 1, UIFont.Small, true)
    self:addChild(dropYLbl)
    self.dropYEntry = ISTextEntryBox:new("0", x + 104, y, 60, 22)
    self.dropYEntry:initialise(); self.dropYEntry:instantiate()
    self:addChild(self.dropYEntry)

    local dropHereBtn = ISButton:new(x + 172, y, 70, 22, "Use Here", self, self.onDropUseHere)
    dropHereBtn:initialise(); dropHereBtn:instantiate()
    self:addChild(dropHereBtn)

    local callDropBtn = ISButton:new(x + 250, y, 100, 22, "Call Airdrop!", self, self.onCallAirdrop)
    callDropBtn:initialise(); callDropBtn:instantiate()
    callDropBtn.borderColor = {r=0.4, g=0.8, b=0.4, a=1}
    self:addChild(callDropBtn)
    y = y + 26

    -- Loot category buttons
    local dropCats = {"Weapons", "Food", "Medical", "Tools", "Building", "Mixed"}
    self.selectedDropCat = "Mixed"
    self.dropCatButtons = {}
    local dcBtnW = math.floor((w - 50) / 6)
    for i, cat in ipairs(dropCats) do
        local dcBtn = ISButton:new(x + (i - 1) * (dcBtnW + 10), y, dcBtnW, 22, cat, self, self.onSetDropCategory)
        dcBtn:initialise(); dcBtn:instantiate()
        dcBtn.catName = cat
        if cat == "Mixed" then
            dcBtn.borderColor = {r=0.4, g=0.8, b=0.4, a=1}
        end
        self:addChild(dcBtn)
        table.insert(self.dropCatButtons, dcBtn)
    end
    y = y + 26

    -- Drop count
    local dropCountLbl = ISLabel:new(x, y + 3, 20, "Items:", 1, 1, 1, 1, UIFont.Small, true)
    self:addChild(dropCountLbl)
    self.dropCountEntry = ISTextEntryBox:new("10", x + 45, y, 40, 22)
    self.dropCountEntry:initialise(); self.dropCountEntry:instantiate()
    self:addChild(self.dropCountEntry)

    self.dropStatusLabel = ISLabel:new(x + 95, y + 3, 20, "", 0.7, 0.7, 0.7, 1, UIFont.Small, true)
    self:addChild(self.dropStatusLabel)
end

-------------------------------------------------
-- Callbacks
-------------------------------------------------
function SCCreativeTab:prerender()
    ISPanel.prerender(self)
    if not self._synced then
        self._synced = true
        for i, name in ipairs(self.toggleNames) do
            self.tickBox:setSelected(i, SuperCheat.toggles[name] == true)
        end
    end
    -- Brush button visual sync
    if self.fireBrushBtn then
        if SuperCheat._fireBrushMode then
            self.fireBrushBtn.borderColor = {r=0.2, g=0.9, b=0.2, a=1}
            self.fireBrushBtn.title = "Fire Brush: ON (ESC off)"
        else
            self.fireBrushBtn.borderColor = {r=0.8, g=0.6, b=0.2, a=1}
            self.fireBrushBtn.title = "Fire Brush (click to burn)"
        end
    end
    if self.deleteBrushBtn then
        if SuperCheat._deleteBrushMode then
            self.deleteBrushBtn.borderColor = {r=0.2, g=0.9, b=0.2, a=1}
            self.deleteBrushBtn.title = "Delete Brush: ON (ESC off)"
        else
            self.deleteBrushBtn.borderColor = {r=0.8, g=0.6, b=0.2, a=1}
            self.deleteBrushBtn.title = "Delete Brush (click to remove)"
        end
    end
    if self.tileBrushBtn then
        if SuperCheat._tilePaintMode then
            self.tileBrushBtn.borderColor = {r=0.2, g=0.9, b=0.2, a=1}
            self.tileBrushBtn.title = "Tile Brush: ON (ESC off)"
        else
            self.tileBrushBtn.borderColor = {r=0.8, g=0.6, b=0.2, a=1}
            self.tileBrushBtn.title = "Tile Brush (click to paint)"
        end
    end
    if self.inspectBtn then
        if SuperCheat._inspectorMode then
            self.inspectBtn.borderColor = {r=0.2, g=0.9, b=0.2, a=1}
            self.inspectBtn.title = "Inspector: ON (click tile, ESC off)"
        else
            self.inspectBtn.borderColor = {r=0.8, g=0.6, b=0.2, a=1}
            self.inspectBtn.title = "Inspector (click any tile to inspect)"
        end
    end
end

function SCCreativeTab:setVisible(visible)
    ISPanel.setVisible(self, visible)
    if visible then self._synced = false end
end

function SCCreativeTab:onToggleChanged(index, selected)
    local name = self.toggleNames[index]
    if name then
        SuperCheat.setToggle(name, selected)

        -- Handle free build
        if name == "freeBuild" then
            local player = getPlayer()
            if player then
                if selected then
                    ISBuildMenu.cheat = true
                else
                    ISBuildMenu.cheat = false
                end
            end
        end

        -- Handle infinite power
        if name == "infinitePower" then
            if selected then
                SandboxVars.ElecShutModifier = -1
            else
                SandboxVars.ElecShutModifier = 14
            end
        end

        -- Handle infinite water
        if name == "infiniteWater" then
            if selected then
                SandboxVars.WaterShutModifier = -1
            else
                SandboxVars.WaterShutModifier = 14
            end
        end
    end
end

function SCCreativeTab:getRadius()
    local r = tonumber(self.radiusEntry:getText()) or 10
    return math.max(1, math.min(100, r))
end

function SCCreativeTab:onGrowCrops()
    local player = getPlayer()
    if not player then return end
    local px, py, pz = math.floor(player:getX()), math.floor(player:getY()), math.floor(player:getZ())
    local radius = self:getRadius()
    for dx = -radius, radius do
        for dy = -radius, radius do
            local sq = getCell():getGridSquare(px + dx, py + dy, pz)
            if sq then
                for i = 0, sq:getObjects():size() - 1 do
                    local obj = sq:getObjects():get(i)
                    if obj and instanceof(obj, "IsoObject") then
                        local sprite = obj:getSprite()
                        if sprite then
                            local props = sprite:getProperties()
                            if props and props:Is("water") then
                                -- This is a plumbed item
                            end
                        end
                    end
                end
            end
        end
    end
    -- Alternative: use farming system directly
    local cell = getCell()
    if cell then
        for dx = -radius, radius do
            for dy = -radius, radius do
                local sq = cell:getGridSquare(px + dx, py + dy, pz)
                if sq then
                    for i = 0, sq:getObjects():size() - 1 do
                        local obj = sq:getObjects():get(i)
                        if obj and instanceof(obj, "IsoObject") and obj:getModData() then
                            local md = obj:getModData()
                            if md.farmingPhase then
                                md.farmingPhase = "phasenow"
                                md.nbOfGrowDone = md.nbOfGrowNeeded or 100
                            end
                        end
                    end
                end
            end
        end
    end
end

function SCCreativeTab:onFillRainCollectors()
    local player = getPlayer()
    if not player then return end
    local px, py, pz = math.floor(player:getX()), math.floor(player:getY()), math.floor(player:getZ())
    local radius = self:getRadius()
    for dx = -radius, radius do
        for dy = -radius, radius do
            local sq = getCell():getGridSquare(px + dx, py + dy, pz)
            if sq then
                for i = 0, sq:getObjects():size() - 1 do
                    local obj = sq:getObjects():get(i)
                    if obj then
                        local container = obj:getContainer()
                        if container then
                            -- Check if it's a rain collector barrel
                            local sprite = obj:getSpriteName() or ""
                            if string.find(sprite, "rain") or string.find(sprite, "barrel") then
                                container:setWaterAmount(container:getCapacity())
                            end
                        end
                        -- Also check water property
                        if obj:getWaterAmount() then
                            if obj:getWaterMax() and obj:getWaterMax() > 0 then
                                obj:setWaterAmount(obj:getWaterMax())
                            end
                        end
                    end
                end
            end
        end
    end
end

function SCCreativeTab:onFuelGenerators()
    local player = getPlayer()
    if not player then return end
    local px, py, pz = math.floor(player:getX()), math.floor(player:getY()), math.floor(player:getZ())
    local radius = self:getRadius()
    for dx = -radius, radius do
        for dy = -radius, radius do
            local sq = getCell():getGridSquare(px + dx, py + dy, pz)
            if sq and sq:haveElectricity() then
                local gen = sq:getGenerator()
                if gen then
                    gen:setFuel(100)
                end
            end
        end
    end
end

function SCCreativeTab:onFixGenerators()
    local player = getPlayer()
    if not player then return end
    local px, py, pz = math.floor(player:getX()), math.floor(player:getY()), math.floor(player:getZ())
    local radius = self:getRadius()
    for dx = -radius, radius do
        for dy = -radius, radius do
            local sq = getCell():getGridSquare(px + dx, py + dy, pz)
            if sq then
                local gen = sq:getGenerator()
                if gen then
                    gen:setFuel(100)
                    gen:setCondition(100)
                end
            end
        end
    end
end

function SCCreativeTab:onUnlockDoors()
    local player = getPlayer()
    if not player then return end
    local px, py, pz = math.floor(player:getX()), math.floor(player:getY()), math.floor(player:getZ())
    local radius = self:getRadius()
    for dx = -radius, radius do
        for dy = -radius, radius do
            local sq = getCell():getGridSquare(px + dx, py + dy, pz)
            if sq then
                for i = 0, sq:getObjects():size() - 1 do
                    local obj = sq:getObjects():get(i)
                    if obj and instanceof(obj, "IsoDoor") then
                        obj:setLockedByKey(false)
                        obj:setLocked(false)
                    elseif obj and instanceof(obj, "IsoThumpable") and obj:isDoor() then
                        obj:setLockedByKey(false)
                        obj:setLocked(false)
                    end
                end
            end
        end
    end
end

function SCCreativeTab:onLockDoors()
    local player = getPlayer()
    if not player then return end
    local px, py, pz = math.floor(player:getX()), math.floor(player:getY()), math.floor(player:getZ())
    local radius = self:getRadius()
    for dx = -radius, radius do
        for dy = -radius, radius do
            local sq = getCell():getGridSquare(px + dx, py + dy, pz)
            if sq then
                for i = 0, sq:getObjects():size() - 1 do
                    local obj = sq:getObjects():get(i)
                    if obj and instanceof(obj, "IsoDoor") then
                        obj:setLocked(true)
                    elseif obj and instanceof(obj, "IsoThumpable") and obj:isDoor() then
                        obj:setLocked(true)
                    end
                end
            end
        end
    end
end

function SCCreativeTab:onUnbarricade()
    local player = getPlayer()
    if not player then return end
    local px, py, pz = math.floor(player:getX()), math.floor(player:getY()), math.floor(player:getZ())
    local radius = self:getRadius()
    for dx = -radius, radius do
        for dy = -radius, radius do
            local sq = getCell():getGridSquare(px + dx, py + dy, pz)
            if sq then
                for i = 0, sq:getObjects():size() - 1 do
                    local obj = sq:getObjects():get(i)
                    if obj then
                        local barricade = obj:getBarricadeForCharacter(getPlayer())
                        if barricade then
                            barricade:setHealth(0)
                        end
                    end
                end
            end
        end
    end
end

function SCCreativeTab:onBarricade()
    -- Barricading requires materials in vanilla; this is a conceptual button
    -- In practice, free build mode + ISBuildMenu.cheat handles this
end

function SCCreativeTab:onCleanBlood()
    local player = getPlayer()
    if not player then return end
    local px, py, pz = math.floor(player:getX()), math.floor(player:getY()), math.floor(player:getZ())
    local radius = self:getRadius()
    for dx = -radius, radius do
        for dy = -radius, radius do
            local sq = getCell():getGridSquare(px + dx, py + dy, pz)
            if sq then
                -- Remove blood splats
                local splats = sq:getModData()
                if splats and splats.bloodSplats then
                    splats.bloodSplats = nil
                end
                -- Remove dead bodies from square
                for i = sq:getStaticMovingObjects():size() - 1, 0, -1 do
                    local obj = sq:getStaticMovingObjects():get(i)
                    if obj and instanceof(obj, "IsoDeadBody") then
                        sq:removeCorpse(obj, false)
                    end
                end
            end
        end
    end
end

function SCCreativeTab:onRemoveGroundItems()
    local player = getPlayer()
    if not player then return end
    local px, py, pz = math.floor(player:getX()), math.floor(player:getY()), math.floor(player:getZ())
    local radius = self:getRadius()
    for dx = -radius, radius do
        for dy = -radius, radius do
            local sq = getCell():getGridSquare(px + dx, py + dy, pz)
            if sq then
                local container = sq:getWorldObjects()
                if container then
                    for i = container:size() - 1, 0, -1 do
                        local wo = container:get(i)
                        if wo and instanceof(wo, "IsoWorldInventoryObject") then
                            sq:transmitRemoveItemFromSquare(wo)
                        end
                    end
                end
            end
        end
    end
end

function SCCreativeTab:onVacuumItems()
    local player = getPlayer()
    if not player then return end
    local px, py, pz = math.floor(player:getX()), math.floor(player:getY()), math.floor(player:getZ())
    local radius = self:getRadius()
    local inv = player:getInventory()
    for dx = -radius, radius do
        for dy = -radius, radius do
            local sq = getCell():getGridSquare(px + dx, py + dy, pz)
            if sq then
                local container = sq:getWorldObjects()
                if container then
                    for i = container:size() - 1, 0, -1 do
                        local wo = container:get(i)
                        if wo and instanceof(wo, "IsoWorldInventoryObject") then
                            local item = wo:getItem()
                            if item then
                                inv:AddItem(item)
                                sq:transmitRemoveItemFromSquare(wo)
                            end
                        end
                    end
                end
            end
        end
    end
end

function SCCreativeTab:onRegrowTrees()
    -- Tree regrowth is complex in PZ; this resets erosion on nearby squares
    local player = getPlayer()
    if not player then return end
    local px, py, pz = math.floor(player:getX()), math.floor(player:getY()), math.floor(player:getZ())
    local radius = self:getRadius()
    for dx = -radius, radius do
        for dy = -radius, radius do
            local sq = getCell():getGridSquare(px + dx, py + dy, pz)
            if sq then
                local erosion = sq:getErosionData()
                if erosion then
                    erosion:reset()
                end
            end
        end
    end
end

function SCCreativeTab:onStartFire()
    local player = getPlayer()
    if not player then return end
    local sq = player:getCurrentSquare()
    if sq then
        local fire = IsoFire.new(sq)
        sq:addObject(fire)
    end
end

function SCCreativeTab:onExtinguish()
    local player = getPlayer()
    if not player then return end
    local px, py, pz = math.floor(player:getX()), math.floor(player:getY()), math.floor(player:getZ())
    local radius = self:getRadius()
    for dx = -radius, radius do
        for dy = -radius, radius do
            local sq = getCell():getGridSquare(px + dx, py + dy, pz)
            if sq then
                for i = sq:getObjects():size() - 1, 0, -1 do
                    local obj = sq:getObjects():get(i)
                    if obj and instanceof(obj, "IsoFire") then
                        sq:removeObject(obj)
                    end
                end
            end
        end
    end
end

function SCCreativeTab:onToggleFireBrush()
    SuperCheat._fireBrushMode = not SuperCheat._fireBrushMode
    if SuperCheat._fireBrushMode then
        SuperCheat._deleteBrushMode = false
        SuperCheat._tilePaintMode = false
    end
end

function SCCreativeTab:onToggleDeleteBrush()
    SuperCheat._deleteBrushMode = not SuperCheat._deleteBrushMode
    if SuperCheat._deleteBrushMode then
        SuperCheat._fireBrushMode = false
        SuperCheat._tilePaintMode = false
    end
end

function SCCreativeTab:onRestoreWindows()
    local player = getPlayer()
    if not player then return end
    local px, py, pz = math.floor(player:getX()), math.floor(player:getY()), math.floor(player:getZ())
    local radius = self:getRadius()
    for dx = -radius, radius do
        for dy = -radius, radius do
            local sq = getCell():getGridSquare(px + dx, py + dy, pz)
            if sq then
                for i = 0, sq:getObjects():size() - 1 do
                    local obj = sq:getObjects():get(i)
                    if obj and instanceof(obj, "IsoWindow") then
                        obj:setSmashed(false)
                        obj:setGlassRemoved(false)
                        pcall(function()
                            obj:setHealth(obj:getMaxHealth() or 100)
                        end)
                    end
                end
            end
        end
    end
end

function SCCreativeTab:onSpawnDoorKey()
    local player = getPlayer()
    if not player then return end
    -- Find the nearest door and create a key for it
    local px, py, pz = math.floor(player:getX()), math.floor(player:getY()), math.floor(player:getZ())
    for dx = -5, 5 do
        for dy = -5, 5 do
            local sq = getCell():getGridSquare(px + dx, py + dy, pz)
            if sq then
                for i = 0, sq:getObjects():size() - 1 do
                    local obj = sq:getObjects():get(i)
                    if obj and instanceof(obj, "IsoDoor") then
                        local keyId = obj:getKeyId()
                        if keyId and keyId > 0 then
                            local key = instanceItem("Base.Key1")
                            if key then
                                key:setKeyId(keyId)
                                player:getInventory():AddItem(key)
                                return
                            end
                        end
                    end
                end
            end
        end
    end
end

function SCCreativeTab:onToggleInspector()
    SuperCheat._inspectorMode = not SuperCheat._inspectorMode
end

-------------------------------------------------
-- CRAFTING STATIONS
-------------------------------------------------
function SCCreativeTab:onOpenCraftStation(button)
    local player = getPlayer()
    if not player then return end
    -- Open the handcraft window with ALL recipes (cheat mode)
    if ISEntityUI and ISEntityUI.OpenHandcraftWindow then
        ISEntityUI.OpenHandcraftWindow(player, nil, "*")
    end
end

-------------------------------------------------
-- POCKET DIMENSION (persistent high-capacity storage)
-------------------------------------------------
-- Create a persistent container the player can open any time
SuperCheat.pocketStorage = nil
SuperCheat.pocketStorageEnabled = false

function SCCreativeTab:onOpenPocketStorage()
    local player = getPlayer()
    if not player then return end

    -- Create a persistent container the first time
    if not SuperCheat.pocketStorage then
        SuperCheat.pocketStorage = ItemContainer.new("floor", nil, nil)
    end

    SuperCheat.pocketStorageEnabled = true

    -- Refresh the loot panel so the pocket dimension appears
    local lootPage = getPlayerLoot(player:getPlayerNum())
    if lootPage then
        lootPage:refreshBackpacks()
    end
end

function SCCreativeTab:onClearPocketStorage()
    if SuperCheat.pocketStorage then
        SuperCheat.pocketStorage:clear()
    end
end

-- Hook: show pocket storage in the loot panel when enabled
Events.OnRefreshInventoryWindowContainers.Add(function(invPage, stage)
    if stage == "beforeFloor" and not invPage.onCharacter
        and SuperCheat.pocketStorageEnabled and SuperCheat.pocketStorage then
        invPage:addContainerButton(SuperCheat.pocketStorage, nil, "Pocket Dimension", "Cheat storage")
    end
end)

-------------------------------------------------
-- Tile Painter
-------------------------------------------------
function SCCreativeTab:onPickTileFromGround()
    local player = getPlayer()
    if not player then return end
    local sq = player:getCurrentSquare()
    if sq then
        local floor = sq:getFloor()
        if floor then
            local sprite = floor:getSprite()
            if sprite then
                local name = sprite:getName()
                if name then
                    self.tileSpriteEntry:setText(name)
                    SuperCheat._tilePaintSprite = name
                end
            end
        end
    end
end

function SCCreativeTab:onToggleTileBrush()
    local sprite = self.tileSpriteEntry:getText() or ""
    SuperCheat._tilePaintSprite = sprite
    SuperCheat._tilePaintMode = not SuperCheat._tilePaintMode
    if SuperCheat._tilePaintMode then
        SuperCheat._fireBrushMode = false
        SuperCheat._deleteBrushMode = false
    end
end

-------------------------------------------------
-- Barricade Level Controls
-------------------------------------------------
function SCCreativeTab:onAddPlanks()
    local player = getPlayer()
    if not player then return end
    local px, py, pz = math.floor(player:getX()), math.floor(player:getY()), math.floor(player:getZ())
    local radius = self:getRadius()
    local level = tonumber(self.plankLevelEntry:getText()) or 4
    level = math.max(1, math.min(4, level))
    for dx = -radius, radius do
        for dy = -radius, radius do
            local sq = getCell():getGridSquare(px + dx, py + dy, pz)
            if sq then
                for i = 0, sq:getObjects():size() - 1 do
                    local obj = sq:getObjects():get(i)
                    if obj and (instanceof(obj, "IsoWindow") or instanceof(obj, "IsoDoor")
                        or (instanceof(obj, "IsoThumpable") and obj:isDoor())) then
                        pcall(function()
                            local barricade = obj:getBarricadeForCharacter(player)
                            if barricade then
                                local item = InventoryItemFactory.CreateItem("Base.Plank")
                                for p = 1, level do
                                    if barricade:getNumPlanks() < 4 then
                                        barricade:addPlank(player, item)
                                    end
                                end
                            end
                        end)
                    end
                end
            end
        end
    end
end

function SCCreativeTab:onAddMetal()
    local player = getPlayer()
    if not player then return end
    local px, py, pz = math.floor(player:getX()), math.floor(player:getY()), math.floor(player:getZ())
    local radius = self:getRadius()
    local level = tonumber(self.metalLevelEntry:getText()) or 3
    level = math.max(1, math.min(3, level))
    for dx = -radius, radius do
        for dy = -radius, radius do
            local sq = getCell():getGridSquare(px + dx, py + dy, pz)
            if sq then
                for i = 0, sq:getObjects():size() - 1 do
                    local obj = sq:getObjects():get(i)
                    if obj and (instanceof(obj, "IsoWindow") or instanceof(obj, "IsoDoor")
                        or (instanceof(obj, "IsoThumpable") and obj:isDoor())) then
                        pcall(function()
                            local barricade = obj:getBarricadeForCharacter(player)
                            if barricade then
                                local item = InventoryItemFactory.CreateItem("Base.MetalBar")
                                for p = 1, level do
                                    if barricade:getNumBars() < 3 then
                                        barricade:addMetalBar(player, item)
                                    end
                                end
                            end
                        end)
                    end
                end
            end
        end
    end
end

-------------------------------------------------
-- Airdrop System
-------------------------------------------------
SCCreativeTab.airdropLoot = {
    Weapons = {
        "Base.Shotgun", "Base.Pistol", "Base.HuntingRifle", "Base.AssaultRifle",
        "Base.Katana", "Base.Sledgehammer", "Base.Axe", "Base.BaseballBat",
        "Base.ShotgunShellsBox", "Base.Bullets9mmBox", "Base.556Box", "Base.308Box",
        "Base.HolsterSimple", "Base.AmmoStrap",
    },
    Food = {
        "Base.CannedBeans", "Base.CannedCorn", "Base.CannedTomato", "Base.CannedChili",
        "Base.CannedSoup", "Base.CannedPeaches", "Base.TinnedSoup",
        "Base.WaterBottleFull", "Base.Pop", "Base.OrangeJuice",
        "Base.Chips", "Base.Crackers", "Base.Chocolate",
        "Base.MRE",
    },
    Medical = {
        "Base.FirstAidKit", "Base.Bandage", "Base.AlcoholBandage",
        "Base.Antibiotics", "Base.PainKillers", "Base.Vitamins",
        "Base.Disinfectant", "Base.SutureNeedle", "Base.Tweezers",
        "Base.AlcoholWipes", "Base.CottonBalls", "Base.Splint",
    },
    Tools = {
        "Base.Hammer", "Base.Screwdriver", "Base.Saw", "Base.Wrench",
        "Base.Crowbar", "Base.WeldingMask", "Base.BlowTorch",
        "Base.Nails", "Base.NailsBox", "Base.Plank",
        "Base.Rope", "Base.DuctTape", "Base.Glue",
        "Base.Generator", "Base.PetrolCan",
    },
    Building = {
        "Base.Plank", "Base.Plank", "Base.Plank", "Base.Plank",
        "Base.NailsBox", "Base.NailsBox",
        "Base.MetalBar", "Base.MetalBar",
        "Base.SheetMetal", "Base.SheetMetal",
        "Base.Sandbag", "Base.Sandbag",
        "Base.Generator", "Base.PetrolCan",
        "Base.Hammer", "Base.Saw",
    },
}

function SCCreativeTab:onDropUseHere()
    local player = getPlayer()
    if not player then return end
    self.dropXEntry:setText(tostring(math.floor(player:getX())))
    self.dropYEntry:setText(tostring(math.floor(player:getY())))
end

function SCCreativeTab:onSetDropCategory(button)
    self.selectedDropCat = button.catName or "Mixed"
    for _, btn in ipairs(self.dropCatButtons) do
        if btn.catName == self.selectedDropCat then
            btn.borderColor = {r=0.4, g=0.8, b=0.4, a=1}
        else
            btn.borderColor = {r=0.4, g=0.4, b=0.4, a=1}
        end
    end
end

function SCCreativeTab:onCallAirdrop()
    local player = getPlayer()
    if not player then return end
    local cell = getCell()
    if not cell then return end

    local dx = tonumber(self.dropXEntry:getText()) or math.floor(player:getX())
    local dy = tonumber(self.dropYEntry:getText()) or math.floor(player:getY())
    local count = tonumber(self.dropCountEntry:getText()) or 10
    count = math.max(1, math.min(50, count))

    local sq = cell:getGridSquare(dx, dy, 0)
    if not sq then
        if self.dropStatusLabel then
            self.dropStatusLabel.name = "ERROR: Location not loaded!"
        end
        return
    end

    -- Build loot pool
    local pool = {}
    local cat = self.selectedDropCat
    if cat == "Mixed" then
        for _, catItems in pairs(SCCreativeTab.airdropLoot) do
            for _, itemType in ipairs(catItems) do
                table.insert(pool, itemType)
            end
        end
    else
        pool = SCCreativeTab.airdropLoot[cat] or {}
    end

    if #pool == 0 then return end

    -- Spawn items on the ground at target location
    for i = 1, count do
        local itemType = pool[ZombRand(#pool) + 1]
        pcall(function()
            sq:AddWorldInventoryItem(itemType, ZombRand(10) / 10.0, ZombRand(10) / 10.0, 0)
        end)
    end

    -- Play sound effect at location
    pcall(function()
        addSound(nil, dx, dy, 0, 30, 30)
    end)

    if self.dropStatusLabel then
        self.dropStatusLabel.name = string.format("Dropped %d items at (%d, %d)!", count, dx, dy)
    end
end
