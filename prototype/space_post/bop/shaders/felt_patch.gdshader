shader_type spatial;
#include "res://prototype/space_post/bop/shaders/toy_common.gdshaderinc"
#include "res://prototype/space_post/bop/shaders/wool_common.gdshaderinc"
// A felt appliqué on a knitted body (a cheek): a flattened disc of tufted wool, stitched on
// with a ring of short running stitches near its edge.
uniform vec4 patch_color : source_color = vec4(1.0, 0.45, 0.6, 1.0);
uniform vec4 stitch_color : source_color = vec4(1.0, 0.9, 0.85, 1.0);
uniform float disc_radius = 1.0;   // the disc's radius before scaling, in its own units
uniform float stitch_count = 18.0;
varying vec3 local_position;

void vertex() {
	local_position = VERTEX;
}

void fragment() {
	vec3 p = normalize(local_position);
	vec3 colour = patch_color.rgb * (0.9 + (felt_relief(p * 3.0) - 0.5) * 0.35);
	float radius = length(local_position.xy) / disc_radius;
	float angle = atan(local_position.y, local_position.x) / TAU + 0.5;
	float ring = 1.0 - smoothstep(0.025, 0.045, abs(radius - 0.8));
	float dash = step(0.45, fract(angle * stitch_count));
	float facing_up = step(0.0, local_position.z);
	colour = mix(colour, stitch_color.rgb, ring * dash * facing_up);
	ALBEDO = colour;
	ROUGHNESS = 1.0;
	SPECULAR = 0.15;
	RIM = 0.6;
	RIM_TINT = 0.8;
}
