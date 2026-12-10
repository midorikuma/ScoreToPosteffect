#version 330 // #
#ifndef GL_ES
# include <scoretoposteffect:shadertoy/fragment.glsl>
#endif

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
	vec2 uv = fragCoord / iResolution.xy;
	float wave = 0.5 + 0.5 * sin(uv.x * 6.283185 + iTime + iSampleRate * 0.1);
	fragColor = vec4(mix(vec3(wave), iMouse.rgb / 255.0, 0.5), 1.0);
}
