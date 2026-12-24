shader_type canvas_item;
// One clump of hedge. INSTANCE_CUSTOM: when it grows (0 to 1 across the maze), its centre as a share of the
// screen, and its radius. Moving the clumps here keeps a whole maze of hedge to three draws.

uniform float grown = 1.0;
uniform vec2 blob_position = vec2(-1000.0);
uniform float blob_reach = 60.0;
uniform float blob_stir = 0.0;

const float GROWING_SHARE = 0.35;

void vertex() {
	vec2 centre = INSTANCE_CUSTOM.yz * vec2(1920.0, 1080.0);
	float radius = INSTANCE_CUSTOM.w;
	float up = clamp((grown - INSTANCE_CUSTOM.x * (1.0 - GROWING_SHARE)) / GROWING_SHARE, 0.0, 1.0);
	float past = up - 1.0;
	float pop = 1.0 + 2.7 * past * past * past + 1.7 * past * past;
	float phase = centre.x * 0.031 + centre.y * 0.047;
	float breathe = 1.0 + 0.025 * sin(TIME * 1.6 + phase);
	vec2 away = centre - blob_position;
	float near = smoothstep(blob_reach, blob_reach * 0.35, length(away)) * blob_stir;
	float shiver = sin(TIME * 26.0 + phase * 9.0) * near;
	VERTEX *= pop * breathe * (1.0 + 0.1 * near);
	VERTEX += (normalize(away + vec2(0.001)) * near * 0.16 + vec2(shiver, -shiver) * 0.07);
}
