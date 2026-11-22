// LIVE ULTRA (v0.9.83): the sim's air brought down to a small 8-bit picture the game can read back,
// so the embers can ride it. R and G = the air's speed across and down, 0.5 = still, in units of
// vmax cells a second either way.
shader_type canvas_item;
render_mode unshaded, blend_disabled;

uniform sampler2D flow_tex : filter_linear, repeat_disable;
uniform float vmax = 400.0;

void fragment() {
	vec2 v = texture(flow_tex, UV).xy;
	COLOR = vec4(clamp(v / (2.0 * vmax) + 0.5, 0.0, 1.0), 0.0, 1.0);
}
