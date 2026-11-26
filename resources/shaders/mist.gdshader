shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_mix, shadows_disabled;

uniform float density : hint_range(0.0, 1.0) = 0.5;
uniform float speed : hint_range(0.0, 1.0) = 0.03;
uniform vec4 mist_color : source_color = vec4(0.55, 0.52, 0.5, 1.0);

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x),
			   mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}

float fbm(vec2 p) {
	float v = 0.0;
	float a = 0.5;
	for (int i = 0; i < 4; i++) {
		v += a * noise(p);
		p *= 2.03;
		a *= 0.5;
	}
	return v;
}

void fragment() {
	vec2 uv = UV;
	uv.x += TIME * speed;
	float n = fbm(uv * vec2(3.0, 2.0) + vec2(TIME * speed * 0.4, 0.0));
	float edge = smoothstep(0.0, 0.25, uv.y) * smoothstep(1.0, 0.7, uv.y);
	edge *= smoothstep(0.0, 0.18, uv.x) * smoothstep(1.0, 0.82, uv.x);
	float alpha = smoothstep(0.35, 1.0, n) * density * edge * 0.55;
	ALBEDO = mist_color.rgb;
	ALPHA = alpha;
	ROUGHNESS = 1.0;
}
