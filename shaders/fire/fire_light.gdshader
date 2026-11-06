// LIVE ULTRA (v0.7.5): the light the fire throws, step 1 of 2: the sim's heat brought down to
// 1/8 resolution (each pixel averages the 4 x 4 sim cells it covers), coloured by whichever
// fuel is burning there. fire_glow blurs it into light.
// RGB = light colour x heat, A = heat.
shader_type canvas_item;
render_mode unshaded, blend_disabled;

uniform sampler2D dye_tex : filter_nearest, repeat_disable;
uniform sampler2D tint_tex : filter_nearest, repeat_disable;
uniform vec2 dye_grid = vec2(640.0, 360.0);
uniform vec2 out_size = vec2(160.0, 90.0);
uniform vec4 light4[4];                 // each tank slot's light colour
uniform int active_slot = 0;

void fragment() {
	vec2 per = dye_grid / out_size;            // sim cells per light pixel
	vec2 base = floor(UV * out_size) * per;
	vec3 acc = vec3(0.0);
	float heat = 0.0;
	for (int y = 0; y < 4; y++) {
		for (int x = 0; x < 4; x++) {
			vec2 c = base + (vec2(float(x), float(y)) + 0.5) * per / 4.0;
			ivec2 ci = ivec2(floor(c));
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
				heat += h;
			}
		}
	}
	COLOR = vec4(acc / 16.0, heat / 16.0);
}
