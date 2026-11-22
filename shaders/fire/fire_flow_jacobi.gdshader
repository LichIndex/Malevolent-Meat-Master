// Live fire pass 3 (repeated): solve for the pressure that keeps the air from
// piling up, so it swirls instead. Screen edges are open.
shader_type canvas_item;
render_mode unshaded, blend_disabled;
#include "res://shaders/fire/fire_common.gdshaderinc"

uniform sampler2D scr : hint_screen_texture, filter_nearest, repeat_disable;

float P(ivec2 c) {
	return in_flow(c) ? texelFetch(scr, c, 0).z : 0.0;
}

void fragment() {
	ivec2 ci = ivec2(floor(UV * grid / fs));
	vec4 s = texelFetch(scr, ci, 0);
	float p = (P(ci + ivec2(1, 0)) + P(ci - ivec2(1, 0)) + P(ci + ivec2(0, 1)) + P(ci - ivec2(0, 1)) - s.w * fs * fs) * 0.25;
	COLOR = vec4(s.xy, p, s.w);
}
