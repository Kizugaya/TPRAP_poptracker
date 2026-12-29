---@diagnostic disable: undefined-field
-- Configuration --------------------------------------
AUTOTRACKER_ENABLE_ITEM_TRACKING = true
AUTOTRACKER_ENABLE_LOCATION_TRACKING = true
AUTOTRACKER_ENABLE_DEBUG_LOGGING = true and ENABLE_DEBUG_LOG
AUTOTRACKER_ENABLE_DEBUG_LOGGING_AP = true and AUTOTRACKER_ENABLE_DEBUG_LOGGING
-------------------------------------------------------
function DebugLog()
	print("")
	print("Active Auto-Tracker Configuration")
	print("---------------------------------------------------------------------")
	print("Enable Item Tracking:		", AUTOTRACKER_ENABLE_ITEM_TRACKING)
	print("Enable Location Tracking:	", AUTOTRACKER_ENABLE_LOCATION_TRACKING)
	if AUTOTRACKER_ENABLE_DEBUG_LOGGING then
		print("Enable Debug Logging:		", AUTOTRACKER_ENABLE_DEBUG_LOGGING)
		print("Enable AP Debug Logging:		", AUTOTRACKER_ENABLE_DEBUG_LOGGING_AP)
	end
	print("---------------------------------------------------------------------")
	print("")
end
function DebugAP(msg)
	if AUTOTRACKER_ENABLE_DEBUG_LOGGING_AP then
		print(msg)
	end
end


CUR_INDEX = -1
SLOT_DATA = nil

function Dump_table(o, depth)
	if depth == nil then
		depth = 0
	end
	if type(o) == 'table' then
		local tabs = ('\t'):rep(depth)
		local tabs2 = ('\t'):rep(depth + 1)
		local s = '{\n'
		for k, v in pairs(o) do
			if type(k) ~= 'number' then
				k = '"' .. k .. '"'
			end
			s = s .. tabs2 .. '[' .. k .. '] = ' .. Dump_table(v, depth + 1) .. ',\n'
		end
		return s .. tabs .. '}'
	else
		return tostring(o)
	end
end

function ClearTracker()
	ClearAPItems()
	ClearNonAPItems()
	ClearLocations()
	ClearPortals()
end
function ClearAPItems()
	for _, v in pairs(ITEM_MAPPING) do
		if v[1] and v[2] then
			DebugAP(string.format("onClear: clearing item '%s' of type '%s'", v[1], v[2]))
			local obj = Tracker:FindObjectForCode(v[1])
			if obj then
				if v[2] == "toggle" then
					obj.Active = false
				elseif v[2] == "progressive" then
					obj.CurrentStage = 0
					obj.Active = false
				elseif v[2] == "consumable" then
					obj.AcquiredCount = 0
				else 
					DebugAP(string.format("onClear: unknown item type '%s' for code '%s'", v[2], v[1]))
				end
			else
				DebugAP(string.format("onClear: could not find object for code '%s'", v[1]))
			end
		end
	end
end
function ClearNonAPItems()
	Tracker:FindObjectForCode("waterbomb").Active = false
	Tracker:FindObjectForCode("youthsscent").Active = false
	Tracker:FindObjectForCode("iliascent").Active = false
	Tracker:FindObjectForCode("poescent").Active = false
	Tracker:FindObjectForCode("reekfishscent").Active = false
	Tracker:FindObjectForCode("medicinescent").Active = false
	Tracker:FindObjectForCode("faronvesseloflight").Active = false
	Tracker:FindObjectForCode("eldinvesseloflight").Active = false
	Tracker:FindObjectForCode("lanayruvesseloflight").Active = false
	Tracker:FindObjectForCode("ftcompleted").Active = false
	Tracker:FindObjectForCode("gmcompleted").Active = false
	Tracker:FindObjectForCode("ltcompleted").Active = false
	Tracker:FindObjectForCode("agcompleted").Active = false
	Tracker:FindObjectForCode("srcompleted").Active = false
	Tracker:FindObjectForCode("ttcompleted").Active = false
	Tracker:FindObjectForCode("cscompleted").Active = false
	Tracker:FindObjectForCode("ptcompleted").Active = false
	Tracker:FindObjectForCode("hccompleted").Active = false
	Tracker:FindObjectForCode("dmhowlingstone").Active = false
	Tracker:FindObjectForCode("uzrhowlingstone").Active = false
	Tracker:FindObjectForCode("nfwhowlingstone").Active = false
	Tracker:FindObjectForCode("lhhowlingstone").Active = false
	Tracker:FindObjectForCode("smhowlingstone").Active = false
	Tracker:FindObjectForCode("hvhowlingstone").Active = false
end
function ClearLocations()
	for id, v in pairs(LOCATION_MAPPING) do
		if v[1] then
			DebugAP(string.format("onClear: clearing location '%s'", v[1]))
			local obj = Tracker:FindObjectForCode(v[1])
			if obj then
				if v[1]:sub(1, 1) == "@" then
					obj.AvailableChestCount = obj.ChestCount
				else
					obj.Active = false
				end
				ClearHints(id)
			else
				DebugAP(string.format("onClear: could not find object for code '%s'", v[1]))
			end
		end
	end
	Tracker:FindObjectForCode("@Hyrule Castle/Ganondorf Castle/Ganondorf Boss/Ganondorf").AvailableChestCount = Tracker:FindObjectForCode("@Hyrule Castle/Ganondorf Castle/Ganondorf Boss/Ganondorf").ChestCount
end
function ClearPortals()
	Tracker:FindObjectForCode("osportal").CurrentStage = 0
	Tracker:FindObjectForCode("sfwportal").CurrentStage = 0
	Tracker:FindObjectForCode("nfwportal").CurrentStage = 0
	Tracker:FindObjectForCode("kgportal").CurrentStage = 0
	Tracker:FindObjectForCode("kvportal").CurrentStage = 0
	Tracker:FindObjectForCode("dmportal").CurrentStage = 0
	Tracker:FindObjectForCode("boeportal").CurrentStage = 0
	Tracker:FindObjectForCode("zdportal").CurrentStage = 0
	Tracker:FindObjectForCode("lhportal").CurrentStage = 0
	Tracker:FindObjectForCode("ctportal").CurrentStage = 0
	Tracker:FindObjectForCode("uzrportal").CurrentStage = 0
	Tracker:FindObjectForCode("gmportal").CurrentStage = 0
	Tracker:FindObjectForCode("mcportal").CurrentStage = 0
	Tracker:FindObjectForCode("stportal").CurrentStage = 0
	Tracker:FindObjectForCode("sgportal").CurrentStage = 0
end
function SetSettings()
	print(Dump_table(SLOT_DATA.Settings))
	if SLOT_DATA["World Version"] == "v0.2.2" or SLOT_DATA["World Version"] == "v0.2.1" or SLOT_DATA["World Version"] == "v0.2.0" or SLOT_DATA["World Version"] == "v0.1.5" or SLOT_DATA["World Version"] == "v0.1.3" or SLOT_DATA["World Version"] == "v0.1.2" or SLOT_DATA["World Version"] == "v0.1.1" or SLOT_DATA["World Version"] == "v0.1" then
		--skip if version is less than v0.2.3
	elseif SLOT_DATA["World Version"] == "v0.2.3" or SLOT_DATA["World Version"] == "v0.2.4" or SLOT_DATA["World Version"] == "v0.2.5" or SLOT_DATA["World Version"] == "v0.3.0" then
		--till version 0.3.0
		if SLOT_DATA.Settings["Logic Settings"] == "Glitchless" then
			Tracker:FindObjectForCode("glitched").CurrentStage = 1
		elseif (SLOT_DATA.Settings["Logic Settings"] == "No Logic") or (SLOT_DATA.Settings["Logic Settings"] == "Glitched") then
			Tracker:FindObjectForCode("glitched").CurrentStage = 0
		end
		if SLOT_DATA.Settings["Poes Shuffled"] == "Yes" then
			Tracker:FindObjectForCode("poes").CurrentStage = 0
		elseif SLOT_DATA.Settings["Poes Shuffled"] == "No" then
			Tracker:FindObjectForCode("poes").CurrentStage = 1
		end
		if SLOT_DATA.Settings["Golden Bugs Shuffled"] == "Yes" then
			Tracker:FindObjectForCode("gbugs").CurrentStage = 0
		elseif SLOT_DATA.Settings["Golden Bugs Shuffled"] == "No" then
			Tracker:FindObjectForCode("gbugs").CurrentStage = 1
		end
		if SLOT_DATA.Settings["Castle Requirements"] == "Open" then
			Tracker:FindObjectForCode("castlerequirements").CurrentStage = 0
		elseif SLOT_DATA.Settings["Castle Requirements"] == "Fused Shadows" then
			Tracker:FindObjectForCode("castlerequirements").CurrentStage = 1
		elseif SLOT_DATA.Settings["Castle Requirements"] == "Mirror Shards" then
			Tracker:FindObjectForCode("castlerequirements").CurrentStage = 2
		elseif SLOT_DATA.Settings["Castle Requirements"] == "All Dungeons" then
			Tracker:FindObjectForCode("castlerequirements").CurrentStage = 3
		elseif SLOT_DATA.Settings["Castle Requirements"] == "Vanilla" then
			Tracker:FindObjectForCode("castlerequirements").CurrentStage = 4
		end
		if SLOT_DATA.Settings["Palace of Twilight Requirements"] == "Open" then
			Tracker:FindObjectForCode("palacerequirements").CurrentStage = 3
		elseif SLOT_DATA.Settings["Palace of Twilight Requirements"] == "Fused Shadows" then
			Tracker:FindObjectForCode("palacerequirements").CurrentStage = 1
		elseif SLOT_DATA.Settings["Palace of Twilight Requirements"] == "Mirror Shards" then
			Tracker:FindObjectForCode("palacerequirements").CurrentStage = 2
		elseif SLOT_DATA.Settings["Palace of Twilight Requirements"] == "Vanilla" then
			Tracker:FindObjectForCode("palacerequirements").CurrentStage = 0
		end
		if SLOT_DATA.Settings["Faron Woods Logic"] == "Open" then
			Tracker:FindObjectForCode("faronwoods").CurrentStage = 0
		elseif SLOT_DATA.Settings["Faron Woods Logic"] == "Closed" then
			Tracker:FindObjectForCode("faronwoods").CurrentStage = 1
		end
		if SLOT_DATA.Settings["Lakebed Entrance Requirements"] == "Yes" then
			Tracker:FindObjectForCode("skiplakebedentrance").CurrentStage = 0
		elseif SLOT_DATA.Settings["Lakebed Entrance Requirements"] == "No" then
			Tracker:FindObjectForCode("skiplakebedentrance").CurrentStage = 1
		end
		if SLOT_DATA.Settings["Arbiters Grounds Entrance Requirements"] == "Yes" then
			Tracker:FindObjectForCode("skiparbitersentrance").CurrentStage = 0
		elseif SLOT_DATA.Settings["Arbiters Grounds Entrance Requirements"] == "No" then
			Tracker:FindObjectForCode("skiparbitersentrance").CurrentStage = 1
		end
		if SLOT_DATA.Settings["Snowpeak Entrance Requirements"] == "Yes" then
			Tracker:FindObjectForCode("skipsnowpeakentrance").CurrentStage = 0
		elseif SLOT_DATA.Settings["Snowpeak Entrance Requirements"] == "No" then
			Tracker:FindObjectForCode("skipsnowpeakentrance").CurrentStage = 1
		end
		if SLOT_DATA.Settings["City in the Sky Entrance Requirements"] == "Yes" then
			Tracker:FindObjectForCode("skipcityintheskyentrance").CurrentStage = 0
		elseif SLOT_DATA.Settings["City in the Sky Entrance Requirements"] == "No" then
			Tracker:FindObjectForCode("skipcityintheskyentrance").CurrentStage = 1
		end
		if SLOT_DATA.Settings["Goron Mines Entrance Requirements"] == "Open" then
			Tracker:FindObjectForCode("goronminesentrance").CurrentStage = 0
		elseif SLOT_DATA.Settings["Goron Mines Entrance Requirements"] == "No Wrestling" then
			Tracker:FindObjectForCode("goronminesentrance").CurrentStage = 1
		elseif SLOT_DATA.Settings["Goron Mines Entrance Requirements"] == "Closed" then
			Tracker:FindObjectForCode("goronminesentrance").CurrentStage = 2
		end
		if SLOT_DATA.Settings["Temple of Time Entrance Requirements"] == "Open" then
			Tracker:FindObjectForCode("templeoftimeentrance").CurrentStage = 0
		elseif SLOT_DATA.Settings["Temple of Time Entrance Requirements"] == "Open Grove" then
			Tracker:FindObjectForCode("templeoftimeentrance").CurrentStage = 1
		elseif SLOT_DATA.Settings["Temple of Time Entrance Requirements"] == "Closed" then
			Tracker:FindObjectForCode("templeoftimeentrance").CurrentStage = 2
		end
		if SLOT_DATA.Settings["Skip Prologue"] == "Yes" then
			Tracker:FindObjectForCode("skipprologue").CurrentStage = 0
		end
		if SLOT_DATA.Settings["Faron Twilight Cleared"] == "Yes" then
			Tracker:FindObjectForCode("farontwilightcleared").CurrentStage = 0
		end
		if SLOT_DATA.Settings["Eldin Twilight Cleared"] == "Yes" then
			Tracker:FindObjectForCode("eldintwilightcleared").CurrentStage = 0
		end
		if SLOT_DATA.Settings["Lanayru Twilight Cleared"] == "Yes" then
			Tracker:FindObjectForCode("lanayrutwilightcleared").CurrentStage = 0
		end
		if SLOT_DATA.Settings["Skip MDH"] == "Yes" then
			Tracker:FindObjectForCode("skipmdh").CurrentStage = 0
		end
		if SLOT_DATA.Settings["Open Map"] == "Yes" then
			Tracker:FindObjectForCode("openmap").CurrentStage = 0
		elseif SLOT_DATA.Settings["Open Map"] == "No" then
			Tracker:FindObjectForCode("openmap").CurrentStage = 1
		end
		if SLOT_DATA.Settings["Increase Wallet"] == "Yes" then
			Tracker:FindObjectForCode("walletsize").CurrentStage = 3
		elseif SLOT_DATA.Settings["Increase Wallet"] == "No" then
			Tracker:FindObjectForCode("walletsize").CurrentStage = 1
		end
		if SLOT_DATA.Settings["Transform Anywhere"] == "Yes" then
			Tracker:FindObjectForCode("transformanywhere").CurrentStage = 0
		elseif SLOT_DATA.Settings["Transform Anywhere"] == "No" then
			Tracker:FindObjectForCode("transformanywhere").CurrentStage = 1
		end
		if SLOT_DATA.Settings["Bonks do Damage"] == "Yes" then
			Tracker:FindObjectForCode("bonksdodamage").CurrentStage = 0
		elseif SLOT_DATA.Settings["Bonks do Damage"] == "No" then
			Tracker:FindObjectForCode("bonksdodamage").CurrentStage = 1
		end
		if SLOT_DATA.Settings["Damage Magnification"] == "Vanilla" then
			Tracker:FindObjectForCode("damagemagnification").CurrentStage = 0
		elseif SLOT_DATA.Settings["Damage Magnification"] == "Double" then
			Tracker:FindObjectForCode("damagemagnification").CurrentStage = 1
		elseif SLOT_DATA.Settings["Damage Magnification"] == "Triple" then
			Tracker:FindObjectForCode("damagemagnification").CurrentStage = 2
		elseif SLOT_DATA.Settings["Damage Magnification"] == "Quadruple" then
			Tracker:FindObjectForCode("damagemagnification").CurrentStage = 3
		elseif SLOT_DATA.Settings["Damage Magnification"] == "Ohko" then
			Tracker:FindObjectForCode("damagemagnification").CurrentStage = 4
		end
		if SLOT_DATA.Settings["Small Key Settings"] == "Vanilla" then
			Tracker:FindObjectForCode("smallkeys").CurrentStage = 0
		elseif SLOT_DATA.Settings["Small Key Settings"] == "Own Dungeon" then
			Tracker:FindObjectForCode("smallkeys").CurrentStage = 1
		elseif SLOT_DATA.Settings["Small Key Settings"] == "Any Dungeon" then
			Tracker:FindObjectForCode("smallkeys").CurrentStage = 2
		elseif SLOT_DATA.Settings["Small Key Settings"] == "Anywhere" then
			Tracker:FindObjectForCode("smallkeys").CurrentStage = 3
		elseif SLOT_DATA.Settings["Small Key Settings"] == "Startwith" then
			Tracker:FindObjectForCode("smallkeys").CurrentStage = 4
		end
		if SLOT_DATA.Settings["Big Key Settings"] == "Vanilla" then
			Tracker:FindObjectForCode("bigkeys").CurrentStage = 0
		elseif SLOT_DATA.Settings["Big Key Settings"] == "Own Dungeon" then
			Tracker:FindObjectForCode("bigkeys").CurrentStage = 1
		elseif SLOT_DATA.Settings["Big Key Settings"] == "Any Dungeon" then
			Tracker:FindObjectForCode("bigkeys").CurrentStage = 2
		elseif SLOT_DATA.Settings["Big Key Settings"] == "Anywhere" then
			Tracker:FindObjectForCode("bigkeys").CurrentStage = 3
		elseif SLOT_DATA.Settings["Big Key Settings"] == "Startwith" then
			Tracker:FindObjectForCode("bigkeys").CurrentStage = 4
		end
		if SLOT_DATA.Settings["Open Door of Time"] == "Yes" then
			Tracker:FindObjectForCode("dooroftime").CurrentStage = 0
		elseif SLOT_DATA.Settings["Open Door of Time"] == "No" then
			Tracker:FindObjectForCode("dooroftime").CurrentStage = 1
		end

		Tracker:AddLayouts("layouts/archipelago_keys.json")
		Tracker:AddLayouts("layouts/archipelago_item_grid.json")

	else -- if v0.4.X+
	-- Time Savers
		if SLOT_DATA.Settings["Open Map"] == "Yes" then
			Tracker:FindObjectForCode("openmap").CurrentStage = 0
		else
			Tracker:FindObjectForCode("openmap").CurrentStage = 1
		end

		if SLOT_DATA.Settings["Open Door of Time"] == "Yes" then
			Tracker:FindObjectForCode("dooroftime").CurrentStage = 0
		else
			Tracker:FindObjectForCode("dooroftime").CurrentStage = 1
		end

		if SLOT_DATA.Settings["Goron Mines Shortcut"] == "Yes" then
			Tracker:FindObjectForCode("goronminesshortcut").CurrentStage = 0
		else
			Tracker:FindObjectForCode("goronminesshortcut").CurrentStage = 1
		end

		if SLOT_DATA.Settings["Castle Shortcut"] == "Yes" then
			Tracker:FindObjectForCode("hyrulecastleshortcut").CurrentStage = 0
		else
			Tracker:FindObjectForCode("hyrulecastleshortcut").CurrentStage = 1
		end

		if SLOT_DATA.Settings["Skip Bridge Donation"] == "Yes" then
			Tracker:FindObjectForCode("skipbridgedonation").CurrentStage = 0
		else
			Tracker:FindObjectForCode("skipbridgedonation").CurrentStage = 1
		end


		-- Additional Settings
		if SLOT_DATA.Settings["Transform Anywhere"] == "Yes" then
			Tracker:FindObjectForCode("transformanywhere").CurrentStage = 0
		else
			Tracker:FindObjectForCode("transformanywhere").CurrentStage = 1
		end

		if SLOT_DATA.Settings["Wallet Size"] == "Reduced" then
			Tracker:FindObjectForCode("walletsize").CurrentStage = 0
		elseif SLOT_DATA.Settings["Wallet Size"] == "Vanilla" then
			Tracker:FindObjectForCode("walletsize").CurrentStage = 1
		elseif SLOT_DATA.Settings["Wallet Size"] == "Hd" then
			Tracker:FindObjectForCode("walletsize").CurrentStage = 2
		else
			Tracker:FindObjectForCode("walletsize").CurrentStage = 3
		end

		if SLOT_DATA.Settings["Bonks do Damage"] == "Yes" then
			Tracker:FindObjectForCode("bonksdodamage").CurrentStage = 0
		else
			Tracker:FindObjectForCode("bonksdodamage").CurrentStage = 1
		end

		if SLOT_DATA.Settings["Damage Magnification"] == "Vanilla" then
			Tracker:FindObjectForCode("damagemagnification").CurrentStage = 0
		elseif SLOT_DATA.Settings["Damage Magnification"] == "Double" then
			Tracker:FindObjectForCode("damagemagnification").CurrentStage = 1
		elseif SLOT_DATA.Settings["Damage Magnification"] == "Triple" then
			Tracker:FindObjectForCode("damagemagnification").CurrentStage = 2
		elseif SLOT_DATA.Settings["Damage Magnification"] == "Quadruple" then
			Tracker:FindObjectForCode("damagemagnification").CurrentStage = 3
		else
			Tracker:FindObjectForCode("damagemagnification").CurrentStage = 4
		end

		if SLOT_DATA.Settings["Ilia Quest"] == "Vanilla" then
			Tracker:FindObjectForCode("iliaquest").CurrentStage = 0
		elseif SLOT_DATA.Settings["Ilia Quest"] == "Letter" then
			Tracker:FindObjectForCode("iliaquest").CurrentStage = 1
			Tracker:FindObjectForCode("@Eldin Province/Submaps/Kakariko Renados Sanctuary/Renados Letter/").AvailableChestCount = 0
		elseif SLOT_DATA.Settings["Ilia Quest"] == "Invoice" then
			Tracker:FindObjectForCode("iliaquest").CurrentStage = 2
			Tracker:FindObjectForCode("@Eldin Province/Submaps/Kakariko Renados Sanctuary/Renados Letter/").AvailableChestCount = 0
			Tracker:FindObjectForCode("@Lanayru Province/Submaps/Castle Town Telmas Bar/Telma Invoice/").AvailableChestCount = 0
		elseif SLOT_DATA.Settings["Ilia Quest"] == "Statue" then
			Tracker:FindObjectForCode("iliaquest").CurrentStage = 3
			Tracker:FindObjectForCode("@Eldin Province/Submaps/Kakariko Renados Sanctuary/Renados Letter/").AvailableChestCount = 0
			Tracker:FindObjectForCode("@Lanayru Province/Submaps/Castle Town Telmas Bar/Telma Invoice/").AvailableChestCount = 0
			Tracker:FindObjectForCode("@Lanayru Province/Lanayru Field/Outside Castle Town South/Wooden Statue/").AvailableChestCount = 0
		else
			Tracker:FindObjectForCode("iliaquest").CurrentStage = 4
			Tracker:FindObjectForCode("@Eldin Province/Submaps/Kakariko Renados Sanctuary/Renados Letter/").AvailableChestCount = 0
			Tracker:FindObjectForCode("@Lanayru Province/Submaps/Castle Town Telmas Bar/Telma Invoice/").AvailableChestCount = 0
			Tracker:FindObjectForCode("@Lanayru Province/Lanayru Field/Outside Castle Town South/Wooden Statue/").AvailableChestCount = 0
			Tracker:FindObjectForCode("@Eldin Province/Hidden Village/Hidden Village/Ilia Charm/").AvailableChestCount = 0
		end


		-- Dungeon Enterance Settings
		if SLOT_DATA.Settings["Lakebed Entrance Requirements"] == "Yes" then
			Tracker:FindObjectForCode("skiplakebedentrance").CurrentStage = 0
		else
			Tracker:FindObjectForCode("skiplakebedentrance").CurrentStage = 1
		end

		if SLOT_DATA.Settings["Arbiters Grounds Entrance Requirements"] == "Yes" then
			Tracker:FindObjectForCode("skiparbitersentrance").CurrentStage = 0
		else
			Tracker:FindObjectForCode("skiparbitersentrance").CurrentStage = 1
		end

		if SLOT_DATA.Settings["Snowpeak Entrance Requirements"] == "Yes" then
			Tracker:FindObjectForCode("skipsnowpeakentrance").CurrentStage = 0
		else
			Tracker:FindObjectForCode("skipsnowpeakentrance").CurrentStage = 1
		end

		if SLOT_DATA.Settings["City in the Sky Entrance Requirements"] == "Yes" then
			Tracker:FindObjectForCode("skipcityintheskyentrance").CurrentStage = 0
		else
			Tracker:FindObjectForCode("skipcityintheskyentrance").CurrentStage = 1
		end

		if SLOT_DATA.Settings["Goron Mines Entrance Requirements"] == "Open" then
			Tracker:FindObjectForCode("goronminesentrance").CurrentStage = 0
		elseif SLOT_DATA.Settings["Goron Mines Entrance Requirements"] == "No Wrestling" then
			Tracker:FindObjectForCode("goronminesentrance").CurrentStage = 1
		else
			Tracker:FindObjectForCode("goronminesentrance").CurrentStage = 2
		end

		if SLOT_DATA.Settings["Sacred Grove Entrance Requirements"] == "Yes" then
			Tracker:FindObjectForCode("skipskullkidfight").CurrentStage = 0
		else
			Tracker:FindObjectForCode("skipskullkidfight").CurrentStage = 1
		end

		if SLOT_DATA.Settings["Temple of Time Sword Requirement"] == "None" then
			Tracker:FindObjectForCode("templeoftimeentrance").CurrentStage = 0
		elseif SLOT_DATA.Settings["Temple of Time Sword Requirement"] == "Wooden Sword" then
			Tracker:FindObjectForCode("templeoftimeentrance").CurrentStage = 1
		elseif SLOT_DATA.Settings["Temple of Time Sword Requirement"] == "Ordon Sword" then
			Tracker:FindObjectForCode("templeoftimeentrance").CurrentStage = 2
		elseif SLOT_DATA.Settings["Temple of Time Sword Requirement"] == "Master Sword" then
			Tracker:FindObjectForCode("templeoftimeentrance").CurrentStage = 3
		else
			Tracker:FindObjectForCode("templeoftimeentrance").CurrentStage = 4
		end


		-- Logic Settings
		if SLOT_DATA.Settings["Logic Settings"] == "Glitchless" then
			Tracker:FindObjectForCode("glitched").CurrentStage = 1
		else
			Tracker:FindObjectForCode("glitched").CurrentStage = 0
		end

		if SLOT_DATA.Settings["Castle Requirements"] == "Open" then
			Tracker:FindObjectForCode("castlerequirements").CurrentStage = 0
		elseif SLOT_DATA.Settings["Castle Requirements"] == "Fused Shadows" then
			Tracker:FindObjectForCode("castlerequirements").CurrentStage = 1
		elseif SLOT_DATA.Settings["Castle Requirements"] == "Mirror Shards" then
			Tracker:FindObjectForCode("castlerequirements").CurrentStage = 2
		elseif SLOT_DATA.Settings["Castle Requirements"] == "Dungeons" then
			Tracker:FindObjectForCode("castlerequirements").CurrentStage = 3
		elseif SLOT_DATA.Settings["Castle Requirements"] == "Vanilla" then
			Tracker:FindObjectForCode("castlerequirements").CurrentStage = 4
		elseif SLOT_DATA.Settings["Castle Requirements"] == "Poe Souls" then
			Tracker:FindObjectForCode("castlerequirements").CurrentStage = 5
		else
			Tracker:FindObjectForCode("castlerequirements").CurrentStage = 6
		end

		if SLOT_DATA.Settings["Castle Requirements Count"] then
			Tracker:FindObjectForCode("barrieramount").AcquiredCount = SLOT_DATA.Settings["Castle Requirements Count"]
		end

		if SLOT_DATA.Settings["Castle Big Key Requirements"] == "None" then
			Tracker:FindObjectForCode("castlebkrequirements").CurrentStage = 0
		elseif SLOT_DATA.Settings["Castle Big Key Requirements"] == "Fused Shadows" then
			Tracker:FindObjectForCode("castlebkrequirements").CurrentStage = 1
		elseif SLOT_DATA.Settings["Castle Big Key Requirements"] == "Mirror Shards" then
			Tracker:FindObjectForCode("castlebkrequirements").CurrentStage = 2
		elseif SLOT_DATA.Settings["Castle Big Key Requirements"] == "Dungeons" then
			Tracker:FindObjectForCode("castlebkrequirements").CurrentStage = 3
		elseif SLOT_DATA.Settings["Castle Big Key Requirements"] == "Vanilla" then
			Tracker:FindObjectForCode("castlebkrequirements").CurrentStage = 4
		elseif SLOT_DATA.Settings["Castle Big Key Requirements"] == "Poe Souls" then
			Tracker:FindObjectForCode("castlebkrequirements").CurrentStage = 5
		else
			Tracker:FindObjectForCode("castlebkrequirements").CurrentStage = 6
		end

		if SLOT_DATA.Settings["Castle Big Key Requirements Count"] then
			Tracker:FindObjectForCode("bigkeygateamount").AcquiredCount = SLOT_DATA.Settings["Castle Big Key Requirements Count"]
		end

		if SLOT_DATA.Settings["Palace of Twilight Requirements"] == "Open" then
			Tracker:FindObjectForCode("palacerequirements").CurrentStage = 0
		elseif SLOT_DATA.Settings["Palace of Twilight Requirements"] == "Fused Shadows" then
			Tracker:FindObjectForCode("palacerequirements").CurrentStage = 1
		elseif SLOT_DATA.Settings["Palace of Twilight Requirements"] == "Mirror Shards" then
			Tracker:FindObjectForCode("palacerequirements").CurrentStage = 2
		else
			Tracker:FindObjectForCode("palacerequirements").CurrentStage = 3
		end

		if SLOT_DATA.Settings["Faron Woods Logic"] == "Open" then
			Tracker:FindObjectForCode("faronwoods").CurrentStage = 0
		else
			Tracker:FindObjectForCode("faronwoods").CurrentStage = 1
		end


		-- Item Pool / Loaction Settings
		if SLOT_DATA.Settings["Golden Bugs Shuffled"] == "Yes" then
			Tracker:FindObjectForCode("bugs").CurrentStage = 0
		else
			Tracker:FindObjectForCode("bugs").CurrentStage = 1
		end

		if SLOT_DATA.Settings["Sky Chracters Shuffled"] == "Yes" then
			Tracker:FindObjectForCode("skycharacters").CurrentStage = 0
		else
			Tracker:FindObjectForCode("skycharacters").CurrentStage = 1
		end

		if SLOT_DATA.Settings["NPC Items Shuffled"] == "Yes" then
			Tracker:FindObjectForCode("npcitems").CurrentStage = 0
		else
			Tracker:FindObjectForCode("npcitems").CurrentStage = 1
		end

		if SLOT_DATA.Settings["Shop Items Shuffled"] == "Yes" then
			Tracker:FindObjectForCode("shuffleshops").CurrentStage = 0
		else
			Tracker:FindObjectForCode("shuffleshops").CurrentStage = 1
		end

		if SLOT_DATA.Settings["Hidden Skills Shuffled"] == "Yes" then
			Tracker:FindObjectForCode("hiddenskills").CurrentStage = 0
		else
			Tracker:FindObjectForCode("hiddenskills").CurrentStage = 1
		end

		if SLOT_DATA.Settings["Poes Shuffled"] == "Yes" then
			Tracker:FindObjectForCode("poes").CurrentStage = 0
		else
			Tracker:FindObjectForCode("poes").CurrentStage = 1
		end

		if SLOT_DATA.Settings["Heart Pieces Shuffled"] == "Yes" then
			Tracker:FindObjectForCode("heartpieces").CurrentStage = 0
		else
			Tracker:FindObjectForCode("heartpieces").CurrentStage = 1
		end

		if SLOT_DATA.Settings["Freestanding Rupee Shuffled"] == "Yes" then
			Tracker:FindObjectForCode("freerupees").CurrentStage = 0
		else
			Tracker:FindObjectForCode("freerupees").CurrentStage = 1
		end

		if SLOT_DATA.Settings["Hidden Rupee Shuffled"] == "Yes" then
			Tracker:FindObjectForCode("hiddenrupees").CurrentStage = 0
		else
			Tracker:FindObjectForCode("hiddenrupees").CurrentStage = 1
		end


		-- Dungeon Items
		if SLOT_DATA.Settings["Small Key Settings"] == "Start With" then
			Tracker:FindObjectForCode("smallkeys").CurrentStage = 0
		elseif SLOT_DATA.Settings["Small Key Settings"] == "Vanilla" then
			Tracker:FindObjectForCode("smallkeys").CurrentStage = 1
		elseif SLOT_DATA.Settings["Small Key Settings"] == "Own Dungeon" then
			Tracker:FindObjectForCode("smallkeys").CurrentStage = 2
		elseif SLOT_DATA.Settings["Small Key Settings"] == "Any Dungeon" then
			Tracker:FindObjectForCode("smallkeys").CurrentStage = 3
		else
			Tracker:FindObjectForCode("smallkeys").CurrentStage = 4
		end

		if SLOT_DATA.Settings["Big Key Settings"] == "Start With" then
			Tracker:FindObjectForCode("bigkeys").CurrentStage = 0
		elseif SLOT_DATA.Settings["Big Key Settings"] == "Vanilla" then
			Tracker:FindObjectForCode("bigkeys").CurrentStage = 1
		elseif SLOT_DATA.Settings["Big Key Settings"] == "Own Dungeon" then
			Tracker:FindObjectForCode("bigkeys").CurrentStage = 2
		elseif SLOT_DATA.Settings["Big Key Settings"] == "Any Dungeon" then
			Tracker:FindObjectForCode("bigkeys").CurrentStage = 3
		else
			Tracker:FindObjectForCode("bigkeys").CurrentStage = 4
		end


		-- Forced Settings
		Tracker:FindObjectForCode("skipprologue").CurrentStage = 0
		Tracker:FindObjectForCode("farontwilightcleared").CurrentStage = 0
		Tracker:FindObjectForCode("eldintwilightcleared").CurrentStage = 0
		Tracker:FindObjectForCode("lanayrutwilightcleared").CurrentStage = 0
		Tracker:FindObjectForCode("skipmdh").CurrentStage = 0
		Tracker:FindObjectForCode("pairedentrances").CurrentStage = 0
		Tracker:FindObjectForCode("decoupledentrances").CurrentStage = 1
		Tracker:FindObjectForCode("dungeonshuffled").CurrentStage = 0
		Tracker:FindObjectForCode("exteriorshuffled").CurrentStage = 1
		Tracker:FindObjectForCode("interiorshuffled").CurrentStage = 1
		Tracker:FindObjectForCode("onewayshuffled").CurrentStage = 1
		Tracker:FindObjectForCode("caveshuffled").CurrentStage = 1
		Tracker:FindObjectForCode("grottoshuffled").CurrentStage = 1
		Tracker:FindObjectForCode("bossshuffled").CurrentStage = 1
	end
end
function InitPortals()
	if Tracker:FindObjectForCode("openmap").CurrentStage == 0 then
		Tracker:FindObjectForCode("osportal").CurrentStage = 1
		Tracker:FindObjectForCode("sfwportal").CurrentStage = 1
		Tracker:FindObjectForCode("nfwportal").CurrentStage = 1
		Tracker:FindObjectForCode("kgportal").CurrentStage = 1
		Tracker:FindObjectForCode("kvportal").CurrentStage = 1
		Tracker:FindObjectForCode("dmportal").CurrentStage = 1
		Tracker:FindObjectForCode("zdportal").CurrentStage = 1
		Tracker:FindObjectForCode("lhportal").CurrentStage = 1
		Tracker:FindObjectForCode("ctportal").CurrentStage = 1
		if Tracker:FindObjectForCode("skipsnowpeakentranceon") then
			Tracker:FindObjectForCode("stportal").CurrentStage = 1
		end
	else
		local canWarp = false
		local canReachOrdona = false
		local canReachFaron = false
		local canReachEldin = false
		local canReachLanayru = false
		local canReachSnowpeak = false
		local canReachGerudo = false
		for _, currentstage in pairs(WARPABLE_STAGES) do
			if canAccess(currentstage) then
				canWarp = true
				break
			end
		end
		for _, targetstage in pairs(ORDONA_MAP_ROOMS) do
			if canAccess(targetstage) then
				canReachOrdona = true
				break
			end
		end
		for _, targetstage in pairs(FARON_MAP_ROOMS) do
			if canAccess(targetstage) then
				canReachFaron = true
				break
			end
		end
		for _, targetstage in pairs(ELDIN_MAP_ROOMS) do
			if canAccess(targetstage) then
				canReachEldin = true
				break
			end
		end
		for _, targetstage in pairs(LANAYRU_MAP_ROOMS) do
			if canAccess(targetstage) then
				canReachLanayru = true
				break
			end
		end
		for _, targetstage in pairs(SNOWPEAK_MAP_ROOMS) do
			if canAccess(targetstage) then
				canReachSnowpeak = true
				break
			end
		end
		for _, targetstage in pairs(GERUDO_MAP_ROOMS) do
			if canAccess(targetstage) then
				canReachGerudo = true
				break
			end
		end
		if canWarp then
			if canReachOrdona then
				Tracker:FindObjectForCode("osportal").CurrentStage = 1
			end
			if canReachFaron then
				Tracker:FindObjectForCode("sfwportal").CurrentStage = 1
				Tracker:FindObjectForCode("nfwportal").CurrentStage = 1
			end
			if canReachEldin then
				Tracker:FindObjectForCode("kgportal").CurrentStage = 1
				Tracker:FindObjectForCode("kvportal").CurrentStage = 1
				Tracker:FindObjectForCode("dmportal").CurrentStage = 1
			end
			if canReachLanayru then
				Tracker:FindObjectForCode("zdportal").CurrentStage = 1
				Tracker:FindObjectForCode("lhportal").CurrentStage = 1
				Tracker:FindObjectForCode("ctportal").CurrentStage = 1
			end
			if canReachSnowpeak and Tracker:FindObjectForCode("skipsnowpeakentranceon") then
				Tracker:FindObjectForCode("stportal").CurrentStage = 1
			end
		end
	end
end
function InitItems()
	Tracker:FindObjectForCode("faronvesseloflight").Active = true
	Tracker:FindObjectForCode("eldinvesseloflight").Active = true
	Tracker:FindObjectForCode("lanayruvesseloflight").Active = true
	Tracker:FindObjectForCode("youthsscent").Active = true
	Tracker:FindObjectForCode("iliascent").Active = true
end
function InitMap()
	Tracker:UiHint("ActivateTab", "Full Map")
	Tracker:UiHint("ActivateTab", "Overworld")
	Tracker:UiHint("ActivateTab", "Main Map")
end
function SetHintsFromSlotData()
	if SLOT_DATA["World Version"] == "v0.3.0" or SLOT_DATA["World Version"] == "v0.2.5" or SLOT_DATA["World Version"] == "v0.2.4" or SLOT_DATA["World Version"] == "v0.2.3" or SLOT_DATA["World Version"] == "v0.2.2" or SLOT_DATA["World Version"] == "v0.2.1" or SLOT_DATA["World Version"] == "v0.2.0" or SLOT_DATA["World Version"] == "v0.1.5" or SLOT_DATA["World Version"] == "v0.1.3" or SLOT_DATA["World Version"] == "v0.1.2" or SLOT_DATA["World Version"] == "v0.1.1" or SLOT_DATA["World Version"] == "v0.1" then
		--skip for up to v0.3.0
	else
		for k, v in pairs(SLOT_DATA.LocationClassification) do
			if v == "Excluded" then
				UpdateHints(tonumber(k), 20)
			elseif v == "Priority" then
				UpdateHints(tonumber(k), 30)
			end
		end
	end
end
function CorrectMistakes()
	if SLOT_DATA["World Version"] == "v0.2.3" then
		SLOT_DATA.Settings["Lakebed Entrance Requirements"] = SLOT_DATA.Settings["Lakebed Entrance Requirements"] or SLOT_DATA.Settings["Lakebed Enterance Requirements"]
		SLOT_DATA.Settings["Arbiters Grounds Entrance Requirements"] = SLOT_DATA.Settings["Arbiters Grounds Entrance Requirements"] or SLOT_DATA.Settings["Arbiters Grounds Requirements"]
		SLOT_DATA.Settings["Snowpeak Entrance Requirements"] = SLOT_DATA.Settings["Snowpeak Entrance Requirements"] or SLOT_DATA.Settings["Snowpeak Enterance Requirements"]
		SLOT_DATA.Settings["City in the Sky Entrance Requirements"] = SLOT_DATA.Settings["City in the Sky Entrance Requirements"] or SLOT_DATA.Settings["City in the Sky Enterance Requirements"]
		SLOT_DATA.Settings["Goron Mines Entrance Requirements"] = SLOT_DATA.Settings["Goron Mines Entrance Requirements"] or SLOT_DATA.Settings["Goron Mines Enterance Requirements"]
		SLOT_DATA.Settings["Temple of Time Entrance Requirements"] = SLOT_DATA.Settings["Temple of Time Entrance Requirements"] or SLOT_DATA.Settings["Temple of Time Enterance Requirements"]
		SLOT_DATA.Settings["Damage Magnification"] = SLOT_DATA.Settings["Damage Magnification"] or SLOT_DATA.Settings["Damage Magnifiation"]
	end
end


function OnClear(slot_data)
	DebugAP(string.format("called onClear, slot_data:\n%s", Dump_table(slot_data)))
	SLOT_DATA = slot_data
	print(Dump_table(SLOT_DATA))
	CorrectMistakes()
	CUR_INDEX = -1
	PLAYER_ID = Archipelago.PlayerNumber or -1
	TEAM_NUMBER = Archipelago.TeamNumber or 0
	if SLOT_DATA["World Version"] == "v0.2.3" or SLOT_DATA["World Version"] == "v0.2.2" or SLOT_DATA["World Version"] == "v0.2.1" or SLOT_DATA["World Version"] == "v0.2.0" or SLOT_DATA["World Version"] == "v0.1.5" or SLOT_DATA["World Version"] == "v0.1.3" or SLOT_DATA["World Version"] == "v0.1.2" or SLOT_DATA["World Version"] == "v0.1.1" or SLOT_DATA["World Version"] == "v0.1" then
		--skip if version is less than v0.2.4
	elseif SLOT_DATA["World Version"] == "v0.2.4" then
		Archipelago:SetNotify(SERVER_COPY)
		Archipelago:Get(SERVER_COPY)
	else --apply for all version v0.2.5+
		local server_copy = {}
		for _, sd in pairs(SERVER_COPY) do
			table.insert(server_copy, "TP_"..TEAM_NUMBER.."_"..PLAYER_ID.."_"..sd)
		end
		Archipelago:SetNotify(server_copy)
		Archipelago:Get(server_copy)
	end
	local game_beaten = {"_read_client_status_"..TEAM_NUMBER.."_"..PLAYER_ID}
	Archipelago:SetNotify(game_beaten)
	Archipelago:Get(game_beaten)
	local HINTS_ID = {"_read_hints_"..TEAM_NUMBER.."_"..PLAYER_ID}
	Archipelago:SetNotify(HINTS_ID)
	Archipelago:Get(HINTS_ID)

	ClearTracker()
	SetSettings()
	InitPortals()
	InitItems()
	InitMap()
	SetHintsFromSlotData()
	--ER_NODES["OutsideLinksHouse"]["spawn"] = true
	--ER_NODES["Portal"]["spawn"] = true
	Tracker:FindObjectForCode("tutorial").CurrentStage = 0
end

function OnItem(index, item_id, item_name, player_number)
	DebugAP(string.format("called onItem: index:'%s' id:'%s' name:'%s' player:'%s' cur_index:'%s'", index, item_id, item_name, player_number, CUR_INDEX))
	if not AUTOTRACKER_ENABLE_ITEM_TRACKING then
		return
	end
	if index <= CUR_INDEX then
		return
	end
	CUR_INDEX = index;
	local v = ITEM_MAPPING[item_id]
	if not v then
		DebugAP(string.format("onItem: could not find item mapping for id %s", item_id))
		return
	end
	DebugAP(string.format("onItem: code: %s, type %s", v[1], v[2]))
	if not v[1] then
		return
	end
	local obj = Tracker:FindObjectForCode(v[1])
	if obj then
		if v[1] == "bombbag" then
			Tracker:FindObjectForCode("waterbomb").Active = true
		end
		if v[2] == "toggle" then
			obj.Active = true
		elseif v[2] == "progressive" then
			if obj.Active then
				obj.CurrentStage = obj.CurrentStage + 1
			else
				obj.Active = true
			end
		elseif v[2] == "consumable" then
			obj.AcquiredCount = obj.AcquiredCount + obj.Increment
		else
			DebugAP(string.format("onItem: unknown item type %s for code %s", v[2], v[1]))
		end
	else
		DebugAP(string.format("onItem: could not find object for code %s", v[1]))
	end
end

function OnLocation(location_id, location_name)
	DebugAP(string.format("called onLocation: id:'%s' name:'%s'", location_id, location_name))
	if not AUTOTRACKER_ENABLE_LOCATION_TRACKING then
		return
	end
	local v = LOCATION_MAPPING[location_id]
	if not v then
		DebugAP(string.format("onLocation: could not find location mapping for id %s", location_id))
	end
	if not v[1] then
		return
	end
	local obj = Tracker:FindObjectForCode(v[1])
	if obj then
		if v[1]:sub(1, 1) == "@" then
			obj.AvailableChestCount = obj.AvailableChestCount - 1
		else
			obj.Active = true
		end
	else
		DebugAP(string.format("onLocation: could not find object for code %s", v[1]))
	end
end

function OnScout(location_id, location_name, item_id, item_name, item_player)
	DebugAP(string.format("called onScout: location:'%s', '%s' item:%s, %s, %s", location_id, location_name, item_id, item_name, item_player))
end

function OnBounce(json)
	DebugAP(string.format("called onBounce: %s", Dump_table(json)))
end

function OnNotify(_key, value, old)
	DebugAP(string.format("called onNotify: key:'%s' value:'%s' old_value:'%s'", _key, value, old))
	local key = _key
	if value == old then return end
	local _, _, team, player = string.find(_key, "_read_client_status_(.*)_(.*)")
	if team == ""..TEAM_NUMBER and player == ""..PLAYER_ID then
		local victory = value == 30
		Tracker:FindObjectForCode("hccompleted").Active = victory
		Tracker:FindObjectForCode("@Hyrule Castle/Ganondorf Castle/Ganondorf Boss/Ganondorf").AvailableChestCount = Tracker:FindObjectForCode("@Hyrule Castle/Ganondorf Castle/Ganondorf Boss/Ganondorf").AvailableChestCount - (victory and 1 or 0)
	end
	if SLOT_DATA["World Version"] == "v0.2.4" or SLOT_DATA["World Version"] == "v0.2.3" or SLOT_DATA["World Version"] == "v0.2.2" or SLOT_DATA["World Version"] == "v0.2.1" or SLOT_DATA["World Version"] == "v0.2.0" or SLOT_DATA["World Version"] == "v0.1.5" or SLOT_DATA["World Version"] == "v0.1.3" or SLOT_DATA["World Version"] == "v0.1.2" or SLOT_DATA["World Version"] == "v0.1.1" or SLOT_DATA["World Version"] == "v0.1" then
		--skip for up to v0.2.4
	else
		_, _, key = string.find(_key, "TP_.*_.*_(.*)")
		if _key == "_read_hints_"..TEAM_NUMBER.."_"..PLAYER_ID and Highlight then
			for _, hint in ipairs(value) do
				if not hint.found and hint.finding_player == PLAYER_ID then
					UpdateHints(hint.location, hint.status)
				else
					ClearHints(hint.location)
				end
			end
		end
		if key == "Death Mountain Stone" then
			Tracker:FindObjectForCode("dmhowlingstone").Active = value
		elseif key == "Zora River Stone" then
			Tracker:FindObjectForCode("uzrhowlingstone").Active = value
		elseif key == "Sacred Grove Stone" then
			Tracker:FindObjectForCode("nfwhowlingstone").Active = value
		elseif key == "Lake Hylia Stone" then
			Tracker:FindObjectForCode("lhhowlingstone").Active = value
		elseif key == "Snowpeak Stone" then
			Tracker:FindObjectForCode("smhowlingstone").Active = value
		elseif key == "Hidden Village Stone" then
			Tracker:FindObjectForCode("hvhowlingstone").Active = value
		elseif key == "Medicine Scent" then
			Tracker:FindObjectForCode("medicinescent").Active = value
		elseif key == "ReekFish Scent" then
			Tracker:FindObjectForCode("reekfishscent").Active = value or (Tracker:FindObjectForCode("skipsnowpeakentrance").CurrentStage == 0)
		elseif key == "Poe Scent" then
			Tracker:FindObjectForCode("poescent").Active = value
		elseif key == "Zant Defeated" then
			Tracker:FindObjectForCode("ptcompleted").Active = value
		elseif key == "Stallord Defeated" then
			Tracker:FindObjectForCode("agcompleted").Active = value
		elseif key == "Argorok Defeated" then
			Tracker:FindObjectForCode("cscompleted").Active = value
		elseif key == "Diababa Defeated" then
			Tracker:FindObjectForCode("ftcompleted").Active = value
		elseif key == "Fyrus Defeated" then
			Tracker:FindObjectForCode("gmcompleted").Active = value
		elseif key == "Morpheel Defeated" then
			Tracker:FindObjectForCode("ltcompleted").Active = value
		elseif key == "Blizzeta Defeated" then
			Tracker:FindObjectForCode("srcompleted").Active = value
		elseif key == "Armogohma Defeated" then
			Tracker:FindObjectForCode("ttcompleted").Active = value
		end
		--if 0.3.0 or less
		if SLOT_DATA["World Version"] == "v0.3.0" or SLOT_DATA["World Version"] == "v0.2.5" or SLOT_DATA["World Version"] == "v0.2.4" or SLOT_DATA["World Version"] == "v0.2.3" or SLOT_DATA["World Version"] == "v0.2.2" or SLOT_DATA["World Version"] == "v0.2.1" or SLOT_DATA["World Version"] == "v0.2.0" or SLOT_DATA["World Version"] == "v0.1.5" or SLOT_DATA["World Version"] == "v0.1.3" or SLOT_DATA["World Version"] == "v0.1.2" or SLOT_DATA["World Version"] == "v0.1.1" or SLOT_DATA["World Version"] == "v0.1" then
			if key == "Current Region" and Tracker:FindObjectForCode("autotab").CurrentStage <= 1 then
				if REGION[value] ~= "Main Map" then
					Tracker:UiHint("ActivateTab", REGION[value])
				end
				if REGION[value] == "Faron Woods" then
					Tracker:UiHint("ActivateTab", "Faron Woods")
					Tracker:UiHint("ActivateTab", "Faron")
					Tracker:UiHint("ActivateTab", "Overworld")
				end
				if REGION[value] == "Eldin Region" then
					Tracker:UiHint("ActivateTab", "Eldin Region")
					Tracker:UiHint("ActivateTab", "Eldin")
					Tracker:UiHint("ActivateTab", "Overworld")
				end
				if REGION[value] == "Lanayru Region" then
					Tracker:UiHint("ActivateTab", "Lanayru Region")
					Tracker:UiHint("ActivateTab", "Lanayru")
					Tracker:UiHint("ActivateTab", "Overworld")
				end
				if REGION[value] == "Ordon" or
				REGION[value] == "Sacred Grove" or
				REGION[value] == "Snowpeak Mountain" or
				REGION[value] == "Castle Town" or
				REGION[value] == "Gerudo Desert" then
					Tracker:UiHint("ActivateTab", "Overworld")
				end
				if REGION[value] == "Main Map" and Tracker:FindObjectForCode("autotab").CurrentStage == 1 then
					Tracker:UiHint("ActivateTab", "Overworld")
					Tracker:UiHint("ActivateTab", "Main Map")
				end
			end
		else
			--if v0.4.0+
			if Tracker:FindObjectForCode("autotab").CurrentStage <= 1 then
				if key == "Current Room" then
					CurrentRoom = tonumber(value) or value
				elseif key == "Current Stage" then
					CurrentStage = value
				elseif key == "Current Floor" then
					if value == 254 then
						CurrentFloor = "B2"
					elseif value == 255 then
						CurrentFloor = "B1"
					elseif value == 0 then
						CurrentFloor = "1F"
					elseif value == 1 then
						CurrentFloor = "2F"
					elseif value == 2 then
						CurrentFloor = "3F"
					elseif value == 3 then
						CurrentFloor = "4F"
					elseif value == 4 then
						CurrentFloor = "5F"
					elseif value == 5 then
						CurrentFloor = "6F"
					elseif value == 6 then
						CurrentFloor = "7F"
					elseif value == 7 then
						CurrentFloor = "8F"
					end
				elseif key == "Current Layer" then
					CurrentLayer = tonumber(value) or value
				end
				SwitchMap()
			end
		end
	end
end

function OnNotifyLaunch(key, value)
	DebugAP(string.format("called onNotifyLaunch: key:'%s', value:'%s'", key, value))
	OnNotify(key, value)
end


function UpdateHints(location_id, status)
	if not Highlight then return end
	local locations = LOCATION_MAPPING[location_id]
	for _, location in ipairs(locations) do
		local section = Tracker:FindObjectForCode(location)
		if section then
			print("Updating hint for "..location.." to status "..status)
			section.Highlight = PriorityToHighlight[status]
		else
			DebugAP(string.format("No object found for code: '%s'", location))
		end
	end
end
function ClearHints(locationID)
	if not Highlight then return end
	local locations = LOCATION_MAPPING[locationID]
	if not locations then return end
	for _, location in ipairs(locations) do
		local section = Tracker:FindObjectForCode(location)
		if section then
			print("Clearing hint for "..location)
			section.Highlight = Highlight.None
		else
			DebugAP(string.format("No object found for code: '%s'", location))
		end
	end
end

PriorityToHighlight = {}
if Highlight then
	PriorityToHighlight = {
		[0] = Highlight.Unspecified,
		[10] = Highlight.NoPriority,
		[20] = Highlight.Avoid,
		[30] = Highlight.Priority,
		[40] = Highlight.None -- found
	}
end


function SetView(map, x, y, zoom)
	local autozoom_obj = Tracker:FindObjectForCode("autozoom")
	local autozoom_count = 0
	if autozoom_obj and autozoom_obj.AcquiredCount then
		autozoom_count = autozoom_obj.AcquiredCount
	end
	local zoom_factor = autozoom_count * 0.25
	local adjusted_zoom = math.max(1, zoom + zoom_factor)
	Tracker:UiHint("Zoom " .. map, tostring(adjusted_zoom))
	Tracker:UiHint("Pan " .. map, x .. ", " .. y)
end
function SwitchMap()
	if CurrentStage == "Cave or Ordeals" then
		CurrentStage = "Cave of Ordeals"
	elseif CurrentStage == "Kakriko Interiors" then
		CurrentStage = "Kakariko Interiors"
	end
	local stage = STAGE[CurrentStage]
	if OVERWORLDSTAGES[CurrentStage] then
		if CurrentStage == "Sacred Grove" and CurrentRoom == 2 then
			for segment in string.gmatch(STAGE["Sacred Grove Past"]["Tab"], "[^_]+") do
				Tracker:UiHint("ActivateTab", segment)
			SetView(STAGE["Sacred Grove Past"]["map"], STAGE["Sacred Grove Past"]["x"], STAGE["Sacred Grove Past"]["y"], STAGE["Sacred Grove Past"]["zoom"])
			end
		elseif LAKEHYLIAROOMS[CurrentStage] ~= nil then
			print("SwitchMap: Lake Hylia, CurrentRoom="..tostring(CurrentRoom))
			for name, v in pairs(LAKEHYLIAROOMS) do
				print("Checking room group '"..tostring(name).."' with rooms: "..table.concat(v["room"], ", "))
				for _, n in ipairs(v["room"]) do
					if n == CurrentRoom then
						print("Matched room group '"..tostring(name).."'")
						for segment in string.gmatch(v["Tab"], "[^_]+") do
							Tracker:UiHint("ActivateTab", segment)
						end
						SetView(v["map"], v["x"], v["y"], v["zoom"])
						break
					end
				end
			end
		else
			for segment in string.gmatch(stage["Tab"], "[^_]+") do
				Tracker:UiHint("ActivateTab", segment)
				SetView(stage["map"], stage["x"], stage["y"], stage["zoom"])
			end
		end
		Tracker:UiHint("ActivateTab", "Full")
	elseif DUNGEONSTAGES[CurrentStage] then
		for segment in string.gmatch(stage["Tab"], "[^_]+") do		       --\
			Tracker:UiHint("ActivateTab", segment)					       -- |  Tabs to Dungeon
		end															       --/
		if Tracker:FindObjectForCode("autotab").CurrentStage == 1 then     -- if half tabbing
			Tracker:UiHint("ActivateTab", "Full Map")				       --    Tab to all floors
			SetView(stage["map"], stage["xh"], stage["yh"], stage["zoom"]) --    zooms and pans to see full map
			Tracker:UiHint("ActivateTab", "Full")				           --    Tabs split map to overworld
		else 														       -- if full tabbing
			Tracker:UiHint("ActivateTab", CurrentFloor)				       --    Tabs to current floor
			SetView(stage["map"], stage["xf"], stage["yf"], stage["zoom"]) --    zooms and pans to see full map
			Tracker:UiHint("ActivateTab", string.upper(stage["map"]))	   --    Tabs split map to Dungeon
		end
	elseif HYRULEFIELDSTAGES[CurrentStage] then
		print("SwitchMap: Hyrule Field, CurrentRoom="..tostring(CurrentRoom))
		for name, v in pairs(HYRULEFIELDROOMS) do
			print("Checking room group '"..tostring(name).."' with rooms: "..table.concat(v["room"], ", "))
			for _, n in ipairs(v["room"]) do
				if n == CurrentRoom then
					print("Matched room group '"..tostring(name).."'")
					for segment in string.gmatch(v["Tab"], "[^_]+") do
						Tracker:UiHint("ActivateTab", segment)
					end
					SetView(v["map"], v["x"], v["y"], v["zoom"])
					break
				end
			end
		end
		Tracker:UiHint("ActivateTab", "Full")
	elseif CurrentStage == "Hyrule Castle Town Interiors (Jovani, Agitha, Shops, etc)" then
		for _, v in pairs(CASTLEINTERIOR) do
			if v["room"] == CurrentRoom then
				for segment in string.gmatch(v["Tab"], "[^_]+") do
					Tracker:UiHint("ActivateTab", segment)
				end
				if v["room"] == 3 or v["room"] == 4 then
					Tracker:UiHint("ActivateTab", CurrentFloor)
					SetView(v["map"] .. string.lower(CurrentFloor), v["x"], v["y"], v["zoom"])
				else
					SetView(v["map"], v["x"], v["y"], v["zoom"])
				end
			end
		end
		Tracker:UiHint("ActivateTab", "Full")
	elseif CurrentStage == "Ordon Interiors" then
		for _, v in pairs(ORDONINTERIOR) do
			if v["room"] == CurrentRoom then
				for segment in string.gmatch(v["Tab"], "[^_]+") do
					Tracker:UiHint("ActivateTab", segment)
				end
				if v["room"] == 2 then
					Tracker:UiHint("ActivateTab", CurrentFloor)
					SetView(v["map"] .. string.lower(CurrentFloor), v["x"], v["y"], v["zoom"])
				else
					SetView(v["map"], v["x"], v["y"], v["zoom"])
				end
			end
		end
		Tracker:UiHint("ActivateTab", "Full")
	elseif CurrentStage == "Kakariko Interiors" then
		for _, v in pairs(KAKARIKOINTERIOR) do
			if v["room"] == CurrentRoom then
				for segment in string.gmatch(v["Tab"], "[^_]+") do
					Tracker:UiHint("ActivateTab", segment)
				end
				if v["room"] == 2 then
					Tracker:UiHint("ActivateTab", CurrentFloor)
					SetView(v["map"] .. string.lower(CurrentFloor), v["x"], v["y"], v["zoom"])
				elseif v["room"] == 4 then
					local tempCurrentFloor = CurrentFloor
					if tempCurrentFloor == "1F" then
						tempCurrentFloor = "B1"
					elseif tempCurrentFloor == "2F" then
						tempCurrentFloor = "1F"
					end
					Tracker:UiHint("ActivateTab", tempCurrentFloor)
					SetView(tempCurrentFloor, v["x"], v["y"], v["zoom"])
				else
					SetView(v["map"], v["x"], v["y"], v["zoom"])
				end
			end
		end
		Tracker:UiHint("ActivateTab", "Full")
	elseif CurrentStage == "Goron Stockcave" then
		for segment in string.gmatch(stage["Tab"], "[^_]+") do
			Tracker:UiHint("ActivateTab", segment)
		end
		print(CurrentFloor)
		if CurrentFloor == "B1" then
			Tracker:UiHint("ActivateTab", "1F")
			SetView("1F", stage["x"], stage["y"], stage["zoom"])
		elseif CurrentFloor == "1F" then
			Tracker:UiHint("ActivateTab", "2F")
			SetView("2F", stage["x"], stage["y"], stage["zoom"])
		elseif CurrentFloor == "2F" then
			Tracker:UiHint("ActivateTab", "3F")
			SetView("3F", stage["x"], stage["y"], stage["zoom"])
		elseif CurrentFloor == "3F" then
			Tracker:UiHint("ActivateTab", "4F")
			SetView("4F", stage["x"], stage["y"], stage["zoom"])
		end
		Tracker:UiHint("ActivateTab", "Full")
	elseif CurrentStage == "Cave of Ordeals" or CurrentStage == "Cave or Ordeals" then
		for segment in string.gmatch(stage["Tab"], "[^_]+") do
			Tracker:UiHint("ActivateTab", segment)
		end
		if CurrentRoom <= 10 then
			Tracker:UiHint("ActivateTab", "B1-B10")
		elseif CurrentRoom <=20 then
			Tracker:UiHint("ActivateTab", "B11-B20")
		elseif CurrentRoom <=30 then
			Tracker:UiHint("ActivateTab", "B21-B30")
		elseif CurrentRoom <=40 then
			Tracker:UiHint("ActivateTab", "B31-B40")
		elseif CurrentRoom <=50 then
			Tracker:UiHint("ActivateTab", "B41-B50")
		end
		Tracker:UiHint("ActivateTab", "B" .. CurrentRoom + 1)
		Tracker:UiHint("ActivateTab", "Full")--
	elseif CurrentStage == "Grotto 1" then
		for _, v in pairs(GROTTOONE) do
			if v["layer"] == CurrentLayer then
				for segment in string.gmatch(v["Tab"], "[^_]+") do
					Tracker:UiHint("ActivateTab", segment)
				end
				SetView(v["map"], v["x"], v["y"], v["zoom"])
			end
		end
		Tracker:UiHint("ActivateTab", "Full")
	elseif CurrentStage == "Grotto 2" then
		for _, v in pairs(GROTTOTWO) do
			if v["layer"] == CurrentLayer then
				for segment in string.gmatch(v["Tab"], "[^_]+") do
					Tracker:UiHint("ActivateTab", segment)
				end
				SetView(v["map"], v["x"], v["y"], v["zoom"])
			end
		end
		Tracker:UiHint("ActivateTab", "Full")
	elseif CurrentStage == "Grotto 3" then
		for _, v in pairs(GROTTOTHREE) do
			if v["layer"] == CurrentLayer then
				for segment in string.gmatch(v["Tab"], "[^_]+") do
					Tracker:UiHint("ActivateTab", segment)
				end
				SetView(v["map"], v["x"], v["y"], v["zoom"])
			end
		end
		Tracker:UiHint("ActivateTab", "Full")
	elseif CurrentStage == "Grotto 4" then
		for _, v in pairs(GROTTOFOUR) do
			if v["layer"] == CurrentLayer then
				for segment in string.gmatch(v["Tab"], "[^_]+") do
					Tracker:UiHint("ActivateTab", segment)
				end
				SetView(v["map"], v["x"], v["y"], v["zoom"])
			end
		end
		Tracker:UiHint("ActivateTab", "Full")
	elseif CurrentStage == "Grotto 5" then
		for _, v in pairs(GROTTOFIVE) do
			if v["layer"] == CurrentLayer then
				for segment in string.gmatch(v["Tab"], "[^_]+") do
					Tracker:UiHint("ActivateTab", segment)
				end
				SetView(v["map"], v["x"], v["y"], v["zoom"])
			end
		end
		Tracker:UiHint("ActivateTab", "Full")
	end
end


Archipelago:AddClearHandler("clear handler", OnClear)
Archipelago:AddItemHandler("item handler", OnItem)
Archipelago:AddLocationHandler("location handler", OnLocation)
Archipelago:AddScoutHandler("scout handler", OnScout)
Archipelago:AddBouncedHandler("bounce handler", OnBounce)
Archipelago:AddSetReplyHandler("notify handler", OnNotify)
Archipelago:AddRetrievedHandler("notify launch handler", OnNotifyLaunch)