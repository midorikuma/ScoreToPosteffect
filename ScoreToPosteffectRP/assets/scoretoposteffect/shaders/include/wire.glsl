#ifndef STP_WIRE_GLSL
#define STP_WIRE_GLSL
#include <scoretoposteffect:codec.glsl>
// Independent four-bit slots; ZigZag sign is in the least significant bit.
// G=240+d implies d<=15; B=80+d identifies the V221 raw format.
bool stp_header_valid(uvec3 rgb) {
	return all(equal(rgb.gb, uvec2(240u, 80u) + rgb.rr));
}

// Read and validate one four-bit slot.
bool stp_digit(sampler2D t, int i, out uint d) {
	uvec3 rgb = stp_rgb8(texelFetch(t, ivec2(i, 0), 0).rgb);
	d = rgb.r;
	// G is the slot index. RGB8: 17*r fits in B only for r<=15.
	return all(equal(rgb.gb, uvec2(uint(i), 17u * d)));
}

bool stp_read_field(sampler2D t, int begin, int end, out uint value) {
	value = 0u;
	for (int i = end - 1; i >= begin; i--) {
		uint d;
		if (!stp_digit(t, i, d)) return false;
		value = (value << 4u) | d;
	}
	return true;
}

uvec4 stp_slots(sampler2D t, uint first) {
	uint m, rgba, tick;
	if (!stp_read_field(t, 1, 8, m)) return uvec4(0u);
	if (!stp_read_field(t, 8, 16, rgba)) return uvec4(0u);
	if (!stp_read_field(t, 16, 20, tick) || tick >= 24000u) return uvec4(0u);
	// Add the two nibble lanes in place. Any carry into the next byte
	// lands in its cleared low nibble and is discarded by the final mask.
	const uint low = 0x0f0f0f0fu;
	const uint high = 0xf0f0f0f0u;
	uint lo = rgba & low;
	rgba = lo | (((rgba & high) + (lo << 4u)) & high);
	m = (m << 4u) | first;
	return uvec4((m >> 1u) ^ (0u - (m & 1u)), rgba, tick, 1u);
}

// Shared raw decoder: callers classify the format before integer conversion.
uvec4 stp_raw(sampler2D t, int width, vec3 first_rgb) {
	if (width < 20) return uvec4(0u);
	uvec3 first = stp_rgb8(first_rgb);
	if (!stp_header_valid(first)) return uvec4(0u);
	return stp_slots(t, first.r);
}

uvec4 stp_held(sampler2D t, vec3 first_rgb) {
	uvec3 first = stp_rgb8(first_rgb);
	uvec3 a = stp_rgb8(texelFetch(t, ivec2(1, 0), 0).rgb);
	uint tick = ((first.b & 127u) << 8u) | a.b;
	if (tick >= 24000u) return uvec4(0u);
	uvec3 b = stp_rgb8(texelFetch(t, ivec2(2, 0), 0).rgb);
	uvec3 c = stp_rgb8(texelFetch(t, ivec2(3, 0), 0).rgb);
	uint score = first.r | (first.g << 8u) | (a.r << 16u) | (a.g << 24u);
	uint rgba = stp_uint24(b) | (c.r << 24u);
	uint crc = c.g | (c.b << 8u);
	uvec4 q = uvec4(score, rgba, tick, 1u);
	if (stp_crc(q) != crc) return uvec4(0u);
	return q;
}

// One format classifier for both consumers. Only the bridge accepts clear;
// only public readers accept held data. The raw path is identical.
uvec4 stp_read_packet(sampler2D t, bool capture) {
	ivec2 size = textureSize(t, 0);
	if (size.x < 4 || size.y < 1) return uvec4(0u);
	vec3 first = texelFetch(t, ivec2(0, 0), 0).rgb;
	if (first.b >= 0.5) return capture ? uvec4(0u) : stp_held(t, first);
	if (first.b >= 0.25) return stp_raw(t, size.x, first);
	if (!capture) return uvec4(0u);
	// Reuse the first sample; reject the clear pattern at the first mismatch.
	if (any(notEqual(first, stp_clear_rgb(0)))) return uvec4(0u);
	for (int i = 1; i < 4; i++) {
		if (any(notEqual(texelFetch(t, ivec2(i, 0), 0).rgb, stp_clear_rgb(i)))) return uvec4(0u);
	}
	return uvec4(0u, 0u, 0u, 2u);
}

// Public readers accept raw and held packets, never clear.
uvec4 stp_packet(sampler2D t) {
	return stp_read_packet(t, false);
}

// Bridge packet.w is 0 = no write, 1 = data, 2 = clear.
uvec4 stp_capture(sampler2D t) {
	return stp_read_packet(t, true);
}
#endif
