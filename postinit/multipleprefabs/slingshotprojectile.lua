local AddPrefabPostInitAny = AddPrefabPostInitAny
GLOBAL.setfenv(1, GLOBAL)

local function OnInteriorWallCollision(inst, wall)
    if inst._plreb_wallcollisionpending or
        wall == nil or
        not wall:IsValid() or
        not wall:HasTag("pl_invisiblewall") then
        return
    end

    inst._plreb_wallcollisionpending = true
    inst:DoTaskInTime(0, function(inst, wall)
        if not inst:IsValid() then
            return
        end

        local projectile = inst.components.projectile
        if projectile ~= nil and projectile:IsThrown() then
            -- Keep each ammo type's existing miss behavior (for example, infused ammo explodes).
            projectile:Miss(wall)
        else
            inst:Remove()
        end
    end, wall)
end

AddPrefabPostInitAny(function(inst)
    local prefab = inst.prefab
    if prefab == nil or prefab:match("^slingshotammo_.+_proj$") == nil then
        return
    end

    if TheWorld == nil or not TheWorld.ismastersim or
        inst.Physics == nil or
        inst.components.projectile == nil then
        return
    end

    inst.Physics:SetCollisionCallback(OnInteriorWallCollision)
end)
