// FireSim 2.0 obstacle, shield, and burn-halo stamp shader.
// Writes raw un-premultiplied RGBA into _obs_vp using discard on transparent sprite texels:
//   R = active shield mask (1.0 on shield bow-shock rim, 0.35 inside shield bubble, 0.0 unshielded)
//   G = mutant burn intensity (0..1, slightly dilated on halo pass so flames lick off silhouettes)
//   B = dominant burning tank slot ((slot + 0.5) / 4.0)
//   A = exact creature silhouette (1.0 mutant sprite, 0.85 pig, 0.0 halo/shield-only)
shader_type canvas_item;
render_mode unshaded, blend_disabled;

void fragment() {
	vec4 tex = texture(TEXTURE, UV);
	if (tex.a < 0.12) {
		discard;
	}
	COLOR = COLOR;
}
