extends SceneTree

## Turns a generated source image into a game-ready part: clears the faint alpha
## haze image generators leave behind, trims to what is actually drawn, and
## scales the longest edge down to a target size.
##
##   godot --headless --path . --script res://tools/prepare_art.gd -- \
##     <source.png> <destination.png> <longest edge in px> [<source> <dest> <edge> ...]
##
## An edge written `256/4` treats the source as a SHEET of 4 equal frames side
## by side and writes a sheet back: every frame is trimmed by ONE shared
## rectangle (the union of what any frame draws), so a creature does not jitter
## as frames with different extents swap, and 256 is the longest edge of a
## single frame. `256/5x2` reads a GRID of 5 columns and 2 rows, row by row,
## and still writes a single row - FlipbookData only knows one.
##
## The robot base was made with:
##   output/robot_base/empty_base.png -> art/robots/base/body.png       256
##   output/robot_base/foot.png       -> art/robots/base/foot.png       128
##   output/robot_base/hand_back.png  -> art/robots/base/hand_back.png  128
## The scuttleback's sheet does NOT come through here: output/enemies/scuttleback/
## draw.cjs renders it straight into art/enemies/scuttleback/walk.png, already
## packed (16 frames of 256x120), so a trim changes nothing.
##
## Why each step exists:
## - The haze. The generated foot was fully transparent at the corners and yet
##   its "used" rectangle was the whole 1324x1188 canvas, because thousands of
##   pixels sat at an alpha of a few percent. Trimmed as-is it kept a huge empty
##   margin, which shrinks the drawn part inside its own rectangle and makes
##   every size authored in AppearanceData lie.
## - The trim. AppearanceData sizes a part by its texture's aspect ratio, so the
##   texture has to BE the part and not the part plus an arbitrary margin.
## - The size. Sources arrive at around 1300 px for something drawn at 60 world
##   units; 256 covers a 4K screen at the closest zoom with room to spare, and
##   keeps a part at tens of kilobytes instead of a megabyte in the repo.

const ALPHA_FLOOR := 0.08
const PADDING := 8

func _init() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() < 3 or args.size() % 3 != 0:
		printerr("usage: -- <source.png> <destination.png> <longest edge> [...]")
		quit(1)
		return

	var failed := false
	for i in range(0, args.size(), 3):
		var size_arg: String = args[i + 2]
		if size_arg.contains("/"):
			var parts := size_arg.split("/")
			var grid := parts[1].split("x")
			var rows := int(grid[1]) if grid.size() > 1 else 1
			failed = not _prepare_sheet(args[i], args[i + 1], int(parts[0]), int(grid[0]), rows) or failed
		else:
			failed = not _prepare(args[i], args[i + 1], int(size_arg)) or failed
	quit(1 if failed else 0)

func _load_clean(source: String) -> Image:
	var image := Image.load_from_file(source)
	if image == null or image.is_empty():
		printerr("could not load %s" % source)
		return null
	image.convert(Image.FORMAT_RGBA8)
	for y in image.get_height():
		for x in image.get_width():
			var pixel := image.get_pixel(x, y)
			if pixel.a > 0.0 and pixel.a < ALPHA_FLOOR:
				image.set_pixel(x, y, Color(0.0, 0.0, 0.0, 0.0))
	return image

func _prepare_sheet(source: String, destination: String, edge: int, columns: int, rows: int) -> bool:
	var image := _load_clean(source)
	if image == null or columns <= 0 or rows <= 0:
		return false
	@warning_ignore("integer_division")
	var cell := Vector2i(image.get_width() / columns, image.get_height() / rows)
	var frames := columns * rows
	var origins: Array[Vector2i] = []
	for f in frames:
		@warning_ignore("integer_division")
		origins.append(Vector2i((f % columns) * cell.x, (f / columns) * cell.y))

	# One rectangle for every frame, in cell coordinates.
	var shared := Rect2i()
	for f in frames:
		var used := image.get_region(Rect2i(origins[f], cell)).get_used_rect()
		if used.size == Vector2i.ZERO:
			continue
		shared = used if shared.size == Vector2i.ZERO else shared.merge(used)
	shared = shared.grow(PADDING).intersection(Rect2i(Vector2i.ZERO, cell))
	if shared.size.x <= 0 or shared.size.y <= 0:
		printerr("%s is empty after clearing the haze" % source)
		return false

	var factor := float(edge) / float(maxi(shared.size.x, shared.size.y))
	var frame_size := Vector2i(
		maxi(1, roundi(shared.size.x * factor)), maxi(1, roundi(shared.size.y * factor)))
	var sheet := Image.create_empty(frame_size.x * frames, frame_size.y, false, Image.FORMAT_RGBA8)
	for f in frames:
		var frame := image.get_region(Rect2i(origins[f] + shared.position, shared.size))
		frame.resize(frame_size.x, frame_size.y, Image.INTERPOLATE_LANCZOS)
		sheet.blit_rect(frame, Rect2i(Vector2i.ZERO, frame_size), Vector2i(f * frame_size.x, 0))

	var error := sheet.save_png(destination)
	print("%s -> %s %d frames of %s (trimmed to %s) err=%d" % [
		source.get_file(), destination.get_file(), frames, frame_size, shared.size, error
	])
	return error == OK

func _prepare(source: String, destination: String, edge: int) -> bool:
	var image := _load_clean(source)
	if image == null:
		return false

	var used := image.get_used_rect().grow(PADDING).intersection(Rect2i(Vector2i.ZERO, image.get_size()))
	if used.size.x <= 0 or used.size.y <= 0:
		printerr("%s is empty after clearing the haze" % source)
		return false

	var part := image.get_region(used)
	var factor := float(edge) / float(maxi(part.get_width(), part.get_height()))
	part.resize(
		maxi(1, roundi(part.get_width() * factor)),
		maxi(1, roundi(part.get_height() * factor)),
		Image.INTERPOLATE_LANCZOS
	)

	var error := part.save_png(destination)
	print("%s -> %s %s (trimmed to %s) err=%d" % [
		source.get_file(), destination.get_file(), part.get_size(), used.size, error
	])
	return error == OK
