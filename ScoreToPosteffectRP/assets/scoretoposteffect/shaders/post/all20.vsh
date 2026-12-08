#version 330
#extension GL_ARB_separate_shader_objects : require
layout(std140) uniform SamplerInfo {
	vec2 OutSize;
};
#include <scoretoposteffect:position.glsl>
void main() {
	gl_Position = stp_strip(OutSize, 20.0);
}
