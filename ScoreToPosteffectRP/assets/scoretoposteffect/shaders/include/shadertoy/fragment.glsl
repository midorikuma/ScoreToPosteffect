#extension GL_ARB_separate_shader_objects : require

layout(std140) uniform SamplerInfo {
	vec2 OutSize;
	vec2 ScoreDataSize;
};
layout(location = 0) out vec4 fragColor;

#define STP_FRAGMENT
#include <scoretoposteffect:score.glsl>

uniform sampler2D ScoreDataSampler;

#define iResolution (vec3(OutSize, 1.0))
#define iTime (stp.time)
#define iMouse (stp.valid ? vec4(stp.rgba) : vec4(0.0))
#define iSampleRate (stp.valid ? float(stp.score) : 0.0)
#define iChannel0 ScoreDataSampler
#define iChannelResolution (vec3[4](vec3(ScoreDataSize, 1.0), vec3(0.0), vec3(0.0), vec3(0.0)))

void mainImage(out vec4 color, in vec2 pixel);

void main() {
	if (ScoreReserved(ivec2(gl_FragCoord.xy))) discard;
	mainImage(fragColor, gl_FragCoord.xy);
}
