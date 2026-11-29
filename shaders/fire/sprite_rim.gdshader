// FireSim 2.0 Mutant Rim Light + 7 Persistent Reaction Marks (Stage 3):
//   - Directional fire rim lighting facing active flames (`strength`, `light_dir`, `rim_color`)
//   - 7 distinct Crunch-Ink silhouette-framing Mark patterns (`mark_kind = 1..7`) strictly on the
//     outer 1-2 sprite pixels (0% interior sprite obscuration!):
//       1 = Grease Coat (Lard): glossy amber dripping edge beads
//       2 = Tarred (Napalm): dark-olive tar rim + popping bright-lime blisters
//       3 = Slagged (Thermite): white-orange incandescent armor fissures
//       4 = Magnetized (Ion): snapping pixel-stepped cyan corona segments
//       5 = Fuming (Hooch): rising royal-blue/violet volatile vapour edge
//       6 = Irradiated (Rad): pulsing chartreuse Cherenkov Geiger rim (rate scales with Rad stacks)
//       7 = Basted (Fryer): golden-amber oil glaze + sizzling white-gold specks
shader_type canvas_item;

uniform vec2 light_dir = vec2(-1.0, 0.0);
uniform float strength = 0.0;
uniform vec3 rim_color : source_color = vec3(1.0, 0.62, 0.28);
uniform float width = 2.0;

uniform int mark_kind = 0;
uniform float mark_str = 0.0;
uniform vec3 mark_col : source_color = vec3(1.0, 0.75, 0.25);
uniform float mark_stacks = 0.0;

float sr_hash(vec2 p) {
	p = fract(p * vec2(127.1, 311.7));
	p += dot(p, p + 34.23);
	return fract(p.x * p.y);
}

void fragment() {
	vec4 c = texture(TEXTURE, UV) * COLOR;
	if (c.a > 0.1) {
		// 1. Directional Fire Rim Light
		if (strength > 0.0) {
			vec2 px = TEXTURE_PIXEL_SIZE * width;
			float a1 = texture(TEXTURE, UV + light_dir * px).a;
			float a2 = texture(TEXTURE, UV + light_dir * px * 2.0).a;
			float edge = clamp((c.a - min(a1, a2)) * 1.5, 0.0, 1.0);
			float a3 = texture(TEXTURE, UV + light_dir * px * 3.0).a;
			float inner = clamp((c.a - a3) * 1.5, 0.0, 1.0) * 0.4;
			float k = clamp(max(edge, inner) * strength, 0.0, 1.0);
			k = k * k * (3.0 - 2.0 * k);
			c.rgb += rim_color * k * c.a;
		}

		// 2. 7 Persistent Mutant Marks along outer 1-2 sprite pixels ONLY (0% interior obscuration!)
		if (mark_kind > 0 && mark_str > 0.01) {
			vec2 spx = floor(UV / max(TEXTURE_PIXEL_SIZE, vec2(0.0001)));
			vec2 d1 = TEXTURE_PIXEL_SIZE * 1.5;
			vec2 d2 = TEXTURE_PIXEL_SIZE * 2.6;
			float min1 = min(
				min(texture(TEXTURE, UV + vec2(d1.x, 0.0)).a, texture(TEXTURE, UV - vec2(d1.x, 0.0)).a),
				min(texture(TEXTURE, UV + vec2(0.0, d1.y)).a, texture(TEXTURE, UV - vec2(0.0, d1.y)).a));
			float min2 = min(
				min(texture(TEXTURE, UV + vec2(d2.x, 0.0)).a, texture(TEXTURE, UV - vec2(d2.x, 0.0)).a),
				min(texture(TEXTURE, UV + vec2(0.0, d2.y)).a, texture(TEXTURE, UV - vec2(0.0, d2.y)).a));
			float rim1 = step(min1, 0.35);
			float rim2 = step(min2, 0.35) * (1.0 - rim1);
			float border = max(rim1, rim2 * 0.65);

			if (border > 0.01) {
				vec3 mc = mark_col;
				float mk = border * clamp(mark_str, 0.0, 1.0);
				if (mark_kind == 1) {
					// Grease Coat (Lard): glossy amber beads dripping downward along silhouette
					float bead = step(0.32, fract(spx.y * 0.14 - TIME * 1.6 + sr_hash(vec2(floor(spx.x * 0.25), 1.0))));
					mc = mix(vec3(0.85, 0.48, 0.08), vec3(1.0, 0.92, 0.58), bead * rim1);
					mk *= 0.65 + 0.35 * bead;
				} else if (mark_kind == 2) {
					// Tarred (Napalm): dark-olive tar rim + popping bright-lime blisters
					float blis = step(0.74, sr_hash(floor(spx * 0.35) + floor(TIME * 5.0)));
					c.rgb = mix(c.rgb, vec3(0.08, 0.12, 0.03), rim1 * 0.65 * clamp(mark_str, 0.0, 1.0));
					mc = mix(vec3(0.48, 0.85, 0.14), vec3(0.92, 1.0, 0.55), blis);
					mk *= 0.55 + 0.45 * blis;
				} else if (mark_kind == 3) {
					// Slagged (Thermite): glowing white-orange molten armor fissures
					float crack = step(0.38, sin(spx.x * 0.45 + spx.y * 0.35 + TIME * 6.0));
					mc = mix(vec3(1.0, 0.36, 0.06), vec3(1.0, 0.97, 0.82), crack * rim1);
					mk *= 0.70 + 0.30 * crack;
				} else if (mark_kind == 4) {
					// Magnetized (Ion): snapping pixel-stepped cyan corona arcs
					float snap_arc = step(0.42, sr_hash(floor(spx * 0.28) + floor(TIME * 16.0) * 3.1));
					mc = mix(vec3(0.22, 0.82, 1.0), vec3(0.92, 0.99, 1.0), snap_arc);
					mk *= 0.35 + 0.65 * snap_arc;
				} else if (mark_kind == 5) {
					// Fuming (Hooch): volatile blue-violet vapour rising off upper silhouette
					float fume = 0.55 + 0.45 * sin(spx.y * 0.32 + TIME * 11.0 + spx.x * 0.2);
					mc = mix(vec3(0.24, 0.48, 1.0), vec3(0.75, 0.90, 1.0), fume);
					mk *= fume * 0.90;
				} else if (mark_kind == 6) {
					// Irradiated (Rad): pulsing Cherenkov Geiger rim (speed scales with Rad stacks!)
					float rate = 6.5 + min(mark_stacks, 40.0) * 0.35;
					float geiger = 0.58 + 0.42 * sin(TIME * rate + (spx.x + spx.y) * 0.12);
					mc = mix(vec3(0.45, 0.95, 0.12), vec3(0.92, 1.0, 0.62), step(0.75, geiger));
					mk *= geiger;
				} else if (mark_kind == 7) {
					// Basted (Fryer): warm golden oil glaze + sizzling white-gold specks
					float sizz = step(0.80, sr_hash(spx + floor(TIME * 18.0) * 5.0));
					mc = mix(vec3(1.0, 0.76, 0.18), vec3(1.0, 0.99, 0.86), sizz);
					mk *= 0.62 + 0.38 * sizz;
				}
				c.rgb = mix(c.rgb, mc * 1.15, clamp(mk * 0.82, 0.0, 0.88));
			}
		}
	}
	COLOR = c;
}
