local AddPrefabPostInit = AddPrefabPostInit
local AddSimPostInit = AddSimPostInit

GLOBAL.setfenv(1, GLOBAL)

if not PL_CONFIG.ENABLE_ACQUIRE_VEGETABLES then
    return
end

local PLANT_DEFS = require("prefabs/farm_plant_defs").PLANT_DEFS
local crop_prices = {}
local Bonus = {
    garlic = 2,
    pepper = 2,
    dragonfruit = 2,
}

local function GetStatPriceBonus(value, medium, large, huge)
    if value >= huge then
        return 3
    elseif value >= large then
        return 2
    elseif value >= medium then
        return 1
    end
    return 0
end

local function CalculateCropPrice(prefab, veggie)
    local hunger = math.max(veggie.hunger or 0, veggie.cooked_hunger or 0)
    local health = math.max(veggie.health or 0, veggie.cooked_health or 0)
    local sanity = math.max(veggie.sanity or 0, veggie.cooked_sanity or 0)
    local price = 1
        + GetStatPriceBonus(hunger, TUNING.CALORIES_MED, TUNING.CALORIES_LARGE, TUNING.CALORIES_HUGE)
        + GetStatPriceBonus(health, TUNING.HEALING_MED, TUNING.HEALING_LARGE, TUNING.HEALING_HUGE)
        + GetStatPriceBonus(sanity, TUNING.SANITY_MED, TUNING.SANITY_LARGE, TUNING.SANITY_HUGE)
        + (Bonus[prefab] or 0)

    return math.min(price, 5)
end

AddSimPostInit(function()
    crop_prices = {}
    if not TheWorld.ismastersim then
        return
    end

    for prefab, plant in pairs(PLANT_DEFS) do
        local veggie = VEGGIES[prefab]
        local seed = plant.seed
        -- The veggie factory exports the crop's seed prefab when has_seeds is true.
        if veggie ~= nil and plant.product == prefab
            and seed ~= nil and seed ~= "seeds" and PrefabExists(seed) then
            crop_prices[prefab] = CalculateCropPrice(prefab, veggie)
        end
    end
end)

local function GetCropPrice(item)
    if item ~= nil and item.components.edible ~= nil then
        return crop_prices[item.prefab]
    end
end

local function PayForCrop(inst, giver, item, price)
    if item:HasTag("stale") then
        price = math.max(math.floor(price / 2), 1)
        inst.components.talker:Say(STRINGS.CITY_PIG_STOREOWNER_ACCEPT_ITEM_STALE)
    elseif item:HasTag("spoiled") then
        price = 1
        inst.components.talker:Say(STRINGS.CITY_PIG_STOREOWNER_ACCEPT_ITEM_SPOILED)
    else
        inst.components.talker:Say(STRINGS.CITY_PIG_STOREOWNER_ACCEPT_ITEM)
    end

    for _ = 1, price do
        local oinc = SpawnPrefab("oinc")
        giver.components.inventory:GiveItem(oinc)
    end
end

local function TradeExtraItems(inst)
    if not TheWorld.ismastersim then
        return inst
    end

    local trader = inst.components.trader
    if trader == nil then
        return
    end

    local accept_test = trader.test
    trader.test = function(inst, item, ...)
        if not inst.components.sleeper:IsAsleep() and GetCropPrice(item) ~= nil then
            return true
        end

        if accept_test ~= nil then
            return accept_test(inst, item, ...)
        end
        return false
    end

    local onaccept = trader.onaccept
    trader.onaccept = function(inst, giver, item, ...)
        local price = GetCropPrice(item)
        if price ~= nil then
            return PayForCrop(inst, giver, item, price)
        end

        if onaccept ~= nil then
            return onaccept(inst, giver, item, ...)
        end
    end
end

AddPrefabPostInit("pigman_storeowner_shopkeep", TradeExtraItems)
