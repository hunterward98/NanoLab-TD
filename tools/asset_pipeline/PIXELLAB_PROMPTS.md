# PixelLab Prompts — NanoLab TD

Art style reference: Terraria + Stardew Valley pixel art. 1px dark outline, 2-3 color ramp shading, high saturation, dark lab backgrounds.

## Common Prefix
All prompts should start with:
> "Pixel art sprite, Terraria/Stardew Valley style, 1px dark outline, clean shading, transparent background"

---

## Generation Workflow

### Important: The Full Pipeline

PixelLab's `create_character` generates a **single static image**. This is NOT enough for the animation system. Each tower needs 21 frames per tier, each enemy needs 13 frames. The full pipeline is:

#### Tower Pipeline (per tier)
1. `create_character` → base static image (saved as `{tier}_idle_0.png`)
2. `animate_character` → idle loop (4 frames), attack sequence (5 frames)
3. `derive_animations.py` → placement (4 frames), destruction (5 frames), power_down (3 frames)

#### Enemy Pipeline
1. `create_character` → base static image (saved as `base.png`)
2. `animate_character` → walk cycle (4 frames), death sequence (5 frames)
3. `derive_animations.py` → special ability flash (4 frames)

#### Tileset Pipeline (per chapter)
1. `create_topdown_tileset` → floor, path tile variants
2. `create_map_object` → blocked cell equipment, spawn/exit markers
3. Save to `assets/sprites/tiles/ch{N}_{type}.png`

**If `animate_character` is unavailable**, run `derive_animations.py --all --force` to generate all frames from base images using Pillow effects. This gives consistent style but procedural animations.

---

## Towers (32x32, 5 tiers each)

### Halogen Lamp
- Base: "small laboratory halogen desk lamp, glowing yellow-gold bulb, metal stand, warm light glow"
- Tier 2: "upgraded halogen lamp, brighter bulb, reinforced metal frame, stronger yellow glow"
- Path A: "high-intensity UV halogen lamp, purple-white glow, lens attachment"
- Path B: "pulsing halogen strobe lamp, multiple bulbs, rapid flash effect"
- Path C: "halogen spotlight array, three focused beams, intense golden light"
- **Idle animation**: gentle bulb glow pulse
- **Attack animation**: bright flash burst, expanding light ring

### Disinfectant Sprayer
- Base: "small laboratory spray bottle, green liquid inside, fine mist nozzle"
- Tier 2: "pressurized spray canister, larger tank, wider nozzle, green chemical"
- Path A: "industrial chemical fogger, thick green vapor cloud"
- Path B: "corrosive acid sprayer, yellow-green dripping nozzle"
- Path C: "bio-foam dispenser, expanding green foam, wide coverage"
- **Idle animation**: liquid sloshing, nozzle drip
- **Attack animation**: spray burst, mist particles forward

### Centrifuge
- Base: "small desktop centrifuge, spinning rotor, gray metal housing"
- Tier 2: "larger centrifuge, faster rotor, reinforced casing"
- Path A: "high-speed micro-centrifuge, blur effect on rotor"
- Path B: "centrifuge with sample ejector, flying vials"
- Path C: "industrial centrifuge, massive spinning drum"
- **Idle animation**: slow rotor spin
- **Attack animation**: rotor accelerates to blur, eject particles

### Microscope Laser
- Base: "laboratory microscope with red laser attachment, focused beam"
- Tier 2: "advanced microscope laser, dual lens, stronger red beam"
- Path A: "electron microscope laser array, multiple red beams"
- Path B: "precision surgical laser, thin intense beam, targeting reticle"
- Path C: "plasma laser cannon, wide red-orange beam"
- **Idle animation**: lens adjustment, subtle red glow
- **Attack animation**: beam fires, lens flare, red line extends

### Autoclave
- Base: "small laboratory autoclave, steel pressure chamber, steam vents"
- Tier 2: "larger autoclave, digital display, more steam"
- Path A: "superheated autoclave, red-hot metal, intense steam jets"
- Path B: "dual-chamber autoclave, connected by pipes"
- Path C: "industrial autoclave furnace, glowing interior"
- **Idle animation**: steam wisps rising, pressure gauge ticking
- **Attack animation**: steam blast, chamber opens with heat wave

### Pipette Dropper
- Base: "laboratory pipette, purple liquid droplets, precise tip"
- Tier 2: "multi-channel pipette, several tips, purple drops"
- Path A: "rapid-fire pipette, stream of purple drops"
- Path B: "adhesive pipette, sticky purple puddle forming"
- Path C: "mega-pipette, large purple splash effect"
- **Idle animation**: liquid bead forming at tip
- **Attack animation**: squeeze, droplet launches, tip retracts

### Magnetic Stirrer
- Base: "laboratory magnetic stirrer plate, spinning stir bar, blue glow"
- Tier 2: "enhanced stirrer, stronger magnetic field, blue vortex"
- Path A: "electromagnetic stirrer, pulling metal objects, blue force field"
- Path B: "vortex generator, swirling blue tornado"
- Path C: "magnetic storm device, lightning-blue arcs"
- **Idle animation**: slow blue rotation, magnetic field shimmer
- **Attack animation**: field intensifies, blue arcs extend outward

### Bunsen Burner
- Base: "laboratory Bunsen burner, orange-blue flame, gas valve"
- Tier 2: "upgraded burner, hotter flame, adjustable nozzle"
- Path A: "flamethrower burner, wide cone of fire"
- Path B: "precision cutting torch, thin intense blue flame"
- Path C: "inferno burner, massive roaring fire column"
- **Idle animation**: flame flicker, pilot light
- **Attack animation**: flame jet extends, fire cone blast

### Cryogenic Cooler
- Base: "small cryogenic dewar, frosted surface, icy blue mist"
- Tier 2: "larger cryo unit, thicker frost, wider cold area"
- Path A: "flash-freeze chamber, ice crystals forming"
- Path B: "cryo spray nozzle, directed ice beam"
- Path C: "liquid nitrogen cannon, freezing everything"
- **Idle animation**: frost forming and melting on surface
- **Attack animation**: ice burst, crystallization wave

### Antibody Injector
- Base: "syringe injector device, pink serum, needle assembly"
- Tier 2: "auto-injector, multiple syringes, rapid delivery"
- Path A: "antibody bombardment system, raining pink needles"
- Path B: "targeted immunotherapy, homing pink projectiles"
- Path C: "antibody field generator, pink protective aura"
- **Idle animation**: serum bubbling, needle ready position
- **Attack animation**: plunger press, needle fires, pink trail

### pH Modulator
- Base: "pH meter with chemical dispenser, green indicator, digital readout"
- Tier 2: "advanced pH system, dual acid/base, stronger effect"
- Path A: "extreme acid dropper, corrosive yellow-green"
- Path B: "alkaline neutralizer, blue-green stabilizing field"
- Path C: "pH storm generator, chaotic color-shifting chemicals"
- **Idle animation**: indicator light blinking, readout changing
- **Attack animation**: chemical spray, color shift wave

### Solar Cell Array
- Base: "small solar panel on stand, golden light absorption, energy glow"
- Tier 2: "dual solar panels, more energy output"
- Path A: "solar concentrator, focused beam of golden energy"
- Path B: "solar battery bank, massive energy storage"
- Path C: "solar field array, multiple panels, energy web"
- **Idle animation**: sunlight shimmer on panels, energy pulse
- **Attack animation**: energy collection burst, golden pulse wave

### UV-C Sterilizer
- Base: "UV light tube, purple-blue sterilizing glow, hazard stripe"
- Path A: "UV array, multiple tubes, wide sterilization zone"
- **Idle animation**: purple tube flicker
- **Attack animation**: UV flash burst, purple wave

### Phage Deployer
- Base: "bacteriophage launcher, bio-cannon, small phage projectiles"
- **Idle animation**: phage bodies shifting in chamber
- **Attack animation**: cannon fires, phage swarm launches

### Sonic Disruptor (double-wide 2x1)
- Base: "speaker-like device, visible sound waves, vibration effect"
- **Idle animation**: subtle vibration, air distortion
- **Attack animation**: sound wave blast, concentric rings

### Cryo Jet
- Base: "directional cryo nozzle, focused ice stream, frost buildup"
- **Idle animation**: frost crystals forming on nozzle
- **Attack animation**: ice stream fires, frost spray

### Photocatalytic Oxidizer (double-wide 2x1)
- Base: "catalytic chamber with UV light, oxidizing mist, chemical glow"
- **Idle animation**: UV light pulse, chemical mist swirl
- **Attack animation**: oxidation burst, mist expansion

### Enzyme Sprayer
- Base: "enzyme dispenser, biological mist, organic green spray"
- **Idle animation**: bio-mist curl, green drip
- **Attack animation**: enzyme spray cone, green particles

### Electroporation Array (double-wide 2x1)
- Base: "electrode grid, electric arcs between poles, blue lightning"
- **Idle animation**: small sparks between electrodes
- **Attack animation**: full arc discharge, lightning chain

### Containment Drone
- Base: "small hovering drone, containment net, blue thruster glow"
- **Idle animation**: hover bob, thruster flicker
- **Attack animation**: net deploy, thruster boost

---

## Enemies (32x32 regular, 48x48 bosses)

### General Animation Pattern
- **Walk**: 4-frame loop, body movement + appendage animation
- **Death**: 5-frame dissolve/pop, particles scattering
- **Special**: 4-frame ability activation glow/flash

### Tier 1 (Green tints — weak, common)
- Rhinovirus: "tiny round green virus, bumpy surface, small spikes"
- E. Coli: "rod-shaped bacterium, small flagella, green-yellow"
- Dust Mite: "tiny eight-legged mite, translucent body, brown-green"
- Candida Yeast: "oval budding yeast cell, pale yellow-green"
- Pollen Spore: "spiky round pollen grain, yellow-gold, floating"
- Staphylococcus: "cluster of round gold bacteria, grape-like formation"

### Tier 2 (Blue tints — moderate)
- Influenza: "spherical virus, surface spikes, blue-white"
- Salmonella: "rod bacterium with many flagella, orange-blue"
- Strep Chain: "chain of round bacteria, purple-blue beads"
- Aspergillus: "branching fungal hyphae, blue-green filaments"
- Rotavirus: "wheel-shaped virus, spoked pattern, blue"
- Giardia: "pear-shaped protozoan, two nuclei like eyes, blue-green"
- Ringworm: "circular fungal ring, red-blue border, spreading"
- Amoeba: "blobby protozoan, extending pseudopods, blue-gray"

### Tier 3 (Purple tints — dangerous)
- MRSA: "golden staph cluster, antibiotic shield shimmer, purple accent"
- Norovirus: "small round virus, angry expression, purple"
- Tuberculosis: "rod bacterium in waxy shell, dull brown-purple"
- Plasmodium: "crescent-shaped parasite, inside red blood cell, purple-red"
- Hookworm: "curved parasitic worm, hooked mouth, brown-purple"
- H. Pylori: "spiral bacterium, multiple flagella, green-purple"
- Tapeworm: "segmented flat worm, hook crown, pale purple"
- Toxoplasma: "crescent-shaped parasite, inside cell, purple-white"

### Tier 4 (Red tints — lethal)
- HIV: "spherical virus, studded surface, deep red"
- Rabies Virus: "bullet-shaped virus, dark red-purple, menacing"
- Anthrax Spore: "oval spore, tough outer shell, dark gray-red"
- C. Difficile: "rod bacterium, spore-forming, dark green-red"
- Prion: "misfolded protein, jagged crystalline shape, metallic red"
- Necrotizing Fasciitis: "aggressive spreading bacteria, red tissue damage"
- Botulinum: "large rod bacterium, toxic aura, dark red"
- Cordyceps: "fungal infection, sprouting fruiting bodies, red-orange"

### Tier 5 (Gold/yellow tints — extreme)
- Ebola Virus: "filamentous virus, thread-like, blood-red gold"
- Bubonic Plague: "rod bacterium, dark spots, black-gold"
- Smallpox: "brick-shaped virus, bumpy surface, gold"
- Biofilm Colony: "mass of bacteria in slime matrix, gold-green"
- Superbug: "glowing resistant bacterium, shield effect, bright gold"
- Pandemic Omega: "massive multi-virus chimera, all colors, gold corona"
- Naegleria: "brain-eating amoeba, aggressive pseudopods, gold-brown"
- Prion Sprinter: "fast misfolded protein, speed lines, gold-silver"

### Bosses (48x48)
- Mega Rhinovirus: "enormous bumpy rhinovirus, crown of spikes, glowing green"
- Ultra Salmonella: "giant rod bacterium, whipping flagella, orange glow"
- Omega Tuberculosis: "massive waxy bacterium, impenetrable shell, dark aura"
- Prion Prime: "huge crystalline prion, shifting geometric shapes, metallic"
- Superbug Supreme: "giant golden bacterium, multiple resistance shields"
- Pandemic Omega: "colossal virus chimera, tentacles, rainbow corona"
- Cordyceps Colossus: "towering fungal horror, multiple fruiting bodies, spore cloud"
- Naegleria Devourer: "massive amoeba, consuming everything, dark tendrils"
- Biofilm Leviathan: "huge slime colony, embedded bacteria, pulsing mass"
- Patient Zero: "humanoid silhouette covered in all pathogens, final boss"

---

## Topdown Tilesets (40x40 per tile)

**Tool**: `create_topdown_tileset`

Each chapter needs a complete tileset. Use the chapter theme description as the `description` parameter. All tilesets should have the common prefix: "Pixel art top-down laboratory tileset, Terraria/Stardew style, 40x40 tiles"

### Chapter 1 — Clean Lab
- "Sterile white-blue laboratory floor. Pristine linoleum tiles, fluorescent light reflections, clean grout lines. Polished and clinical."
- Path variant: "Worn center walkway through clean lab, slightly darker from foot traffic"
- Blocked: "Lab bench, fume hood, analytical balance, clean equipment"

### Chapter 2 — Culture Lab
- "Warm amber-brown culture laboratory floor. Stained with growth media, petri dish residue, incubator warmth. Organic and lived-in."
- Path: "Dark culture medium trail, organic brown, nutrient-stained walkway"
- Blocked: "Incubator, culture hood, agar plate stack, media bottles"

### Chapter 3 — Biohazard Wing
- "Olive-yellow biohazard containment floor. Warning stripes, hazmat markings, decontamination grating. Cautionary."
- Path: "Reinforced decontamination walkway, yellow-black caution edges"
- Blocked: "Hazmat container, biohazard bin, emergency shower, spill kit"

### Chapter 4 — Containment Zone
- "Deep purple-gray reinforced containment floor. Heavy steel plating, magnetic locks, dim emergency lighting."
- Path: "Heavy-duty security corridor, purple emergency light strips"
- Blocked: "Reinforced door, containment cell, security terminal, blast shield"

### Chapter 5 — Outbreak Ward
- "Damaged red-brown hospital ward floor. Cracked tiles, biohazard spills, broken equipment. Chaotic and urgent."
- Path: "Blood-stained emergency corridor, gurney wheel marks, broken tile edges"
- Blocked: "Overturned gurney, broken IV stand, quarantine curtain, medical waste"

### Chapter 6 — Core Facility
- "Dark tech-blue server room floor. Anti-static tiles, cable channels, blue LED data indicators. High-tech and cold."
- Path: "Cable management walkway, blue light strips, data conduit path"
- Blocked: "Server rack, cooling unit, UPS battery, network switch cabinet"

### Chapter 7 — Fungal Cavern
- "Dark green-gray organic cavern floor. Moss patches, fungal growth, damp stone. Overgrown and humid."
- Path: "Cleared path through fungal overgrowth, trampled moss, stone exposed"
- Blocked: "Giant mushroom cluster, mycelium mass, spore pod, root tangle"

### Chapter 8 — Neural Lab
- "Magenta-tinted clean room floor. Neural imaging lab, brain scan glow, synapse patterns. Eerie and precise."
- Path: "Neural pathway floor, synapse-like magenta glow lines, branching"
- Blocked: "MRI machine, neural electrode array, brain specimen jar, EEG terminal"

### Chapter 9 — Biofilm Depths
- "Cyan-gray slime-coated floor. Biofilm growth, bacterial mat, viscous surface. Alien and oppressive."
- Path: "Cleared channel through biofilm, scraped surface, cyan residue"
- Blocked: "Biofilm mound, bacterial column, slime stalactite, encrusted equipment"

### Chapter 10 — Ground Zero
- "Dark red-black corrupted floor. Organic pulsing veins, necrotic tissue, prion damage. Horrific final area."
- Path: "Necrotic tissue corridor, pulsing red-black veins, organic horror walkway"
- Blocked: "Corrupted mass, prion crystal formation, infected specimen tank, patient zero cocoon"

---

## Map Objects (Blocked Cells)

**Tool**: `create_map_object`

Generate 2-3 unique blocked-cell objects per chapter (30 total). These are 40x40 static sprites placed on blocked grid cells.

Common prefix: "Pixel art laboratory equipment, top-down view, 40x40, Terraria/Stardew style"

---

## Effects (32x32)

- Explosions: "pixel art explosion, [color] flame burst, expanding ring"
- Hit effects: "small impact spark, [color] flash, 3 frames"
- Zone effects: "circular ground effect, [color] glow, pulsing, looping"
- Status indicators (8x8): "tiny [status] icon, [color], simple readable shape"

---

## UI Icons (16x16 or 32x32)

- Gold coin: "small gold coin, shine highlight, simple"
- Research point: "blue hexagonal crystal, glowing, science"
- Battery: "small battery icon, blue energy level, lightning bolt"
- Lives/hearts: "small red heart, pixel art, clean"
- Stars: "small star, golden, 5-pointed, clean pixel art"
- Tower icons: match tower art but simplified for icon size
