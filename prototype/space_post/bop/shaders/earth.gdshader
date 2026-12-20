shader_type spatial;
#include "res://prototype/space_post/bop/shaders/toy_common.gdshaderinc"
#include "res://prototype/space_post/bop/shaders/wool_common.gdshaderinc"
#include "res://prototype/space_post/bop/shaders/knit_common.gdshaderinc"
// Flat-colour globe: ocean, land from an equirectangular mask, polar ice.
// Glossy like the rest of the toys, or knitted.
uniform sampler2D land_mask : filter_linear, repeat_enable;
uniform vec4 ocean_color : source_color = vec4(0.1, 0.4, 1.0, 1.0);
uniform vec4 land_color : source_color = vec4(0.3, 0.9, 0.4, 1.0);
uniform vec4 coast_color : source_color = vec4(0.2, 0.72, 0.34, 1.0);
uniform vec4 ice_color : source_color = vec4(0.97, 0.99, 1.0, 1.0);
uniform float centre_longitude_degrees = 20.0;
uniform float axial_tilt_degrees = 15.0;
uniform bool knit = false;  // knitted: the toy's own pattern, worked in yarn
varying vec3 local_position;

// Cubic B-spline weights for one axis, at fraction f between texels.
vec4 bspline_weights(float f) {
	vec4 n = vec4(1.0, 2.0, 3.0, 4.0) - f;
	vec4 cubes = n * n * n;
	float x = cubes.x;
	float y = cubes.y - 4.0 * cubes.x;
	float z = cubes.z - 4.0 * cubes.y + 6.0 * cubes.x;
	return vec4(x, y, z, 6.0 - x - y - z) / 6.0;
}

// Bicubic read of the small land mask in four bilinear taps: plain bilinear stretched this far
// leaves a ripple along every thresholded coast; a B-spline field gives clean round contours.
float land_field_at(vec2 uv) {
	vec2 size = vec2(textureSize(land_mask, 0));
	vec2 texel = uv * size - 0.5;
	vec2 f = fract(texel);
	texel -= f;
	vec4 wx = bspline_weights(f.x);
	vec4 wy = bspline_weights(f.y);
	vec4 sums = vec4(wx.xz + wx.yw, wy.xz + wy.yw);
	vec4 offsets = (texel.xxyy + vec2(-0.5, 1.5).xyxy + vec4(wx.yw, wy.yw) / sums) / size.xxyy;
	float a = textureLod(land_mask, offsets.xz, 0.0).r;
	float b = textureLod(land_mask, offsets.yz, 0.0).r;
	float c = textureLod(land_mask, offsets.xw, 0.0).r;
	float d = textureLod(land_mask, offsets.yw, 0.0).r;
	float sx = sums.x / (sums.x + sums.y);
	float sy = sums.z / (sums.z + sums.w);
	return mix(mix(d, c, sx), mix(b, a, sx), sy);
}

void vertex() {
	local_position = normalize(VERTEX);
}

void fragment() {
	float tilt = radians(axial_tilt_degrees);
	vec3 p = local_position;
	p = vec3(cos(tilt) * p.x - sin(tilt) * p.y, sin(tilt) * p.x + cos(tilt) * p.y, p.z);
	float longitude = atan(p.x, p.z) + radians(centre_longitude_degrees);
	float latitude = asin(clamp(p.y, -1.0, 1.0));
	vec2 uv = vec2(longitude / TAU + 0.5, 0.5 - latitude / PI);
	// The mask is soft: threshold it, anti-aliased over a screen pixel, for a crisp round coast.
	float land_field = land_field_at(uv);
	float land = crisp(land_field, 0.5);
	float ice = smoothstep(1.2, 1.28, abs(latitude));
	// Coast: one deeper green rim just inside the shore, a second step of the soft mask, so
	// land reads as an inked shape. Felt has none: it read as an outline, not wool.
	float inland = crisp(land_field, 0.74);
	vec3 ground = mix(coast_color.rgb, land_color.rgb, inland);
	vec3 colour = mix(ocean_color.rgb, ground, land);
	colour = mix(colour, ice_color.rgb, ice);
	vec3 emission = vec3(0.0);
	if (knit) {
		// The sphere's own normal, not the mesh's: interpolated vertex normals kink at every ring of the
		// mesh, and the soft overhead light turns the kinks into faint lines across the knit.
		NORMAL = normalize((VIEW_MATRIX * MODEL_MATRIX * vec4(local_position, 0.0)).xyz);
		if (knit_finish(local_position, NORMAL, VIEW, mat3(VIEW_MATRIX * MODEL_MATRIX), colour, emission)) {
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
