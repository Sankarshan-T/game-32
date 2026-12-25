shader_type spatial;
render_mode blend_add, depth_draw_never, cull_back, unshaded;

uniform vec4 inner_color : source_color = vec4(0.15, 0.65, 1.0, 1.0);
uniform vec4 outer_color : source_color = vec4(0.05, 0.25, 0.85, 1.0);
uniform float edge_softness : hint_range(1.0, 8.0) = 3.0;
uniform float density : hint_range(0.1, 4.0) = 1.1;
uniform float flow_speed : hint_range(0.2, 5.0) = 1.2;
uniform float wobble_strength : hint_range(0.0, 0.2) = 0.05;

float hash(vec3 p) {
	p = fract(p * 0.3183099 + 0.1);
	p *= 17.0;
	return fract(p.x * p.y * p.z * (p.x + p.y + p.z));
}

float noise(vec3 x) {
	vec3 i = floor(x);
	vec3 f = fract(x);
	f = f * f * (3.0 - 2.0 * f);
	return mix(
		mix(mix(hash(i + vec3(0, 0, 0)), hash(i + vec3(1, 0, 0)), f.x),
			mix(hash(i + vec3(0, 1, 0)), hash(i + vec3(1, 1, 0)), f.x), f.y),
		mix(mix(hash(i + vec3(0, 0, 1)), hash(i + vec3(1, 0, 1)), f.x),
			mix(hash(i + vec3(0, 1, 1)), hash(i + vec3(1, 1, 1)), f.x), f.y),
		f.z
	);
}

void vertex() {
	float n = noise(VERTEX * 2.5 + TIME * flow_speed);
	VERTEX += NORMAL * (n - 0.5) * wobble_strength;
}

void fragment() {
	float view_dot = clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0);
	float soft_edge = pow(view_dot, edge_softness);

	vec3 p = (INV_VIEW_MATRIX * vec4(VERTEX, 1.0)).xyz * 2.0;
	float n1 = noise(p + vec3(TIME * flow_speed * 0.5, TIME * flow_speed * 0.8, 0.0));
	float n2 = noise(p * 2.0 - vec3(0.0, TIME * flow_speed * 0.6, TIME * flow_speed * 0.4));
	float mist = mix(n1, n2, 0.5);

	vec3 color = mix(outer_color.rgb, inner_color.rgb, soft_edge) * (0.6 + mist * 0.9);
	float alpha = soft_edge * smoothstep(0.15, 0.85, mist) * density;

	ALBEDO = color * alpha;
	ALPHA = clamp(alpha, 0.0, 1.0);
}