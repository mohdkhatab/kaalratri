shader_type canvas_item;
render_mode blend_mix, unshaded;

uniform float strength : hint_range(0.0, 1.0) = 0.62;
uniform float grain : hint_range(0.0, 0.2) = 0.035;
uniform float redness : hint_range(0.0, 1.0) = 0.0;
uniform vec4 tint : source_color = vec4(0.35, 0.02, 0.02, 1.0);

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

void fragment() {
	vec2 uv = UV - 0.5;
	float d = length(uv * vec2(1.05, 0.82));
	float vig = smoothstep(0.34, 0.82, d);
	float n = hash(floor(UV * vec2(640.0, 360.0)) + floor(TIME * 24.0));
	float alpha = vig * strength + (n - 0.5) * grain;
	vec3 col = mix(vec3(0.0), tint.rgb, redness * vig);
	COLOR = vec4(col, clamp(alpha, 0.0, 1.0));
}
