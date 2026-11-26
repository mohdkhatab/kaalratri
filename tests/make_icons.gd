extends SceneTree
## Generates Android launcher icon PNGs from the original SVG mark.

func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute("res://assets/ui")
	var tex := load("res://icon.svg") as Texture2D
	if tex == null:
		printerr("icon.svg not imported")
		quit(1)
		return
	var base := tex.get_image()
	base.convert(Image.FORMAT_RGBA8)
	var icon512 := base.duplicate() as Image
	icon512.resize(512, 512, Image.INTERPOLATE_LANCZOS)
	icon512.save_png("res://assets/ui/icon_512.png")
	var icon192 := base.duplicate() as Image
	icon192.resize(192, 192, Image.INTERPOLATE_LANCZOS)
	icon192.save_png("res://assets/ui/icon_192.png")
	# adaptive foreground: icon inset on a transparent 432 canvas
	var fg := Image.create(432, 432, false, Image.FORMAT_RGBA8)
	fg.fill(Color(0, 0, 0, 0))
	var mark := base.duplicate() as Image
	mark.resize(300, 300, Image.INTERPOLATE_LANCZOS)
	fg.blit_rect(mark, Rect2i(0, 0, 300, 300), Vector2i(66, 66))
	fg.save_png("res://assets/ui/icon_adaptive_fg_432.png")
	var bg := Image.create(432, 432, false, Image.FORMAT_RGBA8)
	bg.fill(Color("120a0a"))
	bg.save_png("res://assets/ui/icon_adaptive_bg_432.png")
	print("icons written")
	quit(0)
