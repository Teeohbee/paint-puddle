shader_type spatial;
// Embroidery thread for a knitted body's stitched mouth and closed eyes: matte, with ply twist
// running diagonally round the thread.
uniform vec4 thread_color : source_color = vec4(0.26, 0.08, 0.12, 1.0);
uniform float twist_frequency = 60.0;  // twists per unit of the part's own length
varying vec3 local_position;

void vertex() {
	local_position = VERTEX;
}

void fragment() {
	float twist = sin(dot(local_position, normalize(vec3(1.0, 1.0, 0.4))) * twist_frequency);
	ALBEDO = thread_color.rgb * mix(0.55, 1.25, twist * 0.5 + 0.5);
	ROUGHNESS = 0.85;
	SPECULAR = 0.25;
	RIM = 0.4;
	RIM_TINT = 0.5;
}
