// LIVE ULTRA (v0.9.87): radiance cascades, step 1: the scene the light is traced through, at 4 game pixels a
// cell. RGB = the light each cell of fire gives off (its heat, in the colour of the fuel burning there),
// A = how solid it is to light (the mutants' bodies, from fire_occ). One texture, so a step along a ray is
// one read.
shader_type canvas_item;
render_mode unshaded, blend_disabled;

uniform sampler2D dye_tex : filter_nearest, repeat_disable;
uniform sampler2D tint_tex : filter_nearest, repeat_disable;
uniform sampler2D occ_tex : filter_linear, repeat_disable;
uniform vec2 dye_grid = vec2(640.0, 360.0);
uniform vec2 out_size = vec2(320.0, 180.0);
uniform vec4 light4[4];                 // each tank slot's light colour
uniform int active_slot = 0;
uniform float has_occ = 1.0;

void fragment() {
	vec2 per = dye_grid / out_size;            // sim cells per scene cell
	vec2 base = floor(UV * out_size) * per;
	vec3 acc = vec3(0.0);
	for (int y = 0; y < 2; y++) {
		for (int x = 0; x < 2; x++) {
			ivec2 ci = ivec2(floor(base + (vec2(float(x), float(y)) + 0.5) * per * 0.5));
			float h = max(texelFetch(dye_tex, ci, 0).r - 0.1, 0.0);
			if (h > 0.0) {
				vec4 w = texelFetch(tint_tex, ci, 0);
				float ws = w.x + w.y + w.z + w.w;
				vec3 col = light4[active_slot].rgb;
				if (ws > 0.001) {
					w /= ws;
					col = light4[0].rgb * w.x + light4[1].rgb * w.y + light4[2].rgb * w.z + light4[3].rgb * w.w;
				}
				acc += col * h;
			}
		}
	}
	float occ_a = has_occ > 0.5 ? smoothstep(0.88, 0.99, texture(occ_tex, UV).a) : 0.0;
	COLOR = vec4(acc * 0.25, occ_a);
}
