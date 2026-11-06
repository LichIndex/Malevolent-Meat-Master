// LIVE ULTRA (v0.7.5): heat haze. Ripples whatever is behind and above the fire (hot air
// rises), in whole game pixels so the pixel art stays crisp. Its mask is the fire light's
// A channel, sampled a little below each pixel.
shader_type canvas_item;
render_mode unshaded;

uniform sampler2D screen_tex : hint_screen_texture, filter_nearest;
uniform sampler2D light_tex : filter_linear, repeat_disable;
uniform float strength = 2.0;        // game pixels of wobble at full heat
uniform float lift_uv = 0.05;        // the haze sits this far above the heat
uniform vec2 game_px_uv = vec2(0.00078125, 0.00138889);   // one game pixel in screen UV

float hz_hash(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

float hz_noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(mix(hz_hash(i), hz_hash(i + vec2(1.0, 0.0)), u.x),
			   mix(hz_hash(i + vec2(0.0, 1.0)), hz_hash(i + vec2(1.0, 1.0)), u.x), u.y);
}

void fragment() {
	float h = max(texture(light_tex, UV + vec2(0.0, lift_uv)).a, texture(light_tex, UV).a * 0.7);
	float m = smoothstep(0.1, 0.6, h);
	vec2 p = UV * vec2(1280.0, 720.0) * 0.06;
	vec2 off = vec2(hz_noise(p + vec2(0.0, TIME * 2.4)) - 0.5, hz_noise(p + vec2(7.3, TIME * 3.3)) - 0.5);
	vec2 shift = floor(off * strength * 2.0 * m + 0.5);
	if (m < 0.01 || (shift.x == 0.0 && shift.y == 0.0)) {
		discard;
	}
	COLOR = vec4(texture(screen_tex, SCREEN_UV + shift * game_px_uv).rgb, 1.0);
}
