--[[
    Brine's Cheat Engine - Loadout Tab
    Save and restore entire character states: skills, traits,
    inventory, appearance, and stats to/from disk.
]]

require "ISUI/ISPanel"
require "ISUI/ISButton"
require "ISUI/ISLabel"
require "ISUI/ISTextEntryBox"
require "ISUI/ISScrollingListBox"
require "SuperCheat/SCMain"

SCLoadoutTab = ISPanel:derive("SCLoadoutTab")

function SCLoadoutTab:new(x, y, w, h)
    local o = ISPanel.new(self, x, y, w, h)
    o.background = false
    return o
end

function SCLoadoutTab:createChildren()
    ISPanel.createChildren(self)

    local x = 20
    local y = 10
    local w = self.width - 40
    local btnH = 24

    -------------------------------------------------
    -- LOADOUT SAVE
    -------------------------------------------------
    local lbl = ISLabel:new(x, y, 20, "CHARACTER LOADOUT SAVE / RESTORE", 1, 1, 0.5, 1, UIFont.Medium, true)
    self:addChild(lbl)
    y = y + 24

    -- Save name entry
    local nameLbl = ISLabel:new(x, y + 3, 20, "Name:", 1, 1, 1, 1, UIFont.Small, true)
    self:addChild(nameLbl)
    self.saveNameEntry = ISTextEntryBox:new("", x + 48, y, w - 310, 22)
    self.saveNameEntry:initialise(); self.saveNameEntry:instantiate()
    self:addChild(self.saveNameEntry)

    local saveBtn = ISButton:new(x + w - 255, y, 80, btnH, "Save Loadout", self, self.onSaveLoadout)
    saveBtn:initialise(); saveBtn:instantiate()
    saveBtn.borderColor = {r=0.4, g=0.8, b=0.4, a=1}
    self:addChild(saveBtn)

    local loadBtn = ISButton:new(x + w - 170, y, 80, btnH, "Load Selected", self, self.onLoadLoadout)
    loadBtn:initialise(); loadBtn:instantiate()
    loadBtn.borderColor = {r=0.4, g=0.6, b=0.8, a=1}
    self:addChild(loadBtn)

    local deleteBtn = ISButton:new(x + w - 85, y, 85, btnH, "Delete Selected", self, self.onDeleteLoadout)
    deleteBtn:initialise(); deleteBtn:instantiate()
    deleteBtn.borderColor = {r=0.8, g=0.4, b=0.4, a=1}
    self:addChild(deleteBtn)
    y = y + 30

    -- Saved loadouts list
    local listH = 120
    self.loadoutList = ISScrollingListBox:new(x, y, w, listH)
    self.loadoutList:initialise(); self.loadoutList:instantiate()
    self.loadoutList.drawBorder = true
    self.loadoutList.backgroundColor = {r=0, g=0, b=0, a=0.5}
    self.loadoutList.itemheight = 20
    self:addChild(self.loadoutList)
    y = y + listH + 6

    -------------------------------------------------
    -- WHAT TO SAVE/LOAD
    -------------------------------------------------
    local lbl2 = ISLabel:new(x, y, 20, "COMPONENTS TO SAVE/LOAD", 1, 1, 0.5, 1, UIFont.Medium, true)
    self:addChild(lbl2)
    y = y + 22

    self.componentNames = {"skills", "traits", "inventory", "appearance", "stats"}
    self.componentLabels = {
        "Skills & XP (all perks & levels)",
        "Traits (active traits list)",
        "Inventory (all carried items)",
        "Appearance (hair, beard, skin)",
        "Stats (health, hunger, etc.)",
    }

    self.componentTickBox = ISTickBox:new(x, y, w, 20, "", self, nil)
    self.componentTickBox:initialise()
    self.componentTickBox:instantiate()
    for _, label in ipairs(self.componentLabels) do
        self.componentTickBox:addOption(label)
    end
    -- All checked by default
    for i = 1, #self.componentNames do
        self.componentTickBox:setSelected(i, true)
    end
    self:addChild(self.componentTickBox)
    y = y + self.componentTickBox:getHeight() + 8

    -------------------------------------------------
    -- QUICK ACTIONS
    -------------------------------------------------
    local lbl3 = ISLabel:new(x, y, 20, "QUICK CLONE ACTIONS", 1, 1, 0.5, 1, UIFont.Medium, true)
    self:addChild(lbl3)
    y = y + 22

    local halfW = math.floor((w - 10) / 2)
    local cloneBtn = ISButton:new(x, y, halfW, btnH, "Quick Save (auto-name)", self, self.onQuickSave)
    cloneBtn:initialise(); cloneBtn:instantiate()
    cloneBtn.borderColor = {r=0.4, g=0.8, b=0.4, a=1}
    self:addChild(cloneBtn)

    local restoreBtn = ISButton:new(x + halfW + 10, y, halfW, btnH, "Quick Load (latest)", self, self.onQuickLoad)
    restoreBtn:initialise(); restoreBtn:instantiate()
    restoreBtn.borderColor = {r=0.4, g=0.6, b=0.8, a=1}
    self:addChild(restoreBtn)
    y = y + btnH + 6

    local exportBtn = ISButton:new(x, y, halfW, btnH, "Export Skills Only", self, self.onExportSkills)
    exportBtn:initialise(); exportBtn:instantiate()
    self:addChild(exportBtn)

    local importBtn = ISButton:new(x + halfW + 10, y, halfW, btnH, "Import Skills Only", self, self.onImportSkills)
    importBtn:initialise(); importBtn:instantiate()
    self:addChild(importBtn)
    y = y + btnH + 8

    -------------------------------------------------
    -- LOADOUT DETAILS
    -------------------------------------------------
    local lbl4 = ISLabel:new(x, y, 20, "SELECTED LOADOUT DETAILS", 1, 1, 0.5, 1, UIFont.Medium, true)
    self:addChild(lbl4)
    y = y + 22

    local detailH = math.max(self.height - y - 30, 60)
    self.detailList = ISScrollingListBox:new(x, y, w, detailH)
    self.detailList:initialise(); self.detailList:instantiate()
    self.detailList.drawBorder = true
    self.detailList.backgroundColor = {r=0, g=0, b=0, a=0.5}
    self.detailList.itemheight = 18
    self:addChild(self.detailList)

    self.statusLabel = ISLabel:new(x, self.height - 24, 20, "", 0.7, 0.7, 0.7, 1, UIFont.Small, true)
    self:addChild(self.statusLabel)

    self._loaded = false
end

-------------------------------------------------
-- Capture character state
-------------------------------------------------
function SCLoadoutTab:captureLoadout(name)
    local player = getPlayer()
    if not player then return nil end
    local loadout = {name = name, timestamp = os.time()}

    -- Skills
    local skills = {}
    local xp = player:getXp()
    local allPerks = PerkFactory.PerkList
    if allPerks then
        for i = 0, allPerks:size() - 1 do
            local perk = allPerks:get(i)
            if perk then
                local perkType = perk:getType()
                local perkName = tostring(perkType)
                local level = xp:getLevel(perkType)
                local xpVal = xp:getXP(perkType)
                if level > 0 or xpVal > 0 then
                    skills[perkName] = {level = level, xp = xpVal}
                end
            end
        end
    end
    loadout.skills = skills

    -- Traits
    local traits = {}
    local traitList = player:getTraits()
    if traitList then
        for i = 0, traitList:size() - 1 do
            table.insert(traits, traitList:get(i))
        end
    end
    loadout.traits = traits

    -- Inventory (item type names and counts)
    local inventory = {}
    local items = player:getInventory():getItems()
    if items then
        for i = 0, items:size() - 1 do
            local item = items:get(i)
            if item then
                local fullType = item:getFullType()
                if fullType then
                    inventory[fullType] = (inventory[fullType] or 0) + 1
                end
            end
        end
    end
    loadout.inventory = inventory

    -- Appearance
    local appearance = {}
    local visual = player:getHumanVisual()
    if visual then
        pcall(function()
            appearance.hairModel = visual:getHairModel() or ""
            appearance.beardModel = visual:getBeardModel() or ""
            local skinColor = visual:getSkinColor()
            if skinColor then
                appearance.skinR = skinColor:getRedFloat()
                appearance.skinG = skinColor:getGreenFloat()
                appearance.skinB = skinColor:getBlueFloat()
            end
            local hairColor = visual:getHairColor()
            if hairColor then
                appearance.hairR = hairColor:getRedFloat()
                appearance.hairG = hairColor:getGreenFloat()
                appearance.hairB = hairColor:getBlueFloat()
            end
        end)
    end
    loadout.appearance = appearance

    -- Stats
    local stats = {}
    local pStats = player:getStats()
    stats.health = pStats:getHealth()
    stats.hunger = pStats:getHunger()
    stats.thirst = pStats:getThirst()
    stats.fatigue = pStats:getFatigue()
    stats.stress = pStats:getStress()
    stats.boredom = pStats:getBoredom()
    stats.unhappiness = pStats:getUnhappiness()
    stats.endurance = pStats:getEndurance()
    loadout.stats = stats

    return loadout
end

-------------------------------------------------
-- Restore character state
-------------------------------------------------
function SCLoadoutTab:restoreLoadout(loadout)
    local player = getPlayer()
    if not player then return end

    local components = {}
    for i, name in ipairs(self.componentNames) do
        components[name] = self.componentTickBox:isSelected(i)
    end

    -- Skills
    if components.skills and loadout.skills then
        local xp = player:getXp()
        for perkName, data in pairs(loadout.skills) do
            pcall(function()
                local perkType = Perks[perkName]
                if perkType then
                    xp:setXPToLevel(perkType, data.level)
                end
            end)
        end
    end

    -- Traits
    if components.traits and loadout.traits then
        player:getTraits():clear()
        for _, traitName in ipairs(loadout.traits) do
            player:getTraits():add(traitName)
        end
    end

    -- Inventory
    if components.inventory and loadout.inventory then
        player:getInventory():clear()
        for fullType, count in pairs(loadout.inventory) do
            for i = 1, count do
                pcall(function()
                    player:getInventory():AddItem(fullType)
                end)
            end
        end
    end

    -- Appearance
    if components.appearance and loadout.appearance then
        local visual = player:getHumanVisual()
        if visual then
            pcall(function()
                local a = loadout.appearance
                if a.hairModel then visual:setHairModel(a.hairModel) end
                if a.beardModel then visual:setBeardModel(a.beardModel) end
                if a.skinR then
                    local color = visual:getSkinColor()
                    if color then
                        color:set(a.skinR, a.skinG, a.skinB, 1.0)
                    end
                end
                if a.hairR then
                    local color = visual:getHairColor()
                    if color then
                        color:set(a.hairR, a.hairG, a.hairB, 1.0)
                    end
                end
            end)
        end
        player:resetModelNextFrame()
    end

    -- Stats
    if components.stats and loadout.stats then
        local pStats = player:getStats()
        local s = loadout.stats
        if s.health then pStats:setHealth(s.health) end
        if s.hunger then pStats:setHunger(s.hunger) end
        if s.thirst then pStats:setThirst(s.thirst) end
        if s.fatigue then pStats:setFatigue(s.fatigue) end
        if s.stress then pStats:setStress(s.stress) end
        if s.boredom then pStats:setBoredom(s.boredom) end
        if s.unhappiness then pStats:setUnhappiness(s.unhappiness) end
        if s.endurance then pStats:setEndurance(s.endurance) end
    end

    if self.statusLabel then
        self.statusLabel.name = string.format("Loaded: %s", loadout.name)
    end
end

-------------------------------------------------
-- File persistence
-------------------------------------------------
function SCLoadoutTab:getSaveFilePath()
    return "BCE_Loadouts.lua"
end

function SCLoadoutTab:saveAllToDisk()
    local path = self:getSaveFilePath()
    local file = getFileWriter(path, true, false)
    if not file then return end
    file:write("return {\n")
    for _, lo in ipairs(SuperCheat.savedLoadouts or {}) do
        file:write("  {\n")
        file:write(string.format("    name = %q,\n", lo.name))
        file:write(string.format("    timestamp = %d,\n", lo.timestamp or 0))

        -- Skills
        file:write("    skills = {\n")
        if lo.skills then
            for pName, data in pairs(lo.skills) do
                file:write(string.format("      %s = {level=%d, xp=%f},\n", pName, data.level, data.xp))
            end
        end
        file:write("    },\n")

        -- Traits
        file:write("    traits = {")
        if lo.traits then
            for _, t in ipairs(lo.traits) do
                file:write(string.format("%q,", t))
            end
        end
        file:write("},\n")

        -- Inventory
        file:write("    inventory = {\n")
        if lo.inventory then
            for fType, cnt in pairs(lo.inventory) do
                file:write(string.format("      [%q] = %d,\n", fType, cnt))
            end
        end
        file:write("    },\n")

        -- Appearance
        file:write("    appearance = {\n")
        if lo.appearance then
            local a = lo.appearance
            if a.hairModel then file:write(string.format("      hairModel = %q,\n", a.hairModel)) end
            if a.beardModel then file:write(string.format("      beardModel = %q,\n", a.beardModel)) end
            if a.skinR then file:write(string.format("      skinR=%f, skinG=%f, skinB=%f,\n", a.skinR, a.skinG, a.skinB)) end
            if a.hairR then file:write(string.format("      hairR=%f, hairG=%f, hairB=%f,\n", a.hairR, a.hairG, a.hairB)) end
        end
        file:write("    },\n")

        -- Stats
        file:write("    stats = {\n")
        if lo.stats then
            for k, v in pairs(lo.stats) do
                file:write(string.format("      %s = %f,\n", k, v))
            end
        end
        file:write("    },\n")

        file:write("  },\n")
    end
    file:write("}\n")
    file:close()
end

function SCLoadoutTab:loadAllFromDisk()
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
            SuperCheat.savedLoadouts = data
        end
    end
end

-------------------------------------------------
-- UI Callbacks
-------------------------------------------------
function SCLoadoutTab:onSaveLoadout()
    local name = self.saveNameEntry:getText() or ""
    if name == "" then return end

    if not SuperCheat.savedLoadouts then
        SuperCheat.savedLoadouts = {}
    end

    local loadout = self:captureLoadout(name)
    if not loadout then return end

    -- Replace if name exists
    local found = false
    for i, lo in ipairs(SuperCheat.savedLoadouts) do
        if lo.name == name then
            SuperCheat.savedLoadouts[i] = loadout
            found = true
            break
        end
    end
    if not found then
        table.insert(SuperCheat.savedLoadouts, loadout)
    end

    self:saveAllToDisk()
    self:refreshLoadoutList()
    if self.statusLabel then
        self.statusLabel.name = string.format("Saved: %s", name)
    end
end

function SCLoadoutTab:onLoadLoadout()
    local idx = self.loadoutList.selected
    if not idx or idx < 1 or not self.loadoutList.items[idx] then return end
    local loadout = self.loadoutList.items[idx].item
    if loadout then
        self:restoreLoadout(loadout)
        self:refreshDetailList(loadout)
    end
end

function SCLoadoutTab:onDeleteLoadout()
    local idx = self.loadoutList.selected
    if not idx or idx < 1 or not self.loadoutList.items[idx] then return end
    local loadout = self.loadoutList.items[idx].item
    if not loadout then return end
    if SuperCheat.savedLoadouts then
        for i, lo in ipairs(SuperCheat.savedLoadouts) do
            if lo.name == loadout.name then
                table.remove(SuperCheat.savedLoadouts, i)
                break
            end
        end
    end
    self:saveAllToDisk()
    self:refreshLoadoutList()
    self.detailList:clear()
end

function SCLoadoutTab:onQuickSave()
    local name = string.format("QuickSave_%d", os.time())
    if not SuperCheat.savedLoadouts then
        SuperCheat.savedLoadouts = {}
    end
    local loadout = self:captureLoadout(name)
    if loadout then
        table.insert(SuperCheat.savedLoadouts, loadout)
        self:saveAllToDisk()
        self:refreshLoadoutList()
        if self.statusLabel then
            self.statusLabel.name = string.format("Quick saved: %s", name)
        end
    end
end

function SCLoadoutTab:onQuickLoad()
    if not SuperCheat.savedLoadouts or #SuperCheat.savedLoadouts == 0 then return end
    local loadout = SuperCheat.savedLoadouts[#SuperCheat.savedLoadouts]
    self:restoreLoadout(loadout)
    self:refreshDetailList(loadout)
end

function SCLoadoutTab:onExportSkills()
    local name = "SkillsExport_" .. os.time()
    local player = getPlayer()
    if not player then return end
    if not SuperCheat.savedLoadouts then
        SuperCheat.savedLoadouts = {}
    end
    local loadout = {name = name, timestamp = os.time(), skills = {}, traits = {}, inventory = {}, appearance = {}, stats = {}}
    local xp = player:getXp()
    local allPerks = PerkFactory.PerkList
    if allPerks then
        for i = 0, allPerks:size() - 1 do
            local perk = allPerks:get(i)
            if perk then
                local perkType = perk:getType()
                local perkName = tostring(perkType)
                local level = xp:getLevel(perkType)
                local xpVal = xp:getXP(perkType)
                if level > 0 or xpVal > 0 then
                    loadout.skills[perkName] = {level = level, xp = xpVal}
                end
            end
        end
    end
    table.insert(SuperCheat.savedLoadouts, loadout)
    self:saveAllToDisk()
    self:refreshLoadoutList()
    if self.statusLabel then
        self.statusLabel.name = string.format("Skills exported: %s", name)
    end
end

function SCLoadoutTab:onImportSkills()
    local idx = self.loadoutList.selected
    if not idx or idx < 1 or not self.loadoutList.items[idx] then return end
    local loadout = self.loadoutList.items[idx].item
    if not loadout or not loadout.skills then return end
    local player = getPlayer()
    if not player then return end
    local xp = player:getXp()
    for perkName, data in pairs(loadout.skills) do
        pcall(function()
            local perkType = Perks[perkName]
            if perkType then
                xp:setXPToLevel(perkType, data.level)
            end
        end)
    end
    if self.statusLabel then
        self.statusLabel.name = string.format("Skills imported from: %s", loadout.name)
    end
end

-------------------------------------------------
-- List management
-------------------------------------------------
function SCLoadoutTab:refreshLoadoutList()
    self.loadoutList:clear()
    if not SuperCheat.savedLoadouts then return end
    for _, lo in ipairs(SuperCheat.savedLoadouts) do
        local skillCount = 0
        if lo.skills then
            for _ in pairs(lo.skills) do skillCount = skillCount + 1 end
        end
        local itemCount = 0
        if lo.inventory then
            for _, c in pairs(lo.inventory) do itemCount = itemCount + c end
        end
        local traitCount = lo.traits and #lo.traits or 0
        local display = string.format("%s  |  %d skills, %d traits, %d items",
            lo.name, skillCount, traitCount, itemCount)
        self.loadoutList:addItem(display, lo)
    end
end

function SCLoadoutTab:refreshDetailList(loadout)
    self.detailList:clear()
    if not loadout then return end

    self.detailList:addItem("--- SKILLS ---", nil)
    if loadout.skills then
        local sorted = {}
        for name, data in pairs(loadout.skills) do
            table.insert(sorted, {name = name, level = data.level, xp = data.xp})
        end
        table.sort(sorted, function(a, b) return a.name < b.name end)
        for _, s in ipairs(sorted) do
            self.detailList:addItem(string.format("  %s: Lv%d (%.0f xp)", s.name, s.level, s.xp), nil)
        end
    end

    self.detailList:addItem("--- TRAITS ---", nil)
    if loadout.traits then
        for _, t in ipairs(loadout.traits) do
            self.detailList:addItem("  " .. t, nil)
        end
    end

    self.detailList:addItem("--- INVENTORY ---", nil)
    if loadout.inventory then
        local sorted = {}
        for fType, cnt in pairs(loadout.inventory) do
            table.insert(sorted, {type = fType, count = cnt})
        end
        table.sort(sorted, function(a, b) return a.type < b.type end)
        for _, it in ipairs(sorted) do
            self.detailList:addItem(string.format("  %s x%d", it.type, it.count), nil)
        end
    end

    self.detailList:addItem("--- APPEARANCE ---", nil)
    if loadout.appearance then
        local a = loadout.appearance
        if a.hairModel then self.detailList:addItem("  Hair: " .. a.hairModel, nil) end
        if a.beardModel then self.detailList:addItem("  Beard: " .. a.beardModel, nil) end
        if a.skinR then self.detailList:addItem(string.format("  Skin: %.2f, %.2f, %.2f", a.skinR, a.skinG, a.skinB), nil) end
    end

    self.detailList:addItem("--- STATS ---", nil)
    if loadout.stats then
        for k, v in pairs(loadout.stats) do
            self.detailList:addItem(string.format("  %s: %.2f", k, v), nil)
        end
    end
end

-------------------------------------------------
-- Lifecycle
-------------------------------------------------
function SCLoadoutTab:prerender()
    ISPanel.prerender(self)
    if not self._loaded then
        self._loaded = true
        SuperCheat.savedLoadouts = SuperCheat.savedLoadouts or {}
        self:loadAllFromDisk()
        self:refreshLoadoutList()
    end
    -- Update detail view on selection change
    local idx = self.loadoutList.selected
    if idx and idx >= 1 and self.loadoutList.items[idx] then
        local lo = self.loadoutList.items[idx].item
        if lo and lo ~= self._lastDetailLoadout then
            self._lastDetailLoadout = lo
            self:refreshDetailList(lo)
        end
    end
end

function SCLoadoutTab:setVisible(visible)
    ISPanel.setVisible(self, visible)
    if visible then
        self:refreshLoadoutList()
    end
end
