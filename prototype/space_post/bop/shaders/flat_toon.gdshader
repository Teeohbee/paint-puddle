shader_type spatial;
render_mode unshaded;
// Flat, 2D-looking toy: two crisp tones from a fixed fake light, no gloss.
uniform vec4 base_color : source_color = vec4(1.0, 0.8, 0.3, 1.0);
uniform vec4 shade_color : source_color = vec4(0.85, 0.6, 0.15, 1.0);
uniform float glow_energy = 1.15;

void fragment() {
	float lit = dot(NORMAL, normalize(vec3(-0.4, 0.6, 0.7)));
	float band = smoothstep(-0.12, -0.08, lit);
	ALBEDO = mix(shade_color.rgb, base_color.rgb, band) * glow_energy;
}
