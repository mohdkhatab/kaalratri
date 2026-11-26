class_name Levels
extends RefCounted
## Layouts for all ten Devrajpur locations. Geometry, lighting, props and mission
## anchors are created here; mission/narrative data lives in ChapterDefs.

static func build(id: String) -> Dictionary:
	var b := EnvBuilder.new(id)
	match id:
		"village": _village(b)
		"haveli": _haveli(b)
		"temple": _temple(b)
		"forest": _forest(b)
		"ghat": _ghat(b)
		"school": _school(b)
		"tunnels": _tunnels(b)
		"shrine": _shrine_mountain(b)
		"mahal": _mahal(b)
		"finale": _finale(b)
		_:
			_village(b)
	return b.finalize()


static func gp(b: EnvBuilder, x: float, z: float, dy: float = 0.0) -> Vector3:
	return Vector3(x, b.y(x, z) + dy, z)


# ------------------------------------------------------------------- VILLAGE
static func _village(b: EnvBuilder) -> void:
	b.make_terrain(140.0, 140, 1.1, "dirt", false, [
		[Vector3(0, 0, 0), 26.0, 10.0],
		[Vector3(0, 0, 30), 10.0, 5.0],
	])
	b.player_spawn = gp(b, 0, 26, 0.2)
	# lanes
	b.box(Vector3(0, 0.03, 4), Vector3(9, 0.06, 58), "mud", 0, false)
	b.box(Vector3(0, 0.04, 4), Vector3(52, 0.06, 8), "mud", 0, false)
	b.box(Vector3(0, 0.05, 3), Vector3(6, 0.05, 30), "paving", 0, false)

	# gate
	b.arch(gp(b, 0, 31), PI * 0.5, 8.0, 5.0, "brick_dark")
	b.box(gp(b, -5.0, 31) + Vector3(0, 1.2, 0), Vector3(1.2, 2.4, 1.2), "brick", 0, true)
	b.box(gp(b, 5.0, 31) + Vector3(0, 1.2, 0), Vector3(1.2, 2.4, 1.2), "brick", 0, true)
	b.banner(gp(b, -4.0, 30.0), 0.0, "cloth_saffron")
	b.banner(gp(b, 4.0, 30.0), 0.0, "cloth_red")
	b.anchor("gate", gp(b, 0, 29.5))

	# shrine at the crossroads
	b.shrine(gp(b, -2.0, -3.0), -PI * 0.5, true)
	b.anchor("shrine", gp(b, -2.0, -1.4))
	b.diya(gp(b, -4.4, -2.2), true)
	b.diya(gp(b, 0.4, -2.4), true)

	# well + Meera
	b.well(gp(b, -9.0, 5.0), 1.6)
	b.anchor("well", gp(b, -9.0, 5.0))
	b.anchor("meera", gp(b, -6.3, 4.2))
	b.anchor("well_shadow", gp(b, -11.2, 6.6))
	b.lamp_post(gp(b, -13.0, 1.0), true)
	b.lamp_post(gp(b, 9.0, 1.0), true)

	# lamps for the quest
	b.anchor("lamp1", gp(b, -12.2, 9.4))
	b.anchor("lamp2", gp(b, 12.6, -3.4))
	b.anchor("lamp3", gp(b, 5.2, -17.6))
	b.diya(gp(b, -12.2, 9.4), true)
	b.diya(gp(b, 12.6, -3.4), true)
	b.diya(gp(b, 5.2, -17.6), true)

	# houses
	var houses := [
		[-17.5, 9.0, 0.0, "ochre"], [-23.5, 0.0, 0.0, "teal"],
		[-17.0, -10.0, 0.0, "rose"], [-24.0, -20.0, -0.35, "mud"],
		[18.0, 10.5, PI, "teal"], [23.0, 1.0, PI, "ochre"],
		[17.5, -8.5, PI, "mud"], [25.0, -18.5, PI + 0.3, "rose"],
		[7.0, -25.0, -PI * 0.5, "brick"], [-8.0, -26.0, -PI * 0.5, "ochre"],
		[0.0, -25.5, -PI * 0.5, "teal"],
	]
	for h in houses:
		var p := gp(b, float(h[0]), float(h[1]))
		b.house(p, float(h[2]), 6.5, 6.0, 4.6, String(h[3]), true)
	# huts at the edge
	b.hut(gp(b, -32.0, 14.0), 0.0, 2.6, 3.2)
	b.hut(gp(b, 31.0, 16.0), PI, 2.4, 3.0)
	b.hut(gp(b, 30.0, -27.0), PI * 0.5, 2.8, 3.4)

	# trees, rocks, fences, props
	for i in 34:
		var a := b.rng.randf() * TAU
		var r := b.rng.randf_range(30.0, 64.0)
		b.tree(gp(b, cos(a) * r, sin(a) * r), b.rng.randf_range(5.0, 9.0), b.rng.randf_range(0.8, 1.25))
	for i in 12:
		var a := b.rng.randf() * TAU
		var r := b.rng.randf_range(25.0, 50.0)
		b.rock(gp(b, cos(a) * r, sin(a) * r), b.rng.randf_range(0.5, 1.4))
	b.fence(gp(b, 12, 18), gp(b, 20, 18))
	b.fence(gp(b, -21, 15), gp(b, -14, 15))
	# hand cart
	var cart := gp(b, 8.0, 10.0)
	b.box(cart + Vector3(0, 0.7, 0), Vector3(2.4, 0.3, 1.3), "wood", 0.4, true)
	b.box(cart + Vector3(0, 1.05, 0), Vector3(2.0, 0.5, 1.0), "wood_dark", 0.4, false)
	for wx in [-0.9, 0.9]:
		b.cylinder(cart + Vector3(wx, 0.45, 0.7), 0.45, 0.18, "wood_dark", 0.0, false)
	b.block(cart.x, cart.z, 2.6, 1.6, 0.2)
	# well clutter
	b.box(gp(b, -7.0, 7.2), Vector3(1.1, 0.9, 0.8), "wood", 0.3, true)
	b.block(-7.0, 7.2, 1.1, 0.8, 0.1)

	# village life: awnings, stalls, poles, laundry, drums
	for hpos in [[-14.6, 9.2, 0.0], [14.8, 10.6, PI], [-14.2, -9.6, 0.0], [14.8, -8.2, PI]]:
		var ap := gp(b, float(hpos[0]), float(hpos[1]))
		var ar: float = float(hpos[2])
		b.box(ap + Vector3(0, 2.7, 0), Vector3(5.0, 0.12, 2.2), "cloth_saffron", ar, false)
		for sx in [-1.0, 1.0]:
			b.cylinder(ap + Vector3(cos(ar) * 2.2 * sx, 1.35, -sin(ar) * 2.2 * sx), 0.07, 2.7, "wood", ar, false)
	# market stall
	var stall := gp(b, 8.5, -6.5)
	b.box(stall + Vector3(0, 1.1, 0), Vector3(3.0, 0.15, 1.4), "wood", -0.3, true)
	b.box(stall + Vector3(0, 2.6, 0), Vector3(4.2, 0.1, 2.2), "cloth_red", -0.3, false)
	for sx in [-1.0, 1.0]:
		b.cylinder(stall + Vector3(sx * 1.8, 1.3, 0), 0.06, 2.7, "wood", 0, false)
	b.box(stall + Vector3(-0.7, 1.35, 0), Vector3(0.5, 0.4, 0.5), "cloth", 0.2, false)
	b.box(stall + Vector3(0.2, 1.3, 0.2), Vector3(0.4, 0.3, 0.4), "cloth_saffron", 0, false)
	b.block(stall.x, stall.z, 3.2, 1.8, 0.2)
	# electric poles
	for px in [-26.0, 27.0, -28.0]:
		var ppx := float(px)
		var ppz := 12.0 + float(abs(px)) * 0.15
		var pp := gp(b, ppx, ppz)
		b.cylinder(pp + Vector3(0, 3.2, 0), 0.12, 6.4, "concrete", 0, true)
		b.box(pp + Vector3(0, 5.7, 0), Vector3(1.8, 0.1, 0.1), "wood", 0.4, false)
	# laundry lines
	for i in 3:
		var lp := gp(b, -10.0, 11.5 + i * 1.7)
		b.cylinder(lp + Vector3(0, 1.8, 0), 0.03, 3.6, "cloth", 0, false)
		b.box(lp + Vector3(1.3, 2.4, 0), Vector3(2.0, 1.1, 0.03), "cloth", 0.1, false)
	# dhol drum
	var dhol := gp(b, -2.5, 13.0)
	b.cylinder(dhol + Vector3(0, 0.45, 0), 0.32, 0.7, "wood_dark", 0.2, true)
	b.cylinder(dhol + Vector3(0, 0.82, 0), 0.35, 0.06, "bone", 0.2, false)
	b.block(-2.5, 13.0, 0.8, 0.8, 0.1)
	# extra trees near lanes
	for tp in [[-31.0, 17.0], [31.0, 21.0], [-28.0, -9.0], [27.0, -7.0], [-13.0, 29.0], [13.0, 32.0]]:
		b.tree(gp(b, float(tp[0]), float(tp[1])), b.rng.randf_range(6.0, 9.0), 1.0)
	# warmth and ritual detail
	b.fire(gp(b, -8.6, 6.8), 0.7)
	b.diya(gp(b, 3.6, 8.6), true)
	b.diya(gp(b, -3.4, -6.0), true)
	b.lamp_post(gp(b, 1.0, -12.0), true)
	b.box(gp(b, -5.5, -8.0) + Vector3(0, 0.02, 0), Vector3(2.4, 0.04, 1.4), "blood", 0.4, false)
	b.anchor("path_north", gp(b, 0, -20))
	b.anchor("path_south", gp(b, 0, 18))
	b.anchor("exit", gp(b, 0, 29.5))


# -------------------------------------------------------------------- HAVELI
static func _haveli(b: EnvBuilder) -> void:
	b.make_terrain(100.0, 100, 0.15, "stone", true, [[Vector3(0, 0, 0), 40.0, 6.0]])
	b.player_spawn = gp(b, 0, 24, 0.2)
	# courtyard floor
	b.box(Vector3(0, 0.04, 2), Vector3(40, 0.08, 40), "paving", 0, false)
	# perimeter wall with south gate gap
	b.box(Vector3(-15, 3.0, 21), Vector3(14, 6, 1.2), "brick_dark", 0, true)
	b.box(Vector3(15, 3.0, 21), Vector3(14, 6, 1.2), "brick_dark", 0, true)
	b.block(-15, 21, 14, 1.2, 0.3)
	b.block(15, 21, 14, 1.2, 0.3)
	b.box(Vector3(-20, 3.0, 0), Vector3(1.2, 6, 42), "brick_dark", 0, true)
	b.box(Vector3(20, 3.0, 0), Vector3(1.2, 6, 42), "brick_dark", 0, true)
	b.block(-20, 0, 1.2, 42, 0.3)
	b.block(20, 0, 1.2, 42, 0.3)
	# gate arch
	b.arch(gp(b, 0, 21), PI * 0.5, 6.0, 5.5, "brick_dark")
	b.banner(gp(b, -3.2, 20.6), 0.0, "cloth_red")
	b.banner(gp(b, 3.2, 20.6), 0.0, "cloth_red")

	# north wing: hall with sealed door
	b.box(Vector3(-9.5, 4.0, -13), Vector3(17, 8, 2.0), "plaster_old", 0, true)
	b.box(Vector3(9.5, 4.0, -13), Vector3(17, 8, 2.0), "plaster_old", 0, true)
	b.block(-9.5, -13, 17, 2.0, 0.3)
	b.block(9.5, -13, 17, 2.0, 0.3)
	b.box(Vector3(0, 5.0, -13), Vector3(2.4, 4.0, 2.2), "wood_dark", 0, true)
	# hall interior
	b.box(Vector3(0, 4.0, -21), Vector3(30, 8, 1.2), "plaster_old", 0, true)
	b.box(Vector3(-15, 4.0, -17), Vector3(1.2, 8, 8), "plaster_old", 0, true)
	b.box(Vector3(15, 4.0, -17), Vector3(1.2, 8, 8), "plaster_old", 0, true)
	b.block(0, -21, 30, 1.2, 0.3)
	b.box(Vector3(0, 8.2, -17), Vector3(30, 0.4, 9), "roof_dark", 0, true)
	for x in [-6.0, 0.0, 6.0]:
		b.cylinder(Vector3(x, 4.1, -18.5), 0.35, 8.0, "stone", 0, false)
	b.box(Vector3(0, 0.05, -17), Vector3(26, 0.1, 7), "paving", 0, false)

	# east / west wings
	for sx in [-1.0, 1.0]:
		b.box(Vector3(sx * 17.0, 3.5, -6.0), Vector3(5.0, 7.0, 12.0), "brick", 0, true)
		b.block(sx * 17.0, -6.0, 5.0, 12.0, 0.4)
		b.box(Vector3(sx * 17.0, 7.1, -6.0), Vector3(6.0, 0.5, 13.0), "roof_dark", 0, true)
	# mirror room platform + stairs
	b.box(Vector3(-12.0, 0.9, -6.0), Vector3(9.0, 1.8, 9.0), "stone", 0, true)
	b.block(-12.0, -6.0, 9.0, 9.0, 0.2)
	b.stairs(Vector3(-7.0, 0.0, -2.0), 0.0, 2.6, 4, 0.45, 1.2, "stone")
	b.anchor("mirror_room", gp(b, -12.0, -7.5, 2.0))
	b.anchor("stair", gp(b, -6.0, -2.0, 0.1))
	# mirror frames
	for i in 3:
		b.box(Vector3(-15.0 + i * 2.8, 4.4, -10.0), Vector3(1.8, 3.4, 0.16), "gold", 0, false)
		b.box(Vector3(-15.0 + i * 2.8, 4.4, -9.9), Vector3(1.5, 3.0, 0.05), "water", 0, false)
		b.light(Vector3(-15.0 + i * 2.8, 4.6, -8.8), Color(0.3, 0.55, 0.6), 0.5, 4.0)
	# chandelier + decay
	b.cylinder(Vector3(0, 6.4, -17), 0.08, 3.0, "metal", 0, false)
	b.cylinder(Vector3(0, 5.0, -17), 1.1, 0.14, "gold", 0, false)
	for i in 8:
		var a := TAU * float(i) / 8.0
		b.cylinder(Vector3(cos(a) * 1.0, 5.35, -17 + sin(a) * 1.0), 0.06, 0.5, "bone", 0, false)
		if i % 2 == 0:
			b.sphere(Vector3(cos(a) * 1.0, 5.65, -17 + sin(a) * 1.0), 0.1, "fire", false)
	b.light(Vector3(0, 4.9, -17), Color(1.0, 0.55, 0.2), 1.6, 12.0)
	# scattered furniture / blood
	for i in 5:
		b.box(Vector3(-7 + i * 3.6, 0.35, 8.0), Vector3(0.9, 0.7, 0.9), "wood_dark", b.rng.randf() * TAU, true)
	b.box(Vector3(-2.0, 0.03, 5.0), Vector3(3.2, 0.05, 2.2), "blood", 0.3, false)
	b.box(Vector3(1.4, 0.03, 15.0), Vector3(2.4, 0.04, 1.4), "blood", -0.2, false)
	for i in 4:
		b.cylinder(Vector3(-4.0 + i * 2.8, 1.8, 10.0), 0.16, 3.6, "stone", 0, true)
		b.box(Vector3(-4.0 + i * 2.8, 3.7, 10.0), Vector3(0.9, 0.3, 0.9), "stone", 0, false)
	# courtyard well
	b.well(gp(b, 6.0, 6.0), 1.8)
	b.anchor("courtyard", gp(b, 6.0, 6.0))
	b.anchor("hall", gp(b, 0, -16.5))
	b.anchor("hall_corner", gp(b, 12.0, -16.0))
	b.anchor("exit", gp(b, 0, 20.0))
	b.anchor("page1", gp(b, 17.0, 0.0))
	b.anchor("page2", gp(b, -12.0, -7.5, 2.2))
	b.anchor("page3", gp(b, 6.0, -18.5))
	b.anchor("mirror_room_anchor", gp(b, -12.0, -6.0, 2.0))
	b.anchor("courtyard_well", gp(b, 6.0, 6.0))
	b.anchor("hall_door", gp(b, 0, -12.0))
	# furniture & detail
	for i in 5:
		b.box(Vector3(-10 + i * 5.0, 0.55, -8.0), Vector3(2.2, 0.8, 0.8), "wood_dark", 0.05, true)
		b.block(-10 + i * 5.0, -8.0, 2.2, 0.8, 0.1)
	b.box(Vector3(-15.0, 1.0, 12.0), Vector3(3.0, 1.2, 3.0), "stone", 0, true)
	b.fence(gp(b, -18, 17), gp(b, -8, 17))
	b.fence(gp(b, 9, 17), gp(b, 18, 17))
	for i in 8:
		var a := b.rng.randf() * TAU
		var r := b.rng.randf_range(24.0, 38.0)
		b.tree(gp(b, cos(a) * r, sin(a) * r), b.rng.randf_range(5.0, 8.0), 0.9, "dead" if i % 2 == 0 else "leafy")


# -------------------------------------------------------------------- TEMPLE
static func _temple(b: EnvBuilder) -> void:
	b.make_terrain(110.0, 110, 0.35, "stone", false, [[Vector3(0, 0, 0), 34.0, 8.0]])
	b.player_spawn = gp(b, 0, 24, 0.2)
	b.box(Vector3(0, 0.06, 2), Vector3(52, 0.12, 46), "paving", 0, false)
	# approach steps
	for i in 3:
		b.box(Vector3(0, 0.15 + i * 0.18, 21 - i * 1.2), Vector3(12, 0.36, 1.2), "stone", 0, true)
	# sanctum (hollow)
	b.box(Vector3(0, 0.15, -13.5), Vector3(16, 0.3, 12), "stone", 0, true)
	b.box(Vector3(0, 3.2, -19.2), Vector3(16, 6.4, 0.8), "stone", 0, true)
	b.block(0, -19.2, 16, 0.8, 0.2)
	for sx in [-1.0, 1.0]:
		b.box(Vector3(sx * 7.6, 3.2, -13.5), Vector3(0.8, 6.4, 12), "stone", 0, true)
		b.block(sx * 7.6, -13.5, 0.8, 12, 0.2)
	b.box(Vector3(0, 6.6, -13.5), Vector3(17, 0.6, 13), "stone", 0, true)
	b.box(Vector3(0, 9.0, -13.5), Vector3(9, 4.4, 8), "stone", 0, true)
	b.cone(Vector3(0, 13.8, -13.5), 5.2, 5.4, "stone")
	b.cone(Vector3(0, 17.2, -13.5), 0.7, 2.4, "gold")
	# open front of sanctum: doorway
	b.box(Vector3(-5.5, 2.6, -7.6), Vector3(5.0, 5.2, 0.8), "stone", 0, true)
	b.box(Vector3(5.5, 2.6, -7.6), Vector3(5.0, 5.2, 0.8), "stone", 0, true)
	b.box(Vector3(0, 5.0, -7.6), Vector3(6.0, 0.8, 0.8), "stone", 0, false)
	b.block(-5.5, -7.6, 5.0, 0.8, 0.2)
	b.block(5.5, -7.6, 5.0, 0.8, 0.2)
	# inner idol
	b.statue(gp(b, 0, -14.5), 0.0, "deity")
	b.anchor("trishul", gp(b, 0, -11.4))
	b.anchor("altar", gp(b, 0, -3.0))
	b.box(gp(b, 0, -3.0) + Vector3(0, 0.55, 0), Vector3(3.4, 1.1, 1.6), "stone", 0, true)
	b.block(0, -3.0, 3.4, 1.6, 0.2)
	# courtyard
	for x in [-9.0, -4.5, 4.5, 9.0]:
		b.cylinder(Vector3(x, 3.2, 0.0), 0.45, 6.4, "stone", 0, true)
		b.box(Vector3(x, 6.5, 0.0), Vector3(1.3, 0.4, 1.3), "stone", 0, false)
	# idols
	var idol_positions := [[-12.0, 5.5], [0.0, 7.5], [12.0, 5.5]]
	for i in 3:
		var ip := gp(b, float(idol_positions[i][0]), float(idol_positions[i][1]))
		b.statue(ip, PI, "deity")
		b.anchor("idol%d" % (i + 1), ip + Vector3(0, 0.2, 0))
	# offerings
	b.anchor("item1", gp(b, -20.0, -4.0))
	b.anchor("item2", gp(b, 20.0, 2.0))
	b.anchor("item3", gp(b, -9.0, 16.0))
	b.anchor("crypt", gp(b, 0, -24.0))
	b.anchor("guard1", gp(b, -5.0, -9.0))
	b.anchor("guard2", gp(b, 5.0, -9.0))
	b.anchor("courtyard", gp(b, 0, 8.0))
	b.anchor("exit", gp(b, 0, 23.0))
	b.diya(gp(b, -3, 1.0), true)
	b.diya(gp(b, 3, 1.0), true)
	b.bell(gp(b, -7.0, 4.0), 1.2)
	b.bell(gp(b, 7.0, 4.0), 1.2)
	b.banner(gp(b, -8.5, 14.0), 0.0, "cloth_saffron")
	b.banner(gp(b, 8.5, 14.0), 0.0, "cloth_saffron")
	# ruined outskirts
	for i in 18:
		var a := b.rng.randf() * TAU
		var r := b.rng.randf_range(30.0, 52.0)
		b.ruin_column(gp(b, cos(a) * r, sin(a) * r), b.rng.randf_range(2.5, 6.0))
	for i in 10:
		var a := b.rng.randf() * TAU
		var r := b.rng.randf_range(32.0, 50.0)
		b.rock(gp(b, cos(a) * r, sin(a) * r), b.rng.randf_range(0.8, 2.0))
	b.light(Vector3(0, 5.0, -10.0), Color(1.0, 0.55, 0.2), 2.0, 14.0)
	# ritual clutter and guardians' plinths
	for i in 6:
		var a := TAU * float(i) / 6.0
		b.diya(gp(b, cos(a) * 9.0, -2.0 + sin(a) * 6.0), true)
	b.bell(gp(b, 0.0, 9.0), 1.6)
	b.box(gp(b, 6.0, -5.0) + Vector3(0, 0.03, 0), Vector3(3.0, 0.06, 2.0), "blood", 0.2, false)
	for i in 3:
		b.statue(gp(b, -14.0 + i * 14.0, -20.0), PI, "deity")
	b.banner(gp(b, -11.0, -20.0), 0.0, "cloth_red")
	b.banner(gp(b, 11.0, -20.0), 0.0, "cloth_red")
	for i in 14:
		var a := b.rng.randf() * TAU
		var r := b.rng.randf_range(24.0, 46.0)
		b.rock(gp(b, cos(a) * r, sin(a) * r), b.rng.randf_range(0.4, 1.2))


# -------------------------------------------------------------------- FOREST
static func _forest(b: EnvBuilder) -> void:
	b.make_terrain(150.0, 150, 2.6, "grass", true, [
		[Vector3(0, 0, 8), 12.0, 8.0],
		[Vector3(24, 0, -18), 12.0, 6.0],
		[Vector3(-20, 0, -38), 10.0, 6.0],
		[Vector3(-34, 0, 18), 10.0, 6.0],
	])
	b.player_spawn = gp(b, 0, 42, 0.2)
	# trail markers and clearings
	for i in 10:
		var t := float(i) / 9.0
		var x := sin(t * 3.0) * 7.0
		var z := 38.0 - t * 52.0
		b.diya(gp(b, x, z), true if i % 3 == 0 else false)
	b.anchor("baba", gp(b, 24.0, -18.0))
	b.anchor("camp", gp(b, 24.0, -15.0))
	b.anchor("forest_center", gp(b, 0, 4.0))
	b.anchor("tree_line", gp(b, -22.0, -8.0))
	b.anchor("tree1", gp(b, 10.0, 16.0))
	b.anchor("tree2", gp(b, -14.0, -2.0))
	b.anchor("tree3", gp(b, 18.0, -26.0))
	b.anchor("herb1", gp(b, 7.0, 26.0))
	b.anchor("herb2", gp(b, -11.0, 12.0))
	b.anchor("herb3", gp(b, 16.0, 0.0))
	b.anchor("herb4", gp(b, -6.0, -16.0))
	b.anchor("herb5", gp(b, 30.0, 6.0))
	b.anchor("shrine_small", gp(b, -8.0, 28.0))
	b.anchor("lake", gp(b, -34.0, 18.0))
	b.anchor("exit", gp(b, -20.0, -38.0))
	# Baba's camp
	b.box(gp(b, 27.0, -20.0), Vector3(5.0, 2.8, 4.0), "cloth_saffron", 0.3, true)
	b.cone(gp(b, 27.0, -20.0) + Vector3(0, 2.3, 0), 3.4, 1.6, "cloth_red")
	b.block(27.0, -20.0, 5.0, 4.0, 0.3)
	b.fire(gp(b, 23.0, -16.0), 1.2)
	b.box(gp(b, 24.5, -17.5), Vector3(2.0, 0.08, 1.2), "cloth", 0.2, false)
	b.box(gp(b, 21.5, -19.0), Vector3(2.0, 0.08, 1.2), "cloth", -0.4, false)
	b.shrine(gp(b, -8.0, 28.0), 0.2, true)
	# lake
	b.box(Vector3(-34, 0.02, 18), Vector3(22, 0.06, 16), "water", 0, false)
	b.rock(gp(b, -40, 26), 2.4)
	b.rock(gp(b, -27, 27), 1.8)
	# trees
	for i in 78:
		var a := b.rng.randf() * TAU
		var r := b.rng.randf_range(12.0, 66.0)
		var posx := cos(a) * r
		var posz := sin(a) * r
		if Vector2(posx, posz).distance_to(Vector2(0, 8)) < 5.0:
			continue
		if Vector2(posx, posz).distance_to(Vector2(24, -18)) < 8.0:
			continue
		if Vector2(posx, posz).distance_to(Vector2(-20, -38)) < 6.0:
			continue
		if Vector2(posx, posz).distance_to(Vector2(-34, 18)) < 9.0:
			continue
		var kind := "dead" if i % 9 == 0 else "leafy"
		b.tree(gp(b, posx, posz), b.rng.randf_range(6.0, 12.0), b.rng.randf_range(0.8, 1.4), kind)
	for i in 26:
		var a := b.rng.randf() * TAU
		var r := b.rng.randf_range(8.0, 60.0)
		b.rock(gp(b, cos(a) * r, sin(a) * r), b.rng.randf_range(0.4, 1.3))
	# fallen logs
	for i in 6:
		var lp := gp(b, b.rng.randf_range(-40, 40), b.rng.randf_range(-40, 40))
		b.box(lp + Vector3(0, 0.45, 0), Vector3(4.0, 0.8, 0.8), "bark", b.rng.randf() * TAU, true)
	# hanging cloth totems
	for i in 7:
		var a := b.rng.randf() * TAU
		var r := b.rng.randf_range(14.0, 40.0)
		b.banner(gp(b, cos(a) * r, sin(a) * r), b.rng.randf() * TAU, "cloth_red")


# ---------------------------------------------------------------------- GHAT
static func _ghat(b: EnvBuilder) -> void:
	b.make_terrain(130.0, 130, 0.9, "mud", true, [
		[Vector3(0, 0, 6), 26.0, 8.0],
		[Vector3(0, -0.4, -22), 24.0, 8.0],
	])
	b.player_spawn = gp(b, 0, 22, 0.2)
	# river
	b.box(Vector3(0, -0.35, -38), Vector3(120, 0.5, 34), "water", 0, false)
	# ghat steps
	for i in 6:
		b.box(Vector3(0, -0.1 - i * 0.12, -18 - i * 1.0), Vector3(22, 0.26, 1.1), "stone", 0, true)
	b.box(Vector3(0, 0.05, 8), Vector3(30, 0.1, 34), "paving", 0, false)
	# cremation platforms
	for i in 3:
		var px := -9.0 + i * 9.0
		b.box(Vector3(px, 0.5, -4.0), Vector3(5.0, 0.9, 5.0), "stone", 0, true)
		b.block(px, -4.0, 5.0, 5.0, 0.2)
	b.pyre(gp(b, 0, -10.0), true)
	b.anchor("pyre", gp(b, 0, -10.0))
	b.anchor("pyre_fire", gp(b, 0, -7.6))
	b.anchor("pyre_back", gp(b, 0, -13.5))
	b.anchor("bone1", gp(b, 12.0, 3.0))
	b.anchor("bone2", gp(b, -15.0, -1.0))
	b.anchor("bone3", gp(b, 3.0, -16.0))
	b.anchor("ghat1", gp(b, -11.0, -12.0))
	b.anchor("ghat2", gp(b, 12.0, -14.0))
	b.anchor("vikram", gp(b, 7.0, 7.0))
	b.anchor("ghat_edge", gp(b, 20.0, 9.0))
	b.anchor("temple_small", gp(b, -18.0, 6.0))
	b.anchor("exit", gp(b, 0, 24.0))
	# small temple + idols
	b.shrine(gp(b, -18.0, 6.0), 0.1, false)
	b.diya(gp(b, -14.0, 9.0), true)
	b.diya(gp(b, 15.0, -2.0), true)
	for i in 8:
		var a := b.rng.randf() * TAU
		var r := b.rng.randf_range(20.0, 48.0)
		b.tree(gp(b, cos(a) * r, sin(a) * r), b.rng.randf_range(5.0, 9.0), 0.9, "dead" if i % 3 == 0 else "leafy")
	for i in 16:
		var a := b.rng.randf() * TAU
		var r := b.rng.randf_range(12.0, 40.0)
		b.grave(gp(b, cos(a) * r, sin(a) * r), b.rng.randf() * TAU)
	for i in 6:
		b.rock(gp(b, b.rng.randf_range(-35, 35), b.rng.randf_range(10, 30)), b.rng.randf_range(0.5, 1.6))
	b.fire(gp(b, 18.0, 6.0), 1.0)
	b.fire(gp(b, -16.0, -6.0), 1.3)
	b.banner(gp(b, -6.0, 2.0), 0.0, "cloth_saffron")
	b.banner(gp(b, 6.0, 2.0), 0.0, "cloth_saffron")
	# skulls, bones and pyre wood
	for i in 12:
		var a := b.rng.randf() * TAU
		var r := b.rng.randf_range(8.0, 30.0)
		b.sphere(gp(b, cos(a) * r, -2.0 + sin(a) * r) + Vector3(0, 0.12, 0), 0.22, "bone", false, 0.8)
	for i in 7:
		b.box(gp(b, b.rng.randf_range(-18, 18), b.rng.randf_range(-10, 12)) + Vector3(0, 0.1, 0), Vector3(1.6, 0.15, 0.15), "bone", b.rng.randf() * TAU, false)
	b.box(gp(b, -4.0, 4.0) + Vector3(0, 0.02, 0), Vector3(4.0, 0.04, 3.0), "blood", 0.4, false)
	b.fire(gp(b, 10.0, -8.0), 1.4)
	b.lamp_post(gp(b, 4.0, 12.0), true)


# -------------------------------------------------------------------- SCHOOL
static func _school(b: EnvBuilder) -> void:
	b.make_terrain(120.0, 120, 0.1, "concrete", false, [[Vector3(0, 0, -6), 30.0, 6.0]])
	b.player_spawn = gp(b, 0, 16, 0.2)
	b.box(Vector3(0, 0.06, -4), Vector3(56, 0.12, 40), "paving", 0, false)
	# school block: open corridor front, three classrooms, back wall
	b.box(Vector3(0, 3.5, -11.2), Vector3(38, 7.0, 0.8), "plaster_old", 0, true)
	b.block(0, -11.2, 38, 0.8, 0.2)
	for sx in [-1.0, 1.0]:
		b.box(Vector3(sx * 19.0, 3.5, -6.0), Vector3(0.8, 7.0, 10.0), "plaster_old", 0, true)
		b.block(sx * 19.0, -6.0, 0.8, 10.0, 0.2)
	for px in [-6.0, 6.0]:
		b.box(Vector3(px, 3.5, -6.0), Vector3(0.6, 7.0, 10.0), "plaster_old", 0, true)
		b.block(px, -6.0, 0.6, 10.0, 0.2)
	# front wall segments between doors
	for cx in [-12.0, 0.0, 12.0]:
		for side in [-1.0, 1.0]:
			b.box(Vector3(cx + side * 4.4, 3.5, -1.2), Vector3(3.6, 7.0, 0.6), "plaster_old", 0, true)
			b.block(cx + side * 4.4, -1.2, 3.6, 0.6, 0.15)
	# corridor cut into the block (visual)
	b.box(Vector3(0, 0.1, -1.6), Vector3(36, 0.08, 2.2), "concrete", 0, false)
	for x in [-16.0, -10.0, -4.0, 4.0, 10.0, 16.0]:
		b.cylinder(Vector3(x, 2.0, -0.6), 0.3, 4.0, "concrete", 0, true)
	# classroom doors and windows
	for i in 3:
		var cx := -12.0 + i * 12.0
		b.box(Vector3(cx, 1.3, -1.0), Vector3(1.4, 2.6, 0.15), "wood_dark", 0, false)
		b.box(Vector3(cx - 3.2, 2.8, -1.0), Vector3(1.8, 1.1, 0.1), "emissive_ghost", 0, false)
		b.box(Vector3(cx + 3.2, 2.8, -1.0), Vector3(1.8, 1.1, 0.1), "emissive_ghost", 0, false)
		# desks
		for d in 3:
			b.desk(Vector3(cx - 2.2 + d * 2.2, 0, -4.5), 0.0)
			b.desk(Vector3(cx - 2.2 + d * 2.2, 0, -7.5), 0.0)
		# blackboard
		b.box(Vector3(cx, 2.2, -10.2), Vector3(4.0, 1.8, 0.12), "wood_dark", 0, false)
	# corridor ceiling slab
	b.box(Vector3(0, 7.2, -6.0), Vector3(40, 0.5, 11.0), "concrete", 0, true)
	# upper floor silhouette
	b.box(Vector3(0, 8.0, -8.0), Vector3(40, 6.0, 6.0), "plaster_old", 0, true)
	b.block(0, -8.0, 40, 6.0, 0.3)
	b.box(Vector3(0, 8.2, -1.0), Vector3(38, 0.15, 1.2), "metal", 0, false)
	# stairs at east side
	b.stairs(Vector3(18.0, 0.0, -1.0), 0.0, 2.0, 8, 0.38, 0.9, "concrete")
	# basement entrance
	b.box(Vector3(0, 0.1, -14.0), Vector3(5.0, 0.2, 5.0), "concrete", 0, false)
	b.box(Vector3(0, -0.5, -15.5), Vector3(3.2, 0.3, 3.2), "metal", 0, false)
	b.anchor("basement", gp(b, 0, -14.0))
	b.anchor("class1", gp(b, -12.0, -6.5))
	b.anchor("class2", gp(b, 0.0, -6.5))
	b.anchor("class3", gp(b, 12.0, -6.5))
	b.anchor("class7", gp(b, -12.0, -7.0))
	b.anchor("corridor", gp(b, 0, -1.0))
	b.anchor("lab", gp(b, 18.0, -7.0))
	b.anchor("office", gp(b, -18.0, 2.0))
	b.anchor("vikram", gp(b, 3.0, 7.0))
	b.anchor("evidence1", gp(b, 12.0, -7.0))
	b.anchor("evidence2", gp(b, -16.0, 1.0))
	b.anchor("evidence3", gp(b, 0.0, -9.0))
	b.anchor("exit", gp(b, 0, 17.0))
	# bells on a frame in the yard
	for i in 4:
		b.bell(gp(b, -7.0 + i * 4.6, 6.0), 0.8)
		b.anchor("bell%d" % (i + 1), gp(b, -7.0 + i * 4.6, 5.0))
	# office annex
	b.box(Vector3(-20.0, 2.0, 4.0), Vector3(6.0, 4.0, 6.0), "brick", 0, true)
	b.block(-20.0, 4.0, 6.0, 6.0, 0.3)
	b.box(Vector3(-20.0, 4.2, 4.0), Vector3(6.6, 0.4, 6.6), "roof_dark", 0, true)
	# yard props
	b.fence(gp(b, 22, 14), gp(b, 30, 14))
	b.bench(gp(b, 10.0, 10.0), 0.2)
	b.bench(gp(b, -10.0, 10.0), -0.2)
	for i in 6:
		b.tree(gp(b, b.rng.randf_range(-45, 45), b.rng.randf_range(14, 40)), b.rng.randf_range(6.0, 9.0), 1.0, "leafy" if i % 2 == 0 else "dead")
	b.banner(gp(b, -7.0, 12.0), 0.0, "cloth_red")
	b.banner(gp(b, 7.0, 12.0), 0.0, "cloth_red")
	# swing set, flag pole, bicycles, water tank
	var sw := gp(b, 24.0, 12.0)
	b.box(sw + Vector3(0, 2.2, 0), Vector3(4.0, 0.12, 0.12), "metal", 0, false)
	for sx in [-1.0, 1.0]:
		b.cylinder(sw + Vector3(sx * 1.9, 1.1, 0), 0.06, 2.2, "metal", 0, true)
		b.cylinder(sw + Vector3(sx * 0.7, 1.4, 0), 0.02, 1.6, "metal", 0, false)
	b.box(sw + Vector3(0.7, 0.6, 0), Vector3(0.6, 0.08, 0.3), "wood", 0, false)
	b.box(sw + Vector3(-0.7, 0.6, 0), Vector3(0.6, 0.08, 0.3), "wood", 0, false)
	b.cylinder(gp(b, -24.0, 10.0) + Vector3(0, 4.0, 0), 0.07, 8.0, "metal", 0, true)
	b.box(gp(b, -24.0, 10.0) + Vector3(1.2, 7.7, 0), Vector3(2.2, 1.2, 0.03), "cloth_saffron", 0, false)
	# desks knocked over in corridor
	for i in 4:
		b.box(gp(b, -6.0 + i * 4.0, 2.0) + Vector3(0, 0.4, 0), Vector3(1.2, 0.1, 0.6), "wood", b.rng.randf() * TAU, true)
	b.box(gp(b, 8.0, 4.0) + Vector3(0, 0.02, 0), Vector3(3.0, 0.04, 2.0), "blood", 0.3, false)
	b.box(gp(b, 0.0, -8.0) + Vector3(0, 0.02, 0), Vector3(2.0, 0.04, 2.0), "blood", 0.1, false)


# ------------------------------------------------------------------- TUNNELS
static func _tunnels(b: EnvBuilder) -> void:
	b.make_terrain(110.0, 110, 0.05, "stone", false, [[Vector3(0, 0, 0), 50.0, 6.0]])
	b.player_spawn = gp(b, 0, 22, 0.2)
	# main corridor
	b.tunnel_corridor(Vector3(0, 0, 22), Vector3(0, 0, -20), 5.0, 3.2)
	# west branch
	b.tunnel_corridor(Vector3(0, 0, 8), Vector3(-18, 0, 8), 4.0, 3.0)
	b.tunnel_corridor(Vector3(-18, 0, 8), Vector3(-18, 0, -6), 4.0, 3.0)
	# east branch
	b.tunnel_corridor(Vector3(0, 0, -2), Vector3(17, 0, -2), 4.0, 3.0)
	b.tunnel_corridor(Vector3(17, 0, -2), Vector3(17, 0, -14), 4.0, 3.0)
	b.tunnel_corridor(Vector3(17, 0, -14), Vector3(0, 0, -14), 4.0, 3.0)
	# chamber
	b.box(Vector3(0, 0.1, -30), Vector3(22, 0.2, 16), "paving", 0, false)
	for i in 4:
		b.arch(Vector3(-8 + i * 5.3, 0, -24), PI * 0.5, 5.0, 4.0, "stone")
	b.box(Vector3(0, 3.0, -33), Vector3(22, 6, 0.6), "brick_dark", 0, true)
	b.block(0, -33, 22, 0.6, 0.2)
	# name plaque
	for i in 3:
		b.box(Vector3(-3 + i * 3, 2.0, -32.6), Vector3(1.8, 2.4, 0.12), "stone", 0, false)
	b.box(Vector3(0, 4.0, -32.6), Vector3(10, 0.4, 0.3), "gold", 0, false)
	b.anchor("chamber", gp(b, 0, -29.0))
	b.anchor("wheel", gp(b, 16.0, -12.0))
	b.anchor("wave1", gp(b, 14.0, 0.0))
	b.anchor("wave2", gp(b, -16.0, 6.0))
	b.anchor("wave3", gp(b, 0.0, -10.0))
	b.anchor("valve1", gp(b, -16.0, -4.0))
	b.anchor("valve2", gp(b, 0.0, 2.0))
	b.anchor("valve3", gp(b, 10.0, -2.0))
	b.anchor("floodgate", gp(b, 0, -20.0))
	b.anchor("gate", gp(b, 0, -21.0))
	b.anchor("exit", gp(b, 0, -31.0))
	# anchors are the three valve interactables; share target id through world
	b.anchor("valve_a", gp(b, -16.0, -4.0))
	b.anchor("valve_b", gp(b, 0.0, 2.0))
	b.anchor("valve_c", gp(b, 10.0, -2.0))
	# machinery
	for i in 6:
		b.cylinder(Vector3(-2 + i * 1.2, 1.4, 12.0), 0.22, 2.8, "rust", 0, false)
	b.box(Vector3(0, 0.05, 4), Vector3(4.0, 0.08, 2.0), "water", 0, false)
	for i in 10:
		b.light(Vector3(-20 + i * 4.5, 2.4, -20 + (i % 3) * 8), Color(0.75, 0.14, 0.08), 0.9, 6.0)
	b.fire(Vector3(-16, 0, 0), 0.7)
	b.fire(Vector3(10, 0, -18), 0.7)
	# pipe run
	for i in 9:
		b.cylinder(Vector3(-3.6, 2.6, 20 - i * 4.5), 0.16, 4.4, "rust", PI * 0.5, false)


# -------------------------------------------------------------------- SHRINE
static func _shrine_mountain(b: EnvBuilder) -> void:
	var flats := [[Vector3(0, 4.0, -26), 16.0, 10.0], [Vector3(-8, 2.0, -10), 8.0, 5.0], [Vector3(0, 0.8, 14), 10.0, 6.0]]
	b.make_terrain(140.0, 140, 4.2, "rock", false, flats)
	b.player_spawn = gp(b, 0, 38, 0.2)
	# switchback ramp
	var ramp := [[0, 38, 0.4], [0, 26, 0.4], [-6, 16, 0.9], [-9, 6, 1.4], [-6, -4, 2.2], [0, -10, 2.6], [0, -18, 3.4], [0, -26, 4.0]]
	for i in range(ramp.size() - 1):
		var a: Array = ramp[i]
		var c: Array = ramp[i + 1]
		var ax := float(a[0])
		var az := float(a[1])
		var ay := float(a[2])
		var cx := float(c[0])
		var cz := float(c[1])
		var cy := float(c[2])
		var mid := Vector3((ax + cx) * 0.5, (ay + cy) * 0.5, (az + cz) * 0.5)
		var len_z: float = abs(cz - az) + 1.0
		var rot: float = atan2(cx - ax, cz - az)
		b.box(Vector3(mid.x, mid.y + 0.12, mid.z), Vector3(6.0, 0.25, len_z + 1.0), "stone", rot, false)
		for s in [-1, 1]:
			b.box(Vector3(mid.x + cos(rot) * 3.4 * s, mid.y + 0.8, mid.z - sin(rot) * 3.4 * s), Vector3(0.8, 1.6, len_z), "stone", rot, true)
	# shrine on plateau
	var top := Vector3(0, b.y(0, -26), -26)
	b.shrine(Vector3(top.x, top.y, top.z), 0.0, false)
	b.anchor("wp1", gp(b, 0, 24))
	b.anchor("wp2", gp(b, -9, 6))
	b.anchor("wp3", gp(b, 0, -16))
	b.anchor("shrine_top", gp(b, 6.0, -26.0))
	b.anchor("relic1", gp(b, -12.0, -18.0))
	b.anchor("relic2", gp(b, 12.0, -18.0))
	b.anchor("relic3", gp(b, -12.0, -30.0))
	b.anchor("relic4", gp(b, 12.0, -30.0))
	b.anchor("exit", gp(b, 0, -34.0))
	# prayer flags / lanterns / statues
	for i in 10:
		var t := float(i) / 9.0
		b.banner(gp(b, -4.0 + sin(t * 8.0) * 2.0, 30.0 - t * 54.0), 1.2, "cloth_saffron" if i % 2 == 0 else "cloth_red")
	for i in 4:
		b.statue(gp(b, -10.0 + i * 6.5, -22.0), 0.0, "guardian")
		b.light(Vector3(-10.0 + i * 6.5, b.y(-10.0 + i * 6.5, -22.0) + 2.0, -22.0), Color(1.0, 0.6, 0.25), 1.0, 7.0)
	# cliffs / mountains
	for i in 14:
		var a := b.rng.randf() * TAU
		var r := b.rng.randf_range(44.0, 66.0)
		var mp := gp(b, cos(a) * r, sin(a) * r)
		b.cone(mp + Vector3(0, b.rng.randf_range(6, 16), 0), b.rng.randf_range(8, 15), b.rng.randf_range(14, 26), "rock")
	for i in 20:
		var a := b.rng.randf() * TAU
		var r := b.rng.randf_range(22.0, 50.0)
		b.rock(gp(b, cos(a) * r, sin(a) * r), b.rng.randf_range(0.7, 2.2))
	for i in 12:
		b.tree(gp(b, b.rng.randf_range(-45, 45), b.rng.randf_range(10, 40)), b.rng.randf_range(5.0, 8.0), 0.8, "dead")
	# offering stones and prayer wheels
	for i in 7:
		var a := TAU * float(i) / 7.0
		b.box(gp(b, cos(a) * 6.0, -24 + sin(a) * 6.0) + Vector3(0, 0.35, 0), Vector3(0.8, 0.7, 0.8), "stone", a, true)
		b.diya(gp(b, cos(a) * 6.0, -24 + sin(a) * 6.0) + Vector3(0, 0.75, 0), true)
	b.fire(gp(b, -6.0, -28.0), 1.2)
	b.box(gp(b, 0.0, -20.0) + Vector3(0, 0.02, 0), Vector3(3.0, 0.04, 2.0), "blood", 0.2, false)


# ------------------------------------------------------------------ MAHAL
static func _hx(b: EnvBuilder, cx: float, cz: float, width: float, wall_h: float, open_h: float, mat: String) -> void:
	if wall_h > open_h + 0.05:
		b.box(Vector3(cx, (open_h + wall_h) * 0.5, cz), Vector3(width, wall_h - open_h, 0.36), mat, 0.0, false)


static func _hz(b: EnvBuilder, cx: float, cz: float, width: float, wall_h: float, open_h: float, mat: String) -> void:
	if wall_h > open_h + 0.05:
		b.box(Vector3(cx, (open_h + wall_h) * 0.5, cz), Vector3(0.36, wall_h - open_h, width), mat, 0.0, false)


static func _mahal(b: EnvBuilder) -> void:
	b.bounds = Rect2(-34.0, -24.0, 68.0, 48.0)
	b.player_spawn = Vector3(0, 0.2, 20.6)
	var f := "res://assets/models/haveli/furniture/"
	var c := "res://assets/models/haveli/castle/"
	var stone := "stone"
	var plaster := "plaster_old"
	var dark := "black_stone"

	# ---------------------------------------------------------------- floors
	b.box(Vector3(-23.5, -0.14, -2.5), Vector3(19.0, 0.28, 41.0), "stone", 0, true)
	b.box(Vector3(23.5, -0.14, -2.5), Vector3(19.0, 0.28, 41.0), "stone", 0, true)
	b.box(Vector3(0, -0.14, 0), Vector3(28.0, 0.28, 46.0), "stone", 0, true)
	b.room_floor(Vector3(0, 0, 20.5), Vector2(28, 5), "paving")
	b.room_floor(Vector3(0, 0, 11.5), Vector2(28, 13), "marble")
	b.room_floor(Vector3(0, 0, -1.5), Vector2(28, 13), "marble")
	b.room_floor(Vector3(0, 0, -11), Vector2(28, 6), "stone")
	b.room_floor(Vector3(0, 0, -18.5), Vector2(20, 9), dark)
	b.room_floor(Vector3(-23.5, 0, 12.5), Vector2(19, 11), "wood")
	b.room_floor(Vector3(-23.5, 0, 3.5), Vector2(19, 9), "wood")
	b.room_floor(Vector3(-23.5, 0, -5.5), Vector2(19, 9), "wood")
	b.room_floor(Vector3(-23.5, 0, -16), Vector2(19, 12), dark)
	b.room_floor(Vector3(23.5, 0, 12.5), Vector2(19, 11), "wood")
	b.room_floor(Vector3(23.5, 0, 3.5), Vector2(19, 9), "paving")
	b.room_floor(Vector3(23.5, 0, -5.5), Vector2(19, 9), "stone")
	b.room_floor(Vector3(23.5, 0, -16), Vector2(19, 12), "moss")
	# dark stone borders frame the grand rooms
	b.box(Vector3(0, 0.035, 4.9), Vector3(26.4, 0.02, 0.7), "black_stone", 0, false)
	b.box(Vector3(0, 0.035, -7.9), Vector3(26.4, 0.02, 0.7), "black_stone", 0, false)
	b.box(Vector3(-13.0, 0.035, -1.5), Vector3(0.7, 0.02, 12.4), "black_stone", 0, false)
	b.box(Vector3(13.0, 0.035, -1.5), Vector3(0.7, 0.02, 12.4), "black_stone", 0, false)
	b.box(Vector3(0, 0.035, 17.8), Vector3(26.4, 0.02, 0.55), "black_stone", 0, false)
	b.box(Vector3(0, 0.035, 5.2), Vector3(26.4, 0.02, 0.55), "black_stone", 0, false)
	b.box(Vector3(-12.9, 0.035, 11.5), Vector3(0.55, 0.02, 12.6), "black_stone", 0, false)
	b.box(Vector3(12.9, 0.035, 11.5), Vector3(0.55, 0.02, 12.6), "black_stone", 0, false)

	# ---------------------------------------------------------- stone walls
	b.wall(Vector3(-14, 0, 23), Vector3(-2.2, 0, 23), 5.0, "brick_dark")
	b.wall(Vector3(2.2, 0, 23), Vector3(14, 0, 23), 5.0, "brick_dark")
	b.wall(Vector3(-14, 0, 18), Vector3(-2.5, 0, 18), 8.2, plaster)
	b.wall(Vector3(2.5, 0, 18), Vector3(14, 0, 18), 8.2, plaster)
	b.wall(Vector3(-33, 0, 18), Vector3(-14, 0, 18), 4.4, plaster)
	b.wall(Vector3(14, 0, 18), Vector3(33, 0, 18), 4.4, plaster)
	b.wall(Vector3(-33, 0, -23), Vector3(-33, 0, 18), 4.4, plaster)
	b.wall(Vector3(33, 0, -23), Vector3(33, 0, 18), 6.4, plaster)
	b.wall(Vector3(-33, 0, -23), Vector3(-10, 0, -23), 4.4, plaster)
	b.wall(Vector3(10, 0, -23), Vector3(33, 0, -23), 6.4, plaster)
	b.wall(Vector3(-10, 0, -23), Vector3(10, 0, -23), 5.2, dark)

	# foyer / aangan side walls with exact door openings
	b.wall(Vector3(-14, 0, 5), Vector3(-14, 0, 12), 8.2, plaster)
	b.wall(Vector3(-14, 0, 15), Vector3(-14, 0, 18), 8.2, plaster)
	b.wall(Vector3(14, 0, 5), Vector3(14, 0, 12), 8.2, plaster)
	b.wall(Vector3(14, 0, 15), Vector3(14, 0, 18), 8.2, plaster)
	b.wall(Vector3(-14, 0, 18), Vector3(-14, 0, 23), 5.0, "brick_dark")
	b.wall(Vector3(14, 0, 18), Vector3(14, 0, 23), 5.0, "brick_dark")
	_hz(b, -14, 13.5, 3.0, 8.2, 3.6, plaster)
	_hz(b, 14, 13.5, 3.0, 8.2, 3.6, plaster)
	b.archway(Vector3(-14, 0, 13.5), PI * 0.5, 3.2, 3.6)
	b.archway(Vector3(14, 0, 13.5), PI * 0.5, 3.2, 3.6)

	# hall sides
	b.wall(Vector3(-14, 0, -8), Vector3(-14, 0, 0), 6.6, plaster)
	b.wall(Vector3(-14, 0, 3), Vector3(-14, 0, 5), 6.6, plaster)
	b.wall(Vector3(14, 0, -8), Vector3(14, 0, 0), 6.6, plaster)
	b.wall(Vector3(14, 0, 3), Vector3(14, 0, 5), 6.6, plaster)
	_hz(b, -14, 1.5, 3.0, 6.6, 3.6, plaster)
	_hz(b, 14, 1.5, 3.0, 6.6, 3.6, plaster)
	b.archway(Vector3(-14, 0, 1.5), PI * 0.5, 3.2, 3.6)
	b.archway(Vector3(14, 0, 1.5), PI * 0.5, 3.2, 3.6)

	# gallery sides and outer wings north
	b.wall(Vector3(-14, 0, -14), Vector3(-14, 0, -12), 4.4, plaster)
	b.wall(Vector3(-14, 0, -9), Vector3(-14, 0, -8), 4.4, plaster)
	b.wall(Vector3(14, 0, -14), Vector3(14, 0, -12), 4.4, plaster)
	b.wall(Vector3(14, 0, -9), Vector3(14, 0, -8), 4.4, plaster)
	b.wall(Vector3(-14, 0, -23), Vector3(-14, 0, -14), 4.4, plaster)
	b.wall(Vector3(14, 0, -23), Vector3(14, 0, -14), 4.4, plaster)
	b.wall(Vector3(-10, 0, -23), Vector3(-10, 0, -14), 5.2, dark)
	b.wall(Vector3(10, 0, -23), Vector3(10, 0, -14), 5.2, dark)
	_hz(b, -14, -10.5, 3.0, 4.4, 3.6, plaster)
	_hz(b, 14, -10.5, 3.0, 4.4, 3.6, plaster)
	b.archway(Vector3(-14, 0, -10.5), PI * 0.5, 3.2, 3.6)
	b.archway(Vector3(14, 0, -10.5), PI * 0.5, 3.2, 3.6)

	# foyer / aangan boundary
	b.wall(Vector3(-14, 0, 18), Vector3(-2.5, 0, 18), 8.2, plaster)
	b.wall(Vector3(2.5, 0, 18), Vector3(14, 0, 18), 8.2, plaster)
	b.archway(Vector3(0, 0, 18), 0, 5.0, 4.8)
	_hx(b, 0, 18, 5.0, 8.2, 4.8, plaster)

	# hall / aangan boundary
	b.wall(Vector3(-14, 0, 5), Vector3(-3, 0, 5), 8.2, plaster)
	b.wall(Vector3(3, 0, 5), Vector3(14, 0, 5), 8.2, plaster)
	b.archway(Vector3(0, 0, 5), 0, 6.0, 4.6)
	_hx(b, 0, 5, 6.0, 8.2, 4.6, plaster)
	# hall / gallery boundary
	b.wall(Vector3(-14, 0, -8), Vector3(-3, 0, -8), 6.6, plaster)
	b.wall(Vector3(3, 0, -8), Vector3(14, 0, -8), 6.6, plaster)
	b.archway(Vector3(0, 0, -8), 0, 5.4, 4.4)
	_hx(b, 0, -8, 5.4, 6.6, 4.4, plaster)
	# gallery / shrine boundary
	b.wall(Vector3(-10, 0, -14), Vector3(-2, 0, -14), 5.2, dark)
	b.wall(Vector3(2, 0, -14), Vector3(10, 0, -14), 5.2, dark)
	b.archway(Vector3(0, 0, -14), 0, 4.2, 4.3)
	_hx(b, 0, -14, 4.2, 5.2, 4.3, dark)
	# shrine side haunches
	b.wall(Vector3(-14, 0, -14), Vector3(-10, 0, -14), 5.2, dark)
	b.wall(Vector3(10, 0, -14), Vector3(14, 0, -14), 5.2, dark)

	# west wing internal walls (with doors)
	b.wall(Vector3(-33, 0, 8), Vector3(-27.5, 0, 8), 4.4, plaster)
	b.wall(Vector3(-24.5, 0, 8), Vector3(-14, 0, 8), 4.4, plaster)
	b.wall(Vector3(-33, 0, -1), Vector3(-28.5, 0, -1), 4.4, plaster)
	b.wall(Vector3(-25.5, 0, -1), Vector3(-14, 0, -1), 4.4, plaster)
	b.wall(Vector3(-33, 0, -10), Vector3(-22.5, 0, -10), 4.4, plaster)
	b.wall(Vector3(-19.5, 0, -10), Vector3(-14, 0, -10), 4.4, plaster)
	# east wing internal walls
	b.wall(Vector3(14, 0, 8), Vector3(23, 0, 8), 4.4, plaster)
	b.wall(Vector3(26, 0, 8), Vector3(33, 0, 8), 4.4, plaster)
	b.wall(Vector3(14, 0, -1), Vector3(27, 0, -1), 4.4, plaster)
	b.wall(Vector3(30, 0, -1), Vector3(33, 0, -1), 4.4, plaster)
	b.wall(Vector3(14, 0, -10), Vector3(17, 0, -10), 6.4, plaster)
	b.wall(Vector3(20, 0, -10), Vector3(33, 0, -10), 6.4, plaster)
	# temple cornice: seals the ceiling seam and hides the glass roof beyond
	b.box(Vector3(23.5, 4.62, -9.78), Vector3(18.6, 0.55, 0.45), "wood_dark", 0, false)
	b.box(Vector3(23.5, 4.62, -1.22), Vector3(18.6, 0.55, 0.45), "wood_dark", 0, false)
	# wing doors + headers
	for d in [
		[-14, 13.5, 3.2, 8.2, true], [14, 13.5, 3.2, 8.2, true],
		[-14, 1.5, 3.2, 6.6, true], [14, 1.5, 3.2, 6.6, true],
		[-14, -10.5, 3.2, 4.4, true], [14, -10.5, 3.2, 4.4, true],
	]:
		var x := float(d[0])
		var z := float(d[1])
		var w := float(d[2])
		var h := float(d[3])
		if bool(d[4]):
			_hz(b, x, z, w, h, 3.6, plaster)
	for d in [
		[-26, 8, 3.0, 4.4], [24.5, 8, 3.0, 4.4],
		[-27, -1, 3.0, 4.4], [28.5, -1, 3.0, 4.4],
		[-21, -10, 3.0, 4.4], [18.5, -10, 3.0, 4.4],
	]:
		_hx(b, float(d[0]), float(d[1]), float(d[2]), float(d[3]), 3.6, plaster)
	b.archway(Vector3(-26, 0, 8), 0, 3.0, 3.6)
	b.archway(Vector3(-27, 0, -1), 0, 3.0, 3.6)
	b.archway(Vector3(-21, 0, -10), 0, 3.0, 3.6)
	b.archway(Vector3(24.5, 0, 8), 0, 3.0, 3.6)
	b.archway(Vector3(28.5, 0, -1), 0, 3.0, 3.6)
	b.archway(Vector3(18.5, 0, -10), 0, 3.0, 3.6)

	# ----------------------------------------------------------- ceilings
	b.ceiling(Vector3(0, 0, 20.5), Vector2(28, 5), 5.0, "plaster_old", true)
	b.ceiling(Vector3(0, 0, -1.5), Vector2(28, 13), 6.6, "plaster_old", true)
	b.ceiling(Vector3(0, 0, -11), Vector2(28, 6), 4.2, "plaster_old", true)
	b.ceiling(Vector3(0, 0, -18.5), Vector2(20, 9), 5.2, dark, true)
	b.ceiling(Vector3(-23.5, 0, 12.5), Vector2(19, 11), 4.4, plaster, true)
	b.ceiling(Vector3(-23.5, 0, 3.5), Vector2(19, 9), 4.4, plaster, true)
	b.ceiling(Vector3(-23.5, 0, -5.5), Vector2(19, 9), 4.4, plaster, true)
	b.ceiling(Vector3(-23.5, 0, -16), Vector2(19, 12), 3.4, stone, true)
	b.ceiling(Vector3(23.5, 0, 12.5), Vector2(19, 11), 4.4, plaster, true)
	b.ceiling(Vector3(23.5, 0, 3.5), Vector2(19, 9), 4.4, plaster, true)
	b.ceiling(Vector3(23.5, 0, -5.5), Vector2(19, 9), 4.6, stone, true)
	b.ceiling(Vector3(23.5, 0, -16), Vector2(19, 12), 6.2, "moss", true)
	# aangan roof lantern: four border slabs + glowing glass
	b.box(Vector3(0, 8.34, 6.75), Vector3(28, 0.28, 3.5), "plaster_old", 0, false)
	b.box(Vector3(0, 8.34, 16.25), Vector3(28, 0.28, 3.5), "plaster_old", 0, false)
	b.box(Vector3(-11.5, 8.34, 11.5), Vector3(5, 0.28, 6.0), "plaster_old", 0, false)
	b.box(Vector3(11.5, 8.34, 11.5), Vector3(5, 0.28, 6.0), "plaster_old", 0, false)
	b.box(Vector3(0, 8.58, 11.5), Vector3(18, 0.12, 6.0), "window", 0, false)
	for i in 7:
		b.box(Vector3(-9 + i * 3, 8.44, 11.5), Vector3(0.16, 0.2, 6.0), "wood_dark", 0, false)
	for i in 4:
		b.box(Vector3(0, 8.44, 8.5 + i * 2.0), Vector3(18, 0.2, 0.16), "wood_dark", 0, false)
	b.box(Vector3(0, 8.28, 11.5), Vector3(18.4, 0.16, 6.4), "gold", 0, false)

	# -------------------------------------------------------------- anchors
	b.anchor("gate", Vector3(0, 0.1, 21.7))
	b.anchor("exit", Vector3(0, 0.1, 21.2))
	b.anchor("lamp1", Vector3(-8.5, 0.1, 19.5))
	b.anchor("lamp2", Vector3(8.5, 0.1, 19.4))
	b.anchor("path_south", Vector3(0, 0.1, 17.0))
	b.anchor("path_north", Vector3(0, 0.1, 6.0))
	b.anchor("meera", Vector3(-4.8, 0.1, 13.2))
	b.anchor("well", Vector3(-7.8, 0.1, 12.7))
	b.anchor("well_shadow", Vector3(-10.4, 0.1, 14.8))
	b.anchor("shrine", Vector3(8.4, 0.1, 9.6))
	b.anchor("courtyard", Vector3(0, 0.1, 11.4))
	b.anchor("courtyard_well", Vector3(-7.8, 0.1, 12.7))
	b.anchor("hall", Vector3(0, 0.1, -1.0))
	b.anchor("hall_corner", Vector3(11.2, 0.1, -6.2))
	b.anchor("hall_door", Vector3(0, 0.1, -7.4))
	b.anchor("stair", Vector3(11.2, 0.1, 3.0))
	b.anchor("page3", Vector3(4.0, 0.1, -2.2))
	b.anchor("lamp3", Vector3(-11.8, 0.1, 7.0))
	b.anchor("mirror_room", Vector3(24.0, 0.1, 14.0))
	b.anchor("page2", Vector3(24.0, 0.1, 12.6))
	b.anchor("page1", Vector3(-25.0, 0.1, 4.6))
	b.anchor("altar", Vector3(24.0, 0.1, -6.2))
	b.anchor("temple_center", Vector3(24.0, 0.1, -3.2))
	b.anchor("trishul", Vector3(24.0, 0.1, -8.2))
	b.anchor("item1", Vector3(18.0, 0.1, -3.5))
	b.anchor("item2", Vector3(30.0, 0.1, -3.5))
	b.anchor("item3", Vector3(24.0, 0.1, -9.0))
	b.anchor("crypt", Vector3(31.0, 0.1, -8.6))
	b.anchor("guard1", Vector3(19.5, 0.1, -8.4))
	b.anchor("guard2", Vector3(28.5, 0.1, -8.4))
	b.anchor("idol1", Vector3(20.0, 0.1, -8.6))
	b.anchor("idol2", Vector3(24.0, 0.1, -8.6))
	b.anchor("idol3", Vector3(28.0, 0.1, -8.6))
	b.anchor("baba", Vector3(25.0, 0.1, -18.0))
	b.anchor("camp", Vector3(29.5, 0.1, -20.0))
	b.anchor("forest_center", Vector3(24.0, 0.1, -16.0))
	b.anchor("tree_line", Vector3(19.0, 0.1, -16.5))
	b.anchor("tree1", Vector3(29.0, 0.1, -15.0))
	b.anchor("tree2", Vector3(21.0, 0.1, -20.0))
	b.anchor("tree3", Vector3(30.5, 0.1, -17.5))
	b.anchor("lake", Vector3(18.0, 0.1, -15.0))
	b.anchor("shrine_small", Vector3(20.5, 0.1, -11.5))
	b.anchor("herb1", Vector3(17.5, 0.1, -12.0))
	b.anchor("herb2", Vector3(30.0, 0.1, -12.0))
	b.anchor("herb3", Vector3(18.0, 0.1, -21.2))
	b.anchor("herb4", Vector3(31.0, 0.1, -21.2))
	b.anchor("herb5", Vector3(24.0, 0.1, -11.2))
	b.anchor("bone1", Vector3(-30.0, 0.1, -20.0))
	b.anchor("bone2", Vector3(-20.0, 0.1, -21.0))
	b.anchor("bone3", Vector3(-27.0, 0.1, -12.5))
	b.anchor("pyre", Vector3(-24.0, 0.1, -18.0))
	b.anchor("pyre_fire", Vector3(-24.0, 0.1, -17.0))
	b.anchor("pyre_back", Vector3(-24.0, 0.1, -21.0))
	b.anchor("ghat_edge", Vector3(-17.5, 0.1, -13.0))
	b.anchor("temple_small", Vector3(-31.0, 0.1, -13.0))
	b.anchor("vikram", Vector3(-23.0, 0.1, -11.6))
	b.anchor("ghat1", Vector3(-19.0, 0.1, -18.0))
	b.anchor("ghat2", Vector3(-28.0, 0.1, -17.0))
	b.anchor("class1", Vector3(17.0, 0.1, 1.0))
	b.anchor("class2", Vector3(29.0, 0.1, 1.0))
	b.anchor("corridor", Vector3(16.0, 0.1, 3.8))
	b.anchor("class7", Vector3(22.0, 0.1, 2.0))
	b.anchor("evidence1", Vector3(19.0, 0.1, 6.2))
	b.anchor("evidence2", Vector3(31.0, 0.1, 2.0))
	b.anchor("evidence3", Vector3(25.0, 0.1, 6.8))
	b.anchor("lab", Vector3(17.0, 0.1, 4.8))
	b.anchor("office", Vector3(31.0, 0.1, 6.8))
	b.anchor("basement", Vector3(31.2, 0.1, 5.6))
	b.anchor("bell1", Vector3(18.0, 0.1, 6.5))
	b.anchor("bell2", Vector3(22.0, 0.1, 6.5))
	b.anchor("bell3", Vector3(26.0, 0.1, 6.5))
	b.anchor("bell4", Vector3(30.0, 0.1, 6.5))
	b.anchor("wheel", Vector3(-18.0, 0.1, -16.0))
	b.anchor("valve1", Vector3(-31.0, 0.1, -16.0))
	b.anchor("valve2", Vector3(-31.0, 0.1, -11.5))
	b.anchor("valve3", Vector3(-18.0, 0.1, -11.5))
	b.anchor("floodgate", Vector3(-24.0, 0.1, -21.4))
	b.anchor("tunnel_gate", Vector3(-24.0, 0.1, -13.0))
	b.anchor("chamber", Vector3(-24.0, 0.1, -20.0))
	b.anchor("tunnel_exit", Vector3(-15.4, 0.1, -17.0))
	b.anchor("wave1", Vector3(-28.0, 0.1, -19.0))
	b.anchor("wave2", Vector3(-20.0, 0.1, -18.5))
	b.anchor("wave3", Vector3(-31.0, 0.1, -20.5))
	b.anchor("gallery_enter", Vector3(0.0, 0.1, -9.4))
	b.anchor("wp1", Vector3(12.0, 0.1, -9.5))
	b.anchor("wp2", Vector3(14.0, 0.1, -12.5))
	b.anchor("wp3", Vector3(6.0, 0.1, -14.5))
	b.anchor("shrine_top", Vector3(0.0, 0.1, -18.5))
	b.anchor("relic1", Vector3(-6.5, 0.1, -16.0))
	b.anchor("relic2", Vector3(6.5, 0.1, -16.0))
	b.anchor("relic3", Vector3(-6.5, 0.1, -21.5))
	b.anchor("relic4", Vector3(6.5, 0.1, -21.5))
	b.anchor("banyan", Vector3(6.8, 0.1, 12.8))
	b.anchor("anchor", Vector3(6.8, 0.1, 12.8))
	b.anchor("anchor1", Vector3(3.0, 0.1, 10.5))
	b.anchor("anchor2", Vector3(10.5, 0.1, 10.5))
	b.anchor("anchor3", Vector3(6.8, 0.1, 15.5))
	b.anchor("ruin1", Vector3(12.0, 0.1, 9.5))
	b.anchor("ruin2", Vector3(2.0, 0.1, 15.5))
	b.anchor("shadow1", Vector3(-10.0, 0.1, 14.5))
	b.anchor("shadow2", Vector3(9.5, 0.1, 6.8))
	b.anchor("finale_enter", Vector3(0.0, 0.1, 16.5))

	# -------------------------------------------------------------- foyer
	b.archway(Vector3(0, 0, 23), 0, 5.2, 4.8)
	_hx(b, 0, 23, 4.4, 5.0, 4.8, "brick_dark")
	b.anchor("haveli_gate", Vector3(0, 0.1, 22.2))
	b.pillar(Vector3(-11.5, 0, 20.2), 5.0, 0.34)
	b.pillar(Vector3(11.5, 0, 20.2), 5.0, 0.34)
	b.chandelier(Vector3(0, 3.4, 20.5), true, 1.15, true)
	b.prop(f + "rugRectangle.glb", Vector3(0, 0.03, 20.5), 0, 3.0, Vector3.ZERO, false, false, true)
	b.prop(f + "bench.glb", Vector3(-6.0, 0, 21.2), 0, 2.0, Vector3.ZERO, true, true, true)
	b.prop(f + "bench.glb", Vector3(6.0, 0, 21.2), 0, 2.0, Vector3.ZERO, true, true, true)
	b.prop(f + "tableCross.glb", Vector3(-3.4, 0, 19.0), 0, 2.0, Vector3.ZERO, true, true, true)
	b.prop(f + "pottedPlant.glb", Vector3(-11.2, 0, 19.3), 0, 2.2, Vector3.ZERO, false, true, true)
	b.prop(f + "pottedPlant.glb", Vector3(11.2, 0, 19.3), 0, 2.2, Vector3.ZERO, false, true, true)
	b.portrait(Vector3(-13.8, 0, 20.5), PI * 0.5, 1.1)
	b.portrait(Vector3(13.8, 0, 20.5), -PI * 0.5, 1.1)
	b.wall_panel(Vector3(-13.8, 0, 19.4), PI * 0.5, Vector2(2.4, 2.3))
	b.wall_panel(Vector3(13.8, 0, 19.4), -PI * 0.5, Vector2(2.4, 2.3))
	b.sconce(Vector3(-13.8, 2.2, 21.8), PI * 0.5)
	b.sconce(Vector3(13.8, 2.2, 21.8), -PI * 0.5)
	b.jaali_window(Vector3(-6.4, 3.0, 22.8), PI, Vector2(1.3, 1.5))
	b.jaali_window(Vector3(6.4, 3.0, 22.8), PI, Vector2(1.3, 1.5))
	b.scroll_banner(Vector3(-4.8, 0, 22.6), 2.9, "cloth_red")
	b.scroll_banner(Vector3(4.8, 0, 22.6), 2.9, "cloth_saffron")
	b.diya(Vector3(-8.5, 0, 19.5), true)
	b.diya(Vector3(8.5, 0, 19.4), true)
	b.armor_stand(Vector3(-10.2, 0, 20.8), PI * 0.5)
	b.armor_stand(Vector3(10.2, 0, 20.8), -PI * 0.5)
	b.candle_cluster(Vector3(0, 0, 19.0), false)

	# ------------------------------------------------------------- aangan
	b.well(Vector3(-7.8, 0, 12.7), 1.55)
	b.shrine(Vector3(8.4, 0, 9.6), -PI * 0.5, true)
	b.banyan(Vector3(6.8, 0, 12.8), 0.72)
	b.chandelier(Vector3(0, 6.1, 11.5), true, 1.55, true)
	for px in [-10.0, 10.0]:
		for pz in [7.0, 16.0]:
			b.pillar(Vector3(px, 0, pz), 8.2, 0.4, "stone")
	# rangoli
	for i in 5:
		var col: String = ["paint_red", "paint_ochre", "paint_white", "paint_green", "paint_red"][i]
		b.cylinder(Vector3(0, 0.045 + i * 0.002, 11.4), 2.2 - i * 0.4, 0.012, col, 0.0, false)
	for i in 12:
		var a := TAU * float(i) / 12.0
		b.diya(Vector3(cos(a) * 2.8, 0, 11.4 + sin(a) * 2.8), i % 3 == 0)
	b.prop(f + "bench.glb", Vector3(-12.0, 0, 7.6), PI * 0.5, 2.0, Vector3.ZERO, true, true, true)
	b.prop(f + "bench.glb", Vector3(12.0, 0, 7.6), -PI * 0.5, 2.0, Vector3.ZERO, true, true, true)
	for i in 2:
		var p := Vector3(-12.2 + i * 24.4, 0, 17.4)
		b.prop(f + "pottedPlant.glb", p, 0, 2.0 + (i % 2) * 0.3, Vector3.ZERO, false, true, true)
	# hanging banners and jaali
	for bx in [-6.0, 6.0]:
		b.prop(c + "flag-banner-long.glb", Vector3(bx, 6.5, 5.25), PI, 1.35)
	b.portrait(Vector3(-13.8, 0, 15.0), PI * 0.5, 1.2)
	b.portrait(Vector3(13.8, 0, 15.0), -PI * 0.5, 1.2)
	for zz in [7.2, 10.2, 13.2, 16.2]:
		b.sconce(Vector3(-13.8, 2.2, zz), PI * 0.5)
		b.sconce(Vector3(13.8, 2.2, zz), -PI * 0.5)
	for zz in [8.8, 14.2]:
		b.jaali_window(Vector3(-13.8, 4.5, zz), PI * 0.5, Vector2(1.7, 2.5))
		b.jaali_window(Vector3(13.8, 4.5, zz), -PI * 0.5, Vector2(1.7, 2.5))
	b.jaali_window(Vector3(0, 5.4, 17.75), PI, Vector2(5.2, 2.1))
	b.hanging_lamp(Vector3(-9.6, 3.3, 11.5))
	b.hanging_lamp(Vector3(9.6, 3.3, 11.5))
	for xx in [-8.0, 8.0]:
		b.wall_panel(Vector3(xx, 0, 17.8), PI, Vector2(2.2, 2.2))
	b.candle_cluster(Vector3(-11.4, 0, 14.0), false)
	b.candle_cluster(Vector3(11.4, 0, 14.0), false)

	# --------------------------------------------------------------- hall
	b.prop(f + "rugRectangle.glb", Vector3(0, 0.03, -2.2), 0, 5.7, Vector3.ZERO, false, false, true)
	b.prop(f + "table.glb", Vector3(-7.5, 0, 2.0), 0, 0.0, Vector3(3.4, 2.6, 2.3), true, true, true)
	for i in 3:
		b.prop(f + "chair.glb", Vector3(-8.45 + i * 0.95, 0, 0.9), PI, 2.0, Vector3.ZERO, true, true, true)
		b.prop(f + "chair.glb", Vector3(-8.45 + i * 0.95, 0, 3.1), 0, 2.0, Vector3.ZERO, true, true, true)
	b.prop(f + "chair.glb", Vector3(-9.25, 0, 2.0), -PI * 0.5, 2.0, Vector3.ZERO, true, true, true)
	b.prop(f + "chair.glb", Vector3(-5.75, 0, 2.0), PI * 0.5, 2.0, Vector3.ZERO, true, true, true)
	b.prop(f + "sideTable.glb", Vector3(-10.5, 0, 2.0), 0, 2.0, Vector3.ZERO, true, true, true)
	b.prop(f + "sideTable.glb", Vector3(10.5, 0, 2.0), 0, 2.0, Vector3.ZERO, true, true, true)
	for zz in [-6.0, -3.0, 0.0, 3.0]:
		b.prop(f + "bookcaseClosed.glb", Vector3(-12.8, 0, zz), PI * 0.5, 2.2, Vector3.ZERO, false, true, true)
		b.prop(f + "bookcaseClosed.glb", Vector3(12.8, 0, zz), -PI * 0.5, 2.2, Vector3.ZERO, false, true, true)
	b.prop(f + "tableRound.glb", Vector3(-9.0, 0, -6.2), 0, 2.2, Vector3.ZERO, true, true, true)
	b.prop(f + "chairCushion.glb", Vector3(-9.0, 0, -7.0), 0, 2.0, Vector3.ZERO, true, true, true)
	b.prop(f + "tableCross.glb", Vector3(9.0, 0, -5.0), 0, 2.2, Vector3.ZERO, true, true, true)
	b.prop(f + "plantSmall1.glb", Vector3(-12.4, 0, -7.0), 0, 2.0, Vector3.ZERO, false, false, true)
	b.chandelier(Vector3(0, 4.9, 2.1), true, 1.15, false)
	b.chandelier(Vector3(0, 4.9, -3.0), true, 1.05, true)
	b.portrait(Vector3(-13.8, 0, -5.0), PI * 0.5, 1.3)
	b.portrait(Vector3(13.8, 0, -5.0), -PI * 0.5, 1.3)
	for zz in [-6.2, -3.4, -0.6, 2.4, 4.4]:
		b.sconce(Vector3(-13.8, 2.2, zz), PI * 0.5)
		b.sconce(Vector3(13.8, 2.2, zz), -PI * 0.5)
	b.wall_panel(Vector3(-13.8, 0, 1.0), PI * 0.5, Vector2(2.8, 2.5), "cloth_red", "cloth_red")
	b.wall_panel(Vector3(13.8, 0, 1.0), -PI * 0.5, Vector2(2.8, 2.5), "cloth_red", "cloth_red")
	for zz in [-4.8, 1.4]:
		b.jaali_window(Vector3(-13.8, 3.4, zz), PI * 0.5, Vector2(1.5, 1.9))
		b.jaali_window(Vector3(13.8, 3.4, zz), -PI * 0.5, Vector2(1.5, 1.9))
	for xx in [-7.5, 7.5]:
		b.wall_panel(Vector3(xx, 0, 4.8), 0, Vector2(2.6, 2.4))
		b.wall_panel(Vector3(xx, 0, -7.8), 0, Vector2(2.6, 2.4))
	b.sconce(Vector3(-5.0, 2.5, -7.8), 0)
	b.sconce(Vector3(5.0, 2.5, -7.8), 0)
	b.armor_stand(Vector3(-11.4, 0, -7.4), PI * 0.5)
	b.armor_stand(Vector3(11.4, 0, -7.4), -PI * 0.5)
	b.hanging_lamp(Vector3(-11.5, 3.0, -1.5))
	b.hanging_lamp(Vector3(11.5, 3.0, -1.5))
	b.prop(c + "flag-banner-long.glb", Vector3(-2.5, 5.4, -7.6), 0, 1.2)
	b.prop(c + "flag-banner-long.glb", Vector3(2.5, 5.4, -7.6), 0, 1.2)
	# throne
	b.box(Vector3(7.0, 0.35, -6.6), Vector3(2.2, 0.7, 1.4), "stone", 0, true)
	b.box(Vector3(7.0, 1.3, -7.15), Vector3(2.0, 2.0, 0.28), "wood_dark", 0, true)
	b.box(Vector3(7.0, 1.5, -6.95), Vector3(1.4, 1.8, 0.18), "cloth_red", 0, false)
	for sx in [-1.0, 1.0]:
		b.cylinder(Vector3(7.0 + sx * 0.92, 1.8, -7.0), 0.12, 1.1, "gold", 0, false)
	b.diya(Vector3(5.0, 0, -6.0), true)
	b.diya(Vector3(9.0, 0, -6.0), true)
	# fireplace
	b.box(Vector3(-13.0, 1.2, 1.5), Vector3(2.0, 2.4, 3.2), "stone", 0, true)
	b.box(Vector3(-12.6, 0.7, 1.5), Vector3(0.6, 1.4, 1.6), "black_stone", 0, false)
	b.fire(Vector3(-12.1, 0, 1.5), 0.75, true)
	b.prop(f + "rugRound.glb", Vector3(-9.8, 0.03, 1.5), 0, 2.4, Vector3.ZERO, false, false, true)
	b.prop(f + "lampRoundFloor.glb", Vector3(-12.4, 0, -7.8), 0, 1.8, Vector3.ZERO, false, true, true)

	# ---------------------------------------------------------- west wing
	# kitchen / dining
	b.prop(f + "table.glb", Vector3(-23.5, 0, 12.5), 0, 0.0, Vector3(4.0, 2.6, 3.0), true, true, true)
	for i in 6:
		b.prop(f + "stoolBar.glb", Vector3(-27.0 + i * 1.5, 0, 10.4), PI, 2.0, Vector3.ZERO, true, true, true)
	b.box(Vector3(-31.5, 1.0, 15.5), Vector3(2.4, 2.0, 1.0), "wood_dark", 0, true)
	b.box(Vector3(-31.5, 2.05, 15.5), Vector3(2.6, 0.12, 1.2), "stone", 0, false)
	for i in 4:
		b.cylinder(Vector3(-32.3 + i * 0.5, 2.3, 15.5), 0.16, 0.35, "rust", 0, false)
	b.box(Vector3(-31.4, 1.1, 9.6), Vector3(2.6, 2.2, 0.8), "wood_dark", 0, true)
	b.prop(f + "pottedPlant.glb", Vector3(-30.2, 0, 10.0), 0, 1.8, Vector3.ZERO, false, true, true)
	b.wall_panel(Vector3(-14.2, 0, 14.6), PI * 0.5, Vector2(2.6, 2.4), "cloth_saffron", "cloth_saffron")
	b.chandelier(Vector3(-23.5, 3.2, 12.5), true, 0.9)
	b.diya(Vector3(-16.5, 0, 14.5), false)
	for i in 5:
		var hx := -20.5 - i * 2.1
		b.tube_between(Vector3(hx, 3.2, 13.6), Vector3(hx, 2.4, 13.6), 0.012, "wood")
		b.sphere(Vector3(hx, 2.35, 13.6), 0.28, "paint_green", false)
		b.sphere(Vector3(hx + 0.18, 2.2, 13.6), 0.18, "paint_green", false)
	b.box(Vector3(-17.2, 0.45, 16.8), Vector3(0.8, 0.9, 0.7), "cloth", 0.2, true)
	b.box(Vector3(-18.2, 0.35, 16.4), Vector3(0.7, 0.7, 0.6), "cloth", -0.3, true)
	b.window_panel(Vector3(-32.8, 0, 12.8), PI * 0.5, Vector2(1.7, 2.5))
	b.window_panel(Vector3(-32.8, 0, 15.6), PI * 0.5, Vector2(1.2, 2.5))
	# library / archive
	for zz in [0.4, 2.2, 4.0, 5.8, 7.6]:
		b.prop(f + "bookcaseClosed.glb", Vector3(-31.8, 0, zz), PI * 0.5, 2.2, Vector3.ZERO, false, true, true)
	for xx in [-29.0, -26.0, -23.0, -20.0]:
		b.prop(f + "bookcaseOpen.glb", Vector3(xx, 0, 7.7), PI, 2.2, Vector3.ZERO, false, true, true)
	b.prop(f + "table.glb", Vector3(-25.0, 0, 3.4), 0, 0.0, Vector3(3.0, 2.6, 2.2), true, true, true)
	b.prop(f + "chair.glb", Vector3(-25.0, 0, 1.9), 0, 2.0, Vector3.ZERO, true, true, true)
	b.prop(f + "chair.glb", Vector3(-25.0, 0, 5.0), PI, 2.0, Vector3.ZERO, true, true, true)
	b.prop(f + "books.glb", Vector3(-24.4, 0.75, 3.5), 0.4, 2.0, Vector3.ZERO, false, false, true)
	b.prop(f + "bookcaseOpen.glb", Vector3(-32.0, 0, 3.0), PI * 0.5, 2.2, Vector3.ZERO, false, true, true)
	b.prop(f + "rugRound.glb", Vector3(-25.0, 0.03, 3.4), 0, 3.2, Vector3.ZERO, false, false, true)
	b.tube_between(Vector3(-31.2, 0.2, 0.7), Vector3(-31.2, 3.2, 0.9), 0.06, "wood_dark")
	b.tube_between(Vector3(-30.4, 0.2, 0.7), Vector3(-30.4, 3.2, 0.9), 0.06, "wood_dark")
	for i in 8:
		b.tube_between(Vector3(-31.2, 0.6 + i * 0.36, 0.78), Vector3(-30.4, 0.6 + i * 0.36, 0.78), 0.035, "wood")
	b.cylinder(Vector3(-20.8, 0.8, 6.6), 0.9, 0.9, "wood_dark", 0.0, true)
	b.sphere(Vector3(-20.8, 1.75, 6.6), 0.95, "gold", false)
	b.cylinder(Vector3(-20.8, 1.0, 6.6), 0.04, 0.6, "brass", 0.0, false)
	b.wall_panel(Vector3(-14.2, 0, 5.4), PI * 0.5, Vector2(2.4, 2.3), "cloth", "cloth")
	b.wall_panel(Vector3(-14.2, 0, 1.8), PI * 0.5, Vector2(2.4, 2.3), "cloth", "cloth")
	b.chandelier(Vector3(-23.5, 3.2, 3.5), true, 0.85)
	b.window_panel(Vector3(-32.8, 0, 3.8), PI * 0.5, Vector2(1.6, 2.4))
	b.diya(Vector3(-18.0, 0, 6.8), false)
	# nursery
	b.prop(f + "bedSingle.glb", Vector3(-29.0, 0, -6.8), 0, 2.1, Vector3.ZERO, true, true, true)
	b.prop(f + "cabinetBed.glb", Vector3(-31.5, 0, -4.0), PI * 0.5, 2.1, Vector3.ZERO, true, true, true)
	b.prop(f + "chair.glb", Vector3(-24.0, 0, -7.5), PI * 0.8, 1.8, Vector3.ZERO, true, true, true)
	b.prop(f + "rugRectangle.glb", Vector3(-25.5, 0.03, -5.0), 0, 2.0, Vector3.ZERO, false, false, true)
	b.box(Vector3(-20.5, 0.25, -3.0), Vector3(1.0, 0.5, 0.7), "wood", 0.2, true)
	b.box(Vector3(-20.0, 0.3, -2.2), Vector3(0.4, 0.6, 0.4), "cloth_red", 0.2, false)
	b.box(Vector3(-24.0, 0.03, -2.6), Vector3(1.7, 0.05, 1.1), "blood", 0.4, false)
	b.wall_panel(Vector3(-14.2, 0, -5.2), PI * 0.5, Vector2(2.2, 2.2), "cloth", "cloth")
	b.light(Vector3(-23.5, 2.6, -5.5), Color(0.45, 0.58, 0.85), 0.85, 7.0)
	b.candle_cluster(Vector3(-30.8, 0, -2.2), false)
	for sx in [-0.6, 0.6]:
		for sz in [-0.5, 0.5]:
			b.box(Vector3(-21.5 + sx, 0.55, -6.4 + sz), Vector3(0.08, 1.1, 0.08), "wood_dark", 0, false)
	b.box(Vector3(-21.5, 0.12, -6.4), Vector3(1.4, 0.2, 1.2), "wood_dark", 0, false)
	for i in 4:
		b.box(Vector3(-22.0 + i * 0.35, 0.7, -6.9), Vector3(0.05, 0.8, 0.05), "wood", 0, false)
	b.box(Vector3(-21.5, 0.35, -6.4), Vector3(1.1, 0.15, 0.9), "cloth", 0, false)
	# undercroft / old cremation chamber
	b.box(Vector3(-24.0, 0.02, -16.2), Vector3(9.5, 0.04, 6.5), "black_stone", 0, false)
	b.box(Vector3(-24.0, 0.05, -16.2), Vector3(8.6, 0.03, 5.6), "water", 0, false)
	for i in 4:
		b.cylinder(Vector3(-30.0 + i * 4.0, 1.4, -21.8), 0.35, 2.8, "black_stone", 0, true)
	b.box(Vector3(-24.0, 0.45, -18.0), Vector3(2.8, 0.9, 2.2), "stone", 0, true)
	for i in 5:
		b.box(Vector3(-25.2 + i * 0.6, 1.0, -18.0), Vector3(0.55, 0.18, 1.9), "wood_dark", 0.12 * i, false)
	b.prop(f + "bench.glb", Vector3(-31.2, 0, -19.2), PI * 0.5, 1.8, Vector3.ZERO, true, true, true)
	b.prop(f + "tableRound.glb", Vector3(-18.5, 0, -20.5), 0, 1.9, Vector3.ZERO, true, true, true)
	for i in 5:
		b.cylinder(Vector3(-20.5 + i * 1.1, 0.45, -21.8), 0.32, 0.9, "rust", 0, true)
	b.box(Vector3(-24.0, 3.0, -21.9), Vector3(7.0, 1.0, 0.3), "rust", 0, false)
	b.light(Vector3(-24.0, 2.8, -18.5), Color(0.95, 0.13, 0.05), 2.2, 12.0, false)
	b.candle_cluster(Vector3(-17.0, 0, -14.0), false)
	b.candle_cluster(Vector3(-30.5, 0, -15.5), false)
	for i in 4:
		var cx := -20.0 - i * 2.6
		b.tube_between(Vector3(cx, 3.3, -21.4), Vector3(cx, 1.2, -21.4), 0.018, "rust")
		for j in 3:
			b.sphere(Vector3(cx, 2.7 - j * 0.5, -21.4), 0.1, "rust", false)
	for i in 7:
		b.sphere(Vector3(-29.0 + i * 1.7, 0.18, -19.6), 0.22, "bone", false, 0.7)
		b.tube_between(Vector3(-29.0 + i * 1.7, 0.05, -20.2), Vector3(-29.3 + i * 1.7, 0.15, -19.0), 0.035, "bone")
	b.prop(c + "door.glb", Vector3(-14.2, 0, -17.0), PI * 0.5, 4.0)

	# ---------------------------------------------------------- east wing
	# mirror room / master bedroom
	b.prop(f + "bedDouble.glb", Vector3(29.5, 0, 13.5), -PI * 0.5, 2.2, Vector3.ZERO, true, true, true)
	b.prop(f + "rugRectangle.glb", Vector3(24.0, 0.03, 12.5), 0, 4.0, Vector3.ZERO, false, false, true)
	b.prop(f + "sideTable.glb", Vector3(27.0, 0, 15.5), 0, 1.9, Vector3.ZERO, true, true, true)
	b.prop(f + "cabinetBed.glb", Vector3(31.0, 0, 10.0), -PI * 0.5, 2.0, Vector3.ZERO, true, true, true)
	b.mirror_frame(Vector3(20.0, 0, 17.3), PI, Vector2(1.5, 2.7))
	b.mirror_frame(Vector3(24.0, 0, 17.3), PI, Vector2(1.5, 2.7))
	b.mirror_frame(Vector3(28.0, 0, 17.3), PI, Vector2(1.5, 2.7))
	b.prop(f + "chairCushion.glb", Vector3(20.5, 0, 11.0), PI * 0.4, 2.0, Vector3.ZERO, true, true, true)
	b.chandelier(Vector3(24.0, 3.2, 12.5), true, 0.9)
	b.prop(f + "sideTable.glb", Vector3(23.0, 0, 16.8), PI, 1.8, Vector3.ZERO, true, true, true)
	b.mirror_frame(Vector3(23.0, 0, 17.3), PI, Vector2(1.0, 1.6))
	b.prop(f + "stoolBar.glb", Vector3(23.0, 0, 15.4), 0, 1.8, Vector3.ZERO, true, true, true)
	b.candle_cluster(Vector3(26.5, 0, 16.9), true)
	b.candle_cluster(Vector3(21.5, 0, 16.9), false)
	b.portrait(Vector3(17.8, 0, 14.0), -PI * 0.5, 1.0)
	b.wall_panel(Vector3(17.8, 0, 10.5), -PI * 0.5, Vector2(2.2, 2.2), "cloth", "cloth")
	b.wall_panel(Vector3(17.8, 0, 16.2), -PI * 0.5, Vector2(2.2, 2.2), "cloth", "cloth")
	# schoolroom
	for i in 5:
		for j in 2:
			b.prop(f + "desk.glb", Vector3(18.0 + i * 2.4, 0, 1.0 + j * 2.3), 0, 2.35, Vector3.ZERO, true, true, true)
			b.prop(f + "chair.glb", Vector3(18.0 + i * 2.4, 0, 0.1 + j * 2.3), PI, 1.9, Vector3.ZERO, true, true, true)
	b.box(Vector3(23.5, 2.2, 7.82), Vector3(9.8, 2.3, 0.14), "wood_dark", 0, false)
	b.box(Vector3(23.5, 2.2, 7.72), Vector3(9.4, 2.0, 0.04), "chalkboard", 0, false)
	for i in 7:
		b.box(Vector3(20.0 + i * 1.05, 2.75 - (i % 3) * 0.18, 7.68), Vector3(0.55, 0.035, 0.02), "paint_white", 0, false)
	for i in 4:
		b.box(Vector3(20.5 + i * 1.8, 2.2, 7.68), Vector3(0.4, 0.025, 0.02), "paint_white", 0, false)
	b.prop(f + "books.glb", Vector3(30.0, 0.75, 5.8), 0, 1.8, Vector3.ZERO, false, false, true)
	b.prop(f + "desk.glb", Vector3(28.5, 0, 6.9), 0, 2.35, Vector3.ZERO, true, true, true)
	b.cylinder(Vector3(31.4, 0.8, 5.0), 0.8, 0.9, "wood_dark", 0.0, true)
	b.sphere(Vector3(31.4, 1.75, 5.0), 0.85, "paint_ochre", false)
	b.cylinder(Vector3(31.4, 1.0, 5.0), 0.04, 0.6, "brass", 0.0, false)
	b.prop(f + "bookcaseOpen.glb", Vector3(32.0, 0, 3.5), -PI * 0.5, 2.0, Vector3.ZERO, false, true, true)
	b.prop(f + "rugSquare.glb", Vector3(23.5, 0.03, 3.5), 0, 3.5, Vector3.ZERO, false, false, true)
	for xx in [16.4, 31.4]:
		b.sconce(Vector3(xx, 2.4, 7.7), PI)
	b.wall_panel(Vector3(16.0, 0, 5.0), PI * 0.5, Vector2(2.0, 2.1))
	b.wall_panel(Vector3(32.5, 0, 5.0), -PI * 0.5, Vector2(2.0, 2.1))
	b.light(Vector3(23.5, 3.9, 4.0), Color(1.0, 0.8, 0.6), 1.2, 9.0)
	b.window_panel(Vector3(32.8, 0, 4.0), -PI * 0.5, Vector2(1.4, 2.5))
	b.box(Vector3(31.2, 0.04, 7.1), Vector3(2.2, 0.08, 2.2), "black_stone", 0, false)
	for i in 4:
		b.box(Vector3(31.2, 0.12 + i * 0.16, 6.2 + i * 0.26), Vector3(2.2, 0.16, 0.4), "stone", 0, false)
	# temple room
	b.box(Vector3(24.0, 0.025, -5.5), Vector3(14.0, 0.05, 7.0), "cloth_red", 0, false)
	b.box(Vector3(17.1, 0.055, -5.5), Vector3(0.14, 0.02, 7.0), "brass", 0, false)
	b.box(Vector3(30.9, 0.055, -5.5), Vector3(0.14, 0.02, 7.0), "brass", 0, false)
	b.box(Vector3(24.0, 0.055, -8.95), Vector3(14.0, 0.02, 0.14), "brass", 0, false)
	b.box(Vector3(24.0, 0.055, -2.05), Vector3(14.0, 0.02, 0.14), "brass", 0, false)
	b.box(Vector3(24.0, 0.058, -5.5), Vector3(6.0, 0.02, 3.6), "paint_red", 0, false)
	for i in 3:
		var x := 20.0 + i * 4.0
		b.box(Vector3(x, 0.35, -8.6), Vector3(1.4, 0.7, 1.2), "black_stone", 0, true)
		b.box(Vector3(x, 0.74, -8.6), Vector3(1.55, 0.1, 1.35), "brass", 0, false)
		b.cylinder(Vector3(x, 1.15, -8.6), 0.34, 0.8, "stone", 0, false)
		b.sphere(Vector3(x, 1.75, -8.6), 0.34, "stone", false)
		b.cylinder(Vector3(x, 2.05, -8.6), 0.26, 0.12, "brass", 0, false)
		for sx in [-1.0, 1.0]:
			b.sphere(Vector3(x + sx * 0.12, 1.8, -8.28), 0.045, "emissive_red", false)
	# central Devi idol on a raised plinth
	b.box(Vector3(24.0, 0.65, -9.1), Vector3(2.6, 1.3, 1.5), "black_stone", 0, true)
	b.box(Vector3(24.0, 1.34, -9.1), Vector3(2.9, 0.12, 1.7), "brass", 0, false)
	b.kali_statue(Vector3(24.0, 1.3, -9.1), 0.52)
	b.box(Vector3(24.0, 2.4, -9.95), Vector3(4.6, 4.4, 0.12), "cloth_saffron", 0, false)
	b.box(Vector3(24.0, 4.55, -9.9), Vector3(5.0, 0.18, 0.2), "brass", 0, false)
	for sx in [-2.2, 2.2]:
		b.box(Vector3(24.0 + sx, 2.4, -9.85), Vector3(0.16, 4.2, 0.16), "brass", 0, false)
	b.portrait(Vector3(17.8, 0, -5.5), -PI * 0.5, 1.4)
	b.portrait(Vector3(30.2, 0, -5.5), PI * 0.5, 1.4)
	for zz in [-3.0, -7.5]:
		b.sconce(Vector3(17.8, 2.2, zz), -PI * 0.5)
		b.sconce(Vector3(30.2, 2.2, zz), PI * 0.5)
	b.wall_panel(Vector3(17.8, 0, -6.8), -PI * 0.5, Vector2(2.0, 2.1), "cloth_saffron", "cloth_saffron")
	b.wall_panel(Vector3(30.2, 0, -6.8), PI * 0.5, Vector2(2.0, 2.1), "cloth_saffron", "cloth_saffron")
	for i in 4:
		b.cylinder(Vector3(18.5 + i * 3.6, 3.9, -1.6), 0.035, 0.9, "brass", 0, false)
		b.sphere(Vector3(18.5 + i * 3.6, 3.4, -1.6), 0.22, "brass", false)
	b.hanging_lamp(Vector3(19.0, 3.2, -6.4))
	b.hanging_lamp(Vector3(29.0, 3.2, -6.4))
	b.chandelier(Vector3(24.0, 3.3, -4.7), true, 0.8)
	b.candle_cluster(Vector3(20.0, 0, -11.0), false)
	b.candle_cluster(Vector3(28.0, 0, -11.0), false)
	b.light(Vector3(24.0, 3.4, -8.2), Color(0.95, 0.22, 0.09), 1.2, 8.0, true)
	b.light(Vector3(24.0, 3.2, -3.0), Color(1.0, 0.72, 0.48), 1.5, 12.0)
	# conservatory
	b.box(Vector3(23.5, 0.02, -16.0), Vector3(16.0, 0.04, 10.0), "moss", 0, false)
	b.water_pool(Vector3(18.0, 0.03, -15.0), 3.0, 2.2)
	b.tree(Vector3(29.0, 0, -15.0), 5.2, 0.85, "dead")
	b.tree(Vector3(21.0, 0, -20.0), 4.8, 0.75, "dead")
	b.tree(Vector3(30.5, 0, -17.5), 4.2, 0.65, "dead")
	b.prop(f + "pottedPlant.glb", Vector3(17.0, 0, -12.2), 0, 2.6, Vector3.ZERO, false, true, true)
	b.prop(f + "pottedPlant.glb", Vector3(30.5, 0, -12.0), 0, 2.8, Vector3.ZERO, false, true, true)
	b.prop(f + "pottedPlant.glb", Vector3(17.0, 0, -20.8), 0, 2.4, Vector3.ZERO, false, true, true)
	b.prop(f + "pottedPlant.glb", Vector3(30.5, 0, -20.6), 0, 2.4, Vector3.ZERO, false, true, true)
	# baba camp
	b.box(Vector3(29.0, 0.9, -20.0), Vector3(3.4, 0.15, 3.0), "cloth", 0.3, false)
	for i in 3:
		b.cylinder(Vector3(27.6 + i * 1.4, 1.4, -21.2), 0.06, 2.8, "wood", 0, false)
	b.box(Vector3(26.5, 0.2, -18.4), Vector3(1.4, 0.4, 1.4), "stone", 0, true)
	b.cylinder(Vector3(26.5, 0.65, -18.4), 0.18, 0.5, "brass", 0, false)
	b.sphere(Vector3(26.5, 0.95, -18.4), 0.16, "fire", false)
	b.candle_cluster(Vector3(30.2, 0, -18.8), false)
	for i in 3:
		for j in 2:
			b.box(Vector3(20.5 + i * 3.4, 6.02, -18.0 + j * 4.0), Vector3(3.1, 0.05, 3.6), "window", 0, false)
			b.box(Vector3(20.5 + i * 3.4, 6.08, -18.0 + j * 4.0), Vector3(0.1, 0.08, 3.6), "metal", 0, false)
	b.light(Vector3(24.0, 4.4, -16.0), Color(0.55, 0.68, 0.82), 1.1, 10.0, true)
	b.box(Vector3(24.0, 0.03, -16.0), Vector3(3.2, 0.04, 2.4), "blood", 0.3, false)
	for i in 5:
		var vx := 18.0 + i * 3.0
		b.tube_between(Vector3(vx, 6.0, -12.0), Vector3(vx, 3.2, -12.0), 0.015, "paint_green")
		for j in 4:
			b.sphere(Vector3(vx + sin(i + j) * 0.25, 5.4 - j * 0.5, -12.0 + cos(i + j) * 0.2), 0.22, "paint_green", false)
	for i in 6:
		var a := TAU * float(i) / 6.0
		b.sphere(Vector3(24.0 + cos(a) * 5.5, 0.3, -16.0 + sin(a) * 3.7), 0.55, "paint_green", false, 0.5)
		b.cylinder(Vector3(24.0 + cos(a) * 5.5, 0.15, -16.0 + sin(a) * 3.7), 0.08, 0.3, "wood", 0.0, false)

	# -------------------------------------------------------- north gallery
	b.prop(f + "rugRectangle.glb", Vector3(0, 0.03, -11.0), 0, 3.6, Vector3.ZERO, false, false, true)
	for i in 3:
		b.portrait(Vector3(-9.0 + i * 9.0, 0, -13.75), 0, 1.0)
	for xx in [-9.0, -3.0, 3.0, 9.0]:
		b.sconce(Vector3(xx, 2.2, -13.75), 0)
	b.wall_panel(Vector3(-11.8, 0, -11.0), PI * 0.5, Vector2(2.2, 2.1))
	b.wall_panel(Vector3(11.8, 0, -11.0), -PI * 0.5, Vector2(2.2, 2.1))
	b.prop(f + "sideTable.glb", Vector3(-11.0, 0, -12.0), 0, 1.8, Vector3.ZERO, true, true, true)
	b.prop(f + "bench.glb", Vector3(10.5, 0, -12.0), PI * 0.5, 1.8, Vector3.ZERO, true, true, true)
	b.candle_cluster(Vector3(-11.0, 0, -12.0), false)
	b.light(Vector3(0, 3.3, -11.0), Color(1.0, 0.75, 0.52), 1.0, 7.0, true)
	b.prop(c + "flag-banner-long.glb", Vector3(-8.0, 4.0, -8.3), 0, 1.0)
	b.prop(c + "flag-banner-long.glb", Vector3(8.0, 4.0, -8.3), 0, 1.0)

	# ------------------------------------------------------------- shrine
	b.box(Vector3(0, 0.03, -18.5), Vector3(16.0, 0.05, 7.0), "blood", 0, false)
	b.box(Vector3(-7.9, 0.055, -18.5), Vector3(0.14, 0.02, 7.0), "brass", 0, false)
	b.box(Vector3(7.9, 0.055, -18.5), Vector3(0.14, 0.02, 7.0), "brass", 0, false)
	b.box(Vector3(0, 0.055, -21.9), Vector3(16.0, 0.02, 0.14), "brass", 0, false)
	b.box(Vector3(0, 0.055, -15.1), Vector3(16.0, 0.02, 0.14), "brass", 0, false)
	b.box(Vector3(0, 0.06, -18.5), Vector3(4.2, 0.02, 2.2), "paint_red", 0, false)
	b.kali_statue(Vector3(0, 0, -21.9), 0.95)
	for i in 4:
		b.cylinder(Vector3(-6.5 + (i % 2) * 13.0, 0.5, -16.0 if i < 2 else -21.5), 0.35, 1.0, "black_stone", 0, true)
		b.box(Vector3(-6.5 + (i % 2) * 13.0, 1.05, -16.0 if i < 2 else -21.5), Vector3(0.9, 0.12, 0.9), "gold", 0, false)
	for i in 6:
		var a := TAU * float(i) / 6.0
		b.cylinder(Vector3(cos(a) * 4.6, 2.2, -18.5 + sin(a) * 3.2), 0.04, 2.0, "rust", 0, false)
		b.candle_cluster(Vector3(cos(a) * 4.0, 0, -18.5 + sin(a) * 2.8), false)
	b.light(Vector3(0, 3.6, -18.8), Color(0.95, 0.1, 0.04), 2.6, 13.0, true)
	b.prop(c + "flag-banner-long.glb", Vector3(-7.0, 4.2, -14.3), 0, 1.1)
	b.prop(c + "flag-banner-long.glb", Vector3(7.0, 4.2, -14.3), 0, 1.1)
	for zz in [-16.0, -19.0, -22.0]:
		b.sconce(Vector3(-9.7, 2.1, zz), PI * 0.5)
		b.sconce(Vector3(9.7, 2.1, zz), -PI * 0.5)
	for xx in [-4.0, 4.0]:
		b.wall_panel(Vector3(xx, 0, -22.8), 0, Vector2(2.0, 2.2), "black_stone", "black_stone")

	# extra ambient lanterns / decals
	for p in [
		Vector3(-18.0, 0, 6.8), Vector3(-18.0, 0, 14.5), Vector3(18.0, 0, 14.5),
		Vector3(18.0, 0, -6.0), Vector3(-18.0, 0, -16.0), Vector3(18.0, 0, -18.0),
		Vector3(0, 0, -11.0), Vector3(0, 0, 20.0),
	]:
		b.candle_cluster(p, false)
	b.box(Vector3(-8.0, 0.03, 4.0), Vector3(3.0, 0.04, 2.0), "blood", 0.3, false)
	b.box(Vector3(9.0, 0.03, -3.0), Vector3(2.4, 0.04, 3.0), "blood", -0.4, false)
	b.box(Vector3(23.0, 0.03, 9.0), Vector3(1.8, 0.04, 2.4), "blood", 0.2, false)

static func _finale(b: EnvBuilder) -> void:
	b.make_terrain(140.0, 140, 1.6, "mud", true, [[Vector3(0, 0, -8), 44.0, 12.0]])
	b.player_spawn = gp(b, 0, 28, 0.2)
	b.banyan(gp(b, 0, -22), 1.5)
	b.anchor("banyan", gp(b, 0, -14.0))
	b.anchor("anchor1", gp(b, -10.0, -12.0))
	b.anchor("anchor2", gp(b, 10.0, -12.0))
	b.anchor("anchor3", gp(b, 0.0, -30.0))
	b.anchor("shadow1", gp(b, 14.0, 6.0))
	b.anchor("shadow2", gp(b, -14.0, 4.0))
	b.anchor("ruin1", gp(b, -18.0, -20.0))
	b.anchor("ruin2", gp(b, 18.0, -24.0))
	b.anchor("exit", gp(b, 0, 30.0))
	# blood pool under banyan
	b.box(Vector3(0, 0.05, -18), Vector3(26, 0.08, 20), "blood", 0, false)
	# ancient ruins ring
	for i in 16:
		var a := TAU * float(i) / 16.0
		var r := 26.0
		b.ruin_column(gp(b, cos(a) * r, -10 + sin(a) * r), b.rng.randf_range(3.5, 8.0))
	for i in 4:
		var a := PI * 0.5 * float(i)
		b.arch(gp(b, cos(a) * 30.0, -10 + sin(a) * 30.0), -a, 7.0, 6.0, "stone")
	# altar
	b.box(gp(b, 0, -6.0) + Vector3(0, 0.5, 0), Vector3(4.0, 1.0, 2.0), "stone", 0, true)
	b.anchor("altar", gp(b, 0, -6.0))
	b.fire(gp(b, -12.0, 2.0), 1.3)
	b.fire(gp(b, 12.0, 2.0), 1.3)
	b.diya(gp(b, -6.0, -12.0), true)
	b.diya(gp(b, 6.0, -12.0), true)
	for i in 20:
		var a := b.rng.randf() * TAU
		var r := b.rng.randf_range(30.0, 62.0)
		b.tree(gp(b, cos(a) * r, sin(a) * r), b.rng.randf_range(5.0, 10.0), 0.9, "dead" if i % 2 == 0 else "leafy")
	for i in 14:
		var a := b.rng.randf() * TAU
		var r := b.rng.randf_range(16.0, 50.0)
		b.rock(gp(b, cos(a) * r, sin(a) * r), b.rng.randf_range(0.5, 2.0))
	b.banner(gp(b, -14.0, -6.0), 0.0, "cloth_red")
	b.banner(gp(b, 14.0, -6.0), 0.0, "cloth_red")
	for i in 6:
		var a := TAU * float(i) / 6.0
		b.cylinder(gp(b, cos(a) * 8.0, -18 + sin(a) * 8.0) + Vector3(0, 0.9, 0), 0.14, 1.8, "bone", 0, true)
		b.sphere(gp(b, cos(a) * 8.0, -18 + sin(a) * 8.0) + Vector3(0, 1.9, 0), 0.34, "bone", false, 0.85)
	b.box(gp(b, 0.0, 8.0) + Vector3(0, 0.02, 0), Vector3(5.0, 0.04, 4.0), "blood", 0.1, false)
	for i in 10:
		b.diya(gp(b, -14.0 + i * 3.1, -2.0), true)
