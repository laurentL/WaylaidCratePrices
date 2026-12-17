local _, ns = ...

local L = {
    header = "Lots (Auctionator)",
    favor = "%s Favor",
    perFavor = "%s per Favor",
    have = "have %d/%d",
    owned = "in stock",
    noPrice = "no price",
    days = "%d d ago",
    noAuctionator = "Auctionator is not loaded: no prices.",
    noScan = "No price yet: run a scan in Auctionator at the auction house.",
    estimated = "~ estimated Favor",
    slashNone = "No Waylaid Crate in your bags.",
    slashLine = "%s: %s for %s",
    slashHead = "Waylaid Crates in your bags, cheapest lot (Auctionator):",
}

if GetLocale() == "frFR" then
    L.header = "Lots (Auctionator)"
    L.favor = "%s Faveur"
    L.perFavor = "%s par Faveur"
    L.have = "%d/%d en stock"
    L.owned = "en stock"
    L.noPrice = "pas de prix"
    L.days = "il y a %d j"
    L.noAuctionator = "Auctionator n'est pas chargé : pas de prix."
    L.noScan = "Pas encore de prix : lance un scan d'Auctionator à l'hôtel des ventes."
    L.estimated = "~ Faveur estimée"
    L.slashNone = "Aucune caisse détournée dans tes sacs."
    L.slashLine = "%s : %s pour %s"
    L.slashHead = "Caisses détournées dans tes sacs, lot le moins cher (Auctionator) :"
end

ns.L = L
