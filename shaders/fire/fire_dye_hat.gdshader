// Live fire (v0.9.83): the first half of the sharper carry for the heat. This is the heat simply carried
// one step on the air (what the dye pass also works out for itself), kept as its own grid so the dye
// pass can carry it back again and see how much the round trip blurred: fire_dye adds half of that
// back. R = the heat carried one step.
shader_type canvas_item;
render_mode unshaded, blend_disabled;
#include "res://shaders/fire/fire_common.gdshaderinc"

uniform sampler2D dye_tex : filter_linear, repeat_disable;
uniform sampler2D flow_tex : filter_linear, repeat_disable;

void fragment() {
	vec2 v = texture(flow_tex, UV).xy;
	COLOR = vec4(reset < 0.5 ? texture(dye_tex, (UV * grid - v * dt) / grid).r : 0.0, 0.0, 0.0, 1.0);
}
