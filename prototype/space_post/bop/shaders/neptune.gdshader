shader_type spatial;
#include "res://prototype/space_post/bop/shaders/toy_common.gdshaderinc"
#include "res://prototype/space_post/bop/shaders/wool_common.gdshaderinc"
#include "res://prototype/space_post/bop/shaders/knit_common.gdshaderinc"
// Deep blue with soft lighter bands, dark storm spots and a bright white cloud beside it
// (Neptune's Great Dark Spot and its companion clouds). Crisp edges, glossy finish.
uniform vec4 base_color : source_color = vec4(0.31, 0.42, 1.0, 1.0);
uniform vec4 band_color : source_color = vec4(0.68, 0.74, 1.0, 1.0);
uniform vec4 spot_color : source_color = vec4(0.13, 0.11, 0.44, 1.0);
uniform vec4 cloud_color : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform bool knit = false;  // knitted: the toy's own pattern, worked in yarn
varying vec3 local_position;

// 1 inside an oval at (longitude, latitude) with half-sizes (width, height), 0 outside, one crisp edge.
float inside_oval(float longitude, float latitude, vec4 shape) {
	float longitude_difference = atan(sin(longitude - shape.x), cos(longitude - shape.x));
	return 1.0 - crisp(length(vec2(longitude_difference / shape.z, (latitude - shape.y) / shape.w)), 1.0);
}

void vertex() {
	local_position = normalize(VERTEX);
}

void fragment() {
	vec3 p = normalize(local_position);
	float longitude = atan(p.x, p.z);
	float latitude = asin(clamp(p.y, -1.0, 1.0));
	// Soft lighter bands, as on master, behind the crisp storm.
	float warp = 0.05 * sin(longitude * 3.0 + latitude * 6.0);
	float stripe = sin((p.y + warp) * 9.0);
	vec3 colour = mix(base_color.rgb, band_color.rgb, 0.6 * smoothstep(-0.2, 0.5, stripe));
	// The storms: a big dark oval well round past the right cheek, level with the smile's end, with a
	// white cloud along its lower edge; a small one high on the left. Below the mouth a dark oval reads as
	// a second mouth, at the top it washes out in the rim glow, and nearer the cheek a turn puts it on it.
	float storms = max(inside_oval(longitude, latitude, vec4(0.85, -0.38, 0.26, 0.15)),
		inside_oval(longitude, latitude, vec4(-0.62, 0.6, 0.15, 0.08)));
	// Knitted, near-black yarn shows no stitches and reads as a hole: a deep navy does.
	colour = mix(colour, knit ? mix(spot_color.rgb, base_color.rgb, 0.2) : spot_color.rgb, storms);
	vec3 emission = vec3(0.0);
	float cloud = inside_oval(longitude, latitude, vec4(0.93, -0.58, 0.28, 0.05));
	colour = mix(colour, cloud_color.rgb, cloud);
	emission += cloud_color.rgb * cloud * (knit ? 0.06 : 0.15);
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
