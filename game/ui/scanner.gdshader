shader_type canvas_item;

void fragment() {
	vec2 p = UV - vec2(0.5);
	float radius = length(p);
	float arc = 1.0 - smoothstep(0.002, 0.006, abs(radius - 0.43));
	float mask = smoothstep(0.16, 0.21, abs(p.x));
	float sweep = fract(TIME * 0.82) - 0.5;
	float line = (1.0 - smoothstep(0.002, 0.014, abs(p.y - sweep))) * step(radius, 0.425);
	COLOR = vec4(0.33, 1.0, 0.87, arc * mask * 0.82 + line * 0.38);
}
