#ifndef STP_SCORE_GLSL
#define STP_SCORE_GLSL
#include <zstp:wire.glsl>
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
struct Stp {
	int score;
	ivec4 rgba;
	int r;
	int g;
	int b;
	int a;
	float time;
	bool valid;
};

Stp stp_make(uvec4 p) {
	ivec4 rgba = ivec4(stp_rgba(p.y));
	return Stp(stp_decode(p.x), rgba, rgba.r, rgba.g, rgba.b, rgba.a, stp_elapsed(p), p.w != 0u);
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
#define stp_init() (stp_v = stp_packet(STP_SAMPLER))
#define stp (stp_make(stp_v))
#elif defined(STP_FRAGMENT)
layout(location = STP_LOCATION) flat in uvec4 stp_v;
#define stp (stp_make(stp_v))
#elif defined(SHADERTOY)
#extension GL_ARB_separate_shader_objects : require

layout(std140) uniform SamplerInfo {
	vec2 OutSize;
	vec2 InSize;
};
layout(location = 0) out vec4 fragColor;

uniform sampler2D InSampler;
Stp stp;

#define iResolution (vec3(OutSize, 1.0))
#define iTime (stp.time)
#define iMouse (stp.valid ? vec4(stp.rgba) : vec4(0.0))
#define iSampleRate (stp.valid ? float(stp.score) : 0.0)
#define iChannel0 InSampler
#define iChannelResolution (vec3[4](vec3(InSize, 1.0), vec3(0.0), vec3(0.0), vec3(0.0)))

void mainImage(out vec4 color, in vec2 pixel);

void main() {
	ivec2 pixel = ivec2(gl_FragCoord.xy);
	if (ScoreReserved(pixel)) {
		fragColor = texelFetch(InSampler, pixel, 0);
		return;
	}
	stp = stp_make(stp_packet(InSampler));
	vec4 stp_out = vec4(0.0);
	mainImage(stp_out, gl_FragCoord.xy);
	fragColor = stp_out.a > 0.0 ? stp_out : texelFetch(InSampler, pixel, 0);
}
#else
uniform sampler2D STP_SAMPLER;
Stp stp;

void stp_user_main();

void main() {
	stp = stp_make(stp_packet(STP_SAMPLER));
	stp_user_main();
}

#define main stp_user_main
#endif
#endif
