--[[
    Brine's Cheat Engine - Zombie Tab
    Kill, remove, spawn, freeze, convert, and control zombies.
    Safe zone bubble, speed override, horde summoning.
]]

require "ISUI/ISPanel"
require "ISUI/ISButton"
require "ISUI/ISLabel"
require "ISUI/ISTickBox"
require "ISUI/ISTextEntryBox"
require "SuperCheat/SCMain"

SCZombieTab = ISPanel:derive("SCZombieTab")

function SCZombieTab:new(x, y, w, h)
    local o = ISPanel.new(self, x, y, w, h)
    o.background = false
    return o
end

function SCZombieTab:createChildren()
    ISPanel.createChildren(self)

    local x = 20
    local y = 10
    local w = self.width - 40
    local btnH = 26
    local btnW = math.floor((w - 10) / 2)

    -------------------------------------------------
    -- TOGGLES
    -------------------------------------------------
    local lbl = ISLabel:new(x, y, 20, "ZOMBIE TOGGLES", 1, 1, 0.5, 1, UIFont.Medium, true)
    self:addChild(lbl)
    y = y + 22

    self.toggleBox = ISTickBox:new(x, y, w, 20, "", self, self.onToggleChanged)
    self.toggleBox:initialise()
    self.toggleBox:instantiate()
    self.toggleBox:addOption("Zombies Ignore Player (Invisible)")
    self.toggleBox:addOption("Freeze All Zombies (No Movement)")
    self.toggleBox:addOption("Safe Zone Bubble (Kill zombies entering radius)")
    self:addChild(self.toggleBox)

    -- Safe zone radius - position relative to tickbox height
    local toggleEnd = y + self.toggleBox:getHeight()
    local radLbl = ISLabel:new(x + 320, toggleEnd - 22, 20, "Radius:", 1, 1, 1, 1, UIFont.Small, true)
    self:addChild(radLbl)
    self.radiusEntry = ISTextEntryBox:new(tostring(SuperCheat.safeBubbleRadius or 30), x + 370, toggleEnd - 24, 40, 20)
    self.radiusEntry:initialise(); self.radiusEntry:instantiate()
    self:addChild(self.radiusEntry)
    local setRadBtn = ISButton:new(x + 416, toggleEnd - 24, 40, 20, "Set", self, self.onSetRadius)
    setRadBtn:initialise(); setRadBtn:instantiate()
    self:addChild(setRadBtn)

    y = toggleEnd + 8

    -------------------------------------------------
    -- KILL / REMOVE
    -------------------------------------------------
    local lbl2 = ISLabel:new(x, y, 20, "KILL & REMOVE", 1, 1, 0.5, 1, UIFont.Medium, true)
    self:addChild(lbl2)
    y = y + 22

    local qBtnW = math.floor((w - 30) / 4)

    local killNearBtn = ISButton:new(x, y, qBtnW, btnH, "Kill Nearby", self, self.onKillNearby)
    killNearBtn:initialise(); killNearBtn:instantiate()
    killNearBtn.borderColor = {r=0.8, g=0.4, b=0.4, a=1}
    self:addChild(killNearBtn)

    local killAllBtn = ISButton:new(x + qBtnW + 10, y, qBtnW, btnH, "Kill All Loaded", self, self.onKillAll)
    killAllBtn:initialise(); killAllBtn:instantiate()
    killAllBtn.borderColor = {r=0.8, g=0.2, b=0.2, a=1}
    self:addChild(killAllBtn)

    local removeNearBtn = ISButton:new(x + (qBtnW + 10) * 2, y, qBtnW, btnH, "Remove Nearby", self, self.onRemoveNearby)
    removeNearBtn:initialise(); removeNearBtn:instantiate()
    self:addChild(removeNearBtn)

    local removeBodiesBtn = ISButton:new(x + (qBtnW + 10) * 3, y, qBtnW, btnH, "Remove Bodies", self, self.onRemoveBodies)
    removeBodiesBtn:initialise(); removeBodiesBtn:instantiate()
    self:addChild(removeBodiesBtn)
    y = y + btnH + 8

    -------------------------------------------------
    -- SPAWN ZOMBIES
    -------------------------------------------------
    local lbl3 = ISLabel:new(x, y, 20, "SPAWN ZOMBIES", 1, 1, 0.5, 1, UIFont.Medium, true)
    self:addChild(lbl3)
    y = y + 22

    local cntLbl = ISLabel:new(x, y + 3, 20, "Count:", 1, 1, 1, 1, UIFont.Small, true)
    self:addChild(cntLbl)
    self.spawnCountEntry = ISTextEntryBox:new("1", x + 48, y, 40, 22)
    self.spawnCountEntry:initialise(); self.spawnCountEntry:instantiate()
    self:addChild(self.spawnCountEntry)

    local distLbl = ISLabel:new(x + 96, y + 3, 20, "Dist:", 1, 1, 1, 1, UIFont.Small, true)
    self:addChild(distLbl)
    self.spawnDistEntry = ISTextEntryBox:new("5", x + 128, y, 30, 22)
    self.spawnDistEntry:initialise(); self.spawnDistEntry:instantiate()
    self:addChild(self.spawnDistEntry)

    local spawnBtn = ISButton:new(x + 166, y, 80, 22, "Spawn", self, self.onSpawnZombies)
    spawnBtn:initialise(); spawnBtn:instantiate()
    spawnBtn.borderColor = {r=0.8, g=0.4, b=0.4, a=1}
    self:addChild(spawnBtn)

    -- Paint-brush spawn mode
    local paintBtn = ISButton:new(x + 254, y, 120, 22, "Paint Brush Mode", self, self.onTogglePaintMode)
    paintBtn:initialise(); paintBtn:instantiate()
    paintBtn.borderColor = {r=0.8, g=0.6, b=0.2, a=1}
    self:addChild(paintBtn)
    self.paintBtn = paintBtn

    -- Quick spawn buttons (next row)
    y = y + 26
    local qx = x
    local quickSpawns = {{"x10", 10}, {"x50", 50}, {"x100", 100}}
    for _, qs in ipairs(quickSpawns) do
        local btn = ISButton:new(qx, y, 50, 22, qs[1], self, self.onQuickSpawn)
        btn:initialise(); btn:instantiate()
        btn.spawnCount = qs[2]
        btn.borderColor = {r=0.8, g=0.4, b=0.4, a=1}
        self:addChild(btn)
        qx = qx + 56
    end
    y = y + 30

    -------------------------------------------------
    -- ZOMBIE MANIPULATION
    -------------------------------------------------
    local lbl4 = ISLabel:new(x, y, 20, "ZOMBIE MANIPULATION", 1, 1, 0.5, 1, UIFont.Medium, true)
    self:addChild(lbl4)
    y = y + 22

    local mBtnW = math.floor((w - 20) / 3)

    local crawlerBtn = ISButton:new(x, y, mBtnW, btnH, "Convert to Crawlers", self, self.onConvertCrawlers)
    crawlerBtn:initialise(); crawlerBtn:instantiate()
    self:addChild(crawlerBtn)

    local sprintBtn = ISButton:new(x + mBtnW + 10, y, mBtnW, btnH, "Make Sprinters", self, self.onMakeSprinters)
    sprintBtn:initialise(); sprintBtn:instantiate()
    sprintBtn.borderColor = {r=0.8, g=0.4, b=0.4, a=1}
    self:addChild(sprintBtn)

    local shamblerBtn = ISButton:new(x + (mBtnW + 10) * 2, y, mBtnW, btnH, "Make Shamblers", self, self.onMakeShamblers)
    shamblerBtn:initialise(); shamblerBtn:instantiate()
    self:addChild(shamblerBtn)
    y = y + btnH + 4

    local weakBtn = ISButton:new(x, y, mBtnW, btnH, "Weaken Nearby (10%HP)", self, self.onWeakenNearby)
    weakBtn:initialise(); weakBtn:instantiate()
    self:addChild(weakBtn)

    local lureBtn = ISButton:new(x + mBtnW + 10, y, mBtnW, btnH, "Lure to Player", self, self.onLureToPlayer)
    lureBtn:initialise(); lureBtn:instantiate()
    self:addChild(lureBtn)

    local scatterBtn = ISButton:new(x + (mBtnW + 10) * 2, y, mBtnW, btnH, "Scatter Away", self, self.onScatterAway)
    scatterBtn:initialise(); scatterBtn:instantiate()
    self:addChild(scatterBtn)
    y = y + btnH + 8

    -------------------------------------------------
    -- ANIMAL SPAWNING
    -------------------------------------------------
    local lbl5a = ISLabel:new(x, y, 20, "ANIMAL SPAWNING", 1, 1, 0.5, 1, UIFont.Medium, true)
    self:addChild(lbl5a)
    y = y + 22

    local animalTypes = {"rabbit", "deer", "stag", "chicken", "cow", "pig", "sheep", "squirrel", "rat", "bird"}
    self.animalTypes = animalTypes

    local atLbl = ISLabel:new(x, y + 3, 20, "Type:", 1, 1, 1, 1, UIFont.Small, true)
    self:addChild(atLbl)

    self.animalList = ISScrollingListBox:new(x + 40, y, 180, 80)
    self.animalList:initialise(); self.animalList:instantiate()
    self.animalList.drawBorder = true
    self.animalList.backgroundColor = {r=0, g=0, b=0, a=0.5}
    self.animalList.itemheight = 18
    for _, at in ipairs(animalTypes) do
        self.animalList:addItem(at, at)
    end
    self.animalList.selected = 1
    self:addChild(self.animalList)

    -- Animal controls to the right of the list
    local acx = x + 230
    local acy = y

    local acntLbl = ISLabel:new(acx, acy + 3, 20, "Count:", 1, 1, 1, 1, UIFont.Small, true)
    self:addChild(acntLbl)
    self.animalCountEntry = ISTextEntryBox:new("1", acx + 48, acy, 30, 22)
    self.animalCountEntry:initialise(); self.animalCountEntry:instantiate()
    self:addChild(self.animalCountEntry)

    local adistLbl = ISLabel:new(acx + 86, acy + 3, 20, "Dist:", 1, 1, 1, 1, UIFont.Small, true)
    self:addChild(adistLbl)
    self.animalDistEntry = ISTextEntryBox:new("5", acx + 118, acy, 30, 22)
    self.animalDistEntry:initialise(); self.animalDistEntry:instantiate()
    self:addChild(self.animalDistEntry)
    acy = acy + 26

    local spawnAnimalBtn = ISButton:new(acx, acy, 100, 22, "Spawn Animals", self, self.onSpawnAnimals)
    spawnAnimalBtn:initialise(); spawnAnimalBtn:instantiate()
    spawnAnimalBtn.borderColor = {r=0.4, g=0.8, b=0.4, a=1}
    self:addChild(spawnAnimalBtn)

    local animalPaintBtn = ISButton:new(acx + 106, acy, 100, 22, "Animal Brush", self, self.onToggleAnimalPaint)
    animalPaintBtn:initialise(); animalPaintBtn:instantiate()
    animalPaintBtn.borderColor = {r=0.8, g=0.6, b=0.2, a=1}
    self:addChild(animalPaintBtn)
    self.animalPaintBtn = animalPaintBtn
    acy = acy + 26

    local removeAnimalsBtn = ISButton:new(acx, acy, 206, 22, "Remove All Nearby Animals", self, self.onRemoveAnimals)
    removeAnimalsBtn:initialise(); removeAnimalsBtn:instantiate()
    removeAnimalsBtn.borderColor = {r=0.8, g=0.4, b=0.4, a=1}
    self:addChild(removeAnimalsBtn)

    y = y + 86

    -------------------------------------------------
    -- HORDE DIRECTOR
    -------------------------------------------------
    local lbl5b = ISLabel:new(x, y, 20, "HORDE DIRECTOR", 1, 1, 0.5, 1, UIFont.Medium, true)
    self:addChild(lbl5b)
    y = y + 22

    local hSizeLbl = ISLabel:new(x, y + 3, 20, "Size:", 1, 1, 1, 1, UIFont.Small, true)
    self:addChild(hSizeLbl)
    self.hordeSizeEntry = ISTextEntryBox:new("50", x + 40, y, 40, 22)
    self.hordeSizeEntry:initialise(); self.hordeSizeEntry:instantiate()
    self:addChild(self.hordeSizeEntry)

    local hDistLbl = ISLabel:new(x + 88, y + 3, 20, "Dist:", 1, 1, 1, 1, UIFont.Small, true)
    self:addChild(hDistLbl)
    self.hordeDistEntry = ISTextEntryBox:new("15", x + 120, y, 30, 22)
    self.hordeDistEntry:initialise(); self.hordeDistEntry:instantiate()
    self:addChild(self.hordeDistEntry)

    local hSpreadLbl = ISLabel:new(x + 158, y + 3, 20, "Spread:", 1, 1, 1, 1, UIFont.Small, true)
    self:addChild(hSpreadLbl)
    self.hordeSpreadEntry = ISTextEntryBox:new("10", x + 206, y, 30, 22)
    self.hordeSpreadEntry:initialise(); self.hordeSpreadEntry:instantiate()
    self:addChild(self.hordeSpreadEntry)

    local hordeBtn = ISButton:new(x + 244, y, 90, 22, "Spawn Horde", self, self.onSpawnHorde)
    hordeBtn:initialise(); hordeBtn:instantiate()
    hordeBtn.borderColor = {r=0.8, g=0.2, b=0.2, a=1}
    self:addChild(hordeBtn)
    y = y + 26

    -- Horde type row
    local htLbl = ISLabel:new(x, y + 2, 20, "Type:", 1, 1, 1, 1, UIFont.Small, true)
    self:addChild(htLbl)

    local hordeTypes = {
        {"Mixed", "mixed"}, {"Crawlers", "crawler"}, {"Sprinters", "sprinter"},
        {"Ring Around", "ring"}, {"North", "north"}, {"South", "south"},
    }
    self.hordeTypeButtons = {}
    local htx = x + 40
    for _, ht in ipairs(hordeTypes) do
        local htBtn = ISButton:new(htx, y, 65, 20, ht[1], self, self.onSetHordeType)
        htBtn:initialise(); htBtn:instantiate()
        htBtn.hordeType = ht[2]
        if ht[2] == "mixed" then
            htBtn.borderColor = {r=0.4, g=0.8, b=0.4, a=1}
        end
        self:addChild(htBtn)
        table.insert(self.hordeTypeButtons, htBtn)
        htx = htx + 70
    end
    self.selectedHordeType = "mixed"
    y = y + 26

    -------------------------------------------------
    -- STATS
    -------------------------------------------------
    local lbl5 = ISLabel:new(x, y, 20, "ZOMBIE COUNT", 1, 1, 0.5, 1, UIFont.Medium, true)
    self:addChild(lbl5)
    y = y + 22

    self.countLabel = ISLabel:new(x, y, 20, "Loaded: ... | Nearby: ...", 1, 1, 1, 1, UIFont.Small, true)
    self:addChild(self.countLabel)
end

-------------------------------------------------
-- Callbacks
-------------------------------------------------
function SCZombieTab:onToggleChanged(index, selected)
    if index == 1 then
        SuperCheat.setToggle("zombiesIgnore", selected)
    elseif index == 2 then
        SuperCheat.setToggle("zombieFreeze", selected)
    elseif index == 3 then
        SuperCheat.setToggle("safeBubble", selected)
    end
end

function SCZombieTab:onSetRadius()
    local val = tonumber(self.radiusEntry:getText()) or 30
    val = math.max(5, math.min(200, val))
    SuperCheat.safeBubbleRadius = val
    self.radiusEntry:setText(tostring(val))
end

function SCZombieTab:onKillNearby()
    local player = getPlayer()
    local cell = getCell()
    if not player or not cell then return end
    local px, py = player:getX(), player:getY()
    local zombies = cell:getZombieList()
    for i = zombies:size() - 1, 0, -1 do
        local z = zombies:get(i)
        if z and not z:isDead() then
            local dx = z:getX() - px
            local dy = z:getY() - py
            if (dx * dx + dy * dy) <= 2500 then
                z:removeFromWorld()
                z:removeFromSquare()
            end
        end
    end
end

function SCZombieTab:onKillAll()
    local cell = getCell()
    if not cell then return end
    local zombies = cell:getZombieList()
    for i = zombies:size() - 1, 0, -1 do
        local z = zombies:get(i)
        if z and not z:isDead() then
            z:removeFromWorld()
            z:removeFromSquare()
        end
    end
end

function SCZombieTab:onRemoveNearby()
    local player = getPlayer()
    local cell = getCell()
    if not player or not cell then return end
    local px, py = player:getX(), player:getY()
    local zombies = cell:getZombieList()
    for i = zombies:size() - 1, 0, -1 do
        local z = zombies:get(i)
        if z then
            local dx = z:getX() - px
            local dy = z:getY() - py
            if (dx * dx + dy * dy) <= 2500 then
                z:removeFromWorld()
                z:removeFromSquare()
            end
        end
    end
end

function SCZombieTab:onRemoveBodies()
    local cell = getCell()
    if not cell then return end
    local zombies = cell:getZombieList()
    for i = zombies:size() - 1, 0, -1 do
        local z = zombies:get(i)
        if z and z:isDead() then
            z:removeFromWorld()
            z:removeFromSquare()
        end
    end
end

function SCZombieTab:onSpawnZombies()
    local count = tonumber(self.spawnCountEntry:getText()) or 1
    local dist = tonumber(self.spawnDistEntry:getText()) or 5
    count = math.max(1, math.min(500, count))
    dist = math.max(1, math.min(100, dist))
    self:spawnZombiesAtPlayer(count, dist)
end

function SCZombieTab:onQuickSpawn(button)
    local count = button.spawnCount or 10
    local dist = tonumber(self.spawnDistEntry:getText()) or 5
    dist = math.max(1, math.min(100, dist))
    self:spawnZombiesAtPlayer(count, dist)
end

function SCZombieTab:onTogglePaintMode()
    SuperCheat._zombiePaintMode = not SuperCheat._zombiePaintMode
    if self.paintBtn then
        if SuperCheat._zombiePaintMode then
            self.paintBtn.borderColor = {r=0.2, g=0.9, b=0.2, a=1}
            self.paintBtn.title = "Paint: ON (ESC/RClick off)"
        else
            self.paintBtn.borderColor = {r=0.8, g=0.6, b=0.2, a=1}
            self.paintBtn.title = "Paint Brush Mode"
        end
    end
end

function SCZombieTab:spawnZombiesAtPlayer(count, dist)
    local player = getPlayer()
    if not player then return end
    local px, py, pz = player:getX(), player:getY(), player:getZ()
    for i = 1, count do
        local angle = ZombRand(360) * (3.14159 / 180)
        local r = dist + ZombRand(dist)
        local sx = px + math.cos(angle) * r
        local sy = py + math.sin(angle) * r
        local sq = getCell():getGridSquare(math.floor(sx), math.floor(sy), math.floor(pz))
        if sq then
            addZombiesInOutfit(math.floor(sx), math.floor(sy), math.floor(pz), 1, nil, 0)
        end
    end
end

function SCZombieTab:onConvertCrawlers()
    self:manipulateNearby(function(z)
        z:setFallOnFront(true)
        z:knockDown(true)
        z:setCrawler(true)
    end)
end

function SCZombieTab:onMakeSprinters()
    self:manipulateNearby(function(z)
        z:makeInactive(false)
        z:setVariable("bSprinter", true)
        z:setVariable("bMoving", true)
    end)
end

function SCZombieTab:onMakeShamblers()
    self:manipulateNearby(function(z)
        z:setVariable("bSprinter", false)
        z:setCrawler(false)
    end)
end

function SCZombieTab:onWeakenNearby()
    self:manipulateNearby(function(z)
        z:setUseless(true)
    end)
end

function SCZombieTab:onLureToPlayer()
    local player = getPlayer()
    if not player then return end
    self:manipulateNearby(function(z)
        z:pathToLocation(math.floor(player:getX()), math.floor(player:getY()), math.floor(player:getZ()))
        z:setVariable("bMoving", true)
    end)
end

function SCZombieTab:onScatterAway()
    local player = getPlayer()
    if not player then return end
    local px, py = player:getX(), player:getY()
    self:manipulateNearby(function(z)
        local dx = z:getX() - px
        local dy = z:getY() - py
        local len = math.sqrt(dx * dx + dy * dy)
        if len > 0 then
            local nx = dx / len * 30
            local ny = dy / len * 30
            z:setX(z:getX() + nx)
            z:setY(z:getY() + ny)
        end
    end)
end

function SCZombieTab:manipulateNearby(fn)
    local player = getPlayer()
    local cell = getCell()
    if not player or not cell then return end
    local px, py = player:getX(), player:getY()
    local zombies = cell:getZombieList()
    for i = zombies:size() - 1, 0, -1 do
        local z = zombies:get(i)
        if z and not z:isDead() then
            local dx = z:getX() - px
            local dy = z:getY() - py
            if (dx * dx + dy * dy) <= 2500 then
                fn(z)
            end
        end
    end
end

-------------------------------------------------
-- Animal Spawning Callbacks
-------------------------------------------------
function SCZombieTab:getSelectedAnimalType()
    if self.animalList and self.animalList.items and self.animalList.selected then
        local item = self.animalList.items[self.animalList.selected]
        if item then return item.item end
    end
    return "rabbit"
end

function SCZombieTab:onSpawnAnimals()
    local player = getPlayer()
    if not player then return end
    local count = tonumber(self.animalCountEntry:getText()) or 1
    local dist = tonumber(self.animalDistEntry:getText()) or 5
    count = math.max(1, math.min(100, count))
    dist = math.max(1, math.min(50, dist))
    local animalType = self:getSelectedAnimalType()
    local px, py, pz = player:getX(), player:getY(), player:getZ()
    for i = 1, count do
        local angle = ZombRand(360) * (3.14159 / 180)
        local r = dist + ZombRand(dist)
        local sx = math.floor(px + math.cos(angle) * r)
        local sy = math.floor(py + math.sin(angle) * r)
        pcall(function()
            addZombiesInOutfit(sx, sy, math.floor(pz), 0, animalType, 0)
        end)
    end
end

function SCZombieTab:onToggleAnimalPaint()
    SuperCheat._animalPaintMode = not SuperCheat._animalPaintMode
    SuperCheat._animalType = self:getSelectedAnimalType()
end

function SCZombieTab:onRemoveAnimals()
    local player = getPlayer()
    local cell = getCell()
    if not player or not cell then return end
    -- Try to remove animals from nearby squares
    local px, py, pz = math.floor(player:getX()), math.floor(player:getY()), math.floor(player:getZ())
    pcall(function()
        for dx = -50, 50 do
            for dy = -50, 50 do
                local sq = cell:getGridSquare(px + dx, py + dy, pz)
                if sq then
                    local movingObjects = sq:getStaticMovingObjects()
                    if movingObjects then
                        for i = movingObjects:size() - 1, 0, -1 do
                            local obj = movingObjects:get(i)
                            if obj and instanceof(obj, "IsoAnimal") then
                                obj:removeFromWorld()
                                obj:removeFromSquare()
                            end
                        end
                    end
                end
            end
        end
    end)
end

-------------------------------------------------
-- Horde Director
-------------------------------------------------
function SCZombieTab:onSetHordeType(button)
    self.selectedHordeType = button.hordeType or "mixed"
    -- Rebuild buttons if they exist
    if self.hordeTypeButtons then
        for _, btn in ipairs(self.hordeTypeButtons) do
            if btn.hordeType == self.selectedHordeType then
                btn.borderColor = {r=0.4, g=0.8, b=0.4, a=1}
            else
                btn.borderColor = {r=0.4, g=0.4, b=0.4, a=1}
            end
        end
    end
end

function SCZombieTab:onSpawnHorde()
    local player = getPlayer()
    if not player then return end
    local size = tonumber(self.hordeSizeEntry:getText()) or 50
    local dist = tonumber(self.hordeDistEntry:getText()) or 15
    local spread = tonumber(self.hordeSpreadEntry:getText()) or 10
    size = math.max(1, math.min(500, size))
    dist = math.max(5, math.min(100, dist))
    spread = math.max(1, math.min(50, spread))

    local px, py, pz = player:getX(), player:getY(), math.floor(player:getZ())
    local hType = self.selectedHordeType or "mixed"

    for i = 1, size do
        local sx, sy
        if hType == "ring" then
            local angle = (i / size) * 2 * 3.14159
            sx = math.floor(px + math.cos(angle) * dist)
            sy = math.floor(py + math.sin(angle) * dist)
        elseif hType == "north" then
            sx = math.floor(px + ZombRand(spread * 2 + 1) - spread)
            sy = math.floor(py - dist - ZombRand(spread))
        elseif hType == "south" then
            sx = math.floor(px + ZombRand(spread * 2 + 1) - spread)
            sy = math.floor(py + dist + ZombRand(spread))
        else
            -- mixed, default scatter
            local angle = ZombRand(360) * (3.14159 / 180)
            local r = dist + ZombRand(spread)
            sx = math.floor(px + math.cos(angle) * r)
            sy = math.floor(py + math.sin(angle) * r)
        end
        local sq = getCell():getGridSquare(sx, sy, pz)
        if sq then
            addZombiesInOutfit(sx, sy, pz, 1, nil, 0)
        end
    end

    -- Post-spawn manipulation for crawler/sprinter types
    if hType == "crawler" or hType == "sprinter" then
        -- Delay briefly so zombies exist, then manipulate
        SuperCheat._pendingHordeManip = {type = hType, tick = 0}
    end
end

-- Update zombie count periodically
function SCZombieTab:prerender()
    ISPanel.prerender(self)
    self._tick = (self._tick or 0) + 1
    -- Sync toggles on first render
    if not self._synced then
        self._synced = true
        self.toggleBox:setSelected(1, SuperCheat.toggles.zombiesIgnore == true)
        self.toggleBox:setSelected(2, SuperCheat.toggles.zombieFreeze == true)
        self.toggleBox:setSelected(3, SuperCheat.toggles.safeBubble == true)
    end
    -- Keep paint button visual in sync (handles external cancel via Escape/RClick)
    if self.paintBtn then
        if SuperCheat._zombiePaintMode then
            self.paintBtn.borderColor = {r=0.2, g=0.9, b=0.2, a=1}
            self.paintBtn.title = "Paint: ON (ESC/RClick off)"
        else
            self.paintBtn.borderColor = {r=0.8, g=0.6, b=0.2, a=1}
            self.paintBtn.title = "Paint Brush Mode"
        end
    end
    -- Keep animal paint button visual in sync
    if self.animalPaintBtn then
        if SuperCheat._animalPaintMode then
            self.animalPaintBtn.borderColor = {r=0.2, g=0.9, b=0.2, a=1}
            self.animalPaintBtn.title = "Brush: ON (ESC off)"
        else
            self.animalPaintBtn.borderColor = {r=0.8, g=0.6, b=0.2, a=1}
            self.animalPaintBtn.title = "Animal Brush"
        end
    end
    if self._tick % 60 == 0 and self.countLabel then
        -- Handle pending horde manipulation (crawler/sprinter conversion)
        if SuperCheat._pendingHordeManip then
            SuperCheat._pendingHordeManip.tick = SuperCheat._pendingHordeManip.tick + 1
            if SuperCheat._pendingHordeManip.tick >= 2 then
                local hType = SuperCheat._pendingHordeManip.type
                self:manipulateNearby(function(z)
                    if hType == "crawler" then
                        z:setFallOnFront(true)
                        z:knockDown(true)
                        z:setCrawler(true)
                    elseif hType == "sprinter" then
                        z:makeInactive(false)
                        z:setVariable("bSprinter", true)
                        z:setVariable("bMoving", true)
                    end
                end)
                SuperCheat._pendingHordeManip = nil
            end
        end

        local cell = getCell()
        if cell then
            local zombies = cell:getZombieList()
            local total = zombies:size()
            local near = 0
            local alive = 0
            local player = getPlayer()
            if player then
                local px, py = player:getX(), player:getY()
                for i = 0, total - 1 do
                    local z = zombies:get(i)
                    if z then
                        if not z:isDead() then alive = alive + 1 end
                        local dx = z:getX() - px
                        local dy = z:getY() - py
                        if (dx * dx + dy * dy) <= 2500 then
                            near = near + 1
                        end
                    end
                end
            end
            self.countLabel.name = string.format("Loaded: %d  |  Alive: %d  |  Nearby (50 tiles): %d", total, alive, near)
        end
    end
end

function SCZombieTab:setVisible(visible)
    ISPanel.setVisible(self, visible)
    if visible then self._synced = false end
end
