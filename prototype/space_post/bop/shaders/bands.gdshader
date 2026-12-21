shader_type spatial;
#include "res://prototype/space_post/bop/shaders/toy_common.gdshaderinc"
#include "res://prototype/space_post/bop/shaders/wool_common.gdshaderinc"
#include "res://prototype/space_post/bop/shaders/knit_common.gdshaderinc"
// Flat soft bands, glossy or knitted. Used by Saturn and Uranus.
uniform vec4 base_color : source_color = vec4(0.95, 0.77, 0.4, 1.0);
uniform vec4 band_color : source_color = vec4(0.88, 0.66, 0.29, 1.0);
uniform float band_frequency = 12.0;
uniform float band_strength = 0.8;
uniform float wobble = 0.03;
uniform bool knit = false;
varying vec3 local_position;

void vertex() {
	local_position = normalize(VERTEX);
}

void fragment() {
	vec3 p = normalize(local_position);
	// Knitted or glossy, the same flowing bands: the toy's pattern, worked in yarn when knitted.
	float longitude = atan(p.x, p.z);
	float latitude = asin(clamp(p.y, -1.0, 1.0));
	float warp = wobble * sin(longitude * 3.0 + latitude * 6.0);
	float band = smoothstep(-0.2, 0.5, sin((p.y + warp) * band_frequency));
	vec3 colour = mix(base_color.rgb, band_color.rgb, band_strength * band);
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
