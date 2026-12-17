local SHOPTYPES = {

    DEFAULT = {
        "rocks",
        "flint",
        "goldnugget",
    },

    skyworthy_shop = { --TODO: split into multiple rooms
		--webber's spiders
        { "moonglass",          "oinc", 3  },
        { "fig",                "oinc", 3  },
        { "spidereggsack",      "oinc", 50 },
		
		--warly's seeds
        { "tomato",             "oinc", 2  },
        { "potato",             "oinc", 5  },
        { "garlic",             "oinc", 5  },
        { "onion",              "oinc", 5  },
        { "pepper",             "oinc", 10 },
        { "saltrock",           "oinc", 3  },
		
		--megan
        { "rabbit",                     "oinc", 5   },
        { "rabbithat",                  "oinc", 5   },
        { "manrabbit_tail",             "oinc", 5   },
        { "rabbithouse_blueprint",      "oinc", 50  },
		
		--hamlet nonrenewables
        -- { "dug_nettle",                 "oinc", 5   },

        --others
        { "red_cap",                         "oinc", 1   },
        { "moon_cap",                        "oinc", 10  },
        { "tentaclespots",                   "oinc", 5   },
        { "bee",                             "oinc", 5   },
        { "beebox_blueprint",                "oinc", 100 },
        { "saltbox_blueprint",               "oinc", 100 },
        { "soil_amender",                    "oinc", 10  },
        { "premiumwateringcan",              "oinc", 50  },
        { "glasscutter_blueprint",           "oinc", 200 },
        { "nightstick_blueprint",            "oinc", 100 },
        { "dragonflyfurnace_blueprint",      "oinc", 200 },
        
    },
	skyworthy_shop_2 = { --TODO: split into multiple rooms
		
		--ruins
        --[[{ "skeletonhat",            "oinc", 100  },
        { "armorskeleton",              "oinc", 100  },
        { "thurible",                   "oinc", 100  },]]--
        
        { "yellowamulet",				"pedestal_key", 1  },
        { "greenamulet",				"pedestal_key", 1  },
        { "orangeamulet",				"pedestal_key", 1  },
        { "yellowstaff",				"pedestal_key", 1  },
        { "greenstaff", 				"pedestal_key", 1  },
        { "orangestaff",				"pedestal_key", 1  },
        { "opalstaff",					"waterdrop", 1  },
        { "ruinshat",					"pedestal_key", 1  },
        { "armorruins",				"pedestal_key", 1  },
        { "ruins_bat",				"pedestal_key", 1  },
    },
	skyworthy_shop_3 = { --TODO: split into multiple rooms
		
		--moonquay
        { "dug_bananabush",            "oinc", 20   },
        { "palmcone_seed",             "oinc", 10   },
        { "turf_monkey_ground",        "oinc", 5    },
        { "dock_kit",                  "oinc", 20   },
        { "dock_woodposts_item",       "oinc", 5    },
        { "boat_cannon_kit",           "oinc", 50   },
        { "cannonball_rock_item",      "oinc", 10   },
		
		--lunar
        { "dug_rock_avocado_bush",          "oinc", 20  },
        { "bullkelp_root",                  "oinc", 20  },
		
		--toad
        { "shroom_skin",                    "oinc", 50  },
        { "mushroom_light_blueprint",       "oinc", 400 },
        { "mushroom_light2_blueprint",      "oinc", 500 },

        --pearl
        { "hermit_bundle_shells",             "oinc", 20  },
        { "turf_shellbeach",                 "oinc", 5   },
    },
}

return {SHOPTYPES = SHOPTYPES}
