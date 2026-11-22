// LIVE ULTRA (v0.9.87): radiance cascades, last step: the light at each scene cell is the average of what
// arrives along cascade 0's four directions (each already holds everything beyond it). Eased like the old
// light, so a big blaze lights things up without washing out. A = how lit by the fire's own heat, close by
// (fire_glow's blur): the heat haze and the dim keep to the fire as before.
shader_type canvas_item;
render_mode unshaded, blend_disabled;

uniform sampler2D c0_tex : filter_nearest, repeat_disable;
uniform sampler2D glow_tex : filter_linear, repeat_disable;
uniform vec2 probes = vec2(320.0, 180.0);
uniform float gain = 1.0;
uniform float flicker = 1.0;

void fragment() {
	ivec2 p = ivec2(floor(UV * probes));
	ivec2 n = ivec2(probes);
	vec3 light = texelFetch(c0_tex, p, 0).rgb + texelFetch(c0_tex, p + ivec2(n.x, 0), 0).rgb
		+ texelFetch(c0_tex, p + ivec2(0, n.y), 0).rgb + texelFetch(c0_tex, p + n, 0).rgb;
	light *= 0.25 * gain * flicker;
	COLOR = vec4(vec3(1.0) - exp(-light), texture(glow_tex, UV).a);
}
