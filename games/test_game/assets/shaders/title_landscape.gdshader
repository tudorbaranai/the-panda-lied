shader_type canvas_item;
render_mode unshaded;

// The atlas contains four full-size neighbors of Beacon Bay.
// Top row: west and east. Bottom row: the night sky and the lower bank.
uniform sampler2D scenery : source_color, filter_nearest, repeat_disable;

void fragment() {
	vec2 ratio = TEXTURE_PIXEL_SIZE / SCREEN_PIXEL_SIZE;
	vec2 pos = (UV - 0.5) * (ratio / min(ratio.x, ratio.y)) + 0.5;
	vec2 outside = abs(pos - 0.5) - 0.5;
	float margin = max(outside.x, outside.y);
	vec4 art;
	if (margin <= 0.0) {
		art = texture(TEXTURE, pos);
	} else {
		// Proportional fitting leaves space on just one axis at a time.
		vec2 panel = outside.x > 0.0 ? vec2(step(1.0, pos.x), 0.0) : vec2(step(1.0, pos.y), 1.0);
		vec2 local = pos + step(pos, vec2(0.0)) - step(vec2(1.0), pos);
		// A window wider or taller than three paintings reaches the far edge.
		vec2 half_pixel = TEXTURE_PIXEL_SIZE * 0.5;
		local = clamp(local, half_pixel, vec2(1.0) - half_pixel);
		art = texture(scenery, (panel + local) * 0.5);
		// Only dim the outer padding beyond the approved panorama.
		art.rgb = mix(art.rgb, vec3(0.13, 0.12, 0.25), smoothstep(outside.x > 0.0 ? 408.0 / 720.0 : 103.0 / 406.0, 1.0, margin));
	}
	COLOR = art;
}
