#version 330
#extension GL_ARB_separate_shader_objects : require
uniform sampler2D InSampler;
#include <scoretoposteffect:score.glsl>
#include <scoretoposteffect:position.glsl>
layout(location = 0) flat out uvec4 Bus;
void main() {
	gl_Position = stp_position(stp_corner() * 2.0 - 1.0);
	Bus = uvec4(0u);
	if (gl_VertexIndex == 1) return;
	uvec4 p = stp_packet(InSampler);
	if (p.w == 0u) return;
	uint ds = uint(clamp(stp_elapsed(p) * 10.0, 0.0, 11999.0));
	// stp_rgb24 consumes only the low 24 bits of each word.
	Bus = uvec4(p.x, (p.x >> 24u) | 256u, p.y, (p.y >> 24u) | (ds << 8u));
}
