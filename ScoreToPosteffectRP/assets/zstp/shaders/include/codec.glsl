#ifndef STP_CODEC_GLSL
#define STP_CODEC_GLSL
// Contract: RGB from RGBA8_UNORM targets (normalized [0,1]).
// For an 8-bit UNORM sample k/255, k <= (k/255)*255.5 < k+1.
// The minimum positive margin is 1/510, far larger than float32 error.
uvec3 stp_rgb8(vec3 c) {
	return uvec3(c * 255.5);
}

// Inverse of stp_rgb24 for integer RGB8 samples (R is least significant).
uint stp_uint24(uvec3 rgb) {
	return rgb.r | (rgb.g << 8u) | (rgb.b << 16u);
}

vec3 stp_rgb24(uint v) {
	return vec3(uvec3(v, v >> 8u, v >> 16u) & 255u) / 255.0;
}

vec4 stp_rgba24(uint v) {
	return vec4(stp_rgb24(v), 1.0);
}

// CRC16/CCITT-FALSE, MSB-first, 5 halfwords (10 bytes).
// Polynomial division of x * X^16 by X^16 + X^12 + X^5 + 1.
// Quotient q satisfies q = x ^ (q>>4) ^ (q>>11) for 16-bit x.
uint stp_crc16(uint crc, uint word) {
	uint x = (crc ^ word) & 65535u;
	uint q = x ^ (x >> 4u);
	q ^= q >> 8u;
	q ^= x >> 11u;
	return ((q << 12u) ^ (q << 5u) ^ q) & 65535u;
}

// Full 32-bit quotient: (1+S^4+S^11+S^16)^-1 over GF(2), S = right shift.
// Intermediate state: only the low 16 bits are significant. The next
// left shift or halfword input mask discards all other bits.
uint stp_crc_word(uint crc, uint word) {
	uint x = (crc << 16u) ^ word;
	uint q = x ^ (x >> 4u) ^ (x >> 11u) ^ (x >> 16u);
	q ^= (q >> 8u) ^ (q >> 22u);
	q ^= q >> 16u;
	return (q << 12u) ^ (q << 5u) ^ q;
}

uint stp_crc(uvec4 p) {
	return stp_crc16(stp_crc_word(stp_crc_word(65535u, p.x), p.y), p.z);
}

// Only the low 24 bits of each word are consumed by stp_rgb24.
// Word 0 retains an exact 24-bit header, including the valid marker.
uvec4 stp_pack_rgb(uvec4 p) {
	// Pixel 0: Score low 16, Time high 7 + marker.
	// Pixel 1: Score high 16, Time low 8.
	// Pixel 2: RGB; pixel 3: A and CRC16.
	return uvec4(0x800000u | (p.x & 65535u) | ((p.z & 0x7f00u) << 8u), (p.x >> 16u) | (p.z << 16u), p.y, (p.y >> 24u) | (stp_crc(p) << 8u));
}

vec3 stp_clear_rgb(int i) {
	return (i & 1) == 0 ? vec3(1.0, 1.0, 0.0) : vec3(0.0, 0.0, 1.0);
}
#endif
