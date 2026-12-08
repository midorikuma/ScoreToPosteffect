#version 330
#extension GL_ARB_separate_shader_objects : require
layout(std140) uniform STPConfig {
	vec4 Data;
};
layout(std140) uniform SamplerInfo {
	vec2 OutSize;
};
#include <scoretoposteffect:position.glsl>
void main() {
	if (OutSize.x < 20.0) gl_Position = stp_position(vec2(2));
	else gl_Position = stp_position((vec2(Data.w, 0) + stp_corner() * 0.875) / OutSize * 2.0 - 1.0);
}
