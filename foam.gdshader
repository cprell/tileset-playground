shader_type canvas_item;

uniform sampler2D noise_tex : repeat_enable, filter_nearest;
uniform vec4 foam_color : source_color = vec4(1.0);
uniform float wave_count = 1.5;   // Wellen gleichzeitig
uniform float wave_speed = 0.4;
uniform float line_width : hint_range(0.0, 1.0) = 0.2;
uniform float wobble = 0.5;       // wie krumm die Linien sind
uniform float gaps : hint_range(0.0, 1.0) = 0.35; // Lücken im Schaum
uniform float fade : hint_range(0.01, 1.0) = 0.5; // Ausblenden nach außen

varying vec2 world_pos;

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
}

void fragment() {
	// Gemalter Abstand: 1 = am Ufer, 0 = weit draußen
	vec4 tile = texture(TEXTURE, UV);
	float closeness = tile.r;

	// Rauschen aus der Weltposition, auf ganze Pixel gerundet
	vec2 noise_size = vec2(textureSize(noise_tex, 0));
	vec2 noise_uv = (floor(world_pos) + 0.5) / noise_size;
	float bend = texture(noise_tex, noise_uv).r - 0.5;
	float holes = texture(noise_tex, noise_uv + vec2(0.5, TIME * 0.02)).r;

	// Linien, die mit der Zeit Richtung Ufer wandern
	float phase = fract(closeness * wave_count - TIME * wave_speed + bend * wobble);
	float foam = step(1.0 - line_width, phase);

	// Lücken reinreißen und nach außen ausblenden
	foam *= step(gaps, holes);
	foam *= smoothstep(0.0, fade, closeness);

	COLOR = vec4(foam_color.rgb, foam_color.a * foam * tile.a);
}
