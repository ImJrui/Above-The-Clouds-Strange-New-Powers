GLOBAL.setfenv(1, GLOBAL)

local TREE_ROCK_DATA = require("prefabs/tree_rock_data")

local WEIGHTED_VINE_LOOT = TREE_ROCK_DATA.WEIGHTED_VINE_LOOT
local VINE_LOOT_DATA = TREE_ROCK_DATA.VINE_LOOT_DATA
local TASKS_TO_LOOT_KEY = TREE_ROCK_DATA.TASKS_TO_LOOT_KEY
local ROOMS_TO_LOOT_KEY = TREE_ROCK_DATA.ROOMS_TO_LOOT_KEY
local STATIC_LAYOUTS_TO_LOOT_KEY = TREE_ROCK_DATA.STATIC_LAYOUTS_TO_LOOT_KEY
local EXTRA_LOOT_MODIFIERS = TREE_ROCK_DATA.EXTRA_LOOT_MODIFIERS
local AREA_MODIFIER_FNS = TREE_ROCK_DATA.AREA_MODIFIER_FNS

-- 固定奖励的权重直接写百分数；矿物余量按石头:燧石=2:1，含硝石时按 2:1:1。
local function WithMineralFill(pool, include_nitre)
    local remaining = 100
    for _, weight in pairs(pool) do
        remaining = remaining - weight
    end

    local unit = remaining / (include_nitre and 4 or 3)
    pool.rocks = 2 * unit
    pool.flint = unit
    if include_nitre then
        pool.nitre = unit
    end
    return pool
end

-- 混合地形（未知边缘、未知边缘二、二岛通道）；硝石维持原概率，木炭只占用石头和燧石的余量。
WEIGHTED_VINE_LOOT["MIXED_TERRAIN"] = WithMineralFill({
    poop = 15,
    burr = 3,
    weevole_carapace = 10,
    boneshard = 5,
    goldnugget = 2,
    lightbulb = 2,
    charcoal = 5,
    nitre = 15.75,
})

-- 普通雨林、雨林遗迹、荒野雨林
WEIGHTED_VINE_LOOT["WILD_RAINFOREST"] = WithMineralFill({
    poop = 10,
    burr = 5,
    weevole_carapace = 10,
    lightbulb = 3,
    boneshard = 5,
})

-- 茂密雨林、毒气雨林、蚁人雨林与深层遗迹
WEIGHTED_VINE_LOOT["DEEP_RAINFOREST"] = WithMineralFill({
    silk = 10,
    venus_stalk = 5,
    burr = 7.5,
    vine = 10,
    lightbulb = 3,
})

-- 彩绘沙地
WEIGHTED_VINE_LOOT["PAINTED_SANDS"] = WithMineralFill({
    charcoal = 10,
    iron = 10,
    goldnugget = 5,
    feather_thunder = 5,
}, true)

-- 平原、平原遗迹
WEIGHTED_VINE_LOOT["PLAINS"] = WithMineralFill({
    weevole_carapace = 15,
    poop = 10,
    boneshard = 3,
})

-- 猪城（含一岛首都和二岛女王城）
WEIGHTED_VINE_LOOT["PIGTOPIA"] = WithMineralFill({
    poop = 20,
    oinc = 10,
    oinc10 = 3,
    pigskin = 2,
    oinc100 = 1,
})

-- 城市外围（一、二岛耕地）
WEIGHTED_VINE_LOOT["EDGE_OF_PIGTOPIA"] = WithMineralFill({
    poop = 20,
    oinc = 7.5,
    pigskin = 2,
    teatree_nut = 5,
})

-- 顶峰岛峰顶
WEIGHTED_VINE_LOOT["PINCALE"] = WithMineralFill({
    redgem = 2.5,
    bluegem = 2.5,
    purplegem = 2.5,
}, true)

-- 失落雨林（不老泉所在群系）
WEIGHTED_VINE_LOOT["PUGALISK_FOUNTAIN"] = WithMineralFill({
    weevole_carapace = 5,
    boneshard = 10,
    poop = 10,
    redgem = 4,
    bluegem = 4,
})

local TASKS = {
    -- 【一岛(主岛)】 锁 LOCKS.JUNGLE_DEPTH_1 / CIVILIZATION_1 / 2 / ISLAND_2
    ["Edge_of_the_unknown"]         = "MIXED_TERRAIN",               -- → 未知边缘群系 ✓
    ["Edge_of_the_unknown_2"]       = "MIXED_TERRAIN",               -- → 未知边缘二群系 ✓
    ["painted_sands"]               = "PAINTED_SANDS",               -- → 彩绘沙地群系 ✓
    ["plains"]                      = "PLAINS",                      -- → 平原群系 ✓
    ["rainforests"]                 = "WILD_RAINFOREST",             -- → 雨林群系 ✓
    ["rainforest_ruins"]            = "WILD_RAINFOREST",             -- → 雨林遗迹群系 ✓
    ["plains_ruins"]                = "PLAINS",                      -- → 平原遗迹群系 ✓
    ["Edge_of_civilization"]        = "EDGE_OF_PIGTOPIA",            -- → 耕地群系 ✓
    ["Pigtopia"]                    = "PIGTOPIA",                    -- → 猪伯利镇 ✓(对应 wiki 一项)
    ["Pigtopia_capital"]            = "PIGTOPIA",                    -- ✗ wiki 未列(一岛首都,锁 CIVILIZATION_2)
    ["Deep_rainforest"]             = "DEEP_RAINFOREST",             -- ✗ wiki 未列(茂密雨林群系,与 Edge_of_civilization 同锁)
    ["Deep_rainforest_2"]           = "DEEP_RAINFOREST",             -- → 茂密雨林二群系 ✓
    ["Deep_lost_ruins_gas"]         = "DEEP_RAINFOREST",             -- → 毒气雨林群系 ✓
    ["Lost_Ruins_1"]                = "DEEP_RAINFOREST",             -- → 失落遗迹群系 ✓
    ["this_is_how_you_get_ants"]    = "DEEP_RAINFOREST",             -- → 蚁人雨林群系 ✓
    -- ["Lilypond_land"]            = "",                            -- → 莲花池群系 ✓
    -- ["Lilypond_land_2"]          = "",                            -- → 莲花池二群系 ✓
    -- ["Land_Divide_1"]            = "",                            -- ✗ 一/二岛分隔桥,wiki 未列

    -- 【二岛(皇室岛)】 锁 LOCKS.LAND_DIVIDE_1 / OTHER_JUNGLE_DEPTH_1 / 2
    ["Deep_rainforest_3"]           = "DEEP_RAINFOREST",             -- → 茂密雨林三群系 ✓
    ["Deep_rainforest_mandrake"]    = "DEEP_RAINFOREST",             -- → 曼德拉茂密雨林群系 ✓
    ["Path_to_the_others"]          = "MIXED_TERRAIN",               -- → 二岛通道群系 ✓
    ["Other_edge_of_civilization"]  = "EDGE_OF_PIGTOPIA",            -- → 二岛耕地群系 ✓
    ["Other_pigtopia"]              = "PIGTOPIA",                    -- ✗ 二岛猪城,wiki 未列
    ["Other_pigtopia_capital"]      = "PIGTOPIA",                    -- → 女王城 ✓
    -- ["Land_Divide_2"]            = "",                            -- ✗ 二/三岛分隔桥,wiki 未列

    -- 【三岛(古代岛)】 锁 LOCKS.LOST_JUNGLE_DEPTH_2
    ["Deep_lost_ruins4"]            = "DEEP_RAINFOREST",             -- → 深层失落遗迹群系 ✓
    ["lost_rainforest"]             = "PUGALISK_FOUNTAIN",             -- → 失落雨林群系 ✓
    -- ["Land_Divide_3"]            = "",                            -- ✗ 三/四岛分隔桥,wiki 未列

    -- 【四岛(顶峰岛)】 锁 LOCKS.PINACLE
    ["pincale"]                     = "PINCALE",                     -- → 峰顶群系 ✓
    -- ["Land_Divide_4"]            = "",                            -- ✗ 四/五岛分隔桥,wiki 未列

    -- 【五岛(远古岛)】 锁 LOCKS.WILD_JUNGLE_DEPTH_1 / 2
    ["Deep_wild_ruins4"]            = "DEEP_RAINFOREST",             -- → 深层狂野遗迹群系 ✓
    ["wild_rainforest"]             = "WILD_RAINFOREST",             -- → 荒野雨林群系 ✓
    ["wild_ancient_ruins"]          = "DEEP_RAINFOREST",             -- → 狂野古代遗迹群系 ✓
}

local reward_symbols = {
    "oinc", "oinc10", "oinc100",
    "weevole_carapace", "charcoal", "iron", "venus_stalk", "pigskin",
    "feather_thunder", "vine", "burr", "teatree_nut",
}

for _, prefab in ipairs(reward_symbols) do
    VINE_LOOT_DATA[prefab] = {build = "pl_swap_items", symbols = {"swap_" .. prefab}}
end

local ROOMS = {

}

local STATIC_LAYOUTS = {

}

local EXTRA_LOOT = {
    --[[
    ["WEB_CREEP"] = {
        test_fn = function(inst)
            return TheWorld.GroundCreep:OnCreep(inst.Transform:GetWorldPosition())
        end,
        loot = function(inst, currenttotalweight)
            return {
                ["silk"] = currenttotalweight * SILK_LOOT_MULTIPLIER,
            }
        end,
    },
    ]]
}

local AREA = {
    --[[
    ["VENT_AREA"] = function()
        local riftspawner = TheWorld.components.riftspawner
        if riftspawner and riftspawner:IsShadowPortalActive() then
            return "VENT_AREA_SHADOW_RIFT"
        end
    end,
    ]]
}

for k, v in pairs(TASKS) do
    TASKS_TO_LOOT_KEY[k] = v
end

for k, v in pairs(ROOMS) do
    ROOMS_TO_LOOT_KEY[k] = v
end

for k, v in pairs(STATIC_LAYOUTS) do
    STATIC_LAYOUTS_TO_LOOT_KEY[k] = v
end

for k, v in pairs(EXTRA_LOOT) do
    EXTRA_LOOT_MODIFIERS[k] = v
end

for k, v in pairs(AREA) do
    AREA_MODIFIER_FNS[k] = v
end
