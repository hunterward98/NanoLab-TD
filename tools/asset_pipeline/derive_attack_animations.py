"""Mechanic-specific tower attack animation generators.

Each function takes a base sprite image and glow color, then returns a list
of PIL Images representing the attack animation frames. All modifications are
deterministic transforms of the base image, guaranteeing frame-to-frame
visual consistency.

Usage:
    from derive_attack_animations import get_attack_frames
    frames = get_attack_frames(base_img, "TARGETED_CONE", glow_color, 5)
"""

import math
import os
import sys

from PIL import Image

sys.path.insert(0, os.path.dirname(__file__))

from pixel_utils import (
    copy_frame, create_sprite, glow_circle, circle_outline,
    offset_sprite, additive_glow, radial_glow_img,
    cone_fill_img, arc_segment_img, ring_outline_img,
    lightning_branch_img, white_flash, draw_droplet, draw_small_dots,
    line as draw_line,
)


def get_attack_frames(base_img, mechanic, glow_color, frame_count):
    """Dispatch to the correct mechanic-specific attack generator."""
    generators = {
        "PASSIVE_AOE": _passive_aoe,
        "TARGETED_CONE": _targeted_cone,
        "KNOCKBACK_AURA": _knockback_aura,
        "LOCK_ON_BEAM": _lock_on_beam,
        "BURST_AOE": _burst_aoe,
        "ZONE_DROP": _zone_drop,
        "SLOW_AURA": _slow_aura,
        "DIRECTIONAL": _directional,
        "DART_SHOOTER": _dart_shooter,
        "BATTERY_GEN": _battery_gen,
        "CHAIN_LIGHTNING": _chain_lightning,
        "DEPLOY_SWARM": _deploy_swarm,
        "TETHER_BEAM": _tether_beam,
    }
    gen = generators.get(mechanic, _passive_aoe)
    return gen(base_img, glow_color, frame_count)


# ---------------------------------------------------------------------------
# Mechanic generators
# ---------------------------------------------------------------------------

def _passive_aoe(base_img, glow_color, frame_count):
    """Pulsing radial glow ring expanding/contracting from tower center."""
    size = base_img.width
    cx, cy = size // 2, size // 2
    rgb = (glow_color[0], glow_color[1], glow_color[2])
    frames = []
    for i in range(frame_count):
        f = copy_frame(base_img)
        phase = (i / frame_count) * 2 * math.pi
        radius = 6 + int(6 * (0.5 + 0.5 * math.sin(phase)))
        intensity = 0.4 + 0.6 * (0.5 + 0.5 * math.sin(phase))
        glow = radial_glow_img(size, cx, cy - 2, radius, rgb, intensity)
        f = additive_glow(f, glow)
        ring = ring_outline_img(size, cx, cy - 2, radius, rgb + (120,),
                                thickness=1, intensity=intensity * 0.6)
        f = additive_glow(f, ring)
        frames.append(f)
    return frames


def _targeted_cone(base_img, glow_color, frame_count):
    """Spray particles fanning outward in a ~45-degree cone to the right."""
    size = base_img.width
    cx, cy = size // 2, size // 2
    rgb = (glow_color[0], glow_color[1], glow_color[2])
    frames = []
    for i in range(frame_count):
        f = copy_frame(base_img)
        frac = (i + 1) / frame_count
        length = 4 + int(12 * frac)
        intensity = 1.0 - frac * 0.4
        cone = cone_fill_img(size, cx, cy, 0.0, math.pi / 4, length,
                             rgb, intensity)
        f = additive_glow(f, cone)
        # Add particle dots along the cone
        import random
        rng = random.Random(42 + i)
        positions = []
        for _ in range(3 + i * 2):
            angle = rng.uniform(-math.pi / 8, math.pi / 8)
            dist = rng.uniform(3, length)
            px = int(cx + math.cos(angle) * dist)
            py = int(cy + math.sin(angle) * dist)
            positions.append((px, py))
        dots = draw_small_dots(size, positions, rgb + (200,), dot_radius=1)
        f = additive_glow(f, dots)
        frames.append(f)
    return frames


def _knockback_aura(base_img, glow_color, frame_count):
    """Concentric expanding ring outlines with decreasing opacity."""
    size = base_img.width
    cx, cy = size // 2, size // 2
    rgb = (glow_color[0], glow_color[1], glow_color[2])
    frames = []
    for i in range(frame_count):
        f = copy_frame(base_img)
        frac = (i + 1) / frame_count
        # Primary expanding ring
        r1 = 3 + int(12 * frac)
        alpha1 = int(200 * (1.0 - frac * 0.6))
        ring1 = ring_outline_img(size, cx, cy, r1,
                                 rgb + (alpha1,), thickness=1)
        f = additive_glow(f, ring1)
        # Secondary trailing ring (smaller, fainter)
        if i > 0:
            r2 = 3 + int(12 * (frac - 1.0 / frame_count))
            alpha2 = int(100 * (1.0 - frac * 0.8))
            ring2 = ring_outline_img(size, cx, cy, r2,
                                     rgb + (max(0, alpha2),), thickness=1)
            f = additive_glow(f, ring2)
        frames.append(f)
    return frames


def _lock_on_beam(base_img, glow_color, frame_count):
    """Bright beam charging then stabilizing, with glow halo at origin."""
    size = base_img.width
    cx, cy = size // 2, size // 2
    rgb = (glow_color[0], glow_color[1], glow_color[2])
    barrel_x = cx + 4
    barrel_y = cy - 2
    frames = []
    for i in range(frame_count):
        f = copy_frame(base_img)
        frac = (i + 1) / frame_count
        # Charge-up glow at barrel
        charge_r = 2 + int(3 * min(1.0, frac * 2))
        charge_intensity = min(1.0, frac * 2)
        glow = radial_glow_img(size, barrel_x, barrel_y, charge_r,
                               rgb, charge_intensity)
        f = additive_glow(f, glow)
        # Beam extends once charged (after 40% of frames)
        if frac > 0.4:
            beam_frac = (frac - 0.4) / 0.6
            beam_len = int(12 * beam_frac)
            beam = create_sprite(size, size)
            end_x = min(size - 1, barrel_x + beam_len)
            draw_line(beam, barrel_x, barrel_y, end_x, barrel_y,
                      rgb + (220,))
            # Beam width: draw adjacent lines for thickness
            if beam_len > 4:
                draw_line(beam, barrel_x, barrel_y - 1, end_x, barrel_y - 1,
                          rgb + (120,))
                draw_line(beam, barrel_x, barrel_y + 1, end_x, barrel_y + 1,
                          rgb + (120,))
            f = additive_glow(f, beam)
        frames.append(f)
    return frames


def _burst_aoe(base_img, glow_color, frame_count):
    """Recoil -> white flash -> expanding particle ring."""
    size = base_img.width
    cx, cy = size // 2, size // 2
    rgb = (glow_color[0], glow_color[1], glow_color[2])
    frames = []
    for i in range(frame_count):
        frac = i / max(1, frame_count - 1)
        if frac < 0.2:
            # Recoil: shift sprite 1px inward
            f = offset_sprite(base_img, 0, 1)
        elif frac < 0.4:
            # White flash overlay
            f = white_flash(base_img, 0.4)
        else:
            # Expanding ring
            f = copy_frame(base_img)
            ring_frac = (frac - 0.4) / 0.6
            r = 4 + int(10 * ring_frac)
            alpha = int(180 * (1.0 - ring_frac))
            ring = ring_outline_img(size, cx, cy, r,
                                    rgb + (max(0, alpha),), thickness=2)
            f = additive_glow(f, ring)
        frames.append(f)
    return frames


def _zone_drop(base_img, glow_color, frame_count):
    """Droplet detaching from nozzle and falling with splash ring."""
    size = base_img.width
    cx = size // 2
    nozzle_y = size // 2 + 2
    rgb = (glow_color[0], glow_color[1], glow_color[2])
    drop_color = rgb + (230,)
    frames = []
    for i in range(frame_count):
        f = copy_frame(base_img)
        frac = (i + 1) / frame_count
        # Droplet falls from nozzle
        drop_y = nozzle_y + int((size - nozzle_y - 4) * frac)
        drop = draw_droplet(size, cx, drop_y, 2, drop_color)
        f = additive_glow(f, drop)
        # Splash ring appears near bottom on last frames
        if frac > 0.6:
            splash_frac = (frac - 0.6) / 0.4
            splash_r = 1 + int(4 * splash_frac)
            splash_alpha = int(150 * (1.0 - splash_frac))
            splash = ring_outline_img(size, cx, size - 4, splash_r,
                                      rgb + (max(0, splash_alpha),))
            f = additive_glow(f, splash)
        frames.append(f)
    return frames


def _slow_aura(base_img, glow_color, frame_count):
    """Rotating arc segments around tower."""
    size = base_img.width
    cx, cy = size // 2, size // 2
    rgb = (glow_color[0], glow_color[1], glow_color[2])
    frames = []
    num_arcs = 3
    arc_length = math.pi / 3
    for i in range(frame_count):
        f = copy_frame(base_img)
        rotation = (i / frame_count) * 2 * math.pi
        for a in range(num_arcs):
            base_angle = rotation + (a * 2 * math.pi / num_arcs)
            start = base_angle
            end = base_angle + arc_length
            arc = arc_segment_img(size, cx, cy, 10, start, end,
                                  rgb + (160,), thickness=1, intensity=0.8)
            f = additive_glow(f, arc)
        # Inner glow
        glow = radial_glow_img(size, cx, cy, 5, rgb, 0.3)
        f = additive_glow(f, glow)
        frames.append(f)
    return frames


def _directional(base_img, glow_color, frame_count):
    """Flame/beam extending rightward from barrel.

    Pre-generated pointing right (east). The Godot sprite rotates at runtime
    to match the tower's direction_angle.
    """
    size = base_img.width
    cx, cy = size // 2, size // 2
    rgb = (glow_color[0], glow_color[1], glow_color[2])
    barrel_x = cx + 3
    frames = []
    for i in range(frame_count):
        f = copy_frame(base_img)
        frac = (i + 1) / frame_count
        # Flame/beam tapers from barrel rightward
        flame_len = 4 + int(8 * frac)
        end_x = min(size - 1, barrel_x + flame_len)
        # Draw tapered flame shape
        flame = create_sprite(size, size)
        for px in range(barrel_x, end_x + 1):
            dist = px - barrel_x
            width_frac = 1.0 - (dist / max(1, flame_len))
            half_w = max(0, int(3 * width_frac))
            alpha = int(200 * width_frac * frac)
            for dy in range(-half_w, half_w + 1):
                py = cy + dy
                if 0 <= px < size and 0 <= py < size:
                    flame.putpixel((px, py), rgb + (min(255, alpha),))
        f = additive_glow(f, flame)
        # Glow at barrel origin
        glow = radial_glow_img(size, barrel_x, cy, 3, rgb, frac * 0.7)
        f = additive_glow(f, glow)
        frames.append(f)
    return frames


def _dart_shooter(base_img, glow_color, frame_count):
    """Recoil -> muzzle flash -> dart projectile moving away."""
    size = base_img.width
    cx, cy = size // 2, size // 2
    rgb = (glow_color[0], glow_color[1], glow_color[2])
    barrel_x = cx + 4
    barrel_y = cy - 1
    frames = []
    for i in range(frame_count):
        frac = i / max(1, frame_count - 1)
        if frac < 0.2:
            # Recoil: shift 1px backward
            f = offset_sprite(base_img, -1, 0)
        elif frac < 0.4:
            # Muzzle flash
            f = copy_frame(base_img)
            flash = radial_glow_img(size, barrel_x, barrel_y, 4,
                                    (255, 255, 200), 0.9)
            f = additive_glow(f, flash)
        else:
            # Dart moving away
            f = copy_frame(base_img)
            dart_frac = (frac - 0.4) / 0.6
            dart_x = barrel_x + int(10 * dart_frac)
            if dart_x < size:
                dart = create_sprite(size, size)
                # Small 3px horizontal dart
                for dx in range(3):
                    px = dart_x + dx
                    if 0 <= px < size:
                        dart.putpixel((px, barrel_y), rgb + (220,))
                f = additive_glow(f, dart)
            # Fading trail
            trail_alpha = int(80 * (1.0 - dart_frac))
            if trail_alpha > 0:
                trail = create_sprite(size, size)
                for tx in range(barrel_x, min(size, dart_x)):
                    trail.putpixel((tx, barrel_y),
                                   rgb + (max(0, trail_alpha),))
                f = additive_glow(f, trail)
        frames.append(f)
    return frames


def _battery_gen(base_img, glow_color, frame_count):
    """Golden sparkle pixels flowing toward center (harvest pulse)."""
    size = base_img.width
    cx, cy = size // 2, size // 2
    gold = (255, 220, 80)
    frames = []
    import random
    rng = random.Random(99)
    # Pre-generate sparkle start positions along edges
    sparkles = []
    for _ in range(8):
        angle = rng.uniform(0, 2 * math.pi)
        dist = size // 2 - 2
        sx = int(cx + math.cos(angle) * dist)
        sy = int(cy + math.sin(angle) * dist)
        sparkles.append((sx, sy))

    for i in range(frame_count):
        f = copy_frame(base_img)
        frac = (i + 1) / frame_count
        positions = []
        for sx, sy in sparkles:
            # Sparkle moves from edge toward center
            px = int(sx + (cx - sx) * frac)
            py = int(sy + (cy - sy) * frac)
            positions.append((px, py))
        dots = draw_small_dots(size, positions, gold + (180,), dot_radius=1)
        f = additive_glow(f, dots)
        # Growing center glow as energy accumulates
        glow = radial_glow_img(size, cx, cy, 3 + int(3 * frac),
                               gold, 0.3 + 0.4 * frac)
        f = additive_glow(f, glow)
        frames.append(f)
    return frames


def _chain_lightning(base_img, glow_color, frame_count):
    """Charge glow -> branching lightning bolt -> afterglow fade."""
    size = base_img.width
    cx, cy = size // 2, size // 2
    rgb = (glow_color[0], glow_color[1], glow_color[2])
    emitter_x = cx + 3
    emitter_y = cy - 2
    target_x = size - 3
    target_y = cy + 2
    frames = []
    for i in range(frame_count):
        f = copy_frame(base_img)
        frac = i / max(1, frame_count - 1)
        if frac < 0.3:
            # Charge buildup
            charge_intensity = frac / 0.3
            glow = radial_glow_img(size, emitter_x, emitter_y, 4,
                                   rgb, charge_intensity)
            f = additive_glow(f, glow)
        elif frac < 0.7:
            # Lightning bolt active
            bolt_alpha = 220
            bolt_color = rgb + (bolt_alpha,)
            bolt = lightning_branch_img(size, emitter_x, emitter_y,
                                        target_x, target_y,
                                        bolt_color, seed=42 + i,
                                        branch_prob=0.4)
            f = additive_glow(f, bolt)
            # Emitter glow
            glow = radial_glow_img(size, emitter_x, emitter_y, 3, rgb, 0.8)
            f = additive_glow(f, glow)
        else:
            # Afterglow fade
            fade_frac = (frac - 0.7) / 0.3
            fade_alpha = int(150 * (1.0 - fade_frac))
            bolt_color = rgb + (max(0, fade_alpha),)
            bolt = lightning_branch_img(size, emitter_x, emitter_y,
                                        target_x, target_y,
                                        bolt_color, seed=42 + i - 1,
                                        branch_prob=0.3)
            f = additive_glow(f, bolt)
        frames.append(f)
    return frames


def _deploy_swarm(base_img, glow_color, frame_count):
    """Hatch darkens -> small dots emanating outward in arc."""
    size = base_img.width
    cx, cy = size // 2, size // 2
    rgb = (glow_color[0], glow_color[1], glow_color[2])
    hatch_y = cy + 2
    frames = []
    import random
    rng = random.Random(77)
    # Pre-generate swarm unit directions
    swarm_angles = [rng.uniform(-math.pi / 3, math.pi / 3) for _ in range(6)]

    for i in range(frame_count):
        frac = (i + 1) / frame_count
        if frac < 0.4:
            # Hatch opening: darken a region on sprite
            f = copy_frame(base_img)
            dark_frac = frac / 0.4
            pixels = f.load()
            for py in range(hatch_y - 2, min(size, hatch_y + 3)):
                for px in range(cx - 2, min(size, cx + 3)):
                    if 0 <= px < size and 0 <= py < size:
                        r, g, b, a = pixels[px, py]
                        if a > 0:
                            factor = 1.0 - dark_frac * 0.5
                            pixels[px, py] = (int(r * factor), int(g * factor),
                                              int(b * factor), a)
        else:
            # Swarm units emanating outward
            f = copy_frame(base_img)
            swarm_frac = (frac - 0.4) / 0.6
            positions = []
            for angle in swarm_angles:
                dist = 3 + int(10 * swarm_frac)
                px = int(cx + math.cos(angle) * dist)
                py = int(hatch_y + math.sin(angle) * dist)
                positions.append((px, py))
            dots = draw_small_dots(size, positions, rgb + (200,), dot_radius=1)
            f = additive_glow(f, dots)
        frames.append(f)
    return frames


def _tether_beam(base_img, glow_color, frame_count):
    """Energy node glow -> beam with oscillating brightness."""
    size = base_img.width
    cx, cy = size // 2, size // 2
    rgb = (glow_color[0], glow_color[1], glow_color[2])
    node_x, node_y = cx, cy - 2
    target_x = size - 4
    target_y = cy + 1
    frames = []
    for i in range(frame_count):
        f = copy_frame(base_img)
        frac = (i + 1) / frame_count
        # Oscillating beam brightness
        phase = (i / frame_count) * 2 * math.pi
        brightness = 0.5 + 0.5 * math.sin(phase)
        # Node glow
        glow = radial_glow_img(size, node_x, node_y, 4,
                               rgb, 0.4 + 0.4 * brightness)
        f = additive_glow(f, glow)
        # Beam line
        beam_alpha = int(120 + 100 * brightness)
        beam = create_sprite(size, size)
        draw_line(beam, node_x, node_y, target_x, target_y,
                  rgb + (beam_alpha,))
        f = additive_glow(f, beam)
        # Small orbiting particle
        orbit_angle = (i / frame_count) * 2 * math.pi
        mid_x = (node_x + target_x) // 2
        mid_y = (node_y + target_y) // 2
        orb_x = int(mid_x + math.cos(orbit_angle) * 3)
        orb_y = int(mid_y + math.sin(orbit_angle) * 3)
        dot = draw_small_dots(size, [(orb_x, orb_y)], rgb + (220,))
        f = additive_glow(f, dot)
        frames.append(f)
    return frames
