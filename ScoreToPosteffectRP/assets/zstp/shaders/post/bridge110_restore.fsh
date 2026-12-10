#version 330
#extension GL_ARB_separate_shader_objects : require
layout(location = 0) out vec4 fragColor;
uniform sampler2D InSampler;
void main() {
	fragColor = texelFetch(InSampler, ivec2(int(gl_FragCoord.x), 0), 0);
}
