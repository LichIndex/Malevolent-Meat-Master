// LIVE ULTRA: multi-material ground scorch & residue, kept frame to frame.
// R = dark char (fades slowly over ~45 s), G = active thermal/slag/fallout glow,
// B = dominant tank slot ((slot + 0.5) / 4.0), A = sticky slick / tar / fallout puddle wetness.
shader_type canvas_item;
render_mode unshaded, blend_disabled;

uniform sampler2D scr : hint_screen_texture, filter_nearest, repeat_disable;
uniform sampler2D dye_tex : filter_nearest, repeat_disable;
uniform sampler2D mask_tex : filter_nearest, repeat_disable;
uniform sampler2D tint_tex : filter_nearest, repeat_disable;
uniform vec2 grid = vec2(640.0, 360.0);
uniform float dt = 0.0166667;
uniform float reset = 0.0;
uniform float feed = 1.0;
uniform int active_slot = 0;
uniform vec4 regime4 = vec4(0.0);
uniform float char_fade = 0.025;
uniform float coal_fade = 0.52;
uniform float char_rate = 2.4;

float pick4s(vec4 v, int i) {
	return i == 0 ? v.x : (i == 1 ? v.y : (i == 2 ? v.z : v.w));
}

void fragment() {
	ivec2 ci = ivec2(floor(UV * grid));
	vec4 p = reset > 0.5 ? vec4(0.0) : texelFetch(scr, ci, 0);
	vec4 d = texelFetch(dye_tex, ci, 0);
	vec4 mk = texelFetch(mask_tex, ci, 0);
	vec4 tw = texelFetch(tint_tex, ci, 0);

	int slot = int(clamp(floor(p.b * 4.0), 0.0, 3.0));
	float ws = tw.x + tw.y + tw.z + tw.w;
	int cur_slot = active_slot;
	if (ws > 0.05) {
		cur_slot = tw.x >= max(tw.y, max(tw.z, tw.w)) ? 0 : (tw.y >= max(tw.z, tw.w) ? 1 : (tw.z >= tw.w ? 2 : 3));
	} else if (mk.b > 0.05 || mk.g > 0.05) {
		cur_slot = int(clamp(floor(mk.a * 4.0), 0.0, 3.0));
	}
	int reg = int(pick4s(regime4, cur_slot) + 0.5);

	float puddle = clamp(d.a, 0.0, 1.0);
	float hot = feed * max(puddle * smoothstep(0.10, 0.52, d.r + (reg == 5 ? 0.35 : 0.0)), mk.b * 0.82);

	// Update stored fuel slot whenever fresh burning liquid/pool lands stronger than decaying glow
	float slot_b = p.b;
	if (reset > 0.5) {
		slot_b = (float(active_slot) + 0.5) / 4.0;
	} else if (hot > p.g * 0.55 && hot > 0.04) {
		slot_b = (float(cur_slot) + 0.5) / 4.0;
		slot = cur_slot;
	}
	int p_reg = int(pick4s(regime4, slot) + 0.5);

	// Hooch (4) and Ion (3) leave light flash-ash; Lard (0), Napalm (1), Thermite (2) char deeply
	float c_mult = (reg == 4) ? 0.32 : (reg == 3 ? 0.55 : 1.0);
	float ch = clamp(p.r * exp(-char_fade * dt) + hot * char_rate * c_mult * dt, 0.0, 1.0);

	// Rad fallout (5), Napalm tar (1), and Thermite slag (2) glow longer than alcohol flash (4)
	float g_fade = (p_reg == 5 || p_reg == 1) ? 0.24 : (p_reg == 2 ? 0.36 : (p_reg == 4 ? 1.4 : coal_fade));
	float co = clamp(max(p.g * exp(-g_fade * dt), hot), 0.0, 1.0);

	// Sticky ground slick/tar/fallout puddle (A)
	float w_add = (reg == 0 || reg == 1 || reg == 5 || reg == 6) ? puddle * 0.95 : 0.0;
	float w_fade = (p_reg == 1 || p_reg == 5) ? 0.08 : 0.16;
	float wet = clamp(max(p.a * exp(-w_fade * dt), feed * w_add), 0.0, 1.0);

	COLOR = vec4(ch, co, slot_b, wet);
}
