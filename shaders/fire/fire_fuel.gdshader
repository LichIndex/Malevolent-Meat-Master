// LIVE ULTRA: unburnt fuel vapour on the air, with per-slot combustion and fade rates.
// R = fuel vapour.
shader_type canvas_item;
render_mode unshaded, blend_disabled;
#include "res://shaders/fire/fire_common.gdshaderinc"

uniform sampler2D scr : hint_screen_texture, filter_linear, repeat_disable;
uniform sampler2D flow_tex : filter_linear, repeat_disable;
uniform sampler2D dye_tex : filter_nearest, repeat_disable;
uniform sampler2D tint_tex : filter_nearest, repeat_disable;
uniform int active_slot = 0;
uniform vec4 rich4 = vec4(1.0);       // vapour the nozzle puts out, per tank slot
uniform vec4 vapour_fade4 = vec4(2.2);

void fragment() {
	vec2 cell = UV * grid;
	ivec2 ci = ivec2(floor(cell));
	float F = 0.0;
	if (reset < 0.5) {
		vec2 v = texture(flow_tex, UV).xy;
		F = texture(scr, (cell - v * dt) / grid).r;
		float T = texelFetch(dye_tex, ci, 0).r;
		vec4 w = texelFetch(tint_tex, ci, 0);
		float ws = w.x + w.y + w.z + w.w;
		w = ws > 0.001 ? w / ws : onehot(float(active_slot));
		int dom = w.x >= max(w.y, max(w.z, w.w)) ? 0 : (w.y >= max(w.z, w.w) ? 1 : (w.z >= w.w ? 2 : 3));
		int reg = int(pick4(regime4, dom) + 0.5);
		float br = dot(w, burn_rate4);
		float vf = dot(w, vapour_fade4);
		F = max(0.0, F - burn_of_slot(F, T, br, reg) * dt) * exp(-vf * dt);
		vec2 dir;
		float liq_out;
		bool air_only;
		int k = jet_at(cell, dir, liq_out, air_only);
		if (k >= 0 && !air_only) {
			int slot = int(pick4(stripe_slot, k) + 0.5);
			F = max(F, pick4(rich4, slot));
		}
		// Sustain structured fuel vapour across the gameplay cone core so the outer half of the cone stays lit
		float u_rad_f, u_ang_f, sa_f;
		float env_f = cone_envelope(cell, u_rad_f, u_ang_f, sa_f);
		if (env_f > 0.02) {
			float tex_f = vn(vec2(sa_f * 9.0 + t * 1.6, u_rad_f * 14.0 - t * 9.5));
			F = max(F, env_f * dot(w, rich4) * (0.42 + 0.46 * tex_f));
		}
		// Trim unburnt vapour past the cone's reach so supersonic jets don't overshoot 25% past the cone arc
		if (firing == 1 && mode == 0 && u_rad_f > 0.98) {
			F *= exp(-22.0 * (u_rad_f - 0.98) * 4.0 * dt);
		}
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
