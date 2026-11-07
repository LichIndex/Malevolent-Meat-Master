// Live fire: draws the sim (heat, smoke, liquid, puddles) in each fuel's
// colours, mixed by which tank's fuel is in each cell. Pixel-crisp: hard
// palette bands, dithered smoke. Premultiplied: smoke and liquid hide what
// is behind them, flame adds light.
// LIVE ULTRA (v0.7.5, detail = 1): the sim is read smoothly and drawn at 1 game pixel, with
// fine flickering licks, so the flame's edges are finer than the sim's 2 x 2 cells.
shader_type canvas_item;
render_mode unshaded, blend_premul_alpha;

uniform vec2 grid = vec2(640.0, 360.0);
uniform sampler2D tint_tex : filter_nearest, repeat_disable;
uniform sampler2D palettes : filter_nearest, repeat_disable;   // one row per tank slot, coolest -> hottest
uniform vec4 smoke4[4];
uniform vec4 gel4[4];
uniform vec4 gel_hot4[4];
uniform vec4 opacity4 = vec4(1.0);
uniform vec4 crackle4 = vec4(0.0);
uniform vec4 core4 = vec4(0.0);        // v0.9.4: a white-hot core in the hottest flame (Thermite)
uniform float blend_pow = 6.0;         // v0.9.4: how crisply fuels part where they meet (6 = the v0.5 look)
uniform float seam = 0.0;              // v0.9.4: a flickering seam where two fuels meet
uniform int active_slot = 0;
uniform float detail = 0.0;
uniform sampler2D dye_lin : filter_linear, repeat_disable;

float fl_hash(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

float fl_noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(mix(fl_hash(i), fl_hash(i + vec2(1.0, 0.0)), u.x),
			   mix(fl_hash(i + vec2(0.0, 1.0)), fl_hash(i + vec2(1.0, 1.0)), u.x), u.y);
}

float bayer4(vec2 px) {
	ivec2 p = ivec2(mod(floor(px), 4.0));
	int i = p.x + p.y * 4;
	int m[16] = int[16](0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5);
	return (float(m[i]) + 0.5) / 16.0;
}

vec4 look(int s, float T, float S, float M, float L, vec2 cell) {
	float sa = clamp(S * smoke4[s].a * 1.6, 0.0, 0.66);
	float lvl = sa * 3.0;
	sa = (floor(lvl) + step(bayer4(cell), fract(lvl))) / 3.0;
	vec3 col = smoke4[s].rgb * sa;
	float a = sa;
	float liq = max(M, L * 0.8);
	float ga = step(0.2, liq) * 0.95;
	vec3 gc = mix(gel4[s].rgb, gel_hot4[s].rgb, clamp(T * 1.3, 0.0, 1.0));
	col = gc * ga + col * (1.0 - ga);
	a = ga + a * (1.0 - ga);
	float lo = 0.14;
	if (T > lo) {
		float tt = clamp((T - lo) / (1.0 - lo), 0.0, 0.999);
		col += texture(palettes, vec2(tt, (float(s) + 0.5) / 4.0)).rgb * opacity4[s];
	}
	float co = core4[s];
	if (co > 0.0 && T > 0.5) {
		float k = clamp((T - 0.5) / 0.35, 0.0, 1.0) * co;
		col = mix(col, vec3(1.0, 0.99, 0.96) * 1.6, clamp(k, 0.0, 1.0));
	}
	float cr = crackle4[s];
	if (cr > 0.0 && T > 0.3) {
		float tq = floor(TIME * 15.0);
		float n = fl_noise(cell * 0.11 + vec2(tq * 7.13, tq * 3.71));
		float n2 = fl_noise(cell * 0.23 + vec2(tq * 1.7, -tq * 5.3));
		float ln = step(0.5, 1.0 - smoothstep(0.0, 0.035, abs(n - 0.5) + abs(n2 - 0.5) * 0.35));
		col += vec3(0.75, 0.95, 1.0) * ln * cr * smoothstep(0.3, 0.6, T) * 1.4;
	}
	return vec4(col, a);
}

void fragment() {
	vec4 d = texture(TEXTURE, UV);
	vec2 cell = floor(UV * grid);
	if (detail > 0.5) {
		d = texture(dye_lin, UV);
		cell = floor(UV * grid * 2.0);
		float n = fl_noise(cell * vec2(0.21, 0.15) + vec2(0.0, TIME * 7.0));
		d.x = clamp(d.x * (0.8 + 0.42 * n), 0.0, 1.0);
	}
	vec4 w = texture(tint_tex, UV);
	float ws = w.x + w.y + w.z + w.w;
	if (ws < 0.001) {
		w = vec4(active_slot == 0 ? 1.0 : 0.0, active_slot == 1 ? 1.0 : 0.0, active_slot == 2 ? 1.0 : 0.0, active_slot == 3 ? 1.0 : 0.0);
		ws = 1.0;
	}
	// pixel-crisp: each patch of fire shows its main fuel, with only a thin blend where fuels meet
	// (v0.9.4: on LIVE HIGH and ULTRA a softer blend, and a seam that flickers where two meet)
	vec4 w0 = w / ws;
	w = pow(w0, vec4(blend_pow));
	w /= max(0.0001, w.x + w.y + w.z + w.w);
	float meet = 0.0;
	if (seam > 0.0) {
		vec4 s4 = w0;
		float m1 = max(max(s4.x, s4.y), max(s4.z, s4.w));
		float sum2 = s4.x + s4.y + s4.z + s4.w - m1;
		meet = clamp(4.0 * m1 * sum2 - 0.55, 0.0, 1.0) * seam;
		meet *= 0.6 + 0.4 * sin(TIME * 28.0 + cell.x * 0.35 + cell.y * 0.2);
	}
	vec4 outc = vec4(0.0);
	if (d.x > 0.02 || d.y > 0.02 || d.z > 0.1 || d.w > 0.1) {
		for (int s = 0; s < 4; s++) {
			float ww = w[s];
			if (ww > 0.02) {
				outc += look(s, d.x, d.y, d.z, d.w, cell) * ww;
			}
		}
		if (meet > 0.0 && d.x > 0.2) {
			outc.rgb += vec3(1.0, 0.95, 0.8) * meet * clamp(d.x, 0.0, 1.0) * 0.7;
		}
	}
	COLOR = outc;
}
