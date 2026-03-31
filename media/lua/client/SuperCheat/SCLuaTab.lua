--[[
    Brine's Cheat Engine - Lua Interpreter Tab
    Execute arbitrary Lua code in-game with output display.
]]

require "ISUI/ISPanel"
require "ISUI/ISButton"
require "ISUI/ISLabel"
require "ISUI/ISTextEntryBox"
require "ISUI/ISScrollingListBox"

SCLuaTab = ISPanel:derive("SCLuaTab")

function SCLuaTab:initialise()
    ISPanel.initialise(self)
    self:createChildren()
end

function SCLuaTab:createChildren()
    local x, y = 15, 15
    local w = self.width - 30
    local btnW = (w - 10) / 3

    -- Header
    self.lbl = ISLabel:new(x, y, 20, "LUA INTERPRETER", 1, 0.85, 0, 1, UIFont.Medium)
    self:addChild(self.lbl)
    y = y + 28

    -- Code entry area (multi-line via ISTextEntryBox)
    self.codeLabel = ISLabel:new(x, y, 18, "Code:", 1, 1, 1, 0.8, UIFont.Small)
    self:addChild(self.codeLabel)
    y = y + 20

    local codeH = 200
    self.codeEntry = ISTextEntryBox:new("", x, y, w, codeH)
    self.codeEntry:initialise()
    self.codeEntry:instantiate()
    self.codeEntry.font = UIFont.NewSmall
    self:addChild(self.codeEntry)
    y = y + codeH + 10

    -- Buttons row
    self.runBtn = ISButton:new(x, y, btnW, 28, "Run", self, SCLuaTab.onRun)
    self.runBtn:initialise()
    self.runBtn:instantiate()
    self.runBtn.backgroundColor = {r = 0.1, g = 0.5, b = 0.1, a = 0.8}
    self.runBtn.borderColor = {r = 0.3, g = 0.8, b = 0.3, a = 1}
    self:addChild(self.runBtn)

    self.clearBtn = ISButton:new(x + btnW + 5, y, btnW, 28, "Clear Output", self, SCLuaTab.onClearOutput)
    self.clearBtn:initialise()
    self.clearBtn:instantiate()
    self:addChild(self.clearBtn)

    self.clearCodeBtn = ISButton:new(x + (btnW + 5) * 2, y, btnW, 28, "Clear Code", self, SCLuaTab.onClearCode)
    self.clearCodeBtn:initialise()
    self.clearCodeBtn:instantiate()
    self:addChild(self.clearCodeBtn)
    y = y + 38

    -- Output area
    self.outputLabel = ISLabel:new(x, y, 18, "Output:", 1, 1, 1, 0.8, UIFont.Small)
    self:addChild(self.outputLabel)
    y = y + 20

    local outputH = self.height - y - 15
    if outputH < 100 then outputH = 100 end
    self.outputList = ISScrollingListBox:new(x, y, w, outputH)
    self.outputList:initialise()
    self.outputList:instantiate()
    self.outputList.itemheight = 18
    self.outputList.font = UIFont.NewSmall
    self.outputList.drawBorder = true
    self.outputList.backgroundColor = {r = 0, g = 0, b = 0, a = 0.8}
    self:addChild(self.outputList)

    -- Add welcome message
    self:addOutput("[Brine's Cheat Engine - Lua Console]", 0.5, 1, 0.5)
    self:addOutput("Type Lua code above and press Run.", 0.7, 0.7, 0.7)
    self:addOutput("Use 'getPlayer()' to access your character.", 0.7, 0.7, 0.7)
    self:addOutput("Use 'print(...)' to output values here.", 0.7, 0.7, 0.7)
end

function SCLuaTab:addOutput(text, r, g, b)
    r = r or 1
    g = g or 1
    b = b or 1
    -- Split multi-line output into individual lines
    for line in tostring(text):gmatch("[^\n]+") do
        self.outputList:addItem(line, {r = r, g = g, b = b})
    end
    -- Auto-scroll to bottom
    self.outputList:setYScroll(-(#self.outputList.items * self.outputList.itemheight))
end

function SCLuaTab:onRun()
    local code = self.codeEntry:getInternalText()
    if not code or code == "" then return end

    self:addOutput("> " .. code:gsub("\n", " | "), 0.6, 0.8, 1)

    -- Redirect print to capture output
    local outputLines = {}
    local oldPrint = print
    print = function(...)
        local parts = {}
        for i = 1, select("#", ...) do
            parts[#parts + 1] = tostring(select(i, ...))
        end
        table.insert(outputLines, table.concat(parts, "\t"))
    end

    -- Execute code
    local fn, err = loadstring(code)
    if not fn then
        print = oldPrint
        self:addOutput("Syntax Error: " .. tostring(err), 1, 0.3, 0.3)
        return
    end

    local ok, result = pcall(fn)
    print = oldPrint

    -- Show captured print output
    for _, line in ipairs(outputLines) do
        self:addOutput(line, 0.9, 0.9, 0.9)
    end

    if not ok then
        self:addOutput("Runtime Error: " .. tostring(result), 1, 0.3, 0.3)
    elseif result ~= nil then
        self:addOutput("=> " .. tostring(result), 0.5, 1, 0.5)
    else
        self:addOutput("OK", 0.5, 1, 0.5)
    end
end

function SCLuaTab:onClearOutput()
    self.outputList:clear()
end

function SCLuaTab:onClearCode()
    self.codeEntry:setText("")
end

function SCLuaTab:prerender()
    ISPanel.prerender(self)
    self:drawRect(0, 0, self.width, self.height, 0.9, 0.05, 0.05, 0.08)

    -- Custom render for colored output items
    local list = self.outputList
    if list and list.items then
        for i, item in ipairs(list.items) do
            if item.item and item.item.r then
                item.text = item.text or ""
            end
        end
    end
end

function SCLuaTab:render()
    ISPanel.render(self)

    -- Override list item rendering for colors
    local list = self.outputList
    if list and list.items then
        for _, item in ipairs(list.items) do
            if item.item then
                item.itemcolor = item.item
            end
        end
    end
end

function SCLuaTab:new(x, y, width, height)
    local o = ISPanel:new(x, y, width, height)
    setmetatable(o, self)
    self.__index = self
    return o
end
