shader_type canvas_item;

uniform sampler2D noise_tex : repeat_enable, filter_nearest;
uniform sampler2D color_ramp : repeat_disable, filter_nearest;
uniform int color_amount : hint_range(1, 20) = 5;
uniform float wave_speed = 1.0;
uniform float frequency_x = 10.0;
uniform float frequency_y = 10.0;
uniform float amplitude_x = 0.02;
uniform float amplitude_y = 0.02;

varying vec2 world_pos;

void vertex() {
	// Position in der Welt statt im Tileset
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
}

void fragment() {
	vec2 noise_size = vec2(textureSize(noise_tex, 0));

	// Auf ganze Pixel runden, 1 Weltpixel = 1 Rauschpixel
	vec2 pos = floor(world_pos) / noise_size;

	// Wellenbewegung
	vec2 wave;
	wave.x = sin(pos.y * frequency_x + TIME * wave_speed) * amplitude_x;
	wave.y = cos(pos.x * frequency_y + TIME * wave_speed) * amplitude_y;

	// Rauschen lesen, wieder auf ganze Pixel gerundet
	vec2 noise_uv = (floor((pos + wave) * noise_size) + 0.5) / noise_size;
	float noise = texture(noise_tex, noise_uv).r;

	// In Farbstufen aufteilen und Farbe aus dem Verlauf holen
	float steps = float(color_amount);
	float level = round(noise * steps) / steps;
	vec4 water = texture(color_ramp, vec2(level, 0.5));

	// Form kommt weiter vom Tile
	COLOR = vec4(water.rgb, water.a * texture(TEXTURE, UV).a);
}
