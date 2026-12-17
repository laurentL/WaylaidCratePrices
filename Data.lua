-- Waylaid Crates of WoW Forever (items 248682-248713): each one is filled with ONE of
-- its lots, then handed in for Merchant's Favor. favor: Favor given (guess = estimated).
-- fills: { itemID, quantity }.
local _, ns = ...
ns.CRATES = {
    [248682] = { tier = 1, kind = "Herbs", favor = 5, fills = { { 2447, 20 }, { 765, 20 }, { 2449, 10 }, { 785, 10 }, { 2450, 10 } } }, -- Waylaid Crate: Apprentice Herbs
    [248683] = { tier = 1, kind = "Ore", favor = 5, fills = { { 2770, 20 }, { 2771, 20 } } }, -- Waylaid Crate: Apprentice Ore
    [248684] = { tier = 1, kind = "Textiles", favor = 5, fills = { { 2589, 40 }, { 2318, 20 } } }, -- Waylaid Crate: Apprentice Textiles
    [248685] = { tier = 1, kind = "Curiosities", favor = 5, fills = { { 10940, 20 }, { 10939, 4 }, { 10978, 6 }, { 11084, 2 } } }, -- Waylaid Crate: Apprentice Curiosities
    [248686] = { tier = 2, kind = "Herbs", favor = 10, fills = { { 3820, 10 }, { 2453, 10 }, { 3355, 10 }, { 3369, 10 }, { 3356, 10 } } }, -- Waylaid Crate: Journeyman Herbs
    [248687] = { tier = 2, kind = "Ore", favor = 10, fills = { { 2775, 10 }, { 2772, 20 } } }, -- Waylaid Crate: Journeyman Ore
    [248688] = { tier = 2, kind = "Textiles", favor = 10, fills = { { 2592, 20 }, { 4306, 40 }, { 2319, 20 } } }, -- Waylaid Crate: Journeyman Textiles
    [248689] = { tier = 2, kind = "Curiosities", favor = 10, fills = { { 11083, 20 }, { 11082, 4 }, { 11138, 6 }, { 11139, 2 } } }, -- Waylaid Crate: Journeyman Curiosities
    [248690] = { tier = 3, kind = "Earthly Herbs", favor = 15, fills = { { 3357, 20 }, { 3818, 10 }, { 3821, 10 }, { 3358, 10 } } }, -- Waylaid Crate: Earthly Expert Herbs
    [248691] = { tier = 3, kind = "Flowering Herbs", favor = 15, fills = { { 3819, 10 }, { 4625, 10 }, { 8831, 20 }, { 8836, 10 } } }, -- Waylaid Crate: Flowering Expert Herbs
    [248692] = { tier = 3, kind = "Ore", favor = 15, fills = { { 2776, 10 }, { 3858, 20 } } }, -- Waylaid Crate: Expert Ore
    [248693] = { tier = 3, kind = "Textiles", favor = 15, fills = { { 4338, 40 }, { 4234, 20 } } }, -- Waylaid Crate: Expert Textiles
    [248694] = { tier = 3, kind = "Curiosities", favor = 15, fills = { { 11137, 20 }, { 11135, 4 }, { 11177, 6 }, { 11178, 2 } } }, -- Waylaid Crate: Expert Curiosities
    [248695] = { tier = 4, kind = "Earthly Herbs", favor = 20, guess = true, fills = { { 13464, 10 }, { 8838, 20 }, { 8839, 10 }, { 8845, 10 }, { 8846, 10 } } }, -- Waylaid Crate: Earthly Artisan Herbs
    [248696] = { tier = 4, kind = "Flowering Herbs", favor = 20, guess = true, fills = { { 13463, 20 }, { 13465, 20 }, { 13466, 20 }, { 13467, 20 } } }, -- Waylaid Crate: Flowering Artisan Herbs
    [248697] = { tier = 4, kind = "Ore", favor = 20, guess = true, fills = { { 7911, 10 }, { 10620, 20 }, { 11370, 20 } } }, -- Waylaid Crate: Artisan Ore
    [248698] = { tier = 4, kind = "Textiles", favor = 20, guess = true, fills = { { 14047, 40 }, { 4304, 20 }, { 8170, 20 } } }, -- Waylaid Crate: Artisan Textiles
    [248699] = { tier = 4, kind = "Curiosities", favor = 20, guess = true, fills = { { 11176, 20 }, { 11175, 4 }, { 14343, 6 }, { 14344, 2 } } }, -- Waylaid Crate: Artisan Curiosities
    [248702] = { tier = 1, kind = "Fabrics", favor = 10, fills = { { 4231, 2 }, { 2996, 20 } } }, -- Waylaid Crate: Apprentice Fabrics
    [248703] = { tier = 1, kind = "Ingots", favor = 10, fills = { { 2840, 20 }, { 3576, 20 }, { 2841, 10 } } }, -- Waylaid Crate: Apprentice Ingots
    [248704] = { tier = 1, kind = "Parts", favor = 10, fills = { { 4359, 16 }, { 4361, 16 }, { 4363, 4 } } }, -- Waylaid Crate: Apprentice Parts
    [248705] = { tier = 2, kind = "Fabrics", favor = 20, fills = { { 2997, 6 }, { 4305, 10 }, { 4233, 2 } } }, -- Waylaid Crate: Journeyman Fabrics
    [248706] = { tier = 2, kind = "Ingots", favor = 20, fills = { { 2842, 10 }, { 3575, 20 } } }, -- Waylaid Crate: Journeyman Ingots
    [248707] = { tier = 2, kind = "Parts", favor = 20, fills = { { 4371, 8 }, { 4375, 7 }, { 4382, 4 }, { 10558, 45 } } }, -- Waylaid Crate: Journeyman Parts
    [248708] = { tier = 3, kind = "Fabrics", favor = 30, fills = { { 4339, 8 }, { 4236, 2 } } }, -- Waylaid Crate: Expert Fabrics
    [248709] = { tier = 3, kind = "Ingots", favor = 30, fills = { { 3860, 20 }, { 3859, 15 }, { 3577, 10 } } }, -- Waylaid Crate: Expert Ingots
    [248710] = { tier = 3, kind = "Parts", favor = 30, fills = { { 4387, 8 }, { 10559, 5 }, { 10560, 12 }, { 10561, 5 } } }, -- Waylaid Crate: Expert Parts
    [248711] = { tier = 4, kind = "Fabrics", favor = 40, guess = true, fills = { { 14048, 8 }, { 8172, 2 } } }, -- Waylaid Crate: Artisan Fabrics
    [248712] = { tier = 4, kind = "Ingots", favor = 40, guess = true, fills = { { 11371, 2 }, { 6037, 10 }, { 12359, 20 } } }, -- Waylaid Crate: Artisan Ingots
    [248713] = { tier = 4, kind = "Parts", favor = 40, guess = true, fills = { { 15994, 5 }, { 18631, 5 }, { 16000, 2 } } }, -- Waylaid Crate: Artisan Parts
}
