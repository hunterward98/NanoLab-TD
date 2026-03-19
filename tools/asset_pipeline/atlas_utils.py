"""Utilities for frame naming, directory management, and atlas metadata generation."""

import os
import json
from config import (
    TOWER_IDLE_DURATION, TOWER_ATTACK_DURATION, TOWER_PLACEMENT_DURATION,
    TOWER_DESTRUCTION_DURATION, TOWER_POWERDOWN_DURATION,
    ENEMY_MOVE_DURATION, ENEMY_DEATH_DURATION, ENEMY_SPECIAL_DURATION,
)
from pixel_utils import save_png


def frame_name(entity, variant, anim, index):
    """Generate a standardized frame filename.
    e.g., halogen_lamp_base_idle_0"""
    if variant:
        return f"{entity}_{variant}_{anim}_{index}"
    return f"{entity}_{anim}_{index}"


def save_frames(frames, output_dir, entity, variant, anim, entity_subdir=""):
    """Save a list of frame images to the output directory.

    If entity_subdir is set, files are written into output_dir/entity_subdir/
    with the entity_subdir prefix stripped from filenames. atlas_packer
    reconstructs the full sprite name from subdir + filename.

    Returns list of full frame names (for animations.json).
    """
    if entity_subdir:
        dest = os.path.join(output_dir, entity_subdir)
    else:
        dest = output_dir
    os.makedirs(dest, exist_ok=True)
    names = []
    for i, img in enumerate(frames):
        full_name = frame_name(entity, variant, anim, i)
        if entity_subdir:
            # Strip subdir prefix from filename (atlas_packer will prepend it)
            short_name = full_name[len(entity_subdir) + 1:]
            path = os.path.join(dest, f"{short_name}.png")
        else:
            path = os.path.join(dest, f"{full_name}.png")
        save_png(img, path)
        names.append(full_name)
    return names


def get_duration(entity_type, anim_name):
    """Get the frame duration for an animation."""
    durations = {
        "tower": {
            "idle": TOWER_IDLE_DURATION, "attack": TOWER_ATTACK_DURATION,
            "placement": TOWER_PLACEMENT_DURATION,
            "destruction": TOWER_DESTRUCTION_DURATION,
            "power_down": TOWER_POWERDOWN_DURATION,
        },
        "enemy": {
            "move": ENEMY_MOVE_DURATION, "death": ENEMY_DEATH_DURATION,
            "special": ENEMY_SPECIAL_DURATION,
        },
    }
    return durations.get(entity_type, {}).get(anim_name, 0.15)


def is_looping(anim_name):
    """Whether an animation should loop."""
    return anim_name in ("idle", "move")


def build_animations_json(frame_registry, output_path):
    """Build animations.json from a registry of saved frames.

    frame_registry = {
        "halogen_lamp_base": {
            "entity_type": "tower",
            "anims": {
                "idle": ["halogen_lamp_base_idle_0", ...],
                "attack": [...]
            }
        }
    }

    The frame names reference sprites in the atlas JSON (produced by atlas_packer).
    """
    animations = {}
    for key, data in frame_registry.items():
        etype = data["entity_type"]
        anims = {}
        for anim_name, frame_names in data["anims"].items():
            dur = get_duration(etype, anim_name)
            anims[anim_name] = {
                "frames": [
                    {"sprite": name, "duration": dur, "pivot": [0.5, 0.5]}
                    for name in frame_names
                ],
                "looping": is_looping(anim_name),
            }
        animations[key] = anims

    with open(output_path, "w") as f:
        json.dump({"animations": animations}, f, indent=2)
    print(f"Wrote {output_path} ({len(animations)} animation sets)")
