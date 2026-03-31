--[[
    Brine's Cheat Engine - Appearance & Traits Tab
    Change hair, beard, skin color, clothing, and add/remove traits mid-game.
]]

require "ISUI/ISPanel"
require "ISUI/ISButton"
require "ISUI/ISLabel"
require "ISUI/ISTextEntryBox"
require "ISUI/ISScrollingListBox"
require "SuperCheat/SCMain"

SCAppearanceTab = ISPanel:derive("SCAppearanceTab")

function SCAppearanceTab:new(x, y, w, h)
    local o = ISPanel.new(self, x, y, w, h)
    o.background = false
    return o
end

function SCAppearanceTab:createChildren()
    ISPanel.createChildren(self)

    local x = 20
    local y = 10
    local w = self.width - 40
    local btnH = 24
    local halfW = math.floor((w - 10) / 2)

    -------------------------------------------------
    -- HAIR
    -------------------------------------------------
    local lbl = ISLabel:new(x, y, 20, "HAIR STYLE", 1, 1, 0.5, 1, UIFont.Medium, true)
    self:addChild(lbl)
    y = y + 22

    local searchLbl = ISLabel:new(x, y + 3, 20, "Search:", 1, 1, 1, 1, UIFont.Small, true)
    self:addChild(searchLbl)
    self.hairSearchField = ISTextEntryBox:new("", x + 55, y, halfW - 55, 20)
    self.hairSearchField:initialise(); self.hairSearchField:instantiate()
    self:addChild(self.hairSearchField)

    local applyHairBtn = ISButton:new(x + halfW + 10, y, 80, 20, "Apply Hair", self, self.onApplyHair)
    applyHairBtn:initialise(); applyHairBtn:instantiate()
    applyHairBtn.borderColor = {r=0.4, g=0.8, b=0.4, a=1}
    self:addChild(applyHairBtn)

    local noHairBtn = ISButton:new(x + halfW + 96, y, 70, 20, "Bald", self, self.onRemoveHair)
    noHairBtn:initialise(); noHairBtn:instantiate()
    self:addChild(noHairBtn)
    y = y + 24

    self.hairList = ISScrollingListBox:new(x, y, halfW, 80)
    self.hairList:initialise(); self.hairList:instantiate()
    self.hairList.drawBorder = true
    self.hairList.backgroundColor = {r=0, g=0, b=0, a=0.5}
    self.hairList.itemheight = 18
    self:addChild(self.hairList)

    -- Hair Color
    local hcx = x + halfW + 10
    local hcy = y
    local hcLbl = ISLabel:new(hcx, hcy, 20, "HAIR COLOR (0-1)", 1, 1, 0.5, 1, UIFont.Small, true)
    self:addChild(hcLbl)
    hcy = hcy + 20

    local rLbl = ISLabel:new(hcx, hcy + 3, 20, "R:", 1, 1, 1, 1, UIFont.Small, true)
    self:addChild(rLbl)
    self.hairR = ISTextEntryBox:new("0.3", hcx + 18, hcy, 40, 20)
    self.hairR:initialise(); self.hairR:instantiate()
    self:addChild(self.hairR)

    local gLbl = ISLabel:new(hcx + 62, hcy + 3, 20, "G:", 1, 1, 1, 1, UIFont.Small, true)
    self:addChild(gLbl)
    self.hairG = ISTextEntryBox:new("0.2", hcx + 80, hcy, 40, 20)
    self.hairG:initialise(); self.hairG:instantiate()
    self:addChild(self.hairG)

    local bLbl = ISLabel:new(hcx + 124, hcy + 3, 20, "B:", 1, 1, 1, 1, UIFont.Small, true)
    self:addChild(bLbl)
    self.hairB = ISTextEntryBox:new("0.1", hcx + 142, hcy, 40, 20)
    self.hairB:initialise(); self.hairB:instantiate()
    self:addChild(self.hairB)
    hcy = hcy + 24

    local applyHairColorBtn = ISButton:new(hcx, hcy, 90, 20, "Apply Color", self, self.onApplyHairColor)
    applyHairColorBtn:initialise(); applyHairColorBtn:instantiate()
    self:addChild(applyHairColorBtn)

    -- Preset colors
    local presets = {
        {"Black", 0.04, 0.04, 0.04},
        {"Brown", 0.35, 0.2, 0.1},
        {"Blonde", 0.85, 0.75, 0.5},
        {"Red", 0.6, 0.15, 0.05},
        {"White", 0.9, 0.9, 0.85},
    }
    local pcx = hcx + 96
    for _, p in ipairs(presets) do
        local pbtn = ISButton:new(pcx, hcy, 36, 20, p[1], self, self.onHairColorPreset)
        pbtn:initialise(); pbtn:instantiate()
        pbtn.presetR = p[2]
        pbtn.presetG = p[3]
        pbtn.presetB = p[4]
        self:addChild(pbtn)
        pcx = pcx + 40
    end

    y = y + 84

    -------------------------------------------------
    -- BEARD
    -------------------------------------------------
    local lbl2 = ISLabel:new(x, y, 20, "BEARD STYLE", 1, 1, 0.5, 1, UIFont.Medium, true)
    self:addChild(lbl2)
    y = y + 22

    local bSearchLbl = ISLabel:new(x, y + 3, 20, "Search:", 1, 1, 1, 1, UIFont.Small, true)
    self:addChild(bSearchLbl)
    self.beardSearchField = ISTextEntryBox:new("", x + 55, y, halfW - 55, 20)
    self.beardSearchField:initialise(); self.beardSearchField:instantiate()
    self:addChild(self.beardSearchField)

    local applyBeardBtn = ISButton:new(x + halfW + 10, y, 85, 20, "Apply Beard", self, self.onApplyBeard)
    applyBeardBtn:initialise(); applyBeardBtn:instantiate()
    applyBeardBtn.borderColor = {r=0.4, g=0.8, b=0.4, a=1}
    self:addChild(applyBeardBtn)

    local noBeardBtn = ISButton:new(x + halfW + 101, y, 70, 20, "Shave", self, self.onRemoveBeard)
    noBeardBtn:initialise(); noBeardBtn:instantiate()
    self:addChild(noBeardBtn)
    y = y + 24

    self.beardList = ISScrollingListBox:new(x, y, halfW, 60)
    self.beardList:initialise(); self.beardList:instantiate()
    self.beardList.drawBorder = true
    self.beardList.backgroundColor = {r=0, g=0, b=0, a=0.5}
    self.beardList.itemheight = 18
    self:addChild(self.beardList)
    y = y + 64

    -------------------------------------------------
    -- SKIN COLOR
    -------------------------------------------------
    local lbl2a = ISLabel:new(x, y, 20, "SKIN COLOR", 1, 1, 0.5, 1, UIFont.Medium, true)
    self:addChild(lbl2a)
    y = y + 22

    local sRLbl = ISLabel:new(x, y + 3, 20, "R:", 1, 1, 1, 1, UIFont.Small, true)
    self:addChild(sRLbl)
    self.skinR = ISTextEntryBox:new("0.8", x + 18, y, 40, 20)
    self.skinR:initialise(); self.skinR:instantiate()
    self:addChild(self.skinR)

    local sGLbl = ISLabel:new(x + 62, y + 3, 20, "G:", 1, 1, 1, 1, UIFont.Small, true)
    self:addChild(sGLbl)
    self.skinG = ISTextEntryBox:new("0.6", x + 80, y, 40, 20)
    self.skinG:initialise(); self.skinG:instantiate()
    self:addChild(self.skinG)

    local sBLbl = ISLabel:new(x + 124, y + 3, 20, "B:", 1, 1, 1, 1, UIFont.Small, true)
    self:addChild(sBLbl)
    self.skinB = ISTextEntryBox:new("0.5", x + 142, y, 40, 20)
    self.skinB:initialise(); self.skinB:instantiate()
    self:addChild(self.skinB)

    local applySkinBtn = ISButton:new(x + 190, y, 90, 20, "Apply Skin", self, self.onApplySkinColor)
    applySkinBtn:initialise(); applySkinBtn:instantiate()
    self:addChild(applySkinBtn)

    local skinPresets = {
        {"Light", 0.92, 0.77, 0.65}, {"Medium", 0.75, 0.56, 0.42},
        {"Tan", 0.62, 0.44, 0.31}, {"Dark", 0.38, 0.26, 0.18},
    }
    local spx = x + 286
    for _, sp in ipairs(skinPresets) do
        local sbtn = ISButton:new(spx, y, 50, 20, sp[1], self, self.onSkinPreset)
        sbtn:initialise(); sbtn:instantiate()
        sbtn.presetR = sp[2]
        sbtn.presetG = sp[3]
        sbtn.presetB = sp[4]
        self:addChild(sbtn)
        spx = spx + 54
    end
    y = y + 28

    -------------------------------------------------
    -- CLOTHING
    -------------------------------------------------
    local lbl3 = ISLabel:new(x, y, 20, "CLOTHING", 1, 1, 0.5, 1, UIFont.Medium, true)
    self:addChild(lbl3)
    y = y + 22

    local cSearchLbl = ISLabel:new(x, y + 3, 20, "Search:", 1, 1, 1, 1, UIFont.Small, true)
    self:addChild(cSearchLbl)
    self.clothingSearchField = ISTextEntryBox:new("", x + 55, y, w - 250, 20)
    self.clothingSearchField:initialise(); self.clothingSearchField:instantiate()
    self:addChild(self.clothingSearchField)

    local wearBtn = ISButton:new(x + w - 185, y, 60, 20, "Wear", self, self.onWearClothing)
    wearBtn:initialise(); wearBtn:instantiate()
    wearBtn.borderColor = {r=0.4, g=0.8, b=0.4, a=1}
    self:addChild(wearBtn)

    local stripBtn = ISButton:new(x + w - 120, y, 55, 20, "Strip", self, self.onStripSlot)
    stripBtn:initialise(); stripBtn:instantiate()
    stripBtn.borderColor = {r=0.8, g=0.4, b=0.4, a=1}
    self:addChild(stripBtn)

    local stripAllBtn = ISButton:new(x + w - 60, y, 60, 20, "Strip All", self, self.onStripAll)
    stripAllBtn:initialise(); stripAllBtn:instantiate()
    stripAllBtn.borderColor = {r=0.8, g=0.2, b=0.2, a=1}
    self:addChild(stripAllBtn)
    y = y + 24

    self.clothingList = ISScrollingListBox:new(x, y, w, 80)
    self.clothingList:initialise(); self.clothingList:instantiate()
    self.clothingList.drawBorder = true
    self.clothingList.backgroundColor = {r=0, g=0, b=0, a=0.5}
    self.clothingList.itemheight = 18
    self:addChild(self.clothingList)
    y = y + 84

    -------------------------------------------------
    -- TRAITS
    -------------------------------------------------
    local lbl4 = ISLabel:new(x, y, 20, "TRAIT EDITOR", 1, 1, 0.5, 1, UIFont.Medium, true)
    self:addChild(lbl4)
    y = y + 22

    local tSearchLbl = ISLabel:new(x, y + 3, 20, "Search:", 1, 1, 1, 1, UIFont.Small, true)
    self:addChild(tSearchLbl)
    self.traitSearchField = ISTextEntryBox:new("", x + 55, y, w - 280, 20)
    self.traitSearchField:initialise(); self.traitSearchField:instantiate()
    self:addChild(self.traitSearchField)

    local addTraitBtn = ISButton:new(x + w - 215, y, 65, 20, "Add", self, self.onAddTrait)
    addTraitBtn:initialise(); addTraitBtn:instantiate()
    addTraitBtn.borderColor = {r=0.4, g=0.8, b=0.4, a=1}
    self:addChild(addTraitBtn)

    local removeTraitBtn = ISButton:new(x + w - 145, y, 70, 20, "Remove", self, self.onRemoveTrait)
    removeTraitBtn:initialise(); removeTraitBtn:instantiate()
    removeTraitBtn.borderColor = {r=0.8, g=0.4, b=0.4, a=1}
    self:addChild(removeTraitBtn)

    local clearTraitsBtn = ISButton:new(x + w - 70, y, 70, 20, "Clear All", self, self.onClearTraits)
    clearTraitsBtn:initialise(); clearTraitsBtn:instantiate()
    clearTraitsBtn.borderColor = {r=0.8, g=0.2, b=0.2, a=1}
    self:addChild(clearTraitsBtn)
    y = y + 24

    local traitListH = math.max(self.height - y - 50, 60)
    self.traitList = ISScrollingListBox:new(x, y, w, traitListH)
    self.traitList:initialise(); self.traitList:instantiate()
    self.traitList.drawBorder = true
    self.traitList.backgroundColor = {r=0, g=0, b=0, a=0.5}
    self.traitList.itemheight = 18
    self:addChild(self.traitList)
    y = y + traitListH + 4

    -- Current traits display
    self.currentTraitsLabel = ISLabel:new(x, y, 20, "Current traits: ...", 0.7, 0.7, 0.7, 1, UIFont.Small, true)
    self:addChild(self.currentTraitsLabel)

    -- State
    self.lastHairSearch = ""
    self.lastBeardSearch = ""
    self.lastClothingSearch = ""
    self.lastTraitSearch = ""
    self.dataLoaded = false
end

-------------------------------------------------
-- Data Loading
-------------------------------------------------
function SCAppearanceTab:loadData()
    if self.dataLoaded then return end
    self.dataLoaded = true

    self.allHairStyles = {}
    self.allBeardStyles = {}
    self.allClothingItems = {}
    self.allTraits = {}

    -- Hair styles
    pcall(function()
        local hairStyles = getAllHairStyles(false)
        if hairStyles then
            for i = 0, hairStyles:size() - 1 do
                local h = hairStyles:get(i)
                if h then
                    table.insert(self.allHairStyles, h)
                end
            end
        end
    end)
    if #self.allHairStyles == 0 then
        -- Fallback list
        local fallback = {"Bald", "Bob", "BuzzCut", "Long", "Long2", "Cornrows",
            "Dreadlocks", "FlatTop", "Messy", "MohawkFan", "MohawkShort", "MohawkSpike",
            "Ponytail", "ShortBowl", "ShortMessy", "ShavedSides"}
        for _, s in ipairs(fallback) do table.insert(self.allHairStyles, s) end
    end

    -- Beard styles
    pcall(function()
        local beardStyles = getAllHairStyles(true)
        if beardStyles then
            for i = 0, beardStyles:size() - 1 do
                local b = beardStyles:get(i)
                if b then
                    table.insert(self.allBeardStyles, b)
                end
            end
        end
    end)
    if #self.allBeardStyles == 0 then
        local fallback = {"", "Chops", "Full", "Goatee", "Long", "Moustache",
            "Short", "ChopsStache", "BeardOnly"}
        for _, s in ipairs(fallback) do table.insert(self.allBeardStyles, s) end
    end

    -- Clothing items
    pcall(function()
        local allItems = getScriptManager():getAllItems()
        if allItems then
            for i = 0, allItems:size() - 1 do
                local script = allItems:get(i)
                if script then
                    local bodyLoc = script:getBodyLocation()
                    if bodyLoc and bodyLoc ~= "" then
                        local name = script:getName() or ""
                        local fullName = script:getFullName() or ""
                        local display = script:getDisplayName() or name
                        table.insert(self.allClothingItems, {
                            name = name,
                            fullName = fullName,
                            display = display,
                            slot = bodyLoc,
                        })
                    end
                end
            end
        end
    end)
    table.sort(self.allClothingItems, function(a, b) return a.display < b.display end)

    -- Traits
    pcall(function()
        local traitList = TraitFactory.getTraits()
        if traitList then
            for i = 0, traitList:size() - 1 do
                local trait = traitList:get(i)
                if trait then
                    local tType = trait:getType() or ""
                    local tName = trait:getLabel() or tType
                    local tCost = trait:getCost() or 0
                    local prefix = tCost > 0 and "(-)" or tCost < 0 and "(+)" or "(0)"
                    table.insert(self.allTraits, {
                        type = tType,
                        label = tName,
                        cost = tCost,
                        display = string.format("%s %s [%d]", prefix, tName, tCost),
                        trait = trait,
                    })
                end
            end
        end
    end)
    table.sort(self.allTraits, function(a, b) return a.cost < b.cost end)

    self:filterHairList("")
    self:filterBeardList("")
    self:filterClothingList("")
    self:filterTraitList("")
end

-------------------------------------------------
-- Filtering
-------------------------------------------------
function SCAppearanceTab:filterHairList(search)
    self.hairList:clear()
    local lower = string.lower(search)
    for _, h in ipairs(self.allHairStyles) do
        if search == "" or string.find(string.lower(h), lower, 1, true) then
            self.hairList:addItem(h, h)
        end
    end
end

function SCAppearanceTab:filterBeardList(search)
    self.beardList:clear()
    local lower = string.lower(search)
    for _, b in ipairs(self.allBeardStyles) do
        local display = b == "" and "(None)" or b
        if search == "" or string.find(string.lower(display), lower, 1, true) then
            self.beardList:addItem(display, b)
        end
    end
end

function SCAppearanceTab:filterClothingList(search)
    self.clothingList:clear()
    local lower = string.lower(search)
    for _, c in ipairs(self.allClothingItems) do
        if search == "" or string.find(string.lower(c.display), lower, 1, true)
            or string.find(string.lower(c.slot), lower, 1, true)
            or string.find(string.lower(c.fullName), lower, 1, true) then
            self.clothingList:addItem(string.format("[%s] %s", c.slot, c.display), c)
        end
    end
end

function SCAppearanceTab:filterTraitList(search)
    self.traitList:clear()
    local lower = string.lower(search)
    local player = getPlayer()
    local hasTrait = {}
    if player then
        local pTraits = player:getTraits()
        if pTraits then
            for i = 0, pTraits:size() - 1 do
                hasTrait[pTraits:get(i)] = true
            end
        end
    end
    for _, t in ipairs(self.allTraits) do
        if search == "" or string.find(string.lower(t.display), lower, 1, true)
            or string.find(string.lower(t.type), lower, 1, true) then
            local mark = hasTrait[t.type] and " [ACTIVE]" or ""
            self.traitList:addItem(t.display .. mark, t)
        end
    end
end

-------------------------------------------------
-- Hair Callbacks
-------------------------------------------------
function SCAppearanceTab:onApplyHair()
    local player = getPlayer()
    if not player then return end
    local idx = self.hairList.selected
    if not idx or idx < 1 or not self.hairList.items[idx] then return end
    local style = self.hairList.items[idx].item
    pcall(function()
        local vis = player:getHumanVisual()
        if vis then
            vis:setHairModel(style)
            player:resetModelNextFrame()
        end
    end)
end

function SCAppearanceTab:onRemoveHair()
    local player = getPlayer()
    if not player then return end
    pcall(function()
        local vis = player:getHumanVisual()
        if vis then
            vis:setHairModel("")
            player:resetModelNextFrame()
        end
    end)
end

function SCAppearanceTab:onApplyHairColor()
    local player = getPlayer()
    if not player then return end
    local r = tonumber(self.hairR:getText()) or 0.3
    local g = tonumber(self.hairG:getText()) or 0.2
    local b = tonumber(self.hairB:getText()) or 0.1
    r = math.max(0, math.min(1, r))
    g = math.max(0, math.min(1, g))
    b = math.max(0, math.min(1, b))
    pcall(function()
        local vis = player:getHumanVisual()
        if vis then
            local color = vis:getHairColor()
            if color then
                color:set(r, g, b, 1)
            end
            -- Also set beard color to match
            local bcolor = vis:getBeardColor()
            if bcolor then
                bcolor:set(r, g, b, 1)
            end
            player:resetModelNextFrame()
        end
    end)
end

function SCAppearanceTab:onHairColorPreset(button)
    self.hairR:setText(tostring(button.presetR))
    self.hairG:setText(tostring(button.presetG))
    self.hairB:setText(tostring(button.presetB))
    self:onApplyHairColor()
end

-------------------------------------------------
-- Beard Callbacks
-------------------------------------------------
function SCAppearanceTab:onApplyBeard()
    local player = getPlayer()
    if not player then return end
    local idx = self.beardList.selected
    if not idx or idx < 1 or not self.beardList.items[idx] then return end
    local style = self.beardList.items[idx].item
    pcall(function()
        local vis = player:getHumanVisual()
        if vis then
            vis:setBeardModel(style)
            player:resetModelNextFrame()
        end
    end)
end

function SCAppearanceTab:onRemoveBeard()
    local player = getPlayer()
    if not player then return end
    pcall(function()
        local vis = player:getHumanVisual()
        if vis then
            vis:setBeardModel("")
            player:resetModelNextFrame()
        end
    end)
end

-------------------------------------------------
-- Skin Color
-------------------------------------------------
function SCAppearanceTab:onApplySkinColor()
    local player = getPlayer()
    if not player then return end
    local r = tonumber(self.skinR:getText()) or 0.8
    local g = tonumber(self.skinG:getText()) or 0.6
    local b = tonumber(self.skinB:getText()) or 0.5
    r = math.max(0, math.min(1, r))
    g = math.max(0, math.min(1, g))
    b = math.max(0, math.min(1, b))
    pcall(function()
        local vis = player:getHumanVisual()
        if vis then
            local color = vis:getSkinColor()
            if color then
                color:set(r, g, b, 1)
                player:resetModelNextFrame()
            end
        end
    end)
end

function SCAppearanceTab:onSkinPreset(button)
    self.skinR:setText(tostring(button.presetR))
    self.skinG:setText(tostring(button.presetG))
    self.skinB:setText(tostring(button.presetB))
    self:onApplySkinColor()
end

-------------------------------------------------
-- Clothing
-------------------------------------------------
function SCAppearanceTab:onWearClothing()
    local player = getPlayer()
    if not player then return end
    local idx = self.clothingList.selected
    if not idx or idx < 1 or not self.clothingList.items[idx] then return end
    local data = self.clothingList.items[idx].item
    if data and data.fullName then
        local item = InventoryItemFactory.CreateItem(data.fullName)
        if item and instanceof(item, "Clothing") then
            player:getInventory():AddItem(item)
            player:setWornItem(item:getBodyLocation(), item)
            player:resetModelNextFrame()
        elseif item then
            player:getInventory():AddItem(item)
        end
    end
end

function SCAppearanceTab:onStripSlot()
    local player = getPlayer()
    if not player then return end
    local idx = self.clothingList.selected
    if not idx or idx < 1 or not self.clothingList.items[idx] then return end
    local data = self.clothingList.items[idx].item
    if data and data.slot then
        local worn = player:getWornItem(data.slot)
        if worn then
            player:removeWornItem(worn)
            player:resetModelNextFrame()
        end
    end
end

function SCAppearanceTab:onStripAll()
    local player = getPlayer()
    if not player then return end
    local wornItems = player:getWornItems()
    if wornItems then
        for i = wornItems:size() - 1, 0, -1 do
            local item = wornItems:get(i):getItem()
            if item then
                player:removeWornItem(item)
            end
        end
        player:resetModelNextFrame()
    end
end

-------------------------------------------------
-- Traits
-------------------------------------------------
function SCAppearanceTab:onAddTrait()
    local player = getPlayer()
    if not player then return end
    local idx = self.traitList.selected
    if not idx or idx < 1 or not self.traitList.items[idx] then return end
    local data = self.traitList.items[idx].item
    if data and data.type then
        if not player:getTraits():contains(data.type) then
            player:getTraits():add(data.type)
        end
        self:filterTraitList(self.traitSearchField:getText() or "")
        self:updateCurrentTraits()
    end
end

function SCAppearanceTab:onRemoveTrait()
    local player = getPlayer()
    if not player then return end
    local idx = self.traitList.selected
    if not idx or idx < 1 or not self.traitList.items[idx] then return end
    local data = self.traitList.items[idx].item
    if data and data.type then
        player:getTraits():remove(data.type)
        self:filterTraitList(self.traitSearchField:getText() or "")
        self:updateCurrentTraits()
    end
end

function SCAppearanceTab:onClearTraits()
    local player = getPlayer()
    if not player then return end
    player:getTraits():clear()
    self:filterTraitList(self.traitSearchField:getText() or "")
    self:updateCurrentTraits()
end

function SCAppearanceTab:updateCurrentTraits()
    local player = getPlayer()
    if not player or not self.currentTraitsLabel then return end
    local traits = player:getTraits()
    if not traits or traits:size() == 0 then
        self.currentTraitsLabel.name = "Current traits: (none)"
        return
    end
    local names = {}
    for i = 0, traits:size() - 1 do
        table.insert(names, traits:get(i))
    end
    local text = "Active (" .. #names .. "): " .. table.concat(names, ", ")
    if #text > 120 then
        text = string.sub(text, 1, 117) .. "..."
    end
    self.currentTraitsLabel.name = text
end

-------------------------------------------------
-- Live update
-------------------------------------------------
function SCAppearanceTab:prerender()
    ISPanel.prerender(self)
    if not self.dataLoaded then
        self:loadData()
    end
    self._tick = (self._tick or 0) + 1

    -- Search filtering
    local hs = self.hairSearchField:getText() or ""
    if hs ~= self.lastHairSearch then
        self.lastHairSearch = hs
        self:filterHairList(hs)
    end
    local bs = self.beardSearchField:getText() or ""
    if bs ~= self.lastBeardSearch then
        self.lastBeardSearch = bs
        self:filterBeardList(bs)
    end
    local cs = self.clothingSearchField:getText() or ""
    if cs ~= self.lastClothingSearch then
        self.lastClothingSearch = cs
        self:filterClothingList(cs)
    end
    local ts = self.traitSearchField:getText() or ""
    if ts ~= self.lastTraitSearch then
        self.lastTraitSearch = ts
        self:filterTraitList(ts)
    end

    if self._tick % 120 == 0 then
        self:updateCurrentTraits()
    end
end

function SCAppearanceTab:setVisible(visible)
    ISPanel.setVisible(self, visible)
    if visible then
        self:updateCurrentTraits()
    end
end
