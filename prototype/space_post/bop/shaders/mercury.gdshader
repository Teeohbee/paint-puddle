shader_type spatial;
#include "res://prototype/space_post/bop/shaders/toy_common.gdshaderinc"
#include "res://prototype/space_post/bop/shaders/wool_common.gdshaderinc"
#include "res://prototype/space_post/bop/shaders/knit_common.gdshaderinc"
// Flat painted craters: filled discs with a lighter rim. No bumps, glossy finish.
uniform vec4 base_color : source_color = vec4(0.75, 0.68, 0.62, 1.0);
uniform vec4 crater_color : source_color = vec4(0.45, 0.3, 0.9, 1.0);
uniform vec4 rim_color : source_color = vec4(0.85, 0.78, 1.0, 1.0);
// Laid out by CraterLayout (evenly spaced, off the face): xyz is the centre direction, w the angular radius.
uniform vec4 craters[32];
uniform int crater_count = 0;
uniform bool knit = false;  // knitted: the toy's own pattern, worked in yarn
varying vec3 local_position;

void vertex() {
	local_position = normalize(VERTEX);
}

void fragment() {
	vec3 p = normalize(local_position);
	vec3 colour = base_color.rgb;
	for (int i = 0; i < crater_count; i++) {
		float radius = craters[i].w;
		float distance_from_centre = acos(clamp(dot(p, craters[i].xyz), -1.0, 1.0));
		float fill = 1.0 - smoothstep(radius - 0.01, radius, distance_from_centre);
		float rim = smoothstep(radius - 0.05, radius - 0.03, distance_from_centre)
			* (1.0 - smoothstep(radius - 0.015, radius, distance_from_centre));
		colour = mix(colour, crater_color.rgb, fill);
		colour = mix(colour, rim_color.rgb, rim);
	}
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
