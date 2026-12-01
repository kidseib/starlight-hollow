import * as THREE from 'three';
import { ZONES, ZONE_BY_ID, ZONE_STAR_ORDER, PIP_LINES, GARDEN } from '../content.js';
import { Island } from '../world/terrain.js';
import { buildScatter, buildSkyIslands, buildPortal, buildWishTree, buildCoveNook } from '../world/props.js';
import { SkySystem } from '../world/sky.js';
import { FX } from '../world/fx.js';
import { glyphTexture } from '../world/textures.js';
import { Station } from './station.js';
import { CreatureManager } from './creatures.js';
import { SparkleManager, Starberry } from './collectibles.js';
import { Player } from './player.js';
import { Blaster } from './blaster.js';
import { Companion } from './companion.js';
import {
  MarketStall,
  SHOP_ITEMS,
  COIN_VALUES,
  itemById,
  purchase,
  shopStatus,
  priceLine,
  payLine,
  payStatus,
  coinValueLine,
  changeLine,
} from './shop.js';
import { ShardField, Workshop, ORNAMENTS, SHARD_IDS, collectShard, place, workshopStatus, isComplete } from './workshop.js';
import { shapeDataUrl } from '../world/ornaments.js';
import { loadSave, writeSave } from '../engine/save.js';
import {
  SUBJECTS,
  SUBJECT_LABELS,
  LEVELS,
  emptyReport,
  sanitizeDifficulty,
  recordAttempt,
  levelFor,
  hintDelay,
  totalAttempts,
} from './progress.js';
import { renderProgressPanel } from '../ui/progressPanel.js';
import { discover, sanitizeSecrets, sanitizeGates, collectionStatus, secretsForZone } from './secrets.js';
import { SecretSpot, DiscoveryShelf, KeepsakeCairn } from '../world/discoveries.js';
import { SecretGate } from '../world/gates.js';
import { buildSleepingVeil } from '../world/props.js';
import { dressLanternHollow, dressHollowNook, dressHollowPrize } from '../world/lanternHollow.js';
import { HOLLOW, HOLLOW_LOOT, HOLLOW_GATES, hollowAwake, sanitizeHollowLoot } from './hollow.js';
import {
  puzzlesInZone, sanitizePuzzles, isCorrect, isSequenceCorrect, patternComplete,
  dimmedChoices, successLine, wrongLine, PUZZLE_SPARKLES, PUZZLE_WAKE_RADIUS, PUZZLE_AIM_RANGE,
} from './worldPuzzles.js';
import { buildPuzzleSite } from '../world/puzzleArt.js';
import { phonemeSay } from './phonics.js';
import { countWord } from './numbers.js';
import { plankLine } from './measure.js';
import {
  rhythmComplete, rhythmRound, rhythmRoundComplete, rhythmStep,
} from './rhythm.js';
import { createTraceState, traceRelease, traceSample } from './trace.js';
import {
  shadowAngleFromPoint, sundialRound, sundialSeat,
  SUNDIAL_AT, SUNDIAL_DWELL, SUNDIAL_ID, SUNDIAL_POCKET,
} from './sundial.js';
import { HubGrowth } from '../world/growth.js';
import { Garden } from '../world/garden.js';
import { grottoLoot, GROTTO, growthChange } from './hubBloom.js';
import { CurioField } from '../world/curios.js';
import { Whisk } from '../world/whisk.js';
import { nextTool, toolInfo, inSuction, suctionStrength, gatherDone, GATHER_SECONDS } from './tools.js';
import { curioReward, curioScanReady, stoneFact, CURIO_LINES, CURIO_AGAIN, CURIO_SPARKLES, isGatherType, familyReward, GATHER_NAMES } from './curios.js';
import {
  emptyBundles,
  emptyGifts,
  sanitizeBundles,
  sanitizeGifts,
  giveGift,
  basketTotal,
  GIFT_LINES,
  GIFT_FULL,
  GIFT_EMPTY,
  GIFT_TOAST,
  BASKET_HINT,
  BUNDLE_KINDS,
  ARBOR_MAX,
  allSpotsFull,
  arborStage,
  giveArbor,
  wishCount,
  ARBOR_HINT,
  ARBOR_EMPTY,
  ARBOR_LINES,
  ARBOR_TOAST,
  ARBOR_WAKE_TOAST,
  WISH_TOAST,
  moonPhase,
  BUNDLE_NAMES,
  BASKET_MAX,
  GIFT_MAX,
} from './gifts.js';
import { reducedMotion } from '../engine/motion.js';
import { clamp, damp, mulberry32 } from '../engine/utils.js';

// Momo's Wisp Market: one stall in the hub, on the path between the landing
// spot and the Star Tree, so nobody can miss it.
const MARKET = { zone: 'meadow', x: 11, z: 10, faceTo: { x: 0, z: 18 } };

const ZONE_GREETINGS = {
  grove: 'Letterleaf Grove! The letters here sing when you zap them.',
  falls: 'Tallybrook Falls! I can hear numbers splashing everywhere.',
  peaks: 'Pattern Peaks! Up here, everything repeats in a lovely pattern.',
  meadow: 'Back in the sunny meadow!',
  words: 'Storysong Glade! The words up here sing when you say them. Listen!',
  cove: 'Pebblecount Cove! Pebbles here stack themselves into numbers. Let us count!',
  hollow: 'Lantern Hollow! The moon keeps a garden here. Listen to the water.',
};

export class Game {
  constructor({ scene, camera, renderer, input, audio, voice, hud }) {
    this.scene = scene;
    this.camera = camera;
    this.renderer = renderer;
    this.input = input;
    this.audio = audio;
    this.voice = voice;
    this.hud = hud;

    this.state = 'title';
    this.timers = [];
    this.islands = new Map();
    this.stations = [];
    // Per-subject learning record and the grown-up's difficulty choices.
    this.learning = emptyReport();
    this.difficulty = sanitizeDifficulty(null);
    this.starberries = {};
    this.currentZoneId = 'meadow';
    this.visited = new Set();
    this.solvedStations = new Set();
    this.scannedCreatures = new Set();
    // Hidden discoveries: ids already found, the caches in the world, and the
    // shelf in the meadow where the trophies live.
    this.secrets = [];
    this.secretSpots = [];
    // The two hollows shut behind a small door, and the ids of the doors a child
    // has already opened. A gate only ever opens, so a save never locks again.
    this.gates = [];
    this.gatesOpened = new Set();
    // Lantern Hollow: the meadow's sleeping arch wakes on the first real wish.
    this.hollowOpen = false;
    this.hollowPortal = null;
    this.hollowLife = null;
    this.hollowPrizes = new Map();
    this.hollowLoot = [];
    this._hollowTold = false;
    // World puzzles: stones to read, count and match, and what they open.
    this.puzzleSites = new Map();
    this.solvedPuzzles = new Set();
    // Steps already entered on a pattern lift, this session only. A wrong shape
    // never resets it; walking away and reloading starts the row fresh, which is
    // the only state a child can lose and it costs nothing.
    this.puzzleProgress = new Map();
    this.puzzleMisses = new Map();
    this.puzzleRoundMisses = new Map();
    this.puzzleRetryLock = new Map();
    this.puzzleRetryEpoch = new Map();
    // B-13: a rhythm demonstration is a performance, not a punishable input
    // window. Taps during the demo are ignored without a miss; the lock is
    // cleared when the last demonstrated beat has sounded.
    this.puzzleDemoLock = new Map();
    this._puzzleTold = new Set();
    this.aimPuzzle = null;
    // B-14: one live air-trace. The state is pure (`trace.js`); this object only
    // binds it to the slate, its demonstration and the current reticle sample.
    this.trace = null;
    this.traceDemo = null;
    // B-15: the live Sun Clock turn. The rules stay in `sundial.js`; this binds
    // the held reticle to the dial and the current spoken sun.
    this.sundial = null;
    this._sunstoneTold = false;
    this._gateTold = new Set();
    this._gateTick = 0;
    this.aimGate = null;
    this.curioFields = new Map();
    this.stoneTimer = 0;
    this.discoveryShelf = null;
    this.cairns = new Map();
    this.hubGrowth = null;
    this.grottoTaken = false;
    this._grottoTold = false;
    this.pickupStreak = 0;
    this.pickupStreakTimer = 0;
    this.sparkleCount = 0;
    this.stars = {};
    this.upgrades = new Set();
    this.market = null;
    this.marketZoneId = null;
    this.shopOpen = false;
    this.shopTargetId = null;
    this.shopPaying = null;
    this.shopPaid = 0;
    this.shopCoins = [];
    this.shopSettling = false;
    this.shopToken = 0;
    this._marketHinted = false;
    this.aimShop = null;
    this.aimHook = null;
    // The Leafwhisk's bundles and the little garden on the meadow path that
    // gives each family somewhere to go.
    this.bundles = emptyBundles();
    this.gifts = emptyGifts();
    this.garden = null;
    this.aimGift = null;
    this._basketTold = false;
    // The Moon Arbor behind the bed: six lights wake it, then each gift is a wish
    // that calls a firefly, so a full garden still has somewhere for a bundle.
    this.arbor = 0;
    this.wishes = 0;
    this._arborTold = false;
    this.shards = new Set();
    this.placed = new Set();
    this.shardField = null;
    this.workshop = null;
    this._shardHinted = false;
    this._images = new Map();
    this.transitioning = false;
    this.portalCooldown = 0;
    this.scanTimer = 0;
    this.aimPad = null;
    this.aimStation = null;
    this.aimCreature = null;
    this.endingPlayed = false;
    this.endingTimer = 0;
    this._chainToken = 0;
    this.confettiTimer = 0;
    this._saveDirty = false;
    this._saveAccum = 0;

    this.fx = new FX(scene, 1200);
    this.sky = new SkySystem(scene);
    this.sparkles = new SparkleManager(scene, this.fx, audio);
    // Sparkles answer back: a short rising run while a child keeps collecting,
    // so sweeping up a row of them sounds like a little tune instead of a beep.
    this.sparkles.onCollect = () => {
      this.addSparkles(1, false);
      this.pickupStreak = Math.min(this.pickupStreak + 1, 8);
      this.pickupStreakTimer = 0.9;
      this.audio?.chime(this.pickupStreak - 1);
      this.hud?.pulseSparkles();
    };
    this.creatures = new CreatureManager(scene, this.fx, audio);
    this.creatures.onGift = () => this.addSparkles(1, true);

    this.player = new Player(camera, input);
    this.player.onJump = () => audio.jump();
    this.player.onLand = () => audio.land();
    this.player.onStep = () => audio.step();
    this.player.onEdge = () => this.hud.showHint('✨ A soft magic breeze keeps you safe!', 2200);

    this.blaster = new Blaster(camera, scene, audio, this.fx);
    this.blaster.onHit = (ref, pos) => this.onBoltHit(ref, pos);
    this.blaster.groundFn = (x, z) => this._groundAnywhere(x, z);

    // The second tool: a first-person Leafwhisk that gathers loose leaves.
    this.whisk = new Whisk(camera, scene, this.fx);
    this.tool = 'bolt';
    this.toolTold = false;
    this.greeted = new Set();
    this.suckHeld = 0;
    this.suckTarget = null;
    this.suckTick = 0;

    this.companion = new Companion({ scene, camera, audio, fx: this.fx });
    this.idleTimer = 0;

    this.input.onLockChange = (locked) => {
      if (!locked && this.state === 'play' && !this.transitioning) this.pause();
    };

    this._buildWorld();
    this._load();
    this._applyUpgrades();
    this._applyWorkshopState();
    this._enterZone(this.currentZoneId, true);
  }

  // ------------------------------------------------------------ world build --

  _buildWorld() {
    const rng = mulberry32(4242);
    for (const zone of ZONES) {
      const island = new Island(zone);
      this.scene.add(island.group);

      const blockers = [
        { x: 0, z: 0, r: 6 },
        { x: zone.spawn.x, z: zone.spawn.z, r: 5 },
      ];
      for (const p of zone.portals) blockers.push({ x: p.x, z: p.z, r: 5 });
      for (const s of zone.stations) blockers.push({ x: s.x, z: s.z, r: 6 });
      for (const c of zone.curios ?? []) blockers.push({ x: c.x, z: c.z, r: 4.2 });
      // Keep a clearing around each puzzle and each standing stone, so the
      // scatter never grows through a stone the child has to read.
      for (const puzzle of puzzlesInZone(zone.id)) {
        blockers.push({ x: puzzle.at.x, z: puzzle.at.z, r: 8 });
        for (const choice of puzzle.choices) blockers.push({ x: choice.at.x, z: choice.at.z, r: 2.4 });
        if (puzzle.pocket) blockers.push({ x: puzzle.pocket.x, z: puzzle.pocket.z, r: puzzle.pocket.r + 2 });
        if (puzzle.shelf) blockers.push({ x: puzzle.shelf.x, z: puzzle.shelf.z, r: puzzle.shelf.r + 2 });
      }
      if (zone.kind === 'hub') {
        blockers.push({ x: 0, z: 4, r: 8 });
        // Keep the walk-up path clear for the lantern row, and leave the grotto
        // and its stepping stones a quiet pocket behind the Star Tree.
        for (let z = 9; z <= 29; z += 4) blockers.push({ x: 0, z, r: 3.4 });
        blockers.push({ x: GROTTO.local.x, z: GROTTO.local.z, r: 10 });
        // Pip's garden needs a clear pocket, but a child must be able to walk right
        // up to the bed and aim without feeling pushed away.
        blockers.push({ x: GARDEN.x, z: GARDEN.z, r: 2.2 });
        // B-15: the Sun Clock and its terrace are a deliberate hub pocket. Keep
        // scatter and trees clear of the dial approach and the gate.
        blockers.push({ x: SUNDIAL_AT.x, z: SUNDIAL_AT.z, r: 4.2 });
        blockers.push({ x: SUNDIAL_POCKET.x, z: SUNDIAL_POCKET.z, r: SUNDIAL_POCKET.r });
      }
      if (zone.id === MARKET.zone) blockers.push({ x: MARKET.x, z: MARKET.z, r: 4.6 });

      buildScatter(island, blockers);
      const skyDecor = buildSkyIslands(this.scene, zone);

      // portals
      const portals = [];
      for (const def of zone.portals) {
        const portal = buildPortal(def);
        // A little star appears above an arch once that island is finished.
        const badge = new THREE.Sprite(
          new THREE.SpriteMaterial({
            map: glyphTexture({ kind: 'icon', text: '⭐' }),
            transparent: true,
            depthWrite: false,
          })
        );
        badge.scale.setScalar(1.4);
        badge.position.set(0, 7.05, 0.5);
        badge.visible = false;
        portal.group.add(badge);
        portal.badge = badge;
        // An arch that is not ready yet wears a sleeping veil of bramble.
        if (def.needs === HOLLOW.needs) {
          const veilLock = buildSleepingVeil(0xffb86b);
          veilLock.position.z = -0.1;
          portal.group.add(veilLock);
          portal.sleep = veilLock;
        }
        const y = island.heightAtLocal(def.x, def.z);
        portal.group.position.set(def.x, y, def.z);
        portal.group.rotation.y = Math.atan2(-def.x, -def.z);
        island.group.add(portal.group);
        portals.push({
          ...portal,
          def,
          worldPosition: new THREE.Vector3(zone.origin.x + def.x, zone.origin.y + y + 1.6, zone.origin.z + def.z),
        });
        // The sleeping arch is remembered by its finished portal, so the wake
        // burst has a world position to play at.
        if (portal.sleep) this.hollowPortal = portals[portals.length - 1];
      }

      // stations
      const stationCtx = {
        scene: this.scene,
        camera: this.camera,
        audio: this.audio,
        voice: this.voice,
        hud: this.hud,
        fx: this.fx,
        glyphTexture,
        onPrompt: () => this._cancelSayChain(),
        onWrong: () => this.companion?.droop(),
        onStationSolved: (s) => this.onStationSolved(s),
        // Each sign asks for its own subject's level, so a child who is quick
        // with numbers never has letters made harder because of it.
        levelFor: (subject) => levelFor(this.learning, subject, this.difficulty[subject]),
      };
      const stations = [];
      for (const def of zone.stations) {
        const station = new Station(def, island, stationCtx);
        station.zoneId = zone.id;
        stations.push(station);
        this.stations.push(station);
      }

      // Curious things: scenery that answers the blaster and the scanning gaze.
      this.curioFields.set(zone.id, new CurioField({ island, zone, fx: this.fx }));

      // Puzzles that change the place itself: a bramble gate, a sunken crossing,
      // a sleeping path. Built into the island group, so they sit in its ground.
      for (const puzzle of puzzlesInZone(zone.id)) {
        const site = buildPuzzleSite(island, puzzle);
        island.group.add(site.group);
        this.puzzleSites.set(puzzle.id, site);
      }

      // sparkles scattered around the island
      this.sparkles.spawnCluster(
        { x: zone.origin.x, y: 0, z: zone.origin.z },
        zone.sparkles,
        zone.radius * 0.78,
        zone.id,
        (x, z) => island.groundAt(x, z)
      );

      // creatures
      this.creatures.buildZone(zone, (x, z) => island.groundAt(x, z));
      for (const c of this.creatures.creatures) {
        if (c.zoneId === zone.id) c.key = `${zone.id}:${c.name ?? 'grump'}:${Math.round(c.home.x)}:${Math.round(c.home.z)}`;
      }

      // Momo's market: one stall, in the open between the arches and the tree.
      if (zone.id === MARKET.zone) {
        const m = MARKET;
        this.market = new MarketStall({
          scene: this.scene,
          position: new THREE.Vector3(
            zone.origin.x + m.x,
            island.heightAtLocal(m.x, m.z),
            zone.origin.z + m.z
          ),
          yaw: Math.atan2(m.faceTo.x - m.x, m.faceTo.z - m.z),
          owned: [...this.upgrades],
        });
        this.market.zoneId = zone.id;
        this.marketZoneId = zone.id;
      }

      // Hidden hollows, one per authored secret on this island.
      for (const secret of secretsForZone(zone.id)) {
        const spot = new SecretSpot({
          scene: this.scene,
          position: new THREE.Vector3(
            zone.origin.x + secret.at.x,
            island.heightAtLocal(secret.at.x, secret.at.z),
            zone.origin.z + secret.at.z
          ),
          secret,
          found: this.secrets.includes(secret.id),
        });
        spot.zoneId = zone.id;
        this.secretSpots.push(spot);
        // Two finds sleep behind their own small door, built from the same
        // boughs, leaves and stones as the rest of the island.
        if (secret.gate) {
          const g = secret.gate;
          const gate = new SecretGate({
            scene: this.scene,
            position: new THREE.Vector3(
              zone.origin.x + g.at.x,
              island.heightAtLocal(g.at.x, g.at.z),
              zone.origin.z + g.at.z
            ),
            yaw: Math.atan2(secret.at.x - g.at.x, secret.at.z - g.at.z),
            gate: { ...g, zone: zone.id },
            open: this.gatesOpened.has(g.id),
          });
          gate.zoneId = zone.id;
          gate.spot = spot;
          spot.gate = gate;
          spot.setObscured(!gate.isOpen);
          this.gates.push(gate);
        }
        // The cove's bare sand gets a proper corner around each find.
        if (zone.id === 'cove') {
          buildCoveNook(island, secret.at, (secret.at.x * 73 + secret.at.z * 19) | 0);
        }
      }

      // Every island that hides something also shows its own finds, so coming
      // back to a world reminds the child what they did there.
      if (zone.kind !== 'hub' && secretsForZone(zone.id).length) {
        const cx = 8;
        const cz = 42;
        this.cairns.set(zone.id, new KeepsakeCairn({
          scene: this.scene,
          position: new THREE.Vector3(zone.origin.x + cx, island.heightAtLocal(cx, cz), zone.origin.z + cz),
          yaw: Math.atan2(-cx, 46 - cz),
          zone: zone.id,
          found: this.secrets,
        }));
        if (zone.id === 'cove') buildCoveNook(island, { x: cx, z: cz }, 991);
      }

      this.islands.set(zone.id, { zone, island, portals, stations, sky: skyDecor });

      // Lantern Hollow's own art: the pond, the lantern walk, the stream and a
      // hidden corner for each of its keepsakes.
      if (zone.id === HOLLOW.zone) {
        this.hollowLife = dressLanternHollow(island);
        // Two quiet corners: one the child can simply walk past, and one behind
        // a curtain of ferns that only the Leafwhisk opens.
        for (const loot of HOLLOW_LOOT) {
          island.group.add(dressHollowNook(island, { x: loot.x, z: loot.z }, this.hollowLife.life));
          const prize = dressHollowPrize(island, loot);
          island.group.add(prize.group);
          this.hollowPrizes.set(loot.id, { ...prize, loot });
        }
        for (const def of HOLLOW_GATES) {
          const gate = new SecretGate({
            scene: this.scene,
            position: new THREE.Vector3(
              zone.origin.x + def.x,
              island.heightAtLocal(def.x, def.z),
              zone.origin.z + def.z
            ),
            yaw: Math.atan2(-def.x, -def.z),
            gate: { ...def, at: { x: def.x, z: def.z } },
            open: this.gatesOpened.has(def.id),
          });
          gate.zoneId = zone.id;
          this.gates.push(gate);
        }
      }

      if (zone.kind === 'hub') {
        const tree = buildWishTree(zone.palette);
        const gy = island.heightAtLocal(0, 4);
        tree.group.position.set(0, gy - 0.2, 4);
        island.group.add(tree.group);
        this.wishTree = tree;
        this.wishTree.moteBases = tree.motes.map((m) => m.sprite.position.clone());
        this.wishTreePosition = new THREE.Vector3(zone.origin.x, zone.origin.y + gy, zone.origin.z + 4);

        // The Discovery Shelf sits on the path between the landing spot and the
        // market, so every trophy collected anywhere is visible on the way past.
        this.discoveryShelf = new DiscoveryShelf({
          scene: this.scene,
          position: new THREE.Vector3(
            zone.origin.x + 6.4,
            island.heightAtLocal(6.4, 21.5),
            zone.origin.z + 21.5
          ),
          yaw: Math.atan2(-6.4, 8.5),
          found: this.secrets,
        });

        // Everything the hub has grown because of the keepsakes: lit lanterns,
        // island flags and beds, and the grotto behind the tree.
        this.hubGrowth = new HubGrowth({ island, found: this.secrets, taken: this.grottoTaken });

        // Pip's garden: the three spots where gathered bundles become something.
        this.garden = new Garden({
          island,
          position: new THREE.Vector3(
            zone.origin.x + GARDEN.x,
            island.heightAtLocal(GARDEN.x, GARDEN.z),
            zone.origin.z + GARDEN.z
          ),
          yaw: Math.atan2(GARDEN.faceTo.x - GARDEN.x, GARDEN.faceTo.z - GARDEN.z),
          fx: this.fx,
          gifts: this.gifts,
          arbor: this.arbor,
          wishes: this.wishes,
        });
      }
      void rng;
    }

    // The Star Tree Workshop: five shards hidden around the islands and six
    // empty hooks on the hub tree, one per shape.
    this.shardField = new ShardField({ scene: this.scene, islands: this.islands, collected: [...this.shards] });
    if (this.wishTree) {
      this.workshop = new Workshop({
        tree: this.wishTree,
        placed: [...this.placed],
        owned: [...this.upgrades],
        shards: [...this.shards],
      });
    }
  }

  // -------------------------------------------------------------- lifecycle --

  start() {
    this.hud.setVisible(true);
    this.hud.setBundles(this.bundles);
    this.input.enabled = true;
    this.state = 'play';
    this.input.requestLock();
    this.audio.resume();
    this.voice.warmUp();
    this.hud.setStars(this.starCount(), ZONE_STAR_ORDER.length);
    this.hud.setSparkles(this.sparkleCount);
    this._updateGoal();
    this.hud.setZone(ZONE_BY_ID[this.currentZoneId].name);
    this.hud.setTool?.(this.tool);
    this.whisk.setCalm(reducedMotion());

    const touchIntro = typeof matchMedia === 'function' && matchMedia('(pointer: coarse)').matches;
    const intro = this.visited.size > 0 ? [
      { text: ZONE_GREETINGS[this.currentZoneId], face: this.currentZoneId === 'meadow' ? '🌻' : '✨' },
      { text: this.objectiveSpeech, face: '🐣' },
    ] : [
      { text: PIP_LINES.intro, face: '🐣' },
      { text: touchIntro ? PIP_LINES.introTouch : PIP_LINES.intro2, face: '🐣' },
      { text: PIP_LINES.goal, face: '✨' },
    ];
    this._sayThen(intro);
    this.visited.add(this.currentZoneId);
    this._save();
    // The chip is right from the first frame, even before any save exists.
    this.hud?.setDiscoveries(this.secrets.length, collectionStatus(this.secrets).total);
  }

  pause() {
    if (this.state !== 'play') return;
    this._stopSuck();
    this._clearTrace();
    this._clearSundial();
    this.flushProgress();
    this.state = 'paused';
    this.input.enabled = false;
    this.input.releaseLock();
    this.voice.stop();
    this.audio.musicPlaying = false;
    this.hud.showPause(true, `✨ ${this.sparkleCount} sparkles · ★ ${this.starCount()} of ${ZONE_STAR_ORDER.length} starberries · ${totalAttempts(this.learning)} ${totalAttempts(this.learning) === 1 ? 'sign' : 'signs'} met`);
    this._renderGrownUpCorner();
    this.hud.hideHint();
  }

  resume() {
    if (this.state !== 'paused') return;
    this.state = 'play';
    this.whisk.setCalm(reducedMotion());
    this.input.enabled = true;
    this.audio.musicPlaying = true;
    this.audio.resume();
    this.hud.showPause(false);
    this.input.requestLock();
  }

  /**
   * One solved sign is one data point for its own subject and nothing else.
   * First-try solves are the evidence that this subject is already easy.
   */
  _recordLearning(station) {
    if (!station?.subject) return;
    this.learning = recordAttempt(this.learning, station.subject, { misses: station.mistakes });
    this._saveDirty = true;
  }

  /** A grown-up's choice for one subject; 'auto' hands it back to the game. */
  setDifficulty(subject, level) {
    if (!SUBJECTS.includes(subject)) return;
    if (level !== 'auto' && !LEVELS.includes(level)) return;
    this.difficulty = sanitizeDifficulty({ ...this.difficulty, [subject]: level });
    this._save();
    this._renderGrownUpCorner();
    const wording =
      level === 'gentle' ? 'will ask smaller questions'
        : level === 'stretch' ? 'will ask bigger questions'
          : 'follows the game again';
    this.hud.showHint(`${SUBJECT_LABELS[subject]} ${wording}.`, 2800);
  }

  _renderGrownUpCorner() {
    renderProgressPanel(document.getElementById('progress-corner'), {
      report: this.learning,
      difficulty: this.difficulty,
      onSet: (subject, level) => this.setDifficulty(subject, level),
    });
  }

  repeatInstruction() {
    if (this.state !== 'play' || this.transitioning) return;
    let nearest = null;
    let distance = Infinity;
    for (const station of this.currentData?.stations ?? []) {
      if (!station.active || station.solved) continue;
      const candidate = station.distanceTo(this.player.position);
      if (candidate < distance) {
        nearest = station;
        distance = candidate;
      }
    }
    if (nearest) {
      this._cancelSayChain();
      nearest.repeatPrompt();
    } else {
      this.speakObjective();
    }
  }

  speakObjective() {
    if (this.state !== 'play' || !this.objectiveSpeech) return;
    this._cancelSayChain();
    const active = (this.currentData?.stations ?? []).find((station) => station.active && !station.solved);
    if (active) { active.repeatPrompt(); return; }

    const zone = this.currentData?.zone;
    const nearbyPuzzle = puzzlesInZone(this.currentZoneId).find((def) =>
      !this.solvedPuzzles.has(def.id) && zone &&
      Math.hypot(this.player.position.x - zone.origin.x - def.at.x,
        this.player.position.z - zone.origin.z - def.at.z) < 20
    );
    if (nearbyPuzzle) {
      const site = this.puzzleSites.get(nearbyPuzzle.id);
      if (site) this.companion?.pointAt(site.centerWorld(), { force: true });
      const line = (this.puzzleMisses.get(nearbyPuzzle.id) ?? 0) > 0
        ? nearbyPuzzle.hint : nearbyPuzzle.instruction;
      this.hud.showBubble(line, nearbyPuzzle.icon);
      this.voice.say(line);
      return;
    }

    let target = null;
    let line = this.objectiveSpeech;
    const berry = this.starberries[this.currentZoneId];
    if (berry?.group.visible && berry.state !== 'collected') {
      target = berry.group.position;
      line = 'Follow Pip and the bright beam to the Starberry in the middle of this island!';
    } else {
      const nextSign = (this.currentData?.stations ?? [])
        .filter((station) => !station.solved)
        .sort((a, b) => a.distanceTo(this.player.position) - b.distanceTo(this.player.position))[0];
      if (nextSign) {
        target = nextSign.center;
        line = 'Follow Pip to a glowing sign. Listen to the question, then zap the picture or word you choose.';
      } else if (zone?.kind === 'hub' && this.starCount() < ZONE_STAR_ORDER.length) {
        const portal = (this.currentData?.portals ?? [])
          .filter((p) => !this.stars[p.def.to] && !this._portalLocked(p.def))
          .sort((a, b) => a.worldPosition.distanceTo(this.player.position) - b.worldPosition.distanceTo(this.player.position))[0];
        if (portal) {
          target = portal.worldPosition;
          line = `Follow Pip to the arch for ${ZONE_BY_ID[portal.def.to]?.name ?? 'another island'}. Walk through it to find a Starberry.`;
        }
      } else if (zone?.kind !== 'hub') {
        const puzzle = puzzlesInZone(this.currentZoneId).find((p) => !this.solvedPuzzles.has(p.id));
        if (puzzle) {
          target = this.puzzleSites.get(puzzle.id)?.centerWorld();
          line = `Follow Pip to ${puzzle.title}. ${puzzle.instruction}`;
        }
      }
    }
    if (target) this.companion?.pointAt(target, { force: true });
    this.hud.showBubble(line, '🐣');
    this.voice.say(line);
  }

  starCount() {
    return ZONE_STAR_ORDER.filter((z) => this.stars[z]).length;
  }

  // ------------------------------------------------------------- wisp market --

  hasUpgrade(id) {
    return this.upgrades.has(id);
  }

  /** Zapping Momo opens the market; the world waits politely behind the panel. */
  openShop() {
    if (!this.market || this.shopOpen || this.state !== 'play') return;
    this.shopOpen = true;
    this.shopTargetId = null;
    this.shopPaying = null;
    this.shopPaid = 0;
    this.shopCoins = [];
    this.shopSettling = false;
    this.shopToken += 1;
    this.state = 'shop';
    this.input.enabled = false;
    this.input.releaseLock();
    this.voice.stop();
    this._cancelSayChain();
    this.hud.hideBubble();
    this.hud.hideHint();
    this.market.greet();
    this.audio.ui?.();
    const line = 'Welcome to my market! Your sparkles can buy my lovely gifts.';
    this.hud.showShop({
      items: this.marketItems(),
      sparkles: this.sparkleCount,
      line,
      handlers: {
        onZap: (id) => this.zapShopJar(id),
        onClose: () => this.closeShop(),
      },
    });
    this.voice.say(line);
    this._saveDirty = true;
  }

  closeShop() {
    if (!this.shopOpen) return;
    this.shopOpen = false;
    this.shopTargetId = null;
    this.shopPaying = null;
    this.shopPaid = 0;
    this.shopCoins = [];
    this.shopSettling = false;
    this.shopToken += 1;
    this.state = 'play';
    this.hud.hideShop();
    this.input.enabled = true;
    this.input.requestLock();
    this.voice.say('Come back any time!');
  }

  /**
   * B-10/B-16: a jar is a two-zap conversation. The first zap makes Momo say
   * the real price; the second zap on the same jar opens the coin bowl instead
   * of charging silently. A different jar starts over, so a child can never
   * spend sparkles on a jar they have only just discovered. Nothing here is
   * timed and nothing is lost on a miss.
   */
  zapShopJar(id) {
    if (!this.shopOpen) return null;
    const item = itemById(id);
    if (!item) return null;
    if (this.shopPaying) return null;
    this.audio.jar?.();
    this.hud.zapJar(id);
    if (this.hasUpgrade(id)) {
      this.shopTargetId = id;
      this.hud.selectShopJar(id);
      const line = `${item.name} is already yours!`;
      this.hud.setShopLine(line);
      this.voice.say(line);
      return { ok: false, reason: 'owned', item };
    }
    if (this.shopTargetId !== id) {
      this.shopTargetId = id;
      this.hud.selectShopJar(id);
      const line = priceLine(item);
      this.hud.setShopLine(line);
      this.voice.say(line);
      return { ok: false, reason: 'price', item };
    }
    return this.beginShopPayment(item);
  }

  /**
   * B-16: the second zap opens a counting bowl. The child adds ten, twenty and
   * fifty coins until the bowl reaches the price; the first coin that reaches
   * it settles the purchase. The purse is still charged the real price, so an
   * overpay is not lost: the difference is shown and spoken as change. If the
   * purse cannot cover the jar, the same friendly saving line as before plays
   * and the shelf stays open.
   */
  beginShopPayment(item) {
    if (!this.shopOpen || !item || this.shopPaying) return null;
    if (this.sparkleCount < item.price) {
      const missing = item.price - this.sparkleCount;
      this.market?.reject();
      this.hud.shakeShop(item.id);
      this.audio.ui?.();
      this.voice.say(this._shopShortfallLine(missing));
      return { ok: false, reason: 'cost', item, missing };
    }
    this.shopToken += 1;
    this.shopPaying = item;
    this.shopPaid = 0;
    this.shopCoins = [];
    this.shopSettling = false;
    this.shopTargetId = item.id;
    this.hud.showShopPayment({
      item,
      price: item.price,
      paid: 0,
      purse: this.sparkleCount,
      coins: [],
      line: payLine(item),
      image: this.shapeImage(item.shape),
      handlers: {
        onCoin: (value) => this.payShopCoin(value),
        onBack: () => this.cancelShopPayment(),
        onClose: () => this.closeShop(),
      },
    });
    this.voice.say(payLine(item));
    this.audio.ui?.();
    return { ok: false, reason: 'pay', item };
  }

  /** One coin lands. Settling waits for the spoken value, so lines never overlap. */
  payShopCoin(value) {
    if (!this.shopOpen || !this.shopPaying || this.shopSettling) return null;
    const coin = Math.floor(Number(value) || 0);
    if (!COIN_VALUES.includes(coin)) return null;
    if (this.shopPaid + coin > this.sparkleCount) return null;
    const item = this.shopPaying;
    this.shopPaid += coin;
    this.shopCoins.push(coin);
    const status = payStatus({ price: item.price, paid: this.shopPaid, purse: this.sparkleCount });
    this.audio.coin?.(coin);
    this.hud.updateShopPayment({
      paid: this.shopPaid,
      price: item.price,
      purse: this.sparkleCount,
      coins: [...this.shopCoins],
      change: status.change,
      done: status.enough,
      line: status.enough ? changeLine(status.change) : null,
    });
    if (!status.enough) {
      this.voice.say(coinValueLine(coin));
      return status;
    }
    this.shopSettling = true;
    const token = this.shopToken;
    this.voice.say(changeLine(status.change), {
      onEnd: () => this._finishShopPayment(status.change, token),
    });
    return status;
  }

  _finishShopPayment(change, token) {
    if (token !== this.shopToken || !this.shopOpen || !this.shopPaying || !this.shopSettling) return;
    const item = this.shopPaying;
    const result = this.buyItem(item.id, { announce: false });
    if (!result?.ok) {
      this.shopPaying = null;
      this.shopPaid = 0;
      this.shopSettling = false;
      this.hud.endShopPayment();
      return;
    }
    this.audio.coins?.(change);
    this.hud.showShopChange({
      change,
      coins: [...this.shopCoins],
      line: changeLine(change),
      image: this.shapeImage(item.shape),
      purse: this.sparkleCount,
    });
    this.shopTargetId = null;
    this.hud.selectShopJar(null);
    this.shopPaying = null;
    this.shopPaid = 0;
    this.shopCoins = [];
    this.shopSettling = false;
    this.voice.say(result.item.line, {
      onEnd: () => {
        if (token === this.shopToken && this.shopOpen) this.hud.endShopPayment();
      },
    });
  }

  cancelShopPayment() {
    if (!this.shopPaying) return;
    const item = this.shopPaying;
    this.shopToken += 1;
    this.shopPaying = null;
    this.shopPaid = 0;
    this.shopCoins = [];
    this.shopSettling = false;
    this.shopTargetId = item.id;
    this.voice.stop();
    this.hud.setShopLine(priceLine(item));
    this.hud.endShopPayment();
  }

  _shopShortfallLine(missing) {
    return `You need ${missing} more sparkles for that. Sparkles hide all over the islands!`;
  }

  buyItem(id, { announce = true } = {}) {
    const result = purchase({ owned: [...this.upgrades], sparkles: this.sparkleCount }, id);
    if (!result.ok) {
      this.market?.reject();
      this.hud.shakeShop(id);
      this.audio.ui?.();
      const line = result.reason === 'owned'
        ? 'You already have that one! It is yours for ever.'
        : this._shopShortfallLine(result.missing);
      this.voice.say(line);
      return result;
    }
    this.upgrades = new Set(result.owned);
    this.sparkleCount = result.sparkles;
    this.hud.setSparkles(this.sparkleCount);
    this.hud.setUpgrades(
      SHOP_ITEMS.filter((it) => this.upgrades.has(it.id)).map((it) => ({ ...it, image: this.shapeImage(it.shape) }))
    );
    this.market?.setOwned(this.upgrades);
    this.market?.greet();
    this.audio.star?.();
    this.fx?.fountain(this.market.momoWorld(), 0xffc46b, 30);
    this.hud.toast(result.item.name, result.item.icon, this.shapeImage(result.item.shape));
    this.hud.showBanner(result.item.name, result.item.blurb, 3200);
    if (announce) this.voice.say(result.item.line);
    this._applyUpgrades();
    this.hud.refreshShop({ items: this.marketItems(), sparkles: this.sparkleCount });
    this._saveDirty = true;
    this._save();
    return result;
  }

  /** A drawn picture for one shape, generated once per session. */
  shapeImage(shape, { plate = false } = {}) {
    if (!shape) return null;
    const key = plate ? `${shape}:plate` : shape;
    if (!this._images.has(key)) this._images.set(key, shapeDataUrl(shape, { plate }));
    return this._images.get(key);
  }

  /** Ornament cards for the pouch and badges, with their pictures attached. */
  ornamentItems({ includePlaced = true } = {}) {
    return workshopStatus({ shards: [...this.shards], placed: [...this.placed], owned: [...this.upgrades] })
      .filter((item) => includePlaced || !item.placed)
      .map((item) => ({ ...item, image: this.shapeImage(item.shape, { plate: true }) }));
  }

  heldOrnaments() {
    return this.ornamentItems({ includePlaced: false }).filter((item) => item.held);
  }

  marketItems() {
    return shopStatus({ owned: [...this.upgrades], sparkles: this.sparkleCount }).map((item) => ({
      ...item,
      image: this.shapeImage(item.shape),
    }));
  }

  _applyWorkshopState() {
    this.shardField?.setCollected([...this.shards]);
    if (this.workshop) {
      this.workshop.setState({ shards: [...this.shards], owned: [...this.upgrades] });
      this.workshop.setPlaced([...this.placed]);
    }
    this.hud.setShards(this.heldOrnaments());
    this.hud.setBadges(
      isComplete([...this.placed]) ? [{ name: 'Star Tree decorated', image: this.shapeImage('star') }] : []
    );
  }

  /** Upgrades are read by the systems themselves, so they survive a reload. */
  _applyUpgrades() {
    const magnet = this.hasUpgrade('magnet');
    this.sparkles.magnetRange = magnet ? 9.5 : 4.6;
    this.sparkles.magnetPull = magnet ? 3.6 : 2.5;
    this.blaster.setRainbow(this.hasUpgrade('rainbow'));
    this.workshop?.setState({ shards: [...this.shards], owned: [...this.upgrades] });
    this.hud.setUpgrades(
      SHOP_ITEMS.filter((it) => this.upgrades.has(it.id)).map((it) => ({ ...it, image: this.shapeImage(it.shape) }))
    );
    this.market?.setOwned(this.upgrades);
  }

  // ------------------------------------------------------- star tree workshop --

  _collectShard(id) {
    const result = collectShard({ shards: [...this.shards], placed: [...this.placed] }, id);
    if (!result.ok) return result;
    this.shards = new Set(result.shards);
    this.shardField?.collect(id);
    this.workshop?.setState({ shards: [...this.shards], owned: [...this.upgrades] });
    this.hud.setShards(this.heldOrnaments());
    this.audio.star();
    this.companion?.celebrate();
    const where = this.shardField?.worldPosition(id) ?? this.camera.position.clone();
    this.fx.fountain(where, result.item.color, 44);
    this.hud.showBanner('Star shard found!', `${this.shards.size} of ${SHARD_IDS.length}`, 4200);
    this.hud.toast(`Found the ${result.item.name}`, null, this.shapeImage(result.item.shape));
    this.voice.say(result.item.line);
    this._updateGoal();
    this._save();
    return result;
  }

  _updateShards(dt, time) {
    if (!this.shardField) return;
    const { collected, near } = this.shardField.update(
      dt,
      time,
      this.camera.position,
      this.player.position,
      this.currentZoneId
    );
    if (near && !this._shardHinted) {
      this._shardHinted = true;
      const line = 'A star shard is glowing nearby! Walk right into it.';
      this.hud.showHint(line, 4200);
      this.voice.say(line);
    }
    if (!near && !collected) this._shardHinted = false;
    if (collected) this._collectShard(collected.id);
  }

  /** Zap the outline that matches the shard in the pouch to hang it. */
  _hang(hook) {
    const result = place(
      { shards: [...this.shards], placed: [...this.placed], owned: [...this.upgrades] },
      hook.id
    );
    if (!result.ok) {
      const where = result.item?.market ? "Momo's market" : result.item?.island;
      const line = result.reason === 'placed'
        ? 'That shape is already hanging! Try one of the other outlines.'
        : `You need the ${result.item?.name ?? 'other'} shard for that outline. It is hiding on ${where}.`;
      this.voice.say(line);
      this.hud.showHint(line, 4200);
      this.audio.ui?.();
      return result;
    }
    this.placed = new Set(result.placed);
    this.workshop?.tryPlace(hook.id);
    this.hud.setShards(this.heldOrnaments());
    this.hud.toast(`${result.item.name} on the tree`, null, this.shapeImage(result.item.shape));
    this.audio.star();
    this.fx.fountain(hook.worldPosition.clone(), result.item.color, 50);
    this.voice.say(result.item.placeLine);
    this._updateGoal();
    if (result.complete) this._completeWorkshop();
    this._save();
    return result;
  }

  _completeWorkshop() {
    this.workshop?.decorate();
    this.hud.setBadges([{ name: 'Star Tree decorated', image: this.shapeImage('star') }]);
    this.hud.showBanner('The Star Tree is decorated!', 'Every shape is glowing', 6000);
    this.audio.star();
    this.fx.fountain(this.wishTreePosition.clone().setY(this.wishTreePosition.y + 8), 0xfff2b0, 90);
    this.market?.greet();
    this._sayThen([
      { text: 'Oh! Look at the Star Tree! Every single shape is glowing!', face: '🐌' },
      { text: 'You decorated the whole tree yourself. I will remember this forever!', face: '🐣' },
    ]);
    this.schedule(14, () => this.hud.showBanner('Star Tree decorated!', 'A brand new badge for you', 5200));
    this._saveDirty = true;
  }

  _updateMarket(dt, time) {
    const market = this.market;
    if (!market) return;
    market.update(dt, time, this.camera.position);
    if (market.zoneId !== this.currentZoneId || this.state !== 'play') return;
    const distance = market.distanceTo(this.player.position);
    if (!this._marketHinted && distance < 10) {
      this._marketHinted = true;
      const line = "That's Momo's market. Zap it to see what your sparkles can buy!";
      this.hud.showHint(line, 5200);
      this.voice.say(line);
    }
    if (distance > 22) this._marketHinted = false;
  }

  schedule(delay, fn) {
    this.timers.push({ t: delay, fn });
  }

  _sayThen(lines, index = 0, token = ++this._chainToken) {
    if (index >= lines.length || token !== this._chainToken) return;
    const line = lines[index];
    this.hud.showBubble(line.text, line.face ?? '🐣');
    if (!this.voice.supported) {
      this.schedule(4.2, () => this._sayThen(lines, index + 1, token));
      return;
    }
    this.voice.say(line.text, {
      onEnd: () => this.schedule(0.7, () => this._sayThen(lines, index + 1, token)),
    });
  }

  /** A sign the child walked up to interrupts any scripted narration. */
  _cancelSayChain() {
    this._chainToken += 1;
  }

  // ------------------------------------------------------------------ zones --

  _enterZone(zoneId, placePlayer) {
    const data = this.islands.get(zoneId);
    if (!data) return;
    this.currentZoneId = zoneId;
    this._stopSuck?.();
    this._marketHinted = false;
    this.sky.applyZone(data.zone);
    this.audio.setZone(zoneId);
    this.hud.setZone(data.zone.name);

    const { island, zone } = data;
    // The ground is the island — plus any puzzle surface underfoot. The lift
    // deck and its sky shelf are real floors, so a child who rides up can walk
    // around up there and step back down.
    this.player.setWorld(
      (x, z) => {
        let y = island.groundAt(x, z);
        for (const def of puzzlesInZone(zone.id)) {
          const top = this.puzzleSites.get(def.id)?.surfaceAt?.(x, z);
          if (Number.isFinite(top)) y = Math.max(y, top);
        }
        return y;
      },
      { x: zone.origin.x, z: zone.origin.z },
      zone.radius
    );

    if (placePlayer) {
      const wx = zone.origin.x + zone.spawn.x;
      const wz = zone.origin.z + zone.spawn.z;
      const yaw = Math.atan2(zone.spawn.x, zone.spawn.z);
      this.player.place(wx, wz, yaw);
      this.blaster.setVisible(true);
      this.companion?.snap();
    }

    this._updateGoal();
    const firstVisit = !this.visited.has(zoneId);
    if (firstVisit && this.state === 'play') {
      // Arriving somewhere new outranks whatever Pip was still saying.
      this._cancelSayChain();
      this.hud.showBanner(zone.name, zone.subtitle, 4200);
      this.audio.unlock();
      const greeting = ZONE_GREETINGS[zoneId] ?? zone.name;
      this._sayThen([
        { text: greeting, face: zone.kind === 'hub' ? '🌻' : '✨' },
        { text: this.objectiveSpeech, face: '🐣' },
      ]);
      this.visited.add(zoneId);
    }
    if (this.state === 'play') this._save();
  }

  async travelTo(zoneId) {
    if (this.transitioning) return;
    this.transitioning = true;
    this.hud.hideBubble();
    this._clearTrace();
    this._clearSundial();
    this.audio.portal();
    this.voice.stop();
    await this.hud.fade(true);
    this._enterZone(zoneId, true);
    this.hud.setFadeImmediate(false);
    this.portalCooldown = 2.2;
    this.transitioning = false;
  }

  _updateZoneDetection() {
    const p = this.player.position;
    for (const [id, data] of this.islands) {
      if (data.island.distanceTo(p.x, p.z) < data.zone.radius * 1.02) {
        if (id !== this.currentZoneId) this._enterZone(id, true);
        return;
      }
    }
  }

  get currentData() {
    return this.islands.get(this.currentZoneId);
  }

  _groundAnywhere(x, z) {
    for (const data of this.islands.values()) {
      if (data.island.distanceTo(x, z) < data.zone.radius * 1.05) return data.island.groundAt(x, z);
    }
    return -120;
  }

  // -------------------------------------------------------------- progression --

  addSparkles(n, burst = true) {
    this.sparkleCount += n;
    this.hud.setSparkles(this.sparkleCount);
    if (burst) this.audio.collect();
    this._saveDirty = true;
  }

  onStationSolved(station) {
    this.companion?.celebrate();
    this.hud.setCrosshairHot(false);
    this.solvedStations.add(station.def.id);
    this._recordLearning(station);
    this.addSparkles(6, false);
    const zone = ZONE_BY_ID[station.zoneId];
    const allSolved = zone.stations.every((s) => this.solvedStations.has(s.id));
    if (ZONE_STAR_ORDER.includes(zone.id) && allSolved && !this.stars[zone.id] && !this.starberries[zone.id]) {
      this._spawnStarberry(zone);
    }
    this._updateGoal();
    this._save();
  }

  _spawnStarberry(zone) {
    const silent = this.state !== 'play';
    const data = this.islands.get(zone.id);
    const { island } = data;
    const pos = new THREE.Vector3(
      zone.origin.x,
      island.groundAt(zone.origin.x, zone.origin.z) + 1.9,
      zone.origin.z
    );
    const berry = new Starberry(this.scene, this.fx, pos, zone.id);
    berry.appear(24);
    this.starberries[zone.id] = berry;
    if (silent) return;
    this.audio.star();
    this.hud.showBanner('A Starberry appeared!', 'Follow the beam of light ✨', 4600);
    const line = 'You solved every sign here! A Starberry is waiting in the middle of the island. Follow the beam of light!';
    this.hud.showBubble(line, '💖');
    this.voice.say(line);
    this.fx?.fountain(pos, 0xffc0d8, 40);
  }

  _collectStarberry(zoneId) {
    const zone = ZONE_BY_ID[zoneId];
    this.stars[zoneId] = true;
    this.hud.setStars(this.starCount(), ZONE_STAR_ORDER.length);
    this.audio.star();
    this._fillWishSocket(zoneId);
    this.hud.showBanner('Starberry found!', `${this.starCount()} of ${ZONE_STAR_ORDER.length}`, 4000);
    this.fx.fountain(this.camera.position.clone().add(new THREE.Vector3(0, -1, -3)), 0xffc0d8, 50);

    let line = `You found the ${zone.name} Starberry! Wonderful!`;
    if (this.starCount() === ZONE_STAR_ORDER.length) {
      line = `All ${ZONE_STAR_ORDER.length} Starberries! Bring them to the Star Tree in the meadow. Hurry, hurry!`;
      this.hud.showBubble(line, '🌟');
    } else {
      line += ` ${ZONE_STAR_ORDER.length - this.starCount()} more to find.`;
      this.hud.showBubble(line, '💖');
    }
    this.voice.say(line);
    this._refreshPortalBadges();
    this._updateGoal();
    this._save();
  }

  /** Mark every arch whose island's Starberry is already safe. */
  _refreshPortalBadges() {
    for (const data of this.islands.values()) {
      for (const portal of data.portals) {
        if (!portal.badge) continue;
        const done = !!this.stars[portal.def.to];
        portal.badge.visible = done;
        portal.beam.material.opacity = done ? 0.04 : 0.1;
      }
    }
  }

  _fillWishSocket(zoneId) {
    if (!this.wishTree) return;
    const index = ZONE_STAR_ORDER.indexOf(zoneId);
    const socket = this.wishTree.sockets[index];
    if (!socket) return;
    socket.berry.visible = true;
    socket.glow.material.opacity = 0.75;
    socket.ring.material.emissiveIntensity = 1.4;
    this.fx.burst(socket.berry.getWorldPosition(new THREE.Vector3()), {
      color: 0xff9ec4,
      count: 26,
      speed: 4,
      life: 1.1,
      size: 0.6,
    });
  }

  _updateGoal() {
    const zone = ZONE_BY_ID[this.currentZoneId];
    if (!zone) return;
    let goal = '';
    let speech = '';
    let progress = ['', 0, 0];
    if (zone.kind === 'hub') {
      const count = this.starCount();
      const holding = this.heldOrnaments().length;
      if (holding > 0) {
        goal = 'Hang your shard on the Star Tree';
        speech = 'Find the matching empty shape on the Star Tree and zap it to hang your shard.';
        progress = ['ornament', this.placed.size, ORNAMENTS.length];
      } else if (isComplete([...this.placed])) {
        goal = 'The Star Tree is decorated';
        speech = 'You decorated the Star Tree! Explore the islands and find more surprises with Pip.';
        progress = ['berry', count, ZONE_STAR_ORDER.length];
      } else if (this.placed.size > 0) {
        goal = 'Hang your ornaments';
        speech = 'Look for glowing star shards on the islands, then bring them to the Star Tree.';
        progress = ['ornament', this.placed.size, ORNAMENTS.length];
      } else if (this.endingPlayed) {
        goal = 'Explore the hollow with Pip';
        speech = 'The Star Tree is awake. You can keep exploring, finding keepsakes and visiting Lantern Hollow.';
        progress = ['berry', count, ZONE_STAR_ORDER.length];
      } else if (count >= ZONE_STAR_ORDER.length) {
        goal = 'Visit the Star Tree!';
        speech = 'You found all five Starberries. Go to the Star Tree in the meadow to wake it!';
        progress = ['berry', count, ZONE_STAR_ORDER.length];
      } else if (count === 0) {
        goal = 'Choose a glowing arch';
        speech = 'Choose a glowing arch in the meadow. Explore its island and try the glowing signs to find a Starberry.';
        progress = ['berry', 0, ZONE_STAR_ORDER.length];
      } else {
        goal = 'Find the Starberries';
        speech = `You have ${count} Starberries. Choose another glowing arch and try its signs to find more.`;
        progress = ['berry', count, ZONE_STAR_ORDER.length];
      }
    } else if (zone.id === HOLLOW.zone) {
      goal = HOLLOW.goal;
      speech = 'Explore Lantern Hollow. Follow the moonlight and look in quiet corners for hidden treasures.';
    } else if (this.stars[zone.id]) {
      goal = 'Back through the arch';
      speech = 'You found this island’s Starberry. Walk back through the glowing arch to the meadow, or stay and explore.';
    } else {
      const solved = zone.stations.filter((s) => this.solvedStations.has(s.id)).length;
      if (solved >= zone.stations.length) {
        goal = 'Collect your Starberry!';
        speech = 'You solved every sign here! Follow the glowing beam to the middle of the island and collect your Starberry.';
        progress = ['sign', zone.stations.length, zone.stations.length];
      } else {
        goal = 'Try the glowing signs';
        // A fixed sentence, not a count interpolated at runtime: this line is
        // baked like every other instruction, so a device with no speech engine
        // never falls back to a warning. The goal pips still show the count.
        speech = 'Explore this island. Find a glowing sign, listen to Pip, and zap your answer.';
        progress = ['sign', solved, zone.stations.length];
      }
    }
    this.objectiveSpeech = speech;
    this.hud.setGoal(goal);
    this.hud.setGoalProgress(progress[0], progress[1], progress[2]);
  }

  // ------------------------------------------------------------------- aim --

  _updateAim() {
    const camPos = this.camera.position;
    const dir = new THREE.Vector3(0, 0, -1).applyQuaternion(this.camera.quaternion);

    let bestPad = null;
    let bestStation = null;
    let bestAngle = 0.3;
    for (const station of this.currentData?.stations ?? []) {
      for (const pad of station.aimCandidates()) {
        const v = pad.group.position.clone().sub(camPos);
        const dist = v.length();
        if (dist > 30) continue;
        const angle = v.normalize().angleTo(dir);
        if (angle < bestAngle) {
          bestAngle = angle;
          bestPad = pad;
          bestStation = station;
        }
      }
    }

    let bestCreature = null;
    let bestCreatureAngle = 0.26;
    for (const c of this.creatures.creatures) {
      if (c.zoneId !== this.currentZoneId || c.hidden) continue;
      const v = c.group.position.clone().setY(c.group.position.y + 0.7).sub(camPos);
      const dist = v.length();
      if (dist > 24) continue;
      const angle = v.normalize().angleTo(dir);
      if (angle < bestCreatureAngle) {
        bestCreatureAngle = angle;
        bestCreature = c;
      }
    }

    if (this.aimStation && this.aimStation !== bestStation) this.aimStation.highlight(null);
    if (bestStation) bestStation.highlight(bestPad);

    // Six ornament hooks on the hub tree: zapping one hangs the matching shard.
    let hookTarget = null;
    if (this.workshop && this.currentZoneId === 'meadow') {
      let hookAngle = 0.24;
      for (const hook of this.workshop.aimCandidates()) {
        const v = hook.worldPosition.clone().sub(camPos);
        const dist = v.length();
        if (dist > 15) continue;
        const angle = v.normalize().angleTo(dir);
        if (angle < hookAngle) {
          hookAngle = angle;
          hookTarget = hook;
        }
      }
    }

    // Momo is a zap target too, but a sign in the middle of the view still wins.
    let shopAngle = 0.3;
    let shopTarget = null;
    if (this.market?.group.visible && !bestPad && !hookTarget) {
      const v = this.market.momoWorld().sub(camPos);
      if (v.length() < 26) {
        const angle = v.normalize().angleTo(dir);
        if (angle < shopAngle) {
          shopAngle = angle;
          shopTarget = this.market;
        }
      }
    }
    if (shopTarget && (!bestCreature || shopAngle <= bestCreatureAngle)) {
      bestCreature = null;
      this.aimShop = shopTarget;
    } else {
      this.aimShop = null;
    }

    this.aimStation = bestStation;
    this.aimPad = bestPad;
    this.aimHook = bestPad ? null : hookTarget;
    this.aimCreature = bestPad || this.aimHook ? null : bestCreature;

    // Pip's garden: each spot is its own aim target, so looking at the bowl or
    // the post chooses that gift. Nothing else in the hub competes for it.
    let giftTarget = null;
    if (this.garden && this.currentZoneId === GARDEN.zone && !bestPad && !this.aimHook && !this.aimCreature && !this.aimShop) {
      let giftAngle = 0.2;
      for (const slot of this.garden.aimPoints()) {
        const v = slot.point.clone().sub(camPos);
        const dist = v.length();
        if (dist > 6.5) continue;
        const angle = v.normalize().angleTo(dir);
        if (angle < giftAngle) {
          giftAngle = angle;
          giftTarget = slot;
        }
      }
    }
    this.aimGift = giftTarget;

    // Puzzle stones are read from a distance, so they are a zap target of their
    // own. A sign, a creature, a hook or Momo still wins if it is in the way.
    let puzzleTarget = null;
    if (!bestPad && !this.aimHook && !this.aimCreature && !this.aimShop && !this.aimGift) {
      let puzzleAngle = 0.22;
      for (const def of puzzlesInZone(this.currentZoneId)) {
        if (this.solvedPuzzles.has(def.id) && !def.replayable) continue;
        if ((this.puzzleRetryLock.get(def.id) ?? 0) > 0) continue;
        const site = this.puzzleSites.get(def.id);
        if (!site) continue;
        const level = this._puzzleLevel(def);
        const dim = dimmedChoices(
          def,
          this.puzzleRoundMisses.get(def.id) ?? 0,
          level,
          this.puzzleProgress.get(def.id) ?? 0
        );
        for (const stone of site.choices) {
          if (dim.includes(stone.id) || stone.state === 'dim' || stone.state === 'wrong' || stone.state === 'sleep') continue;
          const point = stone.worldPoint();
          const v = point.sub(camPos);
          if (v.length() > PUZZLE_AIM_RANGE) continue;
          const angle = v.normalize().angleTo(dir);
          if (angle < puzzleAngle) {
            puzzleAngle = angle;
            puzzleTarget = { def, site, stone };
          }
        }
      }
    }
    this.aimPuzzle = puzzleTarget;

    // Curious things are scenery: a sign, a creature, a hook, Momo or a garden
    // spot wins first.
    let curioTarget = null;
    if (!bestPad && !this.aimHook && !this.aimCreature && !this.aimShop && !this.aimGift && !puzzleTarget) {
      curioTarget = this.curioFields.get(this.currentZoneId)?.pick(camPos, dir) ?? null;
    }
    this.aimCurio = curioTarget;

    // A frost bell is a zap target of its own, but only when nothing closer is
    // asking to be looked at.
    let gateTarget = null;
    if (!bestPad && !this.aimHook && !this.aimCreature && !this.aimShop && !this.aimGift && !curioTarget) {
      let gateAngle = 0.22;
      for (const gate of this.gates) {
        if (gate.zoneId !== this.currentZoneId || gate.isOpen || gate.gate.kind !== 'ring') continue;
        const v = gate.bellWorld().sub(camPos);
        const distance = v.length();
        if (distance > 14) continue;
        const angle = v.normalize().angleTo(dir);
        if (angle < gateAngle) {
          gateAngle = angle;
          gateTarget = gate;
        }
      }
    }
    this.aimGate = gateTarget;
    this.hud.setCrosshairHot(!!(bestPad || this.aimCreature || this.aimShop || this.aimHook || this.aimCurio || this.aimGate || this.aimPuzzle));
  }

  /** Switching, and the held trigger that turns the Leafwhisk on. */
  _updateTool(dt) {
    if (this.input.consumeTool()) this._switchTool();
    if (this.tool !== 'whisk') return;
    if (this.input.firingHeld && this.state === 'play' && !this.transitioning) this._suck(dt);
    else this._stopSuck();
  }

  _switchTool() {
    if (this.state !== 'play' || this.transitioning) return;
    this.tool = nextTool(this.tool);
    this._stopSuck();
    this.blaster.setActive(this.tool === 'bolt');
    this.whisk.setActive(this.tool === 'whisk');
    this.whisk.setCalm(reducedMotion());
    this.hud?.setTool(this.tool);
    this.audio?.tool();
    const info = toolInfo(this.tool);
    this.hud?.toast(`${info.icon} ${info.name}`, info.icon);
    if (!this.toolTold) {
      // The first switch is taught out loud; after that the chip is enough.
      this.toolTold = true;
      this.hud?.showBubble(info.line, info.icon);
      this.voice?.say(info.line);
    }
  }

  /** Hold the trigger with the Leafwhisk out: leaves curve to the mouth. */
  _suck(dt) {
    const field = this.curioFields.get(this.currentZoneId);
    const origin = this.camera.position;
    const dir = new THREE.Vector3(0, 0, -1).applyQuaternion(this.camera.quaternion);
    // A leaf drift is a curtain, not a curio: holding the whisk at it sips it.
    const gate = this._gateInSuction(origin, dir);
    if (gate) {
      this.whisk.setActive(true);
      this.audio?.suckStart();
      const load = Math.min(1, 0.3 + gate.progress * 0.7);
      this.audio?.suckSet(load);
      this.whisk.setLevel(load);
      this._gateTick += dt;
      if (this._gateTick > 0.07) {
        this._gateTick = 0;
        for (let i = 0; i < 2; i++) {
          const point = gate.sampleLeaf();
          if (point) this.whisk.emitLeaf(point);
        }
      }
      if (gate.sip(dt)) this._openGate(gate);
      return;
    }

    let target = null;
    let nearest = Infinity;
    for (const item of field?.items ?? []) {
      if (!isGatherType(item.type) || !item.ready) continue;
      const point = field.aimPoint(item, new THREE.Vector3());
      if (!inSuction(point, origin, dir)) continue;
      const distance = origin.distanceTo(point);
      if (distance < nearest) {
        nearest = distance;
        target = item;
      }
    }
    if (!target) {
      this._stopSuck();
      return;
    }
    this.whisk.setActive(true);
    this.audio?.suckStart();
    this.suckTarget = target;
    this.suckHeld += dt * (0.7 + suctionStrength(nearest) * 0.6);
    this.suckTick += dt;
    const load = Math.min(1, 0.3 + this.suckHeld / GATHER_SECONDS);
    this.audio?.suckSet(load);
    this.whisk.setLevel(load);
    if (this.suckTick > 0.07) {
      this.suckTick = 0;
      const kind = target.type;
      for (let i = 0; i < 2; i++) {
        const point = field.siphon(target);
        if (!point) continue;
        if (kind === 'petal') {
          this.whisk.emitPetal(point);
          if (Math.random() < 0.3) this.whisk.emitDust(point);
        } else if (kind === 'dust') {
          this.whisk.emitDust(point);
          if (Math.random() < 0.45) this.whisk.emitDust(point);
        } else if (kind === 'mote') {
          this.whisk.emitMote(point);
          if (Math.random() < 0.4) this.whisk.emitMote(point);
        } else {
          this.whisk.emitLeaf(point);
          if (Math.random() < 0.4) this.whisk.emitDust(point);
        }
      }
    }
    if (gatherDone(this.suckHeld)) this._finishGather(field, target);
  }

  _finishGather(field, item) {
    if (!item || !item.ready) return;
    const family = item.type;
    item.seen = true;
    // One small hello per family per session, however many patches are gathered.
    const reward = familyReward(family, this.greeted);
    this.greeted.add(family);
    field.drain(item);
    this.whisk.popBundle(family);
    this.audio?.pop();
    if (reward > 0) this.addSparkles(reward, true);
    const name = GATHER_NAMES[family] ?? 'bundle';
    this.hud?.toast(`A ${name}!`, { leaf: '🍂', petal: '🌸', dust: '🌾', mote: '✨' }[family] ?? '✨');
    if (reward > 0) {
      const line = CURIO_LINES[family];
      if (line) {
        this.hud?.showBubble(line, '🐣');
        this.voice?.say(line);
      }
    }
    // What was gathered goes into the basket, so it can be given a home.
    if (BUNDLE_KINDS.includes(family)) {
      const had = basketTotal(this.bundles);
      this.bundles[family] = Math.min(BASKET_MAX, this.bundles[family] + 1);
      this.hud?.setBundles(this.bundles);
      this._saveDirty = true;
      if (had === 0 && !this._basketTold) {
        this._basketTold = true;
        const hint = BASKET_HINT[family];
        if (hint) {
          this.schedule(2.1, () => {
            this.hud?.showBubble(hint, '🐣');
            this.voice?.say(hint);
          });
        }
      }
    }
    this.suckHeld = 0;
    this.suckTick = 0;
    this._stopSuck();
  }

  _stopSuck() {
    const wasWorking = this.suckTarget !== null || this.whisk.level > 0;
    this.suckTarget = null;
    this.suckHeld = 0;
    this.whisk.setLevel(0);
    if (wasWorking) this.audio?.suckStop();
    if (this.tool === 'whisk') this.whisk.setActive(true);
  }

  /**
   * Spend one bundle at a garden spot. A full spot or an empty basket is answered
   * with a friendly pointer and nothing is taken or lost.
   */
  _giveGift(slot) {
    if (!slot) return;
    // A full bed hands every further gift to the arbor behind it, whichever
    // family the child happens to have in the basket.
    if (allSpotsFull(this.gifts)) {
      const kind = this.bundles[slot.kind] > 0
        ? slot.kind
        : BUNDLE_KINDS.find((k) => this.bundles[k] > 0) ?? slot.kind;
      this._giveArbor(kind);
      return;
    }
    const result = giveGift(this.bundles, this.gifts, slot.kind);
    if (!result.ok) {
      const line = result.reason === 'full' ? GIFT_FULL[slot.kind] : GIFT_EMPTY[slot.kind];
      if (line) {
        this.hud.showBubble(line, '🐣');
        this.voice?.say(line);
      }
      return;
    }
    this.bundles = result.bundles;
    this.gifts = result.gifts;
    this.garden?.setGifts(this.gifts);
    this.garden?.flourish(slot.kind);
    this.audio?.give(slot.kind);
    this.hud?.setBundles(this.bundles);
    const [text, icon] = GIFT_TOAST[slot.kind] ?? ['Gift planted!', '✨'];
    this.hud?.toast(text, icon);
    const lines = GIFT_LINES[slot.kind] ?? [];
    const line = lines[Math.min(lines.length - 1, Math.max(0, result.stage - 1))];
    if (line) {
      this.hud?.showBubble(line, '🐣');
      this.voice?.say(line);
    }
    // The last spot filling is the one moment the arbor needs explaining.
    if (allSpotsFull(this.gifts) && !this._arborTold) {
      this._arborTold = true;
      this.schedule(2.2, () => {
        this.hud?.showBubble(ARBOR_HINT, '🐣');
        this.voice?.say(ARBOR_HINT);
      });
    }
    this._save();
  }

  /**
   * A gift for the Moon Arbor. It never turns one away: six lights wake it and a
   * moon moth moves in, then each gift is a wish that calls one more firefly.
   */
  _giveArbor(kind) {
    const result = giveArbor(this.bundles, this.arbor, this.wishes, kind);
    if (!result.ok) {
      const line = ARBOR_EMPTY;
      if (line) {
        this.hud?.showBubble(line, '🐣');
        this.voice?.say(line);
      }
      return;
    }
    this.bundles = result.bundles;
    this.arbor = result.arbor;
    this.wishes = result.wishes;
    this.garden?.setArbor(this.arbor, this.wishes);
    this.garden?.arborFlourish();
    // One sound per event: a light keeps its family's chime, the waking gets the
    // arbor's own low swell and a wish gets its rising sparkle.
    if (!result.woke && !result.wish) this.audio?.give(kind);
    this.hud?.setBundles(this.bundles);

    if (result.woke) {
      const [text, icon] = ARBOR_WAKE_TOAST;
      this.hud?.toast(text, icon);
      this.audio?.arbor();
      const line = ARBOR_LINES[ARBOR_MAX - 1];
      this.hud?.showBubble(line, '🐣');
      this.voice?.say(line);
    } else if (result.wish) {
      this._checkHollowUnlock();
      const [text, icon] = WISH_TOAST;
      this.hud?.toast(text, icon);
      this.audio?.wish();
      const line = moonPhase(this.wishes).line;
      this.hud?.showBubble(line, '🐣');
      this.voice?.say(line);
    } else {
      const [text, icon] = ARBOR_TOAST;
      this.hud?.toast(text, icon);
      const line = ARBOR_LINES[Math.min(ARBOR_LINES.length - 1, Math.max(0, result.stage - 1))];
      this.hud?.showBubble(line, '🐣');
      this.voice?.say(line);
    }
    this._save();
  }

  /** The nearest shut leaf drift the whisk is pointed at, if any. */
  _gateInSuction(origin, dir) {
    let best = null;
    let nearest = Infinity;
    for (const gate of this.gates) {
      if (gate.zoneId !== this.currentZoneId || gate.isOpen || gate.gate.kind !== 'drift') continue;
      const point = gate.centerWorld();
      if (!inSuction(point, origin, dir)) continue;
      const distance = origin.distanceTo(point);
      if (distance < nearest) {
        nearest = distance;
        best = gate;
      }
    }
    return best;
  }

  /**
   * A small door opens. It fires once, keeps one chime and one line, and the
   * hollow behind it is a plain walk-in from then on, in this session and every
   * save after it.
   */
  _openGate(gate) {
    if (!gate || gate.isOpen) return false;
    gate.setOpen(true, { animate: !reducedMotion() });
    gate.spot?.setObscured(false);
    this._refreshHollowPrizes();
    this.gatesOpened.add(gate.gate.id);
    this.audio?.chime(2);
    const ring = gate.gate.kind === 'ring';
    this.fx?.burst(gate.centerWorld(), {
      color: ring ? 0xbfe7ff : 0xd7f2a6,
      count: 22,
      speed: 3,
      life: 1,
      size: 0.5,
      gravity: -1.2,
    });
    this.hud?.showBubble(gate.gate.open, ring ? '🔔' : '🍃');
    this.voice?.say(gate.gate.open);
    this._save();
    return true;
  }

  _fire() {
    if (this.transitioning) return;
    if (this.tool === 'whisk') return;
    // Once a Sun Clock turn has begun, the held trigger keeps turning it even
    // after the reticle has swept away from the handle. A press elsewhere does
    // not fire a stray bolt or restart the round.
    if (this.sundial) return;
    // B-14: holding the zap trigger on the Sky Writer is a pen, not a bolt.
    // Nothing is answered by the first press; the trace begins on this frame.
    if (this.aimPuzzle?.def.kind === 'trace') {
      this._beginTrace(this.aimPuzzle.def, this.aimPuzzle.site);
      return;
    }
    // B-15: the held trigger grabs the Sun Clock's handle instead of firing.
    if (this.aimPuzzle?.def.kind === 'sundial') {
      this._beginSundial(this.aimPuzzle.def, this.aimPuzzle.site);
      return;
    }
    if (this.aimHook) {
      this.blaster.fire(this.aimHook.worldPosition.clone(), { type: 'hook', hook: this.aimHook });
      return;
    }
    if (this.aimShop) {
      this.blaster.fire(this.aimShop.momoWorld(), { type: 'momo' });
      return;
    }
    if (this.aimGift) {
      this.blaster.fire(this.aimGift.point.clone(), { type: 'gift', gift: this.aimGift });
      return;
    }
    if (this.aimPad) {
      this.blaster.fire(this.aimPad.group.position.clone(), this.aimPad);
    } else if (this.aimCreature) {
      const target = this.aimCreature.group.position.clone().setY(this.aimCreature.group.position.y + 0.7);
      this.blaster.fire(target, this.aimCreature);
    } else if (this.aimPuzzle) {
      this.blaster.fire(this.aimPuzzle.stone.worldPoint(), {
        type: 'puzzle',
        def: this.aimPuzzle.def,
        site: this.aimPuzzle.site,
        stone: this.aimPuzzle.stone,
      });
    } else if (this.aimCurio) {
      const field = this.curioFields.get(this.currentZoneId);
      const point = field?.aimPoint(this.aimCurio, new THREE.Vector3());
      this.blaster.fire(point ?? null, { type: 'curio', curio: this.aimCurio, field });
    } else if (this.aimGate) {
      this.blaster.fire(this.aimGate.bellWorld(), { type: 'gate', gate: this.aimGate });
    } else {
      this.blaster.fire(null);
    }
  }

  onBoltHit(ref, position) {
    this.fx.burst(position, { color: 0xfff2b0, count: 8, speed: 3, life: 0.5, size: 0.45 });
    if (ref?.type === 'momo') {
      this.openShop();
      return;
    }
    if (ref?.type === 'hook') {
      this._hang(ref.hook);
      return;
    }
    if (ref?.type === 'gift') {
      this._giveGift(ref.gift);
      return;
    }
    if (ref?.type === 'gate') {
      this._openGate(ref.gate);
      return;
    }
    if (ref?.type === 'puzzle') {
      this._answerPuzzle(ref.def, ref.site, ref.stone);
      return;
    }
    if (!ref) return;
    if (ref.type === 'curio') {
      this._hitCurio(ref.field, ref.curio);
      return;
    }
    if (ref.station) {
      ref.station.onPadHit(ref);
      return;
    }
    if (ref.type === 'puff') {
      this._befriend(ref, true);
      return;
    }
    if (ref.type === 'grump') {
      ref.poke();
      this.addSparkles(2, true);
      this.hud.toast('The Grumbleweed giggled away!', '🐛');
    }
  }

  _befriend(creature, byZap) {
    const key = creature.key ?? creature.name;
    if (!creature.scanned) {
      creature.scanned = true;
      this.scannedCreatures.add(key);
      const line = `This is a ${creature.name}. ${creature.fact}`;
      this.hud.showBubble(line, '🐣');
      this.voice.say(line);
      this.hud.toast(`New friend: ${creature.name}`, '💚');
      this.addSparkles(4, true);
      this._save();
    } else if (byZap) {
      this.audio.giggle();
    }
    creature.acknowledge();
    creature.befriended = byZap || creature.befriended;
    const pos = creature.group.position.clone().setY(creature.group.position.y + 1);
    this.fx.burst(pos, { color: 0xffb3d9, count: 14, speed: 3.4, life: 0.9, size: 0.5, gravity: -2 });
  }

  _updateScan(dt) {
    const target = this.creatures.scanTarget;
    if (target && !target.scanned) {
      this.scanTimer += dt;
      if (this.scanTimer > 0.7) {
        this._befriend(target, false);
        this.scanTimer = 0;
      }
    } else {
      this.scanTimer = 0;
    }

    // A listening stone opens to the same patient gaze, if it is close enough.
    const field = this.curioFields.get(this.currentZoneId);
    const stone = this.aimCurio?.type === 'stone' ? this.aimCurio : null;
    if (field && stone && !stone.lit) {
      const point = field.aimPoint(stone, new THREE.Vector3());
      const dist = this.camera.position.distanceTo(point);
      if (curioScanReady('stone', dist, 0)) {
        this.stoneTimer += dt;
        if (this.stoneTimer > 0.7) {
          this.stoneTimer = 0;
          this._listenStone(field, stone);
        }
        return;
      }
    }
    this.stoneTimer = 0;
  }

  /** A zap lands on curious scenery: scatter, ring, or nothing at all. */
  _hitCurio(field, item) {
    const result = field?.zap(item);
    if (!result) return;
    if (result.type === 'crystal' || result.type === 'mote') this.audio?.crystal();
    else this.audio?.rustle();
    const reward = curioReward(result.type, !result.first);
    if (reward > 0) {
      this.addSparkles(reward, true);
      const praise = {
        leaf: ['Leaves everywhere!', '🍂'],
        petal: ['Petal puff!', '🌸'],
        dust: ['Dust puff!', '🌾'],
        mote: ['Mote sparkle!', '✨'],
        crystal: ['Crystal song!', '💎'],
      }[result.type] ?? ['It sparkles!', '✨'];
      this.hud?.toast(praise[0], praise[1]);
      const line = CURIO_LINES[result.type];
      if (line) {
        this.hud?.showBubble(line, '🐣');
        this.voice?.say(line);
      }
    } else {
      this.hud?.toast(CURIO_AGAIN[result.type] ?? 'It hums softly.', '🍃');
    }
  }

  /** A listening stone tells a true little fact, as often as a child asks. */
  _listenStone(field, stone) {
    const result = field?.scan(stone);
    if (!result) return;
    const fact = stoneFact(stone.id);
    this.audio?.scan();
    this.audio?.chime(3);
    this.hud?.showBubble(fact, '🪨');
    this.voice?.say(fact);
    if (result.first) this.addSparkles(CURIO_SPARKLES.stone, true);
  }

  /** Walk near a hidden hollow and it is yours. No button, no question. */
  _updateSecrets(dt, time) {
    this.pickupStreakTimer = Math.max(0, this.pickupStreakTimer - dt);
    if (this.pickupStreakTimer === 0) this.pickupStreak = 0;
    for (const gate of this.gates) {
      if (gate.zoneId !== this.currentZoneId) continue;
      gate.update(dt, time, this.camera.position);
      // Pip says the one thing a non-reading child needs: which tool the door
      // wants. Once per gate per session, and never again once it is open.
      if (!gate.isOpen && this.state === 'play' && gate.distanceTo(this.player.position) < 7
        && !this._gateTold.has(gate.gate.id)) {
        this._gateTold.add(gate.gate.id);
        this.hud?.showBubble(gate.gate.teach, '🐣');
        this.voice?.say(gate.gate.teach);
      }
    }
    for (const spot of this.secretSpots) {
      if (spot.zoneId !== this.currentZoneId) continue;
      // A shut gate keeps its hollow asleep and out of sight.
      if (spot.gate && !spot.gate.isOpen) continue;
      spot.update(dt, time, this.camera.position);
      if (!spot.found && this.state === 'play' && spot.distanceTo(this.player.position) < 2.1) {
        this._findSecret(spot);
      }
    }
    this.discoveryShelf?.update(dt, time);
    this.cairns.get(this.currentZoneId)?.update(dt, time);
  }

  _findSecret(spot) {
    const result = discover(this.secrets, spot.secret.id);
    if (!result.ok) return false;
    this.secrets = result.found;
    spot.take();
    const secret = result.secret;
    const pos = spot.group.position.clone().setY(spot.group.position.y + 0.4);
    this.fx?.burst(pos, { color: secret.color, count: 26, speed: 4.2, life: 1.1, size: 0.55, gravity: -1.6 });
    this.fx?.burst(pos, { color: 0xfff2b0, count: 12, speed: 1.6, life: 1.4, size: 0.8, gravity: 0.4 });
    this.audio?.star();
    this.addSparkles(secret.sparkles, false);
    const status = collectionStatus(this.secrets);
    this.hud?.setDiscoveries(status.count, status.total);
    this.hud?.showBanner(secret.name, 'A hidden treasure!', 3600);
    this.hud?.showBubble(secret.hidden, '🐣');
    this.voice?.say(secret.hidden);
    this.companion?.celebrate();
    this.discoveryShelf?.refresh(this.secrets);
    this.cairns.get(spot.zoneId)?.refresh(this.secrets);
    const bloomBefore = this.hubGrowth?.bloom ?? null;
    this.hubGrowth?.refresh(this.secrets, this.grottoTaken);
    this._celebrateGrowth(bloomBefore);
    this._save();
    if (status.complete) {
      this.hud?.showHint('Every keepsake is home! The grotto behind the Star Tree is awake.', 5200);
      this.schedule(6, () => this.hud?.showBubble('The grotto behind my tree is glowing! Follow the lanterns.', '🌙'));
    }
    return true;
  }

  /**
   * The hub grew because of this find: a soft flourish at the new thing, a chime
   * of its own, and Pip naming what changed. Read from the same `hubBloom` data
   * the world renders from, so words and geometry cannot disagree. Returns the
   * change, or null when the find did not grow anything.
   */
  _celebrateGrowth(before) {
    const growth = this.hubGrowth;
    if (!growth || !before || !growth.bloom) return null;
    const change = growthChange(before, growth.bloom);
    if (!change) return null;
    const reduced = reducedMotion();
    growth.flourish(change, {
      reduced,
      burst: (point, colour) => this.fx?.burst(point, {
        color: colour,
        count: reduced ? 6 : 20,
        speed: reduced ? 0.9 : 1.5,
        life: 1.25,
        size: 0.34,
        gravity: 0.55,
      }),
    });
    this.audio?.grow(change.stageIndex);
    // Waking the grotto has its own announcement; do not say it twice.
    if (change.kinds[0]?.kind === 'grotto') {
      this._lastGrowth = change;
      return change;
    }
    // The keepsake has its own spoken line first; the hub answers just after.
    this.schedule(1.9, () => {
      this.hud?.showBubble(change.line, '🌱');
      this.voice?.say(change.line);
    });
    this._lastGrowth = change;
    return change;
  }

  /** The hub's grotto: whisper while it sleeps, treasure once it is awake. */
  _updateGrotto(dt, time) {
    const growth = this.hubGrowth;
    if (!growth) return;
    growth.update(dt, time);
    if (this.currentZoneId !== 'meadow' || this.state !== 'play') return;
    growth.constrain(this.player.position, (line) => {
      if (!line) return;
      this.hud?.showBubble(line, '🌙');
      this.voice?.say(line);
    }, time);
    if (!this._grottoTold && grottoLoot({ found: this.secrets, taken: this.grottoTaken }).open) {
      const d = Math.hypot(this.player.position.x - growth.grottoCenter.x, this.player.position.z - growth.grottoCenter.z);
      if (d < 14) {
        this._grottoTold = true;
        this.hud?.showBubble('You woke the grotto! There is something in the chest.', '🌙');
        this.voice?.say('You woke the grotto! There is something in the chest.');
      }
    }
    if (growth.atChest(this.player.position)) this._collectGrotto();
  }

  _collectGrotto() {
    const loot = grottoLoot({ found: this.secrets, taken: this.grottoTaken });
    if (!loot.canTake) return false;
    this.grottoTaken = true;
    this.hubGrowth?.takeChest();
    this.addSparkles(loot.sparkles, false);
    this.fx?.burst(this.hubGrowth.chestWorld, { color: 0xfff2b0, count: 30, speed: 3.4, life: 1.3, size: 0.6, gravity: -1.2 });
    this.fx?.burst(this.hubGrowth.chestWorld, { color: 0xffc0d8, count: 14, speed: 1.8, life: 1.5, size: 0.7, gravity: 0.3 });
    this.audio?.star();
    this.hud?.showBanner('Moonwell Treasure', `${loot.sparkles} sparkles!`, 4000);
    this.hubGrowth?.flourishAt(this.hubGrowth.chestWorld, {
      reduced: reducedMotion(),
      colour: 0xfff2b0,
      object: this.hubGrowth.chest,
      burst: (point, colour) => this.fx?.burst(point, { color: colour, count: 14, speed: 2.2, life: 1.1, size: 0.55, gravity: -0.9 }),
    });
    this.audio?.grow(5);
    this.hud?.showBubble(loot.line, '🌙');
    this.voice?.say(loot.line);
    this.companion?.celebrate();
    this._save();
    return true;
  }

  /** A prize hides while its fern door is shut, and forever once taken. */
  _refreshHollowPrizes() {
    for (const [id, prize] of this.hollowPrizes) {
      const taken = this.hollowLoot.includes(id);
      const blocked = prize.loot.gate && !this.gatesOpened.has(prize.loot.gate);
      prize.item.visible = !taken && !blocked;
      prize.glow.visible = !taken;
      prize.glow.material.opacity = taken ? 0.04 : blocked ? 0.14 : 0.26;
    }
  }

  /** Walk up to a prize in the hollow and it is yours. */
  _updateHollow(dt, time) {
    if (this.currentZoneId !== HOLLOW.zone) return;
    for (const [id, prize] of this.hollowPrizes) {
      if (this.hollowLoot.includes(id)) continue;
      const loot = prize.loot;
      if (loot.gate && !this.gatesOpened.has(loot.gate)) continue;
      // The prize hangs inside the island group, so measure in that island's
      // own space rather than against world coordinates.
      const origin = this.islands.get(this.currentZoneId).zone.origin;
      const point = prize.group.position;
      if (Math.hypot(this.player.position.x - origin.x - point.x, this.player.position.z - origin.z - point.z) < 2.1) {
        this._takeHollowLoot(loot);
      }
    }
    void dt;
    void time;
  }

  _takeHollowLoot(loot) {
    if (this.hollowLoot.includes(loot.id)) return false;
    this.hollowLoot.push(loot.id);
    const prize = this.hollowPrizes.get(loot.id);
    if (prize) {
      prize.item.visible = false;
      this.fx?.burst(prize.group.position.clone().setY(prize.group.position.y + 0.7), {
        color: loot.colour,
        count: 24,
        speed: 3.4,
        life: 1.2,
        size: 0.55,
        gravity: -1.3,
      });
    }
    this.audio?.star();
    this.addSparkles(loot.sparkles, false);
    this.hud?.showBanner(loot.name, 'A hidden treasure!', 3600);
    this.hud?.showBubble(loot.line, '🌙');
    this.voice?.say(loot.line);
    this.companion?.celebrate();
    this._save();
    return true;
  }

  // ------------------------------------------------------------- puzzles ----

  /** The level this puzzle asks for, from its own subject's record. */
  _puzzleLevel(def, progress = 0) {
    // The Storykeeper's Tree mixes letters, words and numbers on one slate.
    // Its current page, not the whole tree, owns the adaptive record.
    const subject = def.kind === 'lesson'
      ? def.rounds?.[progress]?.subject ?? def.subject
      : def.subject;
    return levelFor(this.learning, subject, this.difficulty[subject]);
  }

  _updatePuzzles(dt, time) {
    const calm = reducedMotion();
    const zone = this.islands.get(this.currentZoneId)?.zone;
    if (!zone) return;
    for (const def of puzzlesInZone(zone.id)) {
      const lock = this.puzzleRetryLock.get(def.id) ?? 0;
      if (lock > 0) this.puzzleRetryLock.set(def.id, Math.max(0, lock - dt));
      const site = this.puzzleSites.get(def.id);
      if (!site) continue;
      site.update(dt, time, this.camera, calm, this.player.position);
      if (this.solvedPuzzles.has(def.id)) {
        // A solved Sun Clock keeps its handle live so the three suns can be
        // played again; the gate is already open and no reward is paid twice.
        site.setReady(!!def.replayable);
        continue;
      }
      // A shut curtain is a real barrier: its hedge ring/valves keep a child
      // outside the pocket until the word or sum is answered.
      const fixed = site.blockPlayer?.(this.player.position);
      if (fixed) {
        this.player.position.x = fixed.x;
        this.player.position.z = fixed.z;
      }
      const d = Math.hypot(
        this.player.position.x - (zone.origin.x + def.at.x),
        this.player.position.z - (zone.origin.z + def.at.z)
      );
      site.setReady(d < PUZZLE_WAKE_RADIUS + 8);
      // A lesson page can be left half-finished. Keep the standing stones on the
      // page the answer logic is using, so walking away and back never shows
      // page one for a page-three answer. setRound is skipped while unchanged
      // because it repaints every glyph texture.
      if (def.kind === 'lesson' && !this.solvedPuzzles.has(def.id)) {
        const page = Math.max(0, Math.min(def.rounds.length - 1, this.puzzleProgress.get(def.id) ?? 0));
        if (site.roundIndex !== page) site.setRound?.(page);
      }
      if (d < PUZZLE_WAKE_RADIUS && !this._puzzleTold.has(def.id)) this._teachPuzzle(def, site);
    }
  }

  /**
   * The only invitation is Pip, once, when the child is close enough to see the
   * stones. No marker, no arrow, no floating question.
   */
  _teachPuzzle(def, site) {
    this._puzzleTold.add(def.id);
    site.setReady(true);
    this.audio.chime(2);
    this.hud.showBubble(def.instruction, def.icon);
    this.voice.say(def.instruction);
    this.fx?.burst(site.centerWorld(), { color: 0xffe6b0, count: 12, speed: 1.5, life: 0.9, size: 0.4 });
    if (def.kind === 'sound') {
      this.timers.push({ t: 2.3, fn: () => this.audio.creatureCall(def.call) });
    }
    if (def.kind === 'pattern' && def.sequence) {
      // Three rising notes mirror the three shapes a child must enter.
      def.sequence.forEach((_, i) => {
        this.timers.push({ t: 2.1 + i * 0.55, fn: () => this.audio.chime(i) });
      });
    }
    // The counting families speak their whole run after the instruction, so a
    // child hears sixteen…twenty before choosing. The blend arch does the same
    // with its phonemes, and never before Pip has finished the explaining line.
    if (['blend', 'crossing', 'skip', 'groups', 'next'].includes(def.kind) && def.sequence) this._demoSounds(def);
    if (def.kind === 'measure') this._demoMeasure(def, site);
    if (def.kind === 'rhythm') this._demoRhythm(def, site);
    if (def.kind === 'trace') this._demoTrace(def, site, 0);
    if (def.kind === 'lesson') this._firstLessonPage(def, site);
    if (def.kind === 'sundial') site.setRound?.(0);
  }

  /**
   * B-17's demonstration: speak the instruction, then light the step stones in
   * each gap, one at a time. The child sees three steps and five steps before
   * touching a plank, and the chimes arrive only after Pip has stopped talking.
   */
  _demoMeasure(def, site) {
    let tries = 0;
    const play = () => {
      if (this.voice.busy && (tries += 1) < 10) {
        this.timers.push({ t: 1.1, fn: play });
        return;
      }
      let i = 0;
      for (const gap of def.gapSteps ?? []) {
        for (let s = 0; s < gap; s += 1) {
          const index = i;
          this.timers.push({
            t: 0.15 + index * 0.28,
            fn: () => {
              site.pulseGap?.(index);
              this.audio.chime(index % 5);
            },
          });
          i += 1;
        }
      }
    };
    this.timers.push({ t: 1.1, fn: play });
  }

  /**
   * B-13's demonstration: after Pip's instruction, speak the round's one-line
   * invitation, wait for that clip to finish, then play the pattern on the
   * drums while the matching carved beats light in order. Inputs are ignored
   * (never counted wrong) until the last beat has sounded. The second round is
   * demonstrated the same way as soon as the first is copied.
   */
  _demoRhythm(def, site, roundIndex = null) {
    const progress = this.puzzleProgress.get(def.id) ?? 0;
    const info = rhythmRound(progress);
    const index = roundIndex ?? info.index;
    const round = def.rounds?.[index];
    if (!round || this.solvedPuzzles.has(def.id)) return;
    site.setRound(index);
    site.applyStep(0);
    this.puzzleDemoLock.set(def.id, true);

    let speakTries = 0;
    let playTries = 0;
    const speak = () => {
      // A missing/broken voice must never hold the demo lock forever. The cap
      // is generous (about eight seconds) but finite; the visual beat demo
      // still runs even if the device has no speech at all.
      if (this.voice.busy && (speakTries += 1) < 12) {
        this.timers.push({ t: 0.7, fn: speak });
        return;
      }
      this.hud.showBubble(round.line, def.icon);
      this.voice.say(round.line);
      this.timers.push({ t: 0.5, fn: play });
    };

    const play = () => {
      if (this.voice.busy && (playTries += 1) < 12) {
        this.timers.push({ t: 0.55, fn: play });
        return;
      }
      round.beats.forEach((beat, i) => {
        this.timers.push({
          t: 0.25 + i * 0.62,
          fn: () => {
            if (this.solvedPuzzles.has(def.id)) return;
            site.pulseBeat(i);
            this.audio.rhythmBeat(beat);
          },
        });
      });
      const finish = 0.25 + round.beats.length * 0.62 + 0.18;
      this.timers.push({
        t: finish,
        fn: () => {
          if (this.solvedPuzzles.has(def.id)) return;
          this.puzzleDemoLock.set(def.id, false);
          site.setReady(true);
        },
      });
    };

    // The first invitation waits for the instruction already being spoken; the
    // second arrives only after the first round has been completed.
    this.timers.push({ t: 0.9, fn: speak });
  }

  /**
   * B-14's silent writing demonstration. Pip's instruction has already named
   * the letter and its direction; this draws the letter stroke by stroke on the
   * slate, with a travelling pen, then says the short "your turn" line. The
   * second letter speaks its own line first. Nothing is accepted while it
   * draws, and nothing is counted wrong.
   */
  _demoTrace(def, site, index = 0) {
    if (!def || !site || this.solvedPuzzles.has(def.id)) return;
    const round = def.rounds?.[index];
    if (!round) return;
    this._clearTrace();
    this.puzzleDemoLock.set(def.id, true);
    site.setRound?.(index);
    site.traceArt?.setLetter(index);
    const start = () => {
      if (this.state !== 'play' || this.solvedPuzzles.has(def.id)) return;
      if (index > 0) {
        this.hud.showBubble(round.line, def.icon);
        this.voice.say(round.line, {
          interrupt: true,
          onEnd: () => this.timers.push({ t: 0.3, fn: () => this._beginTraceDemo(def, site, index) }),
        });
      } else {
        this._beginTraceDemo(def, site, index);
      }
    };
    let tries = 0;
    const waitForVoice = () => {
      if (this.voice.busy && (tries += 1) < 18) {
        this.timers.push({ t: 0.55, fn: waitForVoice });
        return;
      }
      start();
    };
    this.timers.push({ t: index > 0 ? 0.2 : 0.8, fn: waitForVoice });
  }

  _beginTraceDemo(def, site, index = 0) {
    if (this.state !== 'play' || this.solvedPuzzles.has(def.id)) return;
    const round = def.rounds?.[index];
    if (!round) return;
    this.traceDemo = { def, site, index, stroke: 0, t: 0, wait: 0.2 };
  }

  _updateTraceDemo(dt) {
    const demo = this.traceDemo;
    if (!demo) return;
    const round = demo.def.rounds?.[demo.index];
    if (!round || this.solvedPuzzles.has(demo.def.id) || this.state !== 'play') {
      this._clearTrace();
      return;
    }
    demo.wait = Math.max(0, demo.wait - dt);
    if (demo.wait > 0) return;
    if (demo.stroke >= round.strokes.length) {
      demo.site.traceArt?.clearDemo();
      this.puzzleDemoLock.set(demo.def.id, false);
      this.traceDemo = null;
      this.hud.showBubble(round.turn, demo.def.icon);
      this.voice.say(round.turn);
      return;
    }
    demo.t = Math.min(0.85, demo.t + dt);
    const amount = demo.t / 0.85;
    demo.site.traceArt?.setDemo(demo.stroke, amount);
    if (amount >= 1) {
      demo.stroke += 1;
      demo.t = 0;
      demo.wait = 0.16;
      this.audio.chime(Math.min(4, demo.stroke + 1));
    }
  }

  /**
   * B-18: the first page is spoken only after Pip has finished explaining the
   * tree. It is a question, not a demonstration that gives the answer away.
   */
  _firstLessonPage(def, site) {
    if (this.state !== 'play' || this.solvedPuzzles.has(def.id)) return;
    // Resume the page the child has reached. Showing page one while the answer
    // logic expects page N would make a half-finished tree impossible to solve.
    const progress = Math.max(0, Math.min(def.rounds.length - 1, this.puzzleProgress.get(def.id) ?? 0));
    const round = def.rounds?.[progress];
    if (!round) return;
    site.setRound?.(progress);
    let tries = 0;
    const ask = () => {
      if (this.state !== 'play' || this.solvedPuzzles.has(def.id)) return;
      // The page may have turned while this invitation waited for the voice.
      // Never let the old question overwrite the new page's caption.
      if ((this.puzzleProgress.get(def.id) ?? 0) !== progress) return;
      if (this.voice.busy && (tries += 1) < 20) {
        this.timers.push({ t: 0.55, fn: ask });
        return;
      }
      this.hud.showBubble(round.line, def.icon);
      this.voice.say(round.line);
    };
    this.timers.push({ t: 1.2, fn: ask });
  }

  /**
   * B-14: start or resume a trace on the aimed slate. The same held trigger
   * across keyboard, mouse, controller and touch samples the same camera ray.
   */
  _beginTrace(def, site) {
    if (!def || !site || this.solvedPuzzles.has(def.id)) return false;
    if (this.puzzleDemoLock.get(def.id)) return false;
    if (this.trace?.def.id === def.id) return true;
    const done = Math.max(0, Math.min(def.rounds.length - 1, this.puzzleProgress.get(def.id) ?? 0));
    this.trace = { def, site, state: createTraceState(done), hintCooldown: 0 };
    site.setRound?.(done);
    site.traceArt?.setLetter(done);
    site.traceArt?.setState(this.trace.state);
    this.audio.traceMark(0);
    this.hud.showBubble(def.rounds[done].turn, def.icon);
    return true;
  }

  _updateTrace(dt) {
    if (this.traceDemo) {
      this._updateTraceDemo(dt);
      return;
    }
    const trace = this.trace;
    if (!trace) return;
    if (this.state !== 'play' || this.solvedPuzzles.has(trace.def.id)) {
      this._clearTrace();
      return;
    }
    trace.hintCooldown = Math.max(0, trace.hintCooldown - dt);
    const zone = this.currentData?.zone;
    if (zone) {
      const px = zone.origin.x + trace.def.at.x;
      const pz = zone.origin.z + trace.def.at.z;
      if (Math.hypot(this.player.position.x - px, this.player.position.z - pz) > 12) {
        this._clearTrace();
        return;
      }
    }
    const held = !!this.input.traceHeld;
    if (!held) {
      if (trace.state.started || trace.state.strokeDone) {
        const released = traceRelease(trace.state);
        trace.site.traceArt?.setState(trace.state);
        trace.site.traceArt?.setPen(null, false);
        if (released.letterDone) this._finishTraceLetter(trace);
      }
      return;
    }
    const point = trace.site.tracePoint?.(this.camera);
    if (!point) {
      trace.site.traceArt?.setPen(null, false);
      return;
    }
    const sample = traceSample(trace.state, point);
    trace.site.traceArt?.setState(trace.state);
    trace.site.traceArt?.setPen(point, true);
    if (sample.wrongDirection && trace.hintCooldown <= 0) {
      trace.hintCooldown = 4;
      const round = trace.def.rounds[trace.state.index];
      if (round?.hint) {
        this.hud.showBubble(round.hint, trace.def.icon);
        this.voice.say(round.hint, { interrupt: true });
      }
      trace.site.traceArt?.flashWrong();
      this.audio.traceSlip();
    }
    if (sample.strokeDone) this.audio.traceMark(trace.state.strokeIndex + 1);
  }

  _finishTraceLetter(trace) {
    if (!trace || this.solvedPuzzles.has(trace.def.id)) return;
    const completed = (this.puzzleProgress.get(trace.def.id) ?? 0) + 1;
    this.puzzleProgress.set(trace.def.id, completed);
    trace.site.applyStep?.(completed);
    trace.site.traceArt?.setState(trace.state);
    this.audio.correct();
    this.companion?.celebrate();
    this.fx?.burst(trace.site.centerWorld(), 0xffe6b0, 18);
    this.trace = null;
    if (completed >= trace.def.rounds.length) {
      trace.site.traceArt?.setSolved();
      this._solvePuzzle(trace.def, trace.site);
      return;
    }
    const round = trace.def.rounds[completed - 1];
    // The next call is a demonstration, not a punishable input window. Lock
    // before the success line finishes so a tap cannot start the next letter
    // underneath the demonstration that is about to draw it.
    this.puzzleDemoLock.set(trace.def.id, true);
    this.hud.showBubble(round.success, trace.def.icon);
    this.voice.say(round.success, { interrupt: true });
    this.timers.push({ t: 1.3, fn: () => this._demoTrace(trace.def, trace.site, completed) });
  }

  _clearTrace() {
    if (this.trace) this.puzzleDemoLock.delete(this.trace.def.id);
    if (this.traceDemo) this.puzzleDemoLock.delete(this.traceDemo.def.id);
    this.trace = null;
    this.traceDemo = null;
  }

  /**
   * B-15: grab the Sun Clock's handle. The same held zap trigger used by the
   * Sky Writer turns the shadow; no new control is introduced. A solved clock
   * is replayable, but its practice run never calls `_solvePuzzle` again.
   */
  _beginSundial(def, site) {
    if (!def || !site || this.sundial?.def.id === def.id) return !!this.sundial;
    const practice = this.solvedPuzzles.has(def.id);
    const progress = practice ? 0 : Math.max(0, Math.min(def.rounds.length - 1, this.puzzleProgress.get(def.id) ?? 0));
    const round = sundialRound(progress);
    const start = round.angle > 0 ? round.angle - 1.15 : round.angle + 1.15;
    this.sundial = { def, site, practice, progress, angle: start, dwell: 0, hold: 0, hintCooldown: 0 };
    site.setRound?.(progress);
    site.setShadow?.(start);
    this.audio?.sunTurn?.(start);
    const line = practice ? def.replay : round.line;
    this.hud.showBubble(line, def.icon);
    this.voice.say(line, { interrupt: true });
    return true;
  }

  _updateSundial(dt) {
    const s = this.sundial;
    if (!s) return;
    if (this.state !== 'play' || (this.solvedPuzzles.has(s.def.id) && !s.def.replayable)) {
      this._clearSundial();
      return;
    }
    const zone = this.currentData?.zone;
    if (zone) {
      const px = zone.origin.x + s.def.at.x;
      const pz = zone.origin.z + s.def.at.z;
      if (Math.hypot(this.player.position.x - px, this.player.position.z - pz) > 14) {
        this._clearSundial();
        return;
      }
    }
    s.hintCooldown = Math.max(0, s.hintCooldown - dt);
    if (!this.input.traceHeld) {
      s.dwell = 0;
      s.hold = 0;
      return;
    }
    const point = s.site.dialPoint?.(this.camera);
    if (!point) {
      s.dwell = 0;
      return;
    }
    const angle = shadowAngleFromPoint(point);
    if (angle === null) return;
    const previous = s.angle;
    s.angle = angle;
    s.site.setShadow?.(angle);
    s.turnClock = Math.max(0, (s.turnClock ?? 0) - dt);
    if (Math.abs(angle - previous) > 0.045 && s.turnClock <= 0) {
      s.turnClock = 0.17;
      this.audio?.sunTurn?.(angle);
    }
    const round = sundialRound(s.progress);
    if (sundialSeat(angle, round.angle)) {
      s.dwell += dt;
      if (s.dwell >= SUNDIAL_DWELL) this._advanceSundial();
      return;
    }
    s.dwell = 0;
    s.hold += dt;
    if (s.hold > 1.6 && s.hintCooldown <= 0) {
      s.hintCooldown = 4;
      this.audio?.sunTurn?.(angle);
      this.hud.showBubble(round.hint, s.def.icon);
      this.voice.say(round.hint, { interrupt: true });
    }
  }

  _advanceSundial() {
    const s = this.sundial;
    if (!s) return;
    const round = sundialRound(s.progress);
    this.audio?.sunSeal?.();
    this.fx?.burst(s.site.centerWorld(), { color: 0xffe6b0, count: 14, speed: 2.2, life: 0.8, size: 0.36 });
    const next = s.progress + 1;
    if (s.practice) {
      s.dwell = 0;
      s.hold = 0;
      if (next >= s.def.rounds.length) {
        s.progress = 0;
        s.angle = sundialRound(0).angle + 1.15;
        s.site.setRound?.(0);
        s.site.setShadow?.(s.angle);
        this.hud.showBubble(s.def.replaySuccess, s.def.icon);
        this.voice.say(s.def.replaySuccess, { interrupt: true });
        this.audio?.star?.();
        return;
      }
      s.progress = next;
      s.site.setRound?.(next);
      this.hud.showBubble(round.success, s.def.icon);
      this.voice.say(round.success, { interrupt: true });
      this.timers.push({ t: 1.2, fn: () => {
        if (this.sundial !== s) return;
        const ask = sundialRound(s.progress);
        this.hud.showBubble(ask.line, s.def.icon);
        this.voice.say(ask.line, { interrupt: true });
      } });
      return;
    }
    if (next >= s.def.rounds.length) {
      this._clearSundial();
      this._solvePuzzle(s.def, s.site);
      return;
    }
    s.progress = next;
    s.dwell = 0;
    s.hold = 0;
    this.puzzleProgress.set(s.def.id, next);
    s.site.setRound?.(next);
    this.hud.showBubble(round.success, s.def.icon);
    this.voice.say(round.success, { interrupt: true });
    this.timers.push({ t: 1.2, fn: () => {
      if (this.sundial !== s) return;
      const ask = sundialRound(s.progress);
      this.hud.showBubble(ask.line, s.def.icon);
      this.voice.say(ask.line, { interrupt: true });
    } });
  }

  _clearSundial() {
    this.sundial = null;
  }

  /** The terrace reward is a place and a named thing, not another score. */
  _updateSunstoneDiscovery() {
    if (this._sunstoneTold || this.state !== 'play' || !this.solvedPuzzles.has(SUNDIAL_ID)) return;
    const site = this.puzzleSites.get(SUNDIAL_ID);
    const point = site?.sunstonePoint?.();
    if (!point || point.distanceTo(this.player.position) > 3.2) return;
    this._sunstoneTold = true;
    const def = puzzlesInZone('meadow').find((p) => p.id === SUNDIAL_ID);
    const line = def?.discovery;
    if (!line) return;
    this.hud.showBanner('The Sunstone', 'Warm from a whole day of sunshine', 3800);
    this.hud.showBubble(line, '☀️');
    this.voice.say(line, { interrupt: true });
    this.audio?.star?.();
    this.fx?.burst(point.clone().setY(point.y + 0.4), { color: 0xffe6b0, count: 22, speed: 2.6, life: 1.1, size: 0.45, gravity: -0.6 });
  }

  /**
   * The demonstration for a blending arch: the three sounds, one after
   * another, after Pip has finished the spoken instruction. Waiting on
   * `voice.busy` instead of a guessed duration means the demonstration never
   * cuts off the sentence that explains it.
   */
  _demoSounds(def) {
    // The counting cairn demonstrates its rule by asking its first question
    // once Pip has finished explaining — the sentence itself says the starting
    // number, so the child hears the prompt before touching a stone.
    if (def.kind === 'next') {
      const line = def.rounds?.[0]?.line;
      if (!line) return;
      let asked = 0;
      const ask = () => {
        if (this.voice.busy && (asked += 1) < 8) {
          this.timers.push({ t: 1.3, fn: ask });
          return;
        }
        this.hud.showBubble(line, def.icon);
        this.voice.say(line);
      };
      this.timers.push({ t: 1.2, fn: ask });
      return;
    }
    const speak = ['crossing', 'skip', 'groups'].includes(def.kind) ? countWord : phonemeSay;
    const sounds = (def.sequence ?? []).map((id) => speak(id)).filter(Boolean);
    if (!sounds.length) return;
    let tries = 0;
    const play = () => {
      if (this.voice.busy && (tries += 1) < 8) {
        this.timers.push({ t: 1.3, fn: play });
        return;
      }
      sounds.forEach((text, i) => {
        this.timers.push({ t: 0.2 + i * 0.9, fn: () => this.voice.say(text, { interrupt: true }) });
      });
    };
    this.timers.push({ t: 1.2, fn: play });
  }

  _answerPuzzle(def, site, stone) {
    if (!def || !site || !stone || this.solvedPuzzles.has(def.id)) return false;
    // A trace slate is never a discrete answer. Its bolt path starts a pen;
    // a stray hit must not solve or penalise the letter.
    if (def.kind === 'trace') return false;
    // A stone already placed in the cairn's stair is part of the answer, not a
    // miss: tapping it again simply says its number and never costs a round.
    if (def.kind === 'next' && stone.state === 'correct') {
      const said = countWord(stone.id);
      if (said) this.voice.say(said, { interrupt: true });
      return false;
    }
    // A plank already seated in the bridge is a finished measurement. Tapping
    // it again names its length without taking a retry or unseating it.
    if (def.kind === 'measure' && stone.state === 'correct') {
      const said = plankLine(stone.choice?.steps);
      if (said) {
        this.hud.showBubble(said, def.icon);
        this.voice.say(said, { interrupt: true });
      }
      return false;
    }
    // A rhythm demo is a performance. Taps while it plays are simply not a
    // turn: they never cost a retry, and the child can copy the last beat the
    // moment the demo finishes. The story tree has the same brief lock while
    // the next page is being turned, so a tap cannot answer a page not shown.
    if (['rhythm', 'lesson'].includes(def.kind) && this.puzzleDemoLock.get(def.id)) return false;
    if ((this.puzzleRetryLock.get(def.id) ?? 0) > 0 || ['wrong', 'dim', 'sleep'].includes(stone.state)) return false;
    if (def.kind === 'rhythm') return this._answerRhythm(def, site, stone);
    if (def.kind === 'lesson') return this._answerLesson(def, site, stone);
    if (def.sequence?.length) return this._answerPattern(def, site, stone);
    if (isCorrect(def, stone.id)) {
      this._solvePuzzle(def, site);
      return true;
    }
    this._wrongPuzzle(def, site, stone, 0);
    return false;
  }

  /**
   * B-18: one story page at a time. A correct stone turns the page and lights
   * its lantern. The next question waits for the page-turn line to finish, so
   * two spoken sentences never overlap. Progress is never taken back.
   */
  _answerLesson(def, site, stone) {
    const progress = this.puzzleProgress.get(def.id) ?? 0;
    const round = def.rounds?.[progress];
    if (!round) return false;
    if (stone.id !== round.answer) {
      this._wrongPuzzle(def, site, stone, progress);
      return false;
    }
    const next = progress + 1;
    const misses = this.puzzleRoundMisses.get(def.id) ?? 0;
    this.learning = recordAttempt(this.learning, round.subject, { misses });
    this.puzzleRoundMisses.set(def.id, 0);
    this.puzzleProgress.set(def.id, next);
    // A hint queued by a wrong answer on the old page must not fire after the
    // page turns and overwrite the new question. Bumping the epoch retires
    // every pending retry/hint closure for this tree; it never takes a page
    // back or costs a sparkle.
    this.puzzleRetryEpoch.set(def.id, (this.puzzleRetryEpoch.get(def.id) ?? 0) + 1);
    this.puzzleRetryLock.delete(def.id);
    site.applyStep?.(next);
    stone.setState('correct');
    this.audio.chime(Math.min(4, next));
    this.fx?.burst(stone.worldPoint(), { color: 0xffe6b0, count: 12, speed: 2.2, life: 0.8, size: 0.35 });
    if (next >= def.rounds.length) {
      this._solvePuzzle(def, site);
      return true;
    }
    this.puzzleDemoLock.set(def.id, true);
    this.hud.showBubble(round.success, def.icon);
    this.voice.say(round.success, { interrupt: true });
    this.timers.push({ t: 1.2, fn: () => this._nextLessonPage(def, site, next) });
    return true;
  }

  _nextLessonPage(def, site, index) {
    if (this.state !== 'play' || this.solvedPuzzles.has(def.id)) return;
    const round = def.rounds?.[index];
    if (!round) return;
    let tries = 0;
    const turn = () => {
      if (this.state !== 'play' || this.solvedPuzzles.has(def.id)) return;
      // A stale page-turn must not replace a page the child already advanced.
      if ((this.puzzleProgress.get(def.id) ?? 0) !== index) return;
      if (this.voice.busy && (tries += 1) < 20) {
        this.timers.push({ t: 0.55, fn: turn });
        return;
      }
      site.setRound?.(index);
      this.puzzleDemoLock.delete(def.id);
      this.hud.showBubble(round.line, def.icon);
      this.voice.say(round.line, { interrupt: true });
    };
    this.timers.push({ t: 0.4, fn: turn });
  }

  /**
   * B-13: a beat, not a shape. The current round's sequence is copied one drum
   * at a time; the completed row stays lit until the round's short celebration,
   * then the next rhythm is demonstrated. A wrong drum speaks only for itself
   * and never clears a beat the child already copied.
   */
  _answerRhythm(def, site, stone) {
    const progress = this.puzzleProgress.get(def.id) ?? 0;
    const expected = rhythmStep(progress);
    if (stone.id !== expected) {
      this.audio.rhythmBeat(stone.id);
      this._wrongPuzzle(def, site, stone, progress);
      return false;
    }
    const round = rhythmRound(progress);
    const next = progress + 1;
    this.puzzleProgress.set(def.id, next);
    site.applyStep(next - round.start);
    this.audio.rhythmBeat(stone.id);
    stone.setState('correct');
    const thisStone = stone;
    this.timers.push({
      t: 0.38,
      fn: () => {
        if (!this.solvedPuzzles.has(def.id) && thisStone.state === 'correct') thisStone.setState('active');
      },
    });
    if (rhythmComplete(next)) {
      this._solvePuzzle(def, site);
      return true;
    }
    const completed = rhythmRoundComplete(next);
    if (completed >= 0) {
      // The next rhythm is a fresh call. The pads re-arm together and the
      // second demo begins only after the first rhythm's lights have settled.
      // Name the new rhythm now so the caption never sits on the old miss
      // while the second call is being prepared.
      this.puzzleDemoLock.set(def.id, true);
      const nextRound = def.rounds?.[completed + 1];
      if (nextRound?.line) this.hud.showBubble(nextRound.line, def.icon);
      for (const choice of def.choices) site.setStateFor(choice.id, 'active');
      this.timers.push({
        t: 0.8,
        fn: () => {
          if (this.solvedPuzzles.has(def.id)) return;
          this._demoRhythm(def, site, completed + 1);
        },
      });
    }
    return true;
  }

  /**
   * One shape at a time. A correct step lights that socket and plays one note;
   * a wrong one keeps every step already earned, so the row only ever grows.
   */
  _answerPattern(def, site, stone) {
    const progress = this.puzzleProgress.get(def.id) ?? 0;
    if (isSequenceCorrect(def, progress, stone.id)) {
      const next = progress + 1;
      this.puzzleProgress.set(def.id, next);
      site.applyStep(next);
      // A blending step is a *sound*, not a note: the arch says the phoneme
      // the stone carries, so building the word is audible as well as visible.
      const spoken = def.kind === 'blend' ? phonemeSay(stone.id)
        : ['crossing', 'skip', 'groups'].includes(def.kind) ? countWord(stone.id)
          : def.kind === 'measure' ? plankLine(stone.choice?.steps) : null;
      if (spoken) {
        this.voice.say(spoken, { interrupt: true });
        if (def.kind === 'measure') this.hud.showBubble(spoken, def.icon);
      } else if (def.kind !== 'next') this.audio.chime(Math.min(4, next));
      if (def.kind === 'measure') this.audio.plank?.();
      stone.setState('correct');
      if (def.kind === 'next') {
        // The chosen stone stays lit as one step of the stair, and the cairn
        // asks its next question as a whole sentence: "Sixteen. Which stone
        // comes next?" A used stone is never reverted to active here.
        this.audio.chime(Math.min(4, next));
        const round = def.rounds?.[next];
        this.timers.push({
          t: 0.7,
          fn: () => {
            if (this.solvedPuzzles.has(def.id) || !round) return;
            this.hud.showBubble(round.line, def.icon);
            this.voice.say(round.line);
          },
        });
      } else if (def.kind !== 'measure') {
        const thisStone = stone;
        this.timers.push({
          t: 0.45,
          fn: () => {
            if (!this.solvedPuzzles.has(def.id) && thisStone.state === 'correct') thisStone.setState('active');
          },
        });
      }
      if (patternComplete(def, next)) this._solvePuzzle(def, site);
      return true;
    }
    this._wrongPuzzle(def, site, stone, progress);
    return false;
  }

  /** The shared reward for any world puzzle, whatever it asked. */
  _solvePuzzle(def, site) {
    const misses = this.puzzleMisses.get(def.id) ?? 0;
    // The story tree records each page against its own subject as it turns;
    // recording the whole tree once more would count every page twice.
    if (def.kind !== 'lesson') this.learning = recordAttempt(this.learning, def.subject, { misses });
    this.puzzleMisses.delete(def.id);
    this.puzzleRoundMisses.delete(def.id);
    this.puzzleRetryLock.delete(def.id);
    this.puzzleRetryEpoch.delete(def.id);
    this.puzzleDemoLock.delete(def.id);
    this.puzzleProgress.delete(def.id);
    this.solvedPuzzles.add(def.id);
    site.applySolved(true, !reducedMotion());
    this.addSparkles(PUZZLE_SPARKLES, false);
    if (def.kind === 'sundial') this.audio.sunGate?.();
    else this.audio.correct();
    this.companion?.celebrate();
    this.hud.showBanner(def.title, `${PUZZLE_SPARKLES} sparkles`, 3600);
    const line = successLine(def);
    this.hud.showBubble(line, def.icon);
    this.voice.say(line);
    this.fx?.fountain(site.centerWorld(), 0xffe6b0, 34);
    this._save();
    return true;
  }

  /**
   * A wrong stone flickers, Pip repeats the question and the hint arrives by
   * itself. After enough misses one wrong stone that is not needed any more
   * lies down; progress is never lost.
   */
  _wrongPuzzle(def, site, stone, progress = 0) {
    const misses = (this.puzzleMisses.get(def.id) ?? 0) + 1;
    this.puzzleMisses.set(def.id, misses);
    const round = (this.puzzleRoundMisses.get(def.id) ?? 0) + 1;
    this.puzzleRoundMisses.set(def.id, round);
    // A measure bridge keeps its seated plank where it is. Shuffling the loose
    // planks after three misses would make a finished span look unfinished, so
    // this puzzle narrows instead of reshuffling. A rhythm glade's drums are
    // instruments in fixed places; moving them would break the call-and-response.
    const shuffle = round >= 3 && !['measure', 'rhythm', 'lesson'].includes(def.kind);
    const epoch = (this.puzzleRetryEpoch.get(def.id) ?? 0) + 1;
    this.puzzleRetryEpoch.set(def.id, epoch);
    this.puzzleRetryLock.set(def.id, shuffle ? 1.5 : 0.8);
    // Before the hint, the stone says the sound it carries. That is how a
    // child explores a blending arch without reading: tap a stone, hear it.
    const tappedSound = def.kind === 'blend' ? phonemeSay(stone.id)
      : ['crossing', 'skip', 'groups', 'next'].includes(def.kind) ? countWord(stone.id)
        : def.kind === 'lesson' ? stone.choice?.say ?? null
          : def.kind === 'measure' ? plankLine(stone.choice?.steps) : null;
    if (def.kind === 'rhythm') this.audio.rhythmBeat(stone.id);
    if (tappedSound) this.voice.say(tappedSound, { interrupt: true });
    this.audio.wrong();
    this.companion?.droop();
    stone.setState('wrong');
    this.hud.showFeedback(shuffle ? 'Watch them move!' : 'Try again!', 'again');
    const level = this._puzzleLevel(def, progress);
    const dim = shuffle ? [] : dimmedChoices(def, round, level, progress);
    this.timers.push({
      t: 0.7,
      fn: () => {
        if (this.solvedPuzzles.has(def.id) || this.puzzleRetryEpoch.get(def.id) !== epoch) return;
        if (shuffle) {
          site.shuffleChoices();
          this.puzzleRoundMisses.set(def.id, 0);
          this.audio.whoosh();
          this.hud.showFeedback('Look again!', 'good');
        } else {
          for (const id of dim) site.setStateFor(id, 'dim');
          if (!dim.includes(stone.id)) stone.setState('active');
        }
      },
    });
    const answerNow = def.kind === 'lesson' ? def.rounds?.[progress]?.answer : def.answer;
    const needed = new Set(def.sequence ? def.sequence.slice(progress) : [answerNow]);
    const currentChoices = def.kind === 'lesson' ? def.rounds?.[progress]?.choices ?? [] : def.choices;
    const wrongChoices = currentChoices.filter((c) => !needed.has(c.id));
    const last = wrongChoices.length > 0 && wrongChoices.every((c) => dim.includes(c.id));
    const line = wrongLine(def, { last, miss: round, reshuffle: shuffle });
    this.hud.showBubble(line, def.icon);
    this.voice.say(line);
    if (def.kind === 'sound') {
      this.timers.push({ t: 1.3, fn: () => this.audio.creatureCall(def.call) });
    }
    this.timers.push({
      t: shuffle ? 7 : hintDelay(level) + 1.4,
      fn: () => {
        if (this.solvedPuzzles.has(def.id) || this.puzzleRetryEpoch.get(def.id) !== epoch) return;
        const hint = def.hint;
        this.hud.showBubble(hint, def.icon);
        this.voice.say(hint);
        if (def.kind === 'sound') this.audio.creatureCall(def.call);
      },
    });
  }

  _portalLocked(def) {
    return def?.needs === HOLLOW.needs && !this.hollowOpen;
  }

  /**
   * The sleeping arch wakes on the child's first real wish. It fires on the
   * exact gift that grants it, says one thing, plays one sound and is saved, so
   * a resumed save is already awake and a legacy save stays asleep.
   */
  _checkHollowUnlock() {
    if (this.hollowOpen) return false;
    if (!hollowAwake({ wishes: this.wishes, hollow: false })) return false;
    this.hollowOpen = true;
    this._hollowTold = true;
    if (this.hollowPortal?.sleep) this.hollowPortal.sleep.visible = false;
    this.audio?.unlock();
    if (this.hollowPortal) {
      this.fx?.burst(this.hollowPortal.worldPosition.clone(), {
        color: 0xffc07a,
        count: 24,
        speed: 3.2,
        life: 1.1,
        size: 0.55,
        gravity: -1.1,
      });
    }
    this.hud?.showBubble(HOLLOW.wake, '🌙');
    this.voice?.say(HOLLOW.wake);
    this._save();
    return true;
  }

  _checkPortals() {
    if (this.transitioning || this.portalCooldown > 0) return;
    const data = this.currentData;
    if (!data) return;
    for (const portal of data.portals) {
      const distance = portal.worldPosition.distanceTo(this.camera.position);
      if (this._portalLocked(portal.def)) {
        // One hint, once a session, and no sound or toast: the arch simply
        // explains itself the first time a child walks up to it.
        if (distance < 6 && !this._hollowTold) {
          this._hollowTold = true;
          this.hud?.showBubble(HOLLOW.asleep, '🌙');
          this.voice?.say(HOLLOW.asleep);
        }
        continue;
      }
      if (distance < 3.4) {
        this.travelTo(portal.def.to);
        return;
      }
    }
  }

  /**
   * When a child stands still with nothing on screen to do, Pip drifts towards
   * the nearest unsolved sign and says where it is. It never fires while a sign
   * is already talking, so it cannot talk over an activity.
   */
  _updateCompanionHint(dt) {
    if (!this.companion) return;
    const moving = Math.hypot(this.player.velocity.x, this.player.velocity.z) > 0.4;
    // A child can be lost while walking too. Aiming at an activity means Pip
    // should stay quiet; otherwise wandering earns a slower, gentle nudge.
    this.idleTimer = this.aimPad || this.aimPuzzle ? 0 : this.idleTimer + dt * (moving ? 0.55 : 1);
    // Pip's Bell makes the nudge arrive much sooner.
    if (this.idleTimer < (this.hasUpgrade('bell') ? 3.5 : 9)) return;
    const stations = this.currentData?.stations ?? [];
    if (stations.some((s) => s.active)) return;
    // A puzzle explains itself when the child arrives; Pip should not also
    // point at a sign across the island and talk over it.
    const zone = this.currentData?.zone;
    if (zone) {
      const nearPuzzle = puzzlesInZone(this.currentZoneId).some((p) => {
        if (this.solvedPuzzles.has(p.id)) return false;
        return Math.hypot(
          this.player.position.x - (zone.origin.x + p.at.x),
          this.player.position.z - (zone.origin.z + p.at.z)
        ) < 17;
      });
      if (nearPuzzle) return;
    }
    if (!this.companion.canPoint()) return;
    if (zone?.kind === 'hub' && this.starCount() < ZONE_STAR_ORDER.length) {
      const portal = (this.currentData?.portals ?? [])
        .filter((p) => !this.stars[p.def.to] && !this._portalLocked(p.def))
        .sort((a, b) => a.worldPosition.distanceTo(this.player.position) - b.worldPosition.distanceTo(this.player.position))[0];
      if (portal && this.companion.pointAt(portal.worldPosition)) {
        const line = 'Follow me to a glowing arch. Walk through it to find another Starberry!';
        this.hud.showBubble(line, '🐣');
        this.voice.say(line);
        this.idleTimer = 0;
        return;
      }
    }
    const next = stations
      .filter((s) => !s.solved)
      .sort((a, b) => a.distanceTo(this.player.position) - b.distanceTo(this.player.position))[0];
    if (!next) return;
    if (!this.companion.pointAt(next.center)) return;
    const line = 'Over there! A sign is waiting for you.';
    this.hud.showHint('Pip: over there — a sign is waiting!', 3600);
    this.voice.say(line);
    this.idleTimer = 3;
  }

  /**
   * Distant islands are deep inside the fog, so hiding them saves a lot of
   * drawing without changing anything a child can see.
   */
  _updateVisibility() {
    const cam = this.camera.position;
    const attach = (obj, on) => {
      if (!obj) return;
      if (on) {
        if (!obj.parent) this.scene.add(obj);
      } else if (obj.parent === this.scene) {
        this.scene.remove(obj);
      }
    };
    for (const [id, data] of this.islands) {
      const near = data.island.distanceTo(cam.x, cam.z) < 210;
      if (data.near !== near) {
        data.near = near;
        // Detaching, not merely hiding: Three still walks every attached node
        // each frame, and seven dressed islands are thousands of nodes.
        attach(data.island.group, near);
        attach(data.sky, near);
        for (const station of data.stations) station.setVisible(near);
        this.creatures.setZoneVisible(id, near);
        this.creatures.setZoneAttached(id, near);
        if (this.sparkles) {
          for (const item of this.sparkles.items) {
            if (item.zoneId === id && !item.collected) attach(item.group, near);
          }
        }
        if (this.market && this.marketZoneId === id) {
          this.market.group.visible = near;
          attach(this.market.group, near);
        }
        // Secret hollows, their leaf/frost doors, the cairns and the hub's
        // shelf and Star Tree are scene children too. None of them belong in
        // the render graph while their island is 400 m away.
        for (const spot of this.secretSpots) if (spot.zoneId === id) attach(spot.group, near);
        for (const gate of this.gates) if (gate.zoneId === id) attach(gate.group, near);
        attach(this.cairns.get(id)?.group, near);
        if (id === 'meadow') {
          attach(this.discoveryShelf?.group, near);
          attach(this.wishTree?.group, near);
        }
      }
    }
  }

  // ------------------------------------------------------------------ tree --

  _updateWishTree(dt, time) {
    const tree = this.wishTree;
    if (!tree) return;
    const count = this.starCount();
    const targetAura = count >= ZONE_STAR_ORDER.length ? 0.16 + Math.sin(time * 0.9) * 0.04 : count * 0.025;
    tree.aura.material.opacity = damp(tree.aura.material.opacity, targetAura, 2, dt);

    tree.motes.forEach((m, i) => {
      const base = tree.moteBases[i];
      const a = m.a + time * 0.12 * m.speed;
      m.sprite.position.set(Math.cos(a) * m.r, base.y + Math.sin(time * 0.8 + m.phase) * 0.5, Math.sin(a) * m.r);
      m.sprite.material.opacity = 0.35 + Math.sin(time * 2 + m.phase) * 0.2;
    });

    if (count >= ZONE_STAR_ORDER.length) {
      tree.canopy.children.forEach((c, i) => {
        c.scale.setScalar(1 + Math.sin(time * 1.4 + i) * 0.03);
      });
    }
    tree.sockets.forEach((s, i) => {
      if (s.berry.visible) {
        s.ring.scale.setScalar(1 + Math.sin(time * 2.6 + i) * 0.06);
        s.glow.material.opacity = 0.5 + Math.sin(time * 2.2 + i) * 0.2;
      }
    });
  }

  _checkEnding() {
    if (this.endingPlayed || this.currentZoneId !== 'meadow') return;
    if (this.starCount() < ZONE_STAR_ORDER.length) return;
    if (this.wishTreePosition.distanceTo(this.player.position) > 9) return;
    this._playEnding();
  }

  _playEnding() {
    this.endingPlayed = true;
    this.state = 'ending';
    this.endingTimer = 0;
    this.input.enabled = false;
    this.input.releaseLock();
    this.audio.setZone('ending');
    this.audio.star();
    this.fx.fountain(this.wishTreePosition.clone().setY(this.wishTreePosition.y + 6), 0xfff2b0, 90);
    this.hud.showBanner('The Star Tree is awake!', '✨🌟✨', 5200);
    this.voice.stop();
    this._sayThen([
      { text: 'You did it! The Star Tree is awake, and every light in the hollow is singing.', face: '🌟' },
      { text: 'Thank you, explorer. The meadow will remember you forever.', face: '🐣' },
    ]);
    this.schedule(9.5, () => {
      this.hud.setVisible(false);
      this.hud.showEnding([
        ['Sparkles', this.sparkleCount],
        ['Starberries', `${this.starCount()}/${ZONE_STAR_ORDER.length}`],
        ['Signs solved', this.solvedStations.size],
        ['Friends met', this.scannedCreatures.size],
      ]);
    });
    this._save();
  }

  continueAfterEnding() {
    this.hud.hideEnding();
    this.hud.setVisible(true);
    this.state = 'play';
    this._updateGoal();
    this.input.enabled = true;
    this.audio.setZone(this.currentZoneId);
    this.input.requestLock();
    this.hud.showBubble('You can keep exploring forever. There are still sparkles hiding everywhere!', '🐣');
    this.voice.say('You can keep exploring forever. There are still sparkles hiding everywhere!');
  }

  // ------------------------------------------------------------------ save --

  flushProgress() {
    if (this._saveDirty) this._save();
  }

  _save() {
    this._saveDirty = !writeSave({
      zone: this.currentZoneId,
      sparkles: this.sparkleCount,
      stars: this.stars,
      solved: [...this.solvedStations],
      scanned: [...this.scannedCreatures],
      visited: [...this.visited],
      upgrades: [...this.upgrades],
      shards: [...this.shards],
      placed: [...this.placed],
      bundles: this.bundles,
      gifts: this.gifts,
      arbor: this.arbor,
      wishes: this.wishes,
      learning: this.learning,
      difficulty: this.difficulty,
      secrets: this.secrets,
      gates: [...this.gatesOpened],
      hollow: this.hollowOpen,
      hollowLoot: [...this.hollowLoot],
      puzzles: [...this.solvedPuzzles],
      grotto: this.grottoTaken,
      ended: this.endingPlayed,
    });
  }

  _load() {
    const save = loadSave();
    if (!save) return;
    this.sparkleCount = save.sparkles ?? 0;
    this.stars = save.stars ?? {};
    (save.solved ?? []).forEach((id) => this.solvedStations.add(id));
    (save.scanned ?? []).forEach((k) => this.scannedCreatures.add(k));
    this.visited = new Set(save.visited ?? []);
    this.upgrades = new Set(save.upgrades ?? []);
    this.shards = new Set(save.shards ?? []);
    this.placed = new Set(save.placed ?? []);
    this.learning = save.learning ?? emptyReport();
    this.difficulty = save.difficulty ?? sanitizeDifficulty(null);
    this.secrets = sanitizeSecrets(save.secrets);
    this.gatesOpened = new Set(sanitizeGates(save.gates));
    for (const gate of this.gates) {
      gate.setOpen(this.gatesOpened.has(gate.gate.id), { animate: false });
      gate.spot?.setObscured(!gate.isOpen);
    }
    this.solvedPuzzles = new Set(sanitizePuzzles(save.puzzles));
    this.puzzleProgress.clear();
    for (const [id, site] of this.puzzleSites) {
      const wasSolved = this.solvedPuzzles.has(id);
      site.applySolved(wasSolved, false);
      if (wasSolved) this._puzzleTold.add(id);
    }
    this.grottoTaken = save.grotto === true;
    this.bundles = sanitizeBundles(save.bundles);
    this.gifts = sanitizeGifts(save.gifts);
    this.arbor = arborStage(save.arbor);
    this.wishes = wishCount(save.wishes);
    // Awake on load means awake silently: no sound, no line, no repeat.
    this.hollowLoot = sanitizeHollowLoot(save.hollowLoot);
    this._refreshHollowPrizes();
    this.hollowOpen = save.hollow === true || hollowAwake({ wishes: this.wishes, hollow: false });
    this._hollowTold = this.hollowOpen;
    if (this.hollowPortal?.sleep) this.hollowPortal.sleep.visible = !this.hollowOpen;
    this.garden?.setGifts(this.gifts);
    this.garden?.setArbor(this.arbor, this.wishes);
    // A resumed save already has the arbor, so do not explain it again.
    this._arborTold = this.arbor > 0;
    for (const spot of this.secretSpots) spot.setFound(this.secrets.includes(spot.secret.id));
    this.discoveryShelf?.refresh(this.secrets);
    for (const cairn of this.cairns.values()) cairn.refresh(this.secrets);
    this.hubGrowth?.refresh(this.secrets, this.grottoTaken);
    const found = collectionStatus(this.secrets);
    this.hud.setDiscoveries(found.count, found.total);
    this.endingPlayed = save.ended && this.starCount() === ZONE_STAR_ORDER.length;
    if (this.islands.has(save.zone)) this.currentZoneId = save.zone;

    for (const station of this.stations) {
      if (this.solvedStations.has(station.def.id)) station.restoreSolved();
    }
    for (const c of this.creatures.creatures) {
      if (c.key && this.scannedCreatures.has(c.key)) c.scanned = true;
    }
    for (const zoneId of ZONE_STAR_ORDER) {
      if (!this.stars[zoneId]) continue;
      const socketIndex = ZONE_STAR_ORDER.indexOf(zoneId);
      const socket = this.wishTree?.sockets[socketIndex];
      if (socket) {
        socket.berry.visible = true;
        socket.glow.material.opacity = 0.7;
      }
    }
    // A zone that was finished but whose berry was never picked up gets one.
    for (const [id, data] of this.islands) {
      if (id === 'meadow' || this.stars[id] || !ZONE_STAR_ORDER.includes(id)) continue;
      const all = data.zone.stations.every((s) => this.solvedStations.has(s.id));
      if (all) this._spawnStarberry(data.zone);
    }
    this.hud.setStars(this.starCount(), ZONE_STAR_ORDER.length);
    this.hud.setSparkles(this.sparkleCount);
    this.hud.setBundles(this.bundles);
    this._applyUpgrades();
    this._applyWorkshopState();
    this._refreshPortalBadges();
  }

  // ----------------------------------------------------------------- update --

  update(dt, time) {
    for (let i = this.timers.length - 1; i >= 0; i--) {
      this.timers[i].t -= dt;
      if (this.timers[i].t <= 0) {
        const fn = this.timers[i].fn;
        this.timers.splice(i, 1);
        fn();
      }
    }

    this.sky.update(dt, this.camera, time);
    this._updateVisibility();
    this._updateWishTree(dt, time);
    this.workshop?.update(dt, time, this.camera.position);
    this.fx.update(dt);
    this.blaster.update(dt, time);
    this.whisk.update(dt, time);

    if (this.state === 'paused' || this.state === 'title') return;

    this.portalCooldown = Math.max(0, this.portalCooldown - dt);
    this._updateTool(dt);

    if (this.state === 'shop') {
      this.market?.update(dt, time, this.camera.position);
      this.audio.update(dt);
      return;
    }

    if (this.state === 'play') {
      this.player.update(dt);
      this.companion.update(dt, time, this.player);
      this._updateZoneDetection();

      const data = this.currentData;
      if (data) {
        const zonePuzzles = puzzlesInZone(data.zone.id);
        const atPuzzle = zonePuzzles.some((p) => {
          if (this.solvedPuzzles.has(p.id)) return false;
          const px = data.zone.origin.x + p.at.x;
          const pz = data.zone.origin.z + p.at.z;
          return Math.hypot(this.player.position.x - px, this.player.position.z - pz) < 11;
        });
        for (const station of data.stations) station.update(dt, time, this.camera, this.player.position, atPuzzle);
        for (const portal of data.portals) {
          // A sleeping arch is dim and still: no swirl, no pulse, no beacon. The
          // bramble over it is the only thing that moves, and only a little.
          const sleeping = this._portalLocked(portal.def);
          if (!sleeping) portal.swirl.rotation.z += dt * 0.7;
          portal.veil.material.opacity = sleeping ? 0.1 : 0.3 + Math.sin(time * 2 + portal.def.x) * 0.08;
          portal.icon.position.y = 5.9 + Math.sin(time * 1.5) * 0.12;
          portal.glow.material.opacity = sleeping ? 0.05 : 0.14 + Math.sin(time * 1.8) * 0.05;
          portal.beam.material.opacity = sleeping ? 0.02 : 0.1;
        }
        this._checkPortals();
      }

      const forward = this.player.forwardFlat();
      this.creatures.update(dt, time, this.camera.position, forward, this.currentZoneId);
      this.sparkles.update(dt, this.camera.position, time);
      this._updateShards(dt, time);
      this._updateScan(dt);
      this._updateSecrets(dt, time);
      this.curioFields.get(this.currentZoneId)?.update(dt, time);
      this._updatePuzzles(dt, time);
      this.garden?.update(dt, time);
      if (this.currentZoneId === HOLLOW.zone) {
        this.hollowLife?.update(dt, time);
        this._updateHollow(dt, time);
      }
      this._updateGrotto(dt, time);

      for (const [zoneId, berry] of Object.entries(this.starberries)) {
        if (berry.state === 'collected') {
          delete this.starberries[zoneId];
          continue;
        }
        berry.update(dt, time, this.camera.position);
        if (berry.state === 'collected') {
          this._collectStarberry(zoneId);
          delete this.starberries[zoneId];
        }
      }

      this._updateMarket(dt, time);
      this._updateAim();
      if (this.input.consumeFire()) this._fire();
      this._updateTrace(dt);
      this._updateSundial(dt);
      this._updateSunstoneDiscovery();
      this._checkEnding();
      this._updateCompanionHint(dt);
    }

    if (this.state === 'ending') {
      this.endingTimer += dt;
      this.confettiTimer -= dt;
      if (this.confettiTimer <= 0) {
        this.confettiTimer = 0.5;
        const a = Math.random() * Math.PI * 2;
        const p = this.wishTreePosition
          .clone()
          .add(new THREE.Vector3(Math.cos(a) * 4, 6 + Math.random() * 5, Math.sin(a) * 4));
        this.fx.fountain(p, [0xfff2b0, 0xffc0d8, 0x8dffd0, 0xc9a8ff][Math.floor(Math.random() * 4)], 22);
      }
      this.wishTree?.canopy.children.forEach((c, i) => {
        c.scale.setScalar(1 + Math.sin(time * 3 + i) * 0.06);
      });
      this.creatures.update(dt, time, this.camera.position, this.player.forwardFlat(), this.currentZoneId);
      this.sparkles.update(dt, this.camera.position, time);
      this.companion.update(dt, time, this.player);
    }

    this._saveAccum += dt;
    if (this._saveDirty && this._saveAccum > 5) {
      this._saveAccum = 0;
      this._save();
    }

    this.audio.update(dt);
  }

  /** Called on window resize / first frame. */
  refreshCamera() {
    this.camera.updateProjectionMatrix();
  }

  clampSparklesForDisplay() {
    return clamp(this.sparkleCount, 0, 99999);
  }
}
