// FireSim 2.0 unified 3:1 perspective Road-Plane Ground Simulation (_scorch_vp / _ground_vp):
//   R = Dark asphalt char / flash-ash (0..1, slow 40s fade)
//   G = Active thermal / slag / fallout intensity (0..1.2)
//   B = Encoded slot & hazard flag:
//       0.0..0.99 = cosmetic puddle/scorch ((slot + 0.5) / 4.0)
//       1.0..1.99 = active gameplay-damaging hazard zone (1.0 + (slot + 0.5) / 4.0) -> crisp 1-cell pulsed rim!
//   A = Viscous pool depth / wetness (0..1.2, creeps with 3:1 horizontal road foreshortening & parts on footsteps)
shader_type canvas_item;
render_mode unshaded, blend_disabled;

uniform sampler2D scr : hint_screen_texture, filter_nearest, repeat_disable;
uniform sampler2D dye_tex : filter_nearest, repeat_disable;
uniform sampler2D mask_tex : filter_nearest, repeat_disable;
uniform sampler2D tint_tex : filter_nearest, repeat_disable;
uniform vec2 grid = vec2(640.0, 360.0);
uniform float cell_px = 2.0;
uniform float dt = 0.0166667;
uniform float t = 0.0;
uniform float reset = 0.0;
uniform float feed = 1.0;
uniform int active_slot = 0;
uniform vec4 regime4 = vec4(0.0);
uniform vec4 fall4 = vec4(30.0);
uniform vec4 cohesion4 = vec4(0.0);
uniform vec4 linger4 = vec4(2.0);
uniform float char_fade = 0.025;
uniform float coal_fade = 0.48;
uniform float char_rate = 2.2;
uniform vec4 haz_pos[8];
uniform vec4 haz_dat[8];

float pick4s(vec4 v, int i) {
	return i == 0 ? v.x : (i == 1 ? v.y : (i == 2 ? v.z : v.w));
}

float g_hash(vec2 p) {
	p = fract(p * vec2(127.1, 311.7));
	p += dot(p, p + 34.23);
	return fract(p.x * p.y);
}

float g_noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(mix(g_hash(i), g_hash(i + vec2(1.0, 0.0)), u.x),
			   mix(g_hash(i + vec2(0.0, 1.0)), g_hash(i + vec2(1.0, 1.0)), u.x), u.y);
}

ivec2 gclamp(ivec2 c) {
	return clamp(c, ivec2(0), ivec2(grid) - ivec2(1));
}

void fragment() {
	vec2 cell = UV * grid;
	ivec2 ci = ivec2(floor(cell));
	vec4 p = reset > 0.5 ? vec4(0.0) : texelFetch(scr, ci, 0);
	vec4 d = texelFetch(dye_tex, ci, 0);
	vec4 obs = texelFetch(mask_tex, ci, 0);
	vec4 tw = texelFetch(tint_tex, ci, 0);

	float raw_b = fract(p.b);
	bool was_haz = p.b >= 1.0;
	int slot = int(clamp(floor(raw_b * 4.0), 0.0, 3.0));

	float ws = tw.x + tw.y + tw.z + tw.w;
	int cur_slot = active_slot;
	if (ws > 0.04) {
		cur_slot = tw.x >= max(tw.y, max(tw.z, tw.w)) ? 0 : (tw.y >= max(tw.z, tw.w) ? 1 : (tw.z >= tw.w ? 2 : 3));
	} else if (obs.g > 0.05) {
		cur_slot = int(clamp(floor(obs.b * 4.0), 0.0, 3.0));
	}
	int reg = int(pick4s(regime4, cur_slot) + 0.5);

	// 3:1 Perspective Viscous Pool Creep (spreads 3 cells horizontally per 1 cell vertically on the road plane!)
	float coh = pick4s(cohesion4, slot);
	float wet = p.a;
	if (coh > 0.30 && reset < 0.5) {
		float nb = 0.32 * (texelFetch(scr, gclamp(ci + ivec2(2, 0)), 0).a + texelFetch(scr, gclamp(ci - ivec2(2, 0)), 0).a)
				 + 0.18 * (texelFetch(scr, gclamp(ci + ivec2(0, 1)), 0).a + texelFetch(scr, gclamp(ci - ivec2(0, 1)), 0).a);
		if (nb > 0.16 || wet > 0.04) {
			wet = mix(wet, max(wet * 0.94, nb), coh * 1.8 * dt);
		}
	}

	// 2D Foreshortened Ballistic Rain-Out from airborne droplets (d.b = M) onto the road plane
	// Evaluated with 3:1 X:Y noise coordinates so every rained puddle lies flat in arena perspective!
	vec2 persp_uv = vec2(cell.x * 0.055, cell.y * 0.165);
	float road_top = (252.0 + 16.0 * g_noise(vec2(cell.x * 0.03, 1.7))) / cell_px;
	float deposit = 0.0;
	if (cell.y > road_top && obs.a < 0.45 && d.b > 0.025) {
		float patch = smoothstep(0.28, 0.85, g_noise(persp_uv + vec2(t * 0.25, 5.1)));
		float fall_k = clamp(pick4s(fall4, cur_slot) / 90.0, 0.0, 2.0);
		deposit = d.b * fall_k * patch * dt * 2.8 * feed;
	}

	float lng = max(0.35, pick4s(linger4, slot));
	float w_fade = ((reg == 1 || reg == 5) ? 0.07 : 0.15) / max(0.6, lng * 0.5);
	float w_add = (reg == 0 || reg == 1 || reg == 5 || reg == 6) ? deposit * 1.15 : deposit * 0.35;
	wet = clamp(wet * exp(-w_fade * dt) + w_add, 0.0, 1.2);

	float hot_air = (cell.y > road_top) ? smoothstep(0.22, 0.72, d.r) * deposit * 2.4 : 0.0;
	float hot = clamp(max(hot_air, wet * (reg == 5 ? 0.58 : (reg == 2 ? 0.75 : 0.35)) * smoothstep(0.08, 0.45, d.r + (reg == 5 ? 0.4 : 0.0))), 0.0, 1.15);

	float slot_enc = (float(slot) + 0.5) / 4.0;
	if (reset > 0.5) {
		slot_enc = (float(active_slot) + 0.5) / 4.0;
		was_haz = false;
	} else if (hot > p.g * 0.55 && (hot > 0.05 || deposit > 0.02)) {
		slot = cur_slot;
		slot_enc = (float(slot) + 0.5) / 4.0;
	}
	// Hazard rim flag clears automatically each frame unless refreshed by _ground_stamp's active hazard pass!
	if (was_haz && p.g < 0.08) {
		was_haz = false;
	}

	int p_reg = int(pick4s(regime4, slot) + 0.5);
	float c_mult = (reg == 4) ? 0.30 : (reg == 3 ? 0.52 : 1.0);
	float ch = clamp(p.r * exp(-char_fade * dt) + (hot + deposit) * char_rate * c_mult * dt, 0.0, 1.0);

	float g_fade = (p_reg == 5 || p_reg == 1) ? 0.22 : (p_reg == 2 ? 0.32 : (p_reg == 4 ? 1.35 : coal_fade));
	float co = clamp(max(p.g * exp(-g_fade * dt), hot), 0.0, 1.2);

	// Analytical gameplay ground hazards continuously feed 3:1 pools (while still allowing footsteps to part `wet`!)
	for (int i = 0; i < 8; i++) {
		if (haz_dat[i].w > 0.5) {
			vec2 dp = (cell - haz_pos[i].xy) / max(haz_pos[i].zw, vec2(1.0));
			float r2 = dot(dp, dp);
			if (r2 <= 1.0) {
				float sh = 1.0 - smoothstep(0.72, 1.0, sqrt(r2));
				ch = clamp(ch + 0.32 * sh * dt, 0.0, 1.0);
				co = clamp(max(co, haz_dat[i].x * sh), 0.0, 1.2);
				wet = clamp(wet + haz_dat[i].y * sh * dt * 2.8, 0.0, 1.2);
				slot_enc = haz_dat[i].z;
			}
		}
	}

	COLOR = vec4(ch, co, slot_enc, wet);
}
