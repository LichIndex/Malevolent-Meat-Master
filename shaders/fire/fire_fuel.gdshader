// LIVE ULTRA (v0.7.5): unburnt fuel vapour on the air. The nozzle sprays it, it rides the
// flow, thins out, and burns wherever the air is hot enough (burn_of); the dye pass turns what
// burns into heat and soot. Fuel thrown ahead of the flame catches as it goes, which makes the
// jet roll and billow into fireballs instead of starting white-hot at the nozzle.
// R = fuel vapour.
shader_type canvas_item;
render_mode unshaded, blend_disabled;
#include "res://shaders/fire/fire_common.gdshaderinc"

uniform sampler2D scr : hint_screen_texture, filter_linear, repeat_disable;
uniform sampler2D flow_tex : filter_nearest, repeat_disable;
uniform sampler2D dye_tex : filter_nearest, repeat_disable;
uniform vec4 rich4 = vec4(1.0);     // vapour the nozzle puts out, per tank slot
uniform float vapour_fade = 0.6;    // per second: unburnt vapour thins out

void fragment() {
	vec2 cell = UV * grid;
	ivec2 ci = ivec2(floor(cell));
	float F = 0.0;
	if (reset < 0.5) {
		vec2 v = texelFetch(flow_tex, ci, 0).xy;
		F = texture(scr, (cell - v * dt) / grid).r;
		float T = texelFetch(dye_tex, ci, 0).r;
		F = max(0.0, F - burn_of(F, T) * dt) * exp(-vapour_fade * dt);
		vec2 dir;
		bool core;
		bool air_only;
		int k = jet_at(cell, dir, core, air_only);
		if (k >= 0 && !air_only) {
			int slot = int(pick4(stripe_slot, k) + 0.5);
			F = max(F, pick4(rich4, slot));
		}
		// a blast throws burning fuel about: a fireball
		for (int i = 0; i < 4; i++) {
			if (i >= n_bursts) {
				break;
			}
			if (length(cell - bursts[i].xy) < bursts[i].z * 0.8) {
				F = max(F, 0.7 * bursts[i].w);
			}
		}
	}
	COLOR = vec4(F, 0.0, 0.0, 1.0);
}
