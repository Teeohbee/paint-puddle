shader_type spatial;
render_mode unshaded;
// flat_toon, fading along a tube (UV.x: 0 at the root, 1 at the tip) from the base colours to the tip colours.
uniform vec4 base_color : source_color = vec4(1.0, 0.8, 0.3, 1.0);
uniform vec4 shade_color : source_color = vec4(0.85, 0.6, 0.15, 1.0);
uniform vec4 tip_color : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform vec4 tip_shade_color : source_color = vec4(0.8, 0.85, 0.9, 1.0);
uniform float glow_energy = 1.15;

void fragment() {
	float lit = dot(NORMAL, normalize(vec3(-0.4, 0.6, 0.7)));
	float band = smoothstep(-0.12, -0.08, lit);
	float fade = smoothstep(0.05, 0.95, UV.x);
	vec3 base = mix(base_color.rgb, tip_color.rgb, fade);
	vec3 shade = mix(shade_color.rgb, tip_shade_color.rgb, fade);
	ALBEDO = mix(shade, base, band) * glow_energy;
}
