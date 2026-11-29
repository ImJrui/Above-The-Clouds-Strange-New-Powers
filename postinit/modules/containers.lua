GLOBAL.setfenv(1, GLOBAL)

local params = require("containers").params

local widget = {
    slotpos = {},
    slotbg = {},
    animbank = "ui_icepack_2x3",
    animbuild = "ui_icepack_2x3",
    opensound = "dontstarve_DLC003/common/objects/coins/2",
    closesound = "dontstarve_DLC003/common/objects/coins/1",
    pos = Vector3(75, 195, 0),
    side_align_tip = 160,
}
local slot_background = {
    atlas = "images/hud/plrebalance_inventoryimages.xml",
    image = "plreb_oinc_piggy_bank_slot.tex",
}
for y = 0, 2 do
    for x = 0, 1 do
        table.insert(widget.slotpos, Vector3(-163 + 75 * x, 73 - 75 * y, 0))
        table.insert(widget.slotbg, slot_background)
    end
end

local function IsCoin(_, item)
    return item.prefab == "oinc"
        or item.prefab == "oinc10"
        or item.prefab == "oinc100"
        or item.prefab == "dubloon"
end

params.plreb_oinc_piggy_bank = {
    widget = widget,
    type = "chest",
    itemtestfn = IsCoin,
    priorityfn = IsCoin,
}
