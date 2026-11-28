// v0.9.19 (E4, LIVE ULTRA): a thin rim of the fire's light on a sprite near it. The lit edge is where the
// sprite's alpha drops toward the light (sampled a couple of pixels that way), so the glow sits on the
// silhouette facing the fire and nowhere else. Additive on top of the sprite's own colours.
shader_type canvas_item;

uniform vec2 light_dir = vec2(-1.0, 0.0);   // toward the light, in the sprite's pixels
uniform float strength = 0.0;               // 0 = off
uniform vec3 rim_color : source_color = vec3(1.0, 0.62, 0.28);
uniform float width = 2.0;                  // sprite pixels

void fragment() {
	vec4 c = texture(TEXTURE, UV) * COLOR;
	if (strength > 0.0 && c.a > 0.1) {
		vec2 px = TEXTURE_PIXEL_SIZE * width;
		float a1 = texture(TEXTURE, UV + light_dir * px).a;
		float a2 = texture(TEXTURE, UV + light_dir * px * 2.0).a;
		float edge = clamp((c.a - min(a1, a2)) * 1.5, 0.0, 1.0);
		// a second, fainter band one step in (so the rim is 2 to 3 pixels on big sprites)
		float a3 = texture(TEXTURE, UV + light_dir * px * 3.0).a;
		float inner = clamp((c.a - a3) * 1.5, 0.0, 1.0) * 0.4;
		float k = clamp(max(edge, inner) * strength, 0.0, 1.0);
		k = k * k * (3.0 - 2.0 * k);
		c.rgb += rim_color * k * c.a;
	}
	COLOR = c;
}
