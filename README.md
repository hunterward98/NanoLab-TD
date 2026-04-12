# NanoLab TD

A 2D pixel art tower defense game set in a laboratory, defending against microscopic pathogens. Built with Godot 4.3 and GDScript.

## About

This game is heavily AI-driven — 100% of the code has been written by AI as an experiment. This was achieved through a comprehensive plan development strategy. After attempting to make this game with my own game engine and having AI write most of the code, I shifted my development strategy to work faster. After learning from my experience and reading blogs, I shifted towards using the Godot game engine. Then, I spent a few days writing plans in my free time. After writing a comprehensive master plan, I had Claude Code separate it into multiple plans to implement. From there, I added to the plans myself, clarified design choices through a round of questions, and had Claude Code implement almost all of the plans in a single day. QA and gameplay testing through Claude Code is still a work in progress, but I suggested we make a bot to play our game and verify each level can be beaten.

## Requirements

- [Godot 4.3](https://godotengine.org/download/) (GL Compatibility renderer)
- Python 3 + Pillow (only for asset pipeline tools)

## Running the Game

```bash
# Run the game
~/.local/bin/godot --path ~/games

# Or if Godot is on your PATH
godot --path ~/games
```

## Opening in the Editor

```bash
~/.local/bin/godot --editor --path ~/games
```

## Tools

```bash
# Validate project (check for script errors)
timeout 15 ~/.local/bin/godot --headless 2>&1 | grep "SCRIPT ERROR"

# Run balance verification
~/.local/bin/godot --headless --path ~/games --scene res://tools/balance/balance_verify.tscn

# Run stress test
~/.local/bin/godot --headless --path ~/games --scene res://tools/stress_test/stress_test.tscn

# Regenerate sprites
pip3 install Pillow
python3 tools/asset_pipeline/generate_all.py --all

# Validate locale files
python3 tools/locale/validate_locale.py
```

## Targets

- Steam (Windows / macOS / Linux)
- iOS App Store
- Google Play Store
