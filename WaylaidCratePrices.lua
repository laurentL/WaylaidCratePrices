local ADDON, ns = ...
local L = ns.L

-- Waylaid Crates: each crate is filled with ONE of its lots (Data.lua). On the crate's
-- tooltip, every lot with what it still costs at Auctionator's price once what you hold
-- (bags and bank) is taken off, cheapest first; /caisses lists the crates in your bags.

local CALLER = ADDON
local GREEN, GREY, WHITE, ORANGE, BLUE = { 0.25, 1, 0.25 }, { 0.6, 0.6, 0.6 }, { 1, 1, 1 }, { 1, 0.6, 0.2 }, { 0.4, 0.8, 1 }
local CHECK = "|TInterface\\RaidFrame\\ReadyCheck-Ready:0|t "

local function Api()
    local a = Auctionator and Auctionator.API and Auctionator.API.v1
    return a and a.GetAuctionPriceByItemID and a or nil
end

local function Price(itemID)
    local api = Api()
    if not api then return nil end
    local ok, price = pcall(api.GetAuctionPriceByItemID, CALLER, itemID)
    if not ok or type(price) ~= "number" then return nil end
    local age
    if api.GetAuctionAgeByItemID then
        local okAge, days = pcall(api.GetAuctionAgeByItemID, CALLER, itemID)
        if okAge and type(days) == "number" then age = days end
    end
    return price, age
end

local function Held(itemID)
    local count = (C_Item and C_Item.GetItemCount) or GetItemCount
    local ok, n = pcall(count, itemID, true)
    return ok and type(n) == "number" and n or 0
end

local function ItemName(itemID)
    local name = C_Item and C_Item.GetItemNameByID and C_Item.GetItemNameByID(itemID)
    if not name and GetItemInfo then name = GetItemInfo(itemID) end
    if not name and C_Item and C_Item.RequestLoadItemDataByID then C_Item.RequestLoadItemDataByID(itemID) end
    return name or ("item:" .. itemID)
end

local function Money(copper)
    copper = math.floor(copper + 0.5)
    if GetCoinTextureString then return GetCoinTextureString(copper) end
    return string.format("%dg %ds %dc", math.floor(copper / 10000), math.floor(copper / 100) % 100, copper % 100)
end
ns.Money = Money

-- Every lot of a crate: { itemID, n, have, unit, cost, value, age }, cheapest first (cost
-- is what is still to buy, 0 for a lot held in full; value is the whole lot at its price;
-- nil without a price, those last). nil if itemID is no crate
function ns.Lots(crateID)
    local crate = ns.CRATES[crateID]
    if not crate then return nil end
    local lots = {}
    for i, fill in ipairs(crate.fills) do
        local itemID, n = fill[1], fill[2]
        local have = math.min(Held(itemID), n)
        local unit, age = Price(itemID)
        local cost
        if have >= n then cost = 0 elseif unit then cost = unit * (n - have) end
        lots[#lots + 1] = { itemID = itemID, n = n, have = have, unit = unit, cost = cost,
            value = unit and unit * n, age = age, order = i }
    end
    table.sort(lots, function(a, b)
        if (a.cost == nil) ~= (b.cost == nil) then return a.cost ~= nil end
        if a.cost and a.cost ~= b.cost then return a.cost < b.cost end
        return a.order < b.order
    end)
    return lots, crate
end

local function Add(tooltip, left, right, lc, rc)
    lc, rc = lc or WHITE, rc or WHITE
    tooltip:AddDoubleLine(left, right, lc[1], lc[2], lc[3], rc[1], rc[2], rc[3])
end

function ns.AddLines(tooltip, crateID)
    local lots, crate = ns.Lots(crateID)
    if not lots then return false end
    local favor = (crate.guess and "~" or "") .. crate.favor
    local best = lots[1]
    tooltip:AddLine(" ")
    local right = L.favor:format(favor)
    if best.cost and best.cost > 0 then right = right .. "  " .. L.perFavor:format(Money(best.cost / crate.favor)) end
    Add(tooltip, L.header, right, ORANGE, GREY)
    if not Api() then
        tooltip:AddLine(L.noAuctionator, GREY[1], GREY[2], GREY[3], true)
    elseif not best.unit and best.cost == nil then
        tooltip:AddLine(L.noScan, GREY[1], GREY[2], GREY[3], true)
    end
    for i, lot in ipairs(lots) do
        local owned = lot.cost == 0
        local left = string.format("%d × %s", lot.n, ItemName(lot.itemID))
        if owned then
            left = CHECK .. left .. "  (" .. L.owned .. ")"
        elseif lot.have > 0 then
            left = left .. "  (" .. L.have:format(lot.have, lot.n) .. ")"
        end
        -- a lot held in full shows what it is worth; otherwise what is left to buy
        local shown = owned and lot.value or lot.cost
        local text = shown and Money(shown) or L.noPrice
        if lot.age and lot.age >= 2 and shown then text = text .. "  " .. L.days:format(lot.age) end
        local color = owned and BLUE or ((i == 1 and lot.cost) and GREEN or (lot.cost and WHITE or GREY))
        Add(tooltip, ((i == 1 and lot.cost and not owned) and "> " or (owned and "" or "   ")) .. left, text, color, color)
    end
    if crate.guess then tooltip:AddLine(L.estimated, GREY[1], GREY[2], GREY[3]) end
    return true
end

-- Tooltip hook: the modern data processor, else OnTooltipSetItem
local function OnItem(tooltip, data)
    local id = data and data.id
    if type(id) ~= "number" or not ns.CRATES[id] then return end
    pcall(ns.AddLines, tooltip, id)
end

local function HookTooltips()
    if TooltipDataProcessor and TooltipDataProcessor.AddTooltipPostCall and Enum and Enum.TooltipDataType then
        TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Item, OnItem)
        return
    end
    local function OnSet(tooltip)
        local _, link = tooltip:GetItem()
        local id = link and tonumber(link:match("item:(%d+)"))
        if id then OnItem(tooltip, { id = id }) end
    end
    for _, tip in ipairs({ GameTooltip, ItemRefTooltip }) do
        if tip and tip.HookScript then tip:HookScript("OnTooltipSetItem", OnSet) end
    end
end

-- /caisses: the crates in your bags and their cheapest lot
local function BagCrates()
    local found, order = {}, {}
    local C = C_Container
    for bag = 0, (NUM_BAG_SLOTS or 4) + 1 do
        local slots = C and C.GetContainerNumSlots and C.GetContainerNumSlots(bag) or 0
        for slot = 1, slots do
            local info = C.GetContainerItemInfo(bag, slot)
            local id = info and info.itemID
            if id and ns.CRATES[id] then
                if not found[id] then found[id] = { link = info.hyperlink, count = 0 }; order[#order + 1] = id end
                found[id].count = found[id].count + (info.stackCount or 1)
            end
        end
    end
    return found, order
end

function ns.Report()
    local found, order = BagCrates()
    if #order == 0 then print(L.slashNone) return end
    print(L.slashHead)
    for _, id in ipairs(order) do
        local lots = ns.Lots(id)
        local best = lots[1]
        local what = string.format("%d × %s", best.n, ItemName(best.itemID))
        local cost
        if best.cost == 0 then
            cost = (best.value and Money(best.value) or L.noPrice) .. " (" .. L.owned .. ")"
        else
            cost = best.cost and Money(best.cost) or L.noPrice
        end
        local label = (found[id].link or ItemName(id)) .. (found[id].count > 1 and (" ×" .. found[id].count) or "")
        print(L.slashLine:format(label, what, cost))
    end
end

SLASH_WAYLAIDCRATEPRICES1 = "/caisses"
SLASH_WAYLAIDCRATEPRICES2 = "/crates"
SlashCmdList.WAYLAIDCRATEPRICES = function() ns.Report() end

local boot = CreateFrame("Frame")
boot:RegisterEvent("PLAYER_LOGIN")
boot:SetScript("OnEvent", function()
    HookTooltips()
    -- ask the client for the names of every lot, so the first tooltip already has them
    if C_Item and C_Item.RequestLoadItemDataByID then
        for _, crate in pairs(ns.CRATES) do
            for _, fill in ipairs(crate.fills) do C_Item.RequestLoadItemDataByID(fill[1]) end
        end
    end
end)
