// Shared toy finish: a soft light-to-dark gradient over the flat pattern, plus a
// warm/cool rim glow that echoes the stage rim lights. Patterns stay flat; depth
// comes from lighting, not geometry.
uniform float toy_rim_strength : hint_range(0.0, 2.0) = 0.7;
uniform float toy_rim_power : hint_range(0.5, 8.0) = 3.0;
uniform vec4 toy_rim_warm : source_color = vec4(1.0, 0.6, 0.78, 1.0);
uniform vec4 toy_rim_cool : source_color = vec4(0.5, 0.85, 1.0, 1.0);
uniform float toy_shade_strength : hint_range(0.0, 1.0) = 0.28;

void toy_finish(vec3 normal, vec3 view, inout vec3 albedo, inout vec3 emission) {
	float facing = clamp(dot(normal, view), 0.0, 1.0);
	float fresnel = pow(1.0 - facing, toy_rim_power);
	vec3 rim_tint = mix(toy_rim_warm.rgb, toy_rim_cool.rgb, clamp(normal.x * 0.5 + 0.5, 0.0, 1.0));
	emission += rim_tint * fresnel * toy_rim_strength;
	float lit = dot(normal, normalize(vec3(-0.4, 0.6, 0.7)));
	albedo *= mix(1.0 - toy_shade_strength, 1.0, smoothstep(-0.7, 0.8, lit));
}

// Crisp anti-aliased threshold of a soft field: one bold edge, a screen pixel wide.
float crisp(float field, float level) {
	float w = fwidth(field);
	return smoothstep(level - w, level + w, field);
}
