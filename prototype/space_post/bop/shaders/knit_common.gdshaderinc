// Knit finish: stockinette, columns of V stitches running pole to pole, as on a knitted toy ball.
// Include after wool_common (it shares the wool's cast, grain and lighting). A planet keeps its toy pattern,
// edges and all: knit_finish works it in yarn, freer than real knitting could.
uniform float knit_columns = 72.0;   // stitches round the equator; halved near the poles, as a knitter decreases
uniform float knit_rows = 54.0;       // stitch rows pole to pole
uniform float knit_bump = 0.0;  // the ring's bump from the photo: low, yarn is soft
uniform float knit_depth = 0.45;  // how far each stitch's legs stand proud, as a share of a stitch: they catch the light on top
uniform float knit_outline = 0.1;  // how far in from the outline the dips between stitches are cut away, as facing
uniform float knit_sheen = 0.4;  // share of wool's edge sheen yarn keeps
uniform float knit_wander_amount = 0.3;  // how far columns and rows drift from true, in stitches
uniform float knit_irregular = 0.15;  // how much one stitch differs from the next in size, lean and place
uniform float knit_occlusion = 0.6;  // brightness deep between the legs, where the yarn shades itself
uniform float knit_form = 1.0;  // 0..1: stitches sink into the shade on the dark side, which falls deeper, so the ball reads round
// The yarn itself: a photo of real stockinette, greyscale, rolled so its stitches sit on our cells (column
// centres at half-columns, leg centres at half-rows). Made by tools/make_knit_yarn.py; Planet sets it.
uniform sampler2D knit_yarn : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
const vec2 KNIT_YARN_STITCHES = vec2(139.0, 153.0);  // columns and rows in one tile of the photo

// Decrease level at this latitude, unrounded: each whole step halves the columns.
float knit_level(float latitude) {
	return clamp(-log2(max(cos(latitude), 0.03)) + 0.4, 0.0, 4.999);
}

// Columns at this latitude: 160 round the middle, 80, 40... towards the poles, so stitches stay stitch-shaped.
float knit_columns_at(float latitude) {
	return knit_columns / exp2(floor(knit_level(latitude)));
}

// Stray hairs lying over the yarn, 0..1: long, thin curls (contour lines of a slowly warped noise field),
// about a pixel wide, over part of the surface; faded only where they would crowd closer than a few pixels.
float knit_hairs(vec3 p) {
	vec3 warp = vec3(wool_noise(p * 5.0), wool_noise(p * 5.0 + 5.3), wool_noise(p * 5.0 + 9.1)) * 1.5;
	float hairs = 0.0;
	for (int layer = 0; layer < 4; layer++) {
		float n = wool_noise(p * (26.0 + 11.0 * float(layer)) + warp + float(layer) * 17.0);
		float width = fwidth(n);
		float line = (1.0 - smoothstep(0.0, width * 1.2, abs(n - 0.5))) * (1.0 - smoothstep(0.12, 0.25, width));
		// Break each curl into short arcs: a hair, not an outline.
		float arcs = smoothstep(0.45, 0.6, wool_noise(p * (24.0 + 8.0 * float(layer)) + float(layer) * 7.7));
		float patch = smoothstep(0.35, 0.65, wool_noise(p * 4.0 + float(layer) * 31.0)) * arcs;
		hairs = max(hairs, line * patch);
	}
	return hairs;
}

// The yarn's brightness, 0..1, at cell (stitch coordinates), given how far cell moves per pixel across
// (dx) and down (dy) the screen: the photo's mipmaps blur whole stitches away as they shrink, so the knit
// fades to soft columns, then plain wool, without shimmering.
float knit_relief_at(vec2 cell, vec2 dx, vec2 dy) {
	vec2 scale = vec2(1.0, -1.0) / KNIT_YARN_STITCHES;  // the photo's rows run down, ours up: V's point down
	float yarn = textureGrad(knit_yarn, cell * scale, dx * scale, dy * scale).r;
	// Crisper legs and deeper grooves between columns than the photo's soft fleece, so the columns carry the
	// pattern, as on a hand-knitted toy. Only while a stitch is big enough to show them: smaller, the mipmaps
	// have already blurred it to soft ribs.
	float column_px = 1.0 / max(length(vec2(dx.x, dy.x)), 1e-4);
	float near = smoothstep(3.0, 6.0, column_px);
	float column = 0.5 - 0.5 * cos(TAU * cell.x);
	return mix(yarn, smoothstep(0.1, 0.9, yarn), 0.5 * near) * mix(1.0, mix(0.6, 1.0, column), near);
}

// The latitude of the middle of p's row.
float knit_row_latitude(vec3 p) {
	float row = (asin(clamp(p.y, -1.0, 1.0)) / PI + 0.5) * knit_rows;
	return ((floor(row) + 0.5) / knit_rows - 0.5) * PI;
}

// Hand-knitted unevenness, in stitches: columns lean and wander and rows rise and fall a little, slowly
// across the ball, as tension drifts from row to row.
vec2 knit_wander(vec3 p) {
	return vec2(wool_noise(p * 2.3 + vec3(3.1)) - 0.5, wool_noise(p * 2.3 + vec3(8.7)) - 0.5) * 2.0 * knit_wander_amount;
}

// p's stitch coordinates with this many columns round: whole numbers at the column grooves and row bottoms.
vec2 knit_cell(vec3 p, float columns) {
	float latitude = asin(clamp(p.y, -1.0, 1.0));
	return vec2((atan(p.x, p.z) / TAU + 0.5) * columns, (latitude / PI + 0.5) * knit_rows) + knit_wander(p);
}

// Relief of p knitted with this many columns round. Within each decrease band the photo simply repeats
// round the planet: its one join is a column groove at the back.
float knit_relief_columns(vec3 p, float columns) {
	float latitude = asin(clamp(p.y, -1.0, 1.0));
	float longitude = atan(p.x, p.z);
	vec2 cell = knit_cell(p, columns);
	vec2 turn = vec2(dFdx(longitude), dFdy(longitude));
	turn -= TAU * round(turn / TAU);  // longitude jumps a whole turn at the back: not a change in size
	vec2 rise = vec2(dFdx(cell.y), dFdy(cell.y));
	return knit_relief_at(cell, vec2(turn.x / TAU * columns, rise.x), vec2(turn.y / TAU * columns, rise.y));
}

// The rows just below a decrease ease from the wider count to the narrower, so the decrease reads as a soft
// ridge of paired stitches, not a seam.
float knit_relief(vec3 p) {
	float level = knit_level(knit_row_latitude(p));
	float columns = knit_columns / exp2(floor(level));
	float relief = knit_relief_columns(p, columns);
	float below = floor(level) < 4.0 ? smoothstep(0.75, 1.0, fract(level)) : 0.0;  // approaching the next decrease
	float above = floor(level) > 0.0 ? 1.0 - smoothstep(0.0, 0.25, fract(level)) : 0.0;  // just past the last one
	if (below > 0.0) {
		relief = mix(relief, knit_relief_columns(p, columns * 0.5), below * 0.5);
	} else if (above > 0.0) {
		relief = mix(relief, knit_relief_columns(p, columns * 2.0), above * 0.5);
	}
	return relief;
}

// Yarn colour, light and hairs, given the yarn's relief.
// stitch_normal is normal tilted by the stitch under p and height its yarn's height (1 on a leg's crest): they shade
// each stitch locally, softly, as wool scatters light; the ball's own light and shade follow the smooth normal.
void knit_shade_lit(float relief, vec3 p, vec3 normal, vec3 stitch_normal, float height, vec3 view,
		inout vec3 albedo, inout vec3 emission) {
	float overhead = dot(normal, normalize(vec3(-0.2, 0.8, 0.55)));
	float lit = smoothstep(-0.35, 0.85, overhead);
	relief = mix(relief, mix(0.45, relief, lit), knit_form);
	// Each stitch a touch lighter or darker, as yarn tension varies; deep shade in the grooves, deeper
	// towards the outline, where the light skims across the stitches.
	// Heathered yarn: lighter and darker fibres spun together, mottling across a few stitches.
	float tension = 1.0 + (wool_noise(p * 37.0 + 3.7) - 0.5) * 0.11 + (wool_noise(p * 90.0 + 1.9) - 0.5) * 0.1;
	float facing = clamp(dot(normal, view), 0.0, 1.0);
	float groove = mix(0.36, 0.5, smoothstep(0.1, 0.7, facing));
	// Shade between stitches deepens the yarn's own colour (yellow goes amber, not olive).
	vec3 deep = albedo * mix(albedo, vec3(1.0), 0.65) * groove;
	vec3 yarn = mix(deep, albedo * 1.06, relief) * tension * 0.9;
	// Stray hairs catch the light: pale, a little see-through.
	yarn = mix(yarn, yarn * 1.3 + vec3(0.1), max(knit_hairs(p), knit_hairs(p * 1.6 + vec3(4.0))) * 0.5);  // the same yarn, catching the light
	yarn *= 1.0 - knit_hairs(p * 1.17 + vec3(11.0)) * 0.1;  // and a few in shadow, lying deeper in the knit
	// A third of the full stage cast: more pulls yellow yarn orange.
	albedo = mix(yarn, wool_cast(yarn), 0.3);
	vec3 glow = emission;
	wool_light(normal, view, albedo, emission);
	emission = glow + (emission - glow) * knit_sheen;  // yarn's edge sheen: softer than the full wool sheen, so no lit rim
	// A soft light from above, as on a hanging knitted toy: the underside falls into shade, so it reads round.
	albedo *= mix(mix(0.5, 0.3, knit_form), 1.08 + 0.06 * knit_form, lit);
	// Each stitch: lit on the side facing the light, shaded on the far side, wrapped softly; the dips between
	// legs and rows lie in their own shade.
	vec3 light = normalize(vec3(-0.4, 0.6, 0.7));
	float stitch_light = dot(stitch_normal, light) - dot(normal, light);
	albedo *= clamp(1.0 + 0.8 * stitch_light, 0.55, 1.35) * mix(knit_occlusion, 1.0, height);
}

void knit_shade(float relief, vec3 p, vec3 normal, vec3 view, inout vec3 albedo, inout vec3 emission) {
	knit_shade_lit(relief, p, normal, normal, 1.0, view, albedo, emission);
}

// Height of the yarn, 0..1, at cell: each stitch two plump legs leaning out from the bottom of the V, overlapping
// the rows above and below. A smooth shape, so its slopes light each stitch without the photo's fibre noise.
float knit_leg_height(vec2 cell) {
	vec2 f = fract(cell);
	float h = 0.0;
	for (int k = -1; k <= 1; k++) {
		for (int side = -1; side <= 1; side += 2) {
			// Each leg its own: a touch bigger or smaller, leaning more or less, sitting a little off centre.
			vec3 id = vec3(floor(cell.x), floor(cell.y) + float(k), float(side));
			float size = 1.0 + (wool_hash(id) - 0.5) * 2.0 * knit_irregular;
			float lean = 0.42 + (wool_hash(id + vec3(17.0)) - 0.5) * 2.0 * knit_irregular;
			vec2 shift = (vec2(wool_hash(id + vec3(31.0)), wool_hash(id + vec3(47.0))) - 0.5) * 0.5 * knit_irregular;
			vec2 d = vec2(f.x - 0.5 - 0.23 * float(side), f.y + float(k) - 0.5) - shift;
			vec2 axis = normalize(vec2(lean * float(side), 0.91));  // the leg's long axis: tops lean outwards
			vec2 e = vec2(dot(d, axis), dot(d, vec2(axis.y, -axis.x))) / (vec2(0.62, 0.26) * size);
			h = max(h, smoothstep(1.0, 0.0, dot(e, e)) * mix(1.0, size, 0.5));  // a soft, fluffy rise, not a hard-edged pillow
		}
	}
	return h;
}

// The yarn's height, 0..1, at p on the sphere: 1 on a leg's crest.
float knit_height(vec3 p) {
	return knit_leg_height(knit_cell(p, knit_columns_at(knit_row_latitude(p))));
}

// The smooth normal tilted by the stitches' legs, and the yarn's height there; both fade to flat (normal, 1) as
// stitches shrink below a few pixels.
vec3 knit_stitch_normal(vec3 p, vec3 normal, mat3 to_view, out float height) {
	vec2 cell = knit_cell(p, knit_columns_at(knit_row_latitude(p)));
	const float STEP = 0.03;
	vec2 slope = vec2(knit_leg_height(cell + vec2(STEP, 0.0)) - knit_leg_height(cell - vec2(STEP, 0.0)),
		knit_leg_height(cell + vec2(0.0, STEP)) - knit_leg_height(cell - vec2(0.0, STEP))) / (2.0 * STEP);
	float column_px = 1.0 / max(length(vec2(dFdx(cell.y), dFdy(cell.y))), 1e-4);
	float near = smoothstep(3.0, 8.0, column_px);
	height = mix(1.0, knit_leg_height(cell), near);
	slope *= knit_depth * near;
	vec3 east = normalize(vec3(p.z, 0.0, -p.x) + vec3(1e-5, 0.0, 0.0));
	vec3 north = cross(p, east);
	return normalize(to_view * normalize(p - slope.x * east - slope.y * north));
}

// Shades a knitted body; true where p should be cut away: right at the outline, the dips between legs and rows
// fall behind the crests, so the outline is a row of stitches, not a circle.
bool knit_finish(vec3 p, vec3 normal, vec3 view, mat3 to_view, inout vec3 albedo, inout vec3 emission) {
	float height;
	vec3 stitch_normal = knit_stitch_normal(p, normal, to_view, height);
	knit_shade_lit(knit_relief(p), p, normal, stitch_normal, height, view, albedo, emission);
	return dot(normal, view) < knit_outline * (1.0 - height);
}
