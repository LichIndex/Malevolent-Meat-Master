// Live fire detail pass (v0.9.82): where each bit of fire came from. Two layers (RG and BA), each the
// offset in cells from a cell to the place its fire was when the layer last began; both are carried on
// the air like the heat. The renderer looks its fine noise up at cell + offset, so the wisps and veins
// ride the flow, stretch along the jet and roll with the billows (they used to scroll past in place).
// An offset left to run stretches for ever, so each layer begins again every DETAIL_SECS, half a turn
// apart, and the renderer fades between them: a layer is never seen at the moment it starts over.
shader_type canvas_item;
render_mode unshaded, blend_disabled;
#include "res://shaders/fire/fire_common.gdshaderinc"

uniform sampler2D scr : hint_screen_texture, filter_linear, repeat_disable;
uniform sampler2D flow_tex : filter_nearest, repeat_disable;
uniform vec2 begin = vec2(0.0);          // 1 = this layer starts over this frame (x: RG, y: BA)

void fragment() {
	vec2 cell = UV * grid;
	ivec2 ci = ivec2(floor(cell));
	vec4 outc = vec4(0.0);
	if (reset < 0.5) {
		vec2 v = texelFetch(flow_tex, ci, 0).xy;
		vec2 back = v * dt;
		vec4 o = texture(scr, (cell - back) / grid);
		// the fire here was at cell - back a frame ago, and that place's own start lay o further off
		outc = vec4(o.xy - back, o.zw - back);
		// at the nozzle the fire is new: there is no "where it was", so it counts as having come down a
		// line behind the gun at the speed it leaves (else every flame would trace back to the same spot)
		vec2 dir;
		bool core;
		bool air_only;
		if (jet_at(cell, dir, core, air_only) >= 0) {
			vec4 own = texelFetch(scr, ci, 0);
			outc = vec4(own.xy - back, own.zw - back);
		}
		// (bounded: fire that has gone further than this has long since burnt out)
		outc = clamp(outc, vec4(-400.0), vec4(400.0));
		if (begin.x > 0.5) {
			outc.xy = vec2(0.0);
		}
		if (begin.y > 0.5) {
			outc.zw = vec2(0.0);
		}
	}
	COLOR = outc;
}
