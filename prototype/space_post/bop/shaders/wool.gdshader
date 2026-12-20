shader_type spatial;
// Wound ball of yarn: many strands laid along random great circles, each with
// a rounded profile, ply twist, overlap ordering, bump-lit edges and stray fuzz.
uniform vec4 yarn_color : source_color = vec4(1.0, 0.8, 0.3, 1.0);
uniform int strand_count = 120;
uniform float strand_half_width = 0.1;
uniform float twist_frequency = 70.0;
uniform float bump_strength = 0.9;
uniform float fuzz_strength = 0.4;
varying vec3 local_position;

float hash11(float n) {
	return fract(sin(n * 127.1) * 43758.5453);
}

float hash31(vec3 p) {
	return fract(sin(dot(p, vec3(12.9898, 78.233, 37.719))) * 43758.5453);
}

vec3 random_axis(float i) {
	return normalize(vec3(hash11(i + 1.0), hash11(i + 2.3), hash11(i + 3.7)) * 2.0 - 1.0);
}

void vertex() {
	local_position = normalize(VERTEX);
}

void fragment() {
	vec3 p = normalize(local_position);
	float top_layer = -1.0;
	float surface_height = 0.0;
	float twist_shade = 0.5;
	float strand_tint = 1.0;

	for (int i = 0; i < strand_count; i++) {
		float fi = float(i);
		vec3 axis = random_axis(fi);
		float width = strand_half_width * (0.75 + 0.5 * hash11(fi + 9.0));
		float across = dot(p, axis);
		float profile = 1.0 - (across * across) / (width * width);
		if (profile > 0.0) {
			float layer = hash11(fi + 17.0);
			if (layer > top_layer) {
				top_layer = layer;
				vec3 side = normalize(cross(axis, abs(axis.y) < 0.9 ? vec3(0.0, 1.0, 0.0) : vec3(1.0, 0.0, 0.0)));
				vec3 forward = cross(axis, side);
				float along = atan(dot(p, forward), dot(p, side));
				twist_shade = 0.5 + 0.5 * sin(along * twist_frequency + (across / width) * 2.5);
				surface_height = layer * 0.25 + sqrt(profile) * 0.12;
				strand_tint = 0.85 + 0.3 * hash11(fi + 31.0);
			}
		}
	}

	bool on_strand = top_layer >= 0.0;
	float height = on_strand ? surface_height : 0.0;

	// Bump from screen-space derivatives of the height field.
	vec3 sigma_x = dFdx(VERTEX);
	vec3 sigma_y = dFdy(VERTEX);
	vec3 r1 = cross(sigma_y, NORMAL);
	vec3 r2 = cross(NORMAL, sigma_x);
	float determinant = dot(sigma_x, r1);
	vec2 height_gradient = clamp(vec2(dFdx(height), dFdy(height)), -0.04, 0.04);
	vec3 gradient = sign(determinant) * (height_gradient.x * r1 + height_gradient.y * r2);
	NORMAL = normalize(abs(determinant) * NORMAL - bump_strength * gradient * 60.0);

	float hair = step(0.94, hash31(floor(p * 170.0))) * 0.35;
	vec3 base = on_strand
		? yarn_color.rgb * mix(0.65, 1.1, twist_shade) * strand_tint
		: yarn_color.rgb * 0.55;
	float fresnel = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.0);
	ALBEDO = base + hair * yarn_color.rgb;
	ROUGHNESS = 1.0;
	SPECULAR = 0.15;
	EMISSION = yarn_color.rgb * fresnel * fuzz_strength;
}
