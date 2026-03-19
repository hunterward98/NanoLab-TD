# Project Summary
This project will be codenamed Nano TD. Nano TD is a tower defense game, where the player is a research scientist in a nanobot lab. Their main goal is to research ways to fight off deadly viruses, pathogens, bacteria, parasites, and other harmful things at the microscopic level. The game will use godot game engine.

# Revenue
## Ads
On mobile versions of the game, there will be ads if the player has not paid to unlock the remainder of the game.
## Game unlock
The game will be free to download and play the first stage. To unlock the rest of the stages and the content offered with those stages, they will need to pay $2.99. Instead of paying money, players may also watch $7 worth of ad revenue in order to unlock it. Do not implement this if it violates Google or Apple Terms of Service, or will bar us from publishing on the app stores. Unlocking this will remove ads completely and unlock the remainder of the game, as if they had simply paid for it.
## Research Points
Research Points are a currency used to upgrade towers. Players may pay $0.99 to get 5 points, or can watch a series of ads equivalent to $5 in ad revenue to unlock it. Do not implement this if it violates Google or Apple Terms of Service, or will bar us from publishing on the app stores.

# Basic Gameplay Loop
Player goes to the main menu and can access a “map” and view up to ten different stages. They select a level, then they are faced with waves of enemies.
## First Level
The first level features a tutorial and shows the player how to play the game. It walks them through tower placement, hitting the start button to start a wave, hitting the speed increase to speed up the game, upgrading their tower, and explaining wave enemy previews.Once the first level is won, the player is then taken to the research lab, and is walked through how tower unlocks work.
## Level End
Once the “health” of the player is depleted, a defeat screen appears. It prompts the player to retry the level, or go to the research lab. If all enemies are defeated, a screen summarizing level results and stats is displayed. Then, the player can choose to go to the research lab or move on to the next level.

# Gameplay
The first stage is free for all players, and the rest are unlocked via in app purchases. Each stage is themed to a specific laboratory. These should be modeled off of famous laboratories that do research in these fields, and the enemies they face should be coherent with the lab they are currently playing in.
## Active gameplay
The player has abilities with cooldowns that extend their ability to fight off enemies. The first ability is an AoE ability, where the player can tap on the path and cover it with iso alcohol. As enemies move through, their health slowly degrades. Alcohol will then evaporate over time the next 10 seconds (at 1x speed)
## Towers
### Unlocking Towers
There will be 20 total different towers. 2 new towers are available in each stage. 1 tower is unlocked for the player automatically, and the other tower is unlocked by paying research points. There are already towers generated in code, but I want to make sure all towers fit this paradigm and we have the appropriate amount of towers.
### Upgrading towers
Towers will have two upgrade paths to upgrade from in game. This is offered after the second or third upgrade, with the upgrade path either being the final upgrade, or second upgrade offered.
### Tower selection and variety
Each tower will have a “core” way of fighting off these pathogens. For example, one tower might generate heat as heat can kill certain pathogens. An upgrade to this tower may look like a more intense way to offer heat, or similar.
### Tower behavior
Towers have attack behaviors which can be configured per tower. By default, towers will attack the enemy furthest along the level. Other settings include “closest”, “first” (least farthest), “strongest” which change which enemy that tower specifically targets. This option is available in the upgrade menu.

## Enemies
There will be a total of 40 different enemies in the whole game. Some enemies will be basic, others will have special properties or gameplay characteristics to them. 30 enemies will be particularly weak and or strong against certain tower attack types. 15 enemies will have abilities that make them harder to defend or simply more annoying. As an example, one might split into two weaker enemies once defeated.

## Levels
Levels are simple. Each level will offer a different path for enemies to enter and "pass through defenses" where passing through defenses take away lives. Levels can have random objects that are thematic to the current laboratory to restrict tower placement. There can be multiple entrances for enemies, but only one way to exit (that means paths must converge if there are multiple entrances).

# Assets
This game will use pixel art as its main design. The goal is to emphasize this pixel art style, and not have 16x16 sprite appear to be very small on screen. In fact, a 16x16 sprite should be 32x32. This will apply to everything in this game to heavily emphasize the art style.
## Sprites, maps, UI
All of these assets will be generated using PixelLab. Create prompts for each asset required. No asset should be smaller than 64x64. Pixellab MCP is installed.
### Maps
Maps for each stage should appear similar in theme. They will use pixel art.
### Animations
Each tower will move, if it makes sense, to "aim" at enemies. Each tower's attack will be visible as a projectile, or area affect if applicable. Enemies will hop up and down, crawl progressively, move smoothly, or some other fun way to animate their movement.
## Sounds
### Effects
Each tower will have a sound effect. Specifications and characteristics of the sounds should be added to a SOUNDS.md file that specify where to upload the sound, what the sound represents, how the sound should sound, what file type, the approximate length of the effect, and other important information for me to properly create the effect.
### Music
At all points in the game, there will be music. There will be music in the main menu, the level select, and in the research lab. Transitions between one of these menus and into the main game should be seamless. This could possibly be done with effects or with some sound mixing. Each stage/laboratory will have a unique soundtrack. I want the soundtrack to change based on what's going on in the game. This will be similar to Doom 2016, where Mick was able to take game state and play an appropriate section of music. Provide key information and suggestions on how I can best compose my music (key, BPM, etc). I was thinking about generating short loops with our own effects in order to quickly transition into different types of music tracks. For example, the level music will be calm until the wave is started by the player. Then, the music will become more intense once enemies spawn in. If there are multiple enemies more than halfway through the level, the music becomes very frantic and we play a "frantic" version of our soundtrack loop. 