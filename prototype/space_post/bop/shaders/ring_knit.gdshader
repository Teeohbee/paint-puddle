shader_type spatial;
#include "res://prototype/space_post/bop/shaders/wool_common.gdshaderinc"
#include "res://prototype/space_post/bop/shaders/knit_common.gdshaderinc"
// A knitted ring: a flattened tube of stockinette bent into a hoop, its columns running round the ring as
// concentric ribs, stitches the same size as the body's. Radii in the torus mesh's own units.
uniform vec4 yarn_color : source_color = vec4(0.27, 0.91, 0.78, 1.0);
uniform float inner_radius = 1.35;
uniform float outer_radius = 1.65;
uniform float body_radius = 1.0;
uniform float thickness = 0.2;
varying vec3 local_position;

void vertex() {
	local_position = VERTEX;
}

void fragment() {
	vec3 v = local_position;
	float middle = 0.5 * (inner_radius + outer_radius);
	float half_width = 0.5 * (outer_radius - inner_radius);
	float across = clamp((length(v.xz) - middle) / half_width, -1.0, 1.0);  // -1 inner edge .. 1 outer edge
	// Columns: across the top, then back across the bottom, the same width as the body's at its equator.
	float column_length = TAU / knit_columns * body_radius;
	float columns_per_side = max(2.0, floor(2.0 * half_width / column_length + 0.5));
	float column = (v.y >= 0.0 ? across * 0.5 + 0.5 : 1.5 - across * 0.5) * columns_per_side;
	// Rows: round the hoop, as many as fit at the body's row height.
	float row_length = PI / knit_rows * body_radius;
	float rows = floor(TAU * middle / row_length + 0.5);
	float row = (atan(v.z, v.x) / TAU + 0.5) * rows;
	vec2 cell = vec2(column, row);
	vec3 p = v / body_radius;
	vec2 dx = dFdx(cell);
	vec2 dy = dFdy(cell);
	dx.y -= rows * round(dx.y / rows);  // the rows' count restarts once round the hoop
	dy.y -= rows * round(dy.y / rows);
	float relief = knit_relief_at(cell, dx, dy);
	// The ring's ribs are what say "knitted" from afar, and it has no decrease rows to comb: deepen them.
	relief = clamp(0.5 + (relief - 0.5) * 1.5, 0.0, 1.0);
	NORMAL = wool_bump_normal(relief * knit_bump * body_radius, VERTEX, NORMAL);
	vec3 colour = yarn_color.rgb;
	vec3 emission = vec3(0.0);
	knit_shade(relief, p, NORMAL, VIEW, colour, emission);
	ALBEDO = colour;
	EMISSION = emission;
	ROUGHNESS = 1.0;
	SPECULAR = 0.15;
	RIM = 0.6;
	RIM_TINT = 0.8;
}
