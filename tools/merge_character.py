import bpy, sys, os

args = sys.argv[sys.argv.index("--") + 1:]
base_path, outfit_path, hair_path, out_path = args[:4]
outfit_colors = {
    "Body": (0.05, 0.13, 0.22, 1.0),   # deep indigo kurta
    "Arms": (0.05, 0.13, 0.22, 1.0),
    "Legs": (0.78, 0.73, 0.62, 1.0),   # off-white dhoti
    "Feet": (0.12, 0.07, 0.04, 1.0),   # leather sandals
}
if len(args) > 4:
    outfit_colors["Body"] = tuple(float(x) for x in args[4].split(",")) + (1.0,)
    outfit_colors["Arms"] = outfit_colors["Body"]
if len(args) > 5:
    outfit_colors["Legs"] = tuple(float(x) for x in args[5].split(",")) + (1.0,)
hair_color = (0.015, 0.012, 0.01, 1.0)
if len(args) > 6:
    hair_color = tuple(float(x) for x in args[6].split(",")) + (1.0,)

bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=base_path)
base_arm = next(o for o in bpy.data.objects if o.type == "ARMATURE")
base_arm.name = "Armature"

# remove the dummy sphere that ships inside these GLBs
for o in list(bpy.data.objects):
    if o.type == "MESH" and o.name.startswith("Icosphere"):
        bpy.data.objects.remove(o, do_unlink=True)


def merge(path):
    before = set(bpy.data.objects)
    bpy.ops.import_scene.gltf(filepath=path)
    new = [o for o in bpy.data.objects if o not in before]
    src_arms = [o for o in new if o.type == "ARMATURE"]
    meshes = [o for o in new if o.type == "MESH" and not o.name.startswith("Icosphere")]
    for m in meshes:
        mw = m.matrix_world.copy()
        m.parent = base_arm
        m.parent_type = "OBJECT"
        m.matrix_world = mw
        for mod in list(m.modifiers):
            if mod.type == "ARMATURE":
                m.modifiers.remove(mod)
        mod = m.modifiers.new("Armature", "ARMATURE")
        mod.object = base_arm
    for o in [x for x in new if x.type == "EMPTY"]:
        bpy.data.objects.remove(o, do_unlink=True)
    for a in src_arms:
        if a.name in bpy.data.objects:
            bpy.data.objects.remove(a, do_unlink=True)
    return meshes


outfit_meshes = merge(outfit_path)
hair_meshes = []
for hp in hair_path.split(","):
    if os.path.exists(hp):
        hair_meshes += merge(hp)

for o in list(bpy.data.objects):
    if o.type == "MESH" and o.name.startswith("Icosphere"):
        bpy.data.objects.remove(o, do_unlink=True)

# remove the base character's painted-on hair so the separate hair mesh does not z-fight
import bmesh
for o in bpy.data.objects:
    if o.type != "MESH" or o.name != "SuperHero_Male":
        continue
    idx = None
    for i, slot in enumerate(o.material_slots):
        if slot.material and "Hair" in slot.material.name:
            idx = i
    if idx is None:
        continue
    bm = bmesh.new()
    bm.from_mesh(o.data)
    faces = [f for f in bm.faces if f.material_index == idx]
    bmesh.ops.delete(bm, geom=faces, context="FACES")
    bm.to_mesh(o.data)
    bm.free()
    o.data.update()

# solid clothing materials, keeping skin/face textures
for m in outfit_meshes:
    key = "Body"
    for k in outfit_colors:
        if k in m.name:
            key = k
            break
    mat = bpy.data.materials.new("MI_" + key + "_cloth")
    mat.use_nodes = True
    bsdf = mat.node_tree.nodes.get("Principled BSDF")
    bsdf.inputs["Base Color"].default_value = outfit_colors[key]
    bsdf.inputs["Roughness"].default_value = 0.88
    bsdf.inputs["Metallic"].default_value = 0.0
    m.data.materials.clear()
    m.data.materials.append(mat)

for m in hair_meshes:
    for slot in m.material_slots:
        if slot.material:
            bsdf = slot.material.node_tree.nodes.get("Principled BSDF")
            if bsdf:
                bsdf.inputs["Base Color"].default_value = hair_color
                bsdf.inputs["Roughness"].default_value = 0.75


# keep only head, neck and hands from the base; the outfit covers the body
allowed = {"Head", "neck_01", "hand_l", "hand_r", "lowerarm_l", "lowerarm_r"}
for o in bpy.data.objects:
    if o.type != "MESH":
        continue
    is_base = any(slot.material and slot.material.name.startswith("MI_Superhero") for slot in o.material_slots)
    if not is_base:
        continue
    gi = {g.index for g in o.vertex_groups if g.name in allowed}
    keep_v = set()
    for v in o.data.vertices:
        for g in v.groups:
            if g.group in gi and g.weight > 0.15:
                keep_v.add(v.index)
                break
    bm = bmesh.new()
    bm.from_mesh(o.data)
    before = len(bm.faces)
    dead = [f for f in bm.faces if not all(v.index in keep_v for v in f.verts)]
    bmesh.ops.delete(bm, geom=dead, context="FACES")
    bm.to_mesh(o.data)
    bm.free()
    o.data.update()
    print("BASE_TRIM", o.name, before, "->", len(o.data.polygons))

# strip animation data; animations are supplied by the shared UAL library at runtime
for a in list(bpy.data.actions):
    bpy.data.actions.remove(a)

bpy.ops.export_scene.gltf(
    filepath=out_path,
    export_format="GLB",
    export_apply=False,
    export_animations=False,
    export_skins=True,
    export_yup=True,
)
print("EXPORTED", out_path, "meshes", [o.name for o in bpy.data.objects if o.type == "MESH"])
