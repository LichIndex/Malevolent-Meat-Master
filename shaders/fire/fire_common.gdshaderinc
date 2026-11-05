// Live fire (v0.5): shared by the sim passes. The grid covers the arena; one
// cell is cell_px x cell_px game pixels; +y is down. Velocity is in cells per
// second, so the sim runs the same at any frame rate.
// mask: R = mutant body (fire slows hard inside it), G = burning (flames lick
// up off the body), B = burning pool on the ground, A = which tank's fuel (slot).

uniform vec2 grid = vec2(640.0, 360.0);
uniform float cell_px = 2.0;
uniform float dt = 0.0166667;
uniform float t = 0.0;
uniform float reset = 0.0;
uniform sampler2D mask_tex : filter_nearest, repeat_disable;

// The nozzle. mode 0 = cone, 1 = ring around the pig (Backdraft Ring).
uniform int firing = 0;
uniform int mode = 0;
uniform vec2 muzzle;            // cells
uniform float aim;
uniform vec2 ring_c;            // cells
uniform float ring_r0 = 12.0;   // cells
uniform float nozzle_r = 2.2;   // cells
uniform float wob = 0.0;
uniform float puff = 1.0;
uniform float lead = 0.0;       // cells: when the trigger goes down the jet shoots out as a column this long, then lets go
uniform float spray_len = 0.0;  // cells: the air is pushed out across the whole cone this far from the nozzle (0 = off)
uniform float spray_push = 1.0; // how hard (1 = the jet's own speed)
uniform float reach_cells = 0.0; // cells: the gun's range; heat past it cools off fast (0 = off)
uniform int n_stripes = 1;      // Gatling Drum: one stripe per firing tank
uniform vec4 stripe_slot = vec4(0.0);
uniform vec4 stripe_speed = vec4(400.0);   // cells / s
uniform vec4 stripe_half = vec4(0.2);      // radians
uniform vec4 bursts[4];         // x, y, radius (cells), strength 0..1
uniform int n_bursts = 0;
uniform vec4 burst_slot = vec4(0.0);

ivec2 clampc(ivec2 c) {
	return clamp(c, ivec2(0), ivec2(grid) - 1);
}

bool in_grid(ivec2 c) {
	return c.x >= 0 && c.y >= 0 && c.x < int(grid.x) && c.y < int(grid.y);
}

vec4 onehot(float slot) {
	int s = int(slot + 0.5);
	return vec4(s == 0 ? 1.0 : 0.0, s == 1 ? 1.0 : 0.0, s == 2 ? 1.0 : 0.0, s == 3 ? 1.0 : 0.0);
}

float pick4(vec4 v, int i) {
	return i == 0 ? v.x : (i == 1 ? v.y : (i == 2 ? v.z : v.w));
}

float h21(vec2 p) {
	p = fract(p * vec2(443.897, 441.423));
	p += dot(p, p.yx + 19.19);
	return fract((p.x + p.y) * p.x);
}

float vn(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(mix(h21(i), h21(i + vec2(1.0, 0.0)), u.x), mix(h21(i + vec2(0.0, 1.0)), h21(i + vec2(1.0, 1.0)), u.x), u.y);
}

// Where the nozzle is feeding fuel this frame. Returns the stripe (0..3) or -1;
// dir = the direction it blasts; core = true in the middle of the jet (liquid goes there);
// air_only = true in the opening column past the nozzle, which only gets the air moving.
int jet_at(vec2 cell, out vec2 dir, out bool core, out bool air_only) {
	dir = vec2(0.0);
	core = false;
	air_only = false;
	if (firing == 0) {
		return -1;
	}
	float vmax = max(max(stripe_speed.x, stripe_speed.y), max(stripe_speed.z, stripe_speed.w));
	float jet_len = max(3.0, vmax * dt * 1.3) + 1.0;
	if (mode == 1) {
		// Backdraft Ring: spokes of flame burst outward from a ring around the pig, turning slowly
		vec2 rel = cell - ring_c;
		float r = length(rel);
		if (r < ring_r0 || r > ring_r0 + min(jet_len, 8.0 / cell_px * 2.0)) {
			return -1;
		}
		float ang = atan(rel.y, rel.x);
		float turn = fract(ang / 6.2831853 + t * 0.12);
		if (fract(turn * 10.0) > 0.38) {
			return -1;
		}
		int k = clamp(int(floor(turn * float(n_stripes))), 0, n_stripes - 1);
		float sw = wob * pick4(stripe_half, k) * 0.5;
		dir = vec2(cos(ang + sw), sin(ang + sw));
		core = h21(floor(cell * 0.5) + floor(t * 20.0)) < 0.04;    // a little liquid: the ring sprays all round
		return k;
	}
	vec2 rel = cell - muzzle;
	vec2 d = vec2(cos(aim), sin(aim));
	float along = dot(rel, d);
	float across = dot(rel, vec2(-d.y, d.x));
	float hmax = max(max(stripe_half.x, stripe_half.y), max(stripe_half.z, stripe_half.w));
	float fan = spray_len > 0.0 ? 1.0 : 0.6;
	float wdt = nozzle_r + clamp(along, 0.0, max(jet_len * 2.0, spray_len)) * tan(hmax) * fan;
	if (spray_len > 0.0 && along > jet_len) {
		// a ragged, shifting edge so the spray doesn't print the cone's outline
		wdt *= 0.8 + 0.35 * vn(vec2(along * 0.15, t * 6.0) + sign(across) * 7.3);
	}
	air_only = along > jet_len;
	if (along < -0.5 || along > max(max(jet_len, lead), spray_len) || abs(across) > wdt) {
		return -1;
	}
	float kr = clamp(across / wdt, -1.0, 1.0);
	int k = clamp(int(floor((kr * 0.5 + 0.5) * float(n_stripes))), 0, n_stripes - 1);
	float hh = pick4(stripe_half, k);
	float ang = aim + kr * hh * 0.9 + wob * hh;
	dir = vec2(cos(ang), sin(ang));
	core = abs(across) <= max(0.6, 2.0 / cell_px);
	return k;
}
