shader_type spatial;
render_mode specular_disabled;
varying vec3 world;

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 p = world.xz + world.y * vec2(0.41, 0.22);
	float t = TIME * 0.55;
	float wave = sin(p.x * 2.7 + t + sin(p.y * 1.8)) + sin(p.y * 3.1 - t + sin(p.x));
	float lace = 1.0 - smoothstep(0.0, 0.16, abs(wave));
	ALBEDO = vec3(0.026, 0.14, 0.17);
	EMISSION = vec3(0.01, 0.15, 0.17) * lace;
}
