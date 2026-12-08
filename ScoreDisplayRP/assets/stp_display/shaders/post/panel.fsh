#version 330
#extension GL_ARB_separate_shader_objects : require
layout(location = 0) flat in uvec4 Rows[4];
layout(location = 4) flat in ivec4 Panel;
layout(location = 5) flat in uint Valid;
layout(location = 0) out vec4 fragColor;
const int Glyph[196] = int[196](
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
void main() {
	ivec2 p = ivec2(gl_FragCoord.xy);
	if (p.y == 0 && p.x < 20) discard;
	ivec2 local = p - Panel.xy;
	if (any(lessThan(local, ivec2(0))) || local.x >= 100 * Panel.z || local.y >= Panel.w) discard;
	local.y = Panel.w - 1 - local.y;
	ivec2 q = local / Panel.z;
	bool border = q.x == 0 || q.y == 0 || q.x == 99 || q.y == 38;
	fragColor = border ? vec4(0.24, 0.31, 0.36, 1) : vec4(0.035, 0.047, 0.059, 1);
	q -= ivec2(2, 2);
	if (q.x < 0 || q.y < 0 || q.x >= 96 || q.y >= 36) return;
	int row = q.y / 9;
	int y = q.y % 9;
	int cell = q.x / 6;
	int x = q.x % 6;
	if (x >= 5 || y >= 7) return;
	uint g = (Rows[row][cell / 4] >> uint((cell % 4) * 8)) & 255u;
	if (((Glyph[int(g) * 7 + y] >> (4 - x)) & 1) != 0) {
		fragColor = row == 0 ? (Valid != 0u ? vec4(0.2, 1, 0.3, 1) : vec4(1, 0.2, 0.2, 1)) : vec4(0.94, 0.98, 1, 1);
	}
}
