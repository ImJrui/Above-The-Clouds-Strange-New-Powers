GLOBAL.setfenv(1, GLOBAL)

local FUEL_BUILD = "pl_swap_items"
local FUEL_EQUIVALENTS = {
    infused_iron = "purebrilliance",
    waterdrop = "alterguardianhatshard",
}
local patched = setmetatable({}, { __mode = "k" })

-- 仅在原版 OnGemGiven 判断燃料和通知电路时使用等效名称，实体始终保留原名。
local FuelItem = {}
FuelItem.__index = FuelItem

function FuelItem:GetSaveRecord()
    return self.source:GetSaveRecord()
end

function FuelItem:Remove()
    return self.source:Remove()
end

local function GetCheckedFunctionUpvalue(fn, name)
    if type(fn) ~= "function" then
        return
    end

    local value, scope, index = ToolUtil.GetUpvalue(fn, name)
    if type(value) == "function" and type(scope) == "function"
        and type(index) == "number" and index >= 1 and index % 1 == 0 then
        local ok, key, current = pcall(debug.getupvalue, scope, index)
        if ok and key == name and current == value then
            return value, scope, index
        end
    end
end

local function GetGemPrefab(gemdata)
    return type(gemdata) == "table" and gemdata.prefab or gemdata
end

local function ClearSymbolFollower(inst, slot)
    local fx = inst._gemsymfollowers[slot]
    if fx then
        fx:Remove()
        inst._gemsymfollowers[slot] = nil
    end
end

AddPrefabRegisterPostInit("winona_battery_high", function(prefab)
    local fn = prefab.fn
    if patched[fn] then
        return
    end

    local ItemTradeTest, trade_scope, trade_index = GetCheckedFunctionUpvalue(fn, "ItemTradeTest")
    local OnGemGiven, give_scope, give_index = GetCheckedFunctionUpvalue(fn, "OnGemGiven")
    local SetGem, set_scope, set_index = GetCheckedFunctionUpvalue(OnGemGiven, "SetGem")
    local GetGemSymbol = GetCheckedFunctionUpvalue(SetGem, "GetGemSymbol")
    local OnLoad = GetCheckedFunctionUpvalue(fn, "OnLoad")
    local ShatterGems = GetCheckedFunctionUpvalue(OnLoad, "ShatterGems")
    local UnsetGem, unset_scope, unset_index = GetCheckedFunctionUpvalue(ShatterGems, "UnsetGem")
    local DropGems, drop_scope, drop_index = GetCheckedFunctionUpvalue(fn, "DropGems")
    local FlingGem = GetCheckedFunctionUpvalue(DropGems, "FlingGem")
    local LoseGem, lose_scope, lose_index = GetCheckedFunctionUpvalue(DropGems, "LoseGem")

    if not (ItemTradeTest and OnGemGiven and SetGem and GetGemSymbol and OnLoad and ShatterGems
        and UnsetGem and DropGems and FlingGem and LoseGem) then
        print("[PLREB] Could not hook the G.E.M.erator fuel callbacks; using the original fuels.")
        return
    end

    -- 放置、读档和收起再部署共用 SetGem。直接覆盖槽位，避免原版跟随特效遮住新贴图。
    debug.setupvalue(set_scope, set_index, function(inst, slot, gemname, item, ...)
        if getmetatable(item) == FuelItem then
            gemname = item.source.prefab
            if gemname == "infused_iron" then
                -- 原版仅对启迪碎片保存完整记录。铁块同样需要记录剩余保质期。
                inst._gems[slot] = item:GetSaveRecord()
            end
        end

        local equivalent = FUEL_EQUIVALENTS[gemname]
        if not equivalent then
            return SetGem(inst, slot, gemname, item, ...)
        end

        ClearSymbolFollower(inst, slot)
        inst.AnimState:OverrideSymbol(GetGemSymbol(slot), FUEL_BUILD, "swap_" .. gemname)
        if equivalent == "purebrilliance" then
            inst._brilliance_level = inst._brilliance_level + 1
        else
            if inst._shard_level == 0 then
                inst.components.fueled.rate_modifiers:SetModifier(inst, 0, "shard")
            end
            inst._shard_level = inst._shard_level + 1
        end
    end)

    debug.setupvalue(unset_scope, unset_index, function(inst, slot, gemdata, ...)
        local gemname = GetGemPrefab(gemdata)
        if gemname ~= "waterdrop" then
            return UnsetGem(inst, slot, gemname == "infused_iron" and "purebrilliance" or gemdata, ...)
        end

        inst.AnimState:ClearOverrideSymbol(GetGemSymbol(slot))
        ClearSymbolFollower(inst, slot)
        inst._shard_level = inst._shard_level - 1
        if inst._shard_level <= 0 then
            inst.components.fueled.rate_modifiers:RemoveModifier(inst, "shard")
        end
        if not POPULATING then
            FlingGem(inst, gemdata, slot)
        end
    end)

    -- 拆毁时耗尽的铁块使用纯粹辉煌的碎裂动画。
    debug.setupvalue(lose_scope, lose_index, function(inst, gemname, ...)
        return LoseGem(inst, gemname == "infused_iron" and "purebrilliance" or gemname, ...)
    end)

    debug.setupvalue(drop_scope, drop_index, function(inst, ...)
        -- 原版拆毁时按预制件名检查启迪碎片。任一槽有水滴也应返还整组物品。
        for _, gemdata in ipairs(inst._gems) do
            if GetGemPrefab(gemdata) == "waterdrop" then
                for slot = 1, #inst._gems do
                    FlingGem(inst, table.remove(inst._gems, 1), slot)
                end
                inst._shard_level = 0
                inst._brilliance_level = 0
                return
            end
        end
        return DropGems(inst, ...)
    end)

    debug.setupvalue(trade_scope, trade_index, function(inst, item, doer, ...)
        if item and item.prefab == "infused_iron" then
            return ItemTradeTest(inst, { prefab = FUEL_EQUIVALENTS.infused_iron }, doer, ...)
        elseif item and item.prefab == "waterdrop" then
            return true
        end
        return ItemTradeTest(inst, item, doer, ...)
    end)

    debug.setupvalue(give_scope, give_index, function(inst, doer, item, ...)
        local equivalent = FUEL_EQUIVALENTS[item.prefab]
        if equivalent then
            item = setmetatable({ prefab = equivalent, source = item }, FuelItem)
        end
        return OnGemGiven(inst, doer, item, ...)
    end)

    patched[fn] = true
end)
