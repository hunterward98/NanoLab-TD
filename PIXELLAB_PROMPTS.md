# PixelLab Prompt Templates — NanoLab TD

Reference document for generating all game sprites via PixelLab.
Style target: Terraria + Stardew Valley pixel art (1px dark outline, 2-3 color ramp, high saturation).

---

## Global Style Notes

- **Outline**: 1px dark outline (#0f0f14) on all sprites
- **Shading**: 2-3 color ramp per surface, top-left light source
- **Background**: Transparent (alpha)
- **Filtering**: Nearest-neighbor (no anti-aliasing)
- **Palette**: 96-color cap across entire project

---

## 1. Tower Prompts (20 towers x 5 tiers)

### Base Style
> `{size} pixel art, dark outline, 2-3 color ramp, laboratory equipment, top-down 3/4 view, transparent background`

### Tier Modifiers
| Tier | Modifier |
|------|----------|
| base | "simple, clean, basic version" |
| tier2 | "improved, slightly glowing, minor upgrade details" |
| path_a | "specialized variant A, distinct silhouette change" |
| path_b | "specialized variant B, distinct silhouette change" |
| path_c | "specialized variant C, distinct silhouette change" |

### Animation Types
- **idle**: "subtle idle animation, slight glow pulse or gentle movement"
- **attack**: "firing/attacking pose, visible projectile launch or energy burst"

### Tower Prompts

#### 1. Halogen Lamp (Light damage, yellow/gold)
- **idle**: 32x32 pixel art, laboratory halogen lamp, warm yellow-gold glow, glass bulb on metal stand, top-down 3/4 view, dark outline, transparent background
- **attack**: 32x32 pixel art, laboratory halogen lamp emitting bright focused beam, intense yellow light burst, dark outline, transparent background
- Colors: highlight #fff0a0, mid #ffc832, dark #c8961e, shadow #8c6414

#### 2. Disinfectant Sprayer (Chemical damage, green)
- **idle**: 32x32 pixel art, laboratory spray bottle dispenser, green liquid reservoir, metal nozzle, top-down 3/4 view, dark outline, transparent background
- **attack**: 32x32 pixel art, spray bottle releasing green chemical mist cloud, active spraying, dark outline, transparent background
- Colors: highlight #78f5a0, mid #32c850, dark #1e9637, shadow #146428

#### 3. Centrifuge (Physical damage, silver/gray)
- **idle**: 32x32 pixel art, laboratory centrifuge machine, metallic cylindrical body, visible rotor slots, top-down 3/4 view, dark outline, transparent background
- **attack**: 32x32 pixel art, centrifuge spinning rapidly, motion blur on rotor, ejecting samples, dark outline, transparent background
- Colors: highlight #c8c8dc, mid #9696aa, dark #6e6e87, shadow #46465a

#### 4. Microscope Laser (Light damage, red)
- **idle**: 32x32 pixel art, laboratory microscope with laser attachment, red lens glow, metal and glass construction, top-down 3/4 view, dark outline, transparent background
- **attack**: 32x32 pixel art, microscope laser firing focused red beam, bright red light emission, dark outline, transparent background
- Colors: highlight #ff8c8c, mid #ff3232, dark #b41e1e, shadow #781414

#### 5. Autoclave (Heat damage, white/steel, 2x1 tower)
- **idle**: 32x32 pixel art, laboratory autoclave pressure chamber, stainless steel body, pressure gauge, heavy lid, top-down 3/4 view, dark outline, transparent background
- **attack**: 32x32 pixel art, autoclave releasing high-pressure steam burst, white vapor cloud, glowing hot, dark outline, transparent background
- Colors: highlight #e6ebf0, mid #c8cdd2, dark #a0a5aa, shadow #6e7378

#### 6. Pipette Dropper (Chemical damage, purple)
- **idle**: 32x32 pixel art, laboratory pipette dispenser, purple liquid droplet forming, rubber bulb top, glass tube, top-down 3/4 view, dark outline, transparent background
- **attack**: 32x32 pixel art, pipette releasing purple chemical droplet, splash effect below, dark outline, transparent background
- Colors: highlight #c896ff, mid #9650dc, dark #6e32b4, shadow #461e82

#### 7. Magnetic Stirrer (Physical damage, blue)
- **idle**: 32x32 pixel art, laboratory magnetic stirrer hotplate, blue electromagnetic coil glow, spinning stir bar, top-down 3/4 view, dark outline, transparent background
- **attack**: 32x32 pixel art, magnetic stirrer generating vortex field, blue energy spiral, knockback wave, dark outline, transparent background
- Colors: highlight #82b4ff, mid #3c78dc, dark #2850b4, shadow #193282

#### 8. Bunsen Burner (Heat damage, orange/flame)
- **idle**: 32x32 pixel art, laboratory bunsen burner, small pilot flame, metal base and tube, gas line, top-down 3/4 view, dark outline, transparent background
- **attack**: 32x32 pixel art, bunsen burner with roaring tall flame, intense orange fire burst, dark outline, transparent background
- Colors: highlight #ffc864, mid #ff821e, dark #c85014, shadow #8c320a

#### 9. Cryogenic Cooler (Cold damage, ice blue)
- **idle**: 32x32 pixel art, laboratory cryogenic cooling unit, frost-covered metal body, blue coolant glow, vapor wisps, top-down 3/4 view, dark outline, transparent background
- **attack**: 32x32 pixel art, cryogenic cooler blasting freezing cold wave, ice crystals forming, blue frost burst, dark outline, transparent background
- Colors: highlight #b4e6ff, mid #64bef0, dark #3c8cc8, shadow #1e5a96

#### 10. Antibody Injector (Bio damage, pink)
- **idle**: 32x32 pixel art, laboratory antibody injection device, pink bio-fluid reservoir, syringe mechanism, top-down 3/4 view, dark outline, transparent background
- **attack**: 32x32 pixel art, antibody injector firing pink bio-dart, trail of pink particles, dark outline, transparent background
- Colors: highlight #ffaac8, mid #e66496, dark #b43c6e, shadow #821e46

#### 11. pH Modulator (Chemical damage, lime green)
- **idle**: 32x32 pixel art, laboratory pH adjustment device, lime green chemical display, probe sensor, top-down 3/4 view, dark outline, transparent background
- **attack**: 32x32 pixel art, pH modulator releasing acid/base spray, green chemical zone, dark outline, transparent background
- Colors: highlight #b4ff64, mid #78c832, dark #50961e, shadow #326414

#### 12. Solar Cell Array (None/Battery, yellow/gold)
- **idle**: 32x32 pixel art, laboratory solar panel array, photovoltaic cells, golden energy glow, compact unit, top-down 3/4 view, dark outline, transparent background
- **attack**: 32x32 pixel art, solar cell array pulsing with collected energy, golden light emanating, power generation effect, dark outline, transparent background
- Colors: highlight #fff064, mid #dcc832, dark #aa961e, shadow #786414

#### 13. UV-C Sterilizer (Light damage, violet/UV)
- **idle**: 32x32 pixel art, laboratory UV-C sterilization lamp, violet ultraviolet glow, cylindrical tube emitter, top-down 3/4 view, dark outline, transparent background
- **attack**: 32x32 pixel art, UV-C lamp emitting intense sterilizing light cone, bright violet beam, dark outline, transparent background
- Colors: hint purple/violet similar to microscope laser but shifted toward violet

#### 14. Phage Deployer (Bio damage, teal/cyan)
- **idle**: 32x32 pixel art, laboratory bacteriophage deployment pod, bio-containment unit, teal bioluminescent glow, top-down 3/4 view, dark outline, transparent background
- **attack**: 32x32 pixel art, phage deployer releasing swarm of tiny bacteriophages, teal bio-particles dispersing, dark outline, transparent background

#### 15. Sonic Disruptor (Physical damage, cyan/white, 2x1 tower)
- **idle**: 32x32 pixel art, laboratory sonic disruption device, large speaker cone, vibration lines, cyan energy indicator, top-down 3/4 view, dark outline, transparent background
- **attack**: 32x32 pixel art, sonic disruptor blasting visible shockwave rings, concentric cyan waves, dark outline, transparent background

#### 16. Cryo Jet (Cold damage, white/ice blue)
- **idle**: 32x32 pixel art, laboratory cryo jet nozzle, frosted metal barrel, liquid nitrogen tank, ice crystals, top-down 3/4 view, dark outline, transparent background
- **attack**: 32x32 pixel art, cryo jet firing concentrated freezing stream, white ice spray, frost trail, dark outline, transparent background

#### 17. Photocatalytic Oxidizer (Light+Chemical damage, gold/green, 2x1 tower)
- **idle**: 32x32 pixel art, laboratory photocatalytic oxidation reactor, glass reaction chamber, golden-green glow, UV lamp inside, top-down 3/4 view, dark outline, transparent background
- **attack**: 32x32 pixel art, photocatalytic oxidizer generating bright oxidation burst, golden-green energy wave, dark outline, transparent background

#### 18. Enzyme Sprayer (Bio damage, orange/amber)
- **idle**: 32x32 pixel art, laboratory enzyme spray system, amber liquid canister, multiple nozzle heads, top-down 3/4 view, dark outline, transparent background
- **attack**: 32x32 pixel art, enzyme sprayer coating area with amber enzyme solution, splash pattern, dark outline, transparent background

#### 19. Electroporation Array (Physical+Bio damage, electric blue, 2x1 tower)
- **idle**: 32x32 pixel art, laboratory electroporation electrode array, tesla coil elements, crackling electric arcs, blue electricity, top-down 3/4 view, dark outline, transparent background
- **attack**: 32x32 pixel art, electroporation array firing chain lightning, blue electric bolts jumping between targets, dark outline, transparent background

#### 20. Containment Drone (None/Utility, white/teal)
- **idle**: 32x32 pixel art, laboratory containment drone, small hovering robot, teal status light, rotors, compact body, top-down 3/4 view, dark outline, transparent background
- **attack**: 32x32 pixel art, containment drone deploying tether beam, energy connection line, scanning effect, dark outline, transparent background

---

## 2. Enemy Prompts (44 enemies)

### Base Style
> `{size} pixel art, microorganism/pathogen, menacing, dark outline, 2-3 color ramp, transparent background`

### Size Reference
- Regular enemies: 32x32
- Spawned minions: 16x16
- Bosses: 48x48

### Animation Types
- **walk**: "moving/floating animation, subtle body undulation"
- **death**: "death animation, dissolving/popping/shrinking"

### Regular Enemies (32x32)

#### Tier 1 (Chapter 1-2, green tones)
1. **Rhinovirus** — 32x32 pixel art, round icosahedral virus particle, green surface proteins, small spiky protrusions, simple pathogen, dark outline, transparent background. Color: #64c864
2. **E.Coli** — 32x32 pixel art, rod-shaped bacterium, flagella tail, yellowish-green body, simple cell structure, dark outline, transparent background. Color: #8cb450
3. **Dust Mite** — 32x32 pixel art, tiny arachnid, 8 stubby legs, oval tan body, translucent, dark outline, transparent background. Color: #b4a082
4. **Candida Yeast** — 32x32 pixel art, oval budding yeast cell, cream/tan color, cell wall visible, simple organism, dark outline, transparent background. Color: #c8b478
5. **Pollen Spore** — 32x32 pixel art, spherical pollen grain, spiky golden-yellow surface texture, airborne particle, dark outline, transparent background. Color: #dcc850
6. **Staphylococcus** — 32x32 pixel art, grape-like cluster of round cocci bacteria, golden yellow colony, dark outline, transparent background. Color: #c8aa32

#### Tier 2 (Chapter 3-4, blue tones)
7. **Influenza** — 32x32 pixel art, spherical flu virus, hemagglutinin spikes, blue-purple body, envelope visible, dark outline, transparent background. Color: #648cc8
8. **Salmonella** — 32x32 pixel art, rod bacterium with multiple flagella, brownish body, active swimmer, dark outline, transparent background. Color: #b47850
9. **Strep Chain** — 32x32 pixel art, chain of round bacteria linked together, purple-tinted cocci, dark outline, transparent background. Color: #9664b4
10. **Aspergillus** — 32x32 pixel art, branching fungal mold, conidiophore head with spore cluster, green-tinted, dark outline, transparent background. Color: #78a064
11. **Rotavirus** — 32x32 pixel art, wheel-shaped virus, double-layered capsid, blue-toned, characteristic radial spokes, dark outline, transparent background. Color: #5082c8
12. **Giardia** — 32x32 pixel art, teardrop-shaped protozoan, two nuclei visible as eyes, flagella, teal-green body, dark outline, transparent background. Color: #64aa82
13. **Ringworm** — 32x32 pixel art, circular fungal colony, ring-shaped growth pattern, reddish-brown dermatophyte, dark outline, transparent background. Color: #b48c6e
14. **Amoeba** — 32x32 pixel art, irregular blob-shaped protozoan, pseudopods extending, translucent blue-green body, nucleus visible, dark outline, transparent background. Color: #6496a0

#### Tier 3 (Chapter 5-6, purple tones)
15. **MRSA** — 32x32 pixel art, round golden bacterium, methicillin-resistant armor plating effect, menacing, dark outline, transparent background. Color: #c8a032
16. **Norovirus** — 32x32 pixel art, small round virus, cup-shaped depressions on surface, purple-blue body, dark outline, transparent background. Color: #9664b4
17. **Tuberculosis** — 32x32 pixel art, rod-shaped mycobacterium, waxy cell wall appearance, reddish-brown, dark outline, transparent background. Color: #a08264
18. **Plasmodium** — 32x32 pixel art, crescent-shaped malaria parasite, ring stage inside red cell, red-toned, dark outline, transparent background. Color: #c85050
19. **Hookworm** — 32x32 pixel art, curved parasitic worm, hook-shaped mouth, segmented brown body, dark outline, transparent background. Color: #b48c64
20. **H.Pylori** — 32x32 pixel art, spiral-shaped bacterium, multiple flagella, corkscrew body, greenish, dark outline, transparent background. Color: #96b450
21. **Tapeworm** — 32x32 pixel art, segmented flatworm, scolex head with hooks, long ribbon body coiled, pale tan, dark outline, transparent background. Color: #c8b496
22. **Toxoplasma** — 32x32 pixel art, crescent-shaped protozoan parasite, pointed ends, pale body with dark nucleus, dark outline, transparent background. Color: #b4a0c8

#### Tier 4 (Chapter 7-8, red tones)
23. **HIV** — 32x32 pixel art, spherical retrovirus, glycoprotein spikes, lipid envelope, deep red body, menacing aura, dark outline, transparent background. Color: #b43232
24. **Rabies Virus** — 32x32 pixel art, bullet-shaped virus, distinctive elongated form, reddish-pink body, surface glycoproteins, dark outline, transparent background. Color: #c85078
25. **Anthrax Spore** — 32x32 pixel art, oval endospore, thick protective coat, dark gray dormant appearance, hardy, dark outline, transparent background. Color: #646464
26. **C.Difficile** — 32x32 pixel art, rod-shaped spore-forming bacterium, endospore visible, greenish body, toxin cloud hint, dark outline, transparent background. Color: #8ca050
27. **Prion** — 32x32 pixel art, misfolded protein aggregate, crystalline angular structure, metallic sheen, silver-blue, eerie, dark outline, transparent background. Color: #b4b4c8
28. **Necrotizing Fasciitis** — 32x32 pixel art, aggressive streptococcus bacteria cluster, reddish-dark body, tissue-destroying aura, menacing, dark outline, transparent background. Color: #a03c50
29. **Botulinum** — 32x32 pixel art, large rod bacterium with terminal endospore, drumstick shape, dark olive body, toxin droplets, dark outline, transparent background. Color: #8c9664
30. **Cordyceps** — 32x32 pixel art, parasitic fungus, fruiting body emerging from host, orange-brown stalks with spore caps, alien appearance, dark outline, transparent background. Color: #c88c50

#### Tier 5 (Chapter 9-10, gold/elite tones)
31. **Ebola Virus** — 32x32 pixel art, filamentous virus, characteristic shepherd's crook shape, deep red body, hemorrhagic aura, dark outline, transparent background. Color: #c83232
32. **Bubonic Plague** — 32x32 pixel art, rod bacterium in bipolar staining pattern, dark gray-black body, death aura, medieval menace, dark outline, transparent background. Color: #505050
33. **Smallpox** — 32x32 pixel art, brick-shaped poxvirus, complex surface pattern, tan/brown body, pustule texture, dark outline, transparent background. Color: #c89664
34. **Biofilm Colony** — 32x32 pixel art, dome-shaped bacterial biofilm mass, layered translucent structure, teal-green, communal organism, dark outline, transparent background. Color: #64a08c
35. **Superbug** — 32x32 pixel art, armored multi-resistant bacterium, golden armor plates, glowing resistance aura, elite pathogen, dark outline, transparent background. Color: #c8c83c
36. **Pandemic Omega** — 32x32 pixel art, ultimate evolved virus, shifting purple-magenta body, multiple mutation indicators, final boss energy, dark outline, transparent background. Color: #b432c8
37. **Naegleria** — 32x32 pixel art, brain-eating amoeba, irregular pseudopod shape, aggressive red-tinted body, food cup visible, dark outline, transparent background. Color: #c8503c
38. **Prion Sprinter** — 32x32 pixel art, fast-moving misfolded protein, elongated crystalline form, speed lines, electric blue-silver body, dark outline, transparent background. Color: #a0b4dc

### Spawned Enemies (16x16)
39. **Mini Yeast** — 16x16 pixel art, tiny budding yeast cell, cream color, minimal detail, simple oval, dark outline, transparent background. Color: #c8b478
40. **Tiny Spore** — 16x16 pixel art, tiny fungal spore, round green dot with outline, minimal, dark outline, transparent background. Color: #78a064
41. **Pox Node** — 16x16 pixel art, small pox lesion node, tan bump, minimal detail, dark outline, transparent background. Color: #c89664
42. **Cordyceps Sporeling** — 16x16 pixel art, tiny fungal spore with stubby stalk, orange-brown, minimal detail, dark outline, transparent background. Color: #c88c50

### Boss Enemies (48x48)
43. **Mega Rhinovirus** — 48x48 pixel art, massive rhinovirus, oversized spiky icosahedral body, glowing green eyes, imposing presence, boss creature, dark outline, transparent background
44. **Ultra Salmonella** — 48x48 pixel art, giant salmonella bacterium, massive flagella whipping, armored rod body, brown-orange, boss creature, dark outline, transparent background
45. **Omega Tuberculosis** — 48x48 pixel art, enormous tuberculosis bacterium, thick waxy armor, red-brown body, necrotic aura, boss creature, dark outline, transparent background
46. **Prion Prime** — 48x48 pixel art, colossal misfolded protein aggregate, crystalline tower structure, silver-blue glow, reality-warping aura, boss creature, dark outline, transparent background
47. **Superbug Supreme** — 48x48 pixel art, ultimate resistant bacterium, golden armor fully plated, glowing shield effect, crown-like protrusions, boss creature, dark outline, transparent background
48. **Pandemic Omega** — 48x48 pixel art, apocalyptic super-virus, shifting purple-magenta mass, multiple viral forms merged, dark energy, final boss creature, dark outline, transparent background
49. **Cordyceps Colossus** — 48x48 pixel art, massive parasitic fungal creature, multiple fruiting bodies, sprawling mycelium tendrils, orange-brown horror, boss creature, dark outline, transparent background
50. **Naegleria Devourer** — 48x48 pixel art, giant brain-eating amoeba, gaping food cup mouth, aggressive red pseudopods, terrifying, boss creature, dark outline, transparent background
51. **Biofilm Leviathan** — 48x48 pixel art, enormous biofilm colony, layered dome structure, multiple embedded organisms, teal fortress, boss creature, dark outline, transparent background
52. **Patient Zero** — 48x48 pixel art, humanoid silhouette pathogen source, all virus types emanating from body, ultimate origin, dark energy corona, boss creature, dark outline, transparent background

---

## 3. Tile Prompts (10 chapter themes)

### Base Style
> `40x40 pixel art, laboratory floor tile, top-down view, seamless tileable, dark outline, low contrast`

### Chapter Themes

#### 1. Clean Lab (white/gray/blue)
- **floor_0**: 40x40 pixel art, sterile white laboratory floor tile, clean linoleum, subtle blue-gray tint, minimal texture, seamless, top-down view
- **floor_1**: 40x40 pixel art, sterile white laboratory floor tile variant, slight scuff marks, blue-gray, seamless, top-down view
- **path**: 40x40 pixel art, clean laboratory corridor tile, lighter gray, directional arrow hint, seamless, top-down view
- **blocked**: 40x40 pixel art, laboratory bench/equipment, clean stainless steel surface, instruments on top, top-down view
- Colors: floor #2a2a34, path #374150, accent #5078b4

#### 2. Culture Lab (tan/brown)
- **floor_0**: 40x40 pixel art, warm-toned culture laboratory floor, amber-brown wood paneling, organic lab feel, seamless, top-down view
- **floor_1**: 40x40 pixel art, culture lab floor variant, brown tile with agar stain marks, warm, seamless, top-down view
- **path**: 40x40 pixel art, culture lab walkway, lighter tan corridor, seamless, top-down view
- **blocked**: 40x40 pixel art, culture lab bench, petri dishes and incubator, warm brown tones, top-down view
- Colors: floor #2a241e, path #413722, accent #b48c3c

#### 3. Biohazard Wing (yellow-green)
- **floor_0**: 40x40 pixel art, biohazard laboratory floor, olive-yellow warning tone, hazard stripe accents, seamless, top-down view
- **floor_1**: 40x40 pixel art, biohazard lab floor variant, chemical spill stain, yellow-green, seamless, top-down view
- **path**: 40x40 pixel art, biohazard corridor tile, yellow hazard markings, seamless, top-down view
- **blocked**: 40x40 pixel art, biohazard containment barrel, yellow-green warning labels, hazmat equipment, top-down view
- Colors: floor #26281e, path #3c3e2d, accent #c8b428

#### 4. Containment Zone (dark purple)
- **floor_0**: 40x40 pixel art, dark containment zone floor, deep purple-gray reinforced panels, heavy duty, seamless, top-down view
- **floor_1**: 40x40 pixel art, containment zone floor variant, cracked purple-gray panels, damage marks, seamless, top-down view
- **path**: 40x40 pixel art, containment zone corridor, reinforced walkway, dim purple lighting, seamless, top-down view
- **blocked**: 40x40 pixel art, containment zone barrier, heavy blast door segment, dark purple-gray, warning lights, top-down view
- Colors: floor #231e2a, path #37303e, accent #a03c46

#### 5. Outbreak Ward (red-brown)
- **floor_0**: 40x40 pixel art, outbreak ward floor, damaged red-brown tile, blood-stained appearance, urgent feel, seamless, top-down view
- **floor_1**: 40x40 pixel art, outbreak ward floor variant, cracked tile with red-brown stains, seamless, top-down view
- **path**: 40x40 pixel art, outbreak ward corridor, emergency lighting red tinge, seamless, top-down view
- **blocked**: 40x40 pixel art, overturned hospital gurney, red-brown emergency ward debris, medical equipment, top-down view
- Colors: floor #2a201e, path #413230, accent #c83c32

#### 6. Core Facility (navy blue)
- **floor_0**: 40x40 pixel art, high-tech core facility floor, deep navy blue panels, glowing circuit traces, seamless, top-down view
- **floor_1**: 40x40 pixel art, core facility floor variant, navy blue with active data lines, seamless, top-down view
- **path**: 40x40 pixel art, core facility corridor, illuminated navy walkway, tech glow, seamless, top-down view
- **blocked**: 40x40 pixel art, core facility server rack, navy blue with glowing indicators, tech equipment, top-down view
- Colors: floor #192030, path #283750, accent #32b4dc

#### 7. Underground Lab (dark gray/green)
- **floor_0**: 40x40 pixel art, underground laboratory floor, dark gray concrete with green moss patches, damp, seamless, top-down view
- **floor_1**: 40x40 pixel art, underground lab floor variant, cracked concrete, green mold growth, seamless, top-down view
- **path**: 40x40 pixel art, underground tunnel walkway, dark gray with green-tinted puddles, seamless, top-down view
- **blocked**: 40x40 pixel art, underground lab rubble, collapsed concrete with exposed pipes, green corrosion, top-down view
- Colors: floor #1e2820, path #2d3c2d, accent #4b7850

#### 8. Frozen Archive (ice blue)
- **floor_0**: 40x40 pixel art, frozen archive floor, ice-covered blue-white panels, frost crystal patterns, seamless, top-down view
- **floor_1**: 40x40 pixel art, frozen archive floor variant, thick ice layer, frozen specimens underneath, seamless, top-down view
- **path**: 40x40 pixel art, frozen archive walkway, cleared ice path with frost edges, blue-white, seamless, top-down view
- **blocked**: 40x40 pixel art, frozen archive storage unit, ice-encased cryo container, frost-covered, top-down view
- Colors: floor #1e2d3c, path #2d4664, accent #78c8e6

#### 9. Red Zone (red/black)
- **floor_0**: 40x40 pixel art, red zone hazardous floor, dark red-black scorched panels, danger stripes, seamless, top-down view
- **floor_1**: 40x40 pixel art, red zone floor variant, black charred surface with red cracks, seamless, top-down view
- **path**: 40x40 pixel art, red zone emergency path, glowing red edge markings on black, seamless, top-down view
- **blocked**: 40x40 pixel art, red zone wreckage, destroyed lab equipment, red emergency lights, black debris, top-down view
- Colors: floor #2a1414, path #3c1e1e, accent #c83232

#### 10. Ground Zero (neon blue/white)
- **floor_0**: 40x40 pixel art, ground zero laboratory floor, white-blue sterile extreme containment, glowing neon traces, seamless, top-down view
- **floor_1**: 40x40 pixel art, ground zero floor variant, bright neon blue cracks in white surface, energy emanating, seamless, top-down view
- **path**: 40x40 pixel art, ground zero pathway, neon blue illuminated walkway on white, seamless, top-down view
- **blocked**: 40x40 pixel art, ground zero containment pod, white capsule with neon blue energy field, extreme quarantine, top-down view
- Colors: floor #1e2d46, path #3246782, accent #50dcff

---

## 4. Effect Prompts

### Projectiles (8x8)
- **proj_dart**: 8x8 pixel art, small pointed dart projectile, metallic gray tip, motion line, dark outline, transparent background
- **proj_droplet_green**: 8x8 pixel art, green chemical droplet, round with trailing drop shape, transparent background
- **proj_droplet_purple**: 8x8 pixel art, purple chemical droplet, round with trailing drop shape, transparent background
- **proj_beam_red**: 8x8 pixel art, red laser beam segment, bright core with dim edges, transparent background
- **proj_beam_uv**: 8x8 pixel art, ultraviolet beam segment, purple-violet glow core, transparent background
- **proj_ice_shard**: 8x8 pixel art, small ice crystal shard, light blue with white highlight, transparent background
- **proj_bio_dart**: 8x8 pixel art, pink biological dart, organic shape, transparent background
- **proj_electric_bolt**: 8x8 pixel art, small lightning bolt, electric blue with white center, transparent background
- **proj_enzyme_glob**: 8x8 pixel art, amber enzyme globule, organic round shape, transparent background
- **proj_phage**: 8x8 pixel art, tiny bacteriophage silhouette, head and tail structure, teal, transparent background

### Zone Effects (32x32)
- **zone_acid**: 32x32 pixel art, acid pool ground effect, bubbling green liquid, translucent, top-down view, transparent background
- **zone_cryo**: 32x32 pixel art, frozen ground effect, ice crystals and frost pattern, blue-white, top-down view, transparent background
- **zone_fire**: 32x32 pixel art, fire ground effect, small flames and embers, orange-red, top-down view, transparent background
- **zone_steam**: 32x32 pixel art, steam cloud ground effect, white vapor wisps, translucent, top-down view, transparent background
- **zone_bio**: 32x32 pixel art, biological contamination ground effect, pink organic residue, top-down view, transparent background
- **zone_electric**: 32x32 pixel art, electrified ground effect, crackling blue sparks, top-down view, transparent background

### Status Effect Icons (16x16)
- **status_slow**: 16x16 pixel art, slow debuff icon, blue snowflake or clock, dark outline, transparent background
- **status_dot**: 16x16 pixel art, damage-over-time icon, red droplets or skull, dark outline, transparent background
- **status_sterilized**: 16x16 pixel art, sterilized debuff icon, white sparkle or crossed-out bacteria, transparent background
- **status_frozen**: 16x16 pixel art, frozen status icon, ice crystal blue-white, dark outline, transparent background
- **status_marked**: 16x16 pixel art, marked target icon, pink crosshair or eye, dark outline, transparent background
- **status_catalyzed**: 16x16 pixel art, catalyzed debuff icon, purple swirl or reaction symbol, dark outline, transparent background
- **status_burning**: 16x16 pixel art, burning status icon, orange flame, dark outline, transparent background
- **status_shielded**: 16x16 pixel art, shield buff icon, blue shield or bubble, dark outline, transparent background

---

## 5. UI Element Prompts

### Tower Icons (32x32, for side panel)
> Same as tower idle prompts but simplified for icon use. Flat, clear silhouette, no animation.

### Ability Icons (32x32)
- **ability_iso_wash**: 32x32 pixel art, isopropyl alcohol wash icon, spray bottle with sparkle, green, dark outline, transparent background
- **ability_freeze**: 32x32 pixel art, emergency freeze icon, snowflake burst, ice blue, dark outline, transparent background
- **ability_uv_flash**: 32x32 pixel art, UV flash icon, bright purple-white starburst, dark outline, transparent background
- **ability_quarantine**: 32x32 pixel art, quarantine barrier icon, crossed barriers, red/yellow, dark outline, transparent background
- **ability_adrenaline**: 32x32 pixel art, adrenaline surge icon, upward arrow with speed lines, red, dark outline, transparent background
- **ability_power**: 32x32 pixel art, emergency power icon, lightning bolt on battery, yellow, dark outline, transparent background

### Resource Icons (16x16)
- **icon_coin**: 16x16 pixel art, gold coin, shiny, simple, dark outline, transparent background
- **icon_heart**: 16x16 pixel art, red heart, health/lives, dark outline, transparent background
- **icon_battery**: 16x16 pixel art, blue battery, power indicator, dark outline, transparent background
- **icon_star_filled**: 16x16 pixel art, filled gold star, achievement/rating, dark outline, transparent background
- **icon_star_empty**: 16x16 pixel art, empty gray star outline, dark outline, transparent background
- **icon_wave**: 16x16 pixel art, wave number indicator, sine wave symbol, dark outline, transparent background
- **icon_rp**: 16x16 pixel art, research point icon, flask or atom symbol, purple, dark outline, transparent background

### Buttons
- **btn_play**: 32x16 pixel art, play/start button, green right-pointing triangle, rounded rectangle, dark outline
- **btn_pause**: 32x16 pixel art, pause button, two vertical bars, gray, rounded rectangle, dark outline
- **btn_speed**: 32x16 pixel art, fast-forward button, double right arrows, blue, rounded rectangle, dark outline
- **btn_menu**: 32x16 pixel art, menu button, three horizontal bars (hamburger), gray, rounded rectangle, dark outline

---

## 6. Damage Type Color Reference

| Damage Type | Primary | Secondary | Accent |
|------------|---------|-----------|--------|
| Heat | #ff8c32 (orange) | #ff5a1e (red-orange) | #ffc864 (light orange) |
| Chemical | #50dc50 (green) | #32aa32 (dark green) | #78ff78 (light green) |
| Cold | #78c8ff (ice blue) | #50a0dc (blue) | #b4e6ff (white-blue) |
| Light | #b464ff (purple) | #8c3cdc (dark purple) | #d296ff (light purple) |
| Physical | #b4b4be (silver) | #8c8c96 (gray) | #dcdce6 (light silver) |
| Bio | #ff78b4 (pink) | #dc50a0 (dark pink) | #ffaad2 (light pink) |
| None | #dcbe32 (gold) | #b49614 (dark gold) | #ffe664 (light gold) |
