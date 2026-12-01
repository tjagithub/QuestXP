local ADDON_NAME, ADDON_NS = ...

local ____modules = {}
local ____moduleCache = {}
local ____originalRequire = require
local function require(file, ...)
    if ____moduleCache[file] then
        return ____moduleCache[file].value
    end
    if ____modules[file] then
        local module = ____modules[file]
        local value = nil
        if (select("#", ...) > 0) then value = module(...) else value = module(file) end
        ____moduleCache[file] = { value = value }
        return value
    else
        if ____originalRequire then
            return ____originalRequire(file)
        else
            error("module '" .. file .. "' not found")
        end
    end
end
____modules = {
["lualib_bundle"] = function(...) 
local function __TS__Class(self)
    local c = {prototype = {}}
    c.prototype.__index = c.prototype
    c.prototype.constructor = c
    return c
end

local function __TS__ClassExtends(target, base)
    target.____super = base
    local staticMetatable = setmetatable({__index = base}, base)
    setmetatable(target, staticMetatable)
    local baseMetatable = getmetatable(base)
    if baseMetatable then
        if type(baseMetatable.__index) == "function" then
            staticMetatable.__index = baseMetatable.__index
        end
        if type(baseMetatable.__newindex) == "function" then
            staticMetatable.__newindex = baseMetatable.__newindex
        end
    end
    setmetatable(target.prototype, base.prototype)
    if type(base.prototype.__index) == "function" then
        target.prototype.__index = base.prototype.__index
    end
    if type(base.prototype.__newindex) == "function" then
        target.prototype.__newindex = base.prototype.__newindex
    end
    if type(base.prototype.__tostring) == "function" then
        target.prototype.__tostring = base.prototype.__tostring
    end
end

local function __TS__New(target, ...)
    local instance = setmetatable({}, target.prototype)
    instance:____constructor(...)
    return instance
end

return {
  __TS__Class = __TS__Class,
  __TS__ClassExtends = __TS__ClassExtends,
  __TS__New = __TS__New
}
 end,
["packages.kit.src.events.registry"] = function(...) 
local ____exports = {}
local handlers = {}
local unitHandlers = {}
local driver
local function run(list, ...)
    if not list then
        return
    end
    local raw = list
    for i = 1, #list do
        raw[i](...)
    end
end
local function dispatch(_frame, event, ...)
    run(handlers[event], ...)
end
local function plus(list, fn)
    local next = {}
    do
        local i = 0
        while i < #list do
            next[i + 1] = list[i + 1]
            i = i + 1
        end
    end
    next[#list + 1] = fn
    return next
end
local function without(list, fn)
    local next = {}
    for ____, h in ipairs(list) do
        if h ~= fn then
            next[#next + 1] = h
        end
    end
    return next
end
____exports.events = {
    on = function(self, event, fn)
        local list = handlers[event]
        if list then
            handlers[event] = plus(list, fn)
            return ____exports.events
        end
        if not driver then
            driver = CreateFrame("Frame")
            driver:SetScript("OnEvent", dispatch)
        end
        handlers[event] = {fn}
        driver:RegisterEvent(event)
        return ____exports.events
    end,
    once = function(self, event, fn)
        local wrapped
        wrapped = function(...)
            ____exports.events:off(event, wrapped)
            fn(...)
        end
        return ____exports.events:on(event, wrapped)
    end,
    off = function(self, event, fn)
        local list = handlers[event]
        if not list then
            return ____exports.events
        end
        local next = without(list, fn)
        handlers[event] = #next > 0 and next or nil
        if #next == 0 then
            if driver ~= nil then
                driver:UnregisterEvent(event)
            end
        end
        return ____exports.events
    end,
    unit = function(self, event, unit, fn)
        local key = (event .. "\0") .. unit
        local list = unitHandlers[key]
        if list then
            unitHandlers[key] = plus(list, fn)
            return ____exports.events
        end
        unitHandlers[key] = {fn}
        local frame = CreateFrame("Frame")
        frame:SetScript(
            "OnEvent",
            function(_f, _e, ...) return run(unitHandlers[key], ...) end
        )
        frame:RegisterUnitEvent(event, unit)
        return ____exports.events
    end
}
return ____exports
 end,
["packages.kit.src.events.index"] = function(...) 
local ____exports = {}
do
    local ____registry = require("packages.kit.src.events.registry")
    ____exports.events = ____registry.events
end
return ____exports
 end,
["packages.kit.src.slash.index"] = function(...) 
local ____exports = {}
function ____exports.slash(id, ...)
    local aliases = {...}
    local commands = {}
    local otherwise
    do
        local i = 0
        while i < #aliases do
            _G[("SLASH_" .. id) .. tostring(i + 1)] = aliases[i + 1]
            i = i + 1
        end
    end
    SlashCmdList[id] = function(msg)
        local name, rest = string.match(msg, "^(%S*)%s*(.-)%s*$")
        local fn = commands[string.lower(name or "")]
        if fn then
            fn(rest or "")
        elseif otherwise then
            otherwise(msg)
        end
    end
    local cmd
    cmd = {
        on = function(self, name, fn)
            commands[string.lower(name)] = fn
            return cmd
        end,
        fallback = function(self, fn)
            otherwise = fn
            return cmd
        end
    }
    return cmd
end
return ____exports
 end,
["packages.kit.src.secret.index"] = function(...) 
local ____exports = {}
--- The value if Lua may read it, otherwise fallback.
function ____exports.readable(value, fallback)
    local ____issecretvalue_result_0
    if issecretvalue(value) then
        ____issecretvalue_result_0 = fallback
    else
        ____issecretvalue_result_0 = value
    end
    return ____issecretvalue_result_0
end
return ____exports
 end,
["packages.kit.src.store.index"] = function(...) 
local ____exports = {}
local ____events = require("packages.kit.src.events.index")
local events = ____events.events
local function fill(target, defaults)
    for key in pairs(defaults) do
        local value = defaults[key]
        if type(value) == "table" and value ~= nil then
            local current = target[key]
            local child = type(current) == "table" and current ~= nil and current or ({})
            fill(child, value)
            target[key] = child
        elseif target[key] == nil then
            target[key] = value
        end
    end
end
--- Binds a SavedVariables global (declared in the TOC) to defaults.
function ____exports.store(savedVariable, defaults)
    local waiting = {}
    local initial = {}
    fill(initial, defaults)
    local loaded = false
    local result
    result = {
        data = initial,
        ready = function(self, fn)
            if loaded then
                fn(result.data)
            else
                waiting[#waiting + 1] = fn
            end
            return result
        end
    }
    events:on(
        "ADDON_LOADED",
        function(name)
            if loaded or name ~= ADDON_NAME then
                return
            end
            local ____G_savedVariable_0 = _G[savedVariable]
            if ____G_savedVariable_0 == nil then
                ____G_savedVariable_0 = {}
            end
            local saved = ____G_savedVariable_0
            fill(saved, defaults)
            _G[savedVariable] = saved
            result.data = saved
            loaded = true
            for ____, fn in ipairs(waiting) do
                fn(result.data)
            end
        end
    )
    return result
end
return ____exports
 end,
["addons.quest-xp.src.xp"] = function(...) 
local ____exports = {}
local ____store = require("packages.kit.src.store.index")
local store = ____store.store
--- XP needed per level, learned from every character that logs in (account-wide).
____exports.db = store("QuestXPDB", {need = {}})
____exports.active = function() return not IsXPUserDisabled() and not GameRulesUtil.IsPlayerAtEffectiveMaxLevel() end
____exports.questXP = function(questID) return GetQuestLogRewardXP(questID) or 0 end
--- Share of the current level's XP, in percent.
____exports.pct = function(xp) return xp / math.max(
    UnitXPMax("player"),
    1
) * 100 end
____exports.pctText = function(xp)
    local p = ____exports.pct(xp)
    return p < 10 and string.format("%.1f%%", p) or string.format(
        "%d%%",
        math.floor(p + 0.5)
    )
end
function ____exports.learn()
    local max = UnitXPMax("player")
    if max > 0 then
        ____exports.db.data.need[UnitLevel("player")] = max
    end
end
function ____exports.totals()
    local ready = 0
    local all = 0
    local entries = C_QuestLog.GetNumQuestLogEntries()
    do
        local i = 1
        while i <= entries do
            local info = C_QuestLog.GetInfo(i)
            if info and not info.isHeader and not info.isHidden and not info.isTask then
                local xp = ____exports.questXP(info.questID)
                all = all + xp
                if C_QuestLog.IsComplete(info.questID) then
                    ready = ready + xp
                end
            end
            i = i + 1
        end
    end
    return {ready = ready, all = all}
end
function ____exports.project(gain)
    local cap = GameRulesUtil.GetEffectiveMaxLevelForPlayer()
    local level = UnitLevel("player")
    local xp = UnitXP("player") + gain
    local need = math.max(
        UnitXPMax("player"),
        1
    )
    local exact = true
    while xp >= need and level < cap do
        xp = xp - need
        level = level + 1
        local known = ____exports.db.data.need[level]
        if known then
            need = known
        else
            exact = false
        end
    end
    if level >= cap then
        return {level = cap, into = 0, exact = exact, capped = true}
    end
    return {level = level, into = xp / need, exact = exact, capped = false}
end
--- "24.3", "~24.3" when a later level's XP is guessed, or "70 (max)".
function ____exports.levelText(p)
    if p.capped then
        return string.format("%d (max)", p.level)
    end
    return string.format(
        "%s%.1f",
        p.exact and "" or "~",
        math.floor((p.level + p.into) * 10) / 10
    )
end
function ____exports.tooltipLines(tt, t)
    local function line(label, xp)
        return tt:AddDoubleLine(
            label,
            string.format(
                "%s XP (%s)  -> %s",
                BreakUpLargeNumbers(xp),
                ____exports.pctText(xp),
                ____exports.levelText(____exports.project(xp))
            ),
            1,
            0.82,
            0,
            1,
            1,
            1
        )
    end
    line("Ready to turn in", t.ready)
    line("All quests", t.all)
end
return ____exports
 end,
["addons.quest-xp.src.bar"] = function(...) 
local ____exports = {}
local ____secret = require("packages.kit.src.secret.index")
local readable = ____secret.readable
local ____xp = require("addons.quest-xp.src.xp")
local active = ____xp.active
local tooltipLines = ____xp.tooltipLines
local overlays = {}
local current = {ready = 0, all = 0}
local function layer(bar, sub, alpha)
    local t = bar.StatusBar:CreateTexture(nil, "BORDER", nil, sub)
    t:SetColorTexture(1, 0.82, 0, alpha)
    t:SetPoint("TOPLEFT")
    t:SetPoint("BOTTOMLEFT")
    t:Hide()
    return t
end
local function stretch(t, width, ratio, gain)
    t:SetWidth(math.max(
        math.min(ratio, 1) * width,
        1
    ))
    t:SetShown(gain > 0)
end
local function paint(o)
    local on = active()
    local max = math.max(
        UnitXPMax("player"),
        1
    )
    local cur = UnitXP("player")
    local width = readable(
        o.bar.StatusBar:GetWidth(),
        0
    )
    stretch(o.all, width, (cur + current.all) / max, on and current.all or 0)
    stretch(o.ready, width, (cur + current.ready) / max, on and current.ready or 0)
end
function ____exports.setTotals(t)
    current = t
    for ____, o in ipairs(overlays) do
        paint(o)
    end
end
function ____exports.hookBars()
    for ____, container in ipairs(StatusTrackingBarManager.barContainers) do
        do
            local __continue9
            repeat
                local bar = container.bars[StatusTrackingBarInfo.BarsEnum.Experience]
                if not bar then
                    __continue9 = true
                    break
                end
                local o = {
                    bar = bar,
                    all = layer(bar, -2, 0.3),
                    ready = layer(bar, -1, 0.6)
                }
                overlays[#overlays + 1] = o
                bar.StatusBar:HookScript(
                    "OnSizeChanged",
                    function() return paint(o) end
                )
                bar:HookScript(
                    "OnEnter",
                    function()
                        if not active() or current.all <= 0 then
                            return
                        end
                        if not GameTooltip:IsShown() then
                            GameTooltip:SetOwner(bar, "ANCHOR_TOP")
                        end
                        GameTooltip:AddLine(" ")
                        GameTooltip:AddLine("Quest XP", 1, 1, 1)
                        tooltipLines(GameTooltip, current)
                        GameTooltip:Show()
                    end
                )
                __continue9 = true
            until true
            if not __continue9 then
                break
            end
        end
    end
end
return ____exports
 end,
["packages.kit.src.ui.region"] = function(...) 
local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local ____exports = {}
____exports.RegionBuilder = __TS__Class()
local RegionBuilder = ____exports.RegionBuilder
RegionBuilder.name = "RegionBuilder"
function RegionBuilder.prototype.____constructor(self, ref)
    self.ref = ref
end
function RegionBuilder.prototype.size(self, width, height)
    if height == nil then
        height = width
    end
    self.ref:SetSize(width, height)
    return self
end
function RegionBuilder.prototype.point(self, point, x, y)
    if x == nil then
        x = 0
    end
    if y == nil then
        y = 0
    end
    self.ref:SetPoint(point, x, y)
    return self
end
function RegionBuilder.prototype.anchor(self, point, relativeTo, relativePoint, x, y)
    if relativePoint == nil then
        relativePoint = point
    end
    if x == nil then
        x = 0
    end
    if y == nil then
        y = 0
    end
    self.ref:SetPoint(
        point,
        relativeTo,
        relativePoint,
        x,
        y
    )
    return self
end
function RegionBuilder.prototype.fill(self, relativeTo)
    self.ref:SetAllPoints(relativeTo or self.ref:GetParent())
    return self
end
function RegionBuilder.prototype.alpha(self, value)
    self.ref:SetAlpha(value)
    return self
end
function RegionBuilder.prototype.shown(self, visible)
    self.ref:SetShown(visible)
    return self
end
function RegionBuilder.prototype.with(self, fn)
    fn(self.ref)
    return self
end
function RegionBuilder.prototype.done(self)
    return self.ref
end
return ____exports
 end,
["packages.kit.src.ui.text"] = function(...) 
local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local __TS__ClassExtends = ____lualib.__TS__ClassExtends
local __TS__New = ____lualib.__TS__New
local ____exports = {}
local ____region = require("packages.kit.src.ui.region")
local RegionBuilder = ____region.RegionBuilder
____exports.TextBuilder = __TS__Class()
local TextBuilder = ____exports.TextBuilder
TextBuilder.name = "TextBuilder"
__TS__ClassExtends(TextBuilder, RegionBuilder)
function TextBuilder.prototype.font(self, fontObject)
    self.ref:SetFontObject(fontObject)
    return self
end
function TextBuilder.prototype.set(self, text)
    self.ref:SetText(text)
    return self
end
function TextBuilder.prototype.color(self, r, g, b, a)
    if a == nil then
        a = 1
    end
    self.ref:SetTextColor(r, g, b, a)
    return self
end
function TextBuilder.prototype.justify(self, h, v)
    self.ref:SetJustifyH(h)
    if v then
        self.ref:SetJustifyV(v)
    end
    return self
end
function ____exports.text(parent, layer, fontObject)
    if layer == nil then
        layer = "OVERLAY"
    end
    if fontObject == nil then
        fontObject = "GameFontNormal"
    end
    return __TS__New(
        ____exports.TextBuilder,
        parent:CreateFontString(nil, layer, fontObject)
    )
end
return ____exports
 end,
["packages.kit.src.ui.index"] = function(...) 
local ____exports = {}
do
    local ____region = require("packages.kit.src.ui.region")
    ____exports.RegionBuilder = ____region.RegionBuilder
end
do
    local ____text = require("packages.kit.src.ui.text")
    ____exports.TextBuilder = ____text.TextBuilder
    ____exports.text = ____text.text
end
return ____exports
 end,
["addons.quest-xp.src.questlog"] = function(...) 
local ____exports = {}
local ____secret = require("packages.kit.src.secret.index")
local readable = ____secret.readable
local ____ui = require("packages.kit.src.ui.index")
local text = ____ui.text
local ____xp = require("addons.quest-xp.src.xp")
local active = ____xp.active
local levelText = ____xp.levelText
local pctText = ____xp.pctText
local project = ____xp.project
local questXP = ____xp.questXP
local tooltipLines = ____xp.tooltipLines
local WIDEN = 50
local summary
local current = {ready = 0, all = 0}
local function decorateTitles()
    local grew = false
    for button in QuestScrollFrame.titleFramePool:EnumerateActive() do
        local xp = button.questID ~= nil and questXP(button.questID) or 0
        if xp > 0 then
            local before = readable(
                button.Text:GetHeight(),
                0
            )
            button.Text:SetText(((tostring(button.Text:GetText()) .. " |cff80c8ff") .. pctText(xp)) .. "|r")
            local grow = readable(
                button.Text:GetHeight(),
                before
            ) - before
            if grow > 0.5 then
                button:SetHeight(readable(
                    button:GetHeight(),
                    0
                ) + grow)
                grew = true
            end
        end
    end
    if grew then
        QuestScrollFrame.Contents:Layout()
    end
end
local function updateSummary()
    if not summary then
        summary = text(QuestLogCount, "ARTWORK", "GameFontHighlightSmall"):point("LEFT", 8, 0):done()
        QuestLogCount:EnableMouse(true)
        QuestLogCount:HookScript(
            "OnEnter",
            function()
                if not active() then
                    return
                end
                GameTooltip:SetOwner(QuestLogCount, "ANCHOR_BOTTOMRIGHT")
                GameTooltip:AddLine("Quest XP", 1, 1, 1)
                tooltipLines(GameTooltip, current)
                GameTooltip:Show()
            end
        )
        QuestLogCount:HookScript(
            "OnLeave",
            function() return GameTooltip:Hide() end
        )
    end
    local on = active() and current.all > 0
    summary:SetShown(on)
    local box = QuestScrollFrame.SearchBox
    local boxWidth = readable(
        box:GetWidth(),
        0
    )
    if on and boxWidth > 150 then
        box:SetWidth(boxWidth - WIDEN)
        QuestLogCount:SetWidth(100 + WIDEN)
    elseif not on then
        QuestLogCount:SetWidth(100)
    end
    summary:SetText("|cffffd100Lv|r " .. levelText(project(current.all)))
end
function ____exports.setTotals(t)
    current = t
    if summary and QuestLogCount:IsVisible() then
        updateSummary()
    end
end
function ____exports.hookQuestLog()
    hooksecurefunc(
        "QuestLogQuests_Update",
        function()
            if active() then
                decorateTitles()
            end
            updateSummary()
        end
    )
end
return ____exports
 end,
["addons.quest-xp.src.main"] = function(...) 
local ____exports = {}
local ____events = require("packages.kit.src.events.index")
local events = ____events.events
local ____slash = require("packages.kit.src.slash.index")
local slash = ____slash.slash
local ____bar = require("addons.quest-xp.src.bar")
local hookBars = ____bar.hookBars
local paintBars = ____bar.setTotals
local ____questlog = require("addons.quest-xp.src.questlog")
local hookQuestLog = ____questlog.hookQuestLog
local showInLog = ____questlog.setTotals
local ____xp = require("addons.quest-xp.src.xp")
local active = ____xp.active
local learn = ____xp.learn
local levelText = ____xp.levelText
local pctText = ____xp.pctText
local project = ____xp.project
local totals = ____xp.totals
local function refresh()
    local t = totals()
    paintBars(t)
    showInLog(t)
end
hookBars()
hookQuestLog()
events:on(
    "PLAYER_ENTERING_WORLD",
    function()
        learn()
        refresh()
    end
):on(
    "PLAYER_XP_UPDATE",
    function()
        learn()
        refresh()
    end
):on("QUEST_LOG_UPDATE", refresh)
slash("QUESTXP", "/questxp", "/qxp"):fallback(function()
    if not active() then
        return print("|cffffd100QuestXP|r: no XP to gain at this level.")
    end
    local t = totals()
    print(string.format(
        "|cffffd100QuestXP|r: ready %s (%s) -> Lv %s, all %s (%s) -> Lv %s",
        BreakUpLargeNumbers(t.ready),
        pctText(t.ready),
        levelText(project(t.ready)),
        BreakUpLargeNumbers(t.all),
        pctText(t.all),
        levelText(project(t.all))
    ))
end)
return ____exports
 end,
}
local ____entry = require("addons.quest-xp.src.main", ...)
return ____entry
