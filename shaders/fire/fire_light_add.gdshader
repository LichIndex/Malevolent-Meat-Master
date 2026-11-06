// LIVE ULTRA (v0.7.5): the fire's coloured light on the ground, the pig and the mutants,
// added over the scene. It fades out where the flame itself is (the flame already adds its
// own light there), so the fire lights its surroundings without fogging over.
shader_type canvas_item;
render_mode unshaded, blend_add;

uniform float strength = 0.5;
uniform sampler2D dye_tex : filter_linear, repeat_disable;

void fragment() {
	float on_flame = smoothstep(0.06, 0.35, texture(dye_tex, UV).r);
	COLOR = vec4(texture(TEXTURE, UV).rgb * strength * (1.0 - 0.9 * on_flame), 1.0);
}
