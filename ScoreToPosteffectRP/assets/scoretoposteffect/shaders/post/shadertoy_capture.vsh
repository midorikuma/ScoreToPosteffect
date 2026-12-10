#version 330
#extension GL_ARB_separate_shader_objects : require

uniform sampler2D InSampler;
#include <scoretoposteffect:wire.glsl>
#include <scoretoposteffect:position.glsl>

layout(location = 0) flat out uvec4 stp_packed;

void main() {
	gl_Position = stp_position(stp_corner() * 2.0 - 1.0);
	uvec4 packet = stp_packet(InSampler);
	stp_packed = packet.w != 0u ? stp_pack_rgb(packet) : uvec4(0u);
}
