-- Every language has every English string, nothing unknown, and the same placeholders.
_G.GetLocale = function() return "enUS" end
local ns = {}
assert(loadfile("Locales.lua"))("WaylaidCratePrices", ns)
local S, en, bad = ns.STRINGS, ns.STRINGS.enUS, 0
local function Holes(s) local t = {} for h in s:gmatch("%%[ds]") do t[#t + 1] = h end return table.concat(t) end
local count = 0
for loc, t in pairs(S) do
    count = count + 1
    for k, v in pairs(en) do
        if t[k] == nil then print(loc .. ": missing " .. k) bad = bad + 1
        elseif Holes(t[k]) ~= Holes(v) and not (k == "favor" or k == "perFavor") then
            print(loc .. ": placeholders differ in " .. k) bad = bad + 1
        elseif select(2, t[k]:gsub("%%[ds]", "")) ~= select(2, v:gsub("%%[ds]", "")) then
            print(loc .. ": placeholder count differs in " .. k) bad = bad + 1
        end
    end
    for k in pairs(t) do if en[k] == nil then print(loc .. ": unknown " .. k) bad = bad + 1 end end
end
-- the .toc has notes and a category for every language but English and enGB
local toc = io.open("WaylaidCratePrices.toc"):read("*a")
for loc in pairs(S) do
    if loc ~= "enUS" and loc ~= "enGB" then
        if not toc:find("## Notes%-" .. loc .. ": ") then print("toc: no Notes-" .. loc) bad = bad + 1 end
        if not toc:find("## Category%-" .. loc .. ": ") then print("toc: no Category-" .. loc) bad = bad + 1 end
    end
end
if toc:find("## Title%-") then print("toc: the title stays English") bad = bad + 1 end
if bad > 0 then os.exit(1) end
print("locales OK (" .. count .. ")")
