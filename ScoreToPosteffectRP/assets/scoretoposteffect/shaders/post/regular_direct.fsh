#version 330
#extension GL_ARB_separate_shader_objects : require
layout(std140) uniform STPConfig {
	vec4 Data;
};
layout(location = 0) out vec4 fragColor;
void main() {
	fragColor = vec4(Data.rgb, 1.0);
}
