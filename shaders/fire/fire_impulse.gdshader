// FireSim 2.0 world impulse stamp shader (rendered additively into RGBA16F _impulse_vp).
// Drawn as local [-1..1] UV quads via draw_texture_rect with a white 2x2 texture:
//   MODULATE.r = kind / 8.0:
//     0 = radial blast / shockwave
//     1 = directional cone / breach column (along MODULATE.g angle)
//     2 = upward thermal / fountain plume
//     3 = inward magnetic pinch -> snap
//     4 = heavy fallout downdraft slump
//     5 = swirling vortex curl
//     6 = mutant footstep wake / splash
//   MODULATE.g = angle encoded as (ang + PI) / TAU  (0..1)
//   MODULATE.b = velocity impulse strength (0..2)
//   MODULATE.a = matter/heat strength (0..2)
// Outputs into _impulse_vp:
//   R, G = velocity kick (cells/s, scaled by impulse_vmax in consumers)
//   B    = heat/vapour kick (>0 heats, <0 evacuates smoke)
//   A    = airborne droplet/mist kick (M)
shader_type canvas_item;
render_mode unshaded, blend_add;

uniform float imp_vmax = 260.0;

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p);
	if (r > 1.0 || r < 0.001) {
		discard;
	}
	int kind = int(floor(COLOR.r * 8.0 + 0.5));
	float ang = COLOR.g * 6.2831853 - 3.14159265;
	float v_str = COLOR.b;
	float h_str = COLOR.a;
	vec2 dir = p / r;
	vec2 aim_d = vec2(cos(ang), sin(ang));
	float falloff = 1.0 - smoothstep(0.15, 1.0, r);

	vec2 vel = vec2(0.0);
	float heat = 0.0;
	float liq = 0.0;

	if (kind == 0) {
		// Radial blast / flashover ring
		float ring = smoothstep(0.05, 0.45, r) * (1.0 - smoothstep(0.55, 1.0, r));
		vel = dir * imp_vmax * v_str * (0.45 * falloff + 0.85 * ring);
		heat = h_str * (0.65 * falloff + 0.55 * ring);
		liq = h_str * 0.20 * ring;
	} else if (kind == 1) {
		// Directional shaped cone / breach jet
		float along = dot(p, aim_d);
		float side = abs(p.x * aim_d.y - p.y * aim_d.x);
		float cone = smoothstep(-0.15, 0.25, along) * (1.0 - smoothstep(0.18, 0.45 + max(along, 0.0) * 0.45, side)) * falloff;
		vel = aim_d * imp_vmax * 1.35 * v_str * cone;
		heat = h_str * 1.15 * cone;
		liq = h_str * 0.45 * cone;
	} else if (kind == 2) {
		// Upward slag / gel eruption column
		float col_m = (1.0 - smoothstep(0.15, 0.62, abs(p.x))) * smoothstep(0.35, -0.85, p.y) * falloff;
		vel = vec2(p.x * 0.35, -1.25) * imp_vmax * v_str * col_m;
		heat = h_str * col_m;
		liq = h_str * 0.75 * col_m;
	} else if (kind == 3) {
		// Magnetic plasma pinch + radial snap
		vec2 tang = vec2(-dir.y, dir.x);
		vel = (-dir * 0.55 + tang * 0.75) * imp_vmax * v_str * falloff;
		heat = h_str * 0.90 * falloff;
	} else if (kind == 4) {
		// Heavy fallout slump (downdraft + outward floor spread)
		float down = falloff * (p.y > -0.2 ? 1.0 : 0.45);
		vel = vec2(p.x * 0.85, 0.95) * imp_vmax * v_str * down;
		heat = h_str * 0.75 * falloff;
		liq = h_str * 0.90 * down;
	} else if (kind == 5) {
		// Swirling vortex curl
		vec2 tang = vec2(-dir.y, dir.x);
		vel = (tang * 1.1 + dir * 0.25) * imp_vmax * v_str * falloff;
		heat = h_str * 0.80 * falloff;
		liq = h_str * 0.55 * falloff;
	} else if (kind == 6) {
		// Footstep splash wake
		vel = vec2(dir.x * 0.75, -abs(dir.y) * 0.65 - 0.35) * imp_vmax * 0.45 * v_str * falloff;
		heat = h_str * 0.35 * falloff;
		liq = h_str * 0.55 * falloff;
	}

	COLOR = vec4(vel, heat, liq);
}
