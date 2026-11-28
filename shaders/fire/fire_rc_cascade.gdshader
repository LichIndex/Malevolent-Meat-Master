// LIVE ULTRA (v0.9.87): radiance cascades (A. Sannikov), one cascade a pass.
//
// The light at a spot is what arrives from every direction. Near a spot, a few directions are enough and
// spots must be close together; far from it, many directions are needed and spots may be far apart. So the
// light is kept in cascades. Cascade c has probes every 2^c scene cells, each with 4^(c+1) directions, and
// each of its rays covers only its own stretch of distance: [t0, t1], four times longer than the cascade
// below. Every cascade is the same number of texels. A ray that gets through its stretch takes what lies
// beyond from the cascade above: the four directions there that fan out from its own, read between the
// probes round it. Top cascade first, cascade 0 last; fire_rc_final adds up cascade 0's four directions.
//
// The texture is laid out direction first: a block of probes for each direction, side x side blocks.
// RGB = the light arriving along the ray (its own stretch and everything beyond), A = how much got through
// its own stretch.
shader_type canvas_item;
render_mode unshaded, blend_disabled;

uniform sampler2D scene_tex : filter_linear, repeat_disable;
uniform sampler2D upper_tex : filter_linear, repeat_disable;
uniform vec2 scene_size = vec2(320.0, 180.0);
uniform vec2 probes = vec2(320.0, 180.0);      // this cascade's probes
uniform float side = 2.0;                      // its directions: side x side
uniform float spacing = 1.0;                   // scene cells between its probes
uniform vec2 upper_probes = vec2(160.0, 90.0);
uniform float upper_side = 4.0;
uniform float has_upper = 1.0;
uniform float t0 = 0.0;                        // the stretch of a ray this cascade covers, in scene cells
uniform float t1 = 1.5;
uniform int steps = 2;
uniform float fade = 70.0;                     // the air takes the light over about this many scene cells
uniform float shadow = 0.85;                   // how solid a body is
uniform float self_skip = 0.0;                 // 1 on the two lowest cascades: a ray that starts inside a body is not stopped by bodies
//                                                (its own, nearly always: their rays end within 30 game pixels), so a mutant is lit
//                                                like the ground it stands on and not a black hole in the light

void fragment() {
	vec2 px = floor(UV * probes * side);
	vec2 blk = floor(px / probes);
	vec2 pi = px - blk * probes;
	float k = blk.y * side + blk.x;
	float ang = (k + 0.5) / (side * side) * 6.2831853;
	vec2 dir = vec2(cos(ang), sin(ang));
	vec2 origin = (pi + 0.5) * spacing;
	vec3 light = vec3(0.0);
	float through = 1.0;
	float ds = (t1 - t0) / float(steps);
	float air = exp(-ds / fade);
	float solid = shadow * (1.0 - self_skip * smoothstep(0.2, 0.6, texture(scene_tex, origin / scene_size).a));
	for (int i = 0; i < steps; i++) {
		vec2 p = (origin + dir * (t0 + (float(i) + 0.5) * ds)) / scene_size;
		if (p.x < 0.0 || p.y < 0.0 || p.x > 1.0 || p.y > 1.0) {
			through = 0.0;                         // off the field: nothing burns there
			break;
		}
		vec4 s = texture(scene_tex, p);
		light += s.rgb * through * ds;
		// (a body's thickness in steps: about a cell and a half of body stops the light by `shadow`)
		through *= air * pow(1.0 - s.a * solid, min(ds, 3.0) / 1.5);
		if (through < 0.004) {
			through = 0.0;
			break;
		}
	}
	if (has_upper > 0.5 && through > 0.0) {
		vec2 up = clamp(origin / (spacing * 2.0), vec2(0.5), upper_probes - 0.5);
		vec3 beyond = vec3(0.0);
		for (int j = 0; j < 4; j++) {
			float ku = k * 4.0 + float(j);
			vec2 ub = vec2(mod(ku, upper_side), floor(ku / upper_side));
			beyond += texture(upper_tex, (ub * upper_probes + up) / (upper_probes * upper_side)).rgb;
		}
		light += through * beyond * 0.25;
	}
	COLOR = vec4(light, through);
}
