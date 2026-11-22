// LIVE ULTRA (v0.9.84): the fire's light, smoothed. The far light turns each light pixel's rays by its own
// angle so that twelve rays do not draw spokes; that leaves a grain, a pixel of light wide (8 game pixels),
// which showed on the ground. This is a 5 x 5 blur of the light over it (weights 1 4 6 4 1 each way).
shader_type canvas_item;
render_mode unshaded, blend_disabled;

uniform sampler2D glow_tex : filter_linear, repeat_disable;
uniform vec2 size = vec2(160.0, 90.0);

void fragment() {
	float w[5] = float[5](1.0, 4.0, 6.0, 4.0, 1.0);
	vec4 acc = vec4(0.0);
	for (int y = 0; y < 5; y++) {
		for (int x = 0; x < 5; x++) {
			acc += texture(glow_tex, UV + vec2(float(x - 2), float(y - 2)) / size) * w[x] * w[y];
		}
	}
	COLOR = acc / 256.0;
}
