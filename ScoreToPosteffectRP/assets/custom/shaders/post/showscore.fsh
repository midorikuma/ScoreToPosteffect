#version 330 // #
#ifndef GL_ES
#define SHADERTOY
# include <zstp:score.glsl>
#endif

const int stp_display_glyphs[196] = int[196](
	14, 17, 19, 21, 25, 17, 14,
	4, 12, 4, 4, 4, 4, 14,
	14, 17, 1, 2, 4, 8, 31,
	30, 1, 1, 14, 1, 1, 30,
	2, 6, 10, 18, 31, 2, 2,
	31, 16, 16, 30, 1, 1, 30,
	14, 16, 16, 30, 17, 17, 14,
	31, 1, 2, 4, 8, 8, 8,
	14, 17, 17, 14, 17, 17, 14,
	14, 17, 17, 15, 1, 1, 14,
	14, 17, 17, 31, 17, 17, 17,
	30, 17, 17, 30, 17, 17, 30,
	14, 17, 16, 16, 16, 17, 14,
	30, 17, 17, 17, 17, 17, 30,
	31, 16, 16, 30, 16, 16, 31,
	31, 16, 16, 30, 16, 16, 16,
	0, 0, 0, 31, 0, 0, 0,
	0, 4, 4, 0, 4, 4, 0,
	0, 0, 0, 0, 0, 0, 0,
	0, 0, 0, 0, 0, 4, 4,
	15, 16, 16, 14, 1, 1, 30,
	30, 17, 17, 30, 20, 18, 17,
	14, 17, 16, 23, 17, 17, 15,
	31, 4, 4, 4, 4, 4, 4,
	17, 17, 17, 17, 17, 10, 4,
	14, 4, 4, 4, 4, 4, 14,
	17, 25, 25, 21, 19, 19, 17,
	16, 16, 16, 16, 16, 16, 31
);

const int stp_display_blank = 18;
const int stp_display_valid[5] = int[5](24, 10, 27, 25, 13);
const int stp_display_invalid[7] = int[7](25, 26, 24, 10, 27, 25, 13);
const int stp_display_rgba[5] = int[5](21, 22, 11, 10, 17);
const uint stp_display_powers[10] = uint[10](
	1u, 10u, 100u, 1000u, 10000u, 100000u, 1000000u, 10000000u, 100000000u, 1000000000u
);

int stp_display_length(uint number) {
	int digits = 1;
	while (digits < 10 && number >= stp_display_powers[digits]) ++digits;
	return digits;
}

int stp_display_digit(uint number, int digits, int index) {
	return int(number / stp_display_powers[digits - index - 1] % 10u);
}

int stp_display_score(int cell, int score) {
	if (cell == 0) return 20;
	if (cell == 1) return 17;
	if (cell == 2) return stp_display_blank;

	int index = cell - 3;
	uint number = uint(score);
	if (score < 0) {
		if (index == 0) return 16;
		--index;
		number = 0u - number;
	}

	int digits = stp_display_length(number);
	return index < digits ? stp_display_digit(number, digits, index) : stp_display_blank;
}

int stp_display_color(int cell, ivec4 rgba) {
	if (cell < 5) return stp_display_rgba[cell];
	if (cell == 5) return stp_display_blank;
	int index = cell - 6;
	if (index >= 8) return stp_display_blank;

	int channel = rgba[index / 2];
	int shift = index % 2 == 0 ? 4 : 0;
	return (channel >> shift) & 15;
}

int stp_display_time(int cell) {
	if (cell == 0) return 23;
	if (cell == 1) return 17;
	if (cell == 2) return stp_display_blank;

	uint tenths = uint(clamp(iTime * 10.0, 0.0, 11999.0));
	uint seconds = tenths / 10u;
	int digits = stp_display_length(seconds);
	int index = cell - 3;
	if (index < digits) return stp_display_digit(seconds, digits, index);

	switch (index - digits) {
		case 0: return 19;
		case 1: return int(tenths % 10u);
		case 3: return 20;
		default: return stp_display_blank;
	}
}

int stp_display_cell(int row, int cell, int score, ivec4 rgba, bool valid) {
	if (row == 0) {
		if (valid) return cell < 5 ? stp_display_valid[cell] : stp_display_blank;
		return cell < 7 ? stp_display_invalid[cell] : stp_display_blank;
	}
	if (!valid) return stp_display_blank;

	switch (row) {
		case 1: return stp_display_score(cell, score);
		case 2: return stp_display_color(cell, rgba);
		default: return stp_display_time(cell);
	}
}

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
	const ivec2 logicalSize = ivec2(100, 39);
	ivec2 size = ivec2(iResolution.xy);
	int scale = clamp(min(size.x / 320, size.y / 240), 1, 4);
	scale = max(1, min(scale, min((size.x - 12) / logicalSize.x, (size.y - 12) / logicalSize.y)));
	ivec2 extent = logicalSize * scale;
	ivec2 local = ivec2(fragCoord) - ivec2(6, size.y - 6 - extent.y);
	if (any(lessThan(size, extent + 12)) ||
	    any(lessThan(local, ivec2(0))) || any(greaterThanEqual(local, extent))) {
		fragColor = vec4(0.0);
		return;
	}
	local.y = extent.y - 1 - local.y;
	ivec2 q = local / scale;

	bool border = q.x == 0 || q.y == 0 || q.x == 99 || q.y == 38;
	fragColor = border ? vec4(0.24, 0.31, 0.36, 1.0) : vec4(0.035, 0.047, 0.059, 1.0);
	q -= ivec2(2);
	if (any(lessThan(q, ivec2(0))) || any(greaterThanEqual(q, ivec2(96, 36)))) return;

	int row = q.y / 9;
	int x = q.x % 6;
	int y = q.y % 9;
	if (x >= 5 || y >= 7) return;

	bool valid = iSampleRate != 0.0 || any(notEqual(iMouse, vec4(0.0))) || iTime > 0.0;
	int glyph = stp_display_cell(row, q.x / 6, int(iSampleRate), ivec4(iMouse), valid);
	if (((stp_display_glyphs[glyph * 7 + y] >> (4 - x)) & 1) != 0) {
		vec4 statusColor = valid ? vec4(0.2, 1.0, 0.3, 1.0) : vec4(1.0, 0.2, 0.2, 1.0);
		fragColor = row == 0 ? statusColor : vec4(0.94, 0.98, 1.0, 1.0);
	}
}
