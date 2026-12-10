#version 330 // #
#ifndef GL_ES
# include <scoretoposteffect:shadertoy/fragment.glsl>
#endif

// Shadertoy Image pass starts here.
#ifdef GL_ES
precision highp int;
#endif

struct StpDisplayData {
	int score;
	ivec4 rgba;
	bool valid;
};

uvec3 stp_display_texel(int x) {
	return uvec3(round(texelFetch(iChannel0, ivec2(x, 0), 0).rgb * 255.0));
}

StpDisplayData stp_display_read() {
	if (any(notEqual(textureSize(iChannel0, 0), ivec2(4, 1)))) {
		// Sample data for a Shadertoy preview with no channel configured.
		return StpDisplayData(12345, ivec4(32, 128, 255, 255), true);
	}

	uvec3 header = stp_display_texel(0);
	if ((header.b & 128u) == 0u) return StpDisplayData(0, ivec4(0), false);

	// The capture pass validates the packet before writing the data texture.
	uvec3 upper = stp_display_texel(1);
	uint score = header.r | (header.g << 8u) | (upper.r << 16u) | (upper.g << 24u);
	ivec4 rgba = ivec4(ivec3(stp_display_texel(2)), int(stp_display_texel(3).r));
	return StpDisplayData(int(score), rgba, true);
}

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

int stp_display_cell(int row, int cell, StpDisplayData data) {
	if (row == 0) {
		if (data.valid) return cell < 5 ? stp_display_valid[cell] : stp_display_blank;
		return cell < 7 ? stp_display_invalid[cell] : stp_display_blank;
	}
	if (!data.valid) return stp_display_blank;

	switch (row) {
		case 1: return stp_display_score(cell, data.score);
		case 2: return stp_display_color(cell, data.rgba);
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
#ifdef GL_ES
		fragColor = vec4(0.0, 0.0, 0.0, 1.0);
		return;
#else
		discard;
#endif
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

	StpDisplayData data = stp_display_read();
	int glyph = stp_display_cell(row, q.x / 6, data);
	if (((stp_display_glyphs[glyph * 7 + y] >> (4 - x)) & 1) != 0) {
		vec4 statusColor = data.valid ? vec4(0.2, 1.0, 0.3, 1.0) : vec4(1.0, 0.2, 0.2, 1.0);
		fragColor = row == 0 ? statusColor : vec4(0.94, 0.98, 1.0, 1.0);
	}
}
