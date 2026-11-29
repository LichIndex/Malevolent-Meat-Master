// FireSim 2.0 un-normalized fuel concentration pass (_tint_vp):
// RGBA = actual per-tank-slot concentration (0..1.5), carried on the air and decaying gently in empty space.
// Keeping un-normalized concentrations lets fire_dye and fire_render detect true mid-air fuel collisions
// during Tank Swaps and Gatling Drum volleys!
shader_type canvas_item;
render_mode unshaded, blend_disabled;
#include "res://shaders/fire/fire_common.gdshaderinc"

uniform sampler2D scr : hint_screen_texture, filter_linear, repeat_disable;
uniform sampler2D flow_tex : filter_linear, repeat_disable;

void fragment() {
	vec2 cell = UV * grid;
	ivec2 ci = ivec2(floor(cell));
	vec4 outc = vec4(0.0);
	if (reset < 0.5) {
		vec2 v = texture(flow_tex, UV).xy;
		vec4 w = texture(scr, (cell - v * dt) / grid) * exp(-1.35 * dt);
		vec4 obs = texelFetch(mask_tex, ci, 0);
		vec2 dir;
		float liq_out;
		bool air_only;
		int k = jet_at(cell, dir, liq_out, air_only);
		if (k >= 0 && !air_only) {
			vec4 inj = onehot(pick4(stripe_slot, k));
			w = mix(w * 0.35, inj, 0.88);
		}
		if (obs.g > 0.02 && obs.a < 0.5) {
			w = max(w, onehot(floor(obs.b * 4.0)) * obs.g * 0.75);
		}
		for (int i = 0; i < 4; i++) {
			if (i >= n_bursts) {
				break;
			}
			if (length(cell - bursts[i].xy) < bursts[i].z) {
				w = max(w, onehot(pick4(burst_slot, i)) * bursts[i].w);
			}
		}
		outc = clamp(w, vec4(0.0), vec4(1.5));
	}
	COLOR = outc;
}
