class_name RenderCuller
extends RefCounted

## Off-screen entity culling — hides entities outside the camera viewport
## to reduce draw calls. Only active when camera is zoomed in (zoom < 1.0).
## Adds a 1-cell margin beyond the viewport for smooth transitions.

const MARGIN := GameState.CELL_SIZE  # 1 cell margin

## Cull entities in the given container based on camera viewport.
## At default zoom (1.0x), everything fits on screen, so culling is skipped.
static func cull_entities(camera: Camera2D, containers: Array[Node2D]) -> void:
	if camera == null:
		return
	# At 1.0x zoom or wider, everything is visible — skip culling
	if camera.zoom.x <= 1.0 and camera.zoom.y <= 1.0:
		_show_all(containers)
		return
	var viewport_rect := _get_viewport_rect(camera)
	for container in containers:
		if container == null:
			continue
		_cull_container(container, viewport_rect)

## Calculate the world-space rect visible through the camera.
static func _get_viewport_rect(camera: Camera2D) -> Rect2:
	var viewport_size := camera.get_viewport_rect().size
	var half_size: Vector2 = viewport_size / (2.0 * camera.zoom)
	var center: Vector2 = camera.global_position
	return Rect2(
		center.x - half_size.x - MARGIN,
		center.y - half_size.y - MARGIN,
		half_size.x * 2.0 + MARGIN * 2.0,
		half_size.y * 2.0 + MARGIN * 2.0
	)

## Set visibility for each child based on viewport intersection.
static func _cull_container(container: Node2D, vp_rect: Rect2) -> void:
	for child in container.get_children():
		var in_view: bool = vp_rect.has_point(child.position)
		child.visible = in_view
		# Pause sprite animation for off-screen entities to save CPU
		if child.has_method("get_node"):
			var sprite := child.get("_sprite") as AnimatedSprite2D
			if sprite:
				if in_view and not sprite.is_playing():
					sprite.play()
				elif not in_view and sprite.is_playing():
					sprite.pause()

## Ensure all entities are visible (used when culling is not needed).
static func _show_all(containers: Array[Node2D]) -> void:
	for container in containers:
		if container == null:
			continue
		for child in container.get_children():
			if not child.visible:
				child.visible = true
