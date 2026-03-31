--[[
    Brine's Cheat Engine - Skills Tab
    Browse all perks, set levels individually or globally.
    XP multiplier, unlock all recipes, read all books/magazines.
]]

require "ISUI/ISPanel"
require "ISUI/ISButton"
require "ISUI/ISLabel"
require "ISUI/ISScrollingListBox"
require "ISUI/ISTextEntryBox"
require "SuperCheat/SCMain"

SCSkillsTab = ISPanel:derive("SCSkillsTab")

-- Deferred perk list grouped by category (Perks enum isn't ready at file-load time)
SCSkillsTab._perkList = nil
SCSkillsTab._perkCategories = nil

function SCSkillsTab:getPerkList()
    if not SCSkillsTab._perkList then
        SCSkillsTab._perkCategories = {
            {name = "Passive", perks = {
                {Perks.Fitness, "Fitness"}, {Perks.Strength, "Strength"},
            }},
            {name = "Agility", perks = {
                {Perks.Sprinting, "Sprinting"}, {Perks.Lightfoot, "Lightfooted"},
                {Perks.Nimble, "Nimble"}, {Perks.Sneak, "Sneaking"},
            }},
            {name = "Combat", perks = {
                {Perks.Axe, "Axe"}, {Perks.Blunt, "Long Blunt"},
                {Perks.SmallBlunt, "Short Blunt"}, {Perks.LongBlade, "Long Blade"},
                {Perks.SmallBlade, "Short Blade"}, {Perks.Spear, "Spear"},
                {Perks.Maintenance, "Maintenance"},
            }},
            {name = "Crafting", perks = {
                {Perks.Woodwork, "Carpentry"}, {Perks.Cooking, "Cooking"},
                {Perks.Farming, "Farming"}, {Perks.Doctor, "First Aid"},
                {Perks.Electricity, "Electrical"}, {Perks.MetalWelding, "Metalworking"},
                {Perks.Mechanics, "Mechanics"}, {Perks.Tailoring, "Tailoring"},
            }},
            {name = "Firearm", perks = {
                {Perks.Aiming, "Aiming"}, {Perks.Reloading, "Reloading"},
            }},
            {name = "Survivalist", perks = {
                {Perks.Fishing, "Fishing"}, {Perks.Trapping, "Trapping"},
                {Perks.PlantScavenging, "Foraging"},
            }},
        }
        SCSkillsTab._perkList = {}
        for _, cat in ipairs(SCSkillsTab._perkCategories) do
            for _, p in ipairs(cat.perks) do
                if p[1] then
                    table.insert(SCSkillsTab._perkList, {perk = p[1], name = p[2], category = cat.name})
                end
            end
        end
    end
    return SCSkillsTab._perkList
end

function SCSkillsTab:new(x, y, w, h)
    local o = ISPanel.new(self, x, y, w, h)
    o.background = false
    return o
end

function SCSkillsTab:createChildren()
    ISPanel.createChildren(self)

    local x = 20
    local y = 10
    local w = self.width - 40

    local lbl = ISLabel:new(x, y, 20, "SKILL MANAGEMENT", 1, 1, 0.5, 1, UIFont.Medium, true)
    self:addChild(lbl)
    y = y + 24

    local btnW = math.floor((w - 20) / 3)
    local btnH = 26

    -- Row 1: Max All, Reset All, Unlock Recipes
    local maxAllBtn = ISButton:new(x, y, btnW, btnH, "Max All Skills", self, self.onMaxAll)
    maxAllBtn:initialise(); maxAllBtn:instantiate()
    maxAllBtn.borderColor = {r=0.4, g=0.8, b=0.4, a=1}
    self:addChild(maxAllBtn)

    local resetBtn = ISButton:new(x + btnW + 10, y, btnW, btnH, "Reset All Skills", self, self.onResetAll)
    resetBtn:initialise(); resetBtn:instantiate()
    resetBtn.borderColor = {r=0.8, g=0.4, b=0.4, a=1}
    self:addChild(resetBtn)

    local recipeBtn = ISButton:new(x + (btnW + 10) * 2, y, btnW, btnH, "Unlock All Recipes", self, self.onUnlockRecipes)
    recipeBtn:initialise(); recipeBtn:instantiate()
    recipeBtn.borderColor = {r=0.4, g=0.8, b=0.8, a=1}
    self:addChild(recipeBtn)
    y = y + btnH + 4

    -- Row 2: Read All Books, Read All Magazines
    local booksBtn = ISButton:new(x, y, btnW, btnH, "Read All Books", self, self.onReadAllBooks)
    booksBtn:initialise(); booksBtn:instantiate()
    booksBtn.borderColor = {r=0.4, g=0.6, b=0.8, a=1}
    self:addChild(booksBtn)

    local magBtn = ISButton:new(x + btnW + 10, y, btnW, btnH, "Read All Magazines", self, self.onReadAllMagazines)
    magBtn:initialise(); magBtn:instantiate()
    magBtn.borderColor = {r=0.4, g=0.6, b=0.8, a=1}
    self:addChild(magBtn)

    local traitBtn = ISButton:new(x + (btnW + 10) * 2, y, btnW, btnH, "Clear Neg. Traits", self, self.onClearNegativeTraits)
    traitBtn:initialise(); traitBtn:instantiate()
    traitBtn.borderColor = {r=0.8, g=0.6, b=0.4, a=1}
    self:addChild(traitBtn)
    y = y + btnH + 8

    -- XP Multiplier
    local xpLbl = ISLabel:new(x, y + 3, 20, "XP Multiplier:", 1, 1, 1, 1, UIFont.Small, true)
    self:addChild(xpLbl)
    self.xpEntry = ISTextEntryBox:new("1.0", x + 100, y, 50, 22)
    self.xpEntry:initialise(); self.xpEntry:instantiate()
    self:addChild(self.xpEntry)

    local setXPBtn = ISButton:new(x + 158, y, 50, 22, "Set", self, self.onSetXPMult)
    setXPBtn:initialise(); setXPBtn:instantiate()
    self:addChild(setXPBtn)

    -- Quick XP multiplier buttons
    local qx = x + 218
    local presets = {"2x", "5x", "10x", "100x"}
    local presetValues = {2, 5, 10, 100}
    for i, label in ipairs(presets) do
        local btn = ISButton:new(qx, y, 42, 22, label, self, self.onQuickXPMult)
        btn:initialise(); btn:instantiate()
        btn.xpValue = presetValues[i]
        self:addChild(btn)
        qx = qx + 48
    end

    self.xpMultLabel = ISLabel:new(x + w - 80, y + 3, 20, "Current: 1.0x", 0.7, 0.7, 0.7, 1, UIFont.Small, true)
    self:addChild(self.xpMultLabel)
    y = y + 30

    -- Scrolling list of skills (compact 20px rows with custom draw)
    local listH = self.height - y - 50
    self.skillList = ISScrollingListBox:new(x, y, w, listH)
    self.skillList:initialise()
    self.skillList:instantiate()
    self.skillList.itemheight = 20
    self.skillList.drawBorder = true
    self.skillList.backgroundColor = {r=0, g=0, b=0, a=0.5}
    self.skillList.font = UIFont.Small
    self.skillList.doDrawItem = SCSkillsTab.doDrawSkillItem
    self:addChild(self.skillList)

    y = y + listH + 6

    -- Per-skill controls
    local setLbl = ISLabel:new(x, y + 3, 20, "Set Level:", 1, 1, 1, 1, UIFont.Small, true)
    self:addChild(setLbl)

    self.levelEntry = ISTextEntryBox:new("5", x + 75, y, 50, 24)
    self.levelEntry:initialise()
    self.levelEntry:instantiate()
    self:addChild(self.levelEntry)

    local setBtn = ISButton:new(x + 135, y, 80, 24, "Set Level", self, self.onSetLevel)
    setBtn:initialise(); setBtn:instantiate()
    self:addChild(setBtn)

    local plus1Btn = ISButton:new(x + 225, y, 50, 24, "+1", self, self.onPlusOne)
    plus1Btn:initialise(); plus1Btn:instantiate()
    self:addChild(plus1Btn)

    local plus5Btn = ISButton:new(x + 285, y, 50, 24, "+5", self, self.onPlusFive)
    plus5Btn:initialise(); plus5Btn:instantiate()
    self:addChild(plus5Btn)

    local maxBtn = ISButton:new(x + 345, y, 80, 24, "Max", self, self.onMaxSelected)
    maxBtn:initialise(); maxBtn:instantiate()
    maxBtn.borderColor = {r=0.4, g=0.8, b=0.4, a=1}
    self:addChild(maxBtn)

    self:refreshSkillList()
end

-------------------------------------------------
-- Custom compact skill list drawing
-------------------------------------------------
function SCSkillsTab.doDrawSkillItem(self, y, item, alt)
    local data = item.item
    if not data then
        self:drawText(item.text, 10, y + 2, 1, 1, 1, 1, self.font)
        return y + self.itemheight
    end

    -- Category header row
    if data.isHeader then
        self:drawRect(0, y, self:getWidth(), self.itemheight, 0.25, 0.15, 0.15, 0.3)
        self:drawText(data.headerName, 6, y + 2, 1, 1, 0.5, 1, UIFont.Small)
        return y + self.itemheight
    end

    -- Skill row
    if self.selected == item.index then
        self:drawRect(0, y, self:getWidth(), self.itemheight, 0.3, 0.4, 0.4, 0.7)
    end

    local level = data.level or 0
    -- Skill name
    self:drawText(data.name, 14, y + 2, 1, 1, 1, 1, UIFont.Small)
    -- Level bar (10 small blocks)
    local barX = 160
    local barW = 12
    local barH = 10
    local barY = y + 5
    for i = 1, 10 do
        if i <= level then
            local g = 0.3 + (i / 10) * 0.7
            self:drawRect(barX + (i - 1) * (barW + 2), barY, barW, barH, 0.8, 0.2, g, 0.2)
        else
            self:drawRect(barX + (i - 1) * (barW + 2), barY, barW, barH, 0.3, 0.2, 0.2, 0.2)
        end
    end
    -- Level number
    local lvlText = tostring(level)
    self:drawText(lvlText, barX + 10 * (barW + 2) + 6, y + 2, 0.8, 0.8, 0.8, 1, UIFont.Small)

    return y + self.itemheight
end

-------------------------------------------------
-- Helpers
-------------------------------------------------
function SCSkillsTab:refreshSkillList()
    self.skillList:clear()
    local player = getPlayer()
    local lastCat = nil
    for _, info in ipairs(self:getPerkList()) do
        -- Insert category header
        if info.category ~= lastCat then
            lastCat = info.category
            self.skillList:addItem("-- " .. info.category .. " --", {isHeader = true, headerName = info.category})
        end
        local level = 0
        if player then
            level = player:getPerkLevel(info.perk)
        end
        self.skillList:addItem(info.name, {perk = info.perk, name = info.name, level = level, category = info.category})
    end
end

function SCSkillsTab:getSelectedPerk()
    local idx = self.skillList.selected
    if idx and idx > 0 and self.skillList.items[idx] then
        local data = self.skillList.items[idx].item
        if data and not data.isHeader and data.perk then
            return data
        end
    end
    return nil
end

function SCSkillsTab:setSkillLevel(perkInfo, level)
    local player = getPlayer()
    if not player or not perkInfo then return end
    level = math.max(0, math.min(10, level))
    player:getXp():setXPToLevel(perkInfo.perk, level)
    self:refreshSkillList()
end

-------------------------------------------------
-- Callbacks
-------------------------------------------------
function SCSkillsTab:onMaxAll()
    local player = getPlayer()
    if not player then return end
    for _, info in ipairs(self:getPerkList()) do
        player:getXp():setXPToLevel(info.perk, 10)
    end
    self:refreshSkillList()
end

function SCSkillsTab:onResetAll()
    local player = getPlayer()
    if not player then return end
    for _, info in ipairs(self:getPerkList()) do
        player:getXp():setXPToLevel(info.perk, 0)
    end
    self:refreshSkillList()
end

function SCSkillsTab:onSetLevel()
    local info = self:getSelectedPerk()
    if not info then return end
    local level = tonumber(self.levelEntry:getText()) or 0
    self:setSkillLevel(info, level)
end

function SCSkillsTab:onPlusOne()
    local info = self:getSelectedPerk()
    if not info then return end
    local player = getPlayer()
    if player then
        self:setSkillLevel(info, player:getPerkLevel(info.perk) + 1)
    end
end

function SCSkillsTab:onPlusFive()
    local info = self:getSelectedPerk()
    if not info then return end
    local player = getPlayer()
    if player then
        self:setSkillLevel(info, player:getPerkLevel(info.perk) + 5)
    end
end

function SCSkillsTab:onMaxSelected()
    local info = self:getSelectedPerk()
    if info then
        self:setSkillLevel(info, 10)
    end
end

function SCSkillsTab:onUnlockRecipes()
    local player = getPlayer()
    if not player then return end
    local recipes = getAllRecipes()
    if recipes then
        for i = 0, recipes:size() - 1 do
            local recipe = recipes:get(i)
            if recipe and recipe:needToBeLearn() then
                player:getKnownRecipes():add(recipe:getOriginalname())
            end
        end
    end
end

function SCSkillsTab:onReadAllBooks()
    local player = getPlayer()
    if not player then return end
    -- Apply all skill book XP bonuses
    local allItems = getScriptManager():getAllItems()
    if allItems then
        for i = 0, allItems:size() - 1 do
            local script = allItems:get(i)
            if script then
                -- B42: use getLearnedRecipes() and isItemType()
                local learned = script:getLearnedRecipes()
                if learned and learned:size() > 0 then
                    player:getAlreadyReadBook():add(script:getFullName())
                end
                if script:isItemType(ItemType.LITERATURE) then
                    player:getAlreadyReadBook():add(script:getFullName())
                end
            end
        end
    end
    -- Also boost XP for standard skill books (Beginner to Master)
    for _, info in ipairs(self:getPerkList()) do
        local baseXP = player:getXp():getXP(info.perk)
        -- Add significant bonus XP (equivalent to reading all books for this skill)
        player:getXp():AddXPNoMultiplier(info.perk, 500)
    end
    self:refreshSkillList()
end

function SCSkillsTab:onReadAllMagazines()
    local player = getPlayer()
    if not player then return end
    local allItems = getScriptManager():getAllItems()
    if allItems then
        for i = 0, allItems:size() - 1 do
            local script = allItems:get(i)
            if script then
                -- B42: use getLearnedRecipes() instead of getTeachedRecipes()
                local recipes = script:getLearnedRecipes()
                if recipes and recipes:size() > 0 then
                    for j = 0, recipes:size() - 1 do
                        local recipeName = recipes:get(j)
                        if recipeName then
                            player:getKnownRecipes():add(recipeName)
                        end
                    end
                    player:getAlreadyReadBook():add(script:getFullName())
                end
            end
        end
    end
end

function SCSkillsTab:onClearNegativeTraits()
    local player = getPlayer()
    if not player then return end
    local traits = player:getTraits()
    if traits then
        local toRemove = {}
        for i = 0, traits:size() - 1 do
            local traitName = traits:get(i)
            local traitObj = TraitFactory.getTrait(traitName)
            if traitObj and traitObj:getCost() < 0 then
                table.insert(toRemove, traitName)
            end
        end
        for _, name in ipairs(toRemove) do
            traits:remove(name)
        end
    end
end

function SCSkillsTab:onSetXPMult()
    local val = tonumber(self.xpEntry:getText()) or 1.0
    val = math.max(0.1, math.min(1000, val))
    SuperCheat.xpMultiplier = val
end

function SCSkillsTab:onQuickXPMult(button)
    SuperCheat.xpMultiplier = button.xpValue or 1.0
    self.xpEntry:setText(tostring(button.xpValue))
end

-- Auto-refresh skill levels periodically
function SCSkillsTab:prerender()
    ISPanel.prerender(self)
    self._tick = (self._tick or 0) + 1
    if self._tick % 120 == 0 then
        self:refreshSkillList()
    end
    -- Update XP mult label
    if self.xpMultLabel then
        self.xpMultLabel.name = string.format("Current: %.1fx", SuperCheat.xpMultiplier)
    end
end
