-- Every English string has a French one, and the French block sets nothing unknown.
local function Load(loc)
    _G.GetLocale = function() return loc end
    local ns = {}
    assert(loadfile("Locales.lua"))("WaylaidCratePrices", ns)
    return ns.L
end
local en, fr = Load("enUS"), Load("frFR")
local src = io.open("Locales.lua"):read("*a")
local bad = 0
for k in pairs(en) do
    if not src:find("L%." .. k .. " = ") then print("no French for " .. k) bad = bad + 1 end
end
for k in pairs(fr) do if en[k] == nil then print("unknown key " .. k) bad = bad + 1 end end
for k, v in pairs(en) do
    local _, a = v:gsub("%%", ""); local _, b = fr[k]:gsub("%%", "")
    if a ~= b then print("placeholders differ: " .. k) bad = bad + 1 end
end
if bad > 0 then os.exit(1) end
print("locales OK")
