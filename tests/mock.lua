-- Minimal WoW API to load the addon outside the game and check its tooltip lines.
local root = arg[1] or "."
local fails = 0
-- smoke (third argument): only runs every path in that language, the text checks are French
local smoke = arg[3] == "smoke"
local function check(cond, msg) if not cond and not smoke then fails = fails + 1; print("FAIL: " .. msg) end end

local locale = arg[2] or "frFR"
function GetLocale() return locale end
local events = {}
function CreateFrame() return { RegisterEvent = function(self, e) events[e] = self end, SetScript = function(self, _, f) self.fn = f end } end
SlashCmdList = {}
NUM_BAG_SLOTS = 4
local names = { [3577] = "Barre d'or", [3859] = "Barre d'acier", [3860] = "Barre de mithril", [248709] = "Caisse détournée : lingots d'expert" }
local held = { [3859] = 5 }
local prices = { [3577] = 14150, [3859] = 9460, [3860] = 1169 }
local ages = { [3860] = 4 }
C_Item = {
    GetItemNameByID = function(id) return names[id] end,
    GetItemCount = function(id, bank) assert(bank == true); return held[id] or 0 end,
    RequestLoadItemDataByID = function() end,
}
Auctionator = { API = { v1 = {
    GetAuctionPriceByItemID = function(caller, id) assert(caller == "WaylaidCratePrices"); return prices[id] end,
    GetAuctionAgeByItemID = function(_, id) return ages[id] or 0 end,
} } }
local bag = { [1] = { [3] = { itemID = 248709, stackCount = 2, hyperlink = "[Caisse détournée : lingots d'expert]" } } }
C_Container = {
    GetContainerNumSlots = function(b) return b == 1 and 4 or 0 end,
    GetContainerItemInfo = function(b, s) return bag[b] and bag[b][s] end,
}
local hooks = {}
Enum = { TooltipDataType = { Item = 0 } }
TooltipDataProcessor = { AddTooltipPostCall = function(kind, fn) hooks[#hooks + 1] = fn end }
local printed = {}
function print(s) assert(type(s) == "string"); printed[#printed + 1] = s end

local ns = {}
for _, f in ipairs({ "Locales.lua", "Data.lua", "WaylaidCratePrices.lua" }) do
    assert(loadfile(root .. "/" .. f))("WaylaidCratePrices", ns)
end
events.PLAYER_LOGIN.fn()
check(#hooks == 1, "tooltip hook registered")

local function Tip()
    local t = { lines = {} }
    function t:AddLine(s) self.lines[#self.lines + 1] = s end
    function t:AddDoubleLine(a, b) self.lines[#self.lines + 1] = a .. " | " .. b end
    return t
end

-- Expert Ingots: 20 mithril (1169 each) / 15 steel, 5 held (9460 each) / 10 gold (14150 each)
local t = Tip()
hooks[1](t, { id = 248709 })
-- the hook runs under pcall: an error would only leave the tooltip short, in any language
assert(#t.lines == 5, "tooltip lines: " .. #t.lines)
local out = table.concat(t.lines, "\n")
check(t.lines[2]:find("30 Faveur", 1, true), "favor header: " .. t.lines[2])
check(t.lines[3]:find("^> 20 × Barre de mithril | 2g 33s 80c  il y a 4 j"), "cheapest first, with age: " .. t.lines[3])
check(t.lines[4]:find("15 × Barre d'acier  %(5/15 en stock%) | 9g 46s 0c"), "held taken off: " .. t.lines[4])
check(t.lines[5]:find("10 × Barre d'or | 14g 15s 0c", 1, true), "last lot: " .. t.lines[5])
check(t.lines[2]:find("7s 79c par Faveur", 1, true), "per favor: " .. t.lines[2])

-- a non-crate item adds nothing
local t2 = Tip(); hooks[1](t2, { id = 3860 }); check(#t2.lines == 0, "no lines on other items")

-- a lot held in full: first, its whole price shown, marked in stock (also in /caisses)
held[3577] = 10
local t3 = Tip(); hooks[1](t3, { id = 248709 })
check(t3.lines[3]:find("ReadyCheck-Ready:0|t 10 × Barre d'or  (en stock) | 14g 15s 0c", 1, true), "held lot priced and marked: " .. tostring(t3.lines[3]))
check(t3.lines[2]:find("par Faveur", 1, true) == nil, "no per-favor cost when a lot is held")
SlashCmdList.WAYLAIDCRATEPRICES("")
check(printed[2] and printed[2]:find("10 × Barre d'or pour 14g 15s 0c (en stock)", 1, true), "slash held lot: " .. tostring(printed[2]))
printed = {}
held[3577] = nil

-- no price at all
local saved = prices; prices = {}
local t4 = Tip(); hooks[1](t4, { id = 248709 })
check(table.concat(t4.lines, "\n"):find("Pas encore de prix", 1, true), "no scan message")
check(table.concat(t4.lines, "\n"):find("pas de prix", 1, true), "lot without price")
prices = saved

-- without Auctionator
local a = Auctionator; Auctionator = nil
local t5 = Tip(); hooks[1](t5, { id = 248709 })
check(table.concat(t5.lines, "\n"):find("Auctionator n'est pas chargé", 1, true), "no Auctionator message")
Auctionator = a

-- guessed favor
local t6 = Tip(); hooks[1](t6, { id = 248712 })
check(t6.lines[2]:find("~40 Faveur", 1, true) and t6.lines[#t6.lines]:find("estimée", 1, true), "estimated favor")

-- /caisses
SlashCmdList.WAYLAIDCRATEPRICES("")
check(printed[1] and printed[1]:find("sacs", 1, true), "slash header")
check(printed[2] and printed[2]:find("lingots d'expert%] ×2 : 20 × Barre de mithril pour 2g 33s 80c"), "slash line: " .. tostring(printed[2]))
bag = {}; printed = {}
SlashCmdList.WAYLAIDCRATEPRICES("")
check(printed[1] and printed[1]:find("Aucune caisse", 1, true), "slash empty")

-- data sanity: 30 crates, every lot has a positive quantity
local n = 0
for id, c in pairs(ns.CRATES) do
    n = n + 1
    check(c.favor > 0 and #c.fills >= 2, "crate " .. id)
    for _, f in ipairs(c.fills) do check(f[1] > 0 and f[2] > 0, "lot of " .. id) end
end
check(n == 30, "30 crates, got " .. n)

io.write(out, "\n")
if fails > 0 then io.stderr:write(fails .. " failure(s)\n") os.exit(1) end
io.stderr:write("mock " .. locale .. (smoke and " (smoke)" or "") .. " OK\n")
