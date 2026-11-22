// LIVE ULTRA (v0.9.83): what blocks the fire's light. FireSim draws each living mutant's body here (an
// upright ellipse) in plain white; fire_glow marches from each lit spot toward the fire and lets less
// light through where a body lies between.
shader_type canvas_item;
render_mode unshaded, blend_disabled;

void fragment() {
	COLOR = vec4(1.0);
}
