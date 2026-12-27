import SwiftUI
import UIKit

enum CodeSprite: String, CaseIterable {
    case lockedGarden1 = "code_locked_garden_1"
    case lockedGarden2 = "code_locked_garden_2"
    case lockedGarden3 = "code_locked_garden_3"
    case lockedGarden4 = "code_locked_garden_4"
    case lockedGarden5 = "code_locked_garden_5"
    case lockedGarden6 = "code_locked_garden_6"
    case lockedGarden7 = "code_locked_garden_7"
    case lockedGarden8 = "code_locked_garden_8"
    case songVineyard1 = "code_song_vineyard_1"
    case songVineyard2 = "code_song_vineyard_2"
    case songVineyard3 = "code_song_vineyard_3"
    case lilyMeadow1 = "code_lily_meadow_1"
    case lilyMeadow2 = "code_lily_meadow_2"
    case lilyMeadow3 = "code_lily_meadow_3"
    case spiceHill1 = "code_spice_hill_1"
    case spiceHill2 = "code_spice_hill_2"
    case spiceTable = "code_spice_table"
    case littleFoxes = "code_little_foxes"
    case doveRock = "code_dove_rock"
    case weddingCarriage = "code_wedding_carriage"
    case shieldTower = "code_shield_tower"
    case nutOrchard = "code_nut_orchard"
    case loveSeal = "code_love_seal"
    case pottersHouse1 = "code_potters_house_1"
    case pottersHouse2 = "code_potters_house_2"
    case pottersHouse3 = "code_potters_house_3"
    case pottersHouse4 = "code_potters_house_4"
    case pottersHouse5 = "code_potters_house_5"
    case pottersHouse6 = "code_potters_house_6"
    case pottersHouse7 = "code_potters_house_7"
    case pottersHouse8 = "code_potters_house_8"
    case pottersHouse9 = "code_potters_house_9"
    case pottersHouse10 = "code_potters_house_10"
    case pottersHouse11 = "code_potters_house_11"
    case pottersHouse12 = "code_potters_house_12"
    case anathothField1 = "code_anathoth_field_1"
    case anathothField2 = "code_anathoth_field_2"
    case anathothField3 = "code_anathoth_field_3"
    case gardenHomes1 = "code_garden_homes_1"
    case gardenHomes2 = "code_garden_homes_2"
    case gardenHomes3 = "code_garden_homes_3"
    case muddyCistern1 = "code_muddy_cistern_1"
    case muddyCistern2 = "code_muddy_cistern_2"
    case livingSpring = "code_living_spring"
    case storkNest = "code_stork_nest"
    case linenBelt = "code_linen_belt"
    case brokenJar = "code_broken_jar"
    case twoFigs = "code_two_figs"
    case balmJars = "code_balm_jars"
    case heartLaw = "code_heart_law"
    case deedJar = "code_deed_jar"
    case winterScroll = "code_winter_scroll"
    case hiddenStones = "code_hidden_stones"
    case sunkScroll = "code_sunk_scroll"
    case mourningWall1 = "code_mourning_wall_1"
    case mourningWall2 = "code_mourning_wall_2"
    case mourningWall3 = "code_mourning_wall_3"
    case mourningWall4 = "code_mourning_wall_4"
    case mourningWall5 = "code_mourning_wall_5"
    case zionRoad1 = "code_zion_road_1"
    case zionRoad2 = "code_zion_road_2"
    case quietHouse1 = "code_quiet_house_1"
    case quietHouse2 = "code_quiet_house_2"
    case sunkGate1 = "code_sunk_gate_1"
    case sunkGate2 = "code_sunk_gate_2"
    case hopeLamps1 = "code_hope_lamps_1"
    case hopeLamps2 = "code_hope_lamps_2"
    case hopeLamps3 = "code_hope_lamps_3"
    case tearBowl = "code_tear_bowl"
    case dimGold = "code_dim_gold"
    case quietHarps = "code_quiet_harps"
    case fallenCrown = "code_fallen_crown"
    case exileCourt1 = "code_exile_court_1"
    case exileCourt2 = "code_exile_court_2"
    case exileCourt3 = "code_exile_court_3"
    case exileCourt4 = "code_exile_court_4"
    case exileCourt5 = "code_exile_court_5"
    case exileCourt6 = "code_exile_court_6"
    case exileCourt7 = "code_exile_court_7"
    case exileCourt8 = "code_exile_court_8"
    case exileCourt9 = "code_exile_court_9"
    case exileCourt10 = "code_exile_court_10"
    case tigrisRiver1 = "code_tigris_river_1"
    case tigrisRiver2 = "code_tigris_river_2"
    case gardenPlate = "code_garden_plate"
    case dreamStatue1 = "code_dream_statue_1"
    case dreamStatue2 = "code_dream_statue_2"
    case fieryFurnace1 = "code_fiery_furnace_1"
    case fieryFurnace2 = "code_fiery_furnace_2"
    case greatTree1 = "code_great_tree_1"
    case greatTree2 = "code_great_tree_2"
    case greatTree3 = "code_great_tree_3"
    case wallWriting = "code_wall_writing"
    case lionsDen1 = "code_lions_den_1"
    case lionsDen2 = "code_lions_den_2"
    case cloudThrone = "code_cloud_throne"
    case ramGoat = "code_ram_goat"
    case threePrayers = "code_three_prayers"
    case twoKings = "code_two_kings"
    case shiningStars = "code_shining_stars"
    case restoredFarm1 = "code_restored_farm_1"
    case restoredFarm2 = "code_restored_farm_2"
    case restoredFarm3 = "code_restored_farm_3"
    case restoredFarm4 = "code_restored_farm_4"
    case restoredFarm5 = "code_restored_farm_5"
    case restoredFarm6 = "code_restored_farm_6"
    case restoredFarm7 = "code_restored_farm_7"
    case restoredFarm8 = "code_restored_farm_8"
    case restoredFarm9 = "code_restored_farm_9"
    case restoredFarm10 = "code_restored_farm_10"
    case hopeValley1 = "code_hope_valley_1"
    case hopeValley2 = "code_hope_valley_2"
    case hopeValley3 = "code_hope_valley_3"
    case hopeDoor1 = "code_hope_door_1"
    case hopeDoor2 = "code_hope_door_2"
    case hopeDoor3 = "code_hope_door_3"
    case silverBarley = "code_silver_barley"
    case halfLoaf = "code_half_loaf"
    case whirlWind = "code_whirl_wind"
    case firstFigs = "code_first_figs"
    case ploughOx = "code_plough_ox"
    case kindCords = "code_kind_cords"
    case morningDew = "code_morning_dew"

    case grass = "code_grass"
    case flowers = "code_flowers"
    case pebbles = "code_pebbles"
    case bush = "code_bush"
    case tree = "code_tree"
    case water = "code_water"
    case field = "code_field"
    case reeds = "code_reeds"
    case animal = "code_animal"
    case tent = "code_tent"
    case campfire = "code_campfire"
    case lamp = "code_lamp"
    case jars = "code_jars"
    case banner = "code_banner"
    case life = "code_genesis_life"
    case mountain = "code_exodus_mountain"
    case tabernacle = "code_leviticus_tabernacle"
    case serpent = "code_numbers_serpent"
    case stone = "code_deuteronomy_stone"
    case altar = "code_joshua_altar"
    case house = "code_judges_house"
    case sheaves = "code_ruth_sheaves"
    case shiloh = "code_1samuel_shiloh"
    case citadel = "code_2samuel_citadel"
    case temple = "code_1kings_temple"
    case gate = "code_nehemiah_gate"

    case wallSegment = "code_wall_segment"
    case softGate = "code_soft_gate"
    case cord = "code_cord"
    case well = "code_well"
    case harp = "code_harp"
    case bird = "code_bird"
    case oasis = "code_oasis"
    case plough = "code_plough"
    case yoke = "code_yoke"
    case ruinedHouse = "code_ruined_house"
    case beehive = "code_beehive"
    case statue = "code_statue"
    case terrace = "code_terrace"
    case garden = "code_garden"
    case distaff = "code_distaff"

    case sheepfold = "code_sheepfold"
    case sycamoreFig = "code_sycamore_fig"
    case plumbLine = "code_plumb_line"
    case fruitBasket = "code_fruit_basket"
    case cliffFortress = "code_cliff_fortress"
    case redRocks = "code_red_rocks"
    case ship = "code_ship"
    case harbourWater = "code_harbour_water"
    case dock = "code_dock"
    case greatFish = "code_great_fish"
    case shadePlant = "code_shade_plant"
    case bethlehemTown1 = "code_bethlehem_town_1"
    case bethlehemTown2 = "code_bethlehem_town_2"
    case bethlehemTown3 = "code_bethlehem_town_3"
    case vine = "code_vine"
    case figTree = "code_fig_tree"
    case riverGate = "code_river_gate"
    case riverChannel = "code_river_channel"

    case watchtower1 = "code_watchtower_1"
    case watchtower = "code_watchtower"
    case tabletStand = "code_tablet_stand"
    case deerHeights = "code_deer_heights"
    case townSquare = "code_town_square"
    case squareHouses = "code_square_houses"
    case singers1 = "code_singers_1"
    case singers2 = "code_singers_2"
    case templeWall1 = "code_temple_wall_1"
    case templeWall2 = "code_temple_wall_2"
    case cutStones = "code_cut_stones"
    case timber = "code_timber"
    case hoist = "code_hoist"
    case lampstand = "code_lampstand"
    case oliveTree = "code_olive_tree"
    case redHorse = "code_red_horse"
    case whiteHorse = "code_white_horse"
    case openCity1 = "code_open_city_1"
    case openCity2 = "code_open_city_2"
    case openCity3 = "code_open_city_3"
    case storehouse1 = "code_storehouse_1"
    case storehouse2 = "code_storehouse_2"
    case storehouse3 = "code_storehouse_3"
    case grainSacks = "code_grain_sacks"
    case refinersFire = "code_refiners_fire"
    case sunrise = "code_sunrise"

    case lake = "code_lake"
    case fishingHut = "code_fishing_hut"
    case fishingBoat = "code_fishing_boat"
    case netRack = "code_net_rack"
    case hillside = "code_hillside"
    case shoreHomes1 = "code_shore_homes_1"
    case shoreHomes2 = "code_shore_homes_2"
    case shoreHomes3 = "code_shore_homes_3"
    case marketStall = "code_market_stall"
    case loavesFish = "code_loaves_fish"
    case mustardTree = "code_mustard_tree"
    case palm = "code_palm"
    case lakeSide = "code_lake_side"
    case lakeHut1 = "code_lake_hut_1"
    case lakeHut2 = "code_lake_hut_2"
    case sailBoat = "code_sail_boat"
    case openRoofHouse = "code_open_roof_house"
    case meadow = "code_meadow"
    case road = "code_road"
    case stable = "code_stable"
    case hillHomes = "code_hill_homes"
    case inn1 = "code_inn_1"
    case inn2 = "code_inn_2"
    case donkey = "code_donkey"
    case table = "code_table"
    case stoneJars = "code_stone_jars"
    case jacobsWell = "code_jacobs_well"
    case canaHouse1 = "code_cana_house_1"
    case canaHouse2 = "code_cana_house_2"
    case canaHouse3 = "code_cana_house_3"
    case vineyard1 = "code_vineyard_1"
    case vineyard2 = "code_vineyard_2"
    case gardenTomb1 = "code_garden_tomb_1"
    case gardenTomb2 = "code_garden_tomb_2"
    case upperRoom1 = "code_upper_room_1"
    case upperRoom2 = "code_upper_room_2"
    case upperRoom3 = "code_upper_room_3"
    case upperRoom4 = "code_upper_room_4"
    case paulShip = "code_paul_ship"
    case shipwreck = "code_shipwreck"
    case scrollDesk = "code_scroll_desk"

    case roadSide = "code_road_side"
    case romeTown1 = "code_rome_town_1"
    case romeTown2 = "code_rome_town_2"
    case romeTown3 = "code_rome_town_3"
    case romeTown4 = "code_rome_town_4"
    case letterPost = "code_letter_post"
    case graftedOlive = "code_grafted_olive"
    case romanArch = "code_roman_arch"
    case cypress = "code_cypress"
    case pottersWheel = "code_potters_wheel"
    case tentShop = "code_tent_shop"
    case clothRack = "code_cloth_rack"
    case gatheringHouse1 = "code_gathering_house_1"
    case gatheringHouse2 = "code_gathering_house_2"
    case gatheringHouse3 = "code_gathering_house_3"
    case breadOven = "code_bread_oven"
    case wreathStand = "code_wreath_stand"
    case stoa = "code_stoa"
    case breadCup = "code_bread_cup"
    case gong = "code_gong"
    case lighthouse1 = "code_lighthouse_1"
    case lighthouse2 = "code_lighthouse_2"
    case lighthouse3 = "code_lighthouse_3"
    case treasureJars1 = "code_treasure_jars_1"
    case treasureJars2 = "code_treasure_jars_2"
    case bronzeMirror = "code_bronze_mirror"
    case giftChest = "code_gift_chest"
    case harbourCrane = "code_harbour_crane"
    case amphoraRack = "code_amphora_rack"
    case wallBasket = "code_wall_basket"
    case thornBush = "code_thorn_bush"
    case gardenBeds = "code_garden_beds"
    case gardenHouse1 = "code_garden_house_1"
    case gardenHouse2 = "code_garden_house_2"
    case gardenHouse3 = "code_garden_house_3"
    case sapling = "code_sapling"
    case pomegranateTree = "code_pomegranate_tree"
    case citronTree = "code_citron_tree"
    case apricotTree = "code_apricot_tree"
    case almondTree = "code_almond_tree"
    case melonPatch = "code_melon_patch"
    case gardenGate = "code_garden_gate"
    case armouryHome1 = "code_armoury_home_1"
    case armouryHome2 = "code_armoury_home_2"
    case armouryHome3 = "code_armoury_home_3"
    case armourStand = "code_armour_stand"
    case armourBelt = "code_armour_belt"
    case armourBreastplate = "code_armour_breastplate"
    case armourShoes = "code_armour_shoes"
    case armourShield = "code_armour_shield"
    case armourHelmet = "code_armour_helmet"
    case armourSword = "code_armour_sword"
    case cornerstone = "code_cornerstone"
    case armourBench = "code_armour_bench"

    case riverBend = "code_river_bend"
    case lydiaHouse1 = "code_lydia_house_1"
    case lydiaHouse2 = "code_lydia_house_2"
    case lydiaHouse3 = "code_lydia_house_3"
    case prison1 = "code_prison_1"
    case prison2 = "code_prison_2"
    case prayerSpot = "code_prayer_spot"
    case dyeVats = "code_dye_vats"
    case purpleCloth = "code_purple_cloth"
    case footBridge = "code_foot_bridge"
    case willowTree = "code_willow_tree"
    case hilltown1 = "code_hilltown_1"
    case hilltown2 = "code_hilltown_2"
    case hilltown3 = "code_hilltown_3"
    case rootedTree1 = "code_rooted_tree_1"
    case rootedTree2 = "code_rooted_tree_2"
    case robeLine = "code_robe_line"
    case woolBaskets = "code_wool_baskets"
    case saltTable = "code_salt_table"
    case terraceGarden = "code_terrace_garden"
    case lampStreet = "code_lamp_street"
    case streetHomes1 = "code_street_homes_1"
    case streetHomes2 = "code_street_homes_2"
    case streetHomes3 = "code_street_homes_3"
    case streetLamp1 = "code_street_lamp_1"
    case streetLamp2 = "code_street_lamp_2"
    case trumpetStand = "code_trumpet_stand"
    case cradle = "code_cradle"
    case travelPack = "code_travel_pack"
    case fountain = "code_fountain"
    case workshop1 = "code_workshop_1"
    case workshop2 = "code_workshop_2"
    case workshop3 = "code_workshop_3"
    case carpenterBench = "code_carpenter_bench"
    case toolRack = "code_tool_rack"
    case sawHorse = "code_saw_horse"
    case grindstone = "code_grindstone"
    case forge = "code_forge"
    case loom = "code_loom"
    case lumberRack = "code_lumber_rack"
    case handCart = "code_hand_cart"
    case teacherHouse1 = "code_teacher_house_1"
    case teacherHouse2 = "code_teacher_house_2"
    case teacherHouse3 = "code_teacher_house_3"
    case scrollTable = "code_scroll_table"
    case scrollShelf = "code_scroll_shelf"
    case readingBench = "code_reading_bench"
    case prayerMats = "code_prayer_mats"
    case truthPillar = "code_truth_pillar"
    case threshingOx = "code_threshing_ox"
    case scrollChest = "code_scroll_chest"

    case scrollRoom1 = "code_scroll_room_1"
    case scrollRoom2 = "code_scroll_room_2"
    case scrollRoom3 = "code_scroll_room_3"
    case tileFloor = "code_tile_floor"
    case cloakPeg = "code_cloak_peg"
    case uprightScroll = "code_upright_scroll"
    case vesselShelf = "code_vessel_shelf"
    case scrollJars = "code_scroll_jars"
    case bookTable = "code_book_table"
    case brazier = "code_brazier"
    case creteVillage1 = "code_crete_village_1"
    case creteVillage2 = "code_crete_village_2"
    case creteVillage3 = "code_crete_village_3"
    case creteBay = "code_crete_bay"
    case stonePier = "code_stone_pier"
    case elderChairs = "code_elder_chairs"
    case olivePress = "code_olive_press"
    case creteJars = "code_crete_jars"
    case goat = "code_goat"
    case washPool = "code_wash_pool"
    case welcomeHouse = "code_welcome_house"
    case welcomePath = "code_welcome_path"
    case guestBed = "code_guest_bed"
    case footWash = "code_foot_wash"
    case welcomeTable = "code_welcome_table"
    case sealedLetter = "code_sealed_letter"
    case brotherBench = "code_brother_bench"
    case faithHall1 = "code_faith_hall_1"
    case faithHall2 = "code_faith_hall_2"
    case faithHall3 = "code_faith_hall_3"
    case faithHall4 = "code_faith_hall_4"
    case mosaicCourt = "code_mosaic_court"
    case anchorStand = "code_anchor_stand"
    case arkBanner = "code_ark_banner"
    case starBanner = "code_star_banner"
    case seaBanner = "code_sea_banner"
    case wallBanner = "code_wall_banner"
    case crownStand = "code_crown_stand"
    case restSeat = "code_rest_seat"
    case milkTable = "code_milk_table"
    case titheBaskets = "code_tithe_baskets"
    case incenseAltar = "code_incense_altar"
    case openCurtain = "code_open_curtain"
    case finishLine = "code_finish_line"
    case wellHouse1 = "code_well_house_1"
    case wellHouse2 = "code_well_house_2"
    case wellHouse3 = "code_well_house_3"
    case gardenChannels = "code_garden_channels"
    case herbBeds1 = "code_herb_beds_1"
    case herbBeds2 = "code_herb_beds_2"
    case careBaskets = "code_care_baskets"
    case shipRudder = "code_ship_rudder"
    case rainCistern = "code_rain_cistern"
    case gardenArbor = "code_garden_arbor"

    case livingHouse1 = "code_living_house_1"
    case livingHouse2 = "code_living_house_2"
    case livingHouse3 = "code_living_house_3"
    case livingHouse4 = "code_living_house_4"
    case stoneYard = "code_stone_yard"
    case goldFire = "code_gold_fire"
    case stoneLift = "code_stone_lift"
    case arkModel = "code_ark_model"
    case flock = "code_flock"
    case lionRock = "code_lion_rock"
    case lampHill1 = "code_lamp_hill_1"
    case lampHill2 = "code_lamp_hill_2"
    case lampHill3 = "code_lamp_hill_3"
    case nightPath = "code_night_path"
    case pathLamp = "code_path_lamp"
    case virtueSteps = "code_virtue_steps"
    case brightMountain = "code_bright_mountain"
    case morningStar = "code_morning_star"
    case drySpring = "code_dry_spring"
    case signpost = "code_signpost"
    case sundial = "code_sundial"
    case newEarth = "code_new_earth"
    case brightHouse1 = "code_bright_house_1"
    case brightHouse2 = "code_bright_house_2"
    case brightHouse3 = "code_bright_house_3"
    case brightHouse4 = "code_bright_house_4"
    case brightHouse5 = "code_bright_house_5"
    case glowGround = "code_glow_ground"
    case lanternArch = "code_lantern_arch"
    case oilStand = "code_oil_stand"
    case childSwing = "code_child_swing"
    case heartGarden = "code_heart_garden"
    case threeWitnesses = "code_three_witnesses"
    case ladyCottage = "code_lady_cottage"
    case flowerLawn = "code_flower_lawn"
    case roseArch = "code_rose_arch"
    case toyYard = "code_toy_yard"
    case inkTable = "code_ink_table"
    case faceChairs = "code_face_chairs"
    case doveCote = "code_dove_cote"
    case watchGate = "code_watch_gate"
    case flowerBarrow = "code_flower_barrow"
    case guestHouse = "code_guest_house"
    case guestRoad = "code_guest_road"
    case packCamel = "code_pack_camel"
    case stewPot = "code_stew_pot"
    case bunkBeds = "code_bunk_beds"
    case sendTable = "code_send_table"
    case milestone = "code_milestone"
    case staffRack = "code_staff_rack"
    case hitchTrough = "code_hitch_trough"

    case eden1 = "code_eden_1"
    case eden2 = "code_eden_2"
    case eden3 = "code_eden_3"
    case eden4 = "code_eden_4"
    case eden5 = "code_eden_5"
    case eden6 = "code_eden_6"
    case edenLawn = "code_eden_lawn"
    case edenStream = "code_eden_stream"
    case fourRivers = "code_four_rivers"
    case youngTree = "code_young_tree"
    case knowledgeTree = "code_knowledge_tree"
    case bedBuds = "code_bed_buds"
    case bedRose = "code_bed_rose"
    case bedGold = "code_bed_gold"
    case bedPurple = "code_bed_purple"
    case edenDoves = "code_eden_doves"
    case edenDucks = "code_eden_ducks"
    case edenDeer = "code_eden_deer"
    case gentleLion = "code_gentle_lion"
    case edenButterflies = "code_eden_butterflies"
    case edenElephant = "code_eden_elephant"
    case edenGiraffe = "code_eden_giraffe"
    case keepersTower = "code_keepers_tower"
    case wildWaves = "code_wild_waves"
    case wanderStars = "code_wander_stars"
    case dryCloud = "code_dry_cloud"
    case bareTrees = "code_bare_trees"
    case fireRescue = "code_fire_rescue"
    case gloryDoor = "code_glory_door"
    case faithShields = "code_faith_shields"
    case watchBell = "code_watch_bell"
    case holyCity1 = "code_holy_city_1"
    case holyCity2 = "code_holy_city_2"
    case holyCity3 = "code_holy_city_3"
    case holyCity4 = "code_holy_city_4"
    case holyCity5 = "code_holy_city_5"
    case holyCity6 = "code_holy_city_6"
    case holyCity7 = "code_holy_city_7"
    case holyCity8 = "code_holy_city_8"
    case holyCity9 = "code_holy_city_9"
    case holyCity10 = "code_holy_city_10"
    case patmosSea = "code_patmos_sea"
    case patmos = "code_patmos"
    case sevenLamps1 = "code_seven_lamps_1"
    case sevenLamps2 = "code_seven_lamps_2"
    case lifeTree = "code_life_tree"
    case goldStreet = "code_gold_street"
    case riverOfLife = "code_river_of_life"

    case sinai1 = "code_sinai_1"
    case sinai2 = "code_sinai_2"
    case sinai3 = "code_sinai_3"
    case sinai4 = "code_sinai_4"
    case sinai5 = "code_sinai_5"
    case sinai6 = "code_sinai_6"
    case sinai7 = "code_sinai_7"
    case sinai8 = "code_sinai_8"
    case sinai9 = "code_sinai_9"
    case sinai10 = "code_sinai_10"
    case redSea1 = "code_red_sea_1"
    case redSea2 = "code_red_sea_2"
    case desertTrail = "code_desert_trail"
    case reedBasket = "code_reed_basket"
    case burningBush = "code_burning_bush"
    case passoverLamb = "code_passover_lamb"
    case cloudPillar = "code_cloud_pillar"
    case elimPalms = "code_elim_palms"
    case mannaGround = "code_manna_ground"
    case waterRock = "code_water_rock"
    case tentTan = "code_tent_tan"
    case tentLinen = "code_tent_linen"
    case tentDark = "code_tent_dark"
    case meetingTent = "code_meeting_tent"
    case lawTablets1 = "code_law_tablets_1"
    case brokenTablets = "code_broken_tablets"
    case lawTablets2 = "code_law_tablets_2"
    case twelvePillars = "code_twelve_pillars"
    case goldGifts1 = "code_gold_gifts_1"
    case goldGifts2 = "code_gold_gifts_2"
    case acaciaYoung = "code_acacia_young"
    case acaciaTree = "code_acacia_tree"
    case tabernacle1 = "code_tabernacle_1"
    case tabernacle2 = "code_tabernacle_2"
    case tabernacle3 = "code_tabernacle_3"
    case tabernacle4 = "code_tabernacle_4"
    case tabernacle5 = "code_tabernacle_5"
    case tabernacle6 = "code_tabernacle_6"
    case tabernacle7 = "code_tabernacle_7"
    case tabernacle8 = "code_tabernacle_8"
    case courtFloor = "code_court_floor"
    case courtWallU = "code_court_wall_u"
    case courtWallV = "code_court_wall_v"
    case courtGate = "code_court_gate"
    case bronzeAltar1 = "code_bronze_altar_1"
    case bronzeAltar2 = "code_bronze_altar_2"
    case bronzeBasin1 = "code_bronze_basin_1"
    case bronzeBasin2 = "code_bronze_basin_2"
    case grainOffering = "code_grain_offering"
    case firstSheaf = "code_first_sheaf"
    case ruthFarm1 = "code_ruth_farm_1"
    case ruthFarm2 = "code_ruth_farm_2"
    case ruthFarm3 = "code_ruth_farm_3"
    case ruthFarm4 = "code_ruth_farm_4"
    case bethlehemGate1 = "code_bethlehem_gate_1"
    case bethlehemGate2 = "code_bethlehem_gate_2"
    case farmLane = "code_farm_lane"
    case grainShoots = "code_grain_shoots"
    case grainGreen = "code_grain_green"
    case grainRipe = "code_grain_ripe"
    case grainCut = "code_grain_cut"
    case threshFloor = "code_thresh_floor"
    case barleyShawl = "code_barley_shawl"
    case jobHouse1 = "code_job_house_1"
    case jobHouse2 = "code_job_house_2"
    case jobHouse3 = "code_job_house_3"
    case jobHouse4 = "code_job_house_4"
    case jobHouse5 = "code_job_house_5"
    case jobHouse6 = "code_job_house_6"
    case jobHouse7 = "code_job_house_7"
    case jobHouse8 = "code_job_house_8"
    case jobHouse9 = "code_job_house_9"
    case jobHouse10 = "code_job_house_10"
    case ashHeap1 = "code_ash_heap_1"
    case ashHeap2 = "code_ash_heap_2"
    case ashHeap3 = "code_ash_heap_3"
    case ashHeap4 = "code_ash_heap_4"
    case hopeStump1 = "code_hope_stump_1"
    case hopeStump2 = "code_hope_stump_2"
    case bareField = "code_bare_field"
    case jobFold1 = "code_job_fold_1"
    case jobFold2 = "code_job_fold_2"
    case jobFold3 = "code_job_fold_3"
    case carvedRock = "code_carved_rock"
    case oxPair = "code_ox_pair"
    case dryStream = "code_dry_stream"
    case smallStream = "code_small_stream"
    case fullStream = "code_full_stream"
    case joelFarm1 = "code_joel_farm_1"
    case joelFarm2 = "code_joel_farm_2"
    case joelFarm3 = "code_joel_farm_3"
    case locustSwarm = "code_locust_swarm"
    case rainCloud = "code_rain_cloud"
    case wineVats = "code_wine_vats"
    case bareFig = "code_bare_fig"
    case barePosts = "code_bare_posts"

    case songHill1 = "code_song_hill_1"
    case songHill2 = "code_song_hill_2"
    case songHill3 = "code_song_hill_3"
    case songHill4 = "code_song_hill_4"
    case songHill5 = "code_song_hill_5"
    case songHill6 = "code_song_hill_6"
    case songHill7 = "code_song_hill_7"
    case songHill8 = "code_song_hill_8"
    case songHill9 = "code_song_hill_9"
    case songHill10 = "code_song_hill_10"
    case songBed = "code_song_bed"
    case songStream = "code_song_stream"
    case songShoots = "code_song_shoots"
    case songBuds = "code_song_buds"
    case songRed = "code_song_red"
    case songGold = "code_song_gold"
    case songPurple = "code_song_purple"
    case songWhite = "code_song_white"
    case songMixed = "code_song_mixed"
    case smallHarp = "code_small_harp"
    case cedarYoung = "code_cedar_young"
    case cedarTall = "code_cedar_tall"

    case lordsHill1 = "code_lords_hill_1"
    case lordsHill2 = "code_lords_hill_2"
    case lordsHill3 = "code_lords_hill_3"
    case lordsHill4 = "code_lords_hill_4"
    case lordsHill5 = "code_lords_hill_5"
    case lordsHill6 = "code_lords_hill_6"
    case lordsHill7 = "code_lords_hill_7"
    case lordsHill8 = "code_lords_hill_8"
    case lordsHill9 = "code_lords_hill_9"
    case lordsHill10 = "code_lords_hill_10"
    case lordsHill11 = "code_lords_hill_11"
    case lordsHill12 = "code_lords_hill_12"
    case highway1 = "code_highway_1"
    case highway2 = "code_highway_2"
    case highway3 = "code_highway_3"
    case plainStump = "code_plain_stump"
    case wolfLamb = "code_wolf_lamb"

    case riverTemple1 = "code_river_temple_1"
    case riverTemple2 = "code_river_temple_2"
    case riverTemple3 = "code_river_temple_3"
    case riverTemple4 = "code_river_temple_4"
    case riverTemple5 = "code_river_temple_5"
    case riverTemple6 = "code_river_temple_6"
    case riverTemple7 = "code_river_temple_7"
    case riverTemple8 = "code_river_temple_8"
    case riverTemple9 = "code_river_temple_9"
    case riverTemple10 = "code_river_temple_10"
    case riverTemple11 = "code_river_temple_11"
    case templeRiver1 = "code_temple_river_1"
    case templeRiver2 = "code_temple_river_2"
    case templeRiver3 = "code_temple_river_3"
    case boneValley1 = "code_bone_valley_1"
    case boneValley2 = "code_bone_valley_2"

    case waterTree = "code_water_tree"
    case psalmSpring = "code_psalm_spring"

    case tribeCamp1 = "code_tribe_camp_1"
    case tribeCamp2 = "code_tribe_camp_2"
    case tribeCamp3 = "code_tribe_camp_3"
    case tribeCamp4 = "code_tribe_camp_4"
    case tribeCamp5 = "code_tribe_camp_5"
    case tribeCamp6 = "code_tribe_camp_6"
    case tribeCamp7 = "code_tribe_camp_7"
    case tribeCamp8 = "code_tribe_camp_8"
    case tribeCamp9 = "code_tribe_camp_9"
    case tribeCamp10 = "code_tribe_camp_10"
    case snakePole1 = "code_snake_pole_1"
    case snakePole2 = "code_snake_pole_2"
    case spyGrapes = "code_spy_grapes"
    case buddingStaff = "code_budding_staff"
    case silverTrumpets = "code_silver_trumpets"
    case quailFlock = "code_quail_flock"

    case nebo1 = "code_nebo_1"
    case nebo2 = "code_nebo_2"
    case nebo3 = "code_nebo_3"
    case nebo4 = "code_nebo_4"
    case nebo5 = "code_nebo_5"
    case nebo6 = "code_nebo_6"
    case nebo7 = "code_nebo_7"
    case nebo8 = "code_nebo_8"
    case nebo9 = "code_nebo_9"
    case nebo10 = "code_nebo_10"
    case jordanLow = "code_jordan_low"
    case jordanFull = "code_jordan_full"
    case lawStones1 = "code_law_stones_1"
    case lawStones2 = "code_law_stones_2"

    case jericho1 = "code_jericho_1"
    case jericho2 = "code_jericho_2"
    case jericho3 = "code_jericho_3"
    case jericho4 = "code_jericho_4"
    case jericho5 = "code_jericho_5"
    case jericho6 = "code_jericho_6"
    case jericho7 = "code_jericho_7"
    case jericho8 = "code_jericho_8"
    case jericho9 = "code_jericho_9"
    case jordanPath = "code_jordan_path"
    case twelveStones = "code_twelve_stones"
    case twelveStonesGreen = "code_twelve_stones_green"
    case hornRow = "code_horn_row"
    case tribeFields1 = "code_tribe_fields_1"
    case tribeFields2 = "code_tribe_fields_2"
    case tribeFields3 = "code_tribe_fields_3"
    case covenantOak = "code_covenant_oak"

    case judgesHill1 = "code_judges_hill_1"
    case judgesHill2 = "code_judges_hill_2"
    case judgesHill3 = "code_judges_hill_3"
    case judgesHill4 = "code_judges_hill_4"
    case judgesHill5 = "code_judges_hill_5"
    case judgesHill6 = "code_judges_hill_6"
    case judgesHill7 = "code_judges_hill_7"
    case judgesHill8 = "code_judges_hill_8"
    case winepress1 = "code_winepress_1"
    case winepress2 = "code_winepress_2"
    case fleeceFloor1 = "code_fleece_floor_1"
    case fleeceFloor2 = "code_fleece_floor_2"
    case torchJars = "code_torch_jars"
    case honeyRock = "code_honey_rock"
    case twoPillars = "code_two_pillars"

    case shiloh1 = "code_shiloh_1"
    case shiloh2 = "code_shiloh_2"
    case shiloh3 = "code_shiloh_3"
    case shiloh4 = "code_shiloh_4"
    case shiloh5 = "code_shiloh_5"
    case shiloh6 = "code_shiloh_6"
    case shiloh7 = "code_shiloh_7"
    case shiloh8 = "code_shiloh_8"
    case shiloh9 = "code_shiloh_9"
    case elahBrook1 = "code_elah_brook_1"
    case elahBrook2 = "code_elah_brook_2"
    case arkCart = "code_ark_cart"
    case ebenezer = "code_ebenezer"
    case slingStand = "code_sling_stand"
    case giantArmour = "code_giant_armour"

    case davidCity1 = "code_david_city_1"
    case davidCity2 = "code_david_city_2"
    case davidCity3 = "code_david_city_3"
    case davidCity4 = "code_david_city_4"
    case davidCity5 = "code_david_city_5"
    case davidCity6 = "code_david_city_6"
    case davidCity7 = "code_david_city_7"
    case davidCity8 = "code_david_city_8"
    case davidCity9 = "code_david_city_9"
    case davidCity10 = "code_david_city_10"
    case gateRoad = "code_gate_road"
    case araunahFloor1 = "code_araunah_floor_1"
    case araunahFloor2 = "code_araunah_floor_2"
    case goldShields = "code_gold_shields"
    case kingsTable = "code_kings_table"

    case solTemple1 = "code_sol_temple_1"
    case solTemple2 = "code_sol_temple_2"
    case solTemple3 = "code_sol_temple_3"
    case solTemple4 = "code_sol_temple_4"
    case solTemple5 = "code_sol_temple_5"
    case solTemple6 = "code_sol_temple_6"
    case solTemple7 = "code_sol_temple_7"
    case solTemple8 = "code_sol_temple_8"
    case solTemple9 = "code_sol_temple_9"
    case cedarLogs = "code_cedar_logs"
    case cedarPalace1 = "code_cedar_palace_1"
    case cedarPalace2 = "code_cedar_palace_2"
    case cedarPalace3 = "code_cedar_palace_3"
    case ivoryThrone = "code_ivory_throne"
    case carmel1 = "code_carmel_1"
    case carmel2 = "code_carmel_2"
    case carmel3 = "code_carmel_3"
    case ravenBrook = "code_raven_brook"

    case shunemHouse1 = "code_shunem_house_1"
    case shunemHouse2 = "code_shunem_house_2"
    case shunemHouse3 = "code_shunem_house_3"
    case shunemHouse4 = "code_shunem_house_4"
    case shunemHouse5 = "code_shunem_house_5"
    case shunemHouse6 = "code_shunem_house_6"
    case shunemHouse7 = "code_shunem_house_7"
    case shunemHouse8 = "code_shunem_house_8"
    case shunemHouse9 = "code_shunem_house_9"
    case shunemHouse10 = "code_shunem_house_10"
    case kingsRoad1 = "code_kings_road_1"
    case kingsRoad2 = "code_kings_road_2"
    case kingsRoad3 = "code_kings_road_3"
    case kingsGate1 = "code_kings_gate_1"
    case kingsGate2 = "code_kings_gate_2"
    case kingsGate3 = "code_kings_gate_3"
    case fireChariot = "code_fire_chariot"
    case oilJars = "code_oil_jars"
    case naamanRiver1 = "code_naaman_river_1"
    case naamanRiver2 = "code_naaman_river_2"
    case shadowSteps = "code_shadow_steps"
    case repairChest = "code_repair_chest"

    case recordHouse1 = "code_record_house_1"
    case recordHouse2 = "code_record_house_2"
    case recordHouse3 = "code_record_house_3"
    case recordHouse4 = "code_record_house_4"
    case recordHouse5 = "code_record_house_5"
    case recordHouse6 = "code_record_house_6"
    case recordHouse7 = "code_record_house_7"
    case recordHouse8 = "code_record_house_8"
    case recordHouse9 = "code_record_house_9"
    case recordHouse10 = "code_record_house_10"
    case lineBanners1 = "code_line_banners_1"
    case lineBanners2 = "code_line_banners_2"
    case arkTent1 = "code_ark_tent_1"
    case arkTent2 = "code_ark_tent_2"
    case singersStand1 = "code_singers_stand_1"
    case singersStand2 = "code_singers_stand_2"
    case templeStores1 = "code_temple_stores_1"
    case templeStores2 = "code_temple_stores_2"
    case templeStores3 = "code_temple_stores_3"

    case templeCourt1 = "code_temple_court_1"
    case templeCourt2 = "code_temple_court_2"
    case templeCourt3 = "code_temple_court_3"
    case templeCourt4 = "code_temple_court_4"
    case templeCourt5 = "code_temple_court_5"
    case templeCourt6 = "code_temple_court_6"
    case templeCourt7 = "code_temple_court_7"
    case templeCourt8 = "code_temple_court_8"
    case templeCourt9 = "code_temple_court_9"
    case templeCourt10 = "code_temple_court_10"
    case bronzePlatform = "code_bronze_platform"
    case gatherSquare = "code_gather_square"
    case farmTower1 = "code_farm_tower_1"
    case farmTower2 = "code_farm_tower_2"
    case titheHeaps = "code_tithe_heaps"

    case secondTemple1 = "code_second_temple_1"
    case secondTemple2 = "code_second_temple_2"
    case secondTemple3 = "code_second_temple_3"
    case secondTemple4 = "code_second_temple_4"
    case secondTemple5 = "code_second_temple_5"
    case secondTemple6 = "code_second_temple_6"
    case secondTemple7 = "code_second_temple_7"
    case secondTemple8 = "code_second_temple_8"
    case secondTemple9 = "code_second_temple_9"
    case homeRoad1 = "code_home_road_1"
    case homeRoad2 = "code_home_road_2"
    case returnHomes1 = "code_return_homes_1"
    case returnHomes2 = "code_return_homes_2"
    case returnHomes3 = "code_return_homes_3"
    case cyrusRecord = "code_cyrus_record"
    case vesselChest = "code_vessel_chest"
    case cedarRaft = "code_cedar_raft"
    case idleTools = "code_idle_tools"
    case rainShelter = "code_rain_shelter"

    case cityWall1 = "code_city_wall_1"
    case cityWall2 = "code_city_wall_2"
    case cityWall3 = "code_city_wall_3"
    case cityWall4 = "code_city_wall_4"
    case cityWall5 = "code_city_wall_5"
    case cityWall6 = "code_city_wall_6"
    case cityWall7 = "code_city_wall_7"
    case cityWall8 = "code_city_wall_8"
    case cityWall9 = "code_city_wall_9"
    case cityWall10 = "code_city_wall_10"
    case kingsCup = "code_kings_cup"
    case buildersPost = "code_builders_post"
    case readPlatform1 = "code_read_platform_1"
    case readPlatform2 = "code_read_platform_2"
    case leafyBooths = "code_leafy_booths"
    case storeRooms1 = "code_store_rooms_1"
    case storeRooms2 = "code_store_rooms_2"
    case shelahPool = "code_shelah_pool"

    case susaPalace1 = "code_susa_palace_1"
    case susaPalace2 = "code_susa_palace_2"
    case susaPalace3 = "code_susa_palace_3"
    case susaPalace4 = "code_susa_palace_4"
    case susaPalace5 = "code_susa_palace_5"
    case susaPalace6 = "code_susa_palace_6"
    case susaPalace7 = "code_susa_palace_7"
    case susaPalace8 = "code_susa_palace_8"
    case susaPalace9 = "code_susa_palace_9"
    case susaPalace10 = "code_susa_palace_10"
    case royalGarden1 = "code_royal_garden_1"
    case royalGarden2 = "code_royal_garden_2"
    case royalGarden3 = "code_royal_garden_3"
    case gardenCourt1 = "code_garden_court_1"
    case gardenCourt2 = "code_garden_court_2"
    case susaGate1 = "code_susa_gate_1"
    case susaGate2 = "code_susa_gate_2"
    case lotsCup = "code_lots_cup"
    case goldSceptre = "code_gold_sceptre"
    case kingsSteed = "code_kings_steed"
    case queensBanquet = "code_queens_banquet"
    case royalPost = "code_royal_post"
    case purimGifts1 = "code_purim_gifts_1"
    case purimGifts2 = "code_purim_gifts_2"

    case wisdomHouse1 = "code_wisdom_house_1"
    case wisdomHouse2 = "code_wisdom_house_2"
    case wisdomHouse3 = "code_wisdom_house_3"
    case wisdomHouse4 = "code_wisdom_house_4"
    case wisdomHouse5 = "code_wisdom_house_5"
    case wisdomHouse6 = "code_wisdom_house_6"
    case wisdomHouse7 = "code_wisdom_house_7"
    case wisdomHouse8 = "code_wisdom_house_8"
    case wisdomHouse9 = "code_wisdom_house_9"
    case wisdomHouse10 = "code_wisdom_house_10"
    case wisdomGate1 = "code_wisdom_gate_1"
    case wisdomGate2 = "code_wisdom_gate_2"
    case brightPath1 = "code_bright_path_1"
    case brightPath2 = "code_bright_path_2"
    case brightPath3 = "code_bright_path_3"
    case antHill1 = "code_ant_hill_1"
    case antHill2 = "code_ant_hill_2"
    case antHill3 = "code_ant_hill_3"
    case fairScales = "code_fair_scales"
    case strongTower1 = "code_strong_tower_1"
    case strongTower2 = "code_strong_tower_2"
    case goldApples = "code_gold_apples"
    case smallWise = "code_small_wise"
    case nobleTable = "code_noble_table"

    case sundialGarden1 = "code_sundial_garden_1"
    case sundialGarden2 = "code_sundial_garden_2"
    case sundialGarden3 = "code_sundial_garden_3"
    case sundialGarden4 = "code_sundial_garden_4"
    case sundialGarden5 = "code_sundial_garden_5"
    case sundialGarden6 = "code_sundial_garden_6"
    case sundialGarden7 = "code_sundial_garden_7"
    case sundialGarden8 = "code_sundial_garden_8"
    case sundialGarden9 = "code_sundial_garden_9"
    case sundialGarden10 = "code_sundial_garden_10"
    case sundialGarden11 = "code_sundial_garden_11"
    case sundialGarden12 = "code_sundial_garden_12"
    case windVane = "code_wind_vane"
    case seaStreams1 = "code_sea_streams_1"
    case seaStreams2 = "code_sea_streams_2"
    case longPool = "code_long_pool"
    case gatherStones1 = "code_gather_stones_1"
    case gatherStones2 = "code_gather_stones_2"
    case threeCord = "code_three_cord"
    case quietBench = "code_quiet_bench"
    case breadWaters = "code_bread_waters"
    case wheelWell = "code_wheel_well"

    enum Tag: String { case soft, hard }

    var tag: Tag {
        switch self {
        case .songVineyard1, .songVineyard2, .songVineyard3, .lilyMeadow1,
             .lilyMeadow2, .lilyMeadow3, .spiceHill1, .spiceHill2,
             .spiceTable, .littleFoxes, .doveRock, .weddingCarriage,
             .shieldTower, .nutOrchard, .loveSeal, .anathothField1,
             .anathothField2, .anathothField3, .gardenHomes1, .gardenHomes2,
             .gardenHomes3, .muddyCistern1, .muddyCistern2, .livingSpring,
             .storkNest, .linenBelt, .brokenJar, .twoFigs,
             .balmJars, .heartLaw, .deedJar, .winterScroll,
             .hiddenStones, .sunkScroll, .zionRoad1, .zionRoad2,
             .quietHouse1, .quietHouse2, .sunkGate1, .sunkGate2,
             .hopeLamps1, .hopeLamps2, .hopeLamps3, .tearBowl,
             .dimGold, .quietHarps, .fallenCrown, .tigrisRiver1,
             .tigrisRiver2, .gardenPlate, .dreamStatue1, .dreamStatue2,
             .fieryFurnace1, .fieryFurnace2, .greatTree1, .greatTree2,
             .greatTree3, .wallWriting, .lionsDen1, .lionsDen2,
             .cloudThrone, .ramGoat, .threePrayers, .twoKings,
             .shiningStars, .hopeValley1, .hopeValley2, .hopeValley3,
             .hopeDoor1, .hopeDoor2, .hopeDoor3, .silverBarley,
             .halfLoaf, .whirlWind, .firstFigs, .ploughOx,
             .kindCords, .morningDew:
            return .soft
        case .gateRoad, .araunahFloor1, .araunahFloor2, .goldShields,
             .kingsTable:
            return .soft
        case .cedarLogs, .cedarPalace1, .cedarPalace2, .cedarPalace3,
             .ivoryThrone, .carmel1, .carmel2, .carmel3,
             .ravenBrook:
            return .soft
        case .kingsRoad1, .kingsRoad2, .kingsRoad3, .kingsGate1,
             .kingsGate2, .kingsGate3, .fireChariot, .oilJars,
             .naamanRiver1, .naamanRiver2, .shadowSteps, .repairChest:
            return .soft
        case .lineBanners1, .lineBanners2, .arkTent1, .arkTent2,
             .singersStand1, .singersStand2, .templeStores1, .templeStores2,
             .templeStores3:
            return .soft
        case .bronzePlatform, .gatherSquare, .farmTower1, .farmTower2,
             .titheHeaps:
            return .soft
        case .homeRoad1, .homeRoad2, .returnHomes1, .returnHomes2, .returnHomes3,
             .cyrusRecord, .vesselChest, .cedarRaft, .idleTools, .rainShelter:
            return .soft
        case .kingsCup, .buildersPost, .readPlatform1, .readPlatform2,
             .leafyBooths, .storeRooms1, .storeRooms2, .shelahPool:
            return .soft
        case .royalGarden1, .royalGarden2, .royalGarden3, .gardenCourt1,
             .gardenCourt2, .susaGate1, .susaGate2, .lotsCup, .goldSceptre,
             .kingsSteed, .queensBanquet, .royalPost, .purimGifts1, .purimGifts2:
            return .soft
        case .wisdomGate1, .wisdomGate2, .brightPath1, .brightPath2, .brightPath3,
             .antHill1, .antHill2, .antHill3, .fairScales, .strongTower1,
             .strongTower2, .goldApples, .smallWise, .nobleTable:
            return .soft
        case .windVane, .seaStreams1, .seaStreams2, .longPool, .gatherStones1,
             .gatherStones2, .threeCord, .quietBench, .breadWaters, .wheelWell:
            return .soft
        case .snakePole1, .snakePole2, .spyGrapes, .buddingStaff,
             .silverTrumpets, .quailFlock:
            return .soft
        case .jordanLow, .jordanFull, .lawStones1, .lawStones2:
            return .soft
        case .jordanPath, .twelveStones, .twelveStonesGreen, .hornRow,
             .tribeFields1, .tribeFields2, .tribeFields3, .covenantOak:
            return .soft
        case .winepress1, .winepress2, .fleeceFloor1, .fleeceFloor2,
             .torchJars, .honeyRock, .twoPillars:
            return .soft
        case .elahBrook1, .elahBrook2, .arkCart, .ebenezer,
             .slingStand, .giantArmour:
            return .soft
        case .songBed, .songStream, .songShoots, .songBuds,
             .songRed, .songGold, .songPurple, .songWhite,
             .songMixed, .smallHarp, .cedarYoung, .cedarTall:
            return .soft
        case .highway1, .highway2, .highway3, .plainStump,
             .wolfLamb:
            return .soft
        case .templeRiver1, .templeRiver2, .templeRiver3, .boneValley1,
             .boneValley2:
            return .soft
        case .psalmSpring:
            return .soft
        case .redSea1, .redSea2, .desertTrail, .reedBasket,
             .burningBush, .passoverLamb, .cloudPillar, .elimPalms,
             .mannaGround, .waterRock, .tentTan, .tentLinen,
             .tentDark, .meetingTent, .lawTablets1, .brokenTablets,
             .lawTablets2, .twelvePillars, .goldGifts1, .goldGifts2,
             .acaciaYoung, .acaciaTree, .courtFloor, .courtWallU,
             .courtWallV, .courtGate, .bronzeAltar1, .bronzeAltar2,
             .bronzeBasin1, .bronzeBasin2, .grainOffering, .firstSheaf,
             .bethlehemGate1, .bethlehemGate2, .farmLane, .grainShoots,
             .grainGreen, .grainRipe, .grainCut, .threshFloor,
             .barleyShawl, .ashHeap1, .ashHeap2, .ashHeap3,
             .ashHeap4, .hopeStump1, .hopeStump2, .bareField,
             .jobFold1, .jobFold2, .jobFold3, .carvedRock,
             .oxPair, .dryStream, .smallStream, .fullStream,
             .locustSwarm, .rainCloud, .wineVats, .bareFig,
             .barePosts, .wellHouse1, .wellHouse2: return .soft
        case .edenLawn, .edenStream, .fourRivers, .youngTree,
             .knowledgeTree, .bedBuds, .bedRose, .bedGold,
             .bedPurple, .edenDoves, .edenDucks, .edenDeer,
             .gentleLion, .edenButterflies, .edenElephant, .edenGiraffe,
             .wildWaves, .wanderStars, .dryCloud, .bareTrees,
             .fireRescue, .gloryDoor, .faithShields, .watchBell,
             .patmosSea, .patmos, .sevenLamps1, .sevenLamps2,
             .lifeTree, .goldStreet, .riverOfLife: return .soft
        case .grass, .flowers, .pebbles, .bush, .tree, .water, .field, .reeds,
             .animal, .tent, .campfire, .lamp, .jars, .banner,
             .wallSegment, .softGate, .cord, .harp, .bird, .plough, .yoke,
             .beehive, .statue, .distaff,
             .sycamoreFig, .plumbLine, .fruitBasket, .redRocks, .harbourWater, .dock,
             .greatFish, .shadePlant, .vine, .figTree, .riverChannel,
             .tabletStand, .deerHeights, .townSquare, .singers1, .singers2,
             .cutStones, .timber, .hoist, .lampstand, .oliveTree,
             .redHorse, .whiteHorse, .grainSacks, .refinersFire, .sunrise: return .soft
        case .lake, .fishingHut, .fishingBoat, .netRack, .hillside,
             .marketStall, .loavesFish, .mustardTree, .palm, .lakeSide,
             .sailBoat, .openRoofHouse, .meadow, .road, .stable,
             .hillHomes, .donkey, .table, .stoneJars, .jacobsWell,
             .vineyard1, .vineyard2, .gardenTomb1, .gardenTomb2, .paulShip,
             .shipwreck, .scrollDesk: return .soft
        case .roadSide, .letterPost, .graftedOlive, .romanArch,
             .cypress, .pottersWheel, .tentShop, .clothRack,
             .breadOven, .wreathStand, .stoa, .breadCup,
             .gong, .treasureJars1, .treasureJars2, .bronzeMirror,
             .giftChest, .harbourCrane, .amphoraRack, .wallBasket,
             .thornBush, .gardenBeds, .sapling, .pomegranateTree,
             .citronTree, .apricotTree, .almondTree, .melonPatch,
             .gardenGate, .armourStand, .armourBelt, .armourBreastplate,
             .armourShoes, .armourShield, .armourHelmet, .armourSword,
             .cornerstone, .armourBench: return .soft
        case .riverBend, .prison1, .prison2, .prayerSpot,
             .dyeVats, .purpleCloth, .footBridge, .willowTree,
             .rootedTree1, .rootedTree2, .robeLine, .woolBaskets,
             .saltTable, .terraceGarden, .lampStreet, .streetLamp1,
             .streetLamp2, .trumpetStand, .cradle, .travelPack,
             .fountain, .carpenterBench, .toolRack, .sawHorse,
             .grindstone, .forge, .loom, .lumberRack,
             .handCart, .scrollTable, .scrollShelf, .readingBench,
             .prayerMats, .truthPillar, .threshingOx, .scrollChest: return .soft
        case .tileFloor, .cloakPeg, .uprightScroll, .vesselShelf,
             .scrollJars, .bookTable, .brazier, .creteBay,
             .stonePier, .elderChairs, .olivePress, .creteJars,
             .goat, .washPool, .welcomePath, .guestBed,
             .footWash, .welcomeTable, .sealedLetter, .brotherBench,
             .mosaicCourt, .anchorStand, .arkBanner, .starBanner,
             .seaBanner, .wallBanner, .crownStand, .restSeat,
             .milkTable, .titheBaskets, .incenseAltar, .openCurtain,
             .finishLine, .gardenChannels, .herbBeds1, .herbBeds2,
             .careBaskets, .shipRudder, .rainCistern, .gardenArbor: return .soft
        case .stoneYard, .goldFire, .stoneLift, .arkModel,
             .flock, .lionRock, .nightPath, .pathLamp,
             .virtueSteps, .brightMountain, .morningStar, .drySpring,
             .signpost, .sundial, .newEarth, .glowGround,
             .lanternArch, .oilStand, .childSwing, .heartGarden,
             .threeWitnesses, .flowerLawn, .roseArch, .toyYard,
             .inkTable, .faceChairs, .doveCote, .watchGate,
             .flowerBarrow, .guestRoad, .packCamel, .stewPot,
             .bunkBeds, .sendTable, .milestone, .staffRack,
             .hitchTrough: return .soft
        default: return .hard
        }
    }

    func image() -> UIImage {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        return UIGraphicsImageRenderer(size: CGSize(width: 256, height: 384), format: format)
            .image { draw(in: $0.cgContext) }
    }

    private func draw(in context: CGContext) {
        typealias E = Earthy
        typealias Faces = (Color, Color, Color)
        let leaf: Faces = (E.leaf, E.leafShade, E.bush)
        let wood: Faces = (E.wood, E.woodDark, E.woodLight)
        let rock: Faces = (E.stone, E.stoneShade, E.wallTop)
        let gold: Faces = (E.goldDome, E.goldShade, E.goldShine)
        let clay: Faces = (E.roofLight, E.roofDark, E.goldDome)
        let linen: Faces = (E.cloth, E.clothShade, E.foam)
        let wall: Faces = (E.wallLeft, E.wallRight, E.wallTop)

        // Grid centre, elevation, half-extents and height, all in canvas pixels.
        func box(_ u: CGFloat, _ v: CGFloat, _ z: CGFloat, _ a: CGFloat, _ b: CGFloat,
                 _ h: CGFloat, _ colors: Faces, pitch: CGFloat = 0) {
            func point(_ x: CGFloat, _ y: CGFloat, _ elevation: CGFloat) -> CGPoint {
                CGPoint(x: 128 + u + x - v - y, y: 300 + (u + x + v + y) / 2 - z - elevation)
            }
            func face(_ color: Color, _ points: CGPoint...) {
                context.setFillColor(UIColor(color).cgColor)
                context.addLines(between: points)
                context.closePath()
                context.fillPath()
            }
            let back = point(-a, -b, h), left = point(-a, b, h)
            let front = point(a, b, h), right = point(a, -b, h)
            let near = point(a, b, 0)
            face(colors.0, left, front, near, point(-a, b, 0))
            face(colors.1, front, right, point(a, -b, 0), near)
            if pitch > 0 {
                let start = point(-a, 0, h + pitch), end = point(a, 0, h + pitch)
                face(colors.1, front, end, right)
                face(colors.2, left, start, end, front)
            } else {
                face(colors.2, back, right, front, left)
            }
        }

        switch self {
        case .lockedGarden1, .lockedGarden2, .lockedGarden3, .lockedGarden4,
             .lockedGarden5, .lockedGarden6, .lockedGarden7, .lockedGarden8,
             .songVineyard1, .songVineyard2, .songVineyard3, .lilyMeadow1,
             .lilyMeadow2, .lilyMeadow3, .spiceHill1, .spiceHill2,
             .spiceTable, .littleFoxes, .doveRock, .weddingCarriage,
             .shieldTower, .nutOrchard, .loveSeal:
            BatchSeventeenArt(drawBox: box).drawSongOfSongs(self)
        case .pottersHouse1, .pottersHouse2, .pottersHouse3, .pottersHouse4,
             .pottersHouse5, .pottersHouse6, .pottersHouse7, .pottersHouse8,
             .pottersHouse9, .pottersHouse10, .pottersHouse11, .pottersHouse12,
             .anathothField1, .anathothField2, .anathothField3, .gardenHomes1,
             .gardenHomes2, .gardenHomes3, .muddyCistern1, .muddyCistern2,
             .livingSpring, .storkNest, .linenBelt, .brokenJar,
             .twoFigs, .balmJars, .heartLaw, .deedJar,
             .winterScroll, .hiddenStones, .sunkScroll:
            BatchSeventeenArt(drawBox: box).drawJeremiah(self)
        case .mourningWall1, .mourningWall2, .mourningWall3, .mourningWall4,
             .mourningWall5, .zionRoad1, .zionRoad2, .quietHouse1,
             .quietHouse2, .sunkGate1, .sunkGate2, .hopeLamps1,
             .hopeLamps2, .hopeLamps3, .tearBowl, .dimGold,
             .quietHarps, .fallenCrown:
            BatchSeventeenArt(drawBox: box).drawLamentations(self)
        case .exileCourt1, .exileCourt2, .exileCourt3, .exileCourt4,
             .exileCourt5, .exileCourt6, .exileCourt7, .exileCourt8,
             .exileCourt9, .exileCourt10, .tigrisRiver1, .tigrisRiver2,
             .gardenPlate, .dreamStatue1, .dreamStatue2, .fieryFurnace1,
             .fieryFurnace2, .greatTree1, .greatTree2, .greatTree3,
             .wallWriting, .lionsDen1, .lionsDen2, .cloudThrone,
             .ramGoat, .threePrayers, .twoKings, .shiningStars:
            BatchSeventeenArt(drawBox: box).drawDaniel(self)
        case .restoredFarm1, .restoredFarm2, .restoredFarm3, .restoredFarm4,
             .restoredFarm5, .restoredFarm6, .restoredFarm7, .restoredFarm8,
             .restoredFarm9, .restoredFarm10, .hopeValley1, .hopeValley2,
             .hopeValley3, .hopeDoor1, .hopeDoor2, .hopeDoor3,
             .silverBarley, .halfLoaf, .whirlWind, .firstFigs,
             .ploughOx, .kindCords, .morningDew:
            BatchSeventeenArt(drawBox: box).drawHosea(self)

        case .davidCity1, .davidCity2, .davidCity3, .davidCity4,
             .davidCity5, .davidCity6, .davidCity7, .davidCity8,
             .davidCity9, .davidCity10, .gateRoad, .araunahFloor1,
             .araunahFloor2, .goldShields, .kingsTable:
            BatchFifteenArt(drawBox: box).drawSecondSamuel(self)
        case .solTemple1, .solTemple2, .solTemple3, .solTemple4,
             .solTemple5, .solTemple6, .solTemple7, .solTemple8,
             .solTemple9, .cedarLogs, .cedarPalace1, .cedarPalace2,
             .cedarPalace3, .ivoryThrone, .carmel1, .carmel2,
             .carmel3, .ravenBrook:
            BatchFifteenArt(drawBox: box).drawFirstKings(self)
        case .shunemHouse1, .shunemHouse2, .shunemHouse3, .shunemHouse4,
             .shunemHouse5, .shunemHouse6, .shunemHouse7, .shunemHouse8,
             .shunemHouse9, .shunemHouse10, .kingsRoad1, .kingsRoad2,
             .kingsRoad3, .kingsGate1, .kingsGate2, .kingsGate3,
             .fireChariot, .oilJars, .naamanRiver1, .naamanRiver2,
             .shadowSteps, .repairChest:
            BatchFifteenArt(drawBox: box).drawSecondKings(self)
        case .recordHouse1, .recordHouse2, .recordHouse3, .recordHouse4,
             .recordHouse5, .recordHouse6, .recordHouse7, .recordHouse8,
             .recordHouse9, .recordHouse10, .lineBanners1, .lineBanners2,
             .arkTent1, .arkTent2, .singersStand1, .singersStand2,
             .templeStores1, .templeStores2, .templeStores3:
            BatchFifteenArt(drawBox: box).drawFirstChronicles(self)
        case .templeCourt1, .templeCourt2, .templeCourt3, .templeCourt4,
             .templeCourt5, .templeCourt6, .templeCourt7, .templeCourt8,
             .templeCourt9, .templeCourt10, .bronzePlatform, .gatherSquare,
             .farmTower1, .farmTower2, .titheHeaps:
            BatchFifteenArt(drawBox: box).drawSecondChronicles(self)
        case .secondTemple1, .secondTemple2, .secondTemple3,
             .secondTemple4, .secondTemple5, .secondTemple6,
             .secondTemple7, .secondTemple8, .secondTemple9, .homeRoad1,
             .homeRoad2, .returnHomes1, .returnHomes2, .returnHomes3,
             .cyrusRecord, .vesselChest, .cedarRaft, .idleTools,
             .rainShelter:
            BatchSixteenArt(drawBox: box).drawEzra(self)
        case .cityWall1, .cityWall2, .cityWall3, .cityWall4, .cityWall5,
             .cityWall6, .cityWall7, .cityWall8, .cityWall9, .cityWall10,
             .kingsCup, .buildersPost, .readPlatform1, .readPlatform2,
             .leafyBooths, .storeRooms1, .storeRooms2, .shelahPool:
            BatchSixteenArt(drawBox: box).drawNehemiah(self)
        case .susaPalace1, .susaPalace2, .susaPalace3, .susaPalace4,
             .susaPalace5, .susaPalace6, .susaPalace7, .susaPalace8,
             .susaPalace9, .susaPalace10, .royalGarden1, .royalGarden2,
             .royalGarden3, .gardenCourt1, .gardenCourt2, .susaGate1,
             .susaGate2, .lotsCup, .goldSceptre, .kingsSteed,
             .queensBanquet, .royalPost, .purimGifts1, .purimGifts2:
            BatchSixteenArt(drawBox: box).drawEsther(self)
        case .wisdomHouse1, .wisdomHouse2, .wisdomHouse3, .wisdomHouse4,
             .wisdomHouse5, .wisdomHouse6, .wisdomHouse7, .wisdomHouse8,
             .wisdomHouse9, .wisdomHouse10, .wisdomGate1, .wisdomGate2,
             .brightPath1, .brightPath2, .brightPath3, .antHill1,
             .antHill2, .antHill3, .fairScales, .strongTower1,
             .strongTower2, .goldApples, .smallWise, .nobleTable:
            BatchSixteenArt(drawBox: box).drawProverbs(self)
        case .sundialGarden1, .sundialGarden2, .sundialGarden3,
             .sundialGarden4, .sundialGarden5, .sundialGarden6,
             .sundialGarden7, .sundialGarden8, .sundialGarden9,
             .sundialGarden10, .sundialGarden11, .sundialGarden12,
             .windVane, .seaStreams1, .seaStreams2, .longPool,
             .gatherStones1, .gatherStones2, .threeCord, .quietBench,
             .breadWaters, .wheelWell:
            BatchSixteenArt(drawBox: box).drawEcclesiastes(self)
        case .tribeCamp1, .tribeCamp2, .tribeCamp3, .tribeCamp4,
             .tribeCamp5, .tribeCamp6, .tribeCamp7, .tribeCamp8,
             .tribeCamp9, .tribeCamp10, .snakePole1, .snakePole2,
             .spyGrapes, .buddingStaff, .silverTrumpets, .quailFlock:
            BatchFourteenArt(drawBox: box).drawNumbers(self)
        case .nebo1, .nebo2, .nebo3, .nebo4,
             .nebo5, .nebo6, .nebo7, .nebo8,
             .nebo9, .nebo10, .jordanLow, .jordanFull,
             .lawStones1, .lawStones2:
            BatchFourteenArt(drawBox: box).drawDeuteronomy(self)
        case .jericho1, .jericho2, .jericho3, .jericho4,
             .jericho5, .jericho6, .jericho7, .jericho8,
             .jericho9, .jordanPath, .twelveStones, .twelveStonesGreen,
             .hornRow, .tribeFields1, .tribeFields2, .tribeFields3,
             .covenantOak:
            BatchFourteenArt(drawBox: box).drawJoshua(self)
        case .judgesHill1, .judgesHill2, .judgesHill3, .judgesHill4,
             .judgesHill5, .judgesHill6, .judgesHill7, .judgesHill8,
             .winepress1, .winepress2, .fleeceFloor1, .fleeceFloor2,
             .torchJars, .honeyRock, .twoPillars:
            BatchFourteenArt(drawBox: box).drawJudges(self)
        case .shiloh1, .shiloh2, .shiloh3, .shiloh4,
             .shiloh5, .shiloh6, .shiloh7, .shiloh8,
             .shiloh9, .elahBrook1, .elahBrook2, .arkCart,
             .ebenezer, .slingStand, .giantArmour:
            BatchFourteenArt(drawBox: box).drawFirstSamuel(self)
        case .songHill1, .songHill2, .songHill3, .songHill4,
             .songHill5, .songHill6, .songHill7, .songHill8,
             .songHill9, .songHill10, .songBed, .songStream,
             .songShoots, .songBuds, .songRed, .songGold,
             .songPurple, .songWhite, .songMixed, .smallHarp,
             .cedarYoung, .cedarTall:
            BatchThirteenArt(drawBox: box).drawPsalms(self)
        case .lordsHill1, .lordsHill2, .lordsHill3, .lordsHill4,
             .lordsHill5, .lordsHill6, .lordsHill7, .lordsHill8,
             .lordsHill9, .lordsHill10, .lordsHill11, .lordsHill12,
             .highway1, .highway2, .highway3, .plainStump,
             .wolfLamb:
            BatchThirteenArt(drawBox: box).drawIsaiah(self)
        case .riverTemple1, .riverTemple2, .riverTemple3, .riverTemple4,
             .riverTemple5, .riverTemple6, .riverTemple7, .riverTemple8,
             .riverTemple9, .riverTemple10, .riverTemple11, .templeRiver1,
             .templeRiver2, .templeRiver3, .boneValley1, .boneValley2:
            BatchThirteenArt(drawBox: box).drawEzekiel(self)
        case .waterTree, .psalmSpring:
            BatchThirteenArt(drawBox: box).drawPsalmOne(self)
        case .sinai1, .sinai2, .sinai3, .sinai4,
             .sinai5, .sinai6, .sinai7, .sinai8,
             .sinai9, .sinai10, .redSea1, .redSea2,
             .desertTrail, .reedBasket, .burningBush, .passoverLamb,
             .cloudPillar, .elimPalms, .mannaGround, .waterRock,
             .tentTan, .tentLinen, .tentDark, .meetingTent,
             .lawTablets1, .brokenTablets, .lawTablets2, .twelvePillars,
             .goldGifts1, .goldGifts2, .acaciaYoung, .acaciaTree:
            BatchTwelveArt(drawBox: box).drawExodus(self)
        case .tabernacle1, .tabernacle2, .tabernacle3, .tabernacle4,
             .tabernacle5, .tabernacle6, .tabernacle7, .tabernacle8,
             .courtFloor, .courtWallU, .courtWallV, .courtGate,
             .bronzeAltar1, .bronzeAltar2, .bronzeBasin1, .bronzeBasin2,
             .grainOffering, .firstSheaf:
            BatchTwelveArt(drawBox: box).drawLeviticus(self)
        case .ruthFarm1, .ruthFarm2, .ruthFarm3, .ruthFarm4,
             .bethlehemGate1, .bethlehemGate2, .farmLane, .grainShoots,
             .grainGreen, .grainRipe, .grainCut, .threshFloor,
             .barleyShawl:
            BatchTwelveArt(drawBox: box).drawRuth(self)
        case .jobHouse1, .jobHouse2, .jobHouse3, .jobHouse4,
             .jobHouse5, .jobHouse6, .jobHouse7, .jobHouse8,
             .jobHouse9, .jobHouse10, .ashHeap1, .ashHeap2,
             .ashHeap3, .ashHeap4, .hopeStump1, .hopeStump2,
             .bareField, .jobFold1, .jobFold2, .jobFold3,
             .carvedRock, .oxPair, .dryStream, .smallStream,
             .fullStream:
            BatchTwelveArt(drawBox: box).drawJob(self)
        case .joelFarm1, .joelFarm2, .joelFarm3, .locustSwarm,
             .rainCloud, .wineVats, .bareFig, .barePosts:
            BatchTwelveArt(drawBox: box).drawJoel(self)
        case .eden1, .eden2, .eden3, .eden4,
             .eden5, .eden6, .edenLawn, .edenStream,
             .fourRivers, .youngTree, .knowledgeTree, .bedBuds,
             .bedRose, .bedGold, .bedPurple, .edenDoves,
             .edenDucks, .edenDeer, .gentleLion, .edenButterflies,
             .edenElephant, .edenGiraffe, .keepersTower, .wildWaves,
             .wanderStars, .dryCloud, .bareTrees, .fireRescue,
             .gloryDoor, .faithShields, .watchBell, .holyCity1,
             .holyCity2, .holyCity3, .holyCity4, .holyCity5,
             .holyCity6, .holyCity7, .holyCity8, .holyCity9,
             .holyCity10, .patmosSea, .patmos, .sevenLamps1,
             .sevenLamps2, .lifeTree, .goldStreet, .riverOfLife:
            BatchElevenArt(drawBox: box).draw(self)
        case .livingHouse1, .livingHouse2, .livingHouse3, .livingHouse4,
             .stoneYard, .goldFire, .stoneLift, .arkModel,
             .flock, .lionRock, .lampHill1, .lampHill2,
             .lampHill3, .nightPath, .pathLamp, .virtueSteps,
             .brightMountain, .morningStar, .drySpring, .signpost,
             .sundial, .newEarth, .brightHouse1, .brightHouse2,
             .brightHouse3, .brightHouse4, .brightHouse5, .glowGround,
             .lanternArch, .oilStand, .childSwing, .heartGarden,
             .threeWitnesses, .ladyCottage, .flowerLawn, .roseArch,
             .toyYard, .inkTable, .faceChairs, .doveCote,
             .watchGate, .flowerBarrow, .guestHouse, .guestRoad,
             .packCamel, .stewPot, .bunkBeds, .sendTable,
             .milestone, .staffRack, .hitchTrough:
            BatchTenArt(drawBox: box).draw(self)
        case .scrollRoom1, .scrollRoom2, .scrollRoom3, .tileFloor,
             .cloakPeg, .uprightScroll, .vesselShelf, .scrollJars,
             .bookTable, .brazier, .creteVillage1, .creteVillage2,
             .creteVillage3, .creteBay, .stonePier, .elderChairs,
             .olivePress, .creteJars, .goat, .washPool,
             .welcomeHouse, .welcomePath, .guestBed, .footWash,
             .welcomeTable, .sealedLetter, .brotherBench, .faithHall1,
             .faithHall2, .faithHall3, .faithHall4, .mosaicCourt,
             .anchorStand, .arkBanner, .starBanner, .seaBanner,
             .wallBanner, .crownStand, .restSeat, .milkTable,
             .titheBaskets, .incenseAltar, .openCurtain, .finishLine,
             .wellHouse1, .wellHouse2, .wellHouse3, .gardenChannels,
             .herbBeds1, .herbBeds2, .careBaskets, .shipRudder,
             .rainCistern, .gardenArbor:
            BatchNineArt(drawBox: box).draw(self)
        case .riverBend, .lydiaHouse1, .lydiaHouse2, .lydiaHouse3,
             .prison1, .prison2, .prayerSpot, .dyeVats,
             .purpleCloth, .footBridge, .willowTree, .hilltown1,
             .hilltown2, .hilltown3, .rootedTree1, .rootedTree2,
             .robeLine, .woolBaskets, .saltTable, .terraceGarden,
             .lampStreet, .streetHomes1, .streetHomes2, .streetHomes3,
             .streetLamp1, .streetLamp2, .trumpetStand, .cradle,
             .travelPack, .fountain, .workshop1, .workshop2,
             .workshop3, .carpenterBench, .toolRack, .sawHorse,
             .grindstone, .forge, .loom, .lumberRack,
             .handCart, .teacherHouse1, .teacherHouse2, .teacherHouse3,
             .scrollTable, .scrollShelf, .readingBench, .prayerMats,
             .truthPillar, .threshingOx, .scrollChest:
            BatchEightArt(drawBox: box).draw(self)
        case .roadSide, .romeTown1, .romeTown2, .romeTown3,
             .romeTown4, .letterPost, .graftedOlive, .romanArch,
             .cypress, .pottersWheel, .tentShop, .clothRack,
             .gatheringHouse1, .gatheringHouse2, .gatheringHouse3, .breadOven,
             .wreathStand, .stoa, .breadCup, .gong,
             .lighthouse1, .lighthouse2, .lighthouse3, .treasureJars1,
             .treasureJars2, .bronzeMirror, .giftChest, .harbourCrane,
             .amphoraRack, .wallBasket, .thornBush, .gardenBeds,
             .gardenHouse1, .gardenHouse2, .gardenHouse3, .sapling,
             .pomegranateTree, .citronTree, .apricotTree, .almondTree,
             .melonPatch, .gardenGate, .armouryHome1, .armouryHome2,
             .armouryHome3, .armourStand, .armourBelt, .armourBreastplate,
             .armourShoes, .armourShield, .armourHelmet, .armourSword,
             .cornerstone, .armourBench:
            BatchSevenArt(drawBox: box).draw(self)
        case .lake, .fishingHut, .fishingBoat, .netRack, .hillside,
             .shoreHomes1, .shoreHomes2, .shoreHomes3, .marketStall, .loavesFish,
             .mustardTree, .palm, .lakeSide, .lakeHut1, .lakeHut2,
             .sailBoat, .openRoofHouse, .meadow, .road, .stable,
             .hillHomes, .inn1, .inn2, .donkey, .table,
             .stoneJars, .jacobsWell, .canaHouse1, .canaHouse2, .canaHouse3,
             .vineyard1, .vineyard2, .gardenTomb1, .gardenTomb2, .upperRoom1,
             .upperRoom2, .upperRoom3, .upperRoom4, .paulShip, .shipwreck,
             .scrollDesk:
            BatchSixArt(drawBox: box).draw(self)
        case .watchtower1, .watchtower, .tabletStand, .deerHeights, .townSquare,
             .squareHouses, .singers1, .singers2, .templeWall1, .templeWall2,
             .cutStones, .timber, .hoist, .lampstand, .oliveTree,
             .redHorse, .whiteHorse, .openCity1, .openCity2, .openCity3,
             .storehouse1, .storehouse2, .storehouse3, .grainSacks, .refinersFire,
             .sunrise:
            BatchFiveArt(box: { box($0, $1, $2, $3, $4, $5, $6) }).draw(self)
        case .sheepfold, .sycamoreFig, .plumbLine, .fruitBasket, .cliffFortress, .redRocks, .ship, .harbourWater,
             .dock, .greatFish, .shadePlant, .bethlehemTown1, .bethlehemTown2, .bethlehemTown3,
             .vine, .figTree, .riverGate, .riverChannel:
            BatchFourArt(box: { box($0, $1, $2, $3, $4, $5, $6) }).draw(self)
        case .grass, .flowers, .reeds:
            for (u, v, h) in [(-45, 5, 54), (8, -32, 82), (35, 22, 42)] {
                let x = CGFloat(u), y = CGFloat(v), height = CGFloat(h) + (self == .reeds ? 58 : 0)
                box(x, y, 0, 10, 10, height, leaf)
                if self == .flowers { box(x, y, height, 21, 21, 28, u == 8 ? gold : clay) }
                if self == .reeds { box(x, y, height, 12, 12, 46, wood) }
            }
        case .pebbles, .bush:
            let colors = self == .bush ? leaf : rock
            let h: CGFloat = self == .bush ? 90 : 36
            box(-20, -18, 0, 42, 40, h, colors)
            box(-16, 46, 0, 28, 28, h * 0.55, colors)
            box(46, -6, 0, 28, 32, h * 0.7, colors)
        case .tree, .life:
            box(0, 0, 0, 16, 16, 115, wood)
            box(0, 0, 98, 55, 55, 70, leaf)
            box(0, 0, 168, 35, 35, 47, leaf)
            if self == .life {
                box(0, 0, 215, 20, 20, 29, gold)
                box(-22, 55, 124, 10, 10, 21, clay)
                box(55, 19, 126, 10, 10, 21, gold)
            }
        case .water:
            box(0, 0, 0, 63, 49, 14, (E.water, E.sea, E.waterShine))
            box(-14, 8, 14, 29, 5, 4, (E.water, E.sea, E.foam))
        case .field:
            for y: CGFloat in [-42, 0, 42] { box(0, y, 0, 56, 14, 38, gold) }
        case .animal:
            for x: CGFloat in [-32, 32] {
                for y: CGFloat in [-20, 20] { box(x, y, 0, 8, 8, 40, wood) }
            }
            box(0, 0, 36, 51, 34, 62, linen)
            box(58, 0, 64, 22, 22, 42, wood)
            box(56, 23, 89, 9, 7, 14, linen)
        case .tent:
            box(0, 0, 0, 59, 51, 12, linen, pitch: 112)
            box(60, 0, 0, 2, 20, 4, (E.woodDark, E.woodDeep, E.wood), pitch: 60)
        case .campfire, .lamp:
            if self == .lamp {
                box(0, 0, 0, 32, 32, 20, gold)
                box(0, 0, 20, 12, 12, 86, wood)
                box(0, 0, 106, 37, 37, 28, gold)
            } else {
                for y: CGFloat in [-26, 26] { box(0, y, 0, 65, 13, 24, wood) }
                box(0, 0, 24, 14, 66, 22, wood)
            }
            let z: CGFloat = self == .lamp ? 134 : 46
            box(0, 0, z, 22, 22, 39, clay)
            box(0, 0, z + 39, 12, 12, 38, gold)
        case .jars:
            for x: CGFloat in [-37, 37] {
                let h: CGFloat = x < 0 ? 98 : 65
                box(x, 0, 0, 31, 31, h, clay)
                box(x, 0, h, 17, 17, 16, clay)
                box(x, 0, h + 16, 22, 22, 9, (E.roofLight, E.roofDark, E.woodDeep))
            }
        case .banner:
            box(-44, 0, 0, 7, 7, 196, wood)
            box(7, 0, 110, 46, 4, 76, clay)
            box(42, 0, 110, 8, 5, 76, gold)
        case .mountain:
            box(0, 0, 0, 59, 59, 65, rock)
            box(0, 0, 65, 43, 43, 70, rock)
            box(0, 0, 135, 25, 25, 60, linen)
        case .serpent:
            box(0, 0, 0, 40, 40, 30, rock)
            box(0, 0, 30, 10, 10, 205, wood)
            for i in 0..<3 {
                box(i == 1 ? -12 : 12, 0, CGFloat(91 + i * 36), 25, 19, 23, gold)
            }
            box(30, 0, 186, 25, 17, 30, gold)
        case .stone, .altar:
            box(0, 0, 0, 55, 50, 26, rock)
            if self == .stone {
                box(0, 0, 26, 38, 20, 145, rock)
                for z: CGFloat in [80, 105, 130] { box(0, 20, z, 25, 2, 7, wood) }
            } else {
                box(0, 0, 26, 42, 38, 59, rock)
                box(0, 0, 85, 54, 48, 20, wall)
                box(0, 0, 105, 26, 21, 22, wood)
            }
        case .wallSegment:
            for row in 0..<4 {
                for column in 0..<4 {
                    box(CGFloat(column * 48 - 72), 0, CGFloat(row * 26), 23, 18, 25,
                        (row + column).isMultiple(of: 3) ? rock : wall)
                }
            }
            box(0, 0, 104, 100, 21, 12, rock)
        case .softGate:
            for x: CGFloat in [-65, 65] {
                box(x, 0, 0, 16, 17, 130, wood)
                box(x, 0, 130, 21, 22, 12, clay)
            }
            box(0, 0, 107, 95, 12, 18, wood)
            for x: CGFloat in [-36, -12, 12, 36] { box(x, 0, 0, 10, 6, 68, wood) }
            box(0, 8, 42, 49, 4, 9, gold)
        case .cord:
            for i in 0..<24 {
                let angle = CGFloat(i) * .pi / 12
                for strand in 0..<3 {
                    let twist = angle * 4 + CGFloat(strand) * 2 * .pi / 3
                    let radius = 63 + cos(twist) * 10
                    box(cos(angle) * radius, sin(angle) * radius, 10 + sin(twist) * 10,
                        9, 9, 14, [wood, gold, linen][strand])
                }
            }
        case .well:
            box(0, 0, 0, 54, 54, 52, rock)
            box(0, 0, 52, 58, 58, 12, wall)
            box(0, 0, 64, 42, 42, 2, (E.water, E.sea, E.waterShine))
            for x: CGFloat in [-49, 49] { box(x, 0, 64, 8, 9, 110, wood) }
            box(0, 0, 142, 73, 7, 12, wood)
            box(0, 0, 66, 2, 2, 76, gold)
            for i in 0..<16 {
                let angle = CGFloat(i) * .pi / 8
                box(72, cos(angle) * 33, 142 + sin(angle) * 33, 6, 8, 13, gold)
            }
            box(72, 0, 144, 5, 33, 8, wood)
            box(72, 0, 115, 5, 4, 66, wood)
        case .harp:
            box(0, 0, 0, 81, 21, 27, wood)
            box(-70, 0, 27, 9, 10, 171, gold)
            for i in 0..<8 {
                let x = CGFloat(i * 18 - 52), h = CGFloat(156 - i * 15)
                box(x, 0, 27, 2, 2, h, linen)
                box(x, 0, 27 + h, 12, 9, 18, gold)
            }
            box(74, 0, 27, 9, 10, 52, wood)
        case .bird:
            for side: CGFloat in [-1, 1] {
                for i in 0..<4 {
                    box(-CGFloat(i * 4), side * CGFloat(24 + i * 16), CGFloat(35 + i * 13),
                        36 - CGFloat(i * 4), 11, 16, i == 3 ? linen : wood)
                }
            }
            box(0, 0, 12, 54, 19, 40, wood)
            box(47, 0, 38, 20, 20, 36, linen)
            box(73, 0, 44, 11, 9, 10, gold)
        case .oasis:
            box(0, 0, 0, 61, 52, 12, (E.water, E.sea, E.waterShine))
            for x: CGFloat in [-39, 31] {
                let h: CGFloat = x < 0 ? 165 : 101
                box(x, -29, 12, 9, 9, h, wood)
                box(x, -29, h, 52, 9, 24, leaf)
                box(x, -29, h, 10, 52, 24, leaf)
                box(x, -29, h + 24, 17, 17, 22, leaf)
            }
            box(12, 28, 12, 24, 4, 3, linen)
        case .plough:
            box(10, 0, 0, 33, 28, 14, rock, pitch: 24)
            box(10, 0, 26, 9, 9, 43, wood)
            box(-12, 0, 58, 89, 9, 15, wood)
            for y: CGFloat in [-18, 18] {
                box(55, y, 53, 8, 9, 67, wood)
                box(71, y, 112, 24, 9, 10, wood)
            }
        case .yoke:
            for x: CGFloat in [-51, 51] {
                box(x, 0, 0, 30, 9, 12, gold)
                for dx: CGFloat in [-25, 25] { box(x + dx, 0, 12, 6, 8, 58, gold) }
            }
            box(0, 0, 66, 101, 13, 23, wood)
            box(0, 0, 61, 13, 16, 39, rock)
        case .ruinedHouse:
            box(0, -45, 0, 55, 10, 98, wall)
            box(-45, 0, 0, 10, 55, 125, wall)
            box(-32, -45, 98, 23, 10, 27, rock)
            for i in 0..<4 {
                box(45, CGFloat(i * 23 - 24), 0, 10, 11, CGFloat(78 - i * 19), rock)
            }
            box(-34, 45, 0, 21, 10, 44, wall)
            box(14, 52, 0, 12, 13, 15, clay)
        case .beehive:
            box(0, 0, 0, 55, 55, 13, wood)
            for i in 0..<6 {
                let r = CGFloat(49 - i * i)
                box(0, 0, CGFloat(13 + i * 21), r, r, 19, gold)
            }
            box(0, 49, 14, 12, 2, 17, (E.window, E.woodDeep, E.wood))
        case .statue:
            box(0, 0, 0, 49, 49, 25, rock)
            for x: CGFloat in [-18, 18] { box(x, 0, 25, 13, 16, 74, clay) }
            box(0, 0, 99, 35, 23, 84, gold)
            for x: CGFloat in [-44, 44] { box(x, 0, 106, 10, 14, 74, rock) }
            box(0, 0, 183, 23, 22, 48, gold)
            box(0, 0, 231, 27, 26, 13, clay)
        case .terrace:
            for i in 0..<3 {
                let r = CGFloat(60 - i * 13), z = CGFloat(i * 29)
                box(0, 0, z, r, r, 24, wall)
                box(0, 0, z + 24, r, r, 5, clay)
            }
            for x: CGFloat in [-25, 25] {
                for y: CGFloat in [-25, 25] { box(x, y, 87, 6, 6, 64, wall) }
            }
            box(0, 0, 151, 43, 39, 10, gold, pitch: 30)
        case .garden:
            func hedge(_ y: CGFloat) {
                box(0, y, 0, 57, 15, 43, leaf)
                for x: CGFloat in [-38, 0, 38] { box(x, y, 43, 10, 10, 16, x == 0 ? gold : clay) }
            }
            hedge(-42)
            box(-32, 0, 0, 15, 15, 90, wood)
            box(-32, 0, 90, 31, 31, 54, leaf)
            box(36, -22, 0, 6, 6, 110, wood)
            box(36, 21, 0, 6, 6, 110, wood)
            box(36, 0, 110, 18, 39, 22, leaf)
            hedge(42)
        case .distaff:
            box(0, 0, 0, 35, 35, 14, wood)
            box(0, 0, 14, 7, 7, 214, wood)
            for i in 0..<5 {
                let r = CGFloat(35 - abs(i - 2) * 8)
                box(0, 0, CGFloat(104 + i * 20), r, r, 20, i == 2 ? gold : linen)
            }
            box(29, 14, 40, 2, 2, 99, linen)
            box(29, 14, 32, 11, 11, 10, wood)
        case .gate:
            func tower(_ x: CGFloat) {
                box(x, 0, 0, 26, 24, 18, rock)
                box(x, 0, 18, 23, 21, 126, wall)
                box(x, 22, 96, 5, 1, 26, (E.window, E.woodDeep, E.wood))
                box(x, 0, 144, 27, 25, 13, clay)
                for y: CGFloat in [-13, 13] {
                    for offset: CGFloat in [-15, 15] {
                        box(x + offset, y, 157, 10, 9, 19, wall)
                    }
                }
            }
            tower(-67)
            box(0, 8, 0, 46, 6, 94, (E.woodDark, E.woodDeep, E.wood))
            for x: CGFloat in [-22, 22] {
                box(x, 16, 0, 21, 2, 90, wood)
                for z: CGFloat in [18, 65] { box(x, 20, z, 21, 2, 7, rock) }
            }
            box(0, 0, 94, 48, 19, 24, wall)
            box(0, 0, 118, 49, 22, 9, clay)
            tower(67)
        case .sheaves:
            for x: CGFloat in [-39, 0, 39] {
                let h: CGFloat = x == 0 ? 141 : 102
                box(x, 0, 0, 16, 21, h, gold)
                box(x, 0, h / 2, 19, 24, 18, wood)
                box(x, 0, h, 19, 26, 30, gold)
            }
        case .house, .tabernacle, .shiloh, .citadel, .temple:
            let h: CGFloat = self == .house ? 76 : 108
            box(0, 0, 0, 55, 43, h, self == .tabernacle ? linen : wall)
            box(0, 44, 0, 13, 2, 54, (E.woodDeep, E.woodDark, E.wood))
            box(56, 0, 38, 2, 11, 26, wood)
            switch self {
            case .citadel:
                box(0, 0, h, 60, 48, 19, rock)
                for x: CGFloat in [-39, 39] {
                    box(x, 0, h + 19, 19, 24, 64, wall)
                    box(x, 0, h + 83, 23, 28, 15, clay)
                }
            case .temple:
                for x: CGFloat in [-43, -21, 21, 43] { box(x, 53, 0, 7, 7, h, gold) }
                box(0, 8, h, 60, 56, 21, gold)
                box(0, 0, h + 21, 40, 32, 47, wall)
                box(0, 0, h + 68, 45, 37, 19, gold)
            case .shiloh:
                box(0, 0, h, 61, 49, 22, clay)
                box(0, 0, h + 22, 32, 30, 48, linen)
                box(0, 0, h + 70, 37, 35, 12, gold, pitch: 35)
            default:
                box(0, 0, h, 61, 49, 12, (E.roofDark, E.wallRight, E.roofLight), pitch: 56)
                if self == .tabernacle { box(0, 45, 0, 15, 3, 80, (E.dome, E.domeShine, E.gold)) }
            }
        }
    }
}
