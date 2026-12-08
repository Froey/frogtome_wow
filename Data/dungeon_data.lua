local _, Frogtome = ...
if not Frogtome.Data then
	Frogtome.Data = {}
end
Frogtome.Data.DungeonData = {}

local DungeonData = Frogtome.Data.DungeonData

----------------------
-- Data Definitions --
----------------------

-- A dictionary of dungeons, including IDs for quests associated with them.
DungeonData.Dungeons = {
	{
		["Zone"] = "Orgrimmar",
		["Name"] = "Ragefire Chasm",
		["MinLevel"] = 13,
		["MaxLevel"] = 18,
		["Quests"] = {
			-- Horde
			5728,
			5761,
			5723,
			5722,
			5725
		},
		["MidQuests"] = {
			-- Horde
			5724
		}
	},
	{
		["Zone"] = "Ironforge",
		["Name"] = "The Hall of Thanes",
		["MinLevel"] = 13,
		["MaxLevel"] = 20,
		["Quests"] = {
			-- Alliance
			96393,
			96394,
			96403
		},
		["MidQuests"] = {
			-- Alliance
			96395,
			98423
		}
	},
	{
		["Zone"] = "Orgrimmar",
		["Name"] = "Ruins of Lordaeron",
		["MinLevel"] = 15,
		["MaxLevel"] = 22,
		["Quests"] = {
			-- Horde
			92422,
			95216,
			92401,
			92421
		},
		["MidQuests"] = {
			-- Alliance
			92415,
			95195,
			95250,
			95189,
			-- Horde
			97288,
			95204
		}
	},
	{
		["Zone"] = "The Barrens",
		["Name"] = "Wailing Caverns",
		["MinLevel"] = 15,
		["MaxLevel"] = 24,
		["Quests"] = {
			-- Neutral
			1491,
			959,
			1486,
			1487,
			-- Horde
			914,
			962
		},
		["MidQuests"] = {
			-- Neutral
			6981
		}
	},
	{ -- VERIFIED: H
		["Zone"] = "Westfall",
		["Name"] = "Deadmines",
		["MinLevel"] = 17,
		["MaxLevel"] = 26,
		["Quests"] = {
			-- Alliance
			166,
			167,
			168,
			214,
			2040,
			92753
		},
		["MidQuests"] = {
			-- Alliance
			373
		}
	},
	{ -- VERIFIED: H
		["Zone"] = "Silverpine Forest",
		["Name"] = "Shadowfang Keep",
		["MinLevel"] = 20,
		["MaxLevel"] = 30,
		["Quests"] = {
			-- Horde
			1013,
			1014,
			1098
		},
		["MidQuests"] = {
		}
	},
	{ -- VERIFIED: H
		["Zone"] = "Stormwind City",
		["IntendedFor"] = "Alliance",
		["Name"] = "The Stockade",
		["MinLevel"] = 22, -- TODO: Needs Verifying
		["MaxLevel"] = 30, -- TODO: Needs Verifying
		["Quests"] = {
			377,
			378,
			386,
			387,
			388,
			391
		},
		["MidQuests"] = {
		}
	},
	{ -- VERIFIED: H
		["Zone"] = "Ashenvale",
		["Name"] = "Blackfathom Deeps",
		["MinLevel"] = 24,
		["MaxLevel"] = 32,
		["Quests"] = {
			971,
			1198,
			1199,
			1275,
			-- Horde
			6563,
			6565,
			6921
		},
		["MidQuests"] = {
			1200,
			-- Horde
			6564,
			6561,
			6922
		}
	},
	{ -- VERIFIED: H
		["Zone"] = "Wetlands",
		["Name"] = "Excavation Site: Wetlands",
		["MinLevel"] = 26,
		["MaxLevel"] = 33,
		["Quests"] = {
			95646,
			95647,
			95772,
			98815,
			-- Alliance
			-- Horde
			95682,
			95697
		},
		["MidQuests"] = {
			95809,
			95810,
			-- Alliance
			-- Horde
			95664
		}
	},
	{ -- VERIFIED: H
		["Zone"] = "Alterac Mountains",
		["Name"] = "City of Dalaran",
		["MinLevel"] = 28,
		["MaxLevel"] = 35,
		["Quests"] = {
			92456,
			92457,
			92458,
			92489,
			-- Alliance
			-- Horde
			96984,
			96986,
			96988
		},
		["MidQuests"] = {
			-- Horde
			96987
		}
	},
	{ -- VERIFIED: H
		["Zone"] = "The Barrens",
		["Name"] = "Razorfen Kraul",
		["MinLevel"] = 29,
		["MaxLevel"] = 38,
		["Quests"] = {
			-- Neutral
			1221,
			-- Alliance
			1101,
			-- Horde
			1102,
			1109
		},
		["MidQuests"] = {
			-- Neutral
			1144,
			-- Alliance
			1142,
			-- Horde
			6522
		}
	},
	{ -- VERIFIED: H
		["Zone"] = "Dun Morogh",
		["Name"] = "Gnomeregan",
		["MinLevel"] = 29,
		["MaxLevel"] = 38,
		["Quests"] = {
			2841,
			2843,
			2922,
			2924,
			2928,
			2929,
			2930
		},
		["MidQuests"] = {
			2904,
			2945,
			2962
		}
	},
	{ -- VERIFIED: H
		["Zone"] = "Tirisfal Glades",
		["Name"] = "Scarlet Graveyard",
		["MinLevel"] = 30,
		["MaxLevel"] = 38,
		["Quests"] = {
			-- Horde
			1113
		},
		["MidQuests"] = {
			-- Horde
			1051
		}
	},
	{ -- VERIFIED: H
		["Zone"] = "Tirisfal Glades",
		["Name"] = "Scarlet Library",
		["MinLevel"] = 33,
		["MaxLevel"] = 41,
		["Quests"] = {
			-- Alliance
			1053,
			1050,
			96800,
			-- Horde
			1048,
			1049,
			1113,
			1160
		},
		["MidQuests"] = {
		}
	},
	{ -- VERIFIED: H
		["Zone"] = "Stranglethorn Vale",
		["Name"] = "The Drowned City",
		["MinLevel"] = 35,
		["MaxLevel"] = 42,
		["Quests"] = {
			-- Neutral
			95789,
			95791,
			-- Alliance
			95787,
			95788,
			97130,
			-- Horde
			95775,
			95776,
			96774
		},
		["MidQuests"] = {
		}
	},
	{ -- VERIFIED: H
		["Zone"] = "Tirisfal Glades",
		["Name"] = "Scarlet Armory",
		["MinLevel"] = 36,
		["MaxLevel"] = 44,
		["Quests"] = {
			-- Alliance
			1053,
			-- Horde
			1048,
			1113
		},
		["MidQuests"] = {
		}
	},
	{ -- VERIFIED: H
		["Zone"] = "The Barrens",
		["Name"] = "Razorfen Downs",
		["MinLevel"] = 37,
		["MaxLevel"] = 46,
		["Quests"] = {
			-- Alliance
			3636,
			96773,
			-- Horde
			6521,
			3341,
			97196
		},
		["MidQuests"] = {
			-- Neutral
			6626,
			3523,
			3525
		}
	},
	{ -- VERIFIED: H
		["Zone"] = "Tirisfal Glades",
		["Name"] = "Scarlet Cathedral",
		["MinLevel"] = 38,
		["MaxLevel"] = 46,
		["Quests"] = {
			-- Alliance
			1053,
			-- Horde
			1048,
			1113
		},
		["MidQuests"] = {
		}
	},
	{ -- VERIFIED: H
		["Zone"] = "Riverglades",
		["Name"] = "Krol'dok Stronghold",
		["MinLevel"] = 40,
		["MaxLevel"] = 47,
		["Quests"] = {
			-- Horde
			94968,
			94972,
			94975
		},
		["MidQuests"] = {
			-- Horde
			94973
		}
	},
	{ -- VERIFIED: H
		["Zone"] = "Badlands",
		["Name"] = "Uldaman",
		["MinLevel"] = 41,
		["MaxLevel"] = 51,
		["Quests"] = {
			17,
			704,
			721,
			1139,
			1360,
			2200,
			2398,
			-- Neutral
			709,
			2418,
			-- Alliance
			-- Horde
			2202,
			2342,
			2283,
			2284,
			2339
		},
		["MidQuests"] = {
			722,
			723,
			2201,
			2204,
			2240,
			-- Neutral
			2278,
			-- Alliance
			2198,
			-- Horde
			2318
		}
	},
	{ -- VERIFIED: H
		["Zone"] = "Tanaris",
		["Name"] = "Zul'Farrak",
		["MinLevel"] = 44,
		["MaxLevel"] = 54,
		["Quests"] = {
			-- Neutral
			2768,
			2846,
			2865,
			3042,
			2770,
			3527,
			-- Alliance
			2991,
			-- Horde
			2936,
			96775
		},
		["MidQuests"] = {
		}
	},
	{ -- VERIFIED: H
		["Zone"] = "Desolace",
		["Name"] = "Maraudon",
		["MinLevel"] = 46,
		["MaxLevel"] = 55,
		["Quests"] = {
			-- Neutral
			7067,
			7028,
			93404,
			-- Alliance
			7041,
			7070,
			7065,
			-- Horde
			7064,
			7029,
			7068,
			96776
		},
		["MidQuests"] = {
			-- Neutral
			7044,
			7046,
			7066
		}
	},
	{ -- VERIFIED: H
		["Zone"] = "Dustwallow Marsh",
		["Name"] = "Alcaz Prison",
		["MinLevel"] = 48,
		["MaxLevel"] = 55,
		["Quests"] = {
			-- Alliance
			96772,
			96381,
			95262,
			-- Horde
			95309,
			96332,
			96334
		},
		["MidQuests"] = {
			-- Horde
			96335,
			96337,
			95454,
			96369,
			95483
		}
	},
	{ -- VERIFIED: H
		["Zone"] = "Swamp of Sorrows",
		["Name"] = "Sunken Temple",
		["MinLevel"] = 50,
		["MaxLevel"] = 60,
		["Quests"] = {
			-- Neutral
			1446,
			3446,
			3447,
			3528,
			-- Alliance
			1475,
			4143,
			-- Horde
			1445,
			4146
		},
		["MidQuests"] = {
			-- Neutral
			3373
		}
	},
	{ -- VERIFIED: H
		["Zone"] = "Searing Gorge",
		["Name"] = "Blackrock Depths",
		["MinLevel"] = 52,
		["MaxLevel"] = 60,
		["Quests"] = {
			-- Neutral
			3802,
			4024,
			4123,
			4136,
			-- Alliance
			-- Horde
			3906,
			3907,
			3981,
			4003,
			7201,
			4132,
			4134,
			4063,
			4081,
			4082,
			97197
		},
		["MidQuests"] = {
			-- Neutral
			4201,
			-- Horde
			3982,
			4001
		}
	},
	{ -- VERIFIED: H
		["Zone"] = "Feralas",
		["Name"] = "Dire Maul (East)",
		["MinLevel"] = 54,
		["MaxLevel"] = 60,
		["Quests"] = {
			-- Neutral
			5526,
			7441,
			-- Alliance
			7488,
			-- Horde
			7489
		},
		["MidQuests"] = {
		}
	},
	{ -- VERIFIED: H
		["Zone"] = "Searing Gorge",
		["Name"] = "Lower Blackrock Spire",
		["MinLevel"] = 55,
		["MaxLevel"] = 60,
		["Quests"] = {
			-- Neutral
			4729,
			4862,
			4866,
			-- Alliance
			-- Horde
			4724,
			4981,
			4903
		},
		["MidQuests"] = {
			-- Neutral
			4742,
			4867,
			4788,
			-- Alliance
			-- Horde
			4982
		}
	},
	{ -- VERIFIED: H
		["Zone"] = "Azshara",
		["Name"] = "Blackmaw Hold",
		["MinLevel"] = 55,
		["MaxLevel"] = 60,
		["Quests"] = {
			-- Neutral
			92066,
			92069,
			96246,
			92065,
			-- Alliance
			97173,
			92344,
			-- Horde
			97198,
			92343
		},
		["MidQuests"] = {
			-- Neutral
			92070
		}
	},
	{ -- VERIFIED: H
		["Zone"] = "Feralas",
		["Name"] = "Dire Maul (West)",
		["MinLevel"] = 56,
		["MaxLevel"] = 60,
		["Quests"] = {
		},
		["MidQuests"] = {
			-- Neutral
			7461
		}
	},
	{ -- VERIFIED: H
		["Zone"] = "Feralas",
		["Name"] = "Dire Maul (North)",
		["MinLevel"] = 56,
		["MaxLevel"] = 60,
		["Quests"] = {
			-- Neutral
			-- Alliance
			7482,
			-- Horde
			7481
		},
		["MidQuests"] = {
			-- Neutral
			5525,
			5518,
			5528,
			7703
		}
	},
	{ -- VERIFIED: H
		["Zone"] = "Un'Goro Crater",
		["Name"] = "The Shaper's Terrace",
		["MinLevel"] = 58,
		["MaxLevel"] = 60,
		["Quests"] = {
			-- Alliance
			95924,
			95925,
			-- Horde
			95928,
			97049,
			95926
		},
		["MidQuests"] = {
			-- Alliance
			95790
		}
	},
	{ -- VERIFIED: H
		["Zone"] = "Eastern Plaguelands",
		["Name"] = "Stratholme (Main Gate)",
		["MinLevel"] = 58,
		["MaxLevel"] = 60,
		["Quests"] = {
			-- Neutral
			5122,
			5214,
			5251,
			5282,
			5848
		},
		["MidQuests"] = {
			5262
		}
	},
	{ -- NEEDS VERIFIED
		["Zone"] = "Eastern Plaguelands",
		["Name"] = "Stratholme (Service Gate)",
		["MinLevel"] = 58,
		["MaxLevel"] = 60,
		["Quests"] = {
			-- Neutral
			5243,
			5212,
			5213,
			5263,
			-- Horde
			6163
		},
		["MidQuests"] = {
			-- Neutral
			5215
		}
	},
	{ -- NEEDS VERIFIED
		["Zone"] = "Western Plaguelands",
		["Name"] = "Scholomance",
		["MinLevel"] = 58,
		["MaxLevel"] = 60,
		["Quests"] = {
			-- Neutral
			5529,
			5382,
			5515,
			5384,
			4771,
			5466,
			-- Alliance
			5343,
			-- Horde
			5341
		},
		["MidQuests"] = {
			-- Neutral
			5582
		}
	},
	{ -- NEEDS VERIFIED
		["Zone"] = "Searing Gorge",
		["Name"] = "Upper Blackrock Spire",
		["MinLevel"] = 59,
		["MaxLevel"] = 60,
		["Quests"] = {
			-- Neutral
			4735,
			6821,
			-- Alliance
			4764,
			5102,
			6502,
			-- Horde
			4768,
			4974,
			6602
		},
		["MidQuests"] = {
			-- Neutral
			7761
		}
	}
}
