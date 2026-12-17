local AddPrefabPostInitAny = AddPrefabPostInitAny
GLOBAL.setfenv(1, GLOBAL)

local function OnInteriorWallCollision(inst, wall, world_position_on_a_x, world_position_on_a_y, world_position_on_a_z)
    if inst._plreb_wallcollisionpending or
        wall == nil or
        not wall:IsValid() or
        not wall:HasTag("pl_invisiblewall") then
        return
    end

    inst._plreb_wallcollisionpending = true
    inst:DoTaskInTime(0, function(inst, x, y, z)
        if not inst:IsValid() then
            return
        end

        local projectile = inst.components.projectile
        if projectile ~= nil and projectile:IsThrown() then
            -- The wall's physics shape is centered on the room; use the projectile contact point
            -- and pass the projectile as the miss target so ammo effects use that position.
            if x ~= nil and y ~= nil and z ~= nil then
                inst.Physics:Teleport(x, y, z)
            end
            projectile:Miss(inst)
        else
            inst:Remove()
        end
    end, world_position_on_a_x, world_position_on_a_y, world_position_on_a_z)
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
