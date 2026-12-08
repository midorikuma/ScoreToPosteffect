#version 330
#extension GL_ARB_separate_shader_objects : require
uniform sampler2D InSampler;
#include <scoretoposteffect:wire.glsl>
#include <scoretoposteffect:position.glsl>
layout(location = 0) flat out uvec4 stp_packed;
void main() {
	int id = gl_VertexIndex;
	gl_Position = stp_position(stp_corner() * 2.0 - 1.0);
	// PostPass draws one triangle. Flat outputs can come from vertex 0 or 2.
	// Vertex 1 lies at x=3; if 0 and 2 reject the input at x=2, the
	// complete triangle is outside the right clip plane. No fragment work.
	stp_packed = uvec4(0u);
	if (id == 1) return;
	uvec4 p = stp_capture(InSampler);
	if (p.w == 0u) gl_Position = stp_position(vec2(2));
	else if (p.w == 1u) stp_packed = stp_pack_rgb(p);
}
