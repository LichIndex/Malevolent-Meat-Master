// LIVE ULTRA (v0.7.5): the light the fire throws, step 2 of 2: a soft blur (about 60 game
// pixels) of fire_light's heat, eased so a big blaze lights things up without washing out.
// RGB = light, A = how lit (also the heat haze's mask).
shader_type canvas_item;
render_mode unshaded, blend_disabled;

uniform sampler2D light_tex : filter_linear, repeat_disable;
uniform vec2 size = vec2(160.0, 90.0);
uniform float gain = 6.0;
uniform float flicker = 1.0;
// v0.9.83: shadows. occ_tex = the mutants' bodies (fire_occ); each bit of fire's light is cut by
// whatever body lies on the straight line between it and the spot being lit.
uniform sampler2D occ_tex : filter_linear, repeat_disable;
uniform float shadow = 0.0;              // 0 = the plain blur (the v0.9.82 light)
// and reach: past the blur, light gathered along rays out to far_px light pixels, each ray stopped by the
// bodies it crosses. This is what throws a shadow you can see: the blur alone only reaches about 40
// game pixels. It adds to the colour only (A stays the blur's, so the heat haze keeps to the fire).
uniform float far = 0.0;                 // how bright the far light is (0 = none, and no rays are marched)
uniform float far_px = 30.0;

const int RAYS = 12;
const int STEPS = 12;

float gl_hash(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

void fragment() {
	vec4 acc = vec4(0.0);
	float wsum = 0.0;
	for (int y = -3; y <= 3; y++) {
		for (int x = -3; x <= 3; x++) {
			vec2 o = vec2(float(x), float(y)) * 1.6;
			float w = exp(-dot(o, o) / 18.0);
			float vis = 1.0;
			if (shadow > 0.0 && (x != 0 || y != 0)) {
				for (int i = 1; i <= 4; i++) {
					vis *= 1.0 - smoothstep(0.88, 0.99, texture(occ_tex, UV + o / size * (float(i) * 0.2)).a);
				}
				vis = mix(1.0, vis, shadow);
			}
			acc += texture(light_tex, UV + o / size) * w * vis;
			wsum += w;
		}
	}
	acc = acc / wsum * gain * flicker;
	if (far > 0.0) {
		vec2 px = floor(UV * size);
		float turn = gl_hash(px) * 6.2831853 / float(RAYS);
		float nudge = gl_hash(px + 17.0);
		vec3 sum = vec3(0.0);
		for (int r = 0; r < RAYS; r++) {
			float a = turn + float(r) * 6.2831853 / float(RAYS);
			vec2 dir = vec2(cos(a), sin(a)) / size;
			// what stands right by this spot along the ray (under the blur's reach)
			float o1 = smoothstep(0.88, 0.99, texture(occ_tex, UV + dir * 1.2).a);
			float o2 = smoothstep(0.88, 0.99, texture(occ_tex, UV + dir * 2.6).a);
			float vis = (1.0 - o1 * shadow) * (1.0 - o2 * shadow);
			float last = 3.5;
			for (int i = 0; i < STEPS; i++) {
				float d = 3.5 + (far_px - 3.5) * pow((float(i) + 0.3 + 0.7 * nudge) / float(STEPS), 1.4);
				vec2 p = UV + dir * d;
				vis *= 1.0 - smoothstep(0.88, 0.99, texture(occ_tex, p).a) * shadow;
				if (vis < 0.02) {
					break;
				}
				// (light from a strip of fire this far off: its width over its distance, fading out by the end of the reach)
				float w = (d - last) * d / (d * d + 20.0) * (1.0 - smoothstep(far_px * 0.6, far_px, d));
				sum += texture(light_tex, p).rgb * w * vis;
				last = d;
			}
		}
		acc.rgb += sum / float(RAYS) * far * gain * flicker;
	}
	COLOR = vec4(vec3(1.0) - exp(-acc.rgb), 1.0 - exp(-acc.a));
}
