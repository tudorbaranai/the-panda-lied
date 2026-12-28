shader_type canvas_item;

// A cutout can push a plank over the player. Keep the whole target in place
// and let the sprite show through just the overlapping part of the wood.
uniform vec2 player_center = vec2(-100.0);

void fragment() {
	vec2 offset = abs(FRAGCOORD.xy - player_center);
	float edge = max(offset.x, offset.y * 0.8);
	COLOR.a *= mix(0.08, 1.0, smoothstep(8.0, 14.0, edge));
}
