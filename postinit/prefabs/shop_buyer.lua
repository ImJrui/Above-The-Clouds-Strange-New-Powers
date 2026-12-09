local AddPrefabPostInit = AddPrefabPostInit
GLOBAL.setfenv(1, GLOBAL)

local SKYWORTHY_SHOPS = {
    skyworthy_shop = true,
    skyworthy_shop_2 = true,
    skyworthy_shop_3 = true,
}
local SHOPKEEP_TAGS = {"shopkeep"}
local UNAVAILABLE_SHOPKEEP_TAGS = {"sleeping", "INLIMBO"}

local function IsShopkeeperAvailable(inst)
    local x, y, z = inst.Transform:GetWorldPosition()
    for _, shopkeeper in ipairs(TheSim:FindEntities(x, y, z, 20, SHOPKEEP_TAGS, UNAVAILABLE_SHOPKEEP_TAGS)) do
        local sleeper = shopkeeper.components.sleeper
        if not IsEntityDead(shopkeeper, true) and (sleeper == nil or not sleeper:IsAsleep()) then
            return true
        end
    end
    return false
end

local function CheckLock(lock)
    local inst = lock.inst
    local locked = not IsShopkeeperAvailable(inst)
    lock:SetLocked(locked)
    if inst:HasTag("locked") ~= locked then
        inst:AddOrRemoveTag("locked", locked)
    end
    return locked
end

local function UpdateLockTag(inst)
    inst.components.lock:IsLocked()
end

local function StartLockUpdates(inst)
    UpdateLockTag(inst)
    if inst.plrebalance_shoplocktask == nil then
        inst.plrebalance_shoplocktask = inst:DoPeriodicTask(0.25, UpdateLockTag)
    end
end

local function StopLockUpdates(inst)
    if inst.plrebalance_shoplocktask ~= nil then
        inst.plrebalance_shoplocktask:Cancel()
        inst.plrebalance_shoplocktask = nil
    end
end

local function InitSkyworthyShopLock(inst, ...)
    if SKYWORTHY_SHOPS[inst.shop_type] and inst.components.lock == nil then
        local lock = inst:AddComponent("lock")
        lock.locktype = nil
        lock.isstuck = true
        -- Recheck when SHOP or TAKEFROMSHELF executes, even before the next tag update.
        lock.IsLocked = CheckLock

        inst:ListenForEvent("entitysleep", StopLockUpdates)
        inst:ListenForEvent("entitywake", StartLockUpdates)
        if inst:IsAsleep() then
            UpdateLockTag(inst)
        else
            StartLockUpdates(inst)
        end
    end
    return ...
end

AddPrefabPostInit("shop_buyer", function(inst)
    if not TheWorld.ismastersim then
        return
    end

    local InitShop = inst.InitShop
    local OnLoad = inst.OnLoad

    function inst:InitShop(...)
        return InitSkyworthyShopLock(self, InitShop(self, ...))
    end

    function inst:OnLoad(...)
        return InitSkyworthyShopLock(self, OnLoad(self, ...))
    end
end)
