// LIVE ULTRA (v0.7.5): scorch on the ground, kept frame to frame. Burning puddles and pools
// char the ground and leave hot coals; FireSim also stamps in where burning mutants walk and
// fall, and blasts. R = char (fades over about a minute), G = hot coals (a few seconds).
shader_type canvas_item;
render_mode unshaded, blend_disabled;

uniform sampler2D scr : hint_screen_texture, filter_nearest, repeat_disable;
uniform sampler2D dye_tex : filter_nearest, repeat_disable;
uniform sampler2D mask_tex : filter_nearest, repeat_disable;
uniform vec2 grid = vec2(640.0, 360.0);
uniform float dt = 0.0166667;
uniform float reset = 0.0;
uniform float feed = 1.0;            // 0 while the sim sleeps (its textures are stale)
uniform float char_fade = 0.025;     // per second
uniform float coal_fade = 0.6;       // per second
uniform float char_rate = 2.5;       // char a second on a fully burning spot

void fragment() {
	ivec2 ci = ivec2(floor(UV * grid));
	vec4 p = reset > 0.5 ? vec4(0.0) : texelFetch(scr, ci, 0);
	vec4 d = texelFetch(dye_tex, ci, 0);
	vec4 mk = texelFetch(mask_tex, ci, 0);
	float hot = feed * max(clamp(d.a, 0.0, 1.0) * smoothstep(0.15, 0.6, d.r), mk.b * 0.8);
	float ch = clamp(p.r * exp(-char_fade * dt) + hot * char_rate * dt, 0.0, 1.0);
	float co = clamp(max(p.g * exp(-coal_fade * dt), hot), 0.0, 1.0);
	COLOR = vec4(ch, co, 0.0, 1.0);
}
