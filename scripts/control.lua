-- ITEM LOGIC
-- Check if player has at least 1 of following item
function has(item)
	if type(item) == "boolean" then return item end
	if item == "lantern" or item == "lamp" then
		return Tracker:ProviderCountForCode("lantern") >= 1 and canRefillOil() > AccessibilityLevel.None
	elseif item == "p_bow" or item == "bow" or item == "smallquiver" or item == "mediumquiver" or item == "largequiver" then
		if not canGetArrows() then return false end
	end
	return Tracker:ProviderCountForCode(item) >= 1
end

-- Check if player has any of following items
function hasAny(items)
	local level = AccessibilityLevel.None
	for _, item in ipairs(items) do
		if type(item) == "table" then
			level = math.max(level, hasAny(item))
		elseif type(item) == "string" then
			if has(item) then
				level = math.max(level, AccessibilityLevel.Normal)
			end
		elseif type(item) == "boolean" then
			if item then
				level = math.max(level, AccessibilityLevel.Normal)
			end
		elseif type(item) == "function" then
			local item = item()
			if item then
				level = math.max(level, AccessibilityLevel.Normal)
			end
		else
			level = math.max(level, item)
		end
		if level == AccessibilityLevel.Normal or ((level == AccessibilityLevel.SequenceBreak) and Tracker:FindObjectForCode("glitcheson")) then
			return AccessibilityLevel.Normal
		end
	end
	return level
end

-- Check if player has all following items
function hasAll(items)
	local level = AccessibilityLevel.Normal
	for _, item in ipairs(items) do
		if type(item) == "table" then
			level = math.min(level, hasAll(item))
		elseif type(item) == "string" then
			if not has(item) then
				level = AccessibilityLevel.None
			end
		elseif type(item) == "boolean" then
			if not item then
				level = AccessibilityLevel.None
			end
		elseif type(item) == "function" then
			local item = item()
			if not item or (item == AccessibilityLevel.None) then
				level = AccessibilityLevel.None
			end
		else
			level = math.min(level, item)
		end
		if level == AccessibilityLevel.None then
			return AccessibilityLevel.None
		end
	end
	if  level == AccessibilityLevel.SequenceBreak and Tracker:FindObjectForCode("glitcheson") then
		level = AccessibilityLevel.Normal
	end
	return level
end

-- Check if player has at least X items
function hasAmount(item, amount)
	return Tracker:ProviderCountForCode(item) >= amount
end

-- Check if player does not have item
function Not(code)
	return not Tracker:ProviderCountForCode(code)
end

-- Helper function to return AccessibilityLevel.SequenceBreak or
-- AccessibilityLevel.Normal if player can reach a specific area
function map(items, func)
	local result = {}
	for _, item in ipairs(items) do
		table.insert(result, func(item))
	end
	return result
end


CANACCESS_ACTIVE = {count = 0}
function _canAccess(targetnode, exclude)
	if CANACCESS_ACTIVE[targetnode] then
		return AccessibilityLevel.None
	end
	CANACCESS_ACTIVE[targetnode] = 1
	CANACCESS_ACTIVE.count = CANACCESS_ACTIVE.count + 1
	local function finish(result)
		CANACCESS_ACTIVE.count = CANACCESS_ACTIVE.count - 1
		if CANACCESS_ACTIVE.count == 0 then
			CANACCESS_ACTIVE = {count = 0}
		end
		return result
	end
	print(CANACCESS_ACTIVE.count.." "..targetnode)
	local queue = {targetnode}
	local queueseq = {}
	local visited = {}
	while #queue > 0 do
		local current = table.remove(queue, 1)
		local edges = ER_NODES[current]
		if edges["spawn"] then
			return finish(AccessibilityLevel.Normal)
		end
		if not visited[current] then
			visited[current] = true
			for _, edge in pairs(edges) do
				local from, flags, to = edge:match("(.*)__(.*)__(.*)")
				local accessrules = ER_EDGES[edge]
				if edge == exclude then
					--skip
				elseif not accessrules[1] or not accessrules[1][1] or (accessrules[1][1]() > AccessibilityLevel.None) then
					table.insert(queue, from)
				elseif accessrules[2] and (not accessrules[2][1] or (accessrules[2][1]() > AccessibilityLevel.None)) then
					table.insert(queueseq, from)
				end
			end
		end
	end
	while #queueseq > 0 do
		local current = table.remove(queueseq, 1)
		local edges = ER_NODES[current]
		if edges["spawn"] then
			return finish(AccessibilityLevel.SequenceBreak)
		end
		if not visited[current] then
			visited[current] = true
			for _, edge in pairs(edges) do
				local from, flags, to = edge:match("(.*)__(.*)__(.*)")
				local accessrules = ER_EDGES[edge]
				if edge == exclude then
					--skip
				elseif not accessrules[1] or not accessrules[1][1] or accessrules[1][1]()
				or (accessrules[2] and (not accessrules[2][1] or accessrules[2][1]())) then
					table.insert(queueseq, from)
				end
			end
		end
	end
	return finish(AccessibilityLevel.None)
end

function occupyRoomSetting()
	ER_NODES = {}
	initNodes()
	vanillaRoomAlways()
	print(Tracker:FindObjectForCode("exteriorshuffledoff"))
	if Tracker:FindObjectForCode("exteriorshuffledoff") then
		vanillaRoomExterior()
	else
		for item in pairs(EXT_ER_ITEMS_A) do
			if item.ItemState.Active then
				local from, to, from2, to2 = item:match("(.*)_TO_(.*)_LEADS_(.*)_TO_(.*)")
				table.insert(ER_NODES[to2], from.."__EXT_A__"..to)
			end
		end
		for item in pairs(EXT_ER_ITEMS_B) do
			if item.ItemState.Active then
				local from, to, from2, to2 = item:match("(.*)_TO_(.*)_LEADS_(.*)_TO_(.*)")
				table.insert(ER_NODES[to2], from.."__EXT_B__"..to)
			end
		end
	end
	if Tracker:FindObjectForCode("interiorshuffledoff") then
		vanillaRoomInterior()
	else
		for item in pairs(INT_ER_ITEMS_A) do
			if item.ItemState.Active then
				local from, to, from2, to2 = item:match("(.*)_TO_(.*)_LEADS_(.*)_TO_(.*)")
				table.insert(ER_NODES[to2], from.."__INT_A__"..to)
			end
		end
		for item in pairs(INT_ER_ITEMS_B) do
			if item.ItemState.Active then
				local from, to, from2, to2 = item:match("(.*)_TO_(.*)_LEADS_(.*)_TO_(.*)")
				table.insert(ER_NODES[to2], from.."__INT_B__"..to)
			end
		end
	end
	if Tracker:FindObjectForCode("onewayshuffledoff") then
		vanillaRoomOneway()
	else
		for item in pairs(OOW_ER_ITEMS) do
			if item.ItemState.Active then
				local from, to, from2, to2 = item:match("(.*)_TO_(.*)_LEADS_(.*)_TO_(.*)")
				table.insert(ER_NODES[to2], from.."__OOW_A__"..to)
			end
		end
	end
	if Tracker:FindObjectForCode("caveshuffledoff") then
		vanillaRoomCave()
	else
		for item in pairs(CAV_ER_ITEMS_A) do
			if item.ItemState.Active then
				local from, to, from2, to2 = item:match("(.*)_TO_(.*)_LEADS_(.*)_TO_(.*)")
				table.insert(ER_NODES[to2], from.."__CAV_A__"..to)
			end
		end
		for item in pairs(CAV_ER_ITEMS_B) do
			if item.ItemState.Active then
				local from, to, from2, to2 = item:match("(.*)_TO_(.*)_LEADS_(.*)_TO_(.*)")
				table.insert(ER_NODES[to2], from.."__CAV_B__"..to)
			end
		end
	end
	if Tracker:FindObjectForCode("grottoshuffledoff") then
		vanillaRoomGrotto()
	else
		for item in pairs(GRO_ER_ITEMS_A) do
			if item.ItemState.Active then
				local from, to, from2, to2 = item:match("(.*)_TO_(.*)_LEADS_(.*)_TO_(.*)")
				table.insert(ER_NODES[to2], from.."__GRO_A__"..to)
			end
		end
		for item in pairs(GRO_ER_ITEMS_B) do
			if item.ItemState.Active then
				local from, to, from2, to2 = item:match("(.*)_TO_(.*)_LEADS_(.*)_TO_(.*)")
				table.insert(ER_NODES[to2], from.."__GRO_B__"..to)
			end
		end
	end
	if Tracker:FindObjectForCode("dungeonshuffledoff") then
		vanillaRoomDungeon()
		vanillaRoomDungeonHyruleCastle()
		vanillaRoomBossexit()
	elseif Tracker:FindObjectForCode("dungeonshuffledon") then
		vanillaRoomDungeonHyruleCastle()
		for item in pairs(DUN_ER_ITEMS_A) do
			if item.ItemState.Active then
				local from, to, from2, to2 = item:match("(.*)_TO_(.*)_LEADS_(.*)_TO_(.*)")
				table.insert(ER_NODES[to2], from.."__DUN_A__"..to)
			end
		end
		for item in pairs(DUN_ER_ITEMS_B) do
			if item.ItemState.Active then
				local from, to, from2, to2 = item:match("(.*)_TO_(.*)_LEADS_(.*)_TO_(.*)")
				table.insert(ER_NODES[to2], from.."__DUN_B__"..to)
			end
		end
		for item in pairs(BRE_ER_ITEMS_A) do
			if item.ItemState.Active then
				local from, to, from2, to2 = item:match("(.*)_TO_(.*)_LEADS_(.*)_TO_(.*)")
				table.insert(ER_NODES[to2], from.."__BRE_A__"..to)
			end
		end
		for item in pairs(BRE_ER_ITEMS_B) do
			if item.ItemState.Active then
				local from, to, from2, to2 = item:match("(.*)_TO_(.*)_LEADS_(.*)_TO_(.*)")
				table.insert(ER_NODES[to2], from.."__BRE_B__"..to)
			end
		end
		for item in pairs(BRE_ER_ITEMS) do
			if item.ItemState.Active then
				local from, to, from2, to2 = item:match("(.*)_TO_(.*)_LEADS_(.*)_TO_(.*)")
				table.insert(ER_NODES[to2], from.."__BRE__"..to)
			end
		end
	elseif Tracker:FindObjectForCode("dungeonshuffledhc") then
		for item in pairs(DHC_ER_ITEMS_A) do
			if item.ItemState.Active then
				local from, to, from2, to2 = item:match("(.*)_TO_(.*)_LEADS_(.*)_TO_(.*)")
				table.insert(ER_NODES[to2], from.."__DHC_A__"..to)
			end
		end
		for item in pairs(DHC_ER_ITEMS_B) do
			if item.ItemState.Active then
				local from, to, from2, to2 = item:match("(.*)_TO_(.*)_LEADS_(.*)_TO_(.*)")
				table.insert(ER_NODES[to2], from.."__DHC_B__"..to)
			end
		end
		for item in pairs(BRE_ER_ITEMS_A) do
			if item.ItemState.Active then
				local from, to, from2, to2 = item:match("(.*)_TO_(.*)_LEADS_(.*)_TO_(.*)")
				table.insert(ER_NODES[to2], from.."__BRE_A__"..to)
			end
		end
		for item in pairs(BRE_ER_ITEMS_B) do
			if item.ItemState.Active then
				local from, to, from2, to2 = item:match("(.*)_TO_(.*)_LEADS_(.*)_TO_(.*)")
				table.insert(ER_NODES[to2], from.."__BRE_B__"..to)
			end
		end
		for item in pairs(BRE_ER_ITEMS) do
			if item.ItemState.Active then
				local from, to, from2, to2 = item:match("(.*)_TO_(.*)_LEADS_(.*)_TO_(.*)")
				table.insert(ER_NODES[to2], from.."__BRE__"..to)
			end
		end
	end
	if Tracker:FindObjectForCode("bossshuffledoff") then
		vanillaRoomBoss()
	else
		for item in pairs(BOS_ER_ITEMS_A) do
			if item.ItemState.Active then
				local from, to, from2, to2 = item:match("(.*)_TO_(.*)_LEADS_(.*)_TO_(.*)")
				table.insert(ER_NODES[to2], from.."__BOS_A__"..to)
			end
		end
		for item in pairs(BOS_ER_ITEMS_B) do
			if item.ItemState.Active then
				local from, to, from2, to2 = item:match("(.*)_TO_(.*)_LEADS_(.*)_TO_(.*)")
				table.insert(ER_NODES[to2], from.."__BOS_B__"..to)
			end
		end
	end
end

function vanillaRoomAlways()
	for edge in pairs(ER_EDGES) do
		local from, flags, to = edge:match("(.*)__(.*)__(.*)")
		if flags == "TO" then
			table.insert(ER_NODES[to], edge)
		end
	end
end
function vanillaRoomExterior()
	for edge in pairs(ER_EDGES) do
		local flag, direction
		local from, flags, to = edge:match("(.*)__(.*)__(.*)")
		if flags:match("_") then
			flag, direction = flags:match("(.*)_(.*)")
		else
			flag = flags
		end
		if flag == "EXT" then
			table.insert(ER_NODES[to], edge)
		end
	end
end
function vanillaRoomInterior()
	for edge in pairs(ER_EDGES) do
		local flag, direction
		local from, flags, to = edge:match("(.*)__(.*)__(.*)")
		if flags:match("_") then
			flag, direction = flags:match("(.*)_(.*)")
		else
			flag = flags
		end
		if flag == "INT" then
			table.insert(ER_NODES[to], edge)
		end
	end
end
function vanillaRoomOneway()
	for edge in pairs(ER_EDGES) do
		local flag, direction
		local from, flags, to = edge:match("(.*)__(.*)__(.*)")
		if flags:match("_") then
			flag, direction = flags:match("(.*)_(.*)")
		else
			flag = flags
		end
		if flag == "OOW" then
			table.insert(ER_NODES[to], edge)
		end
	end
end
function vanillaRoomCave()
	for edge in pairs(ER_EDGES) do
		local flag, direction
		local from, flags, to = edge:match("(.*)__(.*)__(.*)")
		if flags:match("_") then
			flag, direction = flags:match("(.*)_(.*)")
		else
			flag = flags
		end
		if flag == "CAV" then
			table.insert(ER_NODES[to], edge)
		end
	end
end
function vanillaRoomGrotto()
	for edge in pairs(ER_EDGES) do
		local flag, direction
		local from, flags, to = edge:match("(.*)__(.*)__(.*)")
		if flags:match("_") then
			flag, direction = flags:match("(.*)_(.*)")
		else
			flag = flags
		end
		if flag == "GRO" then
			table.insert(ER_NODES[to], edge)
		end
	end
end
function vanillaRoomDungeon()
	for edge in pairs(ER_EDGES) do
		local flag, direction
		local from, flags, to = edge:match("(.*)__(.*)__(.*)")
		if flags:match("_") then
			flag, direction = flags:match("(.*)_(.*)")
		else
			flag = flags
		end
		if flag == "DUN" then
			table.insert(ER_NODES[to], edge)
		end
	end
end
function vanillaRoomDungeonHyruleCastle()
	for edge in pairs(ER_EDGES) do
		local flag, direction
		local from, flags, to = edge:match("(.*)__(.*)__(.*)")
		if flags:match("_") then
			flag, direction = flags:match("(.*)_(.*)")
		else
			flag = flags
		end
		if flag == "DHC" then
			table.insert(ER_NODES[to], edge)
		end
	end
end
function vanillaRoomBossexit()
	for edge in pairs(ER_EDGES) do
		local flag, direction
		local from, flags, to = edge:match("(.*)__(.*)__(.*)")
		if flags:match("_") then
			flag, direction = flags:match("(.*)_(.*)")
		else
			flag = flags
		end
		if flag == "BRE" then
			table.insert(ER_NODES[to], edge)
		end
	end
end
function vanillaRoomBoss()
	for edge in pairs(ER_EDGES) do
		local flag, direction
		local from, flags, to = edge:match("(.*)__(.*)__(.*)")
		if flags:match("_") then
			flag, direction = flags:match("(.*)_(.*)")
		else
			flag = flags
		end
		if flag == "BOS" then
			table.insert(ER_NODES[to], edge)
		end
	end
end




function canWarp()
	if has("shadowcrystal") then
		for _, k in pairs(WARPABLE_STAGES) do
			if canAccess(k) then
				return AccessibilityLevel.Normal
			end
		end
	end
	return AccessibilityLevel.None
end

function canGetHotSpringWater()
	return hasAll({
		hasBottle,
		hasAny({
			hasAll({
				canDefeatGoron,
				canAccess("DeathMountainElevatorLower")
			}),
			canAccess("LowerKakarikoVillage")
		})
	})
end

function hasDamagingItem()
	return hasAny({
		"sword",
		"ballchain",
		"bow",
		"boots",
		"shadowcrystal",
		"spinner",
		hasBombs
	})
end

function canSmash()
	return hasAny({
		"ballchain",
		hasBombs
	})
end

function canBurnWebs()
	return hasAny({
		"lantern",
		"ballchain",
		hasBombs
	})
end

function canDestroyWebsWithoutLantern()
	return hasAny({
		"ballchain",
		hasBombs
	})
end

function hasRangedItem()
	return hasAny({
		"ballchain",
		"slingshot",
		"bow",
		"clawshot",
		"boomerang"
	})
end

function hasShield()
	return hasAny({
		"hylianshield",
		hasAll({
			"shuffleshopsoff",
			hasAny({
				canAccess("KakarikoMaloMart"),
				canAccess("CastleTownGoronHouse")
			}),
		}),
		canAccess("DeathMountainHotSpring")
	})
end

function canUseBottledFairy()
	return hasAll({
		hasBottle,
		canAccess("LakeHylia")
	})
end

function canUseBottledFairies()
	return hasAll({
		hasBottles,
		canAccess("LakeHylia")
	})
end

function canUseOilBottle()
	return hasAll({
		"lantern",
		hasAmount("bottle", 3),
	})
end

function canLaunchBombs()
	return hasAll({
		hasAny({
			"boomerang",
			"bow"
		}),
		hasBombs
	})
end

function canCutHangingWeb()
	return hasAny({
		"clawshot",
		"bow",
		"boomerang",
		"ballchain"
	})
end

function getPlayerHealth()
	local playerHealth = 3
	playerHealth = playerHealth + (Tracker:ProviderCountForCode("heartpiece") * 0.2)
	playerHealth = playerHealth + Tracker:ProviderCountForCode("heartcontainer")
	return playerHealth
end

function canKnockDownHCPainting()
	return hasAny({
		"bow",
		hasAll({
			AccessibilityLevel.SequenceBreak,
			hasAny({
				hasAll({
					hasAny({
						hasAll({
							"sword",
							hasAmount("hiddenskill", 6)
						}),
						hasBombs
					}),
					canDoNicheStuff
				}),
				hasAll({
					"glitcheson",
					hasAny({
						canDoBSMoonBoots,
						hasAll({
							"sword",
							canDoMoonBoots
						})
					})
				})
			})
		}),
	})
end

function canBreakMonkeyCage()
	return hasAny({
		"sword",
		"boots",
		"spinner",
		"ballchain",
		"shadowcrystal",
		"bow",
		"clawshot",
		hasBombs,
		hasAll({
			AccessibilityLevel.SequenceBreak,
			hasAmount("hiddenskill", 2),
			canDoNicheStuff,
			hasShield
		})
	})
end

function canPressMinesSwitch()
	return hasAny({
		"boots",
		hasAll({
			AccessibilityLevel.SequenceBreak,
			"ballchain",
			canDoNicheStuff
		})
	})
end

function canFreeAllMonkeys()
	return hasAll({
		"boomerang",
		hasAmount("ftsmallkey", 4),
		hasAny({
			"lantern",
			hasAll({
				hasAmount("ftsmallkey", 4),
				hasAny({
					"boots",
					hasBombs
				})
			})
		}),
		canBreakMonkeyCage,
		canBurnWebs,
		canDefeatBokoblin
	})
end

function canKnockDownHangingBaba()
	return hasAny({
		"bow",
		"clawshot",
		"boomerang",
		"slingshot"
	})
end

function canBreakWoodenDoor()
	return hasAny({
		"shadowcrystal",
		"sword",
		canSmash,
		hasAll({
			AccessibilityLevel.SequenceBreak,
			canUseBacksliceAsSword
		})
	})
end

function hasBombs()
	return hasAll({
		"bombbag",
		hasAny({
			hasAll({
				"fishingrod",
				canAccess("EldinFieldWaterBombFishGrotto"),
			}),
			canAccess("KakarikoBarnesBombShopLower"),
			canAccess("CityinTheSkyEntrance")
		})
	})
end

function hasWaterBombs()
	return hasAll({
		"waterbomb",
		"bombbag",
		hasAny({
			hasAll({
				"fishingrod",
				canAccess("EldinFieldWaterBombFishGrotto")
			}),
			hasAll({
				canAccess("KakarikoBarnesBombShopLower"),
				canAccess("CastleTownMaloMart")
			}),
			canAccess("KakarikoBarnesBombShopLower")
		})
	})
end
function canUseWaterBombs()
	return hasWaterBombs
end

function canGetArrows()
	return hasAny({
		hasAll({
			"gmcompleted",
			canAccess("KakarikoMaloMart")
		}),
		hasAll({
			"shuffleshopsoff",
			canAccess("CastleTownGoronHouseBalcony")
		}),
		canAccess("LostWoods")
	})
end

function canRefillOil()
	return hasAny({
		hasAll({
			"shuffleshopsoff",
			canAccess("CastleTownGoronHouse")
		}),
		hasAll({
			"gmcompleted",
			canAccess("LowerKakarikoVillage")
		}),
		hasAll({
			"dclawshot",
			canDefeatBokoblin,
			canDefeatLizalfos,
			canDefeatDarknut,
			canAccess("HyruleCastleMainHall")
		}),
		hasAll({
			canSmash,
			canAccess("LakeHyliaLongCave"),
		}),
		hasAll({
			canDestroyWebsWithoutLantern,
			canDefeatChu,
			canAccess("EldinLanternCave")
		}),
		hasAll({
			canSmash,
			canAccess("HyruleCastleGraveyard")
		}),
		canAccess("DeathMountainHotSpring"),
		canAccess("CityinTheSkyEntrance"),
		canAccess("OrdonSerasShop"),
		canAccess("NorthFaronWoods"),
		canAccess("SouthFaronWoods"),
		canAccess("ArbitersGroundsEntrance")
	})
end

function canCompletePrologue()
	return hasAny({
		"skipprologueon",
		hasAll({
			canDefeatBokoblin,
			canAccess("NorthFaronWoods")
		})
	})
end

function canCompleteGoats1()
	return hasAny({
		"skipprologueon",
		canAccess("OrdonRanch")
	})
end

function canCompleteMDH()
	return hasAny({
		"skipmdhon",
		hasAll({
			"ltcompleted",
			canAccess("CastleTownSouth")
		})
	})
end

function canMidnaCharge()
	return hasAny({
		canCompleteMDH,
		allTwilightCleared
	})
end

function canStrikePedestal()
	return hasAny({
		hasAll({
			"woodensword",
			"ttwooden"
		}),
		hasAll({
			"ordonsword",
			"ttordon"
		}),
		hasAll({
			"mastersword",
			"ttmaster"
		}),
		hasAll({
			"glowingmastersword",
			"ttlight"
		}),
	})
end

function canClearForest()
	return hasAll({
		hasAny({
			"ftcompleted",
			"faronwoodsopenon"
		}),
		canCompletePrologue,
		faronTwilightCleared
	})
end

function faronTwilightCleared()
	return hasAny({
		"farontwilightclearedon",
		hasAll({
			hasAny({
				"bonksdodamageoff",
				hasAll({
					"bonksdodamageon",
					hasAny({
						Not("ohko"),
						canUseBottledFairies
					})
				}),
			}),
			canCompletePrologue,
			canAccess("SouthFaronWoods"),
			canAccess("FaronWoodsCorosHouseLower"),
			canAccess("MistAreaNearFaronWoodsCave"),
			canAccess("NorthFaronWoods"),
			canAccess("OrdonSpring")
		})
	})
end
function canCompleteFaronTwilight()
	return faronTwilightCleared
end

function eldinTwilightCleared()
	return hasAny({
		"eldintwilightclearedon",
		hasAll({
			hasAny({
				"bonksdodamageoff",
				hasAll({
					"bonksdodamageon",
					hasAny({
						Not("ohko"),
						canUseBottledFairies
					})
				}),
			}),
			canAccess("FaronField"),
			canAccess("LowerKakarikoVillage"),
			canAccess("KakarikoGraveyard"),
			canAccess("KakarikoMaloMart"),
			canAccess("KakarikoBarnesBombShopUpper"),
			canAccess("KakarikoRenadosSanctuaryBasement"),
			canAccess("KakarikoEldeInn"),
			canAccess("KakarikoBugHouse"),
			canAccess("UpperKakarikoVillage"),
			canAccess("KakarikoWatchtower"),
			canAccess("DeathMountainVolcano")
		})
	})
end
function canCompleteEldinTwilight()
	return eldinTwilightCleared
end

function lanayruTwilightCleared()
	return hasAny({
		"lanayrutwilightclearedon",
		hasAll({
			hasAny({
				"bonksdodamageoff",
				hasAll({
					"bonksdodamageon",
					hasAny({
						Not("ohko"),
						canUseBottledFairies
					})
				}),
			}),
			hasAny({
				"shadowcrystal",
				canAccess("NorthEldinField")
			}),
			canAccess("ZorasDomain"),
			canAccess("ZorasDomainThroneRoom"),
			canAccess("UpperZorasRiver"),
			canAccess("LakeHylia"),
			canAccess("LakeHyliaLanayruSpring"),
			canAccess("CastleTownSouth")
		})
	})
end
function canCompleteLanayruTwilight()
	return lanayruTwilightCleared
end

function canWarpMeteor()
	return hasAny({
		lanayruTwilightCleared,
		hasAll({
			"shadowcrystal",
			eldinTwilightCleared,
			canAccess("ZorasDomainThroneRoom")
		})
	})
end

function allTwilightCleared()
	return hasAll({
		faronTwilightCleared,
		eldinTwilightCleared,
		lanayruTwilightCleared
	})
end
function canCompleteAllTwilight()
	return allTwilightCleared
end

function hasCompletedAllDungeons()
	return hasAll({
		"ftcompleted",
		"gmcompleted",
		"ltcompleted",
		"agcompleted",
		"srcompleted",
		"ttcompleted",
		"cscompleted",
		"ptcompleted"
	})
end

function canUnlockOrdonaMap()
	return hasAny({
		hasAll({
			"openmapon",
			"skipprologueon"
		}),
		map(ORDONA_MAP_ROOMS, canAccess)
	})
end

function canUnlockFaronMap()
	return hasAny({
		hasAll({
			"openmapon",
			"farontwilightclearedon"
		}),
		map(FARON_MAP_ROOMS, canAccess)
	})
end

function canUnlockEldinMap()
	return hasAny({
		hasAll({
			"openmapon",
			"eldintwilightclearedon"
		}),
		map(ELDIN_MAP_ROOMS, canAccess)
	})
end

function canUnlockLanayruMap()
	return hasAny({
		hasAll({
			"openmapon",
			"lanayrutwilightclearedon"
		}),
		map(LANAYRU_MAP_ROOMS, canAccess)
	})
end

function canUnlockSnowpeakMap()
	return hasAny({
		hasAll({
			"openmapon",
			"skipsnowpeakentranceon"
		}),
		map(SNOWPEAK_MAP_ROOMS, canAccess)
	})
end

function canUnlockGerudoMap()
	return hasAny({
		"openmapon",
		map(GERUDO_MAP_ROOMS, canAccess)
	})
end
-- HELP
function canDoDifficultCombat()
	return false
end

function canDoNicheStuff()
	return hasAll({
		AccessibilityLevel.SequenceBreak,
		"glitcheson"
	})
end

function canUseBacksliceAsSword()
	return hasAll({
		AccessibilityLevel.SequenceBreak,
		hasAmount("hiddenskill", 3),
		canDoNicheStuff
	})
end

function canGetBugWithLantern()
	return false
end

function canBreakHCBarrier()
	local dungeons = 0
	if has("ftcompleted") then dungeons = dungeons + 1 end
	if has("gmcompleted") then dungeons = dungeons + 1 end
	if has("ltcompleted") then dungeons = dungeons + 1 end
	if has("agcompleted") then dungeons = dungeons + 1 end
	if has("srcompleted") then dungeons = dungeons + 1 end
	if has("ttcompleted") then dungeons = dungeons + 1 end
	if has("cscompleted") then dungeons = dungeons + 1 end
	if has("ptcompleted") then dungeons = dungeons + 1 end
	return hasAny({
		"hcopen",
		hasAll({
			"hcfusedshadows",
			hasAmount("fusedshadows", Tracker:ProviderCountForCode("barrieramount"))
		}),
		hasAll({
			"hcmirrorshards",
			hasAmount("mirrorshards", Tracker:ProviderCountForCode("barrieramount"))
		}),
		hasAll({
			"hcdungeons",
			dungeons >= Tracker:ProviderCountForCode("barrieramount")
		}),
		hasAll({
			"hcvanilla",
			"ptcompleted"
		}),
		hasAll({
			"hcpoesouls",
			hasAmount("poesoul", Tracker:ProviderCountForCode("barrieramount"))
		}),
		hasAll({
			"hchearts",
			getPlayerHealth() >= Tracker:ProviderCountForCode("barrieramount")
		})
	})
end

function canOpenHCBKGate()
	local dungeons = 0
	if has("ftcompleted") then dungeons = dungeons + 1 end
	if has("gmcompleted") then dungeons = dungeons + 1 end
	if has("ltcompleted") then dungeons = dungeons + 1 end
	if has("agcompleted") then dungeons = dungeons + 1 end
	if has("srcompleted") then dungeons = dungeons + 1 end
	if has("ttcompleted") then dungeons = dungeons + 1 end
	if has("cscompleted") then dungeons = dungeons + 1 end
	if has("ptcompleted") then dungeons = dungeons + 1 end
	return hasAny({
		"hcbknone",
		hasAll({
			"hcbkfusedshadows",
			hasAmount("fusedshadow", Tracker:ProviderCountForCode("bigkeygateamount"))
		}),
		hasAll({
			"hcbkmirrorshards",
			hasAmount("mirrorshard", Tracker:ProviderCountForCode("bigkeygateamount"))
		}),
		hasAll({
			"hcbkdungeons",
			dungeons >= Tracker:ProviderCountForCode("bigkeygateamount")
		}),
		hasAll({
			"hcbkpoesouls",
			hasAmount("poesoul", Tracker:ProviderCountForCode("bigkeygateamount"))
		}),
		hasAll({
			"hcbkhearts",
			getPlayerHealth() >= Tracker:ProviderCountForCode("bigkeygateamount")
		})
	})
end

function canBuyMagicArmor()
	return hasAny({
		"largewalletsize",
		hasAll({
			"reducedwalletsize",
			"largewallet"
		}),
		hasAll({
			"vanillawalletsize",
			"mediumwallet"
		}),
		hasAll({
			"hdwalletsize",
			"mediumwallet"
		})
	})
end

function hasSwordorBS()
	return hasAny({
		"sword",
		hasAmount("hiddenskill", 3)
	})
end

function hasBottle()
	return hasAll({
		"bottle",
		"lantern"
	})
end

function hasBottles()
	return hasAll({
		"lantern",
		hasAmount("bottle", 2)
	})
end

function hasHeavyMod()
	return hasAny({
		AccessibilityLevel.SequenceBreak,
		"boots",
		"magicarmor"
	})
end

function hasCutsceneItem()
	return hasAny({
		"skybook",
		"horsecall",
		hasBottle
	})
end

function canDoLJA()
	return hasAll({
		AccessibilityLevel.SequenceBreak,
		"sword",
		"boomerang"
	})
end

function canDoJSLJA()
	return hasAll({
		AccessibilityLevel.SequenceBreak,
		"sword",
		"boomerang",
		hasAmount("hiddenskill", 6)
	})
end

function canDoMapGlitch()
	return hasAll({
		AccessibilityLevel.SequenceBreak,
		"shadowcrystal",
		canAccess("KakarikoGorge")
	})
end

function canDoStorage()
	return hasAll({
		AccessibilityLevel.SequenceBreak,
		canDoMapGlitch,
		hasOneHandedItem
	})
end

function hasOneHandedItem()
	return hasAny({
		"sword",
		"boomerang",
		"clawshot",
		"lantern",
		"bow",
		"slingshot",
		"dominionrod",
		hasBottle
	})
end

function canDoMoonBoots()
	return hasAll({
		AccessibilityLevel.SequenceBreak,
		"sword",
		hasAny({
			"magicarmor",
			hasAll({
				"boots",
				getItemWheelSlotCount() >= 3
			})
		})
	})
end

function canDoJSMoonBoots()
	return hasAll({
		AccessibilityLevel.SequenceBreak,
		hasAmount("hiddenskill", 6),
		canDoMoonBoots
	})
end

function canDoBSMoonBoots()
	return hasAll({
		AccessibilityLevel.SequenceBreak,
		"magicarmor",
		hasAmount("hiddenskill", 3)
	})
end

function canDoEBMoonBoots()
	return hasAll({
		AccessibilityLevel.SequenceBreak,
		"hiddenskill",
		"ordonsword",
		canDoMoonBoots
	})
end

function canDoHSMoonBoots()
	return hasAll({
		AccessibilityLevel.SequenceBreak,
		"sword",
		hasAmount("hiddenskill", 4),
		canDoMoonBoots,
		hasShield
	})
end

function canDoFlyGlitch()
	return hasAll({
		AccessibilityLevel.SequenceBreak,
		"fishingrod",
		hasHeavyMod
	})
end

function canDoAirRefill()
	return hasAll({
		AccessibilityLevel.SequenceBreak,
		hasAny({
			"magicarmor",
			hasAll({
				"boots",
				getItemWheelSlotCount() >= 3
			})
		}),
		hasWaterBombs
	})
end

function canDoHiddenVillageGlitched()
	return hasAll({
		AccessibilityLevel.SequenceBreak,
		hasAny({
			"bow",
			"ballchain",
			hasAll({
				"slingshot",
				hasAny({
					"shadowcrystal",
					"sword",
					"boots",
					"spinner",
					hasBombs
				})
			})
		})
	})
end

function canDoFTWindlessBridgeRoom()
	return hasAll({
		AccessibilityLevel.SequenceBreak,
		hasAny({
			hasBombs,
			canDoBSMoonBoots,
			canDoJSMoonBoots
		})
	})
end

function canClearForestGlitched()
	return hasAll({
		AccessibilityLevel.SequenceBreak,
		hasAny({
			"faronwoodsopenon",
			"ftcompleted",
			canDoLJA,
			canDoMapGlitch
		}),
		canCompletePrologue
	})
end

function canCompleteEldinTwilightGlitched()
	return hasAll({
		AccessibilityLevel.SequenceBreak,
		hasAny({
			"eldintwilightclearedon",
			canClearForestGlitched
		})
	})
end

function canSkipKeyToDekuToad()
	return hasAll({
		AccessibilityLevel.SequenceBreak,
		hasAny({
			hasAmount("ltsmallkey", 4),
			hasAmount("hiddenskill", 3),
			hasAll({
				hasAny({
					hasAmount("hiddenskill", 6),
					hasHeavyMod
				}),
				hasBombs
			}),
			canDoBSMoonBoots,
			canDoJSMoonBoots,
			canDoLJA
		})
	})
end

function getItemWheelSlotCount()
	local count = 0
	if has("clawshot") then count = count + 1 end
	if has("dominionrod") then count = count + 1 end
	if has("ballchain") then count = count + 1 end
	if has("spinner") then count = count + 1 end
	if has("bow") then count = count + 1 end
	if has("boots") then count = count + 1 end
	if has("boomerang") then count = count + 1 end
	if has("lantern") then count = count + 1 end
	if has("slingshot") then count = count + 1 end
	if has("fishingrod") then count = count + 1 end
	if has("hawkeye") then count = count + 1 end
	if has("bombbag") then count = count + 1 end
	if hasAmount("bombbag", 2) then count = count + 1 end
	if hasAmount("bombbag", 3) then count = count + 1 end
	if has("bottle") then count = count + 1 end
	if hasAmount("bottle", 2) then count = count + 1 end
	if hasAmount("bottle", 3) then count = count + 1 end
	if hasAmount("bottle", 4) then count = count + 1 end
	if has("aurusmemo") then count = count + 1 end
	if has("renadosletter") then count = count + 1 end
	if has("horsecall") then count = count + 1 end
	return count
end

function canStepClip()
	return hasAll({
		AccessibilityLevel.SequenceBreak,
		hasAny({
			"sword",
			"clawshot",
			"dominionrod",
			"ballchain",
			"bow",
			"boomerang",
			"lantern",
			"slingshot",
			"fishingrod",
			hasBombs,
			hasBottle
		})
	})
end

-- ENEMIES
function canDefeatAeralfos()
	return hasAny({
		hasAll({
			"clawshot",
			hasAny({
				"sword",
				"ballchain",
				"shadowcrystal"
			})
		}),
		hasAll({
			AccessibilityLevel.SequenceBreak,
			"clawshot",
			"boots",
			canDoNicheStuff
		})
	})
end

function canDefeatArmos()
	return hasAny({
		"sword",
		"ballchain",
		"bow",
		"shadowcrystal",
		"clawshot",
		"spinner",
		hasBombs,
		hasAll({
			AccessibilityLevel.SequenceBreak,
			hasAny({
				hasAll({
					"boots",
					canDoNicheStuff
				}),
				canUseBacksliceAsSword
			})
		})
	})
end

function canDefeatBabaSerpent()
	return hasAny({
		"sword",
		"ballchain",
		"bow",
		"spinner",
		"shadowcrystal",
		hasBombs,
		hasAll({
			AccessibilityLevel.SequenceBreak,
			hasAny({
				hasAll({
					"boots",
					canDoNicheStuff
				}),
				canUseBacksliceAsSword
			})
		})
	})
end

function canDefeatHangingBabaSerpent()
	return hasAll({
		hasAny({
			"boomerang",
			"bow"
		}),
		canDefeatBabaSerpent
	})
end

function canDefeatBabyGohma()
	return hasAny({
		"sword",
		"ballchain",
		"bow",
		"spinner",
		"slingshot",
		"clawshot",
		hasBombs,
		hasAll({
			AccessibilityLevel.SequenceBreak,
			hasAny({
				hasAll({
					"boots",
					canDoNicheStuff
				}),
				canUseBacksliceAsSword
			})
		})
	})
end

function canDefeatBari()
	return hasAny({
		"clawshot",
		hasWaterBombs
	})
end

function canDefeatBeamos()
	return hasAny({
		"ballchain",
		"bow",
		hasBombs
	})
end

function canDefeatBigBaba()
	return hasAny({
		"sword",
		"ballchain",
		"bow",
		"shadowcrystal",
		"spinner",
		hasBombs,
		hasAll({
			AccessibilityLevel.SequenceBreak,
			hasAny({
				hasAll({
					"boots",
					canDoNicheStuff
				}),
				canUseBacksliceAsSword
			})
		})
	})
end

function canDefeatChu()
	return hasAny({
		"sword",
		"ballchain",
		"bow",
		"spinner",
		"shadowcrystal",
		"clawshot",
		hasBombs,
		hasAll({
			AccessibilityLevel.SequenceBreak,
			hasAny({
				hasAll({
					"boots",
					canDoNicheStuff
				}),
				canUseBacksliceAsSword
			})
		})
	})
end

function canDefeatBokoblin()
	return hasAny({
		"sword",
		"ballchain",
		"bow",
		"spinner",
		"slingshot",
		"shadowcrystal",
		hasBombs,
		hasAll({
			AccessibilityLevel.SequenceBreak,
			hasAny({
				hasAll({
					"boots",
					canDoNicheStuff
				}),
				canUseBacksliceAsSword
			})
		})
	})
end

function canDefeatBokoblinRed()
	return hasAny({
		"sword",
		"ballchain",
		"largequiver",
		"shadowcrystal",
		hasBombs,
		hasAll({
			AccessibilityLevel.SequenceBreak,
			hasAny({
				hasAll({
					hasAny({
						"boots",
						"spinner"
					}),
					canDoDifficultCombat
				}),
				canUseBacksliceAsSword
			})
		})
	})
end

function canDefeatBombfish()
	return hasAny({
		hasAll({
			"boots",
			hasAny({
				"sword",
				"clawshot",
				hasAll({
					"shield",
					hasAmount("hiddenskill", 2)
				})
			})
		}),
		hasAll({
			AccessibilityLevel.SequenceBreak,
			"magicarmor",
			hasAny({
				"sword",
				"clawshot",
				hasAll({
					"shield",
					hasAmount("hiddenskill", 2)
				})
			})
		})
	})
end

function canDefeatBombling()
	return hasAny({
		"sword",
		"ballchain",
		"bow",
		"spinner",
		"shadowcrystal",
		"clawshot",
		hasAll({
			AccessibilityLevel.SequenceBreak,
			"boots",
			canDoNicheStuff
		})
	})
end

function canDefeatBomskit()
	return hasAny({
		"sword",
		"ballchain",
		"bow",
		"spinner",
		"shadowcrystal",
		hasBombs,
		hasAll({
			AccessibilityLevel.SequenceBreak,
			hasAny({
				hasAll({
					"boots",
					canDoNicheStuff
				}),
				canUseBacksliceAsSword
			})
		})
	})
end

function canDefeatBubble()
	return hasAny({
		"sword",
		"ballchain",
		"bow",
		"spinner",
		"shadowcrystal",
		hasAll({
			AccessibilityLevel.SequenceBreak,
			hasAny({
				hasAll({
					"boots",
					canDoNicheStuff
				}),
				canUseBacksliceAsSword
			})
		})
	})
end

function canDefeatBulblin()
	return hasAny({
		"sword",
		"ballchain",
		"bow",
		"spinner",
		"shadowcrystal",
		hasBombs,
		hasAll({
			AccessibilityLevel.SequenceBreak,
			hasAny({
				hasAll({
					"boots",
					canDoNicheStuff
				}),
				canUseBacksliceAsSword
			})
		})
	})
end

function canDefeatChilfos()
	return hasAny({
		"sword",
		"ballchain",
		"shadowcrystal",
		"spinner",
		hasBombs,
		hasAll({
			AccessibilityLevel.SequenceBreak,
			hasAny({
				hasAll({
					"boots",
					canDoNicheStuff
				}),
				canUseBacksliceAsSword
			})
		})
	})
end

function canDefeatChuWorm()
	return hasAny({
		hasAll({
			hasAny({
				"sword",
				"ballchain",
				"bow",
				"spinner",
				"shadowcrystal"
			}),
			hasAny({
				"clawshot",
				hasBombs
			})
		}),
		hasAll({
			AccessibilityLevel.SequenceBreak,
			hasAny({
				hasAll({
					"boots",
					canDoNicheStuff
				}),
				canUseBacksliceAsSword
			}),
			hasAny({
				"clawshot",
				hasBombs
			})
		})
	})
end

function canDefeatDarknut()
	return hasAny({
		"sword",
		hasAll({
			AccessibilityLevel.SequenceBreak,
			hasAny({
				"ballchain",
				hasBombs
			}),
			canDoDifficultCombat
		})
	})
end

function canDefeatDekuBaba()
	return hasAny({
		"sword",
		"ballchain",
		"bow",
		"spinner",
		"slingshot",
		"clawshot",
		hasAll({
			hasAmount("hiddenskill", 2),
			hasShield
		}),
		hasBombs,
		hasAll({
			AccessibilityLevel.SequenceBreak,
			hasAny({
				hasAll({
					"boots",
					canDoNicheStuff
				}),
				canUseBacksliceAsSword
			})
		})
	})
end

function canDefeatDekuLike()
	return hasAll({
		hasBombs,
	})
end

function canDefeatDodongo()
	return hasAny({
		"sword",
		"ballchain",
		"bow",
		"spinner",
		"shadowcrystal",
		hasBombs,
		hasAll({
			AccessibilityLevel.SequenceBreak,
			hasAny({
				hasAll({
					"boots",
					canDoNicheStuff
				}),
				canUseBacksliceAsSword
			})
		})
	})
end

function canDefeatDinalfos()
	return hasAny({
		"sword",
		"ballchain",
		"shadowcrystal"
	})
end

function canDefeatFireBubble()
	return hasAny({
		"sword",
		"ballchain",
		"bow",
		"spinner",
		"shadowcrystal",
		hasAll({
			AccessibilityLevel.SequenceBreak,
			hasAny({
				hasAll({
					"boots",
					canDoNicheStuff
				}),
				canUseBacksliceAsSword
			})
		})
	})
end

function canDefeatFireKeese()
	return hasAny({
		"sword",
		"ballchain",
		"bow",
		"spinner",
		"slingshot",
		"shadowcrystal",
		hasAll({
			AccessibilityLevel.SequenceBreak,
			hasAny({
				hasAll({
					"boots",
					canDoNicheStuff
				}),
				canUseBacksliceAsSword
			})
		})
	})
end

function canDefeatFireToadpoli()
	return hasAny({
		"sword",
		"ballchain",
		"bow",
		hasAll({
			"hylianshield",
			hasAmount("hiddenskill", 2)
		}),
		hasAll({
			AccessibilityLevel.SequenceBreak,
			"shadowcrystal",
			canDoDifficultCombat
		})
	})
end

function canDefeatFreezard()
	return hasAll({
		"ballchain"
	})
end

function canDefeatGoron()
	return hasAny({
		"sword",
		"ballchain",
		"bow",
		"spinner",
		"slingshot",
		"clawshot",
		hasAll({
			hasAmount("hiddenskill", 2),
			hasShield
		}),
		hasBombs,
		hasAll({
			AccessibilityLevel.SequenceBreak,
			hasAny({
				hasAll({
					"boots",
					canDoNicheStuff
				}),
				hasAll({
					"lantern",
					canDoDifficultCombat
				}),
				canUseBacksliceAsSword
			})
		})
	})
end

function canDefeatGhoulRat()
	return hasAll({
		"shadowcrystal"
	})
end

function canDefeatGuay()
	return hasAny({
		"sword",
		"ballchain",
		"bow",
		"shadowcrystal",
		"slingshot",
		hasAll({
			AccessibilityLevel.SequenceBreak,
			hasAny({
				hasAll({
					"boots",
					canDoNicheStuff
				}),
				hasAll({
					"spinner",
					canDoDifficultCombat
				})
			})
		})
	})
end

function canDefeatHelmasaur()
	return hasAny({
		"sword",
		"ballchain",
		"bow",
		"spinner",
		"shadowcrystal",
		hasBombs,
		hasAll({
			AccessibilityLevel.SequenceBreak,
			hasAny({
				hasAll({
					"boots",
					canDoNicheStuff
				}),
				canUseBacksliceAsSword
			})
		})
	})
end

function canDefeatHelmasaurus()
	return hasAny({
		"sword",
		"ballchain",
		"bow",
		"spinner",
		"shadowcrystal",
		hasBombs,
		hasAll({
			AccessibilityLevel.SequenceBreak,
			hasAny({
				hasAll({
					"boots",
					canDoNicheStuff
				}),
				canUseBacksliceAsSword
			})
		})
	})
end

function canDefeatIceBubble()
	return hasAny({
		"sword",
		"ballchain",
		"bow",
		"spinner",
		"shadowcrystal",
		hasAll({
			AccessibilityLevel.SequenceBreak,
			hasAny({
				hasAll({
					"boots",
					canDoNicheStuff
				}),
				canUseBacksliceAsSword
			})
		})
	})
end

function canDefeatIceKeese()
	return hasAny({
		"sword",
		"ballchain",
		"bow",
		"spinner",
		"slingshot",
		"shadowcrystal",
		hasAll({
			AccessibilityLevel.SequenceBreak,
			hasAny({
				hasAll({
					"boots",
					canDoNicheStuff
				}),
				canUseBacksliceAsSword
			})
		})
	})
end

function canDefeatPoe()
	return hasAll({
		"shadowcrystal"
	})
end

function canDefeatKargorok()
	return hasAny({
		"sword",
		"ballchain",
		"bow",
		"spinner",
		"shadowcrystal",
		hasAll({
			AccessibilityLevel.SequenceBreak,
			hasAny({
				hasAll({
					"boots",
					canDoNicheStuff
				}),
				canUseBacksliceAsSword
			})
		})
	})
end

function canDefeatKeese()
	return hasAny({
		"sword",
		"ballchain",
		"bow",
		"spinner",
		"slingshot",
		"shadowcrystal",
		hasAll({
			AccessibilityLevel.SequenceBreak,
			hasAny({
				hasAll({
					"boots",
					canDoNicheStuff
				}),
				canUseBacksliceAsSword
			})
		})
	})
end

function canDefeatLeever()
	return hasAny({
		"sword",
		"ballchain",
		"bow",
		"spinner",
		"shadowcrystal",
		hasBombs,
		hasAll({
			AccessibilityLevel.SequenceBreak,
			"boots",
			canDoNicheStuff
		})
	})
end

function canDefeatLizalfos()
	return hasAny({
		"sword",
		"ballchain",
		"bow",
		"shadowcrystal",
		hasBombs,
		hasAll({
			AccessibilityLevel.SequenceBreak,
			hasAny({
				hasAll({
					"boots",
					canDoNicheStuff
				}),
				canUseBacksliceAsSword
			})
		})
	})
end

function canDefeatMiniFreezard()
	return hasAny({
		"sword",
		"ballchain",
		"bow",
		"spinner",
		"shadowcrystal",
		hasBombs,
		hasAll({
			AccessibilityLevel.SequenceBreak,
			hasAny({
				hasAll({
					"boots",
					canDoNicheStuff
				}),
				canUseBacksliceAsSword
			})
		})
	})
end

function canDefeatMoldorm()
	return hasAny({
		"sword",
		"ballchain",
		"bow",
		"spinner",
		"shadowcrystal",
		hasBombs,
		hasAll({
			AccessibilityLevel.SequenceBreak,
			"boots",
			canDoNicheStuff
		})
	})
end

function canDefeatPoisonMite()
	return hasAny({
		"sword",
		"ballchain",
		"bow",
		"lantern",
		"spinner",
		"shadowcrystal"
	})
end

function  canDefeatPuppet()
	return hasAny({
		"sword",
		"ballchain",
		"bow",
		"spinner",
		"shadowcrystal",
		hasBombs,
		hasAll({
			AccessibilityLevel.SequenceBreak,
			hasAny({
				hasAll({
					"boots",
					canDoNicheStuff
				}),
				canUseBacksliceAsSword
			})
		})
	})
end

function canDefeatRat()
	return hasAny({
		"sword",
		"ballchain",
		"bow",
		"spinner",
		"slingshot",
		"shadowcrystal",
		hasBombs,
		hasAll({
			AccessibilityLevel.SequenceBreak,
			hasAny({
				hasAll({
					"boots",
					canDoNicheStuff
				}),
				canUseBacksliceAsSword
			})
		})
	})
end

function canDefeatRedeadKnight()
	return hasAny({
		"sword",
		"ballchain",
		"bow",
		"shadowcrystal",
		hasBombs,
		hasAll({
			AccessibilityLevel.SequenceBreak,
			hasAny({
				hasAll({
					"boots",
					canDoNicheStuff
				}),
				canUseBacksliceAsSword
			})
		})
	})
end

function canDefeatShadowBeast()
	return hasAny({
		"sword",
		hasAll({
			"shadowcrystal",
			canMidnaCharge
		})
	})
end

function canDefeatShadowBulblin()
	return hasAny({
		"sword",
		"ballchain",
		"bow",
		"spinner",
		"shadowcrystal",
		hasBombs,
		hasAll({
			AccessibilityLevel.SequenceBreak,
			hasAny({
				hasAll({
					"boots",
					canDoNicheStuff
				}),
				canUseBacksliceAsSword
			})
		})
	})
end

function canDefeatShadowDekuBaba()
	return hasAny({
		"sword",
		"ballchain",
		"bow",
		"spinner",
		"slingshot",
		"clawshot",
		hasAll({
			hasAmount("hiddenskill", 2),
			hasShield
		}),
		hasBombs,
		hasAll({
			AccessibilityLevel.SequenceBreak,
			hasAny({
				hasAll({
					"boots",
					canDoNicheStuff
				}),
				canUseBacksliceAsSword
			})
		})
	})
end

function canDefeatShadowInsect()
	return hasAll({
		"shadowcrystal"
	})
end

function canDefeatShadowKargorok()
	return hasAny({
		"sword",
		"ballchain",
		"bow",
		"spinner",
		"shadowcrystal",
		hasBombs,
		hasAll({
			AccessibilityLevel.SequenceBreak,
			hasAny({
				hasAll({
					"boots",
					canDoNicheStuff
				}),
				canUseBacksliceAsSword
			})
		})
	})
end

function canDefeatShadowKeese()
	return hasAny({
		"sword",
		"ballchain",
		"bow",
		"spinner",
		"slingshot",
		"shadowcrystal",
		hasAll({
			AccessibilityLevel.SequenceBreak,
			hasAny({
				hasAll({
					"boots",
					canDoNicheStuff
				}),
				canUseBacksliceAsSword
			})
		})
	})
end

function canDefeatShadowVermin()
	return hasAny({
		"sword",
		"ballchain",
		"bow",
		"spinner",
		"shadowcrystal",
		hasBombs,
		hasAll({
			AccessibilityLevel.SequenceBreak,
			hasAny({
				hasAll({
					"boots",
					canDoNicheStuff
				}),
				canUseBacksliceAsSword
			})
		})
	})
end

function canDefeatShellBlade()
	return hasAny({
		hasAll({
			"sword",
			"boots"
		}),
		hasWaterBombs,
		hasAll({
			AccessibilityLevel.SequenceBreak,
			"sword",
			"magicarmor",
			canDoNicheStuff
		})
	})
end

function canDefeatSkullFish()
	return hasAny({
		"sword",
		"ballchain",
		"bow",
		"spinner",
		"shadowcrystal",
		hasAll({
			AccessibilityLevel.SequenceBreak,
			"boots",
			canDoNicheStuff
		})
	})
end

function canDefeatSkulltula()
	return hasAny({
		"sword",
		"ballchain",
		"bow",
		"spinner",
		"shadowcrystal",
		hasBombs,
		hasAll({
			AccessibilityLevel.SequenceBreak,
			hasAny({
				hasAll({
					"boots",
					canDoNicheStuff
				}),
				canUseBacksliceAsSword
			})
		})
	})
end

function canDefeatStalfos()
	return hasAll({
		canSmash
	})
end

function canDefeatStalhound()
	return hasAny({
		"sword",
		"ballchain",
		"bow",
		"spinner",
		"shadowcrystal",
		hasBombs,
		hasAll({
			AccessibilityLevel.SequenceBreak,
			hasAny({
				hasAll({
					"boots",
					canDoNicheStuff
				}),
				canUseBacksliceAsSword
			})
		})
	})
end

function canDefeatStalchild()
	return hasAny({
		"sword",
		"ballchain",
		"bow",
		"spinner",
		"shadowcrystal",
		hasBombs,
		hasAll({
			AccessibilityLevel.SequenceBreak,
			hasAny({
				hasAll({
					"boots",
					canDoNicheStuff
				}),
				canUseBacksliceAsSword
			})
		})
	})
end

function canDefeatTektite()
	return hasAny({
		"sword",
		"ballchain",
		"bow",
		"spinner",
		"shadowcrystal",
		hasBombs,
		hasAll({
			AccessibilityLevel.SequenceBreak,
			hasAny({
				hasAll({
					"boots",
					canDoNicheStuff
				}),
				canUseBacksliceAsSword
			})
		})
	})
end

function canDefeatTileWorm()
	return hasAny({
		hasAll({
			"boomerang",
			hasAny({
				"sword",
				"ballchain",
				"bow",
				"shadowcrystal",
				"spinner",
				hasBombs
			})
		}),
		hasAll({
			AccessibilityLevel.SequenceBreak,
			"boomerang",
			hasAny({
				hasAll({
					"boots",
					canDoNicheStuff
				}),
				canUseBacksliceAsSword
			})
		})
	})
end

function canDefeatToado()
	return hasAny({
		"sword",
		"ballchain",
		"bow",
		"spinner",
		"shadowcrystal"
	})
end

function canDefeatWaterToadpoli()
	return hasAny({
		"sword",
		"ballchain",
		"bow",
		hasAll({
			hasAmount("hiddenskill", 2),
			hasShield
		}),
		hasAll({
			AccessibilityLevel.SequenceBreak,
			"shadowcrystal",
			canDoDifficultCombat
		})
	})
end

function canDefeatTorchSlug()
	return hasAny({
		"sword",
		"ballchain",
		"bow",
		"shadowcrystal",
		hasBombs
	})
end

function canDefeatWalltula()
	return hasAny({
		"ballchain",
		"slingshot",
		"bow",
		"boomerang",
		"clawshot"
	})
end

function canDefeatWhiteWolfos()
	return hasAny({
		"sword",
		"ballchain",
		"bow",
		"spinner",
		"shadowcrystal",
		hasBombs,
		hasAll({
			AccessibilityLevel.SequenceBreak,
			"boots",
			canDoNicheStuff
		})
	})
end

function canDefeatYoungGohma()
	return hasAny({
		"sword",
		"ballchain",
		"bow",
		"spinner",
		"shadowcrystal",
		hasBombs,
		hasAll({
			AccessibilityLevel.SequenceBreak,
			"boots",
			canDoNicheStuff
		})
	})
end

function canDefeatZantHead()
	return hasAny({
		"shadowcrystal",
		"sword",
		hasAll({
			AccessibilityLevel.SequenceBreak,
			canUseBacksliceAsSword
		})
	})
end

function canDefeatOok()
	return hasAny({
		"sword",
		"ballchain",
		"bow",
		"shadowcrystal",
		hasBombs,
		hasAll({
			AccessibilityLevel.SequenceBreak,
			hasAny({
				hasAll({
					"boots",
					canDoNicheStuff
				}),
				canUseBacksliceAsSword
			})
		})
	})
end

function canDefeatDangoro()
	return hasAny({
		hasAll({
			"boots",
			hasAny({
				"sword",
				"shadowcrystal"
			})
		}),
		hasAll({
			AccessibilityLevel.SequenceBreak,
			"boots",
			hasAny({
				"ballchain",
				hasAll({
					"bow",
					hasBombs
				})
			}),
			canDoDifficultCombat
		})
	})
end

function canDefeatCarrierKargorok()
	return hasAll({
		"shadowcrystal"
	})
end

function canDefeatTwilitBloat()
	return hasAll({
		"shadowcrystal"
	})
end

function canDefeatDekuToad()
	return hasAny({
		"sword",
		"ballchain",
		"bow",
		"shadowcrystal",
		hasBombs,
		hasAll({
			AccessibilityLevel.SequenceBreak,
			hasAny({
				hasAll({
					"boots",
					canDoNicheStuff
				}),
				canUseBacksliceAsSword
			})
		})
	})
end

function canDefeatSkullKid()
	return hasAll({
		"bow"
	})
end

function canDefeatKingBulblinBridge()
	return hasAll({
		"bow"
	})
end

function canDefeatKingBulblinDesert()
	return hasAny({
		"sword",
		"ballchain",
		"shadowcrystal",
		"largequiver",
		hasAll({
			AccessibilityLevel.SequenceBreak,
			hasAny({
				hasAll({
					hasAny({
						"spinner",
						"boots",
						"mediumquiver",
						hasBombs
					}),
					canDoDifficultCombat
				}),
				canUseBacksliceAsSword
			})
		})
	})
end

function canDefeatKingBulblinCastle()
	return hasAny({
		"sword",
		"ballchain",
		"shadowcrystal",
		"largequiver",
		hasAll({
			AccessibilityLevel.SequenceBreak,
			hasAny({
				"spinner",
				"boots",
				hasBombs,
				canUseBacksliceAsSword
			}),
			canDoDifficultCombat
		})
	})
end

function canDefeatDeathSword()
	return hasAll({
		"sword",
		"shadowcrystal",
		hasAny({
			"boomerang",
			"bow",
			"clawshot"
		})
	})
end

function canDefeatDarkhammer()
	return hasAny({
		"sword",
		"ballchain",
		"bow",
		"shadowcrystal",
		hasBombs,
		hasAll({
			AccessibilityLevel.SequenceBreak,
			hasAny({
				hasAll({
					"boots",
					canDoNicheStuff,
				}),
				hasAll({
					canDoDifficultCombat,
					canUseBacksliceAsSword
				})
			})
		})
	})
end

function canDefeatPhantomZant()
	return hasAny({
		"shadowcrystal",
		"sword"
	})
end

function canDefeatDiababa()
	return hasAny({
		hasAll({
			"boomerang",
			hasAny({
				"sword",
				"ballchain",
				"shadowcrystal",
				hasBombs
			})
		}),
		canLaunchBombs,
		hasAll({
			AccessibilityLevel.SequenceBreak,
			"boomerang",
			hasAny({
				hasAll({
					"boots",
					canDoNicheStuff
				}),
				hasAll({
					canDoDifficultCombat,
					canUseBacksliceAsSword
				})
			})
		})
	})
end

function canDefeatFyrus()
	return hasAny({
		hasAll({
			"bow",
			"boots",
			"sword"
		}),
		hasAll({
			AccessibilityLevel.SequenceBreak,
			"bow",
			"boots",
			canDoDifficultCombat,
			canUseBacksliceAsSword
		})
	})
end

function canDefeatMorpheel()
	return hasAny({
		hasAll({
			"zoraarmor",
			"boots",
			"sword",
			"clawshot"
		}),
		hasAll({
			AccessibilityLevel.SequenceBreak,
			"sword",
			"clawshot",
			canDoNicheStuff,
			canDoAirRefill
		})
	})
end

function canDefeatStallord()
	return hasAny({
		hasAll({
			"spinner",
			"sword"
		}),
		hasAll({
			AccessibilityLevel.SequenceBreak,
			"spinner",
			canDoDifficultCombat
		})
	})
end

function canDefeatBlizzeta()
	return hasAll({
		"ballchain"
	})
end

function canDefeatArmogohma()
	return hasAll({
		"bow",
		"dominionrod"
	})
end

function canDefeatArgorok()
	return hasAny({
		hasAll({
			"doubleclawshot",
			"ordonsword",
			"boots"
		}),
		hasAll({
			AccessibilityLevel.SequenceBreak,
			"doubleclawshot",
			"ordonsword",
			"magicarmor",
			canDoNicheStuff
		})
	})
end

function canDefeatZant()
	return hasAny({
		hasAll({
			"mastersword",
			"boomerang",
			"clawshot",
			"ballchain",
			"boots",
			"zoraarmor"
		}),
		hasAll({
			AccessibilityLevel.SequenceBreak,
			"mastersword",
			"boomerang",
			"clawshot",
			"ballchain",
			hasAny({
				"boots",
				hasAll({
					"magicarmor",
					canDoNicheStuff
				})
			}),
			hasAny({
				"zoraarmor",
				canDoAirRefill
			})
		})
	})
end

function canDefeatGanondorf()
	return hasAll({
		"shadowcrystal",
		"mastersword",
		"hiddenskill"
	})
end

-- Watch for code functions
function Splitmapchange()
	if Tracker:FindObjectForCode("splitmap").CurrentStage == 0 then
		Tracker:AddLayouts("layouts/layouts_maps.json")
	else --if Tracker:FindObjectForCode("splitmap").CurrentStage == 1 then
		Tracker:AddLayouts("layouts/split_layouts_maps.json")
	end
end
function Broadcastchange()
	if Tracker:FindObjectForCode("broadcast").CurrentStage == 0 then
		Tracker:AddLayouts("layouts/broadcast_items.json")
	elseif Tracker:FindObjectForCode("broadcast").CurrentStage == 1 then
		Tracker:AddLayouts("layouts/broadcast_map.json")
	else --if Tracker:FindObjectForCode("broadcast").CurrentStage == 2 then
		Tracker:AddLayouts("layouts/broadcast_both.json")
	end
end
function Hidefrommainmap()
	if Tracker:FindObjectForCode("hidelayout").CurrentStage == 0 then
		Tracker:AddLayouts("layouts/tracker.json")
	elseif Tracker:FindObjectForCode("hidelayout").CurrentStage == 1 then
		Tracker:AddLayouts("layouts/tracker_no_map.json")
	else --if Tracker:FindObjectForCode("hidelayout").CurrentStage == 2 then
		Tracker:AddLayouts("layouts/tracker_no_items.json")
	end
end
function APLayoutchange()
	if Tracker:FindObjectForCode("aplayout").CurrentStage == 0 then
		Tracker:AddLayouts("layouts/keys_bosses.json")
		Tracker:AddLayouts("layouts/item_grid.json")
	else --if Tracker:FindObjectForCode("aplayout").CurrentStage == 1 then
		Tracker:AddLayouts("layouts/archipelago_keys.json")
		Tracker:AddLayouts("layouts/archipelago_item_grid.json")
	end
end
function Bugsamountchange()
	local n = 0
	for _, v in pairs(BUGS_ARRAY) do
		if Tracker:FindObjectForCode(v[2]).Active and Tracker:FindObjectForCode(v[1]).AvailableChestCount == 1 then
			n = n + 1
		end
	end
	if Tracker:FindObjectForCode("bugsamount").AcquiredCount ~= n then
		Tracker:FindObjectForCode("bugsamount").AcquiredCount = n
	end
end
function TutorialChange()
	if Tracker:FindObjectForCode("tutorial").CurrentStage == 0 then
		Hidefrommainmap()
	else --if Tracker:FindObjectForCode("tutorial").CurrentStage == 1 then
		Tracker:AddLayouts("layouts/tutorial.json")
	end
end
function ItemScaleChange()
	if Tracker:FindObjectForCode("itemscale").CurrentStage == 0 then
		Tracker:AddLayouts("layouts/item_grid50.json")
		Tracker:AddLayouts("layouts/keys50.json")
		Tracker:AddLayouts("layouts/bugs50.json")
		Tracker:AddLayouts("layouts/portals50.json")
	elseif Tracker:FindObjectForCode("itemscale").CurrentStage == 1 then
		Tracker:AddLayouts("layouts/item_grid75.json")
		Tracker:AddLayouts("layouts/keys75.json")
		Tracker:AddLayouts("layouts/bugs75.json")
		Tracker:AddLayouts("layouts/portals75.json")
	else --if Tracker:FindObjectForCode("itemscale").CurrentStage == 2 then
		Tracker:AddLayouts("layouts/item_grid.json")
		Tracker:AddLayouts("layouts/keys.json")
		Tracker:AddLayouts("layouts/bugs.json")
		Tracker:AddLayouts("layouts/portals.json")
	end
end