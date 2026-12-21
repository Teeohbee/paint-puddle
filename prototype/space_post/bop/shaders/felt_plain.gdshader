shader_type spatial;
#include "res://prototype/space_post/bop/shaders/wool_common.gdshaderinc"
// One colour of felt, for the small parts of a felt planet (Earth's clouds).
uniform vec4 felt_color : source_color = vec4(1.0, 1.0, 1.0, 1.0);
// The part's radius in body radii: tufts and fibres stay the size they are on the body, not shrunk into speckle.
uniform float felt_scale = 1.0;
// Lit a little from within, so a small part seen side-on (a cloud at the limb) stays its colour, not grey.
uniform float glow : hint_range(0.0, 1.0) = 0.0;
// The glow's own colour, when set (alpha 1): felt's cast greys a strong orange, so a part that must stay
// vivid (the knitted sun's rays) glows in its true colour. Unset, it glows in the felt's.
uniform vec4 glow_color : source_color = vec4(0.0, 0.0, 0.0, 0.0);
varying vec3 local_position;

void vertex() {
	local_position = normalize(VERTEX);
}

void fragment() {
	vec3 p = normalize(local_position) * felt_scale;
	vec3 colour = felt_color.rgb;
	vec3 emission = vec3(0.0);
	NORMAL = felt_normal(p, VERTEX, NORMAL);
	felt_finish(p, NORMAL, VIEW, colour, emission);
	ALBEDO = colour;
	EMISSION = emission + (glow_color.a > 0.5 ? glow_color.rgb : colour) * glow;
	ROUGHNESS = 1.0;
	SPECULAR = 0.15;
	RIM = 0.0;
}
