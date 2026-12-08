#ifndef STP_SCORE_GLSL
#define STP_SCORE_GLSL
#include <scoretoposteffect:wire.glsl>
#include <minecraft:globals.glsl>
bool stp_reserved(ivec2 p) {
	return p.y == 0 && p.x >= 0 && p.x < 20;
}

// x = signed score bits, y = packed RGBA (R least significant), z = sent tick, w = valid.
uvec2 stp_scan(sampler2D t) {
	uvec4 p = stp_packet(t);
	return p.xw;
}

bool stp_valid(sampler2D t) {
	return stp_packet(t).w != 0u;
}

uint stp_bits(sampler2D t) {
	return stp_packet(t).x;
}

int stp_decode(uint b) {
	return int(b);
}

ivec2 stp_sample(sampler2D t) {
	uvec4 p = stp_packet(t);
	return ivec2(stp_decode(p.x), int(p.w));
}

int stp_read(sampler2D t) {
	return int(stp_packet(t).x);
}

uvec4 stp_rgba(uint b) {
	return (uvec4(b) >> uvec4(0u, 8u, 16u, 24u)) & 255u;
}

float stp_elapsed(uvec4 p) {
	if (p.w == 0u) return 0.0;
	float delta = GameTime * 24000.0 - float(p.z);
	// Avoid a spurious 1200s wrap from float rounding at the exact start tick.
	// Globals.GameTime is (gameTime % 24000 + partialTick) / 24000.
	// The frozen partial tick can be exactly 1, so the upper endpoint matters.
	if (abs(delta) < 0.002 || delta >= 24000.0) return 0.0;
	return (delta < 0.0 ? delta + 24000.0 : delta) / 20.0;
}
#ifndef STP_SAMPLER
#define STP_SAMPLER InSampler
#endif
#define ScoreReserved(p) (stp_reserved(p))
#ifndef STP_LOCATION
#define STP_LOCATION 7
#endif
#if defined(STP_VERTEX)
layout(location = STP_LOCATION) flat out uvec4 stp_v;
#define stp_init() (stp_v=stp_packet(STP_SAMPLER))
#define STP_DATA stp_v
#elif defined(STP_FRAGMENT)
layout(location = STP_LOCATION) flat in uvec4 stp_v;
#define STP_DATA stp_v
#else
// Declare once in the scope that uses Score, ScoreRGBA and Time.
#define stp_init() uvec4 stp_local = stp_packet(STP_SAMPLER)
#define STP_DATA stp_local
#endif
#define Score (stp_decode((STP_DATA).x))
#define ScoreValid ((STP_DATA).w!=0u)
#define ScoreRGBA (ivec4(stp_rgba((STP_DATA).y)))
#define ScoreR (int((STP_DATA).y&255u))
#define ScoreG (int(((STP_DATA).y>>8u)&255u))
#define ScoreB (int(((STP_DATA).y>>16u)&255u))
#define ScoreA (int(((STP_DATA).y>>24u)&255u))
#define Time (stp_elapsed(STP_DATA))
#endif
