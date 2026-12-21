shader_type spatial;
#include "res://prototype/space_post/bop/shaders/toy_common.gdshaderinc"
#include "res://prototype/space_post/bop/shaders/wool_common.gdshaderinc"
#include "res://prototype/space_post/bop/shaders/knit_common.gdshaderinc"
// Striped gas giant, glossy or knitted. swirl_time is driven from the beat clock, not TIME,
// so the swirl stays deterministic in Movie Maker mode.
uniform float swirl_time = 0.0;
uniform vec4 cream_color : source_color = vec4(0.97, 0.89, 0.74, 1.0);
uniform vec4 orange_color : source_color = vec4(0.93, 0.55, 0.25, 1.0);
uniform vec4 brown_color : source_color = vec4(0.85, 0.3, 0.5, 1.0);
uniform vec4 spot_color : source_color = vec4(1.0, 0.25, 0.55, 1.0);
uniform bool knit = false;  // knitted: the toy's own pattern, worked in yarn
varying vec3 local_position;


void vertex() {
	local_position = normalize(VERTEX);
}

void fragment() {
	float latitude = local_position.y;
	float longitude = atan(local_position.x, local_position.z);
	float warp = 0.06 * sin(longitude * 3.0 + swirl_time * 0.8 + latitude * 8.0)
		+ 0.03 * sin(longitude * 7.0 - swirl_time * 1.1 + latitude * 14.0);
	vec3 p = normalize(local_position);
	float stripes = sin((latitude + warp) * 16.0);
	float cream = smoothstep(-0.3, 0.3, stripes);
	// Wool's pink cast (wool_cast) turns pale cream salmon: warm it first, so it stays the glossy look's yellow.
	vec3 cream_rgb = knit ? cream_color.rgb * vec3(1.0, 1.05, 0.82) : cream_color.rgb;
	vec3 colour = mix(orange_color.rgb, cream_rgb, cream);
	float dark_bands = sin((latitude + warp) * 5.0 + 1.0);
	float dark = smoothstep(0.4, 0.9, dark_bands);
	colour = mix(colour, brown_color.rgb, 0.35 * dark);
	float spot_distance = length(vec2((longitude - 0.85) / 0.4, (latitude + 0.4) / 0.13));
	float spot = 1.0 - smoothstep(0.6, 1.0, spot_distance);
	colour = mix(colour, spot_color.rgb, spot);
	vec3 emission = vec3(0.0);
	if (knit) {
		// The sphere's own normal, not the mesh's: interpolated vertex normals kink at every ring of the
		// mesh, and the soft overhead light turns the kinks into faint lines across the knit.
		NORMAL = normalize((VIEW_MATRIX * MODEL_MATRIX * vec4(p, 0.0)).xyz);
		if (knit_finish(p, NORMAL, VIEW, mat3(VIEW_MATRIX * MODEL_MATRIX), colour, emission)) {
			discard;
		}
		ALBEDO = colour;
		EMISSION = emission;
		ROUGHNESS = 1.0;
		SPECULAR = 0.15;
		RIM = 0.6;
		RIM_TINT = 0.8;
	} else {
		toy_finish(NORMAL, VIEW, colour, emission);
		ALBEDO = colour;
		EMISSION = emission;
		ROUGHNESS = 0.15;
		SPECULAR = 0.9;
		CLEARCOAT = 1.0;
		CLEARCOAT_ROUGHNESS = 0.05;
		RIM = 0.5;
		RIM_TINT = 0.6;
	}
}
