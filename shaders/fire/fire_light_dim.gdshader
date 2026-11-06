// LIVE ULTRA (v0.7.5): while a lot is burning the arena dims a little (dim, set by FireSim),
// except where the fire lights it, so the fire light reads. Multiplied over the scene.
shader_type canvas_item;
render_mode unshaded, blend_mul;

uniform float dim = 0.0;

void fragment() {
	float lit = clamp(texture(TEXTURE, UV).a * 1.6, 0.0, 1.0);
	COLOR = vec4(vec3(mix(1.0 - dim, 1.0, lit)), 1.0);
}
