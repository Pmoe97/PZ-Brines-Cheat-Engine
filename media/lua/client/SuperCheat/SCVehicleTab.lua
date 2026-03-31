--[[
    Brine's Cheat Engine - Vehicle Tab
    Repair, fuel, hotwire, spawn vehicles, color picker, speed multiplier,
    god mode, part condition list, flip vehicle, unlock doors.
]]

require "ISUI/ISPanel"
require "ISUI/ISButton"
require "ISUI/ISLabel"
require "ISUI/ISTickBox"
require "ISUI/ISTextEntryBox"
require "ISUI/ISScrollingListBox"
require "SuperCheat/SCMain"

SCVehicleTab = ISPanel:derive("SCVehicleTab")

function SCVehicleTab:new(x, y, w, h)
    local o = ISPanel.new(self, x, y, w, h)
    o.background = false
    o.allVehicleScripts = {}
    o.lastVehicleSearch = ""
    o.selectedCategory = "All"
    o.lastVehicleCategory = "All"
    o.vehicleCategories = {}
    o.selectedWorldVehicle = nil
    return o
end

function SCVehicleTab:createChildren()
    ISPanel.createChildren(self)

    local x = 20
    local y = 10
    local w = self.width - 40
    local btnH = 26
    local btnW = math.floor((w - 10) / 2)

    local lbl = ISLabel:new(x, y, 20, "VEHICLE CHEATS", 1, 1, 0.5, 1, UIFont.Medium, true)
    self:addChild(lbl)
    y = y + 24

    -------------------------------------------------
    -- TOGGLES
    -------------------------------------------------
    self.toggleBox = ISTickBox:new(x, y, w, 20, "", self, self.onToggleChanged)
    self.toggleBox:initialise()
    self.toggleBox:instantiate()
    self.toggleBox:addOption("Infinite Fuel")
    self.toggleBox:addOption("Vehicle God Mode (all parts stay 100%)")
    self.toggleBox:addOption("Mechanics Cheat (no skill needed)")
    self:addChild(self.toggleBox)
    y = y + self.toggleBox:getHeight() + 10

    -------------------------------------------------
    -- SELECT VEHICLE (cursor or current)
    -------------------------------------------------
    local lbl2 = ISLabel:new(x, y, 20, "VEHICLE SELECTION", 1, 1, 0.5, 1, UIFont.Medium, true)
    self:addChild(lbl2)
    y = y + 24

    local selectBtn = ISButton:new(x, y, btnW, btnH, "Select Vehicle (Click)", self, self.onSelectVehicleCursor)
    selectBtn:initialise(); selectBtn:instantiate()
    selectBtn.borderColor = {r=0.4, g=0.6, b=0.8, a=1}
    self:addChild(selectBtn)

    local deselectBtn = ISButton:new(x + btnW + 10, y, btnW, btnH, "Use Current (Seated)", self, self.onDeselectVehicle)
    deselectBtn:initialise(); deselectBtn:instantiate()
    self:addChild(deselectBtn)
    y = y + btnH + 4

    self.selectedVehicleLabel = ISLabel:new(x, y, 20, "Target: current seated vehicle", 0.6, 0.8, 1.0, 1, UIFont.Small, true)
    self:addChild(self.selectedVehicleLabel)
    y = y + 22

    -------------------------------------------------
    -- REPAIR & MAINTAIN
    -------------------------------------------------
    local lbl3 = ISLabel:new(x, y, 20, "REPAIR & MAINTAIN", 1, 1, 0.5, 1, UIFont.Medium, true)
    self:addChild(lbl3)
    y = y + 24

    local repairAllBtn = ISButton:new(x, y, btnW, btnH, "Repair All Parts", self, self.onRepairAll)
    repairAllBtn:initialise(); repairAllBtn:instantiate()
    repairAllBtn.borderColor = {r=0.4, g=0.8, b=0.4, a=1}
    self:addChild(repairAllBtn)

    local fillFuelBtn = ISButton:new(x + btnW + 10, y, btnW, btnH, "Fill Fuel Tank", self, self.onFillFuel)
    fillFuelBtn:initialise(); fillFuelBtn:instantiate()
    self:addChild(fillFuelBtn)
    y = y + btnH + 4

    local fixEngineBtn = ISButton:new(x, y, btnW, btnH, "Max Engine Quality", self, self.onFixEngine)
    fixEngineBtn:initialise(); fixEngineBtn:instantiate()
    self:addChild(fixEngineBtn)

    local fixTiresBtn = ISButton:new(x + btnW + 10, y, btnW, btnH, "Repair All Tires", self, self.onFixTires)
    fixTiresBtn:initialise(); fixTiresBtn:instantiate()
    self:addChild(fixTiresBtn)
    y = y + btnH + 4

    local hotwireBtn = ISButton:new(x, y, btnW, btnH, "Hotwire Vehicle", self, self.onHotwire)
    hotwireBtn:initialise(); hotwireBtn:instantiate()
    hotwireBtn.borderColor = {r=0.8, g=0.8, b=0.4, a=1}
    self:addChild(hotwireBtn)

    local keyBtn = ISButton:new(x + btnW + 10, y, btnW, btnH, "Create Vehicle Key", self, self.onGetKey)
    keyBtn:initialise(); keyBtn:instantiate()
    self:addChild(keyBtn)
    y = y + btnH + 4

    local unlockBtn = ISButton:new(x, y, btnW, btnH, "Unlock Doors/Trunk", self, self.onUnlockVehicle)
    unlockBtn:initialise(); unlockBtn:instantiate()
    self:addChild(unlockBtn)

    local flipBtn = ISButton:new(x + btnW + 10, y, btnW, btnH, "Flip / Reset Vehicle", self, self.onFlipVehicle)
    flipBtn:initialise(); flipBtn:instantiate()
    flipBtn.borderColor = {r=0.4, g=0.4, b=0.8, a=1}
    self:addChild(flipBtn)
    y = y + btnH + 4

    local removeBtn = ISButton:new(x, y, btnW, btnH, "Remove Vehicle", self, self.onRemoveVehicle)
    removeBtn:initialise(); removeBtn:instantiate()
    removeBtn.borderColor = {r=0.8, g=0.2, b=0.2, a=1}
    self:addChild(removeBtn)

    local startEngBtn = ISButton:new(x + btnW + 10, y, btnW, btnH, "Start Engine", self, self.onStartEngine)
    startEngBtn:initialise(); startEngBtn:instantiate()
    startEngBtn.borderColor = {r=0.4, g=0.8, b=0.4, a=1}
    self:addChild(startEngBtn)
    y = y + btnH + 4

    -- Extra row: add key items, headlights, tire pressure
    local addAllPartsBtn = ISButton:new(x, y, btnW, btnH, "Add Missing Parts", self, self.onAddMissingParts)
    addAllPartsBtn:initialise(); addAllPartsBtn:instantiate()
    self:addChild(addAllPartsBtn)

    local toggleLightsBtn = ISButton:new(x + btnW + 10, y, btnW, btnH, "Toggle Headlights", self, self.onToggleHeadlights)
    toggleLightsBtn:initialise(); toggleLightsBtn:instantiate()
    self:addChild(toggleLightsBtn)
    y = y + btnH + 4

    -- Speed multiplier
    local spdLbl = ISLabel:new(x + btnW + 10, y + 3, 20, "Speed:", 1, 1, 1, 1, UIFont.Small, true)
    self:addChild(spdLbl)
    self.speedEntry = ISTextEntryBox:new("1.0", x + btnW + 58, y, 50, btnH)
    self.speedEntry:initialise(); self.speedEntry:instantiate()
    self:addChild(self.speedEntry)
    local setSpdBtn = ISButton:new(x + btnW + 114, y, 60, btnH, "Apply", self, self.onSetSpeed)
    setSpdBtn:initialise(); setSpdBtn:instantiate()
    self:addChild(setSpdBtn)
    y = y + btnH + 8

    -------------------------------------------------
    -- COLOR
    -------------------------------------------------
    local lbl4 = ISLabel:new(x, y, 20, "VEHICLE COLOR", 1, 1, 0.5, 1, UIFont.Medium, true)
    self:addChild(lbl4)
    y = y + 22

    local cLbl1 = ISLabel:new(x, y + 3, 20, "R:", 1, 1, 1, 1, UIFont.Small, true)
    self:addChild(cLbl1)
    self.colorR = ISTextEntryBox:new("1.0", x + 18, y, 45, 22)
    self.colorR:initialise(); self.colorR:instantiate()
    self:addChild(self.colorR)

    local cLbl2 = ISLabel:new(x + 68, y + 3, 20, "G:", 1, 1, 1, 1, UIFont.Small, true)
    self:addChild(cLbl2)
    self.colorG = ISTextEntryBox:new("1.0", x + 86, y, 45, 22)
    self.colorG:initialise(); self.colorG:instantiate()
    self:addChild(self.colorG)

    local cLbl3 = ISLabel:new(x + 136, y + 3, 20, "B:", 1, 1, 1, 1, UIFont.Small, true)
    self:addChild(cLbl3)
    self.colorB = ISTextEntryBox:new("1.0", x + 154, y, 45, 22)
    self.colorB:initialise(); self.colorB:instantiate()
    self:addChild(self.colorB)

    local applyColorBtn = ISButton:new(x + 206, y, 80, 22, "Apply Color", self, self.onApplyColor)
    applyColorBtn:initialise(); applyColorBtn:instantiate()
    self:addChild(applyColorBtn)

    local randomColorBtn = ISButton:new(x + 292, y, 80, 22, "Random", self, self.onRandomColor)
    randomColorBtn:initialise(); randomColorBtn:instantiate()
    self:addChild(randomColorBtn)
    y = y + 28

    -- Rust control
    local rustLbl = ISLabel:new(x + 400, y - 28 + 3, 20, "Rust:", 1, 1, 1, 1, UIFont.Small, true)
    self:addChild(rustLbl)
    self.rustEntry = ISTextEntryBox:new("0", x + 432, y - 28, 40, 22)
    self.rustEntry:initialise(); self.rustEntry:instantiate()
    self:addChild(self.rustEntry)
    local setRustBtn = ISButton:new(x + 478, y - 28, 60, 22, "Set Rust", self, self.onSetRust)
    setRustBtn:initialise(); setRustBtn:instantiate()
    self:addChild(setRustBtn)

    -- HSV Color
    local hLbl = ISLabel:new(x, y + 3, 20, "H:", 1, 1, 1, 1, UIFont.Small, true)
    self:addChild(hLbl)
    self.colorH = ISTextEntryBox:new("0", x + 18, y, 45, 22)
    self.colorH:initialise(); self.colorH:instantiate()
    self:addChild(self.colorH)

    local sLbl2 = ISLabel:new(x + 68, y + 3, 20, "S:", 1, 1, 1, 1, UIFont.Small, true)
    self:addChild(sLbl2)
    self.colorS = ISTextEntryBox:new("1.0", x + 86, y, 45, 22)
    self.colorS:initialise(); self.colorS:instantiate()
    self:addChild(self.colorS)

    local vLbl2 = ISLabel:new(x + 136, y + 3, 20, "V:", 1, 1, 1, 1, UIFont.Small, true)
    self:addChild(vLbl2)
    self.colorV = ISTextEntryBox:new("1.0", x + 154, y, 45, 22)
    self.colorV:initialise(); self.colorV:instantiate()
    self:addChild(self.colorV)

    local applyHSVBtn = ISButton:new(x + 206, y, 80, 22, "Apply HSV", self, self.onApplyHSV)
    applyHSVBtn:initialise(); applyHSVBtn:instantiate()
    self:addChild(applyHSVBtn)
    y = y + 28

    -------------------------------------------------
    -- VEHICLE PARTS
    -------------------------------------------------
    local lblParts = ISLabel:new(x, y, 20, "VEHICLE PARTS", 1, 1, 0.5, 1, UIFont.Medium, true)
    self:addChild(lblParts)
    y = y + 22

    self.partsList = ISScrollingListBox:new(x, y, w - 180, 80)
    self.partsList:initialise(); self.partsList:instantiate()
    self.partsList.drawBorder = true
    self.partsList.backgroundColor = {r=0, g=0, b=0, a=0.5}
    self:addChild(self.partsList)

    local condLbl = ISLabel:new(x + w - 170, y + 3, 20, "Cond%:", 1, 1, 1, 1, UIFont.Small, true)
    self:addChild(condLbl)
    self.partCondEntry = ISTextEntryBox:new("100", x + w - 125, y, 40, 22)
    self.partCondEntry:initialise(); self.partCondEntry:instantiate()
    self:addChild(self.partCondEntry)

    local setCondBtn = ISButton:new(x + w - 80, y, 80, 22, "Set Cond", self, self.onSetPartCondition)
    setCondBtn:initialise(); setCondBtn:instantiate()
    self:addChild(setCondBtn)

    local refreshPartsBtn = ISButton:new(x + w - 80, y + 26, 80, 22, "Refresh", self, self.onRefreshParts)
    refreshPartsBtn:initialise(); refreshPartsBtn:instantiate()
    self:addChild(refreshPartsBtn)
    y = y + 86

    -------------------------------------------------
    -- VEHICLE SPAWNER
    -------------------------------------------------
    local lbl5 = ISLabel:new(x, y, 20, "VEHICLE SPAWNER", 1, 1, 0.5, 1, UIFont.Medium, true)
    self:addChild(lbl5)
    y = y + 22

    -- Category filter buttons
    self.vCatButtons = {}
    self.vCatY = y
    local vCatLabel = ISLabel:new(x, y + 2, 20, "Filter:", 1, 1, 1, 1, UIFont.Small, true)
    self:addChild(vCatLabel)
    y = y + 22

    local vSearchLbl = ISLabel:new(x, y + 3, 20, "Search:", 1, 1, 1, 1, UIFont.Small, true)
    self:addChild(vSearchLbl)
    self.vehicleSearchField = ISTextEntryBox:new("", x + 55, y, w - 150, 22)
    self.vehicleSearchField:initialise(); self.vehicleSearchField:instantiate()
    self:addChild(self.vehicleSearchField)

    local spawnVBtn = ISButton:new(x + w - 88, y, 88, 22, "Spawn Vehicle", self, self.onSpawnVehicle)
    spawnVBtn:initialise(); spawnVBtn:instantiate()
    spawnVBtn.borderColor = {r=0.4, g=0.8, b=0.4, a=1}
    self:addChild(spawnVBtn)
    y = y + 26

    local listH = math.max(self.height - y - 30, 50)
    self.vehicleList = ISScrollingListBox:new(x, y, w, listH)
    self.vehicleList:initialise(); self.vehicleList:instantiate()
    self.vehicleList.drawBorder = true
    self.vehicleList.backgroundColor = {r=0, g=0, b=0, a=0.5}
    self:addChild(self.vehicleList)
    y = y + listH + 4

    -- Vehicle info
    self.vehicleInfoLabel = ISLabel:new(x, self.height - 24, 20, "No vehicle detected", 0.7, 0.7, 0.7, 1, UIFont.Small, true)
    self:addChild(self.vehicleInfoLabel)

    self.vehiclesLoaded = false
end

-------------------------------------------------
-- Vehicle script loading
-------------------------------------------------
function SCVehicleTab:loadVehicleScripts()
    self.allVehicleScripts = {}
    self.vehicleCategories = {"All"}
    local catSet = {All = true}
    local scriptManager = getScriptManager()
    if not scriptManager then return end
    local scripts = scriptManager:getAllVehicleScripts()
    if scripts then
        for i = 0, scripts:size() - 1 do
            local vs = scripts:get(i)
            if vs then
                local name = vs:getName() or "Unknown"
                local fullName = vs:getFullName() or vs:getName() or ""
                local cat = self:categorizeVehicle(name, fullName)
                if not catSet[cat] then
                    catSet[cat] = true
                end
                table.insert(self.allVehicleScripts, {
                    name = name,
                    fullName = fullName,
                    category = cat,
                })
            end
        end
    end
    table.sort(self.allVehicleScripts, function(a, b) return a.name < b.name end)

    -- Build sorted categories
    local orderedCats = {"All", "Standard", "Heavy Duty", "Sport", "Emergency", "Trailer", "Burnt", "Other"}
    for _, c in ipairs(orderedCats) do
        if catSet[c] and c ~= "All" then
            table.insert(self.vehicleCategories, c)
        end
    end
    -- Add any remaining
    for c, _ in pairs(catSet) do
        local found = false
        for _, oc in ipairs(self.vehicleCategories) do
            if oc == c then found = true; break end
        end
        if not found then table.insert(self.vehicleCategories, c) end
    end

    self:rebuildVehicleCatButtons()
    self:filterVehicles("")
end

function SCVehicleTab:categorizeVehicle(name, fullName)
    local lname = string.lower(name)
    local lfull = string.lower(fullName)
    if string.find(lname, "burnt") or string.find(lfull, "burnt") then return "Burnt" end
    if string.find(lname, "smashed") or string.find(lfull, "smashed") then return "Burnt" end
    if string.find(lname, "trailer") or string.find(lfull, "trailer") then return "Trailer" end
    if string.find(lname, "ambulance") or string.find(lname, "police") or string.find(lname, "fire") then return "Emergency" end
    if string.find(lname, "sport") or string.find(lname, "corvette") then return "Sport" end
    if string.find(lname, "truck") or string.find(lname, "van") or string.find(lname, "bus") then return "Heavy Duty" end
    if string.find(lname, "pickup") or string.find(lname, "suv") or string.find(lname, "offroad") then return "Heavy Duty" end
    return "Standard"
end

function SCVehicleTab:rebuildVehicleCatButtons()
    for _, btn in ipairs(self.vCatButtons) do
        self:removeChild(btn)
    end
    self.vCatButtons = {}

    local x = 20
    local y = self.vCatY
    local w = self.width - 40
    local cx = x + 50

    for _, cat in ipairs(self.vehicleCategories) do
        local textW = getTextManager():MeasureStringX(UIFont.Small, cat)
        local btnW = math.max(40, textW + 12)
        if cx + btnW > x + w then
            cx = x + 50
            y = y + 20
        end
        local btn = ISButton:new(cx, y, btnW, 18, cat, self, self.onVehicleCatFilter)
        btn:initialise(); btn:instantiate()
        btn.catName = cat
        if cat == self.selectedCategory then
            btn.borderColor = {r=0.4, g=0.8, b=0.4, a=1}
        end
        self:addChild(btn)
        table.insert(self.vCatButtons, btn)
        cx = cx + btnW + 4
    end
end

function SCVehicleTab:onVehicleCatFilter(button)
    self.selectedCategory = button.catName or "All"
    for _, btn in ipairs(self.vCatButtons) do
        if btn.catName == self.selectedCategory then
            btn.borderColor = {r=0.4, g=0.8, b=0.4, a=1}
        else
            btn.borderColor = {r=0.4, g=0.4, b=0.4, a=1}
        end
    end
    self:filterVehicles(self.vehicleSearchField:getText() or "")
end

function SCVehicleTab:filterVehicles(search)
    self.vehicleList:clear()
    local lower = string.lower(search)
    local cat = self.selectedCategory
    for _, v in ipairs(self.allVehicleScripts) do
        local matchCat = (cat == "All") or (v.category == cat)
        if matchCat then
            if search == ""
                or string.find(string.lower(v.name), lower, 1, true)
                or string.find(string.lower(v.fullName), lower, 1, true) then
                self.vehicleList:addItem(v.name .. "  [" .. v.category .. "]  " .. v.fullName, v)
            end
        end
    end
end

-------------------------------------------------
-- Helpers
-------------------------------------------------
function SCVehicleTab:getCurrentVehicle()
    -- Use cursor-selected vehicle if available, otherwise seated vehicle
    if self.selectedWorldVehicle then
        return self.selectedWorldVehicle
    end
    local player = getPlayer()
    if player then
        return player:getVehicle()
    end
    return nil
end

-------------------------------------------------
-- Vehicle cursor-select
-------------------------------------------------
function SCVehicleTab:onSelectVehicleCursor()
    -- Enter click-to-select mode: on next mouse click on a square with a vehicle,
    -- capture that vehicle as the target for all repair/color/edit operations.
    SuperCheat._vehicleSelectMode = true
    SuperCheat._vehicleSelectTab = self
end

function SCVehicleTab:onDeselectVehicle()
    self.selectedWorldVehicle = nil
    SuperCheat._vehicleSelectMode = false
    if self.selectedVehicleLabel then
        self.selectedVehicleLabel.name = "Target: current seated vehicle"
    end
end

-------------------------------------------------
-- Callbacks
-------------------------------------------------
function SCVehicleTab:onToggleChanged(index, selected)
    if index == 1 then
        SuperCheat.setToggle("infiniteFuel", selected)
    elseif index == 2 then
        SuperCheat.setToggle("vehicleGodMode", selected)
    elseif index == 3 then
        SuperCheat.setToggle("mechanicsCheat", selected)
    end
end

function SCVehicleTab:onRepairAll()
    local vehicle = self:getCurrentVehicle()
    if not vehicle then return end
    for i = 0, vehicle:getPartCount() - 1 do
        local part = vehicle:getPartByIndex(i)
        if part then
            part:setCondition(100)
        end
    end
end

function SCVehicleTab:onFillFuel()
    local vehicle = self:getCurrentVehicle()
    if not vehicle then return end
    local tank = vehicle:getPartById("GasTank")
    if tank and tank:getContainerCapacity() > 0 then
        tank:setContainerContentAmount(tank:getContainerCapacity())
    end
end

function SCVehicleTab:onFixEngine()
    local vehicle = self:getCurrentVehicle()
    if not vehicle then return end
    local engine = vehicle:getPartById("Engine")
    if engine then
        engine:setCondition(100)
    end
end

function SCVehicleTab:onFixTires()
    local vehicle = self:getCurrentVehicle()
    if not vehicle then return end
    local tireIds = {"TireFrontLeft", "TireFrontRight", "TireRearLeft", "TireRearRight"}
    for _, id in ipairs(tireIds) do
        local tire = vehicle:getPartById(id)
        if tire then
            tire:setCondition(100)
        end
    end
end

function SCVehicleTab:onHotwire()
    local vehicle = self:getCurrentVehicle()
    if not vehicle then return end
    vehicle:setHotwired(true)
end

function SCVehicleTab:onGetKey()
    local vehicle = self:getCurrentVehicle()
    local player = getPlayer()
    if not vehicle or not player then return end
    local key = vehicle:createVehicleKey()
    if key then
        player:getInventory():AddItem(key)
    end
end

function SCVehicleTab:onUnlockVehicle()
    local vehicle = self:getCurrentVehicle()
    if not vehicle then return end
    for i = 0, vehicle:getPartCount() - 1 do
        local part = vehicle:getPartByIndex(i)
        if part then
            local door = part:getDoor()
            if door then
                door:setLocked(false)
            end
        end
    end
end

function SCVehicleTab:onFlipVehicle()
    local vehicle = self:getCurrentVehicle()
    if not vehicle then return end
    -- Reset the vehicle's orientation
    vehicle:setPhysicsActive(false)
    local dir = vehicle:getDir()
    vehicle:setDir(dir)
    vehicle:setPhysicsActive(true)
end

function SCVehicleTab:onRemoveVehicle()
    local vehicle = self:getCurrentVehicle()
    local player = getPlayer()
    if not vehicle or not player then return end
    if player:getVehicle() == vehicle then
        player:setVehicle(nil)
    end
    self.selectedWorldVehicle = nil
    vehicle:permanentlyRemove()
end

function SCVehicleTab:onStartEngine()
    local vehicle = self:getCurrentVehicle()
    if not vehicle then return end
    vehicle:setEngineRunning(true)
end

function SCVehicleTab:onAddMissingParts()
    local vehicle = self:getCurrentVehicle()
    if not vehicle then return end
    for i = 0, vehicle:getPartCount() - 1 do
        local part = vehicle:getPartByIndex(i)
        if part then
            part:setCondition(100)
            -- Install item if part has an inventory item but none installed
            if part:getInventoryItem() == nil and part:getItemType() then
                local item = instanceItem(part:getItemType():getFullName())
                if item then
                    part:setInventoryItem(item, 0)
                end
            end
        end
    end
end

function SCVehicleTab:onToggleHeadlights()
    local vehicle = self:getCurrentVehicle()
    if not vehicle then return end
    vehicle:setHeadlightsOn(not vehicle:getHeadlightsOn())
end

function SCVehicleTab:onSetSpeed()
    local val = tonumber(self.speedEntry:getText()) or 1.0
    val = math.max(0.1, math.min(20.0, val))
    SuperCheat.vehicleSpeedMult = val
    local vehicle = self:getCurrentVehicle()
    if vehicle then
        vehicle:setEnginePower(vehicle:getEnginePower() * val)
    end
end

function SCVehicleTab:onApplyColor()
    local vehicle = self:getCurrentVehicle()
    if not vehicle then return end
    local r = tonumber(self.colorR:getText()) or 1.0
    local g = tonumber(self.colorG:getText()) or 1.0
    local b = tonumber(self.colorB:getText()) or 1.0
    r = math.max(0, math.min(1, r))
    g = math.max(0, math.min(1, g))
    b = math.max(0, math.min(1, b))
    vehicle:setSkinColor(r, g, b)
end

function SCVehicleTab:onRandomColor()
    local vehicle = self:getCurrentVehicle()
    if not vehicle then return end
    local r = ZombRand(100) / 100.0
    local g = ZombRand(100) / 100.0
    local b = ZombRand(100) / 100.0
    vehicle:setSkinColor(r, g, b)
    self.colorR:setText(string.format("%.2f", r))
    self.colorG:setText(string.format("%.2f", g))
    self.colorB:setText(string.format("%.2f", b))
end

function SCVehicleTab:onSetRust()
    local vehicle = self:getCurrentVehicle()
    if not vehicle then return end
    local val = tonumber(self.rustEntry:getText()) or 0
    val = math.max(0, math.min(100, val))
    pcall(function() vehicle:setRust(val / 100.0) end)
end

function SCVehicleTab:onSpawnVehicle()
    local player = getPlayer()
    if not player then return end
    local idx = self.vehicleList.selected
    if not idx or idx < 1 or not self.vehicleList.items[idx] then return end
    local vData = self.vehicleList.items[idx].item
    if vData and vData.fullName then
        local sq = player:getCurrentSquare()
        if sq then
            addVehicleDebug(vData.fullName, IsoDirections.S, nil, sq)
        end
    end
end

-- Update vehicle info + vehicle search
function SCVehicleTab:prerender()
    ISPanel.prerender(self)
    if not self.vehiclesLoaded then
        self.vehiclesLoaded = true
        self:loadVehicleScripts()
    end
    self._tick = (self._tick or 0) + 1

    -- Sync toggles on first render
    if not self._synced then
        self._synced = true
        self.toggleBox:setSelected(1, SuperCheat.toggles.infiniteFuel == true)
        self.toggleBox:setSelected(2, SuperCheat.toggles.vehicleGodMode == true)
        self.toggleBox:setSelected(3, SuperCheat.toggles.mechanicsCheat == true)
        self.speedEntry:setText(tostring(SuperCheat.vehicleSpeedMult or 1.0))
    end
    -- Vehicle search + category filtering
    local currentSearch = self.vehicleSearchField:getText() or ""
    if currentSearch ~= self.lastVehicleSearch or self.selectedCategory ~= self.lastVehicleCategory then
        self.lastVehicleSearch = currentSearch
        self.lastVehicleCategory = self.selectedCategory
        self:filterVehicles(currentSearch)
    end

    if self._tick % 30 == 0 and self.vehicleInfoLabel then
        local vehicle = self:getCurrentVehicle()
        if vehicle then
            local engine = vehicle:getPartById("Engine")
            local engineCond = engine and engine:getCondition() or 0
            local tank = vehicle:getPartById("GasTank")
            local fuel = tank and tank:getContainerContentAmount() or 0
            local maxFuel = tank and tank:getContainerCapacity() or 0
            local speed = math.floor(vehicle:getCurrentSpeedKmHour() or 0)
            self.vehicleInfoLabel.name = string.format(
                "%s  |  Eng: %d%%  |  Fuel: %.0f/%.0f  |  Speed: %d km/h",
                vehicle:getScriptName() or "Unknown", engineCond, fuel, maxFuel, speed)
        else
            self.vehicleInfoLabel.name = "No vehicle - sit in a vehicle to use repair/color cheats"
        end
    end

    -- Auto-refresh parts list on vehicle change
    if self._tick % 60 == 1 and self.partsList then
        local vehicle = self:getCurrentVehicle()
        local vId = vehicle and tostring(vehicle) or "none"
        if vId ~= self._lastPartsVehicle then
            self._lastPartsVehicle = vId
            self:onRefreshParts()
        end
    end
end

function SCVehicleTab:setVisible(visible)
    ISPanel.setVisible(self, visible)
    if visible then self._synced = false end
end

-------------------------------------------------
-- HSV Color
-------------------------------------------------
function SCVehicleTab:hsvToRgb(h, s, v)
    h = h % 360
    local c = v * s
    local x2 = c * (1 - math.abs((h / 60) % 2 - 1))
    local m = v - c
    local r, g, b = 0, 0, 0
    if h < 60 then r, g, b = c, x2, 0
    elseif h < 120 then r, g, b = x2, c, 0
    elseif h < 180 then r, g, b = 0, c, x2
    elseif h < 240 then r, g, b = 0, x2, c
    elseif h < 300 then r, g, b = x2, 0, c
    else r, g, b = c, 0, x2 end
    return r + m, g + m, b + m
end

function SCVehicleTab:onApplyHSV()
    local vehicle = self:getCurrentVehicle()
    if not vehicle then return end
    local h = tonumber(self.colorH:getText()) or 0
    local s = tonumber(self.colorS:getText()) or 1
    local v = tonumber(self.colorV:getText()) or 1
    h = math.max(0, math.min(360, h))
    s = math.max(0, math.min(1, s))
    v = math.max(0, math.min(1, v))
    local r, g, b = self:hsvToRgb(h, s, v)
    vehicle:setSkinColor(r, g, b)
    self.colorR:setText(string.format("%.2f", r))
    self.colorG:setText(string.format("%.2f", g))
    self.colorB:setText(string.format("%.2f", b))
end

-------------------------------------------------
-- Vehicle Parts
-------------------------------------------------
function SCVehicleTab:onRefreshParts()
    self.partsList:clear()
    local vehicle = self:getCurrentVehicle()
    if not vehicle then return end
    for i = 0, vehicle:getPartCount() - 1 do
        local part = vehicle:getPartByIndex(i)
        if part then
            local id = part:getId() or "Unknown"
            local cond = part:getCondition()
            local display = string.format("%s  [%d%%]", id, cond)
            self.partsList:addItem(display, part)
        end
    end
end

function SCVehicleTab:onSetPartCondition()
    local vehicle = self:getCurrentVehicle()
    if not vehicle then return end
    local idx = self.partsList.selected
    if not idx or idx < 1 or not self.partsList.items[idx] then return end
    local part = self.partsList.items[idx].item
    if not part then return end
    local val = tonumber(self.partCondEntry:getText()) or 100
    val = math.max(0, math.min(100, val))
    part:setCondition(val)
    self:onRefreshParts()
end
