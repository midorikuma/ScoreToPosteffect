#version 330
#extension GL_ARB_separate_shader_objects : require

#include <scoretoposteffect:codec.glsl>

layout(location = 0) flat in uvec4 stp_packed;
layout(location = 0) out vec4 fragColor;

void main() {
	fragColor = stp_rgba24(stp_packed[int(gl_FragCoord.x)]);
}
