--[[
    Brine's Cheat Engine - Main Window
    ISCollapsableWindow with ISTabPanel containing all cheat tabs.
]]

require "ISUI/ISCollapsableWindow"
require "ISUI/ISTabPanel"
require "SuperCheat/SCMain"
require "SuperCheat/SCPlayerTab"
require "SuperCheat/SCHealthTab"
require "SuperCheat/SCSkillsTab"
require "SuperCheat/SCItemsTab"
require "SuperCheat/SCCreativeTab"
require "SuperCheat/SCWorldTab"
require "SuperCheat/SCZombieTab"
require "SuperCheat/SCVehicleTab"
require "SuperCheat/SCLuaTab"
require "SuperCheat/SCLocations"
require "SuperCheat/SCAppearanceTab"
require "SuperCheat/SCProfilesTab"
require "SuperCheat/SCLoadoutTab"

SCWindow = ISCollapsableWindow:derive("SCWindow")

function SCWindow:new(x, y, w, h)
    local o = ISCollapsableWindow.new(self, x, y, w, h)
    o.title = "Brine's Cheat Engine"
    o.resizable = false
    o.pinButton = false
    return o
end

function SCWindow:createChildren()
    ISCollapsableWindow.createChildren(self)

    local y = self:titleBarHeight()
    local w = self.width
    local h = self.height - y

    self.tabs = ISTabPanel:new(0, y, w, h)
    self.tabs:initialise()
    self:addChild(self.tabs)

    local tabH = h - self.tabs.tabHeight - 4

    local playerTab = SCPlayerTab:new(0, 0, w, tabH)
    playerTab:initialise()
    self.tabs:addView("Player", playerTab)

    local healthTab = SCHealthTab:new(0, 0, w, tabH)
    healthTab:initialise()
    self.tabs:addView("Health", healthTab)

    local skillsTab = SCSkillsTab:new(0, 0, w, tabH)
    skillsTab:initialise()
    self.tabs:addView("Skills", skillsTab)

    local itemsTab = SCItemsTab:new(0, 0, w, tabH)
    itemsTab:initialise()
    self.tabs:addView("Items", itemsTab)

    local creativeTab = SCCreativeTab:new(0, 0, w, tabH)
    creativeTab:initialise()
    self.tabs:addView("Creative", creativeTab)

    local worldTab = SCWorldTab:new(0, 0, w, tabH)
    worldTab:initialise()
    self.tabs:addView("World", worldTab)

    local zombieTab = SCZombieTab:new(0, 0, w, tabH)
    zombieTab:initialise()
    self.tabs:addView("Zombies", zombieTab)

    local vehicleTab = SCVehicleTab:new(0, 0, w, tabH)
    vehicleTab:initialise()
    self.tabs:addView("Vehicle", vehicleTab)

    local appearanceTab = SCAppearanceTab:new(0, 0, w, tabH)
    appearanceTab:initialise()
    self.tabs:addView("Appearance", appearanceTab)

    local profilesTab = SCProfilesTab:new(0, 0, w, tabH)
    profilesTab:initialise()
    self.tabs:addView("Profiles", profilesTab)

    local loadoutTab = SCLoadoutTab:new(0, 0, w, tabH)
    loadoutTab:initialise()
    self.tabs:addView("Loadout", loadoutTab)

    local luaTab = SCLuaTab:new(0, 0, w, tabH)
    luaTab:initialise()
    self.tabs:addView("Lua", luaTab)
end

function SCWindow:close()
    self:setVisible(false)
    self:removeFromUIManager()
end
