shader_type spatial;
#include "res://prototype/space_post/bop/shaders/toy_common.gdshaderinc"
#include "res://prototype/space_post/bop/shaders/wool_common.gdshaderinc"
#include "res://prototype/space_post/bop/shaders/knit_common.gdshaderinc"
// Flat swirling cloud bands, glossy finish or knitted.
uniform vec4 base_color : source_color = vec4(1.0, 0.77, 0.48, 1.0);
uniform vec4 swirl_color : source_color = vec4(1.0, 0.85, 0.92, 1.0);
uniform vec4 deep_color : source_color = vec4(1.0, 0.38, 0.62, 1.0);
uniform bool knit = false;  // knitted: the toy's own pattern, worked in yarn
varying vec3 local_position;

void vertex() {
	local_position = normalize(VERTEX);
}

void fragment() {
	vec3 p = normalize(local_position);
	float longitude = atan(p.x, p.z);
	float warp = 0.14 * sin(longitude * 2.0 + p.y * 5.0) + 0.07 * sin(longitude * 4.0 - p.y * 9.0);
	float wide = sin((p.y + warp) * 9.0);
	float thin = sin((p.y + warp * 1.4) * 22.0 + 1.0);
	float swirl = smoothstep(-0.1, 0.5, wide);
	float deep = smoothstep(0.75, 0.95, thin);
	vec3 colour = mix(base_color.rgb, swirl_color.rgb, swirl);
	colour = mix(colour, deep_color.rgb, deep * 0.7);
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
		ROUGHNESS = 0.12;
		SPECULAR = 0.9;
		CLEARCOAT = 1.0;
		CLEARCOAT_ROUGHNESS = 0.05;
		RIM = 0.4;
		RIM_TINT = 0.6;
	}
}
