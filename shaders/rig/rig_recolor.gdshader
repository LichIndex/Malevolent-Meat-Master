shader_type canvas_item;
// v0.8.5: the flamethrower rig's parts are drawn in four greys (tools/art_v4/rig_parts.py):
// shadow 77, base 128, light 179, highlight 230. This maps them onto a colour ramp (the part's
// tier colour, a tank's fuel colour); anything that isn't one of those greys (the outline, glass,
// pilot flames) keeps its own colour. The node's modulate still applies.
uniform vec4 shadow : source_color = vec4(0.30, 0.30, 0.30, 1.0);
uniform vec4 base : source_color = vec4(0.50, 0.50, 0.50, 1.0);
uniform vec4 light : source_color = vec4(0.70, 0.70, 0.70, 1.0);
uniform vec4 highlight : source_color = vec4(0.90, 0.90, 0.90, 1.0);

void fragment() {
	vec4 t = texture(TEXTURE, UV);
	float mx = max(t.r, max(t.g, t.b));
	float mn = min(t.r, min(t.g, t.b));
	vec3 c = t.rgb;
	if (mx - mn < 0.03 && mx > 0.2) {
		float v = t.r;
		c = v < 0.40 ? shadow.rgb : (v < 0.60 ? base.rgb : (v < 0.80 ? light.rgb : highlight.rgb));
	}
	COLOR = vec4(c, t.a) * COLOR;
}
