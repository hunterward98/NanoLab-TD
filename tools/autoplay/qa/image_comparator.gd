extends RefCounted

## Pixel-level image comparison engine.
## Provides: perceptual hash, pixel diff with diff image, histogram comparison.
## Optimized for pixel art (nearest-neighbor, no anti-aliasing).


## --- Perceptual Hash ---
## Resize to 8x8 grayscale, produce 64-bit hash, compare via Hamming distance.


func phash(img: Image) -> PackedInt64Array:
	## Returns a 1-element array containing the 64-bit hash
	var small := img.duplicate()
	small.resize(8, 8)
	small.convert(Image.FORMAT_L8)

	## Calculate mean luminance
	var total := 0.0
	for y in 8:
		for x in 8:
			total += small.get_pixel(x, y).r
	var mean: float = total / 64.0

	## Build hash: 1 if pixel above mean, 0 otherwise
	var hash_val: int = 0
	for y in 8:
		for x in 8:
			var bit: int = y * 8 + x
			if small.get_pixel(x, y).r > mean:
				hash_val |= (1 << bit)

	return PackedInt64Array([hash_val])


func phash_distance(img_a: Image, img_b: Image) -> int:
	var hash_a: int = phash(img_a)[0]
	var hash_b: int = phash(img_b)[0]
	return _hamming_distance(hash_a, hash_b)


## --- Pixel Diff ---
## Compare pixel-by-pixel, return ratio and optional diff image.


func pixel_diff(img_a: Image, img_b: Image) -> Dictionary:
	var w_a: int = img_a.get_width()
	var h_a: int = img_a.get_height()
	var w_b: int = img_b.get_width()
	var h_b: int = img_b.get_height()

	## Size mismatch
	if w_a != w_b or h_a != h_b:
		return {
			"diff_ratio": 1.0,
			"diff_count": w_a * h_a,
			"total_pixels": w_a * h_a,
			"size_mismatch": true,
			"diff_image": null,
		}

	var diff_img := Image.create(w_a, h_a, false, Image.FORMAT_RGBA8)
	var diff_count := 0
	var total := w_a * h_a

	for y in h_a:
		for x in w_a:
			var ca := img_a.get_pixel(x, y)
			var cb := img_b.get_pixel(x, y)
			if _colors_differ(ca, cb):
				diff_count += 1
				diff_img.set_pixel(x, y, Color.RED)
			else:
				## Dim copy of original
				diff_img.set_pixel(x, y, Color(ca.r * 0.3, ca.g * 0.3, ca.b * 0.3, 1.0))

	var ratio: float = float(diff_count) / maxf(float(total), 1.0)
	return {
		"diff_ratio": ratio,
		"diff_count": diff_count,
		"total_pixels": total,
		"size_mismatch": false,
		"diff_image": diff_img,
	}


## Compare a specific region of two images.
func pixel_diff_region(img_a: Image, img_b: Image,
		region: Rect2i) -> Dictionary:
	var x0: int = region.position.x
	var y0: int = region.position.y
	var x1: int = mini(x0 + region.size.x, mini(img_a.get_width(), img_b.get_width()))
	var y1: int = mini(y0 + region.size.y, mini(img_a.get_height(), img_b.get_height()))

	var diff_count := 0
	var total := 0

	for y in range(y0, y1):
		for x in range(x0, x1):
			total += 1
			var ca := img_a.get_pixel(x, y)
			var cb := img_b.get_pixel(x, y)
			if _colors_differ(ca, cb):
				diff_count += 1

	var ratio: float = float(diff_count) / maxf(float(total), 1.0)
	return {
		"diff_ratio": ratio,
		"diff_count": diff_count,
		"total_pixels": total,
	}


## --- Histogram Comparison ---
## Build color histograms and compare via chi-squared distance.


func histogram(img: Image) -> PackedFloat32Array:
	## 16-bin histogram per channel (48 bins total)
	var hist := PackedFloat32Array()
	hist.resize(48)
	hist.fill(0.0)

	var total := 0.0
	for y in range(0, img.get_height(), 2):
		for x in range(0, img.get_width(), 2):
			var c := img.get_pixel(x, y)
			var r_bin: int = clampi(int(c.r * 15.99), 0, 15)
			var g_bin: int = clampi(int(c.g * 15.99), 0, 15)
			var b_bin: int = clampi(int(c.b * 15.99), 0, 15)
			hist[r_bin] += 1.0
			hist[16 + g_bin] += 1.0
			hist[32 + b_bin] += 1.0
			total += 1.0

	## Normalize
	if total > 0:
		for i in 48:
			hist[i] /= total

	return hist


func histogram_distance(img_a: Image, img_b: Image) -> float:
	var hist_a := histogram(img_a)
	var hist_b := histogram(img_b)
	return _chi_squared(hist_a, hist_b)


## --- Region Analysis ---
## Helpers for semantic visual checks.


func region_has_content(img: Image, region: Rect2i,
		min_colors: int = 3) -> bool:
	var colors: Dictionary = {}
	var x0: int = maxi(region.position.x, 0)
	var y0: int = maxi(region.position.y, 0)
	var x1: int = mini(x0 + region.size.x, img.get_width())
	var y1: int = mini(y0 + region.size.y, img.get_height())

	for y in range(y0, y1, 2):
		for x in range(x0, x1, 2):
			var c := img.get_pixel(x, y)
			var key: int = (int(c.r * 15) << 8) | (int(c.g * 15) << 4) | int(c.b * 15)
			colors[key] = true
			if colors.size() >= min_colors:
				return true
	return false


func region_dominant_color(img: Image, region: Rect2i) -> Color:
	var r_sum := 0.0
	var g_sum := 0.0
	var b_sum := 0.0
	var count := 0.0
	var x0: int = maxi(region.position.x, 0)
	var y0: int = maxi(region.position.y, 0)
	var x1: int = mini(x0 + region.size.x, img.get_width())
	var y1: int = mini(y0 + region.size.y, img.get_height())

	for y in range(y0, y1):
		for x in range(x0, x1):
			var c := img.get_pixel(x, y)
			r_sum += c.r
			g_sum += c.g
			b_sum += c.b
			count += 1.0

	if count == 0:
		return Color.BLACK
	return Color(r_sum / count, g_sum / count, b_sum / count)


func region_has_color_tint(img: Image, region: Rect2i,
		tint: Color, threshold: float = 0.15) -> bool:
	var dom := region_dominant_color(img, region)
	## Check if the dominant channel matches the expected tint direction
	var diff_r: float = absf(dom.r - tint.r)
	var diff_g: float = absf(dom.g - tint.g)
	var diff_b: float = absf(dom.b - tint.b)
	return (diff_r + diff_g + diff_b) / 3.0 < threshold


func is_single_pixel_white(img: Image, region: Rect2i) -> bool:
	## Detect SpriteLoader 1x1 white fallback rendered in a region
	var x0: int = maxi(region.position.x, 0)
	var y0: int = maxi(region.position.y, 0)
	var x1: int = mini(x0 + region.size.x, img.get_width())
	var y1: int = mini(y0 + region.size.y, img.get_height())

	var white_count := 0
	var total := 0
	for y in range(y0, y1, 2):
		for x in range(x0, x1, 2):
			total += 1
			var c := img.get_pixel(x, y)
			if c.r > 0.95 and c.g > 0.95 and c.b > 0.95:
				white_count += 1

	if total == 0:
		return false
	## If region is almost entirely white, it's likely the 1x1 fallback
	return float(white_count) / float(total) > 0.9


## --- Private Helpers ---


func _colors_differ(a: Color, b: Color) -> bool:
	## For pixel art: exact match expected (nearest-neighbor, no AA)
	return a.r != b.r or a.g != b.g or a.b != b.b


func _hamming_distance(a: int, b: int) -> int:
	var xor_val: int = a ^ b
	var count := 0
	while xor_val != 0:
		count += xor_val & 1
		xor_val >>= 1
	return count


func _chi_squared(hist_a: PackedFloat32Array,
		hist_b: PackedFloat32Array) -> float:
	var dist := 0.0
	for i in hist_a.size():
		var sum_val: float = hist_a[i] + hist_b[i]
		if sum_val > 0.0001:
			var diff: float = hist_a[i] - hist_b[i]
			dist += (diff * diff) / sum_val
	return dist
