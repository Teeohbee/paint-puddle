shader_type spatial;
#include "res://prototype/space_post/bop/shaders/toy_common.gdshaderinc"
#include "res://prototype/space_post/bop/shaders/wool_common.gdshaderinc"
#include "res://prototype/space_post/bop/shaders/knit_common.gdshaderinc"
// Round dark patches with crisp edges and white polar caps, glossy finish.
uniform vec4 base_color : source_color = vec4(1.0, 0.35, 0.22, 1.0);
uniform vec4 patch_color : source_color = vec4(0.78, 0.19, 0.23, 1.0);
uniform vec4 cap_color : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform bool knit = false;  // knitted: the toy's own pattern, worked in yarn
varying vec3 local_position;

// One soft blob on the sphere, centred at (longitude, latitude), falling off with angle.
float blob(vec3 p, float longitude, float latitude, float radius) {
	vec3 centre = vec3(cos(latitude) * sin(longitude), sin(latitude), cos(latitude) * cos(longitude));
	float angle = acos(clamp(dot(p, centre), -1.0, 1.0));
	float x = angle / radius;
	return exp(-x * x);
}

void vertex() {
	local_position = normalize(VERTEX);
}

void fragment() {
	vec3 p = normalize(local_position);
	// A few big round dark patches, each one crisp blot: they read at lineup size. Deliberately unlike
	// Mercury's many small rimmed craters, so each planet keeps a pattern of its own.
	float patches = blob(p, 0.9, 0.15, 0.32) + blob(p, 1.25, -0.2, 0.28) + blob(p, 0.6, -0.45, 0.22)
		+ blob(p, -1.0, 0.35, 0.3) + blob(p, -1.3, 0.05, 0.25) + blob(p, -0.55, -0.55, 0.24)
		+ blob(p, 2.6, -0.1, 0.4) + blob(p, -2.4, 0.3, 0.35) + blob(p, 0.15, 0.7, 0.2);
	float dark = crisp(patches, 0.55);
	vec3 colour = mix(base_color.rgb, patch_color.rgb, dark);
	float latitude = asin(clamp(p.y, -1.0, 1.0));
	float cap = smoothstep(1.3, 1.36, abs(latitude));
	colour = mix(colour, cap_color.rgb, cap);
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
