class_name FrameBudget
extends RefCounted

## Frame budget helper — detects when frame time exceeds the target
## and provides skip flags that game systems can use to shed load.

## Target frame times (seconds)
const TARGET_60FPS: float = 1.0 / 60.0
const TARGET_30FPS: float = 1.0 / 30.0

## How many consecutive slow frames before activating skip mode
const SLOW_FRAME_THRESHOLD: int = 3

var _slow_frame_count: int = 0
var _skip_particles: bool = false
var _reduce_animations: bool = false
var _target_frame_time: float = TARGET_60FPS

func _init(target_fps: int = 60) -> void:
	_target_frame_time = 1.0 / float(target_fps)

## Call at the start of each frame with the previous frame's delta.
## Updates skip flags based on whether we're over budget.
func update(dt: float) -> void:
	if dt > _target_frame_time * 1.2:  # 20% over budget
		_slow_frame_count += 1
	else:
		_slow_frame_count = maxi(_slow_frame_count - 1, 0)

	_skip_particles = _slow_frame_count >= SLOW_FRAME_THRESHOLD
	_reduce_animations = _slow_frame_count >= SLOW_FRAME_THRESHOLD + 2

## True when particles should be skipped for this frame.
func should_skip_particles() -> bool:
	return _skip_particles

## True when distant entity animations should run at reduced rate.
func should_reduce_animations() -> bool:
	return _reduce_animations

## Reset counters (e.g., when pausing/unpausing).
func reset() -> void:
	_slow_frame_count = 0
	_skip_particles = false
	_reduce_animations = false
