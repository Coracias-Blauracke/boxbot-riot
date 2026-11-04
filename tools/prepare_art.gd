extends SceneTree

## Turns a generated source image into a game-ready part: clears the faint alpha
## haze image generators leave behind, trims to what is actually drawn, and
## scales the longest edge down to a target size.
##
##   godot --headless --path . --script res://tools/prepare_art.gd -- \
##     <source.png> <destination.png> <longest edge in px> [<source> <dest> <edge> ...]
##
## The robot base was made with:
##   output/robot-base/empty-body.png -> art/robots/base/body.png       256
##   output/robot-base/foot.png       -> art/robots/base/foot.png       128
##   output/robot-base/hand-back.png  -> art/robots/base/hand_back.png  128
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
		failed = not _prepare(args[i], args[i + 1], int(args[i + 2])) or failed
	quit(1 if failed else 0)

func _prepare(source: String, destination: String, edge: int) -> bool:
	var image := Image.load_from_file(source)
	if image == null or image.is_empty():
		printerr("could not load %s" % source)
		return false
	image.convert(Image.FORMAT_RGBA8)

	var cleared := 0
	for y in image.get_height():
		for x in image.get_width():
			var pixel := image.get_pixel(x, y)
			if pixel.a > 0.0 and pixel.a < ALPHA_FLOOR:
				image.set_pixel(x, y, Color(0.0, 0.0, 0.0, 0.0))
				cleared += 1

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
	print("%s -> %s %s (trimmed to %s, cleared %d hazy pixels) err=%d" % [
		source.get_file(), destination.get_file(), part.get_size(), used.size, cleared, error
	])
	return error == OK
