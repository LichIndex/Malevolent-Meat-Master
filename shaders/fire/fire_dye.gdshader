// Live fire dye pass: carry heat, smoke and liquid on the air; burn and cool;
// liquid rains out of the stream and pools on the ground (puddles keep
// burning); burning mutants and burning pools feed flames back in; the nozzle
// and any blasts add fire. Channels: R heat, G smoke, B liquid in the air, A puddles.
// LIVE ULTRA (v0.7.5, combust = 1): the jet leaves the nozzle at a pilot heat and the fuel
// vapour it sprays (fire_fuel) burns into the rest as it goes; puddles burn longer (linger),
// with flames dancing on them.
shader_type canvas_item;
render_mode unshaded, blend_disabled;
#include "res://shaders/fire/fire_common.gdshaderinc"

uniform sampler2D scr : hint_screen_texture, filter_linear, repeat_disable;
uniform sampler2D flow_tex : filter_linear, repeat_disable;
uniform sampler2D tint_tex : filter_nearest, repeat_disable;
uniform int active_slot = 0;
uniform float ground_drop = 35.0;   // nozzle height above the pig's feet, cells
uniform vec4 cool4;                 // per second
uniform vec4 soot4;
uniform vec4 smoke_fade4;           // per second
uniform vec4 liquid_fade4;          // per second
uniform vec4 liquid_burn4;
uniform vec4 fall4;                 // cells / s
uniform vec4 pops4;
uniform vec4 blob4;                 // liquid each slot's nozzle puts out this frame
uniform sampler2D fuel_tex : filter_nearest, repeat_disable;   // LIVE ULTRA: fuel vapour
uniform float heat_gain = 1.2;      // heat from a unit of vapour burnt
uniform float pilot = 0.7;          // the jet's heat at the nozzle under combustion
uniform float linger = 1.0;         // puddles last this many times longer
// v0.9.83: a sharper carry for the heat (MacCormack). One smooth look-up a step blurs the fire's fine
// shapes away; carrying the result back again shows how much, and half of that is put back. The result
// is held between the four cells the look-up read, so it can never ring or make heat from nothing.
uniform sampler2D hat_tex : filter_linear, repeat_disable;
uniform float sharp = 0.0;          // 0 = the plain carry, 1 = the full correction

void fragment() {
	vec2 cell = UV * grid;
	ivec2 ci = ivec2(floor(cell));
	vec4 outc = vec4(0.0);
	if (reset < 0.5) {
		vec2 v = texture(flow_tex, UV).xy;
		vec4 w = texelFetch(tint_tex, ci, 0);
		float ws = w.x + w.y + w.z + w.w;
		w = ws > 0.001 ? w / ws : onehot(float(active_slot));
		vec4 mk = texelFetch(mask_tex, ci, 0);
		vec4 a = texture(scr, (cell - v * dt) / grid);
		float ramp = clamp((length(cell - muzzle) * cell_px - 20.0) / 140.0, 0.0, 1.0);
		if (mode == 1) {
			ramp = clamp((length(cell - ring_c) - ring_r0) * cell_px / 60.0, 0.0, 1.0);
		}
		float fall = dot(w, fall4) * ramp * (1.0 - mk.r);
		float M = texture(scr, (cell - (v + vec2(0.0, fall)) * dt) / grid).z;
		float L = texelFetch(scr, ci, 0).w;
		float S = texture(scr, (cell - v * dt + vec2(0.0, 25.0 / cell_px * dt)) / grid).y;
		float T = a.x;
		if (sharp > 0.0) {
			vec2 src = cell - v * dt;
			float back = texture(hat_tex, (cell + v * dt) / grid).r;          // carried one step, then back: where it began, blurred twice
			float fixed = a.x + 0.5 * sharp * (texelFetch(scr, ci, 0).x - back);
			ivec2 s0 = clampc(ivec2(floor(src - 0.5)));
			ivec2 s1 = clampc(s0 + ivec2(1));
			float q00 = texelFetch(scr, s0, 0).x;
			float q10 = texelFetch(scr, ivec2(s1.x, s0.y), 0).x;
			float q01 = texelFetch(scr, ivec2(s0.x, s1.y), 0).x;
			float q11 = texelFetch(scr, s1, 0).x;
			T = clamp(fixed, min(min(q00, q10), min(q01, q11)), max(max(q00, q10), max(q01, q11)));
		}
		float Tc = T * exp(-dot(w, cool4) * dt);
		if (reach_cells > 0.0 && mode == 0 && length(cell - muzzle) > reach_cells) {
			Tc *= exp(-reach_cool * dt);       // v0.6.9: past the gun's range the flame dies off fast
		}
		S = (S + (T - Tc) * dot(w, soot4)) * exp(-dot(w, smoke_fade4) * dt);
		// combustion: vapour burning here adds heat, and a little soot from the rich burn
		float br = burn_of(combust > 0.5 ? texelFetch(fuel_tex, ci, 0).r : 0.0, T);
		Tc = min(1.0, Tc + br * heat_gain * dt);
		S += br * dt * dot(w, soot4) * 0.3;
		S *= pow(0.8, mk.r * dt * 60.0);          // smoke can't build up inside a body
		T = min(1.0, Tc + dot(w, liquid_burn4) * (M + L * 0.5) * dt);
		M *= exp(-dot(w, liquid_fade4) * dt);
		L *= exp(-dot(w, liquid_fade4) * 0.5 * dt / max(1.0, linger));
		// liquid that falls below the stream lands on the ground and pools
		float aim_c = clamp(aim, -0.6, 0.6);
		float gy = muzzle.y + ground_drop + (vn(vec2(cell.x * 0.7 * cell_px / 2.0, 3.1)) - 0.5) * 10.0 / cell_px;
		if (mode == 0) {
			gy += (cell.x - muzzle.x) * tan(aim_c);
		}
		bool lands = cell.x > muzzle.x + 8.0 / cell_px && cell.y > gy;
		if (mode == 1) {
			lands = h21(cell + floor(t * 30.0) * 0.37) < 0.05;    // the ring sprays all round: drops land anywhere
		}
		if (lands && M > 0.02) {
			L = min(1.5, L + M * 0.6);
			M *= 0.4;
		}
		// nozzle
		vec2 dir;
		bool core;
		bool air_only;
		int k = jet_at(cell, dir, core, air_only);
		if (k >= 0 && !air_only) {
			// v0.6.9: a tongue is white-hot at the nozzle and feeds in orange further out
			float hot = combust > 0.5 ? pilot : 1.0;
			T = tongues > 1 ? max(T, mix(hot, hot * 0.72, smoothstep(0.0, max(1.0, tongue_feed), length(cell - muzzle)))) : (combust > 0.5 ? max(T, hot) : 1.0);
			int slot = int(pick4(stripe_slot, k) + 0.5);
			float b = pick4(blob4, slot);
			if (b > 0.0 && core) {
				M = max(M, b);
			}
		}
		// burning mutants: flames lick up off the body
		if (mk.g > 0.01 && mk.r < 0.5) {
			float n = vn(cell * cell_px * vec2(0.225, 0.15) + vec2(mk.g * 3.7, t * 4.0));
			float lv = mk.g;
			T = max(T, 0.95 * lv * smoothstep(0.62 - 0.25 * lv, 0.8 - 0.25 * lv, n));
		}
		// burning pools on the ground
		if (mk.b > 0.01) {
			L = max(L, 0.45 * mk.b);
		}
		// LIVE ULTRA: puddles burn with flames dancing on them
		if (combust > 0.5 && L > 0.1 && mk.r < 0.5) {
			float pn = vn(cell * cell_px * vec2(0.28, 0.11) + vec2(L * 2.3, t * 5.0));
			float pl = clamp(L, 0.0, 1.0);
			T = max(T, 0.9 * pl * smoothstep(0.58 - 0.2 * pl, 0.78 - 0.2 * pl, pn));
		}
		// Fryer Oil: droplets burst into flame
		float pp = dot(w, pops4);
		if (pp > 0.0 && M > 0.15 && h21(floor(cell * cell_px * 0.25) + floor(t * 60.0) * 1.37) < 0.006 * pp * dt * 60.0) {
			T = 1.0;
		}
		for (int i = 0; i < 4; i++) {
			if (i >= n_bursts) {
				break;
			}
			if (length(cell - bursts[i].xy) < bursts[i].z) {
				T = max(T, bursts[i].w);
			}
		}
		outc = vec4(T, S, M, L);
	}
	COLOR = outc;
}
