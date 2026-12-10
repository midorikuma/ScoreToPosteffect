#ifndef STP_POSITION_GLSL
#define STP_POSITION_GLSL
vec2 stp_corner() {
	return vec2((gl_VertexIndex << 1) & 2, gl_VertexIndex & 2);
}

vec4 stp_position(vec2 p) {
#ifdef RENDERPEARL_DEPTH_IS_ZERO_TO_ONE
	return vec4(p, 0.0, 1.0);
#else
	return vec4(p, -1.0, 1.0);
#endif
}

vec4 stp_strip(vec2 size, float width) {
	if (size.x < width) return stp_position(vec2(2));
	return stp_position((vec2(1) - stp_corner()) * vec2(width, 1) / size * 2.0 - 1.0);
}
#endif
