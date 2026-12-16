shader_type canvas_item;
render_mode unshaded;

uniform float cutoff : hint_range(0.0, 1.0) = 0.5;

uniform float dirt : hint_range(0.0, 1.0) = 0.0;

uniform vec2 paw_motion = vec2(0.0);
varying vec4 tint;

void vertex() {
	tint = COLOR;
}

void fragment() {
	if (paw_motion.x > 0.0 || paw_motion.y > 0.0) {
		// 3 x 2 atlas. UV is already mirrored when the dog faces left.
		vec2 p = mod(UV / TEXTURE_PIXEL_SIZE, vec2(512.0));
		float hind = 1.0 - smoothstep(0.45, 1.0, length((p - vec2(192.0, 358.0)) / vec2(77.0, 55.0)));
		float front = 1.0 - smoothstep(0.48, 1.0, length((p - vec2(341.0, 357.0)) / vec2(53.0, 42.0)));
		vec2 offset = vec2(-19.0, -9.0) * paw_motion.x * hind + vec2(13.0, -10.0) * paw_motion.y * front;
		COLOR = tint * texture(TEXTURE, UV - round(offset) * TEXTURE_PIXEL_SIZE);
	}
	float patch = step(0.1, sin(UV.x * 95.0) * cos(UV.y * 75.0));
	COLOR.rgb = mix(COLOR.rgb, vec3(0.38, 0.25, 0.12), dirt * patch * 0.65);
	// The delivered PNGs contain faint alpha fringes; keep originals intact.
	if (COLOR.a < cutoff) {
		discard;
	}
}
