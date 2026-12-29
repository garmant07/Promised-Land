// Which entrance each piece gets. Names are the sprite names without their stage number.
// text: what the reader sees. ms: how long it takes.
const MOVES={
 build:{name:'Stacks up',ms:1300,text:'Buildings go up from the ground, one layer of blocks at a time. When a building grows, only the new blocks drop in.',eg:'solTemple4'},
 grow:{name:'Grows',ms:1150,text:'Trees and plants sprout from the ground, open out, then sway once and settle.',eg:'oliveTree'},
 flow:{name:'Flows in',ms:1400,text:'Water runs in from one end, with a small ripple behind it.',eg:'riverBend'},
 lay:{name:'Gets laid',ms:1050,text:'Roads, floors and fields are laid piece by piece from one end to the other.',eg:'mosaicCourt'},
 rise:{name:'Rises',ms:1250,text:'Hills and rocks push up out of the ground.',eg:'sinai1'},
 step:{name:'Walks in',ms:1200,text:'Animals come in with a few small hops.',eg:'donkey'},
 fly:{name:'Flies in',ms:1250,text:'Birds swoop down and land.',eg:'bird'},
 swarm:{name:'Flutters in',ms:1500,text:'Small flying groups arrive one at a time from the side.',eg:'edenButterflies'},
 drift:{name:'Drifts in',ms:1400,text:'Clouds float in slowly from the side.',eg:'rainCloud'},
 scatter:{name:'Falls softly',ms:1300,text:'Dew, manna and stars come down in small pieces.',eg:'morningDew'},
 sail:{name:'Sails in',ms:1500,text:'Boats glide in and rock on the water.',eg:'sailBoat'},
 roll:{name:'Rolls in',ms:1150,text:'Carts and wagons roll in over bumpy ground.',eg:'handCart'},
 raise:{name:'Goes up',ms:850,text:'Tents and shelters are pulled up from flat.',eg:'tent'},
 unfurl:{name:'Unrolls',ms:950,text:'The pole goes up first, then the cloth rolls down.',eg:'banner'},
 glow:{name:'Lights up',ms:1400,text:'Lamps and fires are set down, then flare and settle.',eg:'lampstand'},
 shine:{name:'Shines',ms:1150,text:'Gold and holy things float down with a few sparkles.',eg:'crownStand'},
 ring:{name:'Rings',ms:1150,text:'Bells, trumpets and harps land, then shake as if played.',eg:'harp'},
 write:{name:'Gets written',ms:1700,text:'The wall appears first, then the letters, one at a time.',eg:'wallWriting'},
 spin:{name:'Spins in',ms:1500,text:'The whirlwind turns as it arrives.',eg:'whirlWind'},
 leap:{name:'Leaps',ms:1300,text:'The great fish jumps up out of the water.',eg:'greatFish'},
 part:{name:'Parts',ms:1700,text:'The water opens from the middle.',eg:'redSea2'},
 fall:{name:'Falls',ms:1700,text:'The old blocks shake and come down before the new stage shows.',eg:'jericho5'},
 drop:{name:'Is set down',ms:700,text:'Everyday things drop a short way and land with a tiny bounce.',eg:'jars'}
};
const BY={
 build:`armouryHome bethlehemGate bethlehemTown brightHouse bronzeAltar canaHouse cedarPalace cityWall cliffFortress courtGate courtWallU courtWallV creteVillage davidCity doveCote ebenezer exileCourt faithHall farmTower fishingHut gardenCourt gardenGate gardenHomes gardenHouse gardenTomb gatheringHouse gloryDoor guestHouse harbourCrane hillHomes hilltown holyCity hopeDoor inn jericho jobFold jobHouse joelFarm judgesHill keepersTower kingsGate ladyCottage lakeHut lampHill lanternArch lighthouse livingHouse lockedGarden lydiaHouse mourningWall openCity openRoofHouse pottersHouse prison quietHouse readPlatform recordHouse restoredFarm returnHomes riverGate riverTemple romanArch romeTown ruthFarm scrollRoom secondTemple sheepfold shieldTower shiloh shoreHomes shunemHouse solTemple squareHouses stable stoa stonePier storeRooms storehouse streetHomes strongTower sundialGarden susaGate susaPalace tabernacle teacherHouse templeCourt templeStores templeWall terraceGarden truthPillar twelvePillars twoPillars upperRoom virtueSteps watchGate watchtower welcomeHouse wellHouse wisdomGate wisdomHouse workshop jacobsWell wheelWell fountain bronzePlatform dock footBridge breadOven rainCistern muddyCistern lionsDen winepress hiddenStones twelveStones cutStones lawStones gatherStones ashHeap titheHeaps cedarLogs timber songHill lordsHill sundial shadowSteps lumberRack oilJars sunkGate drySpring bronzeBasin stoneLift hoist gardenPlate`,
 grow:`acaciaTree acaciaYoung almondTree apricotTree bareFig bareTrees bedBuds bedGold bedPurple bedRose buddingStaff bush cedarTall cedarYoung citronTree covenantOak cypress eden elimPalms figTree flowers graftedOlive grainGreen grainRipe grainShoots grainCut grass greatTree heartGarden herbBeds hopeStump knowledgeTree lifeTree melonPatch mustardTree nutOrchard oliveTree palm plainStump pomegranateTree reeds rootedTree roseArch sapling shadePlant songBuds songGold songMixed songPurple songRed songShoots songWhite songVineyard storkNest sycamoreFig thornBush tree twelveStonesGreen vine vineyard willowTree youngTree royalGarden lilyMeadow meadow anathothField spyGrapes twoFigs firstFigs bonsai field gardenArbor sundialPlant`,
 flow:`breadWaters creteBay edenStream elahBrook fourRivers fullStream gardenChannels harbourWater hopeValley jordanFull jordanLow lake lakeSide livingSpring longPool naamanRiver patmosSea ravenBrook riverBend riverChannel riverOfLife seaStreams shelahPool smallStream songStream templeRiver tigrisRiver washPool water waterRock wildWaves bonsaiPool`,
 lay:`araunahFloor bareField boneValley brightPath courtFloor desertTrail dryStream edenLawn farmLane fleeceFloor flowerLawn gardenBeds gateRoad gatherSquare goldStreet guestRoad highway homeRoad jordanPath kingsRoad lampStreet mosaicCourt nightPath pebbles prayerMats prayerSpot road roadSide songBed stoneYard threshFloor tileFloor townSquare tribeFields welcomePath zionRoad finishLine glowGround`,
 rise:`antHill brightMountain carmel carvedRock deerHeights doveRock hillside honeyRock lionRock nebo newEarth patmos redRocks sinai spiceHill sunrise`,
 step:`animal edenDeer edenDucks edenElephant edenGiraffe flock gentleLion goat donkey kingsSteed littleFoxes oxPair packCamel passoverLamb ploughOx ramGoat redHorse singers threshingOx whiteHorse wolfLamb`,
 fly:`bird edenDoves fireChariot`,
 swarm:`edenButterflies locustSwarm quailFlock beehive`,
 drift:`cloudPillar cloudThrone dryCloud rainCloud`,
 scatter:`mannaGround morningDew morningStar shiningStars wanderStars`,
 sail:`cedarRaft fishingBoat paulShip reedBasket sailBoat ship shipwreck`,
 roll:`arkCart flowerBarrow handCart weddingCarriage wheel`,
 raise:`arkTent leafyBooths marketStall meetingTent rainShelter tent tentDark tentLinen tentShop tentTan tribeCamp`,
 unfurl:`arkBanner banner clothRack lineBanners openCurtain purpleCloth robeLine seaBanner starBanner wallBanner barleyShawl linenBelt winterScroll uprightScroll sunkScroll windVane`,
 glow:`brazier burningBush campfire fieryFurnace fireRescue forge goldFire hopeLamps incenseAltar lamp lampstand oilStand pathLamp refinersFire sevenLamps streetLamp torchJars`,
 shine:`arkModel armourBelt armourBreastplate armourHelmet armourShield armourShoes armourStand armourSword bronzeMirror crownStand dimGold dreamStatue faithShields fallenCrown giantArmour goldApples goldGifts goldSceptre goldShields ivoryThrone kingsCup loveSeal silverBarley treasureJars lawTablets snakePole heartLaw threeCord`,
 ring:`gong harp hornRow quietHarps silverTrumpets singersStand smallHarp trumpetStand watchBell`,
 write:`wallWriting`, spin:`whirlWind`, leap:`greatFish`,
 drop:`amphoraRack anchorStand armourBench balmJars barePosts bookTable breadCup brokenJar brokenTablets brotherBench buildersPost bunkBeds careBaskets carpenterBench childSwing cloakPeg cornerstone cradle creteJars cyrusRecord deedJar dyeVats elderChairs faceChairs fairScales firstSheaf footWash fruitBasket giftChest grainOffering grainSacks grindstone guestBed halfLoaf hitchTrough idleTools inkTable jars kindCords kingsTable letterPost loavesFish loom lotsCup milestone milkTable netRack nobleTable olivePress plumbLine pottersWheel purimGifts queensBanquet quietBench readingBench repairChest restSeat royalPost saltTable sawHorse scrollChest scrollDesk scrollJars scrollShelf scrollTable sealedLetter sendTable shipRudder signpost slingStand smallWise spiceTable staffRack stewPot stoneJars table tabletStand tearBowl threePrayers threeWitnesses titheBaskets toolRack toyYard travelPack twoKings vesselChest vesselShelf wallBasket welcomeTable wineVats woolBaskets wreathStand yoke`
};
// Single stages that do something of their own.
const ONE={jericho5:'fall',greatTree2:'fall',dreamStatue2:'fall',sunkGate2:'grow',redSea1:'flow',redSea2:'part'};
const MOVE_OF={};for(const k in BY)for(const n of BY[k].split(' '))MOVE_OF[n]=k;
const baseOf=s=>s.replace(/\d+$/,''),moveOf=s=>ONE[s]||MOVE_OF[baseOf(s)];
