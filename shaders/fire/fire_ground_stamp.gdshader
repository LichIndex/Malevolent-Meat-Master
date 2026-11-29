// FireSim 2.0 Ground Stamp shader (stamps hazards, blasts, footprints, and footstep wakes into _ground_vp).
// MODULATE encodes:
//   R = char delta (negative = footstep wake parting wetness!)
//   G = thermal / hazard glow intensity
//   B = slot_enc (0..0.99 cosmetic, 1.0..1.99 gameplay hazard zone)
//   A = wetness delta (or alpha falloff)
shader_type canvas_item;
render_mode unshaded, blend_disabled;

uniform sampler2D scr : hint_screen_texture, filter_nearest, repeat_disable;
uniform vec2 grid = vec2(640.0, 360.0);

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p);
	if (r > 1.0) {
		discard;
	}
	ivec2 ci = clamp(ivec2(floor(SCREEN_UV * grid)), ivec2(0), ivec2(grid) - ivec2(1));
	vec4 cur = texelFetch(scr, ci, 0);
	float falloff = 1.0 - smoothstep(0.55, 1.0, r);

	if (COLOR.r < -0.01) {
		// Mutant footstep wake: parts viscous pool wetness underfoot and kicks rim glow
		float ring = smoothstep(0.25, 0.75, r) * (1.0 - smoothstep(0.75, 1.0, r));
		cur.a = max(0.0, cur.a * (1.0 - 0.65 * (1.0 - r)));
		cur.g = min(1.2, cur.g + ring * 0.28);
		COLOR = cur;
	} else {
		bool is_haz = COLOR.b >= 1.0;
		float shape = is_haz ? (1.0 - smoothstep(0.84, 1.0, r)) : falloff;
		cur.r = clamp(cur.r + COLOR.r * shape, 0.0, 1.0);
		cur.g = clamp(max(cur.g, COLOR.g * shape), 0.0, 1.2);
		cur.a = clamp(max(cur.a, COLOR.a * shape), 0.0, 1.2);
		if (shape > 0.25 && (is_haz || COLOR.g * shape >= cur.g * 0.65)) {
			cur.b = COLOR.b;
		}
		COLOR = cur;
	}
}
