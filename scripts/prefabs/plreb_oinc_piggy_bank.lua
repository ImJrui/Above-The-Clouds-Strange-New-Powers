local name = "plreb_oinc_piggy_bank"
local atlas = "images/hud/plrebalance_inventoryimages.xml"

local assets = {
    Asset("ANIM", "anim/plreb_oinc_piggy_bank.zip"),
    Asset("ANIM", "anim/ui_icepack_2x3.zip"),
}

local floatable_swap_data = { bank = name, anim = "idle" }

local function Shake(inst)
    inst.AnimState:PlayAnimation("shake")
    inst.AnimState:PushAnimation("idle", true)
end

local function ShakeIfOpen(inst)
    if inst.components.container:IsOpen() then
        Shake(inst)
    end
end

local function OnPutInInventory(inst)
    inst.components.container:Close()
    inst.AnimState:PlayAnimation("idle", true)
end

local function fn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddNetwork()

    inst.AnimState:SetBank(name)
    inst.AnimState:SetBuild(name)
    inst.AnimState:PlayAnimation("idle", true)

    MakeInventoryPhysics(inst)
    MakeInventoryFloatable(inst, "small", 0.3, { 0.8, 1, 0.8 }, nil, nil, floatable_swap_data)
    inst:AddTag("portablestorage")

    inst.entity:SetPristine()
    if not TheWorld.ismastersim then
        return inst
    end

    inst:AddComponent("inspectable")
    inst:AddComponent("container")
    inst.components.container:WidgetSetup(name)
    inst.components.container.onanyopenfn = Shake
    inst.components.container.onanyclosefn = Shake
    inst.components.container.droponopen = true

    inst:AddComponent("inventoryitem")
    inst.components.inventoryitem.atlasname = atlas
    inst.components.inventoryitem.imagename = name
    inst.components.inventoryitem:SetOnPutInInventoryFn(OnPutInInventory)

    -- Stack merges and splits change the coin without adding or removing its slot.
    local function OnCoinStackChanged(_, data)
        if data.stacksize ~= data.oldstacksize then
            ShakeIfOpen(inst)
        end
    end

    inst:ListenForEvent("itemget", function(_, data)
        inst:ListenForEvent("stacksizechange", OnCoinStackChanged, data.item)
        ShakeIfOpen(inst)
    end)
    inst:ListenForEvent("itemlose", function(_, data)
        inst:RemoveEventCallback("stacksizechange", OnCoinStackChanged, data.prev_item)
        ShakeIfOpen(inst)
    end)

    return inst
end

return Prefab(name, fn, assets)
