// Live fire tint pass: which tank's fuel is in each cell (RGBA = tank slots
// 0-3), carried on the air like the heat. Lets a swap or the Gatling Drum
// show each fuel's own colour and behaviour side by side.
shader_type canvas_item;
render_mode unshaded, blend_disabled;
#include "res://shaders/fire/fire_common.gdshaderinc"

uniform sampler2D scr : hint_screen_texture, filter_linear, repeat_disable;
uniform sampler2D flow_tex : filter_nearest, repeat_disable;

void fragment() {
	vec2 cell = UV * grid;
	ivec2 ci = ivec2(floor(cell));
	vec4 outc = vec4(0.0);
	if (reset < 0.5) {
		vec2 v = texelFetch(flow_tex, ci, 0).xy;
		vec4 w = texture(scr, (cell - v * dt) / grid);
		vec4 mk = texelFetch(mask_tex, ci, 0);
		vec2 dir;
		bool core;
		bool air_only;
		int k = jet_at(cell, dir, core, air_only);
		if (k >= 0 && !air_only) {
			w = onehot(pick4(stripe_slot, k));
		}
		if ((mk.g > 0.01 && mk.r < 0.5) || mk.b > 0.01) {
			w = mix(w, onehot(floor(mk.a * 4.0)), 0.35);
		}
		for (int i = 0; i < 4; i++) {
			if (i >= n_bursts) {
				break;
			}
			if (length(cell - bursts[i].xy) < bursts[i].z) {
				w = mix(w, onehot(pick4(burst_slot, i)), 0.6);
			}
		}
		float s = w.x + w.y + w.z + w.w;
		outc = s > 0.001 ? w / s : vec4(0.0);
	}
	COLOR = outc;
}
