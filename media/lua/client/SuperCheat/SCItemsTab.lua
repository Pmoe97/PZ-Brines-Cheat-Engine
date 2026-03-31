--[[
    Brine's Cheat Engine - Items Tab
    Search all game items and spawn them. Shows item icons, dynamic categories
    (including mod categories), quick-spawn shortcuts, inventory management.
]]

require "ISUI/ISPanel"
require "ISUI/ISButton"
require "ISUI/ISLabel"
require "ISUI/ISScrollingListBox"
require "ISUI/ISTextEntryBox"
require "SuperCheat/SCMain"

SCItemsTab = ISPanel:derive("SCItemsTab")

function SCItemsTab:new(x, y, w, h)
    local o = ISPanel.new(self, x, y, w, h)
    o.background = false
    o.allItems = {}
    o.lastSearch = ""
    o.lastCategory = "All"
    o.selectedCategory = "All"
    o.dynamicCategories = {}
    return o
end

function SCItemsTab:createChildren()
    ISPanel.createChildren(self)

    local x = 20
    local y = 10
    local w = self.width - 40

    local lbl = ISLabel:new(x, y, 20, "ITEM SPAWNER", 1, 1, 0.5, 1, UIFont.Medium, true)
    self:addChild(lbl)
    y = y + 24

    -- Search field
    local searchLbl = ISLabel:new(x, y + 3, 20, "Search:", 1, 1, 1, 1, UIFont.Small, true)
    self:addChild(searchLbl)

    self.searchField = ISTextEntryBox:new("", x + 55, y, w - 55, 22)
    self.searchField:initialise()
    self.searchField:instantiate()
    self:addChild(self.searchField)
    y = y + 28

    -- Category filter row placeholder
    self.catY = y
    self.catButtons = {}
    self.catLabel = ISLabel:new(x, y + 2, 20, "Filter:", 1, 1, 1, 1, UIFont.Small, true)
    self:addChild(self.catLabel)
    y = y + 26

    -- Results list with icons (330px reserved below for controls + item editor)
    self.listTopBase = y
    local listH = self.height - y - 330
    self.itemList = ISScrollingListBox:new(x, y, w, listH)
    self.itemList:initialise()
    self.itemList:instantiate()
    self.itemList.itemheight = 28
    self.itemList.drawBorder = true
    self.itemList.backgroundColor = {r=0, g=0, b=0, a=0.5}
    self.itemList.font = UIFont.Small
    self.itemList.doDrawItem = SCItemsTab.doDrawItemWithIcon
    self:addChild(self.itemList)
    y = y + listH + 6

    -- Count + Spawn
    local countLbl = ISLabel:new(x, y + 3, 20, "Count:", 1, 1, 1, 1, UIFont.Small, true)
    self:addChild(countLbl)

    self.countEntry = ISTextEntryBox:new("1", x + 50, y, 50, 22)
    self.countEntry:initialise()
    self.countEntry:instantiate()
    self:addChild(self.countEntry)

    local spawnBtn = ISButton:new(x + 108, y, 130, 22, "Add to Inventory", self, self.onSpawnSelected)
    spawnBtn:initialise(); spawnBtn:instantiate()
    spawnBtn.borderColor = {r=0.4, g=0.8, b=0.4, a=1}
    self:addChild(spawnBtn)

    local spawnGroundBtn = ISButton:new(x + 246, y, 110, 22, "Spawn on Ground", self, self.onSpawnOnGround)
    spawnGroundBtn:initialise(); spawnGroundBtn:instantiate()
    self:addChild(spawnGroundBtn)
    y = y + 28

    -------------------------------------------------
    -- INVENTORY MANAGEMENT
    -------------------------------------------------
    local lbl2 = ISLabel:new(x, y, 20, "INVENTORY TOOLS", 1, 1, 0.5, 1, UIFont.Medium, true)
    self:addChild(lbl2)
    y = y + 22

    local btnW = math.floor((w - 30) / 4)
    local btnH = 24

    local repairBtn = ISButton:new(x, y, btnW, btnH, "Repair All Items", self, self.onRepairAll)
    repairBtn:initialise(); repairBtn:instantiate()
    repairBtn.borderColor = {r=0.4, g=0.8, b=0.4, a=1}
    self:addChild(repairBtn)

    local fillBtn = ISButton:new(x + btnW + 10, y, btnW, btnH, "Fill Drainables", self, self.onFillDrainables)
    fillBtn:initialise(); fillBtn:instantiate()
    self:addChild(fillBtn)

    local clearBtn = ISButton:new(x + (btnW + 10) * 2, y, btnW, btnH, "Clear Inventory", self, self.onClearInventory)
    clearBtn:initialise(); clearBtn:instantiate()
    clearBtn.borderColor = {r=0.8, g=0.4, b=0.4, a=1}
    self:addChild(clearBtn)

    local loadMagBtn = ISButton:new(x + (btnW + 10) * 3, y, btnW, btnH, "Load All Mags", self, self.onLoadMagazines)
    loadMagBtn:initialise(); loadMagBtn:instantiate()
    self:addChild(loadMagBtn)
    y = y + btnH + 6

    -- Quick Spawn header
    local lbl3 = ISLabel:new(x, y, 20, "QUICK SPAWN", 1, 1, 0.5, 1, UIFont.Medium, true)
    self:addChild(lbl3)
    y = y + 22

    local qBtnW = math.floor((w - 20) / 3)
    local qBtnH = 22

    local quickItems = {
        {"Sledgehammer",    "Base.Sledgehammer",       1},
        {"Katana",          "Base.Katana",             1},
        {"Shotgun",         "Base.Shotgun",            1},
        {"9mm Pistol",      "Base.Pistol",             1},
        {"Shotgun Shells",  "Base.ShotgunShellsBox",   1},
        {"9mm Ammo Box",    "Base.Bullets9mmBox",      1},
        {"First Aid Kit",   "Base.FirstAidKit",        1},
        {"Canned Food x5",  "Base.CannedBeans",        5},
        {"Water Bottle",    "Base.WaterBottleFull",    1},
        {"Generator",       "Base.Generator",          1},
        {"Gas Can (Full)",  "Base.PetrolCan",          1},
        {"Backpack",        "Base.Bag_BigHikingBag",   1},
    }

    local col = 0
    for _, qitem in ipairs(quickItems) do
        local bx = x + col * (qBtnW + 10)
        local btn = ISButton:new(bx, y, qBtnW, qBtnH, qitem[1], self, self.onQuickSpawn)
        btn:initialise(); btn:instantiate()
        btn.itemType   = qitem[2]
        btn.spawnCount = qitem[3]
        self:addChild(btn)
        col = col + 1
        if col >= 3 then
            col = 0
            y = y + qBtnH + 3
        end
    end
    if col > 0 then y = y + qBtnH + 3 end
    y = y + 4

    -------------------------------------------------
    -- ITEM EDITOR
    -------------------------------------------------
    local lbl4 = ISLabel:new(x, y, 20, "ITEM EDITOR (select from inventory)", 1, 1, 0.5, 1, UIFont.Medium, true)
    self:addChild(lbl4)
    y = y + 22

    local refreshInvBtn = ISButton:new(x, y, 100, 22, "Refresh Inv", self, self.onRefreshInventoryList)
    refreshInvBtn:initialise(); refreshInvBtn:instantiate()
    refreshInvBtn.borderColor = {r=0.4, g=0.6, b=0.8, a=1}
    self:addChild(refreshInvBtn)

    self.invItemInfo = ISLabel:new(x + 108, y + 3, 20, "No item selected", 0.7, 0.7, 0.7, 1, UIFont.Small, true)
    self:addChild(self.invItemInfo)
    y = y + 26

    local invListH = 70
    self.invItemList = ISScrollingListBox:new(x, y, w, invListH)
    self.invItemList:initialise(); self.invItemList:instantiate()
    self.invItemList.drawBorder = true
    self.invItemList.backgroundColor = {r=0, g=0, b=0, a=0.5}
    self.invItemList.itemheight = 20
    self:addChild(self.invItemList)
    y = y + invListH + 4

    -- Editor controls
    local edLbl1 = ISLabel:new(x, y + 3, 20, "Condition:", 1, 1, 1, 1, UIFont.Small, true)
    self:addChild(edLbl1)
    self.conditionEntry = ISTextEntryBox:new("100", x + 70, y, 40, 22)
    self.conditionEntry:initialise(); self.conditionEntry:instantiate()
    self:addChild(self.conditionEntry)
    local setCondBtn = ISButton:new(x + 114, y, 45, 22, "Set", self, self.onSetItemCondition)
    setCondBtn:initialise(); setCondBtn:instantiate()
    self:addChild(setCondBtn)

    local edLbl2 = ISLabel:new(x + 170, y + 3, 20, "Uses:", 1, 1, 1, 1, UIFont.Small, true)
    self:addChild(edLbl2)
    self.usesEntry = ISTextEntryBox:new("1.0", x + 210, y, 40, 22)
    self.usesEntry:initialise(); self.usesEntry:instantiate()
    self:addChild(self.usesEntry)
    local setUsesBtn = ISButton:new(x + 254, y, 45, 22, "Set", self, self.onSetItemUses)
    setUsesBtn:initialise(); setUsesBtn:instantiate()
    self:addChild(setUsesBtn)

    local edLbl3 = ISLabel:new(x + 310, y + 3, 20, "Name:", 1, 1, 1, 1, UIFont.Small, true)
    self:addChild(edLbl3)
    self.renameEntry = ISTextEntryBox:new("", x + 355, y, w - 445, 22)
    self.renameEntry:initialise(); self.renameEntry:instantiate()
    self:addChild(self.renameEntry)
    local renameBtn = ISButton:new(x + w - 85, y, 85, 22, "Rename", self, self.onRenameItem)
    renameBtn:initialise(); renameBtn:instantiate()
    renameBtn.borderColor = {r=0.4, g=0.8, b=0.4, a=1}
    self:addChild(renameBtn)

    self.itemsLoaded = false
end

-------------------------------------------------
-- Custom list drawing with item icons
-------------------------------------------------
function SCItemsTab.doDrawItemWithIcon(self, y, item, alt)
    local itemData = item.item
    if not itemData then
        self:drawText(item.text, 15, y + 4, 1, 1, 1, 1, self.font)
        return y + self.itemheight
    end

    -- Highlight selected / hovered
    if self.selected == item.index then
        self:drawRect(0, y, self:getWidth(), self.itemheight, 0.3, 0.5, 0.5, 0.8)
    elseif self.mouseoverselected == item.index then
        self:drawRect(0, y, self:getWidth(), self.itemheight, 0.15, 0.5, 0.5, 0.8)
    end

    -- Draw item icon
    local iconSize = self.itemheight - 4
    if itemData.texture then
        self:drawTextureScaledAspect(itemData.texture, 4, y + 2, iconSize, iconSize, 1, 1, 1, 1)
    end

    -- Draw name
    local textX = iconSize + 10
    self:drawText(itemData.display, textX, y + 2, 1, 1, 1, 1, UIFont.Small)

    -- Draw category + fullType dimmed right-aligned
    local typeText = "[" .. itemData.category .. "] " .. itemData.fullType
    local typeWidth = getTextManager():MeasureStringX(UIFont.Small, typeText)
    local rightX = self:getWidth() - typeWidth - 8
    if rightX < textX + 100 then rightX = textX + 100 end
    self:drawText(typeText, rightX, y + 2, 0.5, 0.5, 0.5, 0.8, UIFont.Small)

    return y + self.itemheight
end

-------------------------------------------------
-- Item loading & filtering
-------------------------------------------------
function SCItemsTab:loadAllItems()
    self.allItems = {}
    self.dynamicCategories = {}
    local catSet = {}
    catSet["All"] = true

    local items = getAllItems()
    if not items then return end
    for i = 0, items:size() - 1 do
        local item = items:get(i)
        if item and item:getDisplayName() and item:getFullName() then
            -- Get icon texture
            local tex = getTexture("Item_" .. item:getIcon())
            if not tex then
                tex = getTexture("media/textures/Item_" .. item:getIcon() .. ".png")
            end

            -- Primary category from type
            local category = self:categorizeItem(item)
            catSet[category] = true

            -- Secondary category from DisplayCategory (mod support)
            local displayCat = nil
            local ok, invItem = pcall(instanceItem, item:getFullName())
            if ok and invItem and invItem.getDisplayCategory then
                local dc = invItem:getDisplayCategory()
                if dc and dc ~= "" then
                    displayCat = dc
                    catSet[displayCat] = true
                end
            end

            table.insert(self.allItems, {
                display     = item:getDisplayName() or "Unknown",
                fullType    = item:getFullName() or "",
                category    = category,
                displayCat  = displayCat,
                texture     = tex,
            })
        end
    end
    table.sort(self.allItems, function(a, b) return a.display < b.display end)

    -- Build sorted category list
    local orderedCats = {"All", "Weapon", "Food", "Clothing", "Container", "Drainable",
                         "Literature", "Medical", "Ammo", "Key", "Misc"}
    local seen = {}
    for _, c in ipairs(orderedCats) do
        if catSet[c] then
            table.insert(self.dynamicCategories, c)
            seen[c] = true
        end
    end
    -- Add any remaining categories (mod categories) sorted alphabetically
    local extras = {}
    for c, _ in pairs(catSet) do
        if not seen[c] then
            table.insert(extras, c)
        end
    end
    table.sort(extras)
    for _, c in ipairs(extras) do
        table.insert(self.dynamicCategories, c)
    end

    self:rebuildCategoryButtons()
    self:filterItems("")
end

function SCItemsTab:rebuildCategoryButtons()
    for _, btn in ipairs(self.catButtons) do
        self:removeChild(btn)
    end
    self.catButtons = {}

    local x = 20
    local y = self.catY
    local w = self.width - 40
    local cx = x + 50

    for _, cat in ipairs(self.dynamicCategories) do
        local textW = getTextManager():MeasureStringX(UIFont.Small, cat)
        local btnW = math.max(48, textW + 12)
        if cx + btnW > x + w then
            cx = x + 50
            y = y + 22
        end
        local btn = ISButton:new(cx, y, btnW, 20, cat, self, self.onCategoryFilter)
        btn:initialise(); btn:instantiate()
        btn.catName = cat
        if cat == self.selectedCategory then
            btn.borderColor = {r=0.4, g=0.8, b=0.4, a=1}
        end
        self:addChild(btn)
        table.insert(self.catButtons, btn)
        cx = cx + btnW + 4
    end

    -- Reposition item list below category buttons (handles multi-row wrapping)
    local newListTop = y + 24
    if self.itemList then
        self.itemList:setY(newListTop)
        self.itemList:setHeight(self.height - newListTop - 330)
    end
end

function SCItemsTab:categorizeItem(script)
    if not script then return "Misc" end

    local itemType = script:getItemType()
    local typeStr = itemType and tostring(itemType) or ""

    if typeStr == "Weapon" then return "Weapon" end
    if typeStr == "Food" then return "Food" end
    if typeStr == "Clothing" then return "Clothing" end
    if typeStr == "Container" then return "Container" end
    if typeStr == "Drainable" then return "Drainable" end
    if typeStr == "Literature" then return "Literature" end
    if typeStr == "Key" then return "Key" end
    if typeStr == "WeaponPart" then return "Weapon" end
    if typeStr == "Moveable" then return "Misc" end
    if typeStr == "Radio" then return "Misc" end

    local name = (script:getFullName() or ""):lower()
    if string.find(name, "ammo") or string.find(name, "bullet") or string.find(name, "shell") then return "Ammo" end
    if string.find(name, "pill") or string.find(name, "bandage") or string.find(name, "firstaid") then return "Medical" end

    return "Misc"
end

function SCItemsTab:filterItems(search)
    self.itemList:clear()
    local lower = string.lower(search)
    local count = 0
    local maxItems = 500
    local cat = self.selectedCategory
    for _, item in ipairs(self.allItems) do
        if count >= maxItems then break end
        local matchCat = (cat == "All") or (item.category == cat) or (item.displayCat == cat)
        if matchCat then
            if search == ""
                or string.find(string.lower(item.display),  lower, 1, true)
                or string.find(string.lower(item.fullType),  lower, 1, true) then
                self.itemList:addItem(item.display, item)
                count = count + 1
            end
        end
    end
end

-------------------------------------------------
-- Callbacks
-------------------------------------------------
function SCItemsTab:onCategoryFilter(button)
    self.selectedCategory = button.catName or "All"
    for _, btn in ipairs(self.catButtons) do
        if btn.catName == self.selectedCategory then
            btn.borderColor = {r=0.4, g=0.8, b=0.4, a=1}
        else
            btn.borderColor = {r=0.4, g=0.4, b=0.4, a=1}
        end
    end
    self:filterItems(self.searchField:getText() or "")
end

function SCItemsTab:onSpawnSelected()
    local idx = self.itemList.selected
    if not idx or idx < 1 or not self.itemList.items[idx] then return end
    local itemData = self.itemList.items[idx].item
    local count = tonumber(self.countEntry:getText()) or 1
    count = math.max(1, math.min(500, count))
    local player = getPlayer()
    if player and itemData then
        for i = 1, count do
            player:getInventory():AddItem(itemData.fullType)
        end
    end
end

function SCItemsTab:onSpawnOnGround()
    local idx = self.itemList.selected
    if not idx or idx < 1 or not self.itemList.items[idx] then return end
    local itemData = self.itemList.items[idx].item
    local count = tonumber(self.countEntry:getText()) or 1
    count = math.max(1, math.min(500, count))
    local player = getPlayer()
    if player and itemData then
        local sq = player:getCurrentSquare()
        if sq then
            for i = 1, count do
                sq:AddWorldInventoryItem(itemData.fullType, 0.5, 0.5, 0)
            end
        end
    end
end

function SCItemsTab:onQuickSpawn(button)
    local player = getPlayer()
    if not player then return end
    for i = 1, (button.spawnCount or 1) do
        player:getInventory():AddItem(button.itemType)
    end
end

function SCItemsTab:onRepairAll()
    local player = getPlayer()
    if not player then return end
    local items = player:getInventory():getItems()
    for i = 0, items:size() - 1 do
        local item = items:get(i)
        if item then
            if instanceof(item, "HandWeapon") then
                item:setCondition(item:getConditionMax())
            elseif instanceof(item, "Clothing") then
                item:setCondition(item:getConditionMax())
            end
        end
    end
end

function SCItemsTab:onFillDrainables()
    local player = getPlayer()
    if not player then return end
    local items = player:getInventory():getItems()
    for i = 0, items:size() - 1 do
        local item = items:get(i)
        if item and instanceof(item, "DrainableComboItem") then
            item:setUsedDelta(1.0)
        end
    end
end

function SCItemsTab:onClearInventory()
    local player = getPlayer()
    if not player then return end
    player:getInventory():clear()
end

function SCItemsTab:onLoadMagazines()
    local player = getPlayer()
    if not player then return end
    local items = player:getInventory():getItems()
    for i = 0, items:size() - 1 do
        local item = items:get(i)
        if item and instanceof(item, "HandWeapon") and item:isRanged() then
            item:setCurrentAmmoCount(item:getMaxAmmo() or item:getClipSize() or 30)
            if item:haveChamber() then
                item:setRoundChambered(true)
            end
        end
    end
end

-------------------------------------------------
-- Item Editor Callbacks
-------------------------------------------------
function SCItemsTab:onRefreshInventoryList()
    self.invItemList:clear()
    local player = getPlayer()
    if not player then return end
    local items = player:getInventory():getItems()
    for i = 0, items:size() - 1 do
        local item = items:get(i)
        if item then
            local display = item:getDisplayName() or item:getName() or "Unknown"
            local info = ""
            if instanceof(item, "HandWeapon") then
                info = string.format("  [%d/%d cond]", item:getCondition(), item:getConditionMax())
            elseif instanceof(item, "DrainableComboItem") then
                info = string.format("  [%.0f%% uses]", (item:getUsedDelta() or 0) * 100)
            elseif instanceof(item, "Clothing") then
                info = string.format("  [%d/%d cond]", item:getCondition(), item:getConditionMax())
            end
            self.invItemList:addItem(display .. info, item)
        end
    end
end

function SCItemsTab:getSelectedInvItem()
    local idx = self.invItemList.selected
    if not idx or idx < 1 or not self.invItemList.items[idx] then return nil end
    return self.invItemList.items[idx].item
end

function SCItemsTab:onSetItemCondition()
    local item = self:getSelectedInvItem()
    if not item then return end
    local val = tonumber(self.conditionEntry:getText()) or 100
    if instanceof(item, "HandWeapon") or instanceof(item, "Clothing") then
        val = math.max(0, math.min(item:getConditionMax(), val))
        item:setCondition(val)
    end
    self:onRefreshInventoryList()
end

function SCItemsTab:onSetItemUses()
    local item = self:getSelectedInvItem()
    if not item then return end
    if instanceof(item, "DrainableComboItem") then
        local val = tonumber(self.usesEntry:getText()) or 1.0
        val = math.max(0, math.min(1.0, val))
        item:setUsedDelta(val)
    end
    self:onRefreshInventoryList()
end

function SCItemsTab:onRenameItem()
    local item = self:getSelectedInvItem()
    if not item then return end
    local name = self.renameEntry:getText() or ""
    if name ~= "" then
        item:setName(name)
    end
    self:onRefreshInventoryList()
end

function SCItemsTab:prerender()
    ISPanel.prerender(self)
    if not self.itemsLoaded then
        self.itemsLoaded = true
        self:loadAllItems()
    end
    local currentSearch = self.searchField:getText() or ""
    if currentSearch ~= self.lastSearch or self.selectedCategory ~= self.lastCategory then
        self.lastSearch = currentSearch
        self.lastCategory = self.selectedCategory
        self:filterItems(currentSearch)
    end
    -- Update selected inventory item info
    if self.invItemInfo then
        local item = self:getSelectedInvItem()
        if item then
            local info = item:getDisplayName() or "?"
            if instanceof(item, "HandWeapon") then
                info = info .. string.format("  |  Cond: %d/%d", item:getCondition(), item:getConditionMax())
                if item:isRanged() then
                    info = info .. string.format("  |  Ammo: %d", item:getCurrentAmmoCount() or 0)
                end
            elseif instanceof(item, "DrainableComboItem") then
                info = info .. string.format("  |  Uses: %.0f%%", (item:getUsedDelta() or 0) * 100)
            elseif instanceof(item, "Clothing") then
                info = info .. string.format("  |  Cond: %d/%d", item:getCondition(), item:getConditionMax())
            end
            self.invItemInfo.name = info
        else
            self.invItemInfo.name = "No item selected"
        end
    end
end
