shader_type spatial;
#include "res://prototype/space_post/bop/shaders/toy_common.gdshaderinc"
#include "res://prototype/space_post/bop/shaders/wool_common.gdshaderinc"
#include "res://prototype/space_post/bop/shaders/knit_common.gdshaderinc"
// Flat warm swirls all round the Sun; glow_energy is pulsed from the beat clock.
uniform vec4 base_color : source_color = vec4(1.0, 0.7, 0.13, 1.0);
uniform vec4 light_color : source_color = vec4(1.0, 0.85, 0.3, 1.0);
uniform vec4 spot_color : source_color = vec4(1.0, 0.55, 0.1, 1.0);
uniform float glow_energy = 0.7;
uniform bool knit = false;  // knitted: the toy's own pattern, worked in yarn
varying vec3 local_position;

void vertex() {
	local_position = normalize(VERTEX);
}

void fragment() {
	vec3 p = normalize(local_position);
	float longitude = atan(p.x, p.z);
	float warp = 0.1 * sin(longitude * 3.0 + p.y * 6.0);
	vec3 colour = mix(base_color.rgb, light_color.rgb, smoothstep(-0.2, 0.6, sin((p.y + warp) * 7.0)));
	float spots = sin(longitude * 4.0 + p.y * 3.0) * sin(p.y * 9.0 + longitude * 2.0);
	colour = mix(colour, spot_color.rgb, smoothstep(0.55, 0.7, spots));
	vec3 emission = colour * glow_energy;
	if (knit) {
		// The sphere's own normal, not the mesh's: interpolated vertex normals kink at every ring of the
		// mesh, and the soft overhead light turns the kinks into faint lines across the knit.
		NORMAL = normalize((VIEW_MATRIX * MODEL_MATRIX * vec4(p, 0.0)).xyz);
		vec3 glow = colour * glow_energy * 0.5;  // a woolly sun still glows, more softly
		emission = vec3(0.0);
		if (knit_finish(p, NORMAL, VIEW, mat3(VIEW_MATRIX * MODEL_MATRIX), colour, emission)) {
			discard;
		}
		emission += glow;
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
