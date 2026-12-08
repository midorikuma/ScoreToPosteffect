#version 330
#extension GL_ARB_separate_shader_objects : require
layout(location = 0) out vec4 fragColor;
layout(location = 0) flat in uvec4 stp_packed;
#include <scoretoposteffect:codec.glsl>
void main() {
	fragColor = vec4(stp_rgb24(stp_packed[int(gl_FragCoord.x)]), float(stp_packed.x >> 23u));
}
