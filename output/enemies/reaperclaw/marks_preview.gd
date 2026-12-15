extends SceneTree

# Standalone design preview. Run with Godot --path . --windowed --script
# res://output/enemies/reaperclaw/marks_preview.gd after project import.
const DIR := "res://.godot/marks_preview"
const FPS := 30
const SIZE := Vector2i(1120, 420)

func _initialize() -> void:
	render.call_deferred()

func render() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DIR))
	var viewport := SubViewport.new()
	var red := "--red" in OS.get_cmdline_user_args()
	var compare := red or "--compare" in OS.get_cmdline_user_args()
	viewport.size = Vector2i(1050, 596) if compare else SIZE
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	viewport.msaa_2d = Viewport.MSAA_4X
	root.add_child(viewport)
	var board := Board.new()
	board.compare = compare
	board.red = red
	viewport.add_child(board)
	for i in 45:
		board.time = float(i) / FPS
		board.queue_redraw()
		await RenderingServer.frame_post_draw
		var frame := viewport.get_texture().get_image()
		var prefix := "/compare_" if compare else "/mark_"
		if red:
			frame = frame.get_region(Rect2i(0, 300, 1050, 296))
			prefix = "/red_"
		if frame.save_png(DIR + prefix + "%02d.png" % i) != OK:
			quit(1)
			return
	quit()

class Board extends Node2D:
	var weapon := preload("res://content/weapons/scythe_marks.tres") as WeaponData
	var time := 0.0
	var compare := false
	var red := false
	var book := preload("res://content/appearances/reaperclaw.tres") as FlipbookData

	func _draw() -> void:
		meshes.clear()
		if compare:
			comparison()
			return
		draw_rect(Rect2(Vector2.ZERO, SIZE), Color("1c1f29"))
		for i in 2:
			var x := 237.0 if i == 0 else 766.0
			draw_string(ThemeDB.fallback_font, Vector2(x - 100, 46), ["CROSS", "WAVE"][i],
				HORIZONTAL_ALIGNMENT_CENTER, 200, 19, Color("c2bdd6"))
			var blast: BlastData = weapon.strikes[i]
			draw_set_transform(Vector2(x + (47 if i == 0 else -68), 230), 0, Vector2.ONE * 1.33)
			mark(blast, time)
			draw_set_transform(Vector2.ZERO)

	# Run with -- --compare to see both treatments at game scale.
	func comparison() -> void:
		draw_rect(Rect2(0, 0, 1050, 596), Color("1c1f29"))
		draw_line(Vector2(30,298), Vector2(1020,298), Color("343644"))
		for row in 2:
			var y := 164 + row * 290
			draw_string(ThemeDB.fallback_font, Vector2(30, 34 + row * 290),
				["A    GLOW", "B    FLAT"][row], HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color("c2bdd6"))
			draw_set_transform(Vector2(125,y+75),0,Vector2(1,0.22))
			draw_circle(Vector2.ZERO,book.frame_size().x*0.42,Color(0,0,0,0.3))
			draw_set_transform(Vector2(125,y-10),0,Vector2(-1,1))
			draw_texture_rect_region(book.sheet,Rect2(-book.frame_size()/2,book.frame_size()),book.frame_region(0))
			for i in 2:
				draw_set_transform(Vector2(442 if i == 0 else 737,y))
				if row == 0:
					mark(weapon.strikes[i], time)
				else:
					flat_mark(weapon.strikes[i])
			draw_set_transform(Vector2.ZERO)

	func flat_mark(blast: BlastData) -> void:
		var p := minf(time / maxf(blast.fuse_time, 0.001), 1.0)
		var t := maxf(0, (time - blast.fuse_time) / BlastFlash.DURATION)
		if t >= 1: return
		var cut := time >= blast.fuse_time
		var fade := (1.0 - t) ** 3
		var base := Color("ef3136") if red else blast.flash_color
		var pigment := base.lerp(Color("85827a"), 0.26)
		for line in blast.placed_strokes(1.0, Vector2.RIGHT):
			var widths := blast.widths_along(line, 1)
			var edge := FuseWarning.outline(line, widths, 1)
			edge.append(edge[0])
			draw_polyline(edge, Color("181614",fade), 6.5, true)
			ribbon(line, widths, 1, Color(pigment.darkened(0.52),0.72 * fade))
			ribbon(line, widths, p, Color(pigment,0.94 * fade))
			draw_polyline(edge, Color(pigment.lightened(0.32),fade), 2.4, true)
			if cut:
				ribbon(line, widths, 0.65 * fade, Color("d8cbae",fade))

	# Keep both sides all the way to the tip, even below half a pixel.
	# A triangle strip avoids triangulating a long, narrow concave polygon.
	func ribbon(line: PackedVector2Array, widths: PackedFloat32Array, share: float, tint: Color) -> void:
		var vertices := PackedVector2Array()
		var colors := PackedColorArray()
		var forward := (line[1] - line[0]).normalized()
		var normal := forward.orthogonal()
		var r := widths[0] * share * 0.5
		for i in 9:
			var a := PI * 0.5 * (1.0 - i / 9.0)
			var mid := line[0] - forward * r * sin(a)
			vertices.append(mid + normal * r * cos(a))
			vertices.append(mid - normal * r * cos(a))
		for i in line.size():
			var tangent := line[mini(i+1, line.size()-1)] - line[maxi(0, i-1)]
			var side := tangent.orthogonal().normalized() * widths[i] * share * 0.5
			vertices.append(line[i] + side)
			vertices.append(line[i] - side)
		colors.resize(vertices.size())
		colors.fill(tint)
		var arrays := []
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX] = vertices
		arrays[Mesh.ARRAY_COLOR] = colors
		var mesh := ArrayMesh.new()
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLE_STRIP, arrays)
		meshes.append(mesh)
		draw_mesh(mesh, null)

	var meshes: Array[ArrayMesh] = []

	func mark(blast: BlastData, elapsed: float) -> void:
		var p := minf(elapsed / blast.fuse_time, 1.0)
		var t := maxf(0, (elapsed - blast.fuse_time) / BlastFlash.DURATION)
		if t >= 1: return
		var cut := elapsed >= blast.fuse_time
		var fade := (1.0 - t) ** 2 if cut else 1.0
		var hot := smoothstep(0.65, 1.0, p)
		var violet := blast.flash_color
		var lilac := Color("bd97ff")
		var ice := Color("fff3ff")
		var strokes := blast.placed_strokes(1.0, Vector2.RIGHT)
		for line in strokes:
			var widths := blast.widths_along(line, 1)
			var edge := FuseWarning.outline(line, widths, 1)
			var closed := edge.duplicate()
			closed.append(edge[0])
			draw_polyline(closed, Color("0d0b1c", fade * 0.9), 4.5, true)
			for k in [18, 11, 6]:
				draw_polyline(closed, Color(violet, fade * (0.055 + hot * 0.08)), k, true)
			ribbon(line, widths, 1, Color("25164c", 0.64 * fade))
			draw_polyline(closed, Color(Color("9773fa").lerp(lilac, hot), fade), 1.55, true)
			# The charge expands across the blade, leaving a dark gutter until impact.
			var fill := 0.04 + 0.96 * p
			for j in 4:
				var s := fill * (1.0 - 0.24 * j)
				var tint := violet.lerp(lilac, 0.16 * j + 0.12 * hot)
				ribbon(line, widths, s, Color(tint, fade * (0.46 + p * 0.25)))
			ribbon(line, widths, (0.56 * fade if cut else 0.06 + 0.08 * hot), Color(ice, fade if cut else 0.28 + 0.52 * p))
			if not cut:
				var pos := p * (line.size() - 1)
				var idx := mini(int(pos), line.size() - 2)
				var at := line[idx].lerp(line[idx + 1], pos - idx)
				if strokes.size() > 1:
					glint(at, 4.5 + 2 * hot, 0.95)
				for k in 6:
					var f := clampf(pos - k * 0.51, 0, pos)
					var n := mini(int(f), line.size() - 2)
					var next := line[n].lerp(line[n + 1], f - n)
					draw_line(at, next, Color(ice, 0.82 - k * 0.13), 2.4 - k * 0.36, true)
					at = next
			else:
				for k in 14:
					var n := 1 + (k * 7) % (line.size() - 2)
					var dir := (line[n + 1] - line[n - 1]).normalized()
					var v := dir.rotated((1 if k % 2 else -1) * (0.6 + fmod(k * 1.7, 0.92)))
					var at := line[n] + v * (1 - fade) * (23 + k * 2)
					var d := v * (4 + k % 5) * fade
					var w := v.orthogonal() * 1.6 * fade
					draw_colored_polygon(PackedVector2Array([at+d,at+w,at-d,at-w]), Color(lilac.lerp(ice,k%3 * 0.4),fade))
		if cut:
			if strokes.size() == 1:
				glint(strokes[0][-1], 12 * fade, fade)
			else:
				glint(Vector2.ZERO, 24 * fade, fade)

	func glint(at: Vector2, r: float, opacity: float) -> void:
		for k in range(5, 0, -1):
			draw_circle(at, k * r * 0.43, Color("c890ff", 0.09 * opacity))
		var star := PackedVector2Array()
		for k in 8:
			var a := k * PI / 4
			star.append(at + Vector2.from_angle(a) * r * (0.24 if k % 2 else 1.4))
		draw_colored_polygon(star, Color("fffaff", opacity))
