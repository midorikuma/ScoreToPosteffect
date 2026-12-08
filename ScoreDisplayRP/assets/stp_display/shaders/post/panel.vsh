#version 330
#extension GL_ARB_separate_shader_objects : require
uniform sampler2D InSampler;
layout(std140) uniform SamplerInfo {
	vec2 OutSize;
	vec2 InSize;
};
#include <scoretoposteffect:codec.glsl>
#include <scoretoposteffect:position.glsl>
layout(location = 0) flat out uvec4 Rows[4];
layout(location = 4) flat out ivec4 Panel;
layout(location = 5) flat out uint Valid;
const uint Blank = 18u;
void put(inout uvec4 r, inout uint k, uint g) {
	uint lane = k >> 2u;
	uint shift = (k & 3u) * 8u;
	r[lane] = (r[lane] & ~(255u << shift)) | (g << shift);
	k++;
}

void dec(inout uvec4 r, inout uint k, uint n) {
	uint d[10];
	uint count = 0u;
	do {
		d[count++] = n % 10u;
		n /= 10u;
	} while (n != 0u);
	while (count > 0u) put(r, k, d[--count]);
}

void main() {
	// 16 cells x 6, 4 rows x 9, plus two-pixel margins.
	const ivec2 logical = ivec2(100, 39);
	ivec2 size = ivec2(OutSize);
	int scale = max(1, min(4, min(size.x / 320, size.y / 240)));
	scale = max(1, min(scale, min((size.x - 12) / logical.x, (size.y - 12) / logical.y)));
	ivec2 extent = logical * scale;
	Panel = ivec4(6, size.y - 6 - extent.y, scale, extent.y);
	gl_Position = stp_position((vec2(Panel.xy) + stp_corner() * vec2(extent)) / OutSize * 2.0 - 1.0);
	if (size.x < extent.x + 12 || size.y < extent.y + 12) {
		gl_Position = stp_position(vec2(2));
		return;
	}
	// A PostPass draws one triangle; either vertex 0 or 2 may provoke flat outputs.
	if (gl_VertexIndex == 1) return;

	for (int i = 0; i < 4; i++) Rows[i] = uvec4(0x12121212u);
	uvec3 b = stp_rgb8(texelFetch(InSampler, ivec2(1, 0), 0).rgb);
	Valid = b.g;
	uint k = 0u;
	if (Valid == 0u) {
		put(Rows[0], k, 25u);
		put(Rows[0], k, 26u);
	}
	put(Rows[0], k, 24u);
	put(Rows[0], k, 10u);
	put(Rows[0], k, 27u);
	put(Rows[0], k, 25u);
	put(Rows[0], k, 13u);
	if (Valid != 0u) {
		uvec3 a = stp_rgb8(texelFetch(InSampler, ivec2(0, 0), 0).rgb);
		uvec3 col = stp_rgb8(texelFetch(InSampler, ivec2(2, 0), 0).rgb);
		uvec3 d = stp_rgb8(texelFetch(InSampler, ivec2(3, 0), 0).rgb);
		uint s = stp_uint24(a) | (b.r << 24u);
		k = 0u;
		put(Rows[1], k, 20u);
		put(Rows[1], k, 17u);
		put(Rows[1], k, Blank);
		if ((s & 0x80000000u) != 0u) {
			put(Rows[1], k, 16u);
			s = 0u - s;
		}
		dec(Rows[1], k, s);
		k = 0u;
		put(Rows[2], k, 21u);
		put(Rows[2], k, 22u);
		put(Rows[2], k, 11u);
		put(Rows[2], k, 10u);
		put(Rows[2], k, 17u);
		put(Rows[2], k, Blank);
		uvec4 rgba = uvec4(col, d.r);
		for (int i = 0; i < 4; i++) {
			put(Rows[2], k, rgba[i] >> 4u);
			put(Rows[2], k, rgba[i] & 15u);
		}
		uint ds = d.g | (d.b << 8u);
		k = 0u;
		put(Rows[3], k, 23u);
		put(Rows[3], k, 17u);
		put(Rows[3], k, Blank);
		dec(Rows[3], k, ds / 10u);
		put(Rows[3], k, 19u);
		put(Rows[3], k, ds % 10u);
		put(Rows[3], k, Blank);
		put(Rows[3], k, 20u);
	}
}
