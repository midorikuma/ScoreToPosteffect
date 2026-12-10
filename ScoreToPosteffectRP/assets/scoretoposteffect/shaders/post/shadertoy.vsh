#version 330
#extension GL_ARB_separate_shader_objects : require

uniform sampler2D ScoreDataSampler;
#define STP_VERTEX
#define STP_SAMPLER ScoreDataSampler
#include <scoretoposteffect:score.glsl>
#include <scoretoposteffect:position.glsl>

void main() {
	gl_Position = stp_position(stp_corner() * 2.0 - 1.0);
	stp_init();
}
