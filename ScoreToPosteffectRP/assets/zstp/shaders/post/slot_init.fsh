#version 330
#extension GL_ARB_separate_shader_objects : require
layout(std140) uniform STPConfig {
	vec4 Data;
};
layout(location = 0) out vec4 fragColor;
void main() {
	float x = gl_FragCoord.x;
	fragColor = x < 1.0 ? vec4(Data.rgb, 1.0) : vec4(0.0, (x - 0.5) / 255.0, 0.0, 1.0);
}
