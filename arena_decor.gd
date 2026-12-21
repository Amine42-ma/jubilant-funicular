extends RefCounted
## Stadium scenery outside the play area: floodlight towers, neon rails, halo rings, light beams.

static func _mat(c: Color, energy: float, additive := false) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = c * Color(energy, energy, energy, 1.0)
	if additive:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return m

static func _add(root: Node, mesh: PrimitiveMesh, pos: Vector3, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mesh.material = mat
	mi.mesh = mesh
	mi.position = pos
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(mi)
	return mi

static func _box(size: Vector3) -> BoxMesh:
	var b := BoxMesh.new()
	b.size = size
	return b

static func build(root: Node) -> void:
	for side in [-1.0, 1.0]:
		var tc: Color = G.TEAM_COLORS[0 if side > 0.0 else 1]
		var neon := _mat(tc, 1.8)
		_add(root, _box(Vector3(G.HW * 2.0, 0.35, 0.35)), Vector3(0, G.CEIL, side * G.HL), neon)
		_add(root, _box(Vector3(0.35, 0.35, G.HL)), Vector3(-G.HW, G.CEIL, side * G.HL * 0.5), neon)
		_add(root, _box(Vector3(0.35, 0.35, G.HL)), Vector3(G.HW, G.CEIL, side * G.HL * 0.5), neon)
		for sx in [-1.0, 1.0]:
			var p := Vector3(sx * (G.HW + 16.0), 0.0, side * (G.HL + 14.0))
			_add(root, _box(Vector3(1.6, 40.0, 1.6)), p + Vector3(0, 20, 0), _mat(Color(0.08, 0.1, 0.16), 1.0))
			_add(root, _box(Vector3(9.0, 4.0, 1.0)), p + Vector3(0, 41, 0), _mat(Color(0.9, 0.95, 1.0), 2.5))
			var cone := CylinderMesh.new()
			cone.top_radius = 1.5
			cone.bottom_radius = 9.0
			cone.height = 42.0
			cone.cap_top = false
			cone.cap_bottom = false
			var beam := _add(root, cone, p + Vector3(-sx * 9.0, 22, -side * 9.0), _mat(Color(tc.r, tc.g, tc.b, 0.05), 1.0, true))
			beam.rotation = Vector3(-side * 0.38, 0, sx * 0.38)
	for i in 3:
		var ring := TorusMesh.new()
		ring.inner_radius = 17.0 + i * 9.0
		ring.outer_radius = ring.inner_radius + 0.5
		ring.rings = 96
		_add(root, ring, Vector3(0, 36.0 + i * 4.0, 0), _mat(G.TEAM_COLORS[i % 2], 1.6))
