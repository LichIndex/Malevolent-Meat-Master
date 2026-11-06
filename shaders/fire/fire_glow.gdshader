// LIVE ULTRA (v0.7.5): the light the fire throws, step 2 of 2: a soft blur (about 60 game
// pixels) of fire_light's heat, eased so a big blaze lights things up without washing out.
// RGB = light, A = how lit (also the heat haze's mask).
shader_type canvas_item;
render_mode unshaded, blend_disabled;

uniform sampler2D light_tex : filter_linear, repeat_disable;
uniform vec2 size = vec2(160.0, 90.0);
uniform float gain = 6.0;
uniform float flicker = 1.0;

void fragment() {
	vec4 acc = vec4(0.0);
	float wsum = 0.0;
	for (int y = -3; y <= 3; y++) {
		for (int x = -3; x <= 3; x++) {
			vec2 o = vec2(float(x), float(y)) * 1.6;
			float w = exp(-dot(o, o) / 18.0);
			acc += texture(light_tex, UV + o / size) * w;
			wsum += w;
		}
	}
	acc = acc / wsum * gain * flicker;
	COLOR = vec4(vec3(1.0) - exp(-acc.rgb), 1.0 - exp(-acc.a));
}
