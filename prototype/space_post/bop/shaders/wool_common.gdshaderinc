// Wool shared by the knitted look: noise, the stage cast, wool's light, and the felt finish for the stuffed-felt
// parts sewn onto a knitted body (Earth's clouds, the Sun's rays): matte, mottled by fibre tufts.
uniform float wool_mottle : hint_range(0.0, 0.5) = 0.10;
uniform float wool_drift : hint_range(0.0, 1.0) = 0.7;  // large soft areas of a lighter shade of the wool
uniform float wool_value : hint_range(0.3, 1.0) = 0.72;  // headroom so the tips can be lighter than the colour
uniform float wool_bump : hint_range(0.0, 0.2) = 0.012;
uniform float wool_sheen : hint_range(0.0, 2.0) = 0.5;

float wool_hash(vec3 p) {
	p = fract(p * 0.3183099 + 0.1);
	p *= 17.0;
	return fract(p.x * p.y * p.z * (p.x + p.y + p.z));
}

float wool_noise(vec3 p) {
	vec3 i = floor(p);
	vec3 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(mix(wool_hash(i), wool_hash(i + vec3(1, 0, 0)), f.x),
			mix(wool_hash(i + vec3(0, 1, 0)), wool_hash(i + vec3(1, 1, 0)), f.x), f.y),
		mix(mix(wool_hash(i + vec3(0, 0, 1)), wool_hash(i + vec3(1, 0, 1)), f.x),
			mix(wool_hash(i + vec3(0, 1, 1)), wool_hash(i + vec3(1, 1, 1)), f.x), f.y), f.z);
}

// Tufts: soft clumps a few percent of the globe across, over fine fibre grain.
float wool_tufts(vec3 p) {
	return wool_noise(p * 9.0) * 0.5 + wool_noise(p * 23.0) * 0.3 + wool_noise(p * 61.0) * 0.2;
}

// The stage's usual pink-purple cast and softness, which the soft lighting no longer gives: it keeps each
// planet's colour where the glossy look put it (Mars coral-red, not orange). Body and fuzz both take it.
vec3 wool_cast(vec3 colour) {
	float luma = dot(colour, vec3(0.299, 0.587, 0.114));
	return mix(vec3(luma), colour, 0.8) * vec3(1.0, 0.84, 1.08);
}

// Tuft relief, 0..1: clumps a dozen pixels across at hero size, each combed into wiggly fibre streaks.
float felt_relief(vec3 p) {
	vec3 warp = vec3(wool_noise(p * 24.0), wool_noise(p * 24.0 + 7.1), wool_noise(p * 24.0 + 13.7)) * 5.0;
	float streaks = wool_noise(p * 150.0 + warp) * 0.8 + wool_noise(p * 280.0 + warp * 1.6) * 0.2;
	float clumps = wool_noise(p * 26.0) * 0.6 + wool_noise(p * 60.0) * 0.4;
	return clamp(clumps * 0.78 + streaks * 0.22, 0.0, 1.0);
}

// Bump the normal by any height field (screen-space surface gradient); knit shares it.
vec3 wool_bump_normal(float height, vec3 vertex, vec3 normal) {
	vec3 sigma_x = dFdx(vertex);
	vec3 sigma_y = dFdy(vertex);
	vec3 r1 = cross(sigma_y, normal);
	vec3 r2 = cross(normal, sigma_x);
	float det = dot(sigma_x, r1);
	vec3 gradient = sign(det) * (dFdx(height) * r1 + dFdy(height) * r2);
	return normalize(abs(det) * normal - gradient);
}

// Bump the normal by the tuft relief, so the stage lights shade every clump (screen-space surface gradient).
vec3 felt_normal(vec3 p, vec3 vertex, vec3 normal) {
	return wool_bump_normal(felt_relief(p) * wool_bump, vertex, normal);
}

// Wool's light: darker towards the outline, a soft sheen where the fuzz catches the light, side-lit tufts.
void wool_light(vec3 normal, vec3 view, inout vec3 albedo, inout vec3 emission) {
	float facing = clamp(dot(normal, view), 0.0, 1.0);
	albedo *= mix(0.6, 1.0, smoothstep(0.0, 0.75, facing));
	emission += albedo * pow(1.0 - facing, 7.0) * wool_sheen * 0.9;
	float lit = dot(normal, normalize(vec3(-0.4, 0.6, 0.7)));
	albedo *= mix(0.32, 1.05, smoothstep(-0.3, 0.95, lit));
}

void felt_finish(vec3 p, vec3 normal, vec3 view, inout vec3 albedo, inout vec3 emission) {
	float relief = felt_relief(p);
	// Light fibre tips, dark gaps between tufts, the tips a shade warmer, as wool catches the light.
	vec3 tip = albedo * vec3(1.1, 1.07, 1.03);
	vec3 gap = albedo * vec3(0.8, 0.76, 0.8);
	// The stage's usual pink-purple cast, which the soft lighting no longer gives: it keeps each planet's
	// colour where the glossy look put it (Mars coral-red, not orange).
	albedo = wool_cast(mix(gap, tip, smoothstep(0.15, 0.85, relief)) * wool_value);
	float drift = smoothstep(0.45, 0.75, wool_noise(p * 4.0) * 0.6 + wool_noise(p * 11.0) * 0.4);
	albedo = mix(albedo, albedo * 1.2, drift * wool_drift);  // a lighter shade of the same wool, never a new hue
	albedo *= 1.0 + (wool_tufts(p) - 0.5) * 2.0 * wool_mottle;
	wool_light(normal, view, albedo, emission);
}
