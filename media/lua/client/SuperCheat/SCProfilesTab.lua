--[[
    Brine's Cheat Engine - Profiles Tab
    Save/load named cheat toggle configurations to disk.
    Includes built-in presets and user-created profiles.
]]

require "ISUI/ISPanel"
require "ISUI/ISButton"
require "ISUI/ISLabel"
require "ISUI/ISTextEntryBox"
require "ISUI/ISScrollingListBox"
require "SuperCheat/SCMain"

SCProfilesTab = ISPanel:derive("SCProfilesTab")

-- Built-in presets
SCProfilesTab.builtInPresets = {
    {
        name = "Combat God",
        desc = "Full combat supremacy",
        toggles = {
            godMode = true, infiniteStamina = true, infiniteAmmo = true,
            oneHitKill = true, infiniteDurability = true, noRecoil = true,
            noPain = true, preventDeath = true,
        },
    },
    {
        name = "Explorer",
        desc = "Fast, invisible, no-clip scouting",
        toggles = {
            ghostMode = true, speedBoost = true, invisible = true,
            nightVision = true, unlimitedCarry = true, infiniteStamina = true,
            noHunger = true, noThirst = true, noFatigue = true,
        },
    },
    {
        name = "Builder",
        desc = "Creative building with no limits",
        toggles = {
            freeBuild = true, infinitePower = true, infiniteWater = true,
            unlimitedCarry = true, noHunger = true, noThirst = true,
            noFatigue = true, instantActions = true,
        },
    },
    {
        name = "Driver",
        desc = "Indestructible vehicle cruising",
        toggles = {
            infiniteFuel = true, vehicleGodMode = true, mechanicsCheat = true,
            godMode = true,
        },
    },
    {
        name = "Zombie Warden",
        desc = "Safe zombie observation",
        toggles = {
            zombiesIgnore = true, godMode = true, nightVision = true,
            speedBoost = true,
        },
    },
    {
        name = "Survival Lite",
        desc = "Gentle survival with safety net",
        toggles = {
            preventDeath = true, infiniteStamina = true, noPain = true,
            noStress = true,
        },
    },
    {
        name = "Fly Mode",
        desc = "Full flight with scouting",
        toggles = {
            flyMode = true, invisible = true, nightVision = true,
            infiniteStamina = true,
        },
    },
    {
        name = "All Off",
        desc = "Disable every toggle",
        toggles = {},
        allOff = true,
    },
}

function SCProfilesTab:new(x, y, w, h)
    local o = ISPanel.new(self, x, y, w, h)
    o.background = false
    return o
end

function SCProfilesTab:createChildren()
    ISPanel.createChildren(self)

    local x = 20
    local y = 10
    local w = self.width - 40
    local btnH = 24

    -------------------------------------------------
    -- PRESETS
    -------------------------------------------------
    local lbl = ISLabel:new(x, y, 20, "QUICK PRESETS", 1, 1, 0.5, 1, UIFont.Medium, true)
    self:addChild(lbl)
    y = y + 22

    local pBtnW = math.floor((w - 30) / 4)
    local col = 0
    for _, preset in ipairs(SCProfilesTab.builtInPresets) do
        local bx = x + col * (pBtnW + 10)
        local btn = ISButton:new(bx, y, pBtnW, btnH, preset.name, self, self.onActivatePreset)
        btn:initialise(); btn:instantiate()
        btn.presetData = preset
        if preset.allOff then
            btn.borderColor = {r=0.8, g=0.4, b=0.4, a=1}
        else
            btn.borderColor = {r=0.4, g=0.6, b=0.8, a=1}
        end
        self:addChild(btn)
        col = col + 1
        if col >= 4 then
            col = 0
            y = y + btnH + 3
        end
    end
    if col > 0 then y = y + btnH + 3 end
    y = y + 6

    -------------------------------------------------
    -- SAVED PROFILES
    -------------------------------------------------
    local lbl2 = ISLabel:new(x, y, 20, "SAVED PROFILES", 1, 1, 0.5, 1, UIFont.Medium, true)
    self:addChild(lbl2)
    y = y + 22

    -- Profile name entry
    local nameLbl = ISLabel:new(x, y + 3, 20, "Name:", 1, 1, 1, 1, UIFont.Small, true)
    self:addChild(nameLbl)
    self.profileNameEntry = ISTextEntryBox:new("", x + 48, y, w - 310, 22)
    self.profileNameEntry:initialise(); self.profileNameEntry:instantiate()
    self:addChild(self.profileNameEntry)

    local saveBtn = ISButton:new(x + w - 255, y, 80, 22, "Save Current", self, self.onSaveProfile)
    saveBtn:initialise(); saveBtn:instantiate()
    saveBtn.borderColor = {r=0.4, g=0.8, b=0.4, a=1}
    self:addChild(saveBtn)

    local loadBtn = ISButton:new(x + w - 170, y, 80, 22, "Load Selected", self, self.onLoadProfile)
    loadBtn:initialise(); loadBtn:instantiate()
    loadBtn.borderColor = {r=0.4, g=0.6, b=0.8, a=1}
    self:addChild(loadBtn)

    local deleteBtn = ISButton:new(x + w - 85, y, 85, 22, "Delete Selected", self, self.onDeleteProfile)
    deleteBtn:initialise(); deleteBtn:instantiate()
    deleteBtn.borderColor = {r=0.8, g=0.4, b=0.4, a=1}
    self:addChild(deleteBtn)
    y = y + 28

    local profileListH = 120
    self.profileList = ISScrollingListBox:new(x, y, w, profileListH)
    self.profileList:initialise(); self.profileList:instantiate()
    self.profileList.drawBorder = true
    self.profileList.backgroundColor = {r=0, g=0, b=0, a=0.5}
    self.profileList.itemheight = 20
    self:addChild(self.profileList)
    y = y + profileListH + 8

    -------------------------------------------------
    -- CURRENT TOGGLE STATUS
    -------------------------------------------------
    local lbl3 = ISLabel:new(x, y, 20, "CURRENT TOGGLE STATUS", 1, 1, 0.5, 1, UIFont.Medium, true)
    self:addChild(lbl3)
    y = y + 22

    local statusH = math.max(self.height - y - 30, 60)
    self.statusList = ISScrollingListBox:new(x, y, w, statusH)
    self.statusList:initialise(); self.statusList:instantiate()
    self.statusList.drawBorder = true
    self.statusList.backgroundColor = {r=0, g=0, b=0, a=0.5}
    self.statusList.itemheight = 18
    self:addChild(self.statusList)
    y = y + statusH + 4

    self.activeLabel = ISLabel:new(x, self.height - 24, 20, "Active toggles: 0", 0.7, 0.7, 0.7, 1, UIFont.Small, true)
    self:addChild(self.activeLabel)

    self.profilesLoaded = false
end

-------------------------------------------------
-- Preset Activation
-------------------------------------------------
function SCProfilesTab:onActivatePreset(button)
    local preset = button.presetData
    if not preset then return end

    if preset.allOff then
        -- Turn everything off
        for name, _ in pairs(SuperCheat.toggles) do
            SuperCheat.setToggle(name, false)
        end
    else
        -- First disable all, then enable preset toggles
        for name, _ in pairs(SuperCheat.toggles) do
            SuperCheat.setToggle(name, false)
        end
        for name, val in pairs(preset.toggles) do
            SuperCheat.setToggle(name, val)
        end
    end
    self:refreshStatusList()
end

-------------------------------------------------
-- Profile Save/Load/Delete
-------------------------------------------------
function SCProfilesTab:getSaveFilePath()
    return "BCE_Profiles.lua"
end

function SCProfilesTab:saveProfilesToDisk()
    local path = self:getSaveFilePath()
    local file = getFileWriter(path, true, false)
    if not file then return end
    file:write("return {\n")
    for _, profile in ipairs(SuperCheat.cheatProfiles or {}) do
        file:write("  {\n")
        file:write(string.format("    name = %q,\n", profile.name))
        file:write("    toggles = {\n")
        for k, v in pairs(profile.toggles) do
            if v then
                file:write(string.format("      %s = true,\n", k))
            end
        end
        file:write("    },\n")
        file:write("  },\n")
    end
    file:write("}\n")
    file:close()
end

function SCProfilesTab:loadProfilesFromDisk()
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
            SuperCheat.cheatProfiles = data
        end
    end
end

function SCProfilesTab:onSaveProfile()
    local name = self.profileNameEntry:getText() or ""
    if name == "" then return end

    if not SuperCheat.cheatProfiles then
        SuperCheat.cheatProfiles = {}
    end

    -- Capture current toggle states
    local toggleSnapshot = {}
    for k, v in pairs(SuperCheat.toggles) do
        if v then
            toggleSnapshot[k] = true
        end
    end

    -- Check if profile name exists, replace it
    local found = false
    for i, p in ipairs(SuperCheat.cheatProfiles) do
        if p.name == name then
            SuperCheat.cheatProfiles[i].toggles = toggleSnapshot
            found = true
            break
        end
    end
    if not found then
        table.insert(SuperCheat.cheatProfiles, {name = name, toggles = toggleSnapshot})
    end

    self:saveProfilesToDisk()
    self:refreshProfileList()
end

function SCProfilesTab:onLoadProfile()
    local idx = self.profileList.selected
    if not idx or idx < 1 or not self.profileList.items[idx] then return end
    local profile = self.profileList.items[idx].item
    if not profile then return end

    -- Disable all toggles first
    for name, _ in pairs(SuperCheat.toggles) do
        SuperCheat.setToggle(name, false)
    end

    -- Enable profile toggles
    for name, val in pairs(profile.toggles) do
        if val then
            SuperCheat.setToggle(name, true)
        end
    end

    self:refreshStatusList()
end

function SCProfilesTab:onDeleteProfile()
    local idx = self.profileList.selected
    if not idx or idx < 1 or not self.profileList.items[idx] then return end
    local profile = self.profileList.items[idx].item
    if not profile then return end

    if SuperCheat.cheatProfiles then
        for i, p in ipairs(SuperCheat.cheatProfiles) do
            if p.name == profile.name then
                table.remove(SuperCheat.cheatProfiles, i)
                break
            end
        end
    end

    self:saveProfilesToDisk()
    self:refreshProfileList()
end

-------------------------------------------------
-- List Refresh
-------------------------------------------------
function SCProfilesTab:refreshProfileList()
    self.profileList:clear()
    if not SuperCheat.cheatProfiles then return end
    for _, profile in ipairs(SuperCheat.cheatProfiles) do
        local activeCount = 0
        for _, v in pairs(profile.toggles) do
            if v then activeCount = activeCount + 1 end
        end
        local display = string.format("%s  (%d toggles)", profile.name, activeCount)
        self.profileList:addItem(display, profile)
    end
end

function SCProfilesTab:refreshStatusList()
    self.statusList:clear()
    local activeCount = 0
    -- Sort toggle names for consistent display
    local sorted = {}
    for name, _ in pairs(SuperCheat.toggles) do
        table.insert(sorted, name)
    end
    table.sort(sorted)

    for _, name in ipairs(sorted) do
        local val = SuperCheat.toggles[name]
        local status = val and "ON" or "off"
        local display = string.format("  %s  %s", val and "[ON]" or "[  ]", name)
        self.statusList:addItem(display, {name = name, active = val})
    end

    for _, name in ipairs(sorted) do
        if SuperCheat.toggles[name] then activeCount = activeCount + 1 end
    end
    if self.activeLabel then
        self.activeLabel.name = string.format("Active toggles: %d / %d", activeCount, #sorted)
    end
end

-------------------------------------------------
-- Live Update
-------------------------------------------------
function SCProfilesTab:prerender()
    ISPanel.prerender(self)
    if not self.profilesLoaded then
        self.profilesLoaded = true
        SuperCheat.cheatProfiles = SuperCheat.cheatProfiles or {}
        self:loadProfilesFromDisk()
        self:refreshProfileList()
        self:refreshStatusList()
    end
    self._tick = (self._tick or 0) + 1
    if self._tick % 60 == 0 then
        self:refreshStatusList()
    end
end

function SCProfilesTab:setVisible(visible)
    ISPanel.setVisible(self, visible)
    if visible then
        self:refreshStatusList()
        self:refreshProfileList()
    end
end
