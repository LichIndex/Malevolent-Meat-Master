// Live fire pass 2: how much the air piles up or thins out in each cell.
shader_type canvas_item;
render_mode unshaded, blend_disabled;
#include "res://shaders/fire/fire_common.gdshaderinc"

uniform sampler2D scr : hint_screen_texture, filter_nearest, repeat_disable;

void fragment() {
	ivec2 ci = ivec2(floor(UV * grid / fs));
	vec4 s = texelFetch(scr, ci, 0);
	float div = 0.5 / fs * ((texelFetch(scr, fclamp(ci + ivec2(1, 0)), 0).x - texelFetch(scr, fclamp(ci - ivec2(1, 0)), 0).x)
			+ (texelFetch(scr, fclamp(ci + ivec2(0, 1)), 0).y - texelFetch(scr, fclamp(ci - ivec2(0, 1)), 0).y));
	COLOR = vec4(s.xy, s.z, div);
}
